local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"
local json = require "st.json"
local safe_xy_to_hsv = require "st.utils.safe_xy_to_hsv"
local log = require "log"

local definitions, register = device_helpers.definition_registry()
local ENDPOINT, COLOR, NATIVE, MANUFACTURER = 11, 0x0300, 0xFC03, 0x100B
local PREFIX = "philips_essential_"
local EFFECTS = {candle = 1, fireplace = 2, colorloop = 3, sunrise = 9, sparkle = 10, opal = 11,
  glisten = 12, sunset = 13, underwater = 14, cosmos = 15, sunbeam = 16, enchant = 17}
local EFFECT_NAMES = {[0] = "none"}
for name, code in pairs(EFFECTS) do EFFECT_NAMES[code] = name end

local function publish(device, context, emitter, value)
  if value ~= nil then device:emit_component_event(context.component or {id = "main"}, emitter(device, value)) end
end

local function read_native(device)
  return zcl.read_attribute(device, NATIVE, 2, ENDPOINT, MANUFACTURER)
end

local function sync_effect(device)
  device.thread:call_with_delay(1, function() read_native(device) end)
end

local function native(device, payload)
  return zcl.send_raw_cluster_command(device, NATIVE, 0, payload, ENDPOINT, nil, MANUFACTURER)
end

local function receive_native(device, value, context)
  if type(value) ~= "string" or #value < 2 then return end
  local flags, position = string.unpack("<I2", value)
  if flags & 0xFE00 ~= 0 then return end
  local decoded = {}
  for _, field in ipairs({{1, 1}, {2, 1}, {4, 2}, {8, 4}, {16, 2}, {32, 1}, {256, 0}, {128, 1}, {64, 2}}) do
    if flags & field[1] ~= 0 then
      local size = field[2]
      if field[1] == 256 then
        if position > #value then return end
        size = value:byte(position) + 1
      end
      if position + size - 1 > #value then return end
      decoded[field[1]] = value:sub(position, position + size - 1)
      position = position + size
    end
  end
  if decoded[1] then publish(device, context, emit.switch(), decoded[1]:byte() ~= 0) end
  if decoded[2] and decoded[2]:byte() <= 254 then
    publish(device, context, emit.level(), math.floor(decoded[2]:byte() * 100 / 254 + 0.5))
  end
  if decoded[4] then
    local mired = string.unpack("<I2", decoded[4])
    if mired >= 153 and mired <= 447 then
      publish(device, context, emit.color_temperature(), math.floor(1000000 / mired + 0.5))
    end
  end
  if decoded[8] then
    local x, y = string.unpack("<I2I2", decoded[8])
    local hue, saturation = safe_xy_to_hsv(x, y)
    publish(device, context, emit.color_hue(), hue)
    publish(device, context, emit.color_saturation(), saturation)
  end
  if decoded[32] then
    local effect = EFFECT_NAMES[decoded[32]:byte()]
    if effect then
      device:set_field(PREFIX .. "effect", effect)
      device:set_field(PREFIX .. "requested_effect", nil)
      publish(device, context, emit.hueEssentialEffect(), effect)
    end
  end
  if decoded[128] then publish(device, context, emit.hueEssentialEffectSpeed(), decoded[128]:byte() / 255) end
end

local function rgb_to_xy(red, green, blue)
  local function correct(value) return value > 0.04045 and ((value + 0.055) / 1.055) ^ 2.4 or value / 12.92 end
  red, green, blue = correct(red), correct(green), correct(blue)
  local x = red * 0.664511 + green * 0.154324 + blue * 0.162028
  local y = red * 0.283881 + green * 0.668433 + blue * 0.047685
  local sum = x + y + red * 0.000088 + green * 0.07231 + blue * 0.986039
  if sum == 0 then return 0, 0 end
  return math.floor(x / sum * 10000 + 0.5) / 10000, math.floor(y / sum * 10000 + 0.5) / 10000
end

local function color_xy(value)
  if type(value) == "string" and value:match("^#?%x%x%x%x%x%x$") then
    local hex = value:gsub("^#", "")
    return rgb_to_xy(tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
      tonumber(hex:sub(5, 6), 16) / 255)
  end
  if type(value) == "string" then
    local ok, decoded = pcall(json.decode, value)
    if not ok then return end
    value = decoded
  end
  if type(value) ~= "table" then return end
  if type(value.x) == "number" and type(value.y) == "number" then return value.x, value.y end
  if value.hex then return color_xy(value.hex) end
  if type(value.rgb) == "string" then
    local red, green, blue = value.rgb:match("^([^,]+),([^,]+),([^,]+)$")
    value = {r = tonumber(red), g = tonumber(green), b = tonumber(blue)}
  end
  if type(value.r) == "number" and type(value.g) == "number" and type(value.b) == "number" then
    return rgb_to_xy(value.r / 255, value.g / 255, value.b / 255)
  end
  for _, format in ipairs({"hsv", "hsb", "hsl"}) do
    if type(value[format]) == "string" then
      local hue, saturation, third = value[format]:match("^([^,]+),([^,]+),([^,]+)$")
      value = {h = tonumber(hue), s = tonumber(saturation), [format == "hsl" and "l" or "v"] = tonumber(third)}
      break
    end
  end
  if value.hue == nil and value.h == nil and value.saturation == nil and value.s == nil then return end
  local hue, saturation = tonumber(value.hue or value.h) or 0, tonumber(value.saturation or value.s) or 100
  local brightness = tonumber(value.value or value.v or value.brightness or value.b) or 100
  if value.l ~= nil then
    local lightness = tonumber(value.l) / 100
    local raw_brightness = lightness + saturation / 100 * math.min(lightness, 1 - lightness)
    saturation = raw_brightness == 0 and 0 or 200 * (1 - lightness / raw_brightness)
    brightness = raw_brightness * 100
  end
  hue, saturation, brightness = (hue % 360) / 60, saturation / 100, brightness / 100
  local sector, fraction = math.floor(hue), hue % 1
  local low = brightness * (1 - saturation)
  local falling, rising = brightness * (1 - saturation * fraction), brightness * (1 - saturation * (1 - fraction))
  local rgb = ({{brightness, rising, low}, {falling, brightness, low}, {low, brightness, rising},
    {low, falling, brightness}, {rising, low, brightness}, {brightness, low, falling}})[sector + 1]
  return rgb_to_xy(rgb[1], rgb[2], rgb[3])
end

local function send_setting(device, mapping, value)
  if mapping.name == PREFIX .. "identify" then
    return zcl.send_raw_cluster_command(device, 3, 0, string.pack("<I2", 3), ENDPOINT)
  elseif mapping.name == PREFIX .. "effect" then
    local standard = ({blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255})[value]
    local sent, requested
    if value == "none" or value == "stop_hue_effect" or value == "finish_effect" or value == "stop_effect" then
      sent, requested = native(device, string.char(0x20, 0, 0)), "none"
      if standard then zcl.send_raw_cluster_command(device, 3, 0x40, string.char(standard, 0), ENDPOINT) end
    elseif EFFECTS[value] then
      sent, requested = native(device, string.char(0x21, 0, 1, EFFECTS[value])), value
      if sent ~= false then sync_effect(device) end
    elseif standard then
      return zcl.send_raw_cluster_command(device, 3, 0x40, string.char(standard, 0), ENDPOINT)
    else return false end
    -- This is pending command context, never a device-state event or persisted measurement.
    if sent ~= false then device:set_field(PREFIX .. "requested_effect", requested) end
    return sent
  elseif mapping.name == PREFIX .. "effect_speed" then
    if type(value) ~= "number" or value < 0 or value > 1 then return false end
    return native(device, string.char(0x80, 0, math.floor(value * 255)))
  elseif mapping.name == PREFIX .. "effect_color" then
    local x, y = color_xy(value)
    if x == nil or y == nil then return false end
    local active = device:get_field(PREFIX .. "requested_effect") or device:get_field(PREFIX .. "effect")
    local code = EFFECTS[active]
    local payload = string.pack("<I2I2I2", code and 0x28 or 8,
      math.floor(math.max(0, math.min(1, x)) * 65535), math.floor(math.max(0, math.min(1, y)) * 65535))
    if code then payload = payload .. string.char(code) end
    local sent = native(device, payload)
    if code and sent ~= false then sync_effect(device) end
    return sent
  end
  return false
end

local function send_hue(device, _, value)
  return zcl.send_raw_cluster_command(device, COLOR, 0x40,
    string.pack("<I2BI2BB", math.floor(value * 65535 / 100 + 0.5), 0, 0, 0, 0), ENDPOINT)
end

local function send_color(device, _, value)
  return zcl.send_raw_cluster_command(device, COLOR, 0x43,
    string.pack("<I2BI2BB", math.floor(value.hue * 65535 / 100 + 0.5),
      math.floor(value.saturation * 254 / 100 + 0.5), 0, 0, 0), ENDPOINT)
end

local function read_level_options(device, value)
  value = type(value) == "table" and value.value or value
  device:set_field(PREFIX .. "level_options", value)
  return value & 2 ~= 0 and "on" or "off"
end

local function write_level_options(device, raw, value)
  -- Preserve ExecuteIfOff and reserved bits, rather than clearing unrelated settings.
  raw = (raw & 0xFD) | (value == "on" and 2 or 0)
  local cluster_base = require "st.zigbee.cluster_base"
  device:send(cluster_base.write_attribute(device, data_types.ClusterId(8), data_types.AttributeId(0x000F),
    data_types.Bitmap8(raw)):to_endpoint(ENDPOINT))
  zcl.read_attribute(device, 8, 0x000F, ENDPOINT)
  return true
end

local function finish_dim_request(device, pending)
  device:set_field(PREFIX .. "dim_pending", nil)
  if pending.timer ~= nil then device.thread:cancel_timer(pending.timer) end
end

local function receive_dim_read(device, rx)
  local pending = device:get_field(PREFIX .. "dim_pending")
  if pending == nil or rx.address_header.src_endpoint.value ~= ENDPOINT or
      rx.address_header.cluster.value ~= 8 then return end
  local header, body = rx.body.zcl_header, rx.body.zcl_body
  if header.frame_ctrl:is_cluster_specific_set() or header.frame_ctrl:is_mfg_specific_set() or
      not header.frame_ctrl:is_direction_set() then return end
  if header.cmd.value == 0x0B and body.cmd.value == 0 and body.status.value ~= 0 then
    finish_dim_request(device, pending)
    log.warn("Hue Essential Level options read failed; dim-to-warm was not written")
  elseif header.cmd.value == 1 then
    for _, record in ipairs(body.attr_records or {}) do
      if record.attr_id.value == 0x000F then
        finish_dim_request(device, pending)
        if record.status.value == 0 and record.data.ID == 0x18 then
          write_level_options(device, record.data.value, pending.value)
        else
          log.warn("Hue Essential Level options read failed; dim-to-warm was not written")
        end
        return
      end
    end
  end
end

local function write_dim_to_warm(device, _, value)
  if value ~= "on" and value ~= "off" then return false end
  local pending = device:get_field(PREFIX .. "dim_pending")
  if pending ~= nil then
    pending.value = value
    return true
  end
  local raw = device:get_field(PREFIX .. "level_options")
  if raw ~= nil then return write_level_options(device, raw, value) end
  -- One bounded pending request per device; a newer command replaces its requested bit.
  pending = {value = value}
  device:set_field(PREFIX .. "dim_pending", pending)
  pending.timer = device.thread:call_with_delay(10, function()
    if device:get_field(PREFIX .. "dim_pending") == pending then
      device:set_field(PREFIX .. "dim_pending", nil)
      log.warn("Hue Essential Level options read timed out; dim-to-warm was not written")
    end
  end)
  zcl.read_attribute(device, 8, 0x000F, ENDPOINT)
  return true
end

local essential = {
  profile = "lights-philips-recent-essential",
  component_to_endpoint_map = {main = ENDPOINT},
  auto_on_before_light_command = false,
  initial_custom_state_query = false,
  zigbee_message_handler = receive_dim_read,
  color_temperature_range = {minimum = 2237, maximum = 6536},
  capability_commands = {
    {capability_id = "concertmirror08464.hueEssentialEffect", command_name = "setEffect",
      mapping_name = PREFIX .. "effect", argument_name = "effect"},
    {capability_id = "concertmirror08464.hueEssentialEffectSpeed", command_name = "setEffectSpeed",
      mapping_name = PREFIX .. "effect_speed", argument_name = "effectSpeed"},
    {capability_id = "concertmirror08464.hueEssentialEffectColor", command_name = "setEffectColor",
      mapping_name = PREFIX .. "effect_color", argument_name = "effectColor"},
    {capability_id = "concertmirror08464.hueEssentialPowerOnBehavior", command_name = "setPowerOnBehavior",
      mapping_name = PREFIX .. "power_on_behavior", argument_name = "powerOnBehavior"},
    {capability_id = "concertmirror08464.hueEssentialStartupCct", command_name = "setStartupColorTemperature",
      mapping_name = PREFIX .. "startup_color_temperature", argument_name = "startupColorTemperature"},
    {capability_id = "concertmirror08464.hueEssentialStartupCct", command_name = "usePreviousStartupColorTemperature",
      mapping_name = PREFIX .. "startup_color_temperature", value = "previous"},
    {capability_id = "concertmirror08464.hueEssentialDimToWarm", command_name = "setDimToWarm",
      mapping_name = PREFIX .. "dim_to_warm", argument_name = "dimToWarm"},
    {capability_id = "concertmirror08464.hueEssentialIdentify", command_name = "identify",
      mapping_name = PREFIX .. "identify", value = "identify"},
  },
  zcl_clusters = {
    zcl.switch({endpoint = ENDPOINT, configure_reporting = false}),
    zcl.level({endpoint = ENDPOINT, configure_reporting = false,
      to_device = function(value) local raw = math.floor(value * 254 / 100 + 0.5); return raw == 1 and 2 or raw end}),
    zcl.color_temperature({endpoint = ENDPOINT, configure_reporting = false,
      to_device = function(value) return math.max(153, math.min(447, math.floor(1000000 / value + 0.5))) end}),
    zcl.color_saturation({endpoint = ENDPOINT, configure_reporting = false}),
    zcl.color_hue({endpoint = ENDPOINT, configure_reporting = false, sender = send_hue}),
    zcl.color({endpoint = ENDPOINT, sender = send_color}),
    zcl.cluster_attribute(COLOR, 0x4000, {name = PREFIX .. "enhanced_hue", endpoint = ENDPOINT,
      read_only = true, data_type = data_types.Uint16, emit = emit.color_hue(),
      from_device = function(value) return math.floor(value * 100 / 65535 + 0.5) end}),
    zcl.cluster_attribute(NATIVE, 2, {name = PREFIX .. "native_state", endpoint = ENDPOINT, read_only = true,
      data_type = data_types.OctetString, mfg_code = MANUFACTURER, handler = receive_native}),
    zcl.cluster_attribute(6, 0x4003, {name = PREFIX .. "power_on_behavior", endpoint = ENDPOINT,
      data_type = data_types.Enum8, emit = emit.hueEssentialPowerOnBehavior(), converter = {
        from = function(value) return ({[0] = "off", [1] = "on", [2] = "toggle", [255] = "previous"})[value] end,
        to = function(value) return ({off = 0, on = 1, toggle = 2, previous = 255})[value] end,
      }}),
    zcl.cluster_attribute(COLOR, 0x4010, {name = PREFIX .. "startup_color_temperature", endpoint = ENDPOINT,
      data_type = data_types.Uint16, emit = emit.hueEssentialStartupCct(),
      from_device = function(value)
        if value == 65535 then return "previous" elseif value >= 153 and value <= 447 then return tostring(value) end
      end,
      to_device = function(value)
        if value == "previous" then return 65535 end
        local raw = tonumber(value)
        if raw and raw >= 153 and raw <= 447 and raw % 1 == 0 then return raw end
      end}),
    zcl.cluster_attribute(8, 0x000F, {name = PREFIX .. "dim_to_warm", endpoint = ENDPOINT,
      data_type = data_types.Bitmap8, emit = emit.hueEssentialDimToWarm(), sender = write_dim_to_warm,
      from_device = function(value, device) return read_level_options(device, value) end,
      suppress_optimistic_state = true}),
  },
  configure = function(_, device)
    for _, attribute in ipairs({0x400A, 0x400B, 0x400C}) do zcl.read_attribute(device, COLOR, attribute, ENDPOINT) end
    zcl.read_attribute(device, 8, 0x000F, ENDPOINT)
  end,
  runtime_start = function(device)
    device:emit_component_event({id = "main"}, capabilities.colorTemperature.colorTemperatureRange({
      value = {minimum = 2237, maximum = 6536}, unit = "K"}))
    return true
  end,
  parent_refresh = function(device)
    for _, pair in ipairs({{6, 0}, {8, 0}, {6, 0x4003}, {COLOR, 0}, {COLOR, 1}, {COLOR, 3}, {COLOR, 4},
      {COLOR, 7}, {COLOR, 8}, {COLOR, 0x4000}, {COLOR, 0x4010}, {8, 0x000F}}) do
      zcl.read_attribute(device, pair[1], pair[2], ENDPOINT)
    end
    read_native(device)
    return true
  end,
}

for _, mapping in ipairs(zcl.color_xy({endpoint = ENDPOINT})) do
  essential.zcl_clusters[#essential.zcl_clusters + 1] = mapping
end
for index, name in ipairs({"effect", "effect_speed", "effect_color", "identify"}) do
  essential.zcl_clusters[#essential.zcl_clusters + 1] = zcl.cluster_attribute(NATIVE, 0xFFFF - index, {
    name = PREFIX .. name, endpoint = ENDPOINT, write_only = true, suppress_optimistic_state = true,
    sender = send_setting,
  })
end

register(essential, {
  device_helpers.create_fingerprint("Signify Netherlands B.V.", "LCA016"),
  device_helpers.create_fingerprint("Signify Netherlands B.V.", "LCA017"),
  device_helpers.create_fingerprint("Signify Netherlands B.V.", "LCG008"),
  device_helpers.create_fingerprint("Signify Netherlands B.V.", "929004294901"),
  device_helpers.create_fingerprint("Signify Netherlands B.V.", "929004294903"),
})

return {id = "zcl.lights.philips_recent", registrations = definitions,}
