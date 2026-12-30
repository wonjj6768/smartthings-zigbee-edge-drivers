local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local OnOff = require "st.zigbee.zcl.clusters".OnOff
local types = require "st.zigbee.data_types"

local definitions, register = family.definition_registry()
local EP, ON_OFF, METER = 1, 0x0006, 0x0702
local MULTIPLIER, DIVISOR = 0x0301, 0x0302
local DEMAND, DELIVERED = 0x0400, 0x0000
local PENDING = "_sercomm_telstra_reporting"
local TOGGLE_CAPABILITY = "statelessPowerToggleButton"

local function configure_report(device, cluster, attribute, data_type, min, change)
  zcl.configure_reporting(device, {
    cluster = cluster, attribute = attribute, data_type = data_type,
    minimum_interval = min, maximum_interval = 65000, reportable_change = change,
  }, EP)
end

local function read_scalers(device)
  zcl.read_attribute(device, METER, MULTIPLIER, EP)
  zcl.read_attribute(device, METER, DIVISOR, EP)
end

local function read_measurements(device)
  zcl.read_attribute(device, METER, DEMAND, EP)
  zcl.read_attribute(device, METER, DELIVERED, EP)
end

local clusters = {
  zcl.switch({ endpoint = EP, component = "main", configure_reporting = false }),
  zcl.cluster_attribute(METER, DEMAND, {
    name = "power", endpoint = EP, read_only = true, data_type = types.Int24,
    emit = emit.power(), metering_kind = "demand",
  }),
  zcl.cluster_attribute(METER, DELIVERED, {
    name = "energy", endpoint = EP, read_only = true, data_type = types.Uint48,
    emit = emit.energy(), metering_kind = "summation",
  }),
}

local function configure(driver, device)
  local hub = driver.environment_info.hub_zigbee_eui
  device:set_field(PENDING, {})
  zcl.bind_cluster(device, ON_OFF, hub, EP)
  configure_report(device, ON_OFF, 0, types.Boolean, 0)
  zcl.read_attribute(device, ON_OFF, 0, EP)
  zcl.bind_cluster(device, METER, hub, EP)
  read_scalers(device)
end

local function refresh(device)
  zcl.read_attribute(device, ON_OFF, 0, EP)
  read_measurements(device)
end

local function receive(device, rx)
  local address, header = rx.address_header, rx.body.zcl_header
  local cmd, frame = header.cmd.value, header.frame_ctrl
  if address.profile.value ~= 0x0104 or address.src_endpoint.value ~= EP
      or address.cluster.value ~= METER or frame:is_mfg_specific_set()
      or frame:is_cluster_specific_set() or not frame:is_direction_set()
      or (cmd ~= 0x01 and cmd ~= 0x0A) then return end

  local pending = device:get_field(PENDING)
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    local attribute = record.attr_id.value
    if (attribute == MULTIPLIER or attribute == DIVISOR)
        and (cmd == 0x0A or (record.status and record.status.value == 0))
        and record.data_type and record.data_type.value == types.Uint24.ID
        and record.data.value > 0 and record.data.value < 0xFFFFFF then
      -- Make the scale available before dispatching any measurements in the same frame.
      zcl.handle_internal_attribute(device, METER, attribute, record.data, { endpoint = EP })
      if pending then pending[attribute] = record.data.value end
    end
  end

  if pending and pending[MULTIPLIER] and pending[DIVISOR] then
    device:set_field(PENDING, nil)
    local ratio = pending[DIVISOR] / pending[MULTIPLIER]
    configure_report(device, METER, DEMAND, types.Int24, 10, types.Int24(math.floor(0.005 * ratio)))
    configure_report(device, METER, DELIVERED, types.Uint48, 10, types.Uint48(math.floor(0.1 * ratio)))
    read_measurements(device)
  end
end

register({
  profile = "plugs-sercomm-telstra",
  package_group = "zcl-plugs",
  magic_packet = false,
  zcl_clusters = clusters,
  protocol_writers = {
    sercomm_telstra_toggle = function(device, value, command)
      if value ~= "powerToggle" or (command.component or "main") ~= "main"
          or not device:supports_server_cluster(ON_OFF, EP) then return false end
      local tx = OnOff.server.commands.Toggle(device):to_endpoint(EP)
      tx.body.zcl_header.frame_ctrl:set_disable_default_response()
      device:send(tx)
      return true
    end,
  },
  capability_commands = {
    {
      capability_id = TOGGLE_CAPABILITY,
      command_name = "setButton",
      argument_name = "button",
      mapping_name = "sercomm_telstra_toggle",
    },
  },
  runtime_start = function(device)
    if device:supports_server_cluster(ON_OFF, EP) then
      device:emit_component_event({ id = "main" },
        capabilities.statelessPowerToggleButton.availablePowerToggleButtons({ "powerToggle" }))
    end
  end,
  zcl_configure = false,
  configure = configure,
  parent_refresh = refresh,
  zigbee_message_handler = receive,
}, { family.create_fingerprint("Sercomm Corp.", "SZ-ESW02N-CZ3") })

return {
  id = "zcl.plugs.sercomm_telstra",
  registrations = definitions,
}
