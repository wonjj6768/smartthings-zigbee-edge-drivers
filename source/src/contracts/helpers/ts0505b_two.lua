-- Only the two ZHC TS0505B_2 fingerprints use these handlers.
local zcl = require "protocol.zcl"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local log = require "log"
local M = {}
local EP, COLOR, PREFIX = 1, 0x0300, "ts0505b_two_"
local function round(n) return math.floor(n + 0.5) end
local function within(v, lo, hi)
  return type(v) == "number" and v >= lo and v <= hi
end
local function integer(v, lo, hi)
  return within(v, lo, hi) and v % 1 == 0
end
local function read(device, cluster, attribute)
  return zcl.read_attribute(device, cluster, attribute, EP)
end
local function observe(device, key, value)
  device:set_field(PREFIX .. key, value, {persist = false})
end

function M.configure(_, device)
  for _, id in ipairs({0x400A, 0x400B, 0x400C}) do read(device, COLOR, id) end
  -- ZHC saveClusterAttributeKeyValue is a local override, never a ZCL write.
  observe(device, "color_capabilities", 29)
  read(device, 8, 0x000F)
end

local function valid_record(device, context, cluster, attr, wire_type)
  if not context or context.endpoint ~= EP or context.mfg_code ~= nil then return false end
  local rx = context.zb_rx
  if not rx then return false end
  local a, h = rx.address_header, rx.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if not peer or a.src_addr.value ~= peer or a.profile.value ~= 0x0104
      or a.cluster.value ~= cluster or a.src_endpoint.value ~= EP or a.dest_endpoint.value ~= EP
      or (h.frame_ctrl.value ~= 0x08 and h.frame_ctrl.value ~= 0x18)
      or (h.cmd.value ~= 0x0A and h.cmd.value ~= 1) then return false end
  for _, r in ipairs(rx.body.zcl_body.attr_records or {}) do
    if r.attr_id.value == attr and r.data ~= nil and r.data == context.typed_value then
      return r.data_type ~= nil and r.data_type.value == wire_type
        and (h.cmd.value == 0x0A or (r.status ~= nil and r.status.value == 0))
    end
  end
  return false
end

-- The original wire datatype is checked before saving even a private observation.
local attributes = {
  [6] = {[0] = 0x10},
  [8] = {[0] = 0x20, [0xF000] = 0x21, [0x000F] = 0x18},
  [COLOR] = {[0] = 0x20, [1] = 0x20, [7] = 0x21, [8] = 0x30},
}
function M.receive(v, device, context, mapping)
  local cluster, attr = mapping.cluster_id, mapping.attribute_id
  local kind = attributes[cluster] and attributes[cluster][attr]
  if not kind or not valid_record(device, context, cluster, attr, kind) then return end
  if type(v) == "table" then v = v.value end
  if cluster == 6 then
    if v == 0 or v == false then return false end
    if v == 1 or v == true then return true end
  elseif cluster == 8 then
    if attr == 0x000F and integer(v, 0, 255) then
      observe(device, "options", v)
      return (v & 2) ~= 0 and "on" or "off"
    elseif attr == 0 and integer(v, 0, 254) then
      observe(device, "level", v)
      return round(v * 100 / 254)
    elseif attr == 0xF000 and integer(v, 0, 1000) then
      -- tuyaFz.brightness maps 0..1000 to 0..255. Keep Edge's 0..100 projection.
      observe(device, "level", round(v * 255 / 1000))
      return round(v / 10)
    end
  elseif attr == 8 then
    observe(device, "mode", integer(v, 0, 2) and v or nil)
    return nil -- internal ColorMode only
  elseif attr == 7 and integer(v, 153, 500) then
    observe(device, "mired", v)
    return round(1000000 / v)
  elseif (attr == 0 or attr == 1) and integer(v, 0, 254) then
    observe(device, attr == 0 and "hue" or "saturation", v)
    return round(v * 100 / 254)
  end
end

local effects = {blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255}
local power_modes = {initial = 0, previous = 1, customized = 2}
local function power_payload(device, mode)
  if mode ~= 2 then return string.char(0, mode) .. string.rep("\0", 10) end
  local level, color_mode = device:get_field(PREFIX .. "level"), device:get_field(PREFIX .. "mode")
  local hue, sat = device:get_field(PREFIX .. "hue"), device:get_field(PREFIX .. "saturation")
  local ct = device:get_field(PREFIX .. "mired")
  if level and color_mode == 0 and hue and sat then
    local v = math.max(10, math.min(1000, round(level / 254 * 1000)))
    -- fromZigbee rounds currentHue to degrees and saturation to whole percent first.
    return string.pack(">BBI2I2I2I2I2", 0, 2, round(hue * 360 / 254), round(sat * 100 / 254) * 10, v, 0, 0)
  elseif level and color_mode == 2 and ct then
    local v = math.max(10, math.min(1000, round(level / 254 * 1000)))
    return string.pack(">BBI2I2I2I2I2", 0, 2, 0, 0, 0, v, round((500 - ct) / 347 * 1000))
  end
  -- No inferred startup state. Read the missing inputs and require a new explicit command.
  if not level then read(device, 8, 0) end
  read(device, COLOR, 8)
  for _, attr in ipairs({0, 1, 7}) do read(device, COLOR, attr) end
  log.info("TS0505B_2 customized startup withheld until HS or CT and level are reported")
end

local function dim_to_warm(device, value)
  if value ~= "on" and value ~= "off" then return false end
  local old = device:get_field(PREFIX .. "options")
  if old == nil then
    read(device, 8, 0x000F)
    log.info("TS0505B_2 requires observed Level Options before write")
    return false
  end
  local raw = (old & 0xFD) | (value == "on" and 2 or 0)
  local request = cluster_base.write_attribute(device, types.ClusterId(8), types.AttributeId(0x000F),
    types.Bitmap8(raw)):to_endpoint(EP)
  if device:send(request) == false then return false end
  observe(device, "options", nil)
  read(device, 8, 0x000F)
  return true
end

local function encode(device, name, value, fade)
  if name == "switch" and type(value) == "boolean" then
    return 6, value and 1 or 0, ""
  elseif name == "brightness" and within(value, 0, 100) and integer(fade, 0, 65535) then
    return 8, 4, string.pack("<BI2BB", round(value * 254 / 100), fade, 0, 0)
  elseif name == "color_temperature" and integer(value, 2000, 6536) then
    return COLOR, 0x0A, string.pack("<I2I2BB", round(1000000 / value), 0, 0, 0)
  elseif name == "color_hue" and within(value, 0, 100) then
    return COLOR, 0, string.pack("<BBI2BB", round(value * 254 / 100), 0, 0, 0, 0)
  elseif name == "color_saturation" and within(value, 0, 100) then
    return COLOR, 3, string.pack("<BI2BB", round(value * 254 / 100), 0, 0, 0)
  elseif name == "color" and type(value) == "table"
      and within(value.hue, 0, 100) and within(value.saturation, 0, 100) then
    return COLOR, 6, string.pack("<BBI2BB", round(value.hue * 254 / 100), round(value.saturation * 254 / 100), 0, 0, 0)
  elseif name == "ts0505b_two_effect" then
    if effects[value] then return 3, 0x40, string.char(effects[value], 0) end
    if value == "colorloop" then return COLOR, 1, string.char(1, 17, 0, 0) end
    if value == "stop_colorloop" then return COLOR, 1, string.char(0, 1, 0, 0) end
  elseif name == "ts0505b_two_do_not_disturb" and (value == "enabled" or value == "disabled") then
    return COLOR, 0xFA, string.char(value == "enabled" and 1 or 0)
  elseif name == "ts0505b_two_color_power_on_behavior" and power_modes[value] then
    return COLOR, 0xF9, power_payload(device, power_modes[value])
  end
end

function M.send(device, mapping, value, context)
  if context.endpoint ~= EP or (context.component_id and context.component_id ~= "main") then return false end
  local name = mapping.name
  if name == "ts0505b_two_dim_to_warm" then return dim_to_warm(device, value) end
  local cluster, cmd, body = encode(device, name, value, context.transition_time or 0)
  if not body or zcl.send_raw_cluster_command(device, cluster, cmd, body, EP) == false then return false end
  -- A successful send invalidates observations, but never supplies a new state.
  if cluster == 6 then
    read(device, 6, 0)
  elseif cluster == 8 then
    observe(device, "level", nil)
    read(device, 8, 0)
  elseif cluster == COLOR and cmd == 1 then
    observe(device, "hue", nil)
    observe(device, "mode", nil)
    if value == "stop_colorloop" then
      device.thread:call_with_delay(0.1, function()
        read(device, COLOR, 0)
        read(device, COLOR, 8)
      end, "TS0505B_2 colorloop stopped")
    end
  elseif cluster == COLOR and cmd < 0xF0 then
    -- The app separately reads the changed color attribute(s) after two seconds.
    observe(device, "mode", nil)
    if cmd == 0 or cmd == 6 then observe(device, "hue", nil) end
    if cmd == 3 or cmd == 6 then observe(device, "saturation", nil) end
    if cmd == 0x0A then observe(device, "mired", nil) end
    read(device, COLOR, 8)
  end
  return true
end
return M
