-- easyiot ZB-WC02 only. ZHC 3602110 src/devices/easyiot.ts:1354-1369.
local family = require "contracts.helpers.family"
local codec = require "contracts.helpers.easyiot_zb_wc02"
local zcl = require "protocol.zcl"
local types = require "st.zigbee.data_types"
local capabilities = require "st.capabilities"
local definitions, register = family.definition_registry()

local LIFT, TUNNEL = 0x0102, 0x0704
local INVERT = "wc02:invert_cover"

-- Neither server is tied to a literal endpoint in the definition.
local function server(device, cluster)
  local ep = device:get_endpoint(cluster)
  if ep and device:supports_server_cluster(cluster, ep) then return ep end
  for _, item in pairs(device.zigbee_endpoints or {}) do
    if item.id and device:supports_server_cluster(cluster, item.id) then return item.id end
  end
end

local function each_lift(device, driver)
  -- modernExtend.setupConfigureForReporting visits every matching input.
  local endpoints = {}
  for _, item in pairs(device.zigbee_endpoints or {}) do
    if item.id and device:supports_server_cluster(LIFT, item.id) then
      endpoints[#endpoints + 1] = item.id
    end
  end
  table.sort(endpoints)
  for _, ep in ipairs(endpoints) do
    if driver then
      zcl.bind_cluster(device, LIFT, driver.environment_info.hub_zigbee_eui, ep)
      zcl.configure_reporting(device, {
        cluster=LIFT, attribute=8, data_type=types.Uint8,
        minimum_interval=1, maximum_interval=65000, reportable_change=types.Uint8(1),
      }, ep, {auto_endpoint=true})
    end
    zcl.read_attribute(device, LIFT, 8, ep)
  end
  return #endpoints > 0
end

local function main(component)
  return component == nil or component == "main"
end

local function inverted(device)
  return device:get_field(INVERT) == "on"
end

local function local_event(device)
  device:emit_component_event({id="main"},
    capabilities["concertmirror08464.wc02InvertCover"].invertCover(inverted(device) and "on" or "off"))
end

local function carrier(device, rx, cluster, specific)
  local a, body = rx and rx.address_header, rx and rx.body
  local h = body and body.zcl_header
  local f = h and h.frame_ctrl and h.frame_ctrl.value
  local frame = specific and 0x09 or 0x08
  if not a or not h or h.mfg_code ~= nil or not h.cmd or (f ~= frame and f ~= frame + 0x10)
      or not a.src_addr or a.src_addr.value ~= device:get_short_address()
      or not a.profile or a.profile.value ~= 0x0104
      or not a.cluster or a.cluster.value ~= cluster
      or not a.src_endpoint or not a.src_endpoint.value
      or not device:supports_server_cluster(cluster, a.src_endpoint.value) then return end
  return h.cmd.value, body.zcl_body
end

local function observed(raw, device, ctx)
  local cmd, body = carrier(device, ctx.zb_rx, LIFT, false)
  if (cmd ~= 0x0a and cmd ~= 0x01) or not body or ctx.mfg_code ~= nil then return end
  local found = false
  for _, r in ipairs(body.attr_records or {}) do
    if r.attr_id and r.attr_id.value == 0x0008 then
      local status = r.status and r.status.value
      if found or (cmd == 1 and status ~= 0) or (status ~= nil and status ~= 0)
          or not r.data_type or r.data_type.value ~= 0x20 or not r.data or r.data.value ~= raw then return end
      found = true
    end
  end
  if found then return codec.position(raw, inverted(device)) end
end

local function state(raw, device, ctx)
  local level = observed(raw, device, ctx)
  if level ~= nil then return level == 0 and "closed" or "open" end
end

local function receive(device, rx)
  local cmd, body = carrier(device, rx, TUNNEL, true)
  if cmd ~= 0x01 or not body then return end
  local hex = codec.receive_hex(body.body_bytes)
  if hex ~= nil then
    device:emit_component_event({id="main"},
      capabilities["concertmirror08464.wc02LastReceivedCommand"].lastReceivedCommand(hex))
  end
end

local function lift(device, mapping, value, context)
  -- Lift and tunnel may be on different endpoints.
  local ep = server(device, LIFT)
  if not ep or not main(context.component_id) then return false end
  local id, bytes
  if mapping.name == "cover_position" then
    local percent = codec.position(value, inverted(device))
    if percent == nil then return false end
    id, bytes = 0x05, string.char(percent)
  elseif mapping.name == "cover_state" then
    id, bytes = codec.action(value), ""
  end
  if id == nil then return false end
  return zcl.send_raw_cluster_command(device, LIFT, id, bytes, ep) ~= false
end

local function transfer(device, payload, request)
  if not payload or not main(request.component) then return false end
  local ep = server(device, TUNNEL)
  if not ep then return false end
  -- TransferData, client to server, no manufacturer, disable default response.
  return zcl.send_raw_cluster_command(device, TUNNEL, 0x02, payload, ep, nil, nil, true) ~= false
end

-- Commands cross the app boundary as named args. Reject partial or
-- inconsistent requests before issuing a frame or changing the local policy.
local function matches(field, value, request, scalar)
  local args = type(request) == "table" and request.args
  if type(args) ~= "table" or not main(request.component)
      or type(value) ~= "string" or args[field] ~= value then return false end
  if scalar then
    for key in pairs(args) do if key ~= field then return false end end
  end
  return true
end

local function setting(field)
  return function(device, value, request)
    if not matches(field, value, request) then return false end
    return transfer(device, codec.serial(field, request.args), request)
  end
end

local writers = {
  wc02_baud_rate = setting("baudRate"),
  wc02_parity = setting("parity"),
  wc02_stop_bits = setting("stopBits"),
  wc02_send_command = function(device, value, request)
    if not matches("sendCommand", value, request, true) then return false end
    return transfer(device, codec.send_hex(value), request)
  end,
  wc02_invert_cover = function(device, value, request)
    if not matches("invertCover", value, request, true) or (value ~= "on" and value ~= "off") then return false end
    device:set_field(INVERT, value, {persist=true})
    local_event(device)
    -- Re-evaluate the physical level only after a new observation.
    each_lift(device)
    return true
  end,
}

-- These three mappings share attribute 0x0008. Keep the same endpoint
-- specificity: a more specific write-only mapping masks both reports.
-- carrier() validates each reporting server; lift() picks the TX server.
register({
  profile = "covers-easyiot-zb-wc02", package_group = "covers",
  zcl_clusters = {
    zcl.cover_position({
      component="main", data_type=types.Uint8, configure_reporting=false,
      reporting_defaults={minimum_interval=1, maximum_interval=65000, reportable_change=1, all_endpoints=true},
      read_on_configure=false, read_on_refresh=false, from_device=observed,
      sender=lift, suppress_optimistic_state=true,
    }),
    zcl.window_shade_state({
      component="main", data_type=types.Uint8,
      read_only=true, configure_reporting=false, read_on_configure=false, read_on_refresh=false,
      from_device=state,
    }),
    zcl.cover_state({component="main", sender=lift, suppress_optimistic_state=true}),
  },
  capability_commands = {
    {capability_id="concertmirror08464.wc02SendCommand", command_name="sendCommand",
      mapping_name="wc02_send_command", argument_name="sendCommand"},
    {capability_id="concertmirror08464.wc02BaudRate", command_name="setBaudRate",
      mapping_name="wc02_baud_rate", argument_name="baudRate"},
    {capability_id="concertmirror08464.wc02Parity", command_name="setParity",
      mapping_name="wc02_parity", argument_name="parity"},
    {capability_id="concertmirror08464.wc02StopBits", command_name="setStopBits",
      mapping_name="wc02_stop_bits", argument_name="stopBits"},
    {capability_id="concertmirror08464.wc02InvertCover", command_name="setInvertCover",
      mapping_name="wc02_invert_cover", argument_name="invertCover"},
  },
  protocol_writers = writers,
  runtime_start = local_event,
  zigbee_message_handler = receive,
  configure = function(driver, device) return each_lift(device, driver) end,
  parent_refresh = function(device) return each_lift(device) end,
}, {
  family.create_fingerprint("easyiot", "ZB-WC02"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zgw"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.covers.easyiot_zb_wc02", registrations = definitions, }
