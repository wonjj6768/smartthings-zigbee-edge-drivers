local zcl = require "protocol.zcl"
local device_helpers = require "contracts.helpers.family"
local emit = require "capabilities.events.all"
local data_types = require "st.zigbee.data_types"
local ias_settings = require "contracts.helpers.ias_motion_settings"
local capabilities = require "st.capabilities"

local device_definitions, register_device_definition = device_helpers.definition_registry()

local function ias_battery_low_emit(_, low)
  return low and capabilities.batteryLevel.battery.critical() or capabilities.batteryLevel.battery.normal()
end

local function lightpro_227a_sensitivity()
  local values = { [0] = "high", [1] = "medium", [2] = "low" }
  local encoded = { high = 0, medium = 1, low = 2 }
  return zcl.cluster_attribute(0x0500, 0x0013, {
    name = "ih_rt_two_sensitivity", endpoint = 1,
    data_type = data_types.Uint8, write_type = data_types.Uint8,
    emit = emit.ihRtTwoSensitivity(), read_on_configure = false,
    from_device = function(raw) return values[raw] end,
    to_device = function(value) return encoded[value] end,
  })
end

local lightpro_227a_motion_sensor = {
  profile = "safety-motion-tamper-battery-low-battery-voltage-ih012-pending",
  magic_packet = false,
  parent_refresh = ias_settings.refresh,
  zcl_clusters = {
    lightpro_227a_sensitivity(),
    ias_settings.keep_time(emit.ihRtTwoKeepTime(), "ih_rt_two_keep_time"),
    ias_settings.passive(zcl.motion({ endpoint = 1 })),
    ias_settings.passive(zcl.tamper({ endpoint = 1 })),
    ias_settings.passive(zcl.battery_low({ endpoint = 1, read_only = true, emit = ias_battery_low_emit })),
    ias_settings.battery_alarm(ias_battery_low_emit),
    ias_settings.battery(true),
    ias_settings.voltage(),
  },
}

register_device_definition(lightpro_227a_motion_sensor, {
  device_helpers.create_fingerprint("_TZ3000_qdnrzbd3", "TS0202"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-thv"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.sensors.lightpro_227a",
  registrations = device_definitions,
}
