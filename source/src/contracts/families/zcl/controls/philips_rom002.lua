local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.hue_wired_codec"
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local log = require "log"
local definitions, register = helpers.definition_registry()
local MODE_ID, ACTION_ID = "concertmirror08464.hueRomDeviceMode", "concertmirror08464.hueRomAction"
local function publish(device, id, attribute, value, component, event)
  if value == nil then return end
  device:emit_component_event({id = component or "main"}, capabilities.get_capability_definition(id, 1)[attribute](value, event))
end

local function read_mode(device) return zcl.read_attribute(device, 0, 0x0034, 1, 0x100B) end
local function write_mode(device, _, value, _, disable_response)
  local raw = codec.mode_to(value)
  if raw == nil then return false end
  local request = cluster_base.write_attribute(device, data_types.ClusterId(0),
    data_types.AttributeId(0x0034), data_types.Enum8(raw)):to_endpoint(1)
  request.body.zcl_header.frame_ctrl:set_mfg_specific()
  request.body.zcl_header.mfg_code = data_types.Uint16(0x100B)
  if disable_response then request.body.zcl_header.frame_ctrl:set_disable_default_response() end
  local sent = device:send(request)
  if sent == false then log.warn("ROM002 device_mode send rejected"); return false end
  read_mode(device)
  return true
end

local function scalar(value) return type(value) == "table" and value.value or value end
local function receive_action(rx, device)
  local endpoint = scalar(rx.address_header.src_endpoint)
  local cluster = scalar(rx.address_header.cluster)
  local profile = scalar(rx.address_header.profile)
  local header, body = rx.body.zcl_header, rx.body.zcl_body
  local command, manufacturer = scalar(header.cmd), scalar(header.mfg_code)
  if endpoint ~= 1 or profile ~= 0x0104 then return end
  local control = scalar(header.frame_ctrl)
  if type(control) == "number" and (control & 3 ~= 1 or cluster == 0xFC00 and control & 8 == 0) then return end
  local action, component, button
  if cluster == 0xFC00 and command == 0 and manufacturer == 0x100B then
    local raw_button, raw_type = scalar(body.button), scalar(body.type)
    if raw_button ~= nil and raw_type ~= nil then
      action, component, button = codec.notification(raw_button, raw_type)
    else
      action, component, button = codec.notification_payload(body.body_bytes)
    end
  elseif manufacturer == nil and cluster == 6 and command == 2 then action = "toggle"
  elseif manufacturer == nil and cluster == 8 and (command == 1 or command == 5) then
    local mode = scalar(body.move_mode or body.movemode)
    if mode == nil and type(body.body_bytes) == "string" and (#body.body_bytes == 2 or #body.body_bytes == 4) then
      mode = body.body_bytes:byte(1)
    end
    if mode == 0 or mode == 1 then action = mode == 1 and "brightness_move_down" or "brightness_move_up" end
  elseif manufacturer == nil and cluster == 8 and (command == 3 or command == 7) then action = "brightness_stop" end
  if action == nil then return end
  local sequence = scalar(header.seqno)
  if sequence ~= nil then
    -- Pinned utils.hasAlreadyProcessedMessage: endpoint-local last5 TSNs,10s TTL.
    local now = os.time()
    local transactions = device:get_field("hue_rom_transactions") or {}
    for _, entry in ipairs(transactions) do if entry.sequence == sequence and entry.expiry > now then return end end
    for index = #transactions, 1, -1 do if transactions[index].expiry <= now then table.remove(transactions, index) end end
    if #transactions > 4 then table.remove(transactions, 1) end
    transactions[#transactions + 1] = {sequence = sequence, expiry = now + 10}
    device:set_field("hue_rom_transactions", transactions)
  end
  publish(device, ACTION_ID, "action", action, "main", {state_change = true})
  if component then publish(device, "button", "button", button, component, {state_change = true}) end
end

local definition = {
  profile = "buttons-philips-rom002", component_to_endpoint_map = {main = 1, left = 1, right = 1},
  endpoint_to_component_map = {[1] = "main"},
  initial_custom_state_query = false,
  capability_commands = {{capability_id = MODE_ID, command_name = "setDeviceMode",
    mapping_name = "hue_rom_device_mode", argument_name = "deviceMode"}},
  zcl_clusters = {
    zcl.cluster_attribute(0, 0x0034, {name = "hue_rom_device_mode", endpoint = 1, component = "main", mfg_code = 0x100B,
      data_type = data_types.Enum8, suppress_optimistic_state = true, sender = write_mode,
      from_device = codec.mode_from, emit = function(device, value) return capabilities.get_capability_definition(MODE_ID, 1).deviceMode(value) end}),
  },
  configure = function(driver, device)
    -- Coordinator binds from the pinned definition; no light/group binding surface.
    zcl.bind_cluster(device, 6, driver.environment_info.hub_zigbee_eui, 1)
    zcl.bind_cluster(device, 0xFC00, driver.environment_info.hub_zigbee_eui, 1)
    write_mode(device, nil, "single_rocker", nil, true)
  end,
  runtime_start = function(device)
    for _, id in ipairs({"left", "right"}) do
      publish(device, "button", "supportedButtonValues", {"pushed", "held"}, id)
      publish(device, "button", "numberOfButtons", 1, id)
    end
    return true
  end,
  parent_refresh = function(device) read_mode(device); return true end,
}
for _, item in ipairs({{0xFC00, 0, 0x100B}, {6, 2}, {8, 1}, {8, 5}, {8, 3}, {8, 7}}) do
  definition.zcl_clusters[#definition.zcl_clusters + 1] = zcl.cluster_attribute(item[1], nil,
    {name = "hue_rom_action", endpoint = 1, mfg_code = item[3], command_id = item[2],
      read_only = true, command_extractor = receive_action})
end
register(definition, {helpers.create_fingerprint("Signify Netherlands B.V.", "ROM002")})
return {id = "zcl.controls.philips_rom002", registrations = definitions,}
