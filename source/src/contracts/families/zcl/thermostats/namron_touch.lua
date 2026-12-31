local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"

local device_definitions, register_device_definition = device_helpers.definition_registry()
local fp = device_helpers.create_fingerprint

local function scalar(value)
  if type(value) == "table" then return value.value end
  return value
end

local function mode_from_device(value)
  return ({ [0] = "off", [1] = "auto", [4] = "heat", [8] = "dryair" })[scalar(value)]
end

local function mode_to_device(value)
  return ({ off = 0, auto = 1, heat = 4, dryair = 8 })[value]
end

local function setpoint_to_device(value)
  if type(value) ~= "number" then return nil end
  value = math.max(0, math.min(40, math.floor(value * 10 + 0.5) / 10))
  return value
end

local namron_touch = {
  profile = "thermostats-namron-touch-core",
  thermostat_supported_modes = { "off", "auto", "dryair", "heat" },
  heating_setpoint_range = { minimum = 0, maximum = 40, step = 0.1, unit = "C" },
  runtime_start = function(device)
    device:emit_component_event({ id = "main" }, capabilities.thermostatMode.supportedThermostatModes(
      { "off", "auto", "dryair", "heat" }, { visibility = { displayed = false } }
    ))
    device:emit_component_event({ id = "main" }, capabilities.thermostatHeatingSetpoint.heatingSetpointRange({
      value = { minimum = 0, maximum = 40, step = 0.1 }, unit = "C",
    }))
    device:emit_component_event({ id = "main" }, capabilities.thermostatOperatingState.supportedThermostatOperatingStates(
      { "idle", "heating" }, { visibility = { displayed = false } }
    ))
  end,
  zcl_clusters = {
    zcl.local_temperature({
      endpoint = 1,
      read_only = true,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 50,
    }),
    zcl.heating_setpoint({
      endpoint = 1,
      name = "current_heating_setpoint",
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 10,
      scale = 100,
      to_device = setpoint_to_device,
    }),
    zcl.thermostat_system_mode({
      endpoint = 1,
      name = "system_mode",
      emit = emit.thermostat_mode(),
      read_on_configure = true,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 0,
      from_device = mode_from_device,
      to_device = mode_to_device,
    }),
    zcl.thermostat_running_state({
      endpoint = 1,
      name = "thermostat_operating_state",
      read_only = true,
      read_on_configure = true,
      minimum_interval = 1,
      maximum_interval = 300,
      reportable_change = 0,
      emit = emit.thermostat_operating_state(),
    }),
    zcl.cluster_attribute(0x0204, 0x0001, {
      endpoint = 1,
      name = "namron_zcl_touch_child_lock",
      data_type = data_types.Enum8,
      read_on_configure = true,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 0,
      from_device = function(value)
        local raw = scalar(value)
        if raw == 0 then return "UNLOCK" end
        if raw == 1 then return "LOCK" end
      end,
      to_device = function(value)
        if value == "LOCK" then return 1 end
        if value == "UNLOCK" then return 0 end
      end,
      emit = emit.namronZclTouchChildLock(),
    }),
    zcl.cluster_attribute(0x0B04, 0x050B, {
      endpoint = 1,
      name = "power",
      data_type = data_types.Int16,
      metering_kind = "power",
      scale = 1,
      read_only = true,
      read_on_configure = true,
      minimum_interval = 10,
      maximum_interval = 3600,
      reportable_change = 15,
      emit = emit.power(),
    }),
    zcl.cluster_attribute(0x0B04, 0x0505, {
      endpoint = 1,
      name = "voltage",
      data_type = data_types.Uint16,
      metering_kind = "voltage",
      scale = 1,
      read_only = true,
      read_on_configure = true,
      minimum_interval = 10,
      maximum_interval = 3600,
      reportable_change = 20,
      emit = emit.voltage(),
    }),
    zcl.cluster_attribute(0x0B04, 0x0508, {
      endpoint = 1,
      name = "current",
      data_type = data_types.Uint16,
      metering_kind = "current",
      scale = 1,
      read_only = true,
      read_on_configure = true,
      minimum_interval = 10,
      maximum_interval = 3600,
      reportable_change = 10,
      emit = emit.current(),
    }),
    zcl.cluster_attribute(0x0702, 0x0000, {
      endpoint = 1,
      name = "energy",
      data_type = data_types.Uint48,
      metering_kind = "energy",
      scale = 1,
      read_only = true,
      read_on_configure = true,
      minimum_interval = 300,
      maximum_interval = 3600,
      reportable_change = 257,
      emit = emit.energy(),
    }),
  },
}

local function configure(driver, device)
  local hub = driver.environment_info.hub_zigbee_eui
  for _, cluster in ipairs({ 0x0201, 0x0204, 0x0702, 0x0B04 }) do
    zcl.bind_cluster(device, cluster, hub, 1)
  end
  for _, mapping in ipairs(namron_touch.zcl_clusters) do
    if mapping.minimum_interval ~= nil and mapping.attribute_id ~= nil then
      zcl.configure_reporting(device, {
        cluster = mapping.cluster_id,
        attribute = mapping.attribute_id,
        data_type = mapping.data_type,
        minimum_interval = mapping.minimum_interval,
        maximum_interval = mapping.maximum_interval,
        reportable_change = mapping.reportable_change,
      }, 1, { disable_default_response = true })
    end
  end
end

namron_touch.configure = configure

register_device_definition(namron_touch, {
  fp("NAMRON AS", "4512737"),
  fp("NAMRON AS", "4512738"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-zld"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.thermostats.namron_touch",
  registrations = device_definitions,
}
