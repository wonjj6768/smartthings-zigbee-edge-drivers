-- Nova Digital SA-6, ZHC 26.141.0 tuya.ts:7944–8040.
local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local support = require "runtime.capability_support"
local capabilities = require "st.capabilities"

local registrations, register = family.definition_registry()
local datapoints, commands, component_endpoints = {}, {}, {}
local namespace = "concertmirror08464."
-- ZHC uses uint16le sequence 1. The Edge Tuya sender takes a big-endian word.
local write_policy = { command_id = 0x00, transaction = 0x0100 }

local function add_setting(dp, component, id_suffix, attribute, command, datatype, from_value, to_value, unit)
  local id = namespace .. id_suffix
  local make_dp = datatype == tuya.DP_TYPE_VALUE and tuya.dp_numeric or tuya.dp_enum
  local length = datatype == tuya.DP_TYPE_VALUE and 4 or 1
  datapoints[#datapoints + 1] = make_dp(dp, {
    name = id_suffix,
    component = component,
    endpoint = 1,
    send_policy = write_policy,
    suppress_optimistic_state = true,
    from_device = function(value, _, info)
      if info.datatype == datatype and info.length == length then return from_value(value) end
    end,
    to_device = to_value,
    emit = function(device, value)
      if not support.supports(device, id, component) then return end
      local capability = capabilities.get_capability_definition(id, 1)
      return capability[attribute]({ value = value, unit = unit })
    end,
  })
  commands[#commands + 1] = {
    capability_id = id,
    component = component,
    command_name = command,
    argument_name = attribute,
    mapping_name = id_suffix,
  }
end

local function seconds(value)
  if type(value) == "number" and math.tointeger(value) and value >= 0 and value <= 43200 then
    return value
  end
end

for channel, word in ipairs({ "One", "Two", "Three", "Four", "Five", "Six" }) do
  local component = channel == 1 and "main" or "switch" .. channel
  component_endpoints[component] = 1
  datapoints[#datapoints + 1] = tuya.dp_on_off(channel, {
    name = "switch",
    component = component,
    endpoint = 1,
    emit = emit.switch(),
    send_policy = write_policy,
    suppress_optimistic_state = true,
    from_device = function(value, _, info)
      if info.datatype == tuya.DP_TYPE_BOOL and info.length == 1 then return value end
    end,
  })
  add_setting(channel + 6, component, "sa6Channel" .. word .. "Countdown",
    "channel" .. word .. "Countdown", "setChannel" .. word .. "Countdown", tuya.DP_TYPE_VALUE, seconds, seconds, "s")
end

local function add_enum_setting(dp, id_suffix, attribute, command, from_wire, to_wire)
  add_setting(dp, "main", id_suffix, attribute, command, tuya.DP_TYPE_ENUM,
    function(value) return from_wire[value] end,
    function(value) return to_wire[value] end)
end

add_enum_setting(14, "sa6PowerOnBehavior", "powerOnBehavior", "setPowerOnBehavior",
  { [0] = "off", [1] = "on", [2] = "previous" }, { off = 0, on = 1, previous = 2 })
add_enum_setting(15, "sa6IndicatorMode", "indicatorMode", "setIndicatorMode",
  { [0] = "none", [1] = "relay", [2] = "pos" }, { none = 0, relay = 1, pos = 2 })

local function receive_alternate_report(message, device)
  local address = message.address_header
  local header = message.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if address.profile.value ~= 0x0104 or address.src_endpoint.value ~= 1 or
      address.src_addr.value ~= peer or header.frame_ctrl:get_frame_type() ~= 1 or
      not header.frame_ctrl:is_direction_set() or header.frame_ctrl:is_mfg_specific_set() then return end
  local frame = tuya.parse_datapoint_report(message)
  if frame == nil then return end
  for _, dp in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, dp, datapoints, { frame = frame, endpoint = frame.endpoint })
  end
end

register({
  profile = "switches-nova-sa-6",
  package_group = "switch-basic",
  component_to_endpoint_map = component_endpoints,
  endpoint_to_component_map = { [1] = "main" },
  datapoints = datapoints,
  capability_commands = commands,
  -- The definition and tuyaBase both issue the same Basic read on this exact.
  configure = function(_, device)
    tuya.send_magic_packet(device)
    tuya.send_magic_packet(device)
    tuya.send_mcu_version_request(device, 0x0200)
  end,
  magic_packet = false,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  post_switch_state_query = false,
  time_start = "off",
  auto_connection_status = true,
  respond_to_mcu_version_response = false,
  zcl_configure = false,
  -- The generic EF00 handler covers the other four data carriers.
  zcl_clusters = {
    zcl.cluster_attribute(0xEF00, nil, {
      name = "sa6_alternate_report", endpoint = 1, command_id = 0x0A, read_only = true,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      command_extractor = receive_alternate_report,
    }),
  },
}, {
  family.create_fingerprint("_TZE28C1000000_gxbdnfrh", "TS0601"),
})

return {
  id = "ef00.switches.nova_sa6",
  registrations = registrations,
}
