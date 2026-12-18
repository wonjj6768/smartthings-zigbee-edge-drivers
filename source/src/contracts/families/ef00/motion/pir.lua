-- Z2M zigbee-herdsman-converters 기반 DP 그룹핑

local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local ef00_helpers = require "contracts.helpers.ef00"

local converter = tuya.converter
local zg204zl_sensitivity_converter = converter.lookup_from_to({
  low = 0,
  medium = 1,
  high = 2,
})
local zg204zl_keep_time_converter = converter.lookup_from_to({
  ["10"] = 0,
  ["30"] = 1,
  ["60"] = 2,
  ["120"] = 3,
})
local tre6haif_sensitivity_converter = converter.lookup_from_to({
  high = 0,
  low = 1,
})
local tre6haif_alarm_mode_converter = converter.lookup_from_to({
  arm = 0,
  silent = 1,
  disarm = 2,
})
local auin8mzr_v_sensitivity_converter = converter.lookup_from_to({
  speed_priority = 0,
  normal_priority = 1,
  accuracy_priority = 2,
})
local auin8mzr_o_sensitivity_converter = converter.lookup_from_to({
  sensitive = 0,
  normal = 1,
  cautious = 2,
})
local auin8mzr_mode_converter = converter.lookup_from_to({
  general_model = 0,
  temporaty_stay = 1,
  basic_detection = 2,
  sensor_test = 3,
})
local auin8mzr_led_status_converter = converter.lookup_from_to({
  ON = 0,
  OFF = 1,
})
local seq9cm6u_sensitivity_converter = converter.lookup_from_to({
  low = 0,
  middle = 1,
  high = 2,
})
local seq9cm6u_work_state_converter = converter.from_only(converter.lookup_value({
  [0] = "presence",
  [1] = "none",
  [2] = "presence_5min",
  [3] = "presence_30min",
  [4] = "none_5min",
  [5] = "none_30min",
}))

local device_definitions, register_device_definition = device_helpers.definition_registry()

local function copy_options(options)
  local resolved = {}
  if type(options) == "table" then
    for key, value in pairs(options) do
      resolved[key] = value
    end
  end
  return resolved
end

local function presence_options(options, name, emitter)
  local resolved = copy_options(options)
  resolved.name = resolved.name or name
  resolved.emit = resolved.emit or emitter
  return resolved
end

local function options_has_custom_converter(options)
  return options.converter ~= nil or options.from_device ~= nil or options.to_device ~= nil or options.lookup ~= nil
end

local function build_presence_dp(preset_fn, name, emitter_factory, default_converter)
  return function(dp, options)
    local resolved = presence_options(options, name, emitter_factory())
    if default_converter ~= nil and not options_has_custom_converter(resolved) then
      resolved.converter = default_converter
    end
    return preset_fn(dp, resolved)
  end
end

local dp_presence_delay_cap = build_presence_dp(tuya.dp_numeric, "presence_delay", emit.presence_delay)
local dp_presence_time_cap = build_presence_dp(tuya.dp_numeric, "presence_time", emit.presence_time)

local function capability_range(minimum, maximum, step, unit)
  local range = {
    minimum = minimum,
    maximum = maximum,
    step = step,
  }

  if type(unit) == "string" and unit ~= "" then
    range.unit = unit
  end

  return range
end


local ts0601_fingerprints = ef00_helpers.ts0601_fingerprints








-- Z2M: _TZE200_f1pvdgoh (TS0601_pir)


local pir = {
  profile = "safety-motion-pir-illuminance-battery",
  datapoints = {
    tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
    tuya.dp_battery(4, { emit = emit.battery(), read_only = true }),
    tuya.dp_illuminance(101, { emit = emit.illuminance(), read_only = true }),
  },
  query_on_configure = false,
  respond_to_mcu_version_response = true,
}

local pir_fingerprints = ts0601_fingerprints({
  "_TZE200_f1pvdgoh",
  "_TZE200_me6wtiqs",
})
pir_fingerprints[#pir_fingerprints + 1] = {
  manufacturer = "_TZE200_f1pvdgoh",
  model = string.char(0) .. "B",
}
register_device_definition(pir, pir_fingerprints)





-- Z2M: _TZE200_ghynnvos


local pir_no_battery = {
  profile = "safety-motion-pir-illuminance",
  datapoints = {
    tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
    tuya.dp_illuminance(101, { emit = emit.illuminance(), read_only = true }),
  },
  query_on_configure = false,
  respond_to_mcu_version_response = true,
}

register_device_definition(pir_no_battery, ts0601_fingerprints({
  "_TZE200_ghynnvos",
}))





-- HOBEIAN ZG-204ZL / HYSYIOT HS204ZL, hobeian.ts:1703-1771 (3602110).


-- ZHC 3602110 hobeian.ts:1703-1771. Both TS0601 registrations share
-- three setters. Keep the existing DP12/DP101 illuminance split.
local function prepare_zg204zl(sensor, lux_dp)
  sensor.capability_commands = {
    { capability_id = "concertmirror08464.zg204zlSensitivity", command_name = "setSensitivity",
      argument_name = "sensitivity", mapping_name = "sensitivity" },
    { capability_id = "concertmirror08464.zg204zlKeepTime", command_name = "setKeepTime",
      argument_name = "keepTime", mapping_name = "keep_time" },
    { capability_id = "concertmirror08464.zg204zlIlluminanceInterval", command_name = "setIlluminanceInterval",
      argument_name = "illuminanceInterval", mapping_name = "illuminance_interval" },
  }

  -- Validate original command arguments before generic numeric adjustment.
  -- "Only while active" does not specify a wake window or a retry policy.
  local function skip(device, value, item, context)
    if context.component_id and context.component_id ~= "main" then return true end
    if not device:get_endpoint(0xEF00) then return true end
    if item.dp == 9 then return value ~= "low" and value ~= "medium" and value ~= "high" end
    if item.dp == 10 then return value ~= "10" and value ~= "30" and value ~= "60" and value ~= "120" end
    if item.dp == 102 then
      return type(value) ~= "number" or value < 1 or value > 720 or value % 1 ~= 0
    end
    return true
  end
  for _, mapping in ipairs(sensor.datapoints) do
    mapping.component = "main"
    if not mapping.read_only then
      -- tuya_common writes >I2. ZHC dataRequest seq=1 has wire bytes 01 00.
      mapping.command_id, mapping.transaction = 0x00, 0x0100
      mapping.skip, mapping.suppress_optimistic_state = skip, true
    end
  end

  -- Validate records before shared emitters (in particular battery clamping).
  -- trueFalse0 compares a number to 0. Keep the pre-existing BOOL path
  -- distinct from numeric polarity. No interviewed HS204ZL type is implied.
  local function valid(info)
    local dp, value = info.dp, info.value
    if info.datatype == 1 then
      return dp == 1 and info.length == 1 and type(value) == "boolean"
    end
    if type(value) ~= "number" or value < 0 then return false end
    local number = info.datatype == 2 and info.length == 4
    local enum = info.datatype == 4 and info.length == 1
    if dp == 1 then return (enum or number) and value <= 1 end
    if dp == 9 then return (enum or number) and value <= 2 end
    if dp == 10 then return (enum or number) and value <= 3 end
    if dp == 4 then return number and value <= 100 end
    if dp == lux_dp then return number and value <= 100000 end -- event schema
    return dp == 102 and number and value >= 1 and value <= 720
  end

  local function duplicate(device, ep, tsn)
    if tsn == nil then return false end
    local key = "zg204zl_rx_" .. ep
    local now, recent = os.time(), device:get_field(key) or {}
    for i = #recent, 1, -1 do
      if recent[i].expires <= now then table.remove(recent, i)
      elseif recent[i].tsn == tsn then return true end
    end
    if #recent >= 5 then table.remove(recent, 1) end
    recent[#recent + 1] = { tsn = tsn, expires = now + 10 }
    device:set_field(key, recent, {persist = false})
    return false
  end

  local function native_build(device)
    local v = device:get_field("zg204zl_sw_build") or (device.data and device.data.firmwareFullVersion)
    if type(v) == "string" and v ~= "" then return v end
  end
  local function version(v)
    return string.format("%d.%d.%d", v >> 6, (v >> 4) & 3, v & 15)
  end
  local function update_firmware(device)
    local text = native_build(device)
    if not text then
      local app, mcu = device:get_field("zg204zl_app"), device:get_field("zg204zl_mcu")
      if not app or not mcu then return end
      text = "Zigbee module: " .. version(app) .. ", MCU module: " .. version(mcu)
    end
    if text ~= device:get_field("zg204zl_firmware") then
      device:set_field("zg204zl_firmware", text, {persist = true})
    end
  end
  local function basic(device, body)
    for _, row in ipairs(body.attr_records or {}) do
      if (not row.status or row.status.value == 0) and row.attr_id and row.data_type and row.data then
        local id, kind, v = row.attr_id.value, row.data_type.value, row.data.value
        if id == 1 and kind == 0x20 and type(v) == "number" and v > 0 and v <= 255 then
          device:set_field("zg204zl_app", v, {persist = false})
        elseif id == 0x4000 and kind == 0x42 and type(v) == "string" and v ~= ""
            and v ~= device:get_field("zg204zl_sw_build") then
          device:set_field("zg204zl_sw_build", v, {persist = true})
        end
      end
    end
    update_firmware(device)
  end

  -- app.configure_preset also calls start_configuration. Own both frames
  -- here in order, without a duplicate handshake or an automatic dataQuery.
  sensor.magic_packet, sensor.bind_basic_on_configure = false, false
  sensor.mcu_version_request_on_configure, sensor.respond_to_mcu_version_response = false, false
  sensor.query_on_configure, sensor.query_on_announce, sensor.initial_custom_state_query = false, false, false
  sensor.time_start, sensor.auto_time, sensor.force_time_updates = "off", false, false
  sensor.refresh_state_query = true -- explicit SmartThings refresh only
  sensor.configure = function(_, device)
    tuya.send_magic_packet(device)
    if native_build(device) then
      update_firmware(device)
    elseif device:get_endpoint(0xEF00) then
      tuya.send_mcu_version_request(device, 0x0200) -- >I2 02 00 = UINT16LE seq 2
    end
  end

  -- The dispatcher calls this hook before the common four-carrier handler.
  -- Do not apply the same report or respond to the gateway a second time.
  sensor.message = {datapoints = false}
  sensor.auto_connection_status = false
  local reports = {[0x01]=true, [0x02]=true, [0x05]=true, [0x06]=true, [0x0A]=true}
  sensor.zigbee_message_handler = function(device, msg)
    local address = msg and msg.address_header
    local header = msg and msg.body and msg.body.zcl_header
    local body = msg and msg.body and msg.body.zcl_body
    if not address or not header or not body or not address.profile or address.profile.value ~= 0x0104
        or not address.src_addr or not address.cluster or not address.src_endpoint then return end
    local peer = device:get_short_address()
    if type(peer) == "string" then peer = tonumber(peer, 16) end
    local cluster, ep = address.cluster.value, address.src_endpoint.value
    if not peer or address.src_addr.value ~= peer or not ep or ep < 1 or ep > 240 then return end
    local frame = header.frame_ctrl and header.frame_ctrl.value
    local cmd = header.cmd and header.cmd.value
    if cluster == 0 and ep == device:get_endpoint(0) and (frame == 8 or frame == 24) and (cmd == 1 or cmd == 10) then
      basic(device, body)
      return
    end
    if cluster ~= 0xEF00 or ep ~= device:get_endpoint(0xEF00) or (frame ~= 9 and frame ~= 25) then return end
    local payload = body.body_bytes
    if type(payload) ~= "string" then return end
    if cmd == 0x25 and #payload == 2 then
      tuya.send_connection_status(device)
    elseif cmd == 0x11 and #payload == 3 and not native_build(device) and payload:byte(3) > 0 then
      device:set_field("zg204zl_mcu", payload:byte(3), {persist = false})
      update_firmware(device)
    elseif reports[cmd] then
      local packet = tuya.parse_datapoint_report(msg)
      if not packet or packet.endpoint ~= ep or #packet.datapoints == 0 then return end
      if duplicate(device, ep, header.seqno and header.seqno.value) then return end
      local last = {}
      for _, info in ipairs(packet.datapoints) do last[info.dp] = info end
      for _, info in ipairs(packet.datapoints) do
        if last[info.dp] == info and valid(info) then
          tuya.apply_datapoint_mapping(device, info, sensor.datapoints, {frame=packet, endpoint=ep, component_id="main"})
        end
      end
    end
  end
end

local pir_model_zg_204zl = {
  profile = "safety-motion-zg204zl-keep-illuminance-battery",
  datapoints = {
    tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
    tuya.dp_battery(4, { emit = emit.battery(), read_only = true }),
    tuya.dp_enum(9, {
      name = "sensitivity",
      emit = emit.zg204zlSensitivity(),
      converter = zg204zl_sensitivity_converter,
    }),
    tuya.dp_enum(10, {
      name = "keep_time",
      emit = emit.zg204zlKeepTime(),
      converter = zg204zl_keep_time_converter,
    }),
    tuya.dp_illuminance(12, { emit = emit.illuminance(), read_only = true }),
    tuya.dp_numeric(102, {
      name = "illuminance_interval",
      emit = emit.zg204zlIlluminanceInterval(),
    }),
  },
  query_on_configure = false,
}

prepare_zg204zl(pir_model_zg_204zl, 12)
register_device_definition(pir_model_zg_204zl, ts0601_fingerprints({

  "_TZE200_3towulqd",

  "_TZE200_1ibpyhdc",

  "_TZE200_bh3n6gk8",

  "_TZE200_ttcovulf",

  "_TZE200_gjldowol",

  "_TZE200_jxyhl4eq",

  "_TZE200_qxyh4r7g",

  "_TZE200_na5qlzow",

  "_TZD200_gfng0whq",

}))





-- Z2M: _TZE200_s6hzw8g2


local pir_model_zg_204zl_illuminance_dp101 = {
  profile = "safety-motion-zg204zl-keep-illuminance-battery",
  datapoints = {
    tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
    tuya.dp_battery(4, { emit = emit.battery(), read_only = true }),
    tuya.dp_enum(9, {
      name = "sensitivity",
      emit = emit.zg204zlSensitivity(),
      converter = zg204zl_sensitivity_converter,
    }),
    tuya.dp_enum(10, {
      name = "keep_time",
      emit = emit.zg204zlKeepTime(),
      converter = zg204zl_keep_time_converter,
    }),
    tuya.dp_illuminance(101, { emit = emit.illuminance(), read_only = true }),
    tuya.dp_numeric(102, {
      name = "illuminance_interval",
      emit = emit.zg204zlIlluminanceInterval(),
    }),
  },
  query_on_configure = false,
}

prepare_zg204zl(pir_model_zg_204zl_illuminance_dp101, 101)
register_device_definition(pir_model_zg_204zl_illuminance_dp101, ts0601_fingerprints({

  "_TZE200_s6hzw8g2",

}))





-- Z2M: _TZE200_ppuj1vem (ZPIR-10) / _TZE200_oc7xqqbs (HY-SZLUMPIR)


local pir_model_zpir_10_datapoints = {
  tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
  tuya.dp_battery(4, { emit = emit.battery(), read_only = true }),
  tuya.dp_illuminance(101, { emit = emit.illuminance(), read_only = true }),
}

register_device_definition({
  profile = "safety-motion-zpir10-illuminance-battery",
  datapoints = pir_model_zpir_10_datapoints,
  query_on_configure = false,
}, ts0601_fingerprints({
  "_TZE200_ppuj1vem",
}))

register_device_definition({
  profile = "safety-motion-zpir10-illuminance-battery",
  datapoints = pir_model_zpir_10_datapoints,
  query_on_configure = false,
  respond_to_mcu_version_response = true,
}, ts0601_fingerprints({
  "_TZE200_oc7xqqbs",
}))





-- Z2M: _TZE284_tre6haif (TS0601_pir_solar)

-- Z2M 기준 DP9은 pir_sensitivity {high=0, low=1} 2단계만 지원한다.
-- family 전용 enum capability로 그대로 노출한다.


local pir_solar = {
  profile = "safety-motion-pir-solar-battery",
  datapoints = {
    tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
    tuya.dp_battery(4, { emit = emit.battery(), read_only = true }),
    tuya.dp_numeric(9, {
      name = "pir_sensitivity",
      emit = emit.tre6haifPirSensitivity(),
      converter = tre6haif_sensitivity_converter,
    }),
    tuya.dp_numeric(101, {
      name = "alarm_time",
      emit = emit.tre6haifAlarmTime(),
    }),
    tuya.dp_enum(102, {
      name = "alarm_mode",
      emit = emit.tre6haifAlarmMode(),
      converter = tre6haif_alarm_mode_converter,
    }),
  },
  query_on_configure = false,
}

register_device_definition(pir_solar, ts0601_fingerprints({
  "_TZE284_tre6haif",
}))





-- Z2M: _TZE200_auin8mzr (TS0601_motion_sensor)


local pir_legacy = {
  profile = "safety-motion-legacy-illuminance",
  datapoints = {
    tuya.dp_occupancy(1, {
      emit = emit.motion(),
      converter = converter.true_false1(),
      read_only = true,
    }),
    tuya.dp_enum(101, {
      name = "v_sensitivity",
      emit = emit.auin8mzrVSensitivity(),
      converter = auin8mzr_v_sensitivity_converter,
    }),
    tuya.dp_enum(102, {
      name = "o_sensitivity",
      emit = emit.auin8mzrOSensitivity(),
      converter = auin8mzr_o_sensitivity_converter,
    }),
    tuya.dp_numeric(103, {
      name = "vacancy_delay",
      emit = emit.auin8mzrVacancyDelay(),
    }),
    tuya.dp_enum(104, {
      name = "mode",
      emit = emit.auin8mzrMode(),
      converter = auin8mzr_mode_converter,
    }),
    tuya.dp_numeric(105, {
      name = "vacant_confirm_time",
      emit = emit.auin8mzrVacantConfirmTime(),
      read_only = true,
    }),
    tuya.dp_numeric(106, {
      name = "reference_luminance",
      emit = emit.auin8mzrReferenceLuminance(),
      read_only = true,
    }),
    tuya.dp_numeric(107, {
      name = "light_on_luminance_prefer",
      emit = emit.auin8mzrLightOnLuminance(),
    }),
    tuya.dp_numeric(108, {
      name = "light_off_luminance_prefer",
      emit = emit.auin8mzrLightOffLuminance(),
    }),
    tuya.dp_numeric(109, {
      name = "luminance_level",
      emit = emit.auin8mzrLuminanceLevel(),
      read_only = true,
    }),
    tuya.dp_enum(110, {
      name = "led_status",
      emit = emit.auin8mzrLedStatus(),
      converter = auin8mzr_led_status_converter,
    }),
  },
  magic_packet = false,
  query_on_configure = false,
}

register_device_definition(pir_legacy, ts0601_fingerprints({

  "_TZE200_auin8mzr",

}))





-- Z2M: _TZE200_seq9cm6u (TS0601_bed_presence_sensor)


local pir_bed = {
  profile = "safety-motion-bed-time-illuminance-battery",
  datapoints = {
    tuya.dp_occupancy(1, { emit = emit.motion(), read_only = true }),
    tuya.dp_battery(4, { emit = emit.battery(), read_only = true }),
    tuya.dp_enum(9, {
      name = "sensitivity",
      emit = emit.seq9cm6uSensitivity(),
      converter = seq9cm6u_sensitivity_converter,
    }),
    tuya.dp_illuminance(12, { emit = emit.illuminance(), read_only = true }),
    tuya.dp_numeric(101, {
      name = "interval_time",
      emit = emit.seq9cm6uIntervalTime(),
    }),
    dp_presence_delay_cap(102),
    dp_presence_time_cap(103),
    tuya.dp_enum(104, {
      name = "work_state",
      emit = emit.seq9cm6uWorkState(),
      converter = seq9cm6u_work_state_converter,
      read_only = true,
    }),
  },
  presence_capability_ranges = {
    presence_delay = capability_range(0, 3600, 1, "s"),
    presence_time = capability_range(0, 3600, 1, "s"),
  },
  query_on_configure = false,
}

register_device_definition(pir_bed, ts0601_fingerprints({

  "_TZE200_seq9cm6u",

}))




return {
  id = "ef00.motion.pir",
  registrations = device_definitions,
}
