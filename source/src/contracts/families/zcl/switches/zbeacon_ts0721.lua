local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"

local ON_OFF, ENDPOINT = 0x0006, 1
local TOGGLE_CAPABILITY = "statelessPowerToggleButton"

local registrations, register = family.definition_registry()

register({
  profile = "switches-zbeacon-ts0721",
  magic_packet = false,
  initial_custom_state_query = false,
  zcl_clusters = {
    zcl.switch({
      endpoint = ENDPOINT,
      component = "main",
      minimum_interval = 0,
      maximum_interval = 65000,
      read_on_configure = true,
      suppress_optimistic_state = true,
    }),
  },
  capability_commands = {
    {
      capability_id = TOGGLE_CAPABILITY,
      command_name = "setButton",
      argument_name = "button",
      mapping_name = "zbeacon_ts0721_toggle",
    },
  },
  protocol_writers = {
    zbeacon_ts0721_toggle = function(device, value, command)
      return value == "powerToggle" and (command.component or "main") == "main"
        and device:supports_server_cluster(ON_OFF, ENDPOINT)
        and zcl.send_raw_cluster_command(device, ON_OFF, 0x02, "", ENDPOINT)
    end,
  },
  runtime_start = function(device)
    if device:supports_server_cluster(ON_OFF, ENDPOINT) then
      device:emit_component_event({ id = "main" },
        capabilities.statelessPowerToggleButton.availablePowerToggleButtons({ "powerToggle" }))
    end
  end,
}, {
  family.create_fingerprint("Zbeacon", "TS0721"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(registrations, {
  {1, "rpt-tvy"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.switches.zbeacon_ts0721",
  registrations = registrations,
}
