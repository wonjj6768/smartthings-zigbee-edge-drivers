-- EyZEE TS011F-GPO. ZHC 3602110, devices/tuya.ts:5669-5695.
-- A genOnOff outlet with an additional RX-only Tuya converter.
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local ReadAttribute = require "st.zigbee.zcl.global_commands.read_attribute"

local definitions, register = family.definition_registry()
local endpoints = {main=1, switch2=2}
local components = {"main", "switch2"} -- right, left
local dp_component = {"switch2", "main"} -- DP1 left, DP2 right
local ON = 0x0006

local function present(device, ep)
  if not components[ep] then return false end
  for _, descriptor in pairs(device.zigbee_endpoints or {}) do
    if descriptor.id == ep then return true end
  end
  return false
end

local function send_command(device, component, command, payload)
  local ep = endpoints[component]
  if not present(device, ep) then return false end
  return zcl.send_raw_cluster_command(device, ON, command, payload, ep) ~= false
end

local function switch_sender(device, mapping, value, context)
  -- A failed mapping must not fall through to the default relay or its
  -- pending-ACK table. State comes only from the attribute or Tuya reports.
  if type(value) == "boolean" and context.component_id == mapping.component then
    send_command(device, mapping.component, value and 1 or 0, "")
  end
  return true
end

local function ticks(value)
  if type(value) == "number" and value >= 0 and value <= 6553.4 then
    return math.floor(value * 10 + 0.5)
  end
end

local function timed(device, request, on_time, wait_time)
  local on, wait = ticks(on_time), ticks(wait_time)
  if not on or not wait then return false end
  return send_command(device, request.component, 0x42, string.pack("<BI2I2", 0, on, wait))
end

local function bool(raw)
  if raw == 0 or raw == false then return false end
  if raw == 1 or raw == true then return true end
end

local lock = {LOCK=true, UNLOCK=false}
local function lock_from(raw)
  local value = bool(raw)
  if value ~= nil then return value and "LOCK" or "UNLOCK" end
end

local function setting_sender(device, mapping, value, context)
  if mapping.read_only or not present(device, mapping.endpoint) or mapping.component ~= context.component_id then
    return false
  end
  local raw = mapping.to_device(value)
  if raw == nil then return false end
  local tx = cluster_base.write_attribute(device, types.ClusterId(ON),
    types.AttributeId(mapping.attribute_id), mapping.data_type(raw))
  return device:send(tx:to_endpoint(mapping.endpoint)) ~= false
end

local function valid_report(device, mapping, context)
  local rx = context and context.zb_rx
  if not rx or not present(device, mapping.endpoint) then return false end
  local address, header = rx.address_header, rx.body and rx.body.zcl_header
  if not address or not header or address.profile.value ~= 0x0104 or address.cluster.value ~= ON
      or address.src_endpoint.value ~= mapping.endpoint or context.mfg_code ~= nil
      or header.frame_ctrl:is_mfg_specific_set() or not header.frame_ctrl:is_direction_set()
      or header.frame_ctrl:get_frame_type() ~= 0 then return false end
  local cmd = header.cmd.value
  if cmd ~= 1 and cmd ~= 0x0A then return false end
  local found = false
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    if record.attr_id.value == mapping.attribute_id then
      local status = record.status and record.status.value
      if found or (cmd == 1 and status ~= 0) or (status ~= nil and status ~= 0)
          or not record.data_type or record.data_type.value ~= mapping.data_type.ID then return false end
      found = true
    end
  end
  return found
end

local clusters = {}
local function add(mapping)
  local from = mapping.from_device
  if mapping.data_type == types.Enum8 then
    -- Presets also accept aliases and pass unknown inputs through.
    -- Restrict both directions to the literal exposed values.
    local lookup = mapping.converter
    from = function(raw)
      if type(raw) == "number" then
        local value = lookup.from(raw)
        if type(value) == "string" then return value end
      end
    end
    mapping.to_device = function(value)
      if type(value) == "string" then
        local raw = lookup.to(value)
        if type(raw) == "number" and lookup.from(raw) == value then return raw end
      end
    end
  end
  mapping.from_device = function(value, device, context)
    if valid_report(device, mapping, context) then return from(value) end
  end
  mapping.suppress_optimistic_state = true
  mapping.read_on_configure = false
  if not mapping.read_only and mapping.sender == nil then mapping.sender = setting_sender end
  clusters[#clusters+1] = mapping
end

for ep, component in ipairs(components) do
  add(zcl.switch({
    endpoint=ep, component=component, configure_reporting=false, data_type=types.Boolean,
    from_device=bool, sender=switch_sender,
  }))
  -- power_outage_memory has a per-endpoint RX postfix, unlike the two
  -- global settings. Its converter accepts the addressed OnOff entity.
  add(zcl.tuya_power_outage_memory({
    name="eyzee_gpo_memory", endpoint=ep, component=component,
    emit=emit.eyzeeGpoPowerMemory(),
  }))
  add(zcl.indicator_mode({
    name=ep == 1 and "eyzee_gpo_indicator" or "eyzee_gpo_indicator_rx",
    endpoint=ep, component="main", read_only=ep ~= 1, read_on_refresh=ep == 1,
    emit=emit.eyzeeGpoIndicatorMode(),
  }))
  add(zcl.child_lock({
    name=ep == 1 and "eyzee_gpo_lock" or "eyzee_gpo_lock_rx",
    endpoint=ep, component="main", read_only=ep ~= 1, read_on_refresh=false,
    emit=emit.eyzeeGpoChildLock(), from_device=lock_from,
    to_device=function(value) return lock[value] end,
  }))
end

local function read(device, ep, cluster, ids)
  if not present(device, ep) then return end
  local attributes = {}
  for i, id in ipairs(ids) do attributes[i] = types.AttributeId(id) end
  local tx = cluster_base.read_attribute(device, types.ClusterId(cluster), attributes[1])
  tx.body.zcl_body = ReadAttribute.ReadAttribute(attributes)
  device:send(tx:to_endpoint(ep))
end

local function configure(_, device)
  -- ZHC reads Basic on device.endpoints[0] exactly once. Use the interviewed
  -- Basic endpoint when available, otherwise the known primary endpoint.
  local ep = device:get_endpoint(0)
  if not present(device, ep) then ep = 1 end
  read(device, ep, 0, {4, 0, 1, 5, 7, 0xFFFE})
end

local function refresh(device)
  -- Child lock is STATE_SET. Only the other converters implement GET.
  read(device, 1, ON, {0, 0x8002, 0x8001})
  read(device, 2, ON, {0, 0x8002})
  return true
end

-- ZHC lib/utils.ts:109-159. Each peer and source endpoint has a separate
-- recent-ZCL-TSN window. The two payload sequence bytes are unrelated.
local function duplicate(device, ep, tsn)
  if tsn == nil then return false end
  local key = "eyzee_gpo_rx_" .. ep
  local now, entries = os.time(), device:get_field(key) or {}
  for index=#entries,1,-1 do
    if entries[index].expires <= now then table.remove(entries, index)
    elseif entries[index].tsn == tsn then return true end
  end
  if #entries >= 5 then table.remove(entries, 1) end
  entries[#entries+1] = {tsn=tsn, expires=now+10}
  device:set_field(key, entries, {persist=false})
  return false
end

local function states(bytes)
  if type(bytes) ~= "string" or #bytes < 6 then return end
  local result, pos = {}, 3
  while pos <= #bytes do
    if pos + 3 > #bytes then return end
    local dp, kind, size = string.unpack(">BBI2", bytes, pos)
    pos = pos + 4
    if pos + size - 1 > #bytes then return end
    if dp_component[dp] then
      if kind ~= 1 or size ~= 1 then return end
      local raw = bytes:byte(pos)
      if raw > 1 then return end
      result[dp] = raw == 1 and "on" or "off"
    end
    pos = pos + size
  end
  return result
end

local carriers = {[1]=true, [2]=true, [5]=true, [6]=true, [0x0A]=true}
local function receive(device, rx)
  local address, header = rx.address_header, rx.body and rx.body.zcl_header
  if not address or not header or address.profile.value ~= 0x0104 or address.cluster.value ~= 0xEF00
      or not carriers[header.cmd.value] or header.frame_ctrl:get_frame_type() ~= 1
      or header.frame_ctrl:is_mfg_specific_set() or not header.frame_ctrl:is_direction_set() then return end
  local ep = address.src_endpoint.value
  if not present(device, ep) then return end
  local body = rx.body.zcl_body
  if type(body) ~= "table" then return end
  local bytes = body.body_bytes
  if bytes == nil and type(body._serialize) == "function" then bytes = body:_serialize() end
  local values = states(bytes)
  if not values or duplicate(device, ep, header.seqno and header.seqno.value) then return end
  for id, component in ipairs(dp_component) do
    if values[id] and present(device, endpoints[component]) then
      device:emit_component_event({id=component}, capabilities.switch.switch(values[id]))
    end
  end
end

register({
  profile="plugs-eyzee-ts011f-gpo", component_to_endpoint_map=endpoints,
  -- The two global option mirrors on EP2 must not reroute its switch.
  endpoint_to_component=function(_, ep) return components[ep] end,
  zcl_clusters=clusters, zcl_configure=false, configure=configure, parent_refresh=refresh,
  zigbee_message_handler=receive, initial_custom_state_query=false,
  magic_packet=false, bind_basic_on_configure=false, query_on_configure=false,
  query_on_announce=false, mcu_version_request_on_configure=false,
  auto_time=false, auto_connection_status=false, respond_to_mcu_version_response=false,
  refresh_state_query=false, post_switch_state_query=false,
  capability_commands={
    {capability_id="statelessPowerToggleButton", command_name="setButton",
      mapping_name="eyzee_gpo_toggle", argument_name="button"},
    {capability_id="concertmirror08464.eyzeeGpoTimedOn", command_name="turnOnFor",
      mapping_name="eyzee_gpo_timed", argument_name="onTime"},
    {capability_id="concertmirror08464.eyzeeGpoTimedOn", command_name="waitAfterOff",
      mapping_name="eyzee_gpo_wait", argument_name="offWaitTime"},
  },
  protocol_writers={
    -- Do not let a rejected component fall through to the default OnOff handler.
    switch=function() return true end,
    eyzee_gpo_toggle=function(device, value, request)
      return value == "powerToggle" and send_command(device, request.component, 2, "")
    end,
    eyzee_gpo_timed=function(device, value, request)
      local wait = request.args and request.args.offWaitTime
      return timed(device, request, value, wait == nil and 0 or wait)
    end,
    eyzee_gpo_wait=function(device, value, request)
      return timed(device, request, 0, value)
    end,
  },
  runtime_start=function(device)
    for ep, component in ipairs(components) do
      if present(device, ep) then
        device:emit_component_event({id=component},
          capabilities.statelessPowerToggleButton.availablePowerToggleButtons({"powerToggle"}))
      end
    end
    return true
  end,
}, {
  family.create_fingerprint("_TZ3000_6ycqll7a", "TS011F"),
})
return { id = "zcl.plugs.eyzee_ts011f_gpo", registrations = definitions, }
