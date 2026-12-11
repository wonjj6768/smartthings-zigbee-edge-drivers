local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.hue_wired_codec"
local color_xy = require "contracts.helpers.hue_wired_color"
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local log = require "log"
local definitions, register = helpers.definition_registry()
local PREFIX = "hue_lwm_"
local MODE_ID = "concertmirror08464.hueLwmDeviceMode"
local function event(device, id, attribute, value)
  if value ~= nil then device:emit_component_event({id = "main"}, capabilities.get_capability_definition(id, 1)[attribute](value)) end
end
local function read_native(device) return zcl.read_attribute(device, 0xFC03, 2, 11, 0x100B) end
local function sync_native(device)
  if device:get_field(PREFIX .. "sync_pending") then return end
  device:set_field(PREFIX .. "sync_pending", true)
  device.thread:call_with_delay(1, function()
    device:set_field(PREFIX .. "sync_pending", nil)
    read_native(device)
  end)
end
local function native(device, payload)
  local sent = zcl.send_raw_cluster_command(device, 0xFC03, 0, payload, 11, nil, 0x100B)
  if sent ~= false then sync_native(device) else log.warn("LWM007 native command send rejected") end
  return sent
end
local function read_mode(device) return zcl.read_attribute(device, 0, 0x0034, 1, 0x100B) end
local function write_mode(device, _, value)
  local raw = codec.mode_to(value)
  if raw == nil then return false end
  local request = cluster_base.write_attribute(device, data_types.ClusterId(0),
    data_types.AttributeId(0x0034), data_types.Enum8(raw)):to_endpoint(1)
  request.body.zcl_header.frame_ctrl:set_mfg_specific()
  request.body.zcl_header.mfg_code = data_types.Uint16(0x100B)
  if device:send(request) == false then log.warn("LWM007 device_mode send rejected"); return false end
  read_mode(device)
  return true
end
local function receive_native(device, value)
  local decoded = codec.native_from(value)
  if decoded == nil then return end
  if decoded.switch ~= nil then event(device, "switch", "switch", decoded.switch and "on" or "off") end
  event(device, "switchLevel", "level", decoded.level)
  if decoded.effect ~= nil then
    device:set_field(PREFIX .. "effect", decoded.effect)
    device:set_field(PREFIX .. "requested_effect", nil)
    event(device, "concertmirror08464.hueLwmEffect", "effect", decoded.effect)
  end
  event(device, "concertmirror08464.hueLwmEffectSpeed", "effectSpeed", decoded.speed)
end
local function send_setting(device, mapping, value)
  if mapping.name == PREFIX .. "identify" then
    local payload = codec.identify(value)
    if payload == nil then return false end
    return zcl.send_raw_cluster_command(device, 3, 0, payload, 11)
  elseif mapping.name == PREFIX .. "effect" then
    local payload, standard, requested = codec.effect(value)
    if payload == nil and standard == nil then return false end
    if payload and native(device, payload) == false then return false end
    if requested then device:set_field(PREFIX .. "requested_effect", requested) end
    if standard then return zcl.send_raw_cluster_command(device, 3, 0x40, standard, 11) end
    return true
  elseif mapping.name == PREFIX .. "effect_speed" then
    local payload = codec.speed(value)
    return payload ~= nil and native(device, payload) or false
  elseif mapping.name == PREFIX .. "effect_color" then
    local x, y = color_xy.convert(value)
    if x == nil or y == nil or x ~= x or y ~= y then return false end
    local active = device:get_field(PREFIX .. "requested_effect") or device:get_field(PREFIX .. "effect")
    local effect = codec.native_effect(active)
    local payload = string.pack("<I2I2I2", effect and 0x28 or 8,
      math.floor(math.max(0, math.min(1, x)) * 65535), math.floor(math.max(0, math.min(1, y)) * 65535))
    if effect then payload = payload .. string.char(effect) end
    return native(device, payload)
  end
  return false
end
local function write_recovery(device, _, value)
  local raw = ({off = 0, on = 1, toggle = 2, previous = 255})[value]
  if raw == nil then return false end
  local request = cluster_base.write_attribute(device, data_types.ClusterId(6),
    data_types.AttributeId(0x4003), data_types.Enum8(raw)):to_endpoint(11)
  if device:send(request) == false then return false end
  zcl.read_attribute(device, 6, 0x4003, 11)
  return true
end
local definition = {
  profile = "lights-philips-lwm007", component_to_endpoint_map = {main = 11},
  auto_on_before_light_command = false, initial_custom_state_query = false,
  capability_commands = {
    {capability_id = MODE_ID, command_name = "setDeviceMode", argument_name = "deviceMode", mapping_name = PREFIX .. "device_mode"},
    {capability_id = "concertmirror08464.hueLwmPowerOnBehavior", command_name = "setPowerOnBehavior", argument_name = "powerOnBehavior", mapping_name = PREFIX .. "power_on_behavior"},
    {capability_id = "concertmirror08464.hueLwmEffect", command_name = "setEffect", argument_name = "effect", mapping_name = PREFIX .. "effect"},
    {capability_id = "concertmirror08464.hueLwmEffectSpeed", command_name = "setEffectSpeed", argument_name = "effectSpeed", mapping_name = PREFIX .. "effect_speed"},
    {capability_id = "concertmirror08464.hueLwmEffectColor", command_name = "setEffectColor", argument_name = "effectColor", mapping_name = PREFIX .. "effect_color"},
    {capability_id = "concertmirror08464.hueLwmIdentify", command_name = "identify", value = 3, mapping_name = PREFIX .. "identify"},
    {capability_id = "concertmirror08464.hueLwmIdentify", command_name = "identifyFor", argument_name = "duration", mapping_name = PREFIX .. "identify"},
  },
  zcl_clusters = {
    zcl.switch({endpoint = 11, suppress_optimistic_state = true,
      minimum_interval = 0, maximum_interval = 65000, reportable_change = 1}),
    zcl.level({endpoint = 11, suppress_optimistic_state = true, to_device = codec.level_to,
      from_device = codec.level_from, minimum_interval = 5, maximum_interval = 65000, reportable_change = 1}),
    zcl.cluster_attribute(0, 0x0034, {name = PREFIX .. "device_mode", endpoint = 1, mfg_code = 0x100B,
      data_type = data_types.Enum8, suppress_optimistic_state = true, sender = write_mode,
      from_device = codec.mode_from, emit = function(_, value) return capabilities.get_capability_definition(MODE_ID, 1).deviceMode(value) end}),
    zcl.cluster_attribute(6, 0x4003, {name = PREFIX .. "power_on_behavior", endpoint = 11,
      data_type = data_types.Enum8, suppress_optimistic_state = true, sender = write_recovery,
      from_device = function(value) return ({[0] = "off", [1] = "on", [2] = "toggle", [255] = "previous"})[value] end,
      emit = function(_, value) return capabilities.get_capability_definition("concertmirror08464.hueLwmPowerOnBehavior", 1).powerOnBehavior(value) end}),
    zcl.cluster_attribute(0xFC03, 2, {name = PREFIX .. "native_state", endpoint = 11, mfg_code = 0x100B,
      read_only = true, data_type = data_types.OctetString, handler = receive_native}),
  },
  configure = function(driver, device)
    -- SDK configure binds EP11 OnOff/Level and builds reporting from these mappings.
    read_mode(device)
  end,
  parent_refresh = function(device)
    read_mode(device)
    for _, item in ipairs({{6, 0}, {8, 0}, {6, 0x4003}}) do zcl.read_attribute(device, item[1], item[2], 11) end
    read_native(device)
    return true
  end,
}
for _, item in ipairs({{"effect", 0xFC03}, {"effect_speed", 0xFC03}, {"effect_color", 0xFC03}, {"identify", 3}}) do
  definition.zcl_clusters[#definition.zcl_clusters + 1] = zcl.cluster_attribute(item[2], 0xFFF0 + #definition.zcl_clusters,
    {name = PREFIX .. item[1], endpoint = 11, write_only = true, suppress_optimistic_state = true, sender = send_setting})
end
register(definition, {helpers.create_fingerprint("Signify Netherlands B.V.", "LWM007")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-lgu"},
})
-- ZCL REPORTING CAPABILITIES END

return {id = "zcl.lights.philips_lwm007", registrations = definitions,}
