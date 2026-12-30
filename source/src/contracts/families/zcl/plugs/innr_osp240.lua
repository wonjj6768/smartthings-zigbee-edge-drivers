local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local clusters = require "st.zigbee.zcl.clusters"

local definitions, register = family.definition_registry()
local ENDPOINT = 1
local ON_OFF = clusters.OnOff
local STARTUP = ON_OFF.attributes.StartUpOnOff
local startup_values = { off = 0x00, on = 0x01, toggle = 0x02, previous = 0xFF }
local startup_labels = { [0x00] = "off", [0x01] = "on", [0x02] = "toggle", [0xFF] = "previous" }

local function write_startup(device, mapping, value)
  local raw = startup_values[value]
  if raw == nil then return false end
  if device:send(STARTUP:write(device, raw):to_endpoint(ENDPOINT)) == false then return false end
  zcl.read_mapping(device, mapping)
  return true
end

local function read_startup(value, _, context)
  local typed = context.typed_value
  if context.mfg_code == nil and (typed == nil or typed.ID == types.Enum8.ID) then
    return startup_labels[value]
  end
end

local function meter_options(datatype, change)
  return {
    endpoint = ENDPOINT,
    component = "main",
    data_type = datatype,
    scale = 1,
    use_reported_unity_scaler = true,
    read_only = true,
    read_on_configure = true,
    poll_interval = 0,
    minimum_interval = 10,
    maximum_interval = 65000,
    physical_reportable_change = change,
  }
end

register({
  profile = "plugs-innr-osp240",
  magic_packet = false,
  capability_commands = {
    {
      capability_id = "statelessPowerToggleButton",
      command_name = "setButton",
      argument_name = "button",
      mapping_name = "innr_osp240_toggle",
    },
  },
  protocol_writers = {
    innr_osp240_toggle = function(device, value, command)
      if value ~= "powerToggle" or (command.component or "main") ~= "main"
          or not device:supports_server_cluster(ON_OFF.ID, ENDPOINT) then return false end
      local request = ON_OFF.server.commands.Toggle(device):to_endpoint(ENDPOINT)
      request.body.zcl_header.frame_ctrl:set_disable_default_response()
      return device:send(request) ~= false
    end,
  },
  runtime_start = function(device)
    device:emit_component_event({ id = "main" },
      capabilities.statelessPowerToggleButton.availablePowerToggleButtons({ "powerToggle" }))
  end,
  zcl_clusters = {
    zcl.switch({
      endpoint = ENDPOINT, component = "main", data_type = types.Boolean,
      read_on_configure = true, minimum_interval = 0, maximum_interval = 65000,
      suppress_optimistic_state = true,
    }),
    zcl.cluster_attribute(ON_OFF.ID, STARTUP.ID, {
      name = "innr_osp240_power_on_behavior",
      endpoint = ENDPOINT, component = "main", data_type = types.Enum8,
      read_on_configure = true, read_on_refresh = true, configure_reporting = false,
      suppress_optimistic_state = true,
      sender = write_startup, from_device = read_startup,
      emit = emit.innrOsp240PowerOnBehavior(),
    }),
    zcl.power(meter_options(types.Int16, 5)),
    zcl.voltage(meter_options(types.Uint16, 5)),
    zcl.current(meter_options(types.Uint16, 0.05)),
    zcl.energy(meter_options(types.Uint48, 0.1)),
  },
  configure = function(driver, device)
    for _, cluster_id in ipairs({ clusters.ElectricalMeasurement.ID, clusters.SimpleMetering.ID }) do
      zcl.bind_cluster(device, cluster_id, driver.environment_info.hub_zigbee_eui, ENDPOINT)
    end
  end,
}, {
  family.create_fingerprint("innr", "OSP 240"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-oov"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.plugs.innr_osp240", registrations = definitions, }
