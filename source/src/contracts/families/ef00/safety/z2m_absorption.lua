local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"

local converter = tuya.converter
local device_definitions, register_device_definition = device_helpers.definition_registry()

-- Z2M v26.99.0: Spacetronik ZB-DG02.
local gas_model_zb_dg02 = {
  profile = "safety-gas-detector-spacetronik-zb-dg02",
  query_on_configure = false,
  time_start = "off",
  tuya.dp_enum(1, {
    name = "gas",
    emit = emit.gas(),
    read_only = true,
    converter = converter.from_only(function(value)
      return type(value) == "number" and value == 0
    end),
  }),
}

register_device_definition(gas_model_zb_dg02, device_helpers.create_fingerprints("TS0601", {
  "_TZE204_uc0iv1hb",
}))

-- Z2M v26.99.0: Nous E9.
local gas_model_nous_e9 = {
  profile = "safety-gas-nous-e9",
  query_on_configure = false,
  time_start = "off",
  initial_custom_state_query = false,
  refresh_state_query = false,
  tuya.dp_enum(1, {
    name = "gas",
    emit = emit.gas(),
    read_only = true,
    converter = converter.from_only(function(value)
      return type(value) == "number" and value == 0
    end),
  }),
  tuya.dp_binary(10, {
    name = "nous_e9_warming_up",
    emit = emit.nousE9WarmingUp(),
    read_only = true,
    converter = converter.from_only(function(value)
      return value == true and "on" or "off"
    end),
  }),
  tuya.dp_bitmap(11, {
    name = "fault",
    emit = emit.hardware_fault(),
    read_only = true,
    converter = converter.from_only(function(value)
      return (tonumber(value) or 0) ~= 0
    end),
  }),
  tuya.dp_binary(12, {
    name = "nous_e9_end_of_life",
    emit = emit.nousE9EndOfLife(),
    read_only = true,
    converter = converter.from_only(function(value)
      return value == false and "on" or "off"
    end),
  }),
}

register_device_definition(gas_model_nous_e9, device_helpers.create_fingerprints("TS0601", {
  "_TZE204_qvxrkeif",
}))

-- Z2M v26.99.0: Moes ZC-HM / Heiman HS-720ES.
local co_model_moes_zc_hm = {
  profile = "safety-co-moes-zc-hm",
  magic_packet = true,
  mcu_version_request_on_configure = true,
  query_on_configure = false,
  query_on_announce = false,
  time_start = "off",
  initial_custom_state_query = false,
  refresh_state_query = false,
  tuya.dp_numeric(1, {
    name = "carbon_monoxide",
    emit = emit.carbon_monoxide(),
    read_only = true,
    converter = converter.from_only(function(value)
      return type(value) == "number" and value == 0
    end),
  }),
  tuya.dp_numeric(2, {
    name = "moes_zc_hm_co",
    emit = emit.moesZcHmCo(),
    read_only = true,
    from_device = function(value, _, datapoint) return datapoint and datapoint.int_value or value end,
  }),
  tuya.dp_numeric(9, {
    name = "moes_zc_hm_self_test_result",
    emit = emit.moesZcHmSelfTestResult(),
    read_only = true,
    converter = converter.from_only(converter.lookup_value({
      [0] = "checking",
      [1] = "success",
      [2] = "failure",
      [3] = "others",
    })),
  }),
  tuya.dp_battery(15, {
    emit = emit.battery(),
    read_only = true,
  }),
  tuya.dp_binary(16, {
    name = "moes_zc_hm_silence",
    emit = emit.moesZcHmSilence(),
    converter = converter.lookup_from_to({ off = false, on = true }),
  }),
}

register_device_definition(co_model_moes_zc_hm, device_helpers.create_fingerprints("TS0601", {
  "_TZE200_hr0tdd47",
  "_TZE200_rjxqso4a",
  "_TZE284_rjxqso4a",
  "JM720ES-EF-3.0",
}))

-- Nous E13 and Sygonix W08-Z10T, ZHC 3602110 src/devices/nous.ts:69-114.
-- The white label shares one registration, profile and five independent DP routes.
local e13_active = setmetatable({}, {__mode="k"})
local e13_recent = setmetatable({}, {__mode="k"})
local e13_receivers = {[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
local e13_modes = {[0]="water_presence", [1]="water_absence"}
local e13_tones = {[0]="muted", [1]="tone_1", [2]="tone_2", [3]="tone_3"}
local e13_build = "nous_e13_native_build"
local e13_app = "nous_e13_app_version"
local e13_modules = "nous_e13_firmware"
local e13_persist = {persist=true}

local function e13_scalar(v)
  if type(v)=="table" then return v.value end
  return v
end

local function e13_peer(device)
  if not device or type(device.get_manufacturer)~="function" or type(device.get_model)~="function" then return false end
  local m = device:get_manufacturer()
  return device:get_model()=="TS0601" and (m=="_TZE284_1di7ujzp" or m=="_TZE284_pfbtmgo1")
end

local function e13_version(v)
  return string.format("%d.%d.%d", v >> 6, (v >> 4) & 3, v & 15)
end

-- ZHC 3602110 tuya.ts:4238 and utils.ts:105-159 key all five DP commands
-- by device, source endpoint and ZCL TSN. This registration accepts EP1 only.
-- Check record framing before admitting a transaction, so a truncated packet
-- does not suppress a later complete report. The two Tuya sequence bytes are
-- not the ZCL TSN. Keep the last five new IDs in arrival order for ten seconds.
local function e13_admit(device, tsn, payload)
  local cursor, size = 3, #payload
  while cursor <= size do
    if cursor + 3 > size then return false end
    cursor = cursor + 4 + string.unpack(">I2", payload, cursor + 2)
  end
  if cursor ~= size + 1 then return false end
  if tsn == nil then return true end
  local now = os.time()
  local recent = e13_recent[device]
  if not recent then recent = {}; e13_recent[device] = recent end
  for i = #recent, 1, -1 do
    local item = recent[i]
    if item.expires <= now then
      table.remove(recent, i)
    elseif item.id == tsn then
      return false
    end
  end
  if #recent == 5 then table.remove(recent, 1) end
  recent[#recent+1] = {id=tsn, expires=now+10}
  return true
end

local function e13_observe(device, rx)
  e13_active[device] = nil
  if not e13_peer(device) or not rx or not rx.body then return end
  local a, h, body = rx.address_header, rx.body.zcl_header, rx.body.zcl_body
  if not a or not h or not h.frame_ctrl or not body then return end
  local peer = device:get_short_address()
  if type(peer)=="string" then peer=tonumber(peer,16) end
  if not peer or e13_scalar(a.src_addr)~=peer or e13_scalar(a.dest_addr)~=0 or
      e13_scalar(a.profile)~=0x0104 or e13_scalar(a.src_endpoint)~=1 or e13_scalar(a.dest_endpoint)~=1 then return end
  local fc, cmd, cluster = h.frame_ctrl, e13_scalar(h.cmd), e13_scalar(a.cluster)
  if not fc:is_direction_set() or fc:is_mfg_specific_set() then return end
  if cluster==0 and fc:get_frame_type()==0 and (cmd==1 or cmd==10) then
    for _, record in ipairs(body.attr_records or {}) do
      if record.status==nil or e13_scalar(record.status)==0 then
        local id, kind, value = e13_scalar(record.attr_id), e13_scalar(record.data_type), e13_scalar(record.data)
        if id==0x4000 and kind==0x42 and type(value)=="string" then
          device:set_field(e13_build, value~="" and value or nil, e13_persist)
          if value~="" and device:get_field(e13_modules) then
            device:set_field(e13_modules, nil, e13_persist)
          end
        elseif id==1 and kind==0x20 and type(value)=="number" and value%1==0 and value>=0 and value<256 then
          if device:get_field(e13_app)~=value and device:get_field(e13_modules) then
            device:set_field(e13_modules, nil, e13_persist)
          end
          device:set_field(e13_app, value, e13_persist)
        end
      end
    end
    return
  end
  if cluster~=0xEF00 or fc:get_frame_type()~=1 or type(body.body_bytes)~="string" then return end
  local bytes = body.body_bytes
  if e13_receivers[cmd] and #bytes>=6 and e13_admit(device, e13_scalar(h.seqno), bytes) then
    e13_active[device] = {command=cmd, bytes=bytes}
  elseif cmd==0x25 and #bytes==2 then
    tuya.send_connection_status(device)
  elseif cmd==0x11 and #bytes==3 and not device:get_field(e13_build) then
    local app, mcu = device:get_field(e13_app), bytes:byte(3)
    if app and app>0 and mcu>0 then
      device:set_field(e13_modules, {zigbee=e13_version(app), mcu=e13_version(mcu)}, e13_persist)
    end
  end
end

-- getDataValue returns numbers for VALUE, ENUM and BITMAP. A Tuya BOOL
-- decodes to a boolean and cannot prove the numeric trueFalse1 contract.
local function e13_number(info)
  local t, n = info.datatype, info.length
  if t==2 and n==4 then return info.signed_value end
  if t==4 and n==1 then return info.int_value end
  if t==5 and (n==1 or n==2 or n==4) then return info.int_value end
end

local function e13_read(decode)
  return function(_, device, info, context)
    local accepted = e13_active[device]
    local frame = context and context.frame
    if not accepted or not frame or not info or frame.endpoint~=1 or
        accepted.command~=frame.command_id or accepted.bytes~=frame.payload or not e13_peer(device) then return nil end
    -- Build the final-occurrence index once per packet. A repeated callback
    -- or re-parsed frame must not emit a second copy of the same observation.
    if not accepted.last then
      accepted.last = {}
      for _, item in ipairs(frame.datapoints) do accepted.last[item.dp] = item end
    end
    if accepted.last[info.dp]==info then
      accepted.last[info.dp] = nil
      return decode(info)
    end
  end
end

-- The generic mapper stores a field before testing for nil. Preserve the original
-- device fields for valid reports only, even after a rejected peer or duplicate.
local function e13_cache(name)
  return function(device, value) device:set_field(name, value) end
end

local function e13_enum(dp, name, choices, output)
  local values = {}
  for value, label in pairs(choices) do values[label]=value end
  return tuya.dp_enum(dp, {
    name=name, field=false, handler=e13_cache(name), endpoint=1, command_id=0, transaction=0x0100, -- ZHC seq 1 LE via the common BE word writer
    suppress_optimistic_state=true, emit=output,
    from_device=e13_read(function(info)
      if info.datatype==4 and info.length==1 then return choices[info.int_value] end
    end),
    skip=function(device, value) return not e13_peer(device) or values[value]==nil end,
    to_device=function(value) return values[value] end,
  })
end

local e13_battery = emit.battery()
local e13_points = {
  tuya.dp_numeric(1, {
    name="water", field=false, handler=e13_cache("water"), endpoint=1, read_only=true, emit=emit.water(),
    from_device=e13_read(function(info)
      local v=e13_number(info)
      if v~=nil then return v==1 end
    end),
  }),
  tuya.dp_battery(4, {
    field=false, handler=e13_cache("battery"), endpoint=1, read_only=true,
    emit=function(device, value)
      local event = e13_battery(device, value)
      -- API 16 copies the event unit without applying the IntegerPercent default.
      if event then event.value.unit = "%" end
      return event
    end,
    from_device=e13_read(function(info)
      local v=e13_number(info)
      if v and v>=0 and v<=100 then return v end
    end),
  }),
  e13_enum(101,"nous_e13_alarm_mode",e13_modes,emit.nousE13AlarmMode()),
  tuya.dp_numeric(102, {
    name="nous_e13_water_leak_alarm", field=false, handler=e13_cache("nous_e13_water_leak_alarm"),
    endpoint=1, read_only=true, emit=emit.nousE13WaterLeakAlarm(),
    from_device=e13_read(function(info)
      local v=e13_number(info)
      if v~=nil then return v==1 and "detected" or "clear" end
    end),
  }),
  e13_enum(103,"nous_e13_ringtone",e13_tones,emit.nousE13Ringtone()),
}

-- 01/02/05/06 use the native dispatcher. 0A is local to this registration.
local function e13_alt(rx, device)
  local accepted=e13_active[device]
  if not accepted or accepted.command~=0x0A then return end
  local frame=tuya.parse_datapoint_report(rx)
  if not frame or frame.payload~=accepted.bytes or frame.command_id~=0x0A then return end
  for _, info in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, info, e13_points, {frame=frame,endpoint=frame.endpoint})
  end
end

local water_model_nous_e13 = {
  profile="safety-water-nous-e13",
  query_on_configure=false, query_on_announce=false, time_start="off", auto_time=false,
  initial_custom_state_query=false, refresh_state_query=false,
  magic_packet=false, mcu_version_request_on_configure=false, auto_connection_status=false,
  configure=function(_, device)
    if not e13_peer(device) then return end
    tuya.send_magic_packet(device)
    if not device:get_field(e13_build) then tuya.send_mcu_version_request(device,0x0200) end
  end,
  zigbee_message_handler=e13_observe, zcl_configure=false,
  zcl_clusters={
    zcl.cluster_attribute(0xEF00,nil,{
      name="nous_e13_alt_report",endpoint=1,command_id=0x0A,read_only=true,
      configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=e13_alt,
    }),
  },
  datapoints=e13_points,
}

register_device_definition(water_model_nous_e13, device_helpers.create_fingerprints("TS0601", {
  "_TZE284_1di7ujzp",
  "_TZE284_pfbtmgo1",
}))

-- Z2M v26.99.0: Lincukoo SZW08.
local water_model_lincukoo_szw08 = {
  profile = "safety-water-lincukoo-szw08",
  query_on_configure = false,
  time_start = "off",
  initial_custom_state_query = false,
  refresh_state_query = false,
  tuya.dp_battery(4, {
    emit = emit.battery(),
    read_only = true,
  }),
  tuya.dp_numeric(102, {
    name = "lincukoo_szw08_alarm_status",
    emit = emit.lincukooSzw08AlarmStatus(),
    read_only = true,
    converter = converter.from_only(converter.lookup_value({
      [0] = "normal",
      [1] = "alarm",
    })),
  }),
  tuya.dp_enum(103, {
    name = "lincukoo_szw08_alarm_ringtone",
    emit = emit.lincukooSzw08Ringtone(),
    converter = converter.lookup_from_to({
      mute = 0,
      ring1 = 1,
      ring2 = 2,
      ring3 = 3,
    }),
  }),
  tuya.dp_enum(101, {
    name = "lincukoo_szw08_mode",
    emit = emit.lincukooSzw08Mode(),
    converter = converter.lookup_from_to({
      leakage = 0,
      shortage = 1,
    }),
  }),
}

register_device_definition(water_model_lincukoo_szw08, device_helpers.create_fingerprints("TS0601", {
  "_TZE284_ajhu0zqb",
  "_TZE2841000000_ajhu0zqb",
}))

-- Z2M v26.108.0: Immax 07519L / NEO smart water leak sensor.
-- The contributor-tested contract is DP1 enum 0=wet/1=dry, DP4 raw battery,
-- DP101 enum silent mode ON=0/OFF=1 and DP102 enum tone_1=0..tone_3=2.
local water_model_immax_07519l = {
  profile = "safety-water-leak-battery-immax-07519l",
  query_on_configure = false,
  time_start = "off",
  initial_custom_state_query = false,
  refresh_state_query = false,
  tuya.dp_enum(1, {
    name = "water_leak",
    emit = emit.water(),
    converter = converter.true_false0(),
    read_only = true,
  }),
  tuya.dp_battery(4, {
    emit = emit.battery(),
    read_only = true,
  }),
  tuya.dp_enum(101, {
    name = "immax_07519l_silent_mode",
    emit = emit.immax07519lSilentMode(),
    converter = converter.lookup_from_to({
      ON = 0,
      OFF = 1,
    }),
  }),
  tuya.dp_enum(102, {
    name = "immax_07519l_ringtone",
    emit = emit.immax07519lRingtone(),
    converter = converter.lookup_from_to({
      tone_1 = 0,
      tone_2 = 1,
      tone_3 = 2,
    }),
  }),
}

register_device_definition(water_model_immax_07519l, device_helpers.create_fingerprints("TS0601", {
  "_TZE284_rhocfd6y",
}))

-- ZHC 8fbd03b (2026-09-16): Moes MG-BJQ002 plug-in siren.
-- Keep the first pass on the two standard SmartThings surfaces: alarm mode
-- (DP1) and night-light power (DP22).  Volume, duration, ringtone and RGB
-- light mode stay deferred until their family-specific controls are audited.
local siren_model_moes_mg_bjq002_core = {
  profile = "safety-siren-moes-mg-bjq002-core",
  query_on_configure = false,
  time_start = "off",
  initial_custom_state_query = false,
  refresh_state_query = false,
  alarm_command_modes = true,
  tuya.dp_enum(1, {
    name = "alarm",
    emit = emit.alarm(),
    converter = converter.lookup_from_to({
      siren = 0,
      strobe = 1,
      both = 2,
      off = 3,
    }),
  }),
  tuya.dp_on_off(22, {
    name = "switch",
    emit = emit.switch(),
  }),
}

register_device_definition(siren_model_moes_mg_bjq002_core, device_helpers.create_fingerprints("TS0601", {
  "_TZE20C_tjz9ad5g",
}))

local novato_zas01p = {
  profile = "safety-novato-zas01p",
  magic_packet = true,
  mcu_version_request_on_configure = true,
  query_on_configure = true,
  query_on_announce = true,
  announce_delay = 0,
  time_start = "off",
  alarm_command_modes = true,
  datapoints = {
    tuya.dp_enum(1, {
      name = "alarm", emit = emit.alarm(),
      converter = converter.lookup_from_to({siren=0, strobe=1, both=2, off=3}),
    }),
    tuya.dp_enum(5, {
      name = "zas01p_volume", emit = emit.zas01pVolume(),
      converter = converter.lookup_from_to({low=0, medium=1, high=2}),
    }),
    tuya.dp_numeric(7, {name="zas01p_duration", emit=emit.zas01pDuration()}),
    tuya.dp_enum(21, {
      name = "zas01p_melody", emit = emit.zas01pMelody(),
      converter = converter.lookup_from_to({
        doorbell=0, alarm_1=1, alarm_2=2, alarm_clock=3, notification=4, countdown=5,
        emergency_button=6, fall_detected=7, equipment_moved=8, carbon_dioxide=9,
        circuit_breaker=10, door_open=11, window_open=12, air_quality=13,
        motion_detected=14, person_detected=15, camera=16, vibration=17,
        ambient_temperature=18, target_temperature_reached=19, heating=20,
        water_level_alarm=21, valve_closed=22, scheduled_task=23, door_lock_alarm=24,
        smoke_alarm=25, gas_alarm=26, low_battery=27, water_leak_alarm=28,
        device_offline=29, alarm_system_disarmed=30, alarm_system_armed=31,
      }),
    }),
    tuya.dp_on_off(22, {name="switch", emit=emit.switch()}),
    tuya.dp_enum(23, {
      name = "zas01p_light_mode", emit = emit.zas01pLightMode(),
      converter = converter.lookup_from_to({breathing=0, red_flash=1, white=2}),
    }),
  },
}
register_device_definition(novato_zas01p, device_helpers.create_fingerprints("TS0601", {
  "_TZE20C_ycab9txf",
}))

local avatto_zsd20 = {
  profile = "safety-avatto-zsd20",
  magic_packet = true,
  mcu_version_request_on_configure = true,
  query_on_configure = false,
  time_start = "off",
  datapoints = {
    tuya.dp_enum(1, {
      name = "smoke", read_only = true, emit = emit.smoke(),
      converter = converter.true_false0(),
    }),
    tuya.dp_binary(8, {
      name = "zsd20_self_check", emit = emit.zsd20SelfCheck(),
      converter = converter.lookup_from_to({ON = true, OFF = false}),
    }),
    tuya.dp_battery(15, {read_only = true, emit = emit.battery()}),
    tuya.dp_binary(16, {
      name = "zsd20_muffling", emit = emit.zsd20Muffling(),
      converter = converter.lookup_from_to({ON = true, OFF = false}),
    }),
  },
}
register_device_definition(avatto_zsd20, device_helpers.create_fingerprints("TS0601", {
  "_TZE284_uqzwwjas", "_TZE284_zeeqkb0p",
}))

local hs118z_tuya = {
  profile = "safety-rain-hs118z-tuya",
  magic_packet = true,
  mcu_version_request_on_configure = true,
  query_on_configure = false,
  query_on_announce = false,
  time_start = "off",
  datapoints = {
    tuya.dp_enum(1, {name="rainwater",read_only=true,emit=emit.water(),converter=converter.true_false1()}),
    tuya.dp_numeric(2, {name="hs118z_tuya_sensitivity",emit=emit.hs118zTuyaSensitivity()}),
    tuya.dp_numeric(101, {name="hs118z_tuya_illuminance_sampling",emit=emit.hs118zTuyaIlluminanceSampling()}),
    tuya.dp_illuminance(102, {read_only=true,emit=emit.illuminance()}),
    tuya.dp_battery(104, {read_only=true,emit=emit.battery()}),
  },
}
register_device_definition(hs118z_tuya, {
  device_helpers.create_fingerprint("_TZE200_gt1gge3x", "TS0601"),
})

local hs118z_hysyiot = {
  profile = "safety-rain-hs118z-hysyiot",
  magic_packet = true,
  mcu_version_request_on_configure = false,
  query_on_configure = false,
  query_on_announce = false,
  time_start = "off",
  datapoints = {
    tuya.dp_enum(1, {name="rainwater",read_only=true,emit=emit.water(),converter=converter.true_false1()}),
    tuya.dp_numeric(2, {name="hs118z_sensitivity",emit=emit.hs118zSensitivity()}),
    tuya.dp_numeric(101, {name="hs118z_illuminance_sampling",emit=emit.hs118zIlluminanceSampling()}),
    tuya.dp_illuminance(102, {read_only=true,emit=emit.illuminance()}),
    tuya.dp_battery(104, {read_only=true,emit=emit.battery()}),
  },
}
register_device_definition(hs118z_hysyiot, {
  device_helpers.create_fingerprint("HYSYIOT", "HS118Z"),
})

return {
  id = "ef00.safety.z2m_absorption",
  registrations = device_definitions,
}
