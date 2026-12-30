local zcl = require "protocol.zcl"
local lumi_metering = require "contracts.helpers.lumi_metering"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local zcl_device_helpers = require "contracts.helpers.zcl"
local data_types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local device_management = require "st.zigbee.device_management"
local OnOff = require("st.zigbee.zcl.clusters").OnOff
local zigbee_constants = require "st.zigbee.constants"

local device_definitions, register_device_definition = device_helpers.definition_registry()

local function create_model_fingerprints(manufacturer, models)
  local fingerprints = {}
  for _, model in ipairs(models) do
    fingerprints[#fingerprints + 1] = device_helpers.create_fingerprint(manufacturer, model)
  end
  return fingerprints
end

local function build_plug(profile, clusters)
  return {
    profile = profile,
    zcl_clusters = clusters,
  }
end

local function bind_on_off_endpoints(endpoints, configure_reporting, explicit_endpoint)
  return function(driver, device)
    for _, endpoint in ipairs(endpoints) do
      device:send(device_management.build_bind_request(
        device,
        zcl.CLUSTER_ON_OFF,
        driver.environment_info.hub_zigbee_eui,
        endpoint
      ))
      if configure_reporting then
        zcl.configure_reporting(device, {
          cluster=OnOff.ID, attribute=OnOff.attributes.OnOff.ID,
          data_type=OnOff.attributes.OnOff.base_type, minimum_interval=0, maximum_interval=3600,
        }, endpoint, {auto_endpoint=not explicit_endpoint, defer_on_override=true})
      end
    end
  end
end

local function build_metered_strip(profile, endpoints, options)
  options = options or {}
  local clusters = {}

  for index, endpoint in ipairs(endpoints) do
    clusters[#clusters + 1] = zcl.switch({
      endpoint = endpoint,
      component = index == 1 and "main" or ("switch" .. tostring(index)),
    })
  end

  zcl_device_helpers.append_clusters(clusters,
    zcl_device_helpers.metering_clusters({
      endpoint = endpoints[1],
      include_switch = false,
      include_current = true,
      energy_scale = 100,
    })
  )

  if options.tuya_magic then
    zcl_device_helpers.append_clusters(clusters, zcl.tuya_magic_packet())
  end
  if options.power_outage_memory then
    zcl_device_helpers.append_clusters(clusters, zcl.tuya_power_outage_memory())
  end

  local definition = build_plug(profile, clusters)
  if options.bind_on_off then
    definition.configure = bind_on_off_endpoints(endpoints, options.configure_on_off_reporting, true)
  end
  return definition
end

local function build_metering_clusters(include_current)
  return zcl_device_helpers.metering_clusters({
    include_switch = true,
    include_current = include_current,
  })
end

local switch_only_plug = build_plug("plugs-switch", {
  zcl.switch(),
})

local tuya_switch_only_plug = build_plug("plugs-switch", {
  zcl.switch(),
  zcl.tuya_magic_packet(),
})
tuya_switch_only_plug.configure = bind_on_off_endpoints({ 1 }, true)

local lidl_hg06337_plug = build_plug("plugs-lidl-hg06337", {
  zcl.switch({ endpoint = 11, component = "main" }),
  zcl.tuya_magic_packet(),
  zcl.indicator_mode({ endpoint = 11 }),
})
lidl_hg06337_plug.configure = bind_on_off_endpoints({ 11 }, true, true)

local tuya_wall_outlet = build_plug("plugs-switch-child-lock", {
  zcl.switch(),
  zcl.tuya_magic_packet(),
  zcl.child_lock(),
})
tuya_wall_outlet.configure = bind_on_off_endpoints({ 1 }, true)

local tuya_option_plug = build_plug("plugs-switch-tuya-options", {
  zcl.switch(),
  zcl.tuya_magic_packet(),
  zcl.tuya_power_outage_memory(),
  zcl.indicator_mode(),
  zcl.child_lock(),
  zcl.countdown_timer(),
})
tuya_option_plug.configure = bind_on_off_endpoints({ 1 }, true)

local zemismart_zmo606_20a = build_plug("plugs-zemismart-zmo606-20a", {
  zcl.switch(),
  zcl.tuya_magic_packet(),
  zcl.indicator_mode(),
  zcl.child_lock(),
  zcl.countdown_timer(),
})
zemismart_zmo606_20a.configure = bind_on_off_endpoints({ 1 }, true)

local function bacchus_zone_state(value)
  if type(value) == "table" and type(value.is_alarm1_set) == "function" and type(value.is_alarm2_set) == "function" then
    return {
      water = value:is_alarm1_set(),
      tank = value:is_alarm2_set() and "full" or "normal",
    }
  end
  if type(value) == "table" and value.value ~= nil then
    value = value.value
  end
  if type(value) ~= "number" then
    return nil
  end
  return {
    water = value % 2 == 1,
    tank = math.floor(value / 2) % 2 == 1 and "full" or "normal",
  }
end

local function bacchus_zone_status(zb_rx)
  local body = zb_rx and zb_rx.body and zb_rx.body.zcl_body or nil
  local zone_status = body and (body.zone_status or body.zonestatus) or nil
  if zone_status == nil then
    return nil
  end
  return {
    raw_value = type(zone_status) == "table" and zone_status.value or zone_status,
    typed_value = zone_status,
  }
end

local bacchus_water_station_clusters = {}
for endpoint = 1, 5 do
  bacchus_water_station_clusters[#bacchus_water_station_clusters + 1] = zcl.switch({
    endpoint = endpoint,
    component = endpoint == 1 and "main" or ("switch" .. tostring(endpoint)),
  })
end
for endpoint = 1, 3 do
  bacchus_water_station_clusters[#bacchus_water_station_clusters + 1] = zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0xF003, {
    name = "bacchus_pump_duration",
    endpoint = endpoint,
    component = endpoint == 1 and "main" or ("switch" .. tostring(endpoint)),
    emit = emit.bacchusPumpDuration(),
    data_type = data_types.Uint16,
    write_type = data_types.Uint16,
    numeric_range = { minimum = 0, maximum = 600, step = 1 },
    read_on_configure = true,
  })
end
bacchus_water_station_clusters[#bacchus_water_station_clusters + 1] = zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0xF005, {
  name = "bacchus_beeper_on_leak",
  endpoint = 1,
  component = "main",
  emit = emit.bacchusBeeperOnLeak(),
  from_device = function(value) return value and "on" or "off" end,
  to_device = function(value) return value == "on" end,
  data_type = data_types.Boolean,
  write_type = data_types.Boolean,
  read_on_configure = true,
})
local bacchus_water_emitter = emit.water()
local bacchus_tank_full_emitter = emit.bacchusTankFull()
bacchus_water_station_clusters[#bacchus_water_station_clusters + 1] = zcl.ias_zone({
  name = "bacchus_tank_full",
  endpoint = 6,
  component = "tank",
  emit = function(device, value)
    return bacchus_water_emitter(device, value.water)
  end,
  handler = function(device, value)
    local event = bacchus_tank_full_emitter(device, value.tank)
    if event ~= nil then
      device:emit_component_event({ id = "tank" }, event)
    end
  end,
  from_device = bacchus_zone_state,
  prefer_typed_value = true,
  ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
  command_id = 0x00,
  command_extractor = bacchus_zone_status,
})

local bacchus_water_station = build_plug("plugs-bacchus-water-station", bacchus_water_station_clusters)
bacchus_water_station.configure = function(driver, device)
  bind_on_off_endpoints({ 1, 2, 3, 4, 5 }, true, true)(driver, device)
  device:send(device_management.build_bind_request(
    device,
    zcl.CLUSTER_IAS_ZONE,
    driver.environment_info.hub_zigbee_eui,
    6
  ))
end

local dual_usb_socket = build_plug("plugs-switch-2", {
  zcl.switch({
    endpoint = 1,
    component = "main",
  }),
  zcl.switch({
    endpoint = 7,
    component = "switch2",
  }),
  zcl.tuya_magic_packet(),
})
dual_usb_socket.configure = bind_on_off_endpoints({ 1, 7 })

local metered_plug = build_plug("plugs-switch-power-energy-voltage", build_metering_clusters(false))

local metered_plug_current = build_plug("plugs-switch-power-energy-voltage-current", build_metering_clusters(true))
local tuya_metered_plug_core = build_plug("plugs-switch-power-energy-voltage-current", {
  zcl.switch(),
  zcl.power(),
  zcl.energy({ scale = 100 }),
  zcl.voltage(),
  zcl.current(),
  zcl.tuya_magic_packet(),
})
tuya_metered_plug_core.configure = function(driver, device)
  for _, cluster_id in ipairs({ zcl.CLUSTER_ON_OFF, 0x0B04, 0x0702 }) do
    device:send(device_management.build_bind_request(
      device,
      cluster_id,
      driver.environment_info.hub_zigbee_eui,
      1
    ))
  end
end

local standard_power_measurement_switch = build_plug("plugs-switch-power-voltage-current", {
  zcl.switch(),
  zcl.power(),
  zcl.voltage(),
  zcl.current(),
})
standard_power_measurement_switch.configure = function(driver, device)
  for _, cluster_id in ipairs({ zcl.CLUSTER_ON_OFF, 0x0B04 }) do
    device:send(device_management.build_bind_request(
      device,
      cluster_id,
      driver.environment_info.hub_zigbee_eui,
      1
    ))
  end
end
local switch_power_energy = build_plug("switch-power-energy", {
  zcl.switch(),
  zcl.power(),
  zcl.energy(),
})
local smart_cable_power_energy = build_plug("switches-switch-1-power-energy-voltage-current",
  zcl_device_helpers.metering_clusters({
    endpoint = 2,
    switch_component = "main",
    include_current = true,
  })
)
local wp30_power_strip = build_metered_strip("plugs-wp30-power-strip", { 1, 2, 3 }, {
  tuya_magic = true,
  power_outage_memory = true,
  bind_on_off = true,
  configure_on_off_reporting = true,
})

local function lookup_from_device(values)
  return function(value)
    if type(value) == "table" then value = value.value end
    return values[value]
  end
end

local function lookup_to_device(values)
  return function(value)
    return values[value]
  end
end

local function a11z_enum_mapping(name, endpoint, component, cluster_id, attribute_id, emitter, from_values, to_values)
  return zcl.cluster_attribute(cluster_id, attribute_id, {
    name = name,
    endpoint = endpoint,
    component = component,
    emit = emitter,
    from_device = lookup_from_device(from_values),
    to_device = lookup_to_device(to_values),
    data_type = data_types.Enum8,
    write_type = data_types.Enum8,
    read_on_configure = true,
  })
end

local function build_ts011f_plug1(profile, include_button_type)
  local definition = build_plug(profile, {
    zcl.switch(),
    zcl.power(),
    zcl.energy({ scale = 100 }),
    zcl.voltage(),
    zcl.current(),
    zcl.tuya_magic_packet(),
    a11z_enum_mapping("ts011f_plug1_power_outage_memory", 1, "main", zcl.CLUSTER_ON_OFF, 0x8002,
      emit.ts011fPlug1PowerOutageMemory(), { [0] = "off", [1] = "on", [2] = "restore" }, { off = 0, on = 1, restore = 2 }),
    a11z_enum_mapping("ts011f_plug1_indicator_mode", 1, "main", zcl.CLUSTER_ON_OFF, 0x8001,
      emit.ts011fPlug1IndicatorMode(), { [0] = "off", [1] = "off_on", [2] = "on_off", [3] = "on" }, { off = 0, off_on = 1, on_off = 2, on = 3 }),
    zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x8000, {
      name = "ts011f_plug1_child_lock", endpoint = 1, component = "main",
      emit = emit.ts011fPlug1ChildLock(), data_type = data_types.Boolean, write_type = data_types.Boolean,
      from_device = function(value) return value and "on" or "off" end,
      to_device = function(value) return value == "on" end, read_on_configure = true,
    }),
    zcl.countdown_timer({ name = "ts011f_plug1_countdown", endpoint = 1, component = "main", emit = emit.ts011fPlug1Countdown() }),
  })
  if include_button_type then
    zcl_device_helpers.append_clusters(definition.zcl_clusters,
      a11z_enum_mapping("ts011f_plug1_switch_type_button", 1, "main", 0xE001, 0xD030,
        emit.ts011fPlug1SwitchTypeButton(), { [0] = "release", [1] = "press" }, { release = 0, press = 1 })
    )
  end
  definition.configure = tuya_metered_plug_core.configure
  return definition
end

local ts011f_plug1 = build_ts011f_plug1("plugs-switch-power-energy-voltage-current-ts011f-plug1", true)
local ts011f_plug1_no_button = build_ts011f_plug1("plugs-switch-power-energy-voltage-current-ts011f-plug1-no-button", false)

local nous_a6z_button_type = a11z_enum_mapping("nous_a6z_button_type", 1, "main", 0xE001, 0xD030,
  emit.nousA6zButtonType(), {[0]="release", [1]="press"}, {release=0, press=1})
nous_a6z_button_type.sender = function(device, mapping, value, context)
  local encoded = mapping.to_device(value)
  if encoded == nil then return false end
  local request = cluster_base.write_attribute(device, data_types.ClusterId(0xE001),
    data_types.AttributeId(0xD030), data_types.Enum8(encoded))
  request.body.zcl_header.frame_ctrl:set_disable_default_response()
  device:send(request:to_endpoint(context.endpoint or 1))
  return true
end

local nous_a6z = build_plug("plugs-nous-a6z", {
  zcl.switch({endpoint=1, configure_reporting=false}),
  zcl.power({endpoint=1, read_only=true, poll_interval=false,
    minimum_interval=5, maximum_interval=3600, reportable_change=10}),
  zcl.energy({endpoint=1, read_only=true, poll_interval=false, scale=100, ignore_reported_scaler=true,
    minimum_interval=5, maximum_interval=3600, reportable_change=257}),
  zcl.voltage({endpoint=1, read_only=true, poll_interval=false,
    minimum_interval=5, maximum_interval=3600, reportable_change=5}),
  zcl.current({endpoint=1, read_only=true, poll_interval=false, ignore_reported_scaler=true,
    minimum_interval=5, maximum_interval=3600, reportable_change=50}),
  zcl.tuya_magic_packet(),
  a11z_enum_mapping("nous_a6z_power_memory", 1, "main", zcl.CLUSTER_ON_OFF, 0x8002,
    emit.nousA6zPowerMemory(), {[0]="off", [1]="on", [2]="restore"}, {off=0, on=1, restore=2}),
  a11z_enum_mapping("nous_a6z_indicator", 1, "main", zcl.CLUSTER_ON_OFF, 0x8001,
    emit.nousA6zIndicator(), {[0]="off", [1]="off_on", [2]="on_off", [3]="on"}, {off=0, off_on=1, on_off=2, on=3}),
  zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x8000, {
    name="nous_a6z_child_lock", endpoint=1, emit=emit.nousA6zChildLock(),
    data_type=data_types.Boolean, write_type=data_types.Boolean, read_on_configure=true,
    from_device=function(value) return value and "on" or "off" end,
    to_device=function(value) return value == "on" end,
  }),
  zcl.countdown_timer({name="nous_a6z_countdown", endpoint=1, emit=emit.nousA6zCountdown(),
    from_device=function(value, _, context)
      local rx = context.zb_rx
      for _, record in ipairs(rx and rx.body.zcl_body.attr_records or {}) do
        if record.attr_id.value == 0x4002 and (not record.status or record.status.value == 0)
            and record.data_type and record.data_type.value == 0x21 and record.data then return nil end
      end
      return value
    end,
    to_device=function(value)
      if type(value) ~= "number" or value % 1 ~= 0 or value < 0 or value > 43200 then return nil end
      return string.pack("<BI2I2", 0, value, value)
    end}),
  zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4002, {
    name="nous_a6z_off_wait_time", endpoint=1, read_only=true,
    data_type=data_types.Uint16, read_on_configure=true, emit=emit.nousA6zCountdown(),
  }),
  nous_a6z_button_type,
  zcl.cluster_attribute(0x0003, 0, {
    name="nous_a6z_identify", endpoint=1, write_only=true, tx_command_id=0,
    to_device=function(value)
      if type(value) ~= "number" or value % 1 ~= 0 or value < 1 or value > 30 then return nil end
      return string.pack("<I2", value)
    end,
  }),
})
for _, mapping in ipairs(nous_a6z.zcl_clusters) do mapping.suppress_optimistic_state = true end
nous_a6z.configure = tuya_metered_plug_core.configure
nous_a6z.capability_commands = {
  {capability_id="concertmirror08464.nousA6zCountdown", command_name="setCountdown",
    mapping_name="nous_a6z_countdown", argument_name="countdown"},
  {capability_id="concertmirror08464.nousA6zIdentify", command_name="identify",
    mapping_name="nous_a6z_identify", value=3},
  {capability_id="concertmirror08464.nousA6zIdentify", command_name="setIdentifyTime",
    mapping_name="nous_a6z_identify", argument_name="identifyTime"},
}

local function a11z_identify_sender(device, _, value, context)
  if value ~= "identify" then
    return false
  end

  return zcl.send_raw_cluster_command(
    device,
    0x0003,
    0x00,
    string.char(0x03, 0x00),
    context.endpoint or 1
  )
end

local a11z_power_strip = build_metered_strip("plugs-nous-a11z", { 1, 2, 3 })
zcl_device_helpers.append_clusters(a11z_power_strip.zcl_clusters, zcl.tuya_magic_packet())

for index, endpoint in ipairs({ 1, 2, 3 }) do
  local component = index == 1 and "main" or ("switch" .. tostring(index))
  zcl_device_helpers.append_clusters(a11z_power_strip.zcl_clusters,
    a11z_enum_mapping(
      "nous_a11z_power_on_behavior",
      endpoint,
      component,
      0xE001,
      0xD010,
      emit.nousA11zPowerBehavior(),
      { [0] = "off", [1] = "on", [2] = "previous" },
      { off = 0, on = 1, previous = 2 }
    ),
    zcl.countdown_timer({
      name = "nous_a11z_countdown",
      endpoint = endpoint,
      component = component,
      emit = emit.nousA11zCountdown(),
    })
  )
end

zcl_device_helpers.append_clusters(a11z_power_strip.zcl_clusters,
  a11z_enum_mapping(
    "nous_a11z_indicator_mode",
    1,
    "main",
    zcl.CLUSTER_ON_OFF,
    0x8001,
    emit.nousA11zIndicatorMode(),
    { [0] = "off", [1] = "off_on", [2] = "on_off", [3] = "on" },
    { off = 0, off_on = 1, on_off = 2, on = 3 }
  ),
  zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x8000, {
    name = "nous_a11z_child_lock",
    endpoint = 1,
    component = "main",
    emit = emit.nousA11zChildLock(),
    from_device = function(value) return value and "on" or "off" end,
    to_device = function(value) return value == "on" end,
    data_type = data_types.Boolean,
    write_type = data_types.Boolean,
    read_on_configure = true,
  }),
  a11z_enum_mapping(
    "nous_a11z_switch_type",
    1,
    "main",
    0xE001,
    0xD030,
    emit.nousA11zSwitchType(),
    { [0] = "release", [1] = "press" },
    { release = 0, press = 1 }
  ),
  zcl.cluster_attribute(0x0003, nil, {
    name = "nous_a11z_identify",
    endpoint = 1,
    component = "main",
    write_only = true,
    enum_values = { "identify" },
    sender = a11z_identify_sender,
  })
)


register_device_definition(tuya_switch_only_plug, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_oiymh3qu",
}))

register_device_definition(tuya_switch_only_plug, device_helpers.create_fingerprints("TS0101", {
  "_TZ3000_pnzfdr9y",
  "_TYZB01_ijihzffk",
}))

-- The WOOX definitions use legacy EF00 reports in addition to On/Off. Their
-- datapoint datatype is not documented by Z2M, so only the verified core
-- switch contract is exposed until an exact payload log is available.
register_device_definition(switch_only_plug, device_helpers.create_fingerprints("TS0101", {
  "_TZ3210_eymunffl",
  "_TZ3210_tfxwxklq",
  "_TZ3210_2dfy6tol",
}))

register_device_definition(dual_usb_socket, device_helpers.create_fingerprints("TS0108", {
  "_TYZB01_7yidyqxd",
}))

register_device_definition(tuya_wall_outlet, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_wxtp7c5y",
  "_TYZB01_mtunwanm",
}))

register_device_definition(tuya_option_plug, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_hyfvrar3",
  "_TZ3000_v1pdxuqq",
  "_TZ3000_8a833yls",
  "_TZ3000_bfn1w0mm",
  "_TZ3000_nzkqcvvs",
  "_TZ3000_rtcrrvia",
  "_TZ3000_ysiog9xi",
  "_TZ3000_o1jzcxou",
  "_TZ3000_bd5rxyna",
  "_TZ3210_nhqka112",
  "_TZ3000_uyrhiafs",
}))

register_device_definition(tuya_switch_only_plug, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_8fdayfch",
  "_TZ3000_1hwjutgo",
  "_TZ3000_lnggrqqi",
  "_TZ3000_tvuarksa",
}))

register_device_definition(lidl_hg06337_plug, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_00mk2xzy",
  "_TZ3000_upjrsxh1",
  "_TZ3000_plyvnuf5",
  "_TZ3000_wamqdr3f",
}))

register_device_definition(zemismart_zmo606_20a, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_b1q8kwmh",
}))

register_device_definition(bacchus_water_station, {
  device_helpers.create_fingerprint("Bacchus", "Water_Station"),
  device_helpers.create_fingerprint("Bacchus", "Water_Station.Modkam"),
})

register_device_definition(tuya_metered_plug_core, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_ko6v90pg",
  "_TZ3008_1a8m8wd6",
  "_TZ3008_reatplte",
  "_TZ3210_2putqrmw",
  "_TZ3210_2uollq9d",
  "_TZ3210_4ux0ondb",
  "_TZ3210_zifx0xoj",
  "_TZ3000_4ux0ondb",
  "_TZ3000_b28wrpvx",
  "_TZ3000_2uollq9d",
  "_TZ3000_cehuw1lw",
  "_TZ3000_9ni6xxld",
  "_TZ3210_5ct6e7ye",
  "_TZ3000_2putqrmw",
  "_TZ3000_ksw8qtmt",
  "_TZ3000_yujkchbz",
  "_TZ3000_ss98ec5d",
  "_TZ3000_y4ona9me",
  "_TZ3000_266azbg3",
  "_TZ3000_3ias4w4o",
  "_TZ3210_ddigca5n",
  "_TZ3210_rwmitwj4",
  "_TZ3000_gjnozsaz",
  "_TZ3210_jlf1nepw",
  "_TZ3000_cjrngdr3",
  "_TZ3210_cjrngdr3",
  "_TZ3000_amdymr7l",
  "_TZ3000_zloso4jk",
}))

register_device_definition(ts011f_plug1, device_helpers.create_fingerprints("TS011F", {
  "_TZ3008_tary5dvv",
  "_TZ3210_iooniers",
  "_TZ3008_iooniers",
  "_TZ3008_xvfd3nkp",
  "_TZ3008_qziabvzj",
  "_TZ3210_w0qqde0g",
  "_TZ3000_npg02xft",
}))

register_device_definition(ts011f_plug1_no_button, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_w0qqde0g",
}))

register_device_definition(tuya_metered_plug_core, {
  -- Raw table preserves the two trailing spaces reported by this exact fingerprint.
  { manufacturer = "AOYAN  ", model = "TS011F" },
})

register_device_definition(lumi_metering.adapt(metered_plug, false, "plugs-lumi-metering"), {
  device_helpers.create_fingerprint("LUMI", "lumi.ctrl_86plug"),
  device_helpers.create_fingerprint("LUMI", "lumi.ctrl_86plug.aq1"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug.aq1"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug.mitw01"),
})

register_device_definition(lumi_metering.adapt(metered_plug_current, true, "plugs-lumi-metering-current"), {
  device_helpers.create_fingerprint("LUMI", "lumi.plug.aeu001"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug.macn01"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug.maus01"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug.mmeu01"),
  device_helpers.create_fingerprint("LUMI", "lumi.plug.sacn02"),
})

register_device_definition(smart_cable_power_energy, {
  device_helpers.create_fingerprint("frient A/S", "SMRZB-153"),
})

register_device_definition(switch_power_energy, {
  device_helpers.create_fingerprint("Schneider Electric", "SMARTPLUG/1"),
})

register_device_definition(tuya_metered_plug_core, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_3uimvkn6",
  "_TZ3000_j1v25l17",
  "_TZ3000_ynmowqk2",
  "_TZ3000_0yxeawjt",
}))

register_device_definition(standard_power_measurement_switch, {
  device_helpers.create_fingerprint("AduroSmart ERIA", "ONOFF_METER_RELAY"),
  device_helpers.create_fingerprint("HEIMAN", "SmartPlug-N"),
})

register_device_definition(switch_only_plug, {
  device_helpers.create_fingerprint("Third Reality, Inc", "3RSP019BZ"),
})

register_device_definition(metered_plug_current, {
  device_helpers.create_fingerprint("Third Reality, Inc", "3RSP02028BZ"),
  device_helpers.create_fingerprint("Third Reality, Inc", "3RSPE01044BZ"),
})

register_device_definition(metered_plug_current, {
  device_helpers.create_fingerprint("Heiman", "SmartPlug"),
  device_helpers.create_fingerprint("HEIMAN", "SmartPlug"),
  device_helpers.create_fingerprint("HEIMAN", "SmartPlug-EF-3.0"),
})

register_device_definition(switch_only_plug, create_model_fingerprints("LEDVANCE", {
  "Outdoor Plug",
  "PLUG COMPACT EU T",
  "PLUG OUTDOOR EU T",
  "Plug Value",
}))

register_device_definition(metered_plug_current, create_model_fingerprints("LEDVANCE", {
  "PLUG COMPACT OUTDOOR EU EM T",
  "PLUG COMPACT EU EM T",
}))

register_device_definition(switch_only_plug, create_model_fingerprints("OSRAM", {
  "Plug 01",
  "Plug Z3",
}))

register_device_definition(wp30_power_strip, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_c7nc9w3c",
  "_TZ3210_c7nc9w3c",
}))

register_device_definition(a11z_power_strip, device_helpers.create_fingerprints("TS011F", {
  "_TZ3210_6cmeijtd",
}))

local function load_retail_plug_registrations()
  local retail_device_helpers = require "contracts.helpers.family"
  local retail_zcl_device_helpers = require "contracts.helpers.zcl"

  local registrations, register = retail_device_helpers.definition_registry()
  local retail_metered_plug = {
    profile = "plugs-switch-power-energy-voltage",
    zcl_clusters = retail_zcl_device_helpers.metering_clusters({
      include_switch = true,
      include_current = false,
    }),
  }

  local sonoff_metered_plug = {
    profile = "plugs-switch-power-energy-voltage",
    zcl_clusters = retail_zcl_device_helpers.metering_clusters({ include_switch = true }),
  }
  for _, mapping in ipairs(sonoff_metered_plug.zcl_clusters) do
    if mapping.name == "power" or mapping.name == "voltage" then
      mapping.cluster_id = 0xFC11
      mapping.attribute_id = mapping.name == "power" and 0x7006 or 0x7005
      mapping.endpoint = 1
      mapping.data_type = data_types.Uint32
      mapping.scale = 1000
      mapping.read_only = true
      mapping.ignore_reported_scaler = true
      if mapping.name == "power" then
        mapping.from_device = function(value, device)
          return device:get_latest_state("main", "switch", "switch") == "on" and value or 0
        end
      end
    end
  end
  register(sonoff_metered_plug, {
    retail_device_helpers.create_fingerprint("SONOFF", "S60ZBTPG"),
  })

  register(retail_metered_plug, {
    retail_device_helpers.create_fingerprint("Innr", "SP 242"),
    retail_device_helpers.create_fingerprint("Innr", "SP 244"),
  })

  return registrations
end

for _, registration in ipairs(load_retail_plug_registrations()) do
  device_definitions[#device_definitions + 1] = registration
end

local tuya_metered_plug_no_reporting = build_plug("plugs-switch-power-energy-voltage-current", {
  zcl.switch(),
  zcl.power({ configure_reporting = false }),
  zcl.energy({ scale = 100 }),
  zcl.voltage({ configure_reporting = false }),
  zcl.current({ configure_reporting = false }),
  zcl.tuya_magic_packet(),
})
register_device_definition(tuya_metered_plug_no_reporting, {
  device_helpers.create_fingerprint("_TZ3000_okaz9tjs", "TS011F"),
})

local tuya_metered_plug_no_power_reporting = build_plug("plugs-switch-power-energy-voltage-current", {
  zcl.switch(),
  zcl.power({ configure_reporting = false }),
  zcl.energy({ scale = 100 }),
  zcl.voltage(),
  zcl.current(),
  zcl.tuya_magic_packet(),
})
register_device_definition(tuya_metered_plug_no_power_reporting, device_helpers.create_fingerprints("TS011F", {
  "_TZ3000_ww6drja5",
  "Zbeacon",
  "_TZ3000_cicwjqth",
}))

local hg06620_countdown_emit = emit.hg06620Countdown()

local function hg06620_countdown_frame(_, _, context)
  local frame = context.zb_rx
  if frame.__hg06620_countdown ~= nil then
    return frame.__hg06620_countdown
  end

  local on_time, off_wait_time
  for _, record in ipairs(frame.body.zcl_body.attr_records) do
    local value = record.data and record.data.value
    if (record.status == nil or record.status.value == 0) and
        type(value) == "number" and value >= 0 and value <= 65535 and value % 1 == 0 then
      if record.attr_id.value == 0x4001 then
        on_time = value
      elseif record.attr_id.value == 0x4002 then
        off_wait_time = value
      end
    end
  end

  local result = { value = off_wait_time ~= nil and off_wait_time or on_time }
  frame.__hg06620_countdown = result
  return result
end

local function hg06620_emit_frame(device, frame)
  if frame.value == nil or frame.emitted then
    return nil
  end
  frame.emitted = true
  return hg06620_countdown_emit(device, frame.value)
end

local function hg06620_countdown_to_device(value)
  if type(value) ~= "number" or value < 0 or value > 43200 or value % 1 ~= 0 then
    return nil
  end
  return { 0, value, value }
end

local function hg06620_switch_sender(device, _, value)
  if type(value) ~= "boolean" then
    return false
  end
  local command = value and OnOff.server.commands.On or OnOff.server.commands.Off
  device:send(command(device):to_endpoint(1))
  local event = hg06620_countdown_emit(device, 0)
  if event ~= nil then
    device:emit_event_for_endpoint(1, event)
  end
  return true
end

local lidl_hg06620_plug = build_plug("plugs-lidl-hg06620", {
  zcl.switch({
    endpoint = 1,
    component = "main",
    minimum_interval = 0,
    maximum_interval = 3600,
    reporting_defaults = { key = "zr00060000auto", minimum_interval = 0, maximum_interval = 3600 },
    sender = hg06620_switch_sender,
  }),
  zcl.tuya_magic_packet(),
  zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4001, {
    name = "hg06620_countdown",
    endpoint = 1,
    component = "main",
    data_type = data_types.Uint16,
    from_device = hg06620_countdown_frame,
    emit = hg06620_emit_frame,
    tx_command_id = 0x42,
    to_device = hg06620_countdown_to_device,
    suppress_optimistic_state = true,
    read_on_configure = false,
    read_on_refresh = true,
  }),
  zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4002, {
    name = "hg06620_countdown_offwait_rx",
    endpoint = 1,
    component = "main",
    data_type = data_types.Uint16,
    from_device = hg06620_countdown_frame,
    emit = hg06620_emit_frame,
    read_only = true,
    read_on_configure = false,
    read_on_refresh = false,
  }),
})
-- Keep the legacy reporting key; this mapping's nested defaults skip generic bind/send.
lidl_hg06620_plug.configure = function(driver, device)
  bind_on_off_endpoints({ 1 })(driver, device)
  zcl.configure_reporting(device, {
    cluster = OnOff.ID,
    attribute = OnOff.attributes.OnOff.ID,
    data_type = OnOff.attributes.OnOff.base_type,
    minimum_interval = 0,
    maximum_interval = 3600,
  }, 1, { auto_endpoint = true })
end
lidl_hg06620_plug.time_start = "off"
register_device_definition(lidl_hg06620_plug, device_helpers.create_fingerprints("TS0101", {
  "_TZ3000_br3laukf",
}))

register_device_definition(nous_a6z, device_helpers.create_fingerprints("TS011F", {"_TZ3008_avdpejns"}))

local function somfy_metering_received(value,device)
  if not device:get_field("__somfy_plug_duplicate") then return value end
end
local somfy_metered_plug = {
  profile="plugs-somfy-metering",magic_packet=false,
  initial_custom_state_query=false,
  component_to_endpoint=function() return 12 end,
  endpoint_to_component=function() return "main" end,
  parent_refresh=function(device) zcl.read_attribute(device,6,0,12) end,
  zcl_clusters={
    zcl.switch({endpoint=12,component="main",read_on_configure=false,suppress_optimistic_state=true,
      configure_reporting=false,reporting_defaults={minimum_interval=1,maximum_interval=3600}}),
    zcl.cluster_attribute(0x0702,0x0400,{name="power",endpoint=12,component="main",read_only=true,
      data_type=data_types.Int24,emit=emit.power(),metering_kind="demand",read_on_configure=false,from_device=somfy_metering_received,
      reporting_defaults={minimum_interval=5,maximum_interval=3600,reportable_change=1}}),
    zcl.cluster_attribute(0x0702,0,{name="energy",endpoint=12,component="main",read_only=true,
      data_type=data_types.Uint48,emit=emit.energy(),metering_kind="summation",read_on_configure=false,from_device=somfy_metering_received,
      reporting_defaults={minimum_interval=5,maximum_interval=3600,reportable_change=257}}),
    zcl.cluster_attribute(0x0702,1,{name="produced_energy",endpoint=12,component="export",read_only=true,
      data_type=data_types.Uint48,emit=emit.energy(),metering_kind="summation",read_on_configure=false,from_device=somfy_metering_received,
      reporting_defaults={minimum_interval=5,maximum_interval=3600,reportable_change=257}}),
  },
}
somfy_metered_plug.configure=function(driver,device)
  for _,cluster in ipairs({0,3,6,0x0702}) do
    zcl.bind_cluster(device,cluster,driver.environment_info.hub_zigbee_eui,12)
  end
  for _,mapping in ipairs(somfy_metered_plug.zcl_clusters) do
    local meta=zcl.mapping_meta(mapping)
    local defaults=meta.reporting_defaults
    zcl.configure_reporting(device,{cluster=meta.cluster_id,attribute=meta.attribute_id,data_type=meta.data_type,
      minimum_interval=defaults.minimum_interval,maximum_interval=defaults.maximum_interval,
      reportable_change=defaults.reportable_change},12,{defer_on_override=true})
  end
end
somfy_metered_plug.zigbee_message_handler=function(device,rx)
  local header=rx.body.zcl_header
  device:set_field("__somfy_plug_duplicate",false,{persist=false})
  if rx.address_header.src_endpoint.value~=12 or rx.address_header.cluster.value~=0x0702
    or header.frame_ctrl:is_cluster_specific_set() or header.frame_ctrl:is_mfg_specific_set()
    or (header.cmd.value~=1 and header.cmd.value~=10) then return end
  device:set_field("__somfy_plug_duplicate",zcl_device_helpers.duplicate_transaction(device,12,header.seqno.value,
    "__somfy_plug_transactions"),{persist=false})
  -- Herdsman updates all cluster attributes before fz.metering sees this frame.
  for _,record in ipairs(rx.body.zcl_body.attr_records or {}) do
    local id=record.attr_id.value
    if (id==0x0301 or id==0x0302) and record.data and (not record.status or record.status.value==0) then
      zcl.handle_internal_attribute(device,0x0702,id,record.data,{endpoint=12,zcl_clusters=somfy_metered_plug.zcl_clusters})
    end
  end
end

register_device_definition(somfy_metered_plug, {device_helpers.create_fingerprint("SOMFY", "1822647")})

register_device_definition(metered_plug_current, {
  device_helpers.create_fingerprint("LUMI", "lumi.plug.maeu01"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-zvs"},
  {2, "rpt-zvs"},
  {3, "rpt-zvs"},
  {4, "rpt-zef", {zr000600001 = "Switch", zr000600007 = "SwitchTwo"}},
  {5, "rpt-tpg"},
  {6, "rpt-tct"},
  {7, "rpt-zvs"},
  {8, "rpt-tqr"},
  {9, "rpt-tcp"},
  {10, "rpt-wzp", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree", zr000600004 = "SwitchFour", zr000600005 = "SwitchFive"}},
  {11, "rpt-tcb"},
  {12, "rpt-txn"},
  {13, "rpt-trp"},
  {14, "rpt-tcb"},
  {15, "rpt-lsuxk"},
  {16, "rpt-tpp"},
  {17, "rpt-sho"},
  {18, "rpt-sbv"},
  {19, "rpt-tcb"},
  {20, "rpt-ogk"},
  {21, "rpt-zvs"},
  {22, "rpt-tcb"},
  {23, "rpt-tcb"},
  {24, "rpt-zvs"},
  {25, "rpt-tcb"},
  {26, "rpt-zvs"},
  {27, "rpt-txa", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree"}},
  {28, "rpt-ttq", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree"}},
  {29, "rpt-lsuxk"},
  {30, "rpt-lsu"},
  {31, "rpt-tpp"},
  {32, "rpt-tzo"},
  {33, "rpt-toma"},
  {34, "rpt-txe"},
  {35, "rpt-zay"},
  {36, "rpt-tcb"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.plugs",
  registrations = device_definitions,
}
