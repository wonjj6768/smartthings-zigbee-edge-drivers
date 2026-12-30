-- ZHC 26.141.0 (3602110): ZP01 and ZM35HQ_attr.
local family = require "contracts.helpers.family"
local ias = require "contracts.helpers.ias_motion_settings"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"

local registrations, register = family.definition_registry()
local namespace = "concertmirror08464."

local function setting(suffix, attribute, mapping_name, factory)
  local id = namespace .. "zp01" .. suffix
  local mapping = factory(function(_, value)
    local capability = capabilities.get_capability_definition(id, 1)
    return capability[attribute](value)
  end, mapping_name)
  mapping.suppress_optimistic_state = true
  mapping.read_on_refresh = false
  return mapping, {
    capability_id = id, command_name = "set" .. suffix,
    attribute_name = attribute, argument_name = attribute, mapping_name = mapping_name,
  }
end

local sensitivity, set_sensitivity = setting("Sensitivity", "sensitivity", "zp01_sensitivity", ias.sensitivity)
local keep_time, set_keep_time = setting("KeepTime", "keepTime", "zp01_keep_time", ias.keep_time)

local battery_low = ias.passive(zcl.battery_low({endpoint = 1}))

register({
  profile = "sensors-tuya-zp01",
  magic_packet = false,
  capability_commands = {set_sensitivity, set_keep_time},
  zcl_clusters = {
    ias.passive(zcl.motion({endpoint = 1})),
    ias.passive(zcl.tamper({endpoint = 1})),
    battery_low,
    ias.battery_alarm(battery_low.emit),
    ias.battery(true),
    ias.voltage(),
    sensitivity,
    keep_time,
  },
  parent_refresh = function(device, definition)
    definition.zcl_refresh_before_read_all(device, definition)
    ias.refresh(device)
    zcl.read_named_attribute(device, definition.zcl_clusters, "battery", {endpoint = 1})
    zcl.read_named_attribute(device, definition.zcl_clusters, "battery_voltage", {endpoint = 1})
  end,
}, {
  family.create_fingerprint("_TZ3040_o4mkahkc", "TS0202"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(registrations, {
  {1, "rpt-tlm"},
})
-- ZCL REPORTING CAPABILITIES END

return {id = "zcl.sensors.zp01", registrations = registrations,}
