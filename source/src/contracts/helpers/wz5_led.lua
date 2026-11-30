local zcl = require "protocol.zcl"
local data_types = require "st.zigbee.data_types"
local emit = require "capabilities.events.all"

local M = {}
local prefix = "_wz5_"
local function remember(device, key, value)
  device:set_field(prefix .. key, value, {persist = true})
end
local function percent(value)
  if type(value) ~= "number" then return nil end
  return math.max(0, math.min(100, value))
end
local function current(device, name)
  local value = device:get_field(prefix .. name)
  if value == nil then value = device:get_latest_state("main", "colorControl", name) end
  return percent(value)
end
local function shallow_copy(source)
  local result = {}
  for key, value in pairs(source) do result[key] = value end
  return result
end

-- This controller's LevelControl cluster changes the white channel only.
-- Preserve the generic HS/CT commands, but send RGB brightness as H/S/B.
function M.create(base)
  local definition = shallow_copy(base)
  definition.fingerprints, definition.device_variants = nil, nil
  definition.zcl_clusters = {}
  local function original(device, name, value, context)
    return zcl.send_named_command(device, base.zcl_clusters, name, value, context)
  end
  local sender, resume, mode
  local function request_state(device)
    if device:get_field(prefix .. "rgb_mode") == nil then zcl.read_mapping(device, mode) end
    for _, item in ipairs(definition.zcl_clusters) do
      local attribute = item.name == "color_hue" and "hue" or item.name == "color_saturation" and "saturation"
      if attribute and current(device, attribute) == nil then zcl.read_mapping(device, item) end
    end
  end
  sender = function(device, mapping, value, context)
    local name, endpoint = mapping.name, context.endpoint or 1
    if name == "brightness" then
      local level = percent(value)
      if level == nil then return false end
      local rgb = device:get_field(prefix .. "rgb_mode")
      local hue, saturation = current(device, "hue"), current(device, "saturation")
      if rgb == nil or (rgb and (hue == nil or saturation == nil)) then
        -- Keep only the latest level request for this device; reports resume it.
        device:set_field(prefix .. "pending_level", {value = level, context = context, mapping = mapping})
        request_state(device)
        return true
      end
      if not rgb then return original(device, name, value, context) end
      hue = math.floor(hue * 360 / 100 + 0.5) % 360
      saturation = math.floor(saturation * 10 + 0.5)
      local level_254 = math.floor(level * 254 / 100 + 0.5)
      local brightness = math.floor(level_254 * 1000 / 254 + 0.5)
      if level > 0 and device:get_latest_state("main", "switch", "switch") ~= "on" then
        if not original(device, "switch", true, context) then return false end
      end
      if zcl.send_raw_cluster_command(device, 0x0300, 0xE1,
        string.pack("<I2I2I2", hue, saturation, brightness), endpoint) == false then return false end
      if level == 0 then original(device, "switch", false, context) end
      device:emit_component_event(context.component or {id = context.component_id or "main"}, emit.level()(device, level))
      return true
    end

    local rgb = name ~= "color_temperature"
    if device:get_field(prefix .. "rgb_mode") ~= rgb then
      if zcl.send_raw_cluster_command(device, 0x0300, 0xF0, string.char(rgb and 1 or 0), endpoint) == false then return false end
    end
    if not original(device, name, value, context) then return false end
    remember(device, "rgb_mode", rgb)
    if name == "color" then
      if percent(value.hue) then remember(device, "hue", percent(value.hue)) end
      if percent(value.saturation) then remember(device, "saturation", percent(value.saturation)) end
    elseif name == "color_hue" then remember(device, "hue", percent(value))
    elseif name == "color_saturation" then remember(device, "saturation", percent(value)) end
    resume(device)
    return true
  end
  resume = function(device)
    local pending = device:get_field(prefix .. "pending_level")
    local rgb = device:get_field(prefix .. "rgb_mode")
    if not pending or rgb == nil or (rgb and (current(device, "hue") == nil or current(device, "saturation") == nil)) then return end
    device:set_field(prefix .. "pending_level", nil)
    sender(device, pending.mapping, pending.value, pending.context)
  end

  for _, mapping in ipairs(base.zcl_clusters) do
    local copy = shallow_copy(mapping)
    local name = mapping.name
    if name == "brightness" or name == "color" or name == "color_hue"
        or name == "color_saturation" or name == "color_temperature" then
      copy.sender = sender
    end
    if name == "color_hue" or name == "color_saturation" then
      local previous = copy.handler
      copy.handler = function(device, value, context, own_mapping)
        local raw = context.raw_value
        if type(raw) == "number" and raw >= 0 and raw <= 254 then
          remember(device, name == "color_hue" and "hue" or "saturation", raw * 100 / 254)
        end
        if previous then previous(device, value, context, own_mapping) end
        resume(device)
      end
      copy.read_on_configure = true
    end
    definition.zcl_clusters[#definition.zcl_clusters + 1] = copy
  end
  local function mode_mapping()
    return zcl.cluster_attribute(0x0300, 0xF000, {
    name = "wz5_rgb_mode", endpoint = 1, data_type = data_types.Uint8,
    read_only = true, read_on_configure = true,
    from_device = function(value, device)
      if value == 0 or value == 1 then
        remember(device, "rgb_mode", value == 1)
        resume(device)
      end
      return nil
    end,
    })
  end
  mode = mode_mapping()
  definition.zcl_clusters[#definition.zcl_clusters + 1] = mode
  local previous_start = definition.runtime_start
  definition.runtime_start = function(device, ...)
    if previous_start then previous_start(device, ...) end
    -- Persisted command/report state is usable immediately; refresh it after a reconnect.
    zcl.read_mapping(device, mode)
    for _, mapping in ipairs(definition.zcl_clusters) do
      if mapping.name == "color_hue" or mapping.name == "color_saturation" then zcl.read_mapping(device, mapping) end
    end
    return true
  end
  return definition
end

return M
