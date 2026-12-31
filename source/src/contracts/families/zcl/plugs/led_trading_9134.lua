local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local on_off = require("st.zigbee.zcl.clusters").OnOff

local definitions, register = family.definition_registry()
local components = { "main", "switch2", "switch3", "switch4", "usb" }
local endpoint_by_component, mappings = {}, {}

for endpoint, component in ipairs(components) do
  endpoint_by_component[component] = endpoint
  mappings[endpoint] = zcl.switch({
    endpoint = endpoint,
    component = component,
    data_type = types.Boolean,
    minimum_interval = 0,
    maximum_interval = 65000,
    read_on_configure = true,
    suppress_optimistic_state = true,
  })
end

register({
  profile = "plugs-led-trading-9134",
  magic_packet = false,
  zcl_clusters = mappings,
  capability_commands = {
    {
      capability_id = "statelessPowerToggleButton",
      command_name = "setButton",
      argument_name = "button",
      mapping_name = "led_trading_9134_toggle",
    },
  },
  protocol_writers = {
    led_trading_9134_toggle = function(device, value, command)
      local endpoint = endpoint_by_component[command.component or "main"]
      if value ~= "powerToggle" or not endpoint or not device:supports_server_cluster(on_off.ID, endpoint) then
        return false
      end
      local request = on_off.server.commands.Toggle(device):to_endpoint(endpoint)
      request.body.zcl_header.frame_ctrl:set_disable_default_response()
      return device:send(request) ~= false
    end,
  },
  runtime_start = function(device)
    for _, component in ipairs(components) do
      device:emit_component_event(
        { id = component },
        capabilities.statelessPowerToggleButton.availablePowerToggleButtons({ "powerToggle" })
      )
    end
  end,
}, {
  family.create_fingerprint("Sunricher", "HK-LN-SOCKET-EU-5"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-hml", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree", zr000600004 = "SwitchFour", zr000600005 = "SwitchFive"}},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.plugs.led_trading_9134", registrations = definitions, }
