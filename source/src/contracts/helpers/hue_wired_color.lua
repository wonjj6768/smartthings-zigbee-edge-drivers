-- Derived from reviewed existing Hue color codec; exact input SHA in evidence.json.
local json = require "st.json"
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

return {convert = color_xy}
