local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local OnOff = require "st.zigbee.zcl.clusters".OnOff
local types = require "st.zigbee.data_types"
local management = require "st.zigbee.device_management"

local registrations, register = family.definition_registry()
local endpoint = 2
local toggle_capability = "statelessPowerToggleButton"
local profile = "switches-aurora-au-a1zbr16a"
local demand_scaling = { metering_kind = "demand" }

local function meter_options(change)
  return {
    endpoint = endpoint,
    scale = 1,
    use_reported_unity_scaler = true,
    minimum_interval = 10,
    maximum_interval = 65000,
    physical_reportable_change = change,
    read_on_configure = true,
    poll_interval = 0,
  }
end

local demand = meter_options(0.005)
local demand_emitter = emit.power()
demand.name = "aurora_metering_demand"
demand.data_type = types.Int24
demand.read_only = true
demand.emit = demand_emitter
-- Reporting uses the same scaler pair as delivered energy. RX demand is kW.
demand.metering_kind = "energy"
demand.from_device = function(_, device, context)
  return zcl.scale_mapping_value(device, nil, context.raw_value, demand_scaling, context)
end

-- ZHC 26.141.0 aurora_lighting.ts selects EP2 as the logical relay.
-- The interview identifies EP1 as ZLL and EP2 as the HA relay and meter.
register({
  profile = profile,
  component_to_endpoint_map = { main = endpoint },
  protocol_writers = {
    aurora_toggle = function(device, value, command)
      if value ~= "powerToggle" or (command.component or "main") ~= "main"
        or not device:supports_server_cluster(0x0006, endpoint) then return false end
      device:send(OnOff.server.commands.Toggle(device):to_endpoint(endpoint))
      return true
    end,
  },
  capability_commands = {
    {
      capability_id = toggle_capability,
      command_name = "setButton",
      argument_name = "button",
      mapping_name = "aurora_toggle",
    },
  },
  runtime_start = function(device)
    if device:supports_server_cluster(0x0006, endpoint) then
      device:emit_component_event({ id = "main" },
        capabilities.statelessPowerToggleButton.availablePowerToggleButtons({ "powerToggle" }))
    end
  end,
  zcl_clusters = {
    zcl.switch({
      endpoint = endpoint, minimum_interval = 0, maximum_interval = 65000,
      read_on_configure = true, suppress_optimistic_state = true,
    }),
    zcl.power(meter_options(5)),
    zcl.current(meter_options(0.05)),
    zcl.voltage(meter_options(5)),
    zcl.energy(meter_options(0.1)),
    zcl.cluster_attribute(0x0702, 0x0400, demand),
  },
  configure = function(driver, device)
    for _, cluster in ipairs({ 0x0006, 0x0B04, 0x0702 }) do
      device:send(management.build_bind_request(
        device, cluster, driver.environment_info.hub_zigbee_eui, endpoint))
    end
  end,
}, { family.create_fingerprint("Aurora", "Smart16ARelay51AU") })

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(registrations, {
  {1, "rpt-sez", {zr070204002 = "Power", zr0b04050b2 = "PowerTwo"}},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.switches.aurora_au_a1zbr16a", registrations = registrations, }
