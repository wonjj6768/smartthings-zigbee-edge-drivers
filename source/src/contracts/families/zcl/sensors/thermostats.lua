local DANFOSS = "Danfoss"
local zcl = require "protocol.zcl"
local device_helpers = require "contracts.helpers.family"
local fp = device_helpers.create_fingerprint
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"

local device_definitions, register = device_helpers.definition_registry()

local function build_thermostat(profile, options)
  options = options or {}
  local function mapping_options()
    return {
      endpoint = options.endpoint,
      component = options.component,
    }
  end
  local clusters = {
    options.temperature_measurement == true and zcl.temperature(mapping_options()) or zcl.local_temperature(mapping_options()),
    zcl.heating_setpoint(mapping_options()),
    options.operating_state or zcl.thermostat_operating_state(mapping_options()),
  }

  if options.system_mode ~= false then
    clusters[#clusters + 1] = zcl.system_mode(mapping_options())
  end

  if options.cooling == true then
    clusters[#clusters + 1] = zcl.cooling_setpoint(mapping_options())
  end

  if options.fan == true then
    clusters[#clusters + 1] = zcl.fan_mode(mapping_options())
  end

  if options.battery == true then
    clusters[#clusters + 1] = zcl.battery({
      endpoint = options.endpoint,
      component = options.component,
      scale = options.battery_scale,
    })
  end

  if options.battery_voltage == true then
    clusters[#clusters + 1] = zcl.battery_voltage(mapping_options())
  end

  if options.humidity == true then
    clusters[#clusters + 1] = zcl.humidity(mapping_options())
  end

  if options.power == true then
    clusters[#clusters + 1] = zcl.power()
  end

  if options.energy == true then
    clusters[#clusters + 1] = zcl.energy()
  end

  if options.current == true then
    clusters[#clusters + 1] = zcl.current()
  end

  return {
    profile = profile,
    zcl_clusters = clusters,
  }
end

local thermostat = build_thermostat("thermostats-thermostat")
local function demand_operating_state()
  return zcl.cluster_attribute(0x0201, 0x0008, {
    name = "thermostat_operating_state", data_type = data_types.Uint8, read_only = true,
    read_on_configure = true, minimum_interval = 1, maximum_interval = 300, reportable_change = 1,
    from_device = function(value) return value >= 10 and "heating" or "idle" end,
    emit = function(_, value) return capabilities.thermostatOperatingState.thermostatOperatingState(value) end,
  })
end
local thermostat_battery = build_thermostat("thermostats-thermostat-battery", {
  battery = true, operating_state = demand_operating_state(),
})
local function danfoss_endpoint(device) return device:get_endpoint(0x0201) end
local danfoss_icon = build_thermostat("thermostats-thermostat-battery", {
  battery = true, endpoint = danfoss_endpoint, component = "main",
  operating_state = zcl.cluster_attribute(0x0201, 0x4110, {
    name = "thermostat_operating_state", endpoint = danfoss_endpoint, component = "main",
    mfg_code = 0x1246, data_type = data_types.Enum8, read_only = true,
    read_on_configure = true, minimum_interval = 1, maximum_interval = 300,
    from_device = function(value) return value == 1 and "heating" or "idle" end,
    emit = function(_, value) return capabilities.thermostatOperatingState.thermostatOperatingState(value) end,
  }),
})
danfoss_icon.component_to_endpoint = function(device, component)
  if component == "main" then return danfoss_endpoint(device) end
end
local centralite_thermostat = build_thermostat("thermostats-centralite-thermostat", {
  battery = true,
  cooling = true,
  fan = true,
})
 for _, mapping in ipairs(centralite_thermostat.zcl_clusters) do
  if mapping.name == "fan_mode" then
    mapping.emit = function(_, value)
      return capabilities.airConditionerFanMode.fanMode(value)
    end
  end
end
centralite_thermostat.capability_commands = {
  { capability_id = "airConditionerFanMode", command_name = "setFanMode", mapping_name = "fan_mode", argument_name = "fanMode" },
}
centralite_thermostat.runtime_start = function(device)
  device:emit_component_event({ id = "main" }, capabilities.airConditionerFanMode.supportedAcFanModes(
    { "auto", "on" }, { visibility = { displayed = false } }
  ))
end local schneider_room_thermostat = build_thermostat("thermostats-schneider-room-thermostat-pending", {
  battery = true,
  battery_scale = 1,
  battery_voltage = true,
  humidity = true,
  system_mode = false,
  temperature_measurement = true,
})
local ecozy_thermostat = build_thermostat("thermostats-ecozy-thermostat", {
  battery = true,
  endpoint = 3,
})
ecozy_thermostat.thermostat_supported_modes = { "off", "auto", "heat" }
ecozy_thermostat.heating_setpoint_range = { minimum = 7, maximum = 30, step = 1, unit = "C" }
ecozy_thermostat.runtime_start = function(device)
  device:emit_component_event(
    { id = "main" },
    capabilities.thermostatMode.supportedThermostatModes(
      ecozy_thermostat.thermostat_supported_modes,
      { visibility = { displayed = false } }
    )
  )
  device:emit_component_event(
    { id = "main" },
    capabilities.thermostatHeatingSetpoint.heatingSetpointRange({
      value = {
        minimum = ecozy_thermostat.heating_setpoint_range.minimum,
        maximum = ecozy_thermostat.heating_setpoint_range.maximum,
        step = ecozy_thermostat.heating_setpoint_range.step,
      },
      unit = ecozy_thermostat.heating_setpoint_range.unit,
    })
  )
end
ecozy_thermostat.zcl_clusters[#ecozy_thermostat.zcl_clusters + 1] = zcl.local_temperature_calibration({ endpoint = 3 })
ecozy_thermostat.zcl_clusters[#ecozy_thermostat.zcl_clusters + 1] = zcl.pi_heating_demand({ endpoint = 3 })
local namron_edge_thermostat = build_thermostat("thermostats-thermostat-humidity-power-energy-current", {
  humidity = true,
  power = true,
  energy = true,
  current = true,
})
local schneider_heating_thermostat = {
  profile = "thermostats-schneider-heating-power-energy-pending",
  zcl_clusters = {
    zcl.local_temperature({ endpoint = 1 }),
    zcl.heating_setpoint({ endpoint = 1 }),
    zcl.thermostat_operating_state({ endpoint = 1 }),
    zcl.system_mode({ endpoint = 1 }),
    zcl.power({ endpoint = 2 }),
    zcl.energy({ endpoint = 2 }),
  },
}
do
  local power = schneider_heating_thermostat.zcl_clusters[5]
  power.cluster_id = 0x0702
  power.attribute_id = 0x0400
  power.data_type = data_types.Int24
  power.ignore_reported_scaler = true
  power.from_device = function(value, device, context)
    return zcl.scale_mapping_value(device, nil, value, { metering_kind = "demand" }, context)
  end
end
local salus_fcu_thermostat = build_thermostat("thermostats-fcu-thermostat", { endpoint = 9, component = "main", fan = true })
local hive_dual_thermostat = {
  profile = "thermostats-hive-dual-thermostat-pending",
  zcl_clusters = {},
}
for _, endpoint in ipairs({ 5, 6 }) do
  local component = endpoint == 5 and "main" or "water"
  for _, mapping in ipairs(build_thermostat("unused", {
    endpoint = endpoint,
    component = component,
  }).zcl_clusters) do
    hive_dual_thermostat.zcl_clusters[#hive_dual_thermostat.zcl_clusters + 1] = mapping
  end
end

-- SPZB0001's thermostat SystemMode stays HEAT; HostFlags controls forced off.
-- SmartThings heat means normal setpoint control (ZHC auto), not boost.
local EURO_FLAGS, EURO_PENDING = 'eurotronic:host_flags', 'eurotronic:pending_mode'
local euro_base = require 'st.zigbee.cluster_base'
local function euro_read_flags(device)
  return device:send(euro_base.read_manufacturer_specific_attribute(device, 0x0201, 0x4008, 0x1037)) ~= false
end
local function euro_write_mode(device, mode, flags)
  local value = (flags & 0x82) | 0x01 | (mode == 'off' and 0x20 or 0x10)
  if device:send(euro_base.write_manufacturer_specific_attribute(
    device, 0x0201, 0x4008, 0x1037, data_types.Uint24, value)) == false then return false end
  euro_read_flags(device)
  return true
end
thermostat_battery.zcl_clusters[4] = zcl.cluster_attribute(0x0201, 0x4008, {
  name = 'system_mode', data_type = data_types.Uint24, mfg_code = 0x1037,
  read_on_configure = true, configure_reporting = false,
  suppress_optimistic_state = true,
  from_device = function(value, device)
    device:set_field(EURO_FLAGS, value)
    local pending = device:get_field(EURO_PENDING)
    if pending and euro_write_mode(device, pending, value) then device:set_field(EURO_PENDING, nil) end
    return (value & 0x30) ~= 0 and 'off' or 'heat'
  end,
  sender = function(device, _, mode)
    if mode ~= 'off' and mode ~= 'heat' and mode ~= 'auto' then return false end
    local flags = device:get_field(EURO_FLAGS)
    if flags == nil then
      device:set_field(EURO_PENDING, mode)
      return euro_read_flags(device)
    end
    return euro_write_mode(device, mode, flags)
  end,
  emit = function(_, value) return capabilities.thermostatMode.thermostatMode(value) end,
})
thermostat_battery.thermostat_supported_modes = {'off', 'heat'}
thermostat_battery.runtime_start = function(device)
  device:emit_component_event({id='main'}, capabilities.thermostatMode.supportedThermostatModes({'off','heat'}))
end

register(thermostat_battery, {
  fp("Eurotronic", "SPZB0001"),
})

register(danfoss_icon, {
  fp(DANFOSS, "0x0042"),
  fp(DANFOSS, "0x0200"),
  fp(DANFOSS, "0x0210"),
  fp(DANFOSS, "0x0211"),
  fp(DANFOSS, "0x8020"),
  fp(DANFOSS, "0x8021"),
  fp(DANFOSS, "0x8030"),
  fp(DANFOSS, "0x8031"),
  fp(DANFOSS, "0x8034"),
  fp(DANFOSS, "0x8035"),
  fp(DANFOSS, "0x8040"),
  fp(DANFOSS, "0x8041"),
})

register(centralite_thermostat, {
  fp("Centralite", "3157100"),
  fp("Centralite", "3157100-E"),
})

register(thermostat, {
  fp(DANFOSS, "devi_f"),
  fp( "devi", "devi_f"),
  fp("computime", "PUMM01102"),
})

register(schneider_room_thermostat, {
  fp("Schneider Electric", "Thermostat"),
})

register(ecozy_thermostat, {
  fp("eCozy", "Thermostat"),
})

register(schneider_heating_thermostat, {
  fp("Schneider Electric", "CCTFR6700"),
  fp("Schneider Electric", "CCTFR6710"),
})

register(namron_edge_thermostat, {
  fp("Namron", "4566702"),
  fp("Namron", "4566703"),
  fp("Namron", "4512783"),
  fp("Namron", "4512784"),
})

register(hive_dual_thermostat, {
  fp("Hive", "SLR2d"),
})

register(salus_fcu_thermostat, {
  fp("Salus Controls", "FC600NH"),
})

register(build_thermostat("thermostats-thermostat", { operating_state = demand_operating_state() }), {
  fp("Sinopé", "TH1320ZB-04"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-sxb"},
  {2, "rpt-zyl"},
  {3, "rpt-zjoj"},
  {4, "rpt-dsh"},
  {5, "rpt-tza"},
  {6, "rpt-tpd"},
  {7, "rpt-cfcx"},
  {8, "rpt-zdh"},
  {9, "rpt-suw", {zr020100005 = "LocalTemp", zr020100006 = "LocalTempTwo", zr020100125 = "HeatSet", zr020100126 = "HeatSetTwo", zr0201001c5 = "Mode", zr0201001c6 = "ModeTwo", zr020100295 = "State", zr020100296 = "StateTwo"}},
  {10, "rpt-fsr"},
  {11, "rpt-tvw"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.sensors.thermostats",
  registrations = device_definitions,
}
