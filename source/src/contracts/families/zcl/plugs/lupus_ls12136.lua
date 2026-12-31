local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local ReadAttribute = require "st.zigbee.zcl.global_commands.read_attribute"

local definitions, register = family.definition_registry()
local components = {"main", "switch2"}
local endpoints = {main = 1, switch2 = 2}
local on_off = 0x0006
local clusters, commands = {}, {}

local function read(device, endpoint, cluster, ids)
  local attributes = {}
  for index, id in ipairs(ids) do attributes[index] = types.AttributeId(id) end
  local request = cluster_base.read_attribute(device, types.ClusterId(cluster), attributes[1])
  request.body.zcl_body = ReadAttribute.ReadAttribute(attributes)
  device:send(request:to_endpoint(endpoint))
end

local function relay_sender(device, mapping, value, context)
  if type(value) == "boolean" and context.component_id == mapping.component then
    zcl.send_raw_cluster_command(device, on_off, value and 1 or 0, "", mapping.endpoint)
  end
  return true
end

local function setting_sender(device, mapping, value, context)
  local raw = mapping.to_device(value)
  if raw == nil or context.component_id ~= mapping.component then return false end
  local request = cluster_base.write_attribute(device, types.ClusterId(on_off),
    types.AttributeId(mapping.attribute_id), mapping.data_type(raw))
  return device:send(request:to_endpoint(mapping.endpoint)) ~= false
end

local function add_setting(feature, attribute, command, id, datatype, values, endpoint, component, receive_only)
  local capability_id = "concertmirror08464." .. feature
  local name = feature .. "_" .. endpoint
  local decoded = {}
  for value, raw in pairs(values) do decoded[raw] = value end
  clusters[#clusters + 1] = zcl.cluster_attribute(on_off, id, {
    name = name, endpoint = endpoint, component = component, data_type = datatype,
    read_only = receive_only, configure_reporting = false, read_on_configure = false,
    read_on_refresh = false, suppress_optimistic_state = true,
    sender = setting_sender, to_device = function(value) return values[value] end,
    from_device = function(value, _, context)
      local typed = context and context.typed_value
      if context and (context.mfg_code ~= nil or (type(typed) == "table" and typed.ID ~= datatype.ID)) then return end
      if datatype == types.Boolean then
        if value == 0 then value = false elseif value == 1 then value = true end
      end
      return decoded[value]
    end,
    emit = function(_, value)
      local capability = capabilities.get_capability_definition(capability_id, 1)
      return capability and capability[attribute]({value = value})
    end,
  })
  if not receive_only then
    commands[#commands + 1] = {
      capability_id = capability_id, command_name = command, argument_name = attribute, mapping_name = name,
    }
  end
end

for endpoint, component in ipairs(components) do
  clusters[#clusters + 1] = zcl.switch({
    endpoint = endpoint, component = component, data_type = types.Boolean,
    configure_reporting = false, suppress_optimistic_state = true, sender = relay_sender,
  })
  local memory = endpoint == 1 and "lupusLs12136PowerMemory" or "lupusLs12136RightPowerMemory"
  add_setting(memory, "powerOutageMemory", "setPowerOutageMemory",
    0x8002, types.Enum8, {off = 0, on = 1, restore = 2}, endpoint, component, endpoint ~= 1)
  -- The global converters accept reports from either relay endpoint.
  add_setting("lupusLs12136Indicator", "indicatorMode", "setIndicatorMode",
    0x8001, types.Enum8, {off = 0, ["off/on"] = 1, ["on/off"] = 2, on = 3}, endpoint, "main", endpoint ~= 1)
  add_setting("lupusLs12136ChildLock", "childLock", "setChildLock",
    0x8000, types.Boolean, {LOCK = true, UNLOCK = false}, endpoint, "main", endpoint ~= 1)
end

register({
  profile = "plugs-lupus-ls12136",
  component_to_endpoint_map = endpoints,
  endpoint_to_component = function(_, endpoint) return components[endpoint] end,
  zcl_clusters = clusters, capability_commands = commands,
  zcl_configure = false, magic_packet = false, bind_basic_on_configure = false,
  query_on_configure = false, query_on_announce = false, mcu_version_request_on_configure = false,
  auto_time = false, auto_connection_status = false, respond_to_mcu_version_response = false,
  initial_custom_state_query = false, refresh_state_query = false, post_switch_state_query = false,
  protocol_writers = {switch = function() return true end},
  configure = function(driver, device)
    read(device, device:get_endpoint(0x0000), 0x0000, {4, 0, 1, 5, 7, 0xFFFE})
    zcl.bind_cluster(device, on_off, driver.environment_info.hub_zigbee_eui, 1)
  end,
  parent_refresh = function(device)
    read(device, 1, on_off, {0x0000, 0x8002, 0x8001})
    read(device, 2, on_off, {0x0000})
    return true
  end,
}, {
  family.create_fingerprint("_TZ3000_9dm33lp8", "TS011F"),
})

return {
  id = "zcl.plugs.lupus_ls12136",
  registrations = definitions,
}
