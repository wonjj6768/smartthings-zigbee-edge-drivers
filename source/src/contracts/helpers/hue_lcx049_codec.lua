-- LCX049 value/wire codec. No SDK, registry, network, state or file I/O.
local C = {}
C.effects = {candle = 1, fireplace = 2, colorloop = 3, sunrise = 9, sparkle = 10,
  opal = 11, glisten = 12, sunset = 13, underwater = 14, cosmos = 15, sunbeam = 16, enchant = 17}
C.effect_names = {[0] = "none"}
for name, code in pairs(C.effects) do C.effect_names[code] = name end
C.styles = {linear = 0, scattered = 2, mirrored = 4}
C.style_names = {[0] = "linear", [2] = "scattered", [4] = "mirrored"}
function C.number(v, lo, hi, step)
  return type(v) == "number" and v == v and v >= lo and v <= hi
    and (not step or math.abs(v / step - math.floor(v / step + 0.5)) < 1e-7)
end
local function round(v) return math.floor(v + 0.5) end
local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
function C.level_to(v)
  if not C.number(v, 0, 100) then return end
  local raw = round(v * 254 / 100)
  return raw == 1 and 2 or raw
end
function C.level_from(v)
  if C.number(v, 0, 254, 1) then return round(v * 100 / 254) end
end
function C.mired_from(v)
  if C.number(v, 153, 500, 1) then return round(1000000 / v) end
end
function C.mired_to(v)
  if C.number(v, 2000, 6536) then return clamp(round(1000000 / v), 153, 500) end
end
function C.startup_from(v)
  if v == 65535 or C.number(v, 153, 500, 1) then return v end
end
function C.rgb_xy(r, g, b, gamma)
  if not C.number(r, 0, 255) or not C.number(g, 0, 255) or not C.number(b, 0, 255) then return end
  r, g, b = r / 255, g / 255, b / 255
  if gamma then
    local function correct(v) return v > 0.04045 and ((v + 0.055) / 1.055) ^ 2.4 or v / 12.92 end
    r, g, b = correct(r), correct(g), correct(b)
  end
  local x = r * 0.664511 + g * 0.154324 + b * 0.162028
  local y = r * 0.283881 + g * 0.668433 + b * 0.047685
  local total = x + y + r * 0.000088 + g * 0.07231 + b * 0.986039
  if total == 0 then return 0, 0 end
  return x / total, y / total
end
function C.hex_xy(v, gamma)
  if type(v) ~= "string" or not v:match("^#?%x%x%x%x%x%x$") then return end
  local hex = v:gsub("^#", "")
  return C.rgb_xy(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16),
    tonumber(hex:sub(5, 6), 16), gamma)
end
function C.hs_rgb(h, s, v)
  if not C.number(h, 0, 360) or not C.number(s, 0, 100) or not C.number(v, 0, 100) then return end
  h, s, v = (h % 360) / 60, s / 100, v / 100
  local sector, f = math.floor(h), h % 1
  local a, b, c = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
  local rgb = ({{v, c, a}, {b, v, a}, {a, v, c}, {a, b, v}, {c, a, v}, {v, a, b}})[sector + 1]
  return rgb[1] * 255, rgb[2] * 255, rgb[3] * 255
end
function C.color_xy(v)
  if type(v) == "string" then
    local x, y = C.hex_xy(v, true)
    if x then return round(x * 10000) / 10000, round(y * 10000) / 10000 end
    return
  end
  if type(v) ~= "table" then return end
  if C.number(v.x, 0, 1) and C.number(v.y, 0, 1) then return v.x, v.y end
  if v.hex then return C.color_xy(v.hex) end
  local r, g, b = v.r, v.g, v.b
  if type(v.rgb) == "string" then
    r, g, b = v.rgb:match("^([^,]+),([^,]+),([^,]+)$")
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
  end
  local h, s, brightness = v.hue or v.h, v.saturation or v.s, v.value or v.v or v.brightness
  for _, format in ipairs({"hsv", "hsb", "hsl"}) do
    if type(v[format]) == "string" then
      local third
      h, s, third = v[format]:match("^([^,]+),([^,]+),([^,]+)$")
      h, s, third = tonumber(h), tonumber(s), tonumber(third)
      if format == "hsl" then
        if not C.number(s, 0, 100) or not C.number(third, 0, 100) then return end
        local lightness = third / 100
        local raw = lightness + s / 100 * math.min(lightness, 1 - lightness)
        s, brightness = raw == 0 and 0 or 200 * (1 - lightness / raw), raw * 100
      else brightness = third end
      break
    end
  end
  if h ~= nil or s ~= nil then r, g, b = C.hs_rgb(h or 0, s or 100, brightness or 100) end
  if r == nil then return end
  local x, y = C.rgb_xy(r, g, b, true)
  if x then return round(x * 10000) / 10000, round(y * 10000) / 10000 end
end
function C.xy_rgb(x, y)
  if not C.number(x, 0, 1) or not C.number(y, 0, 1) then return end
  if y == 0 then return 0, 0, 0 end
  local X, Z = x / y, (1 - x - y) / y
  local r, g, b = X * 1.656492 - 0.354851 - Z * 0.255038,
    -X * 0.707196 + 1.655397 + Z * 0.036152, X * 0.051713 - 0.121364 + Z * 1.011530
  local maximum = math.max(1, r, g, b)
  return clamp(r / maximum, 0, 1), clamp(g / maximum, 0, 1), clamp(b / maximum, 0, 1)
end
function C.xy_hs(x, y)
  local r, g, b = C.xy_rgb(x, y)
  if not r then return end
  local hi, lo = math.max(r, g, b), math.min(r, g, b)
  local delta, h = hi - lo, 0
  if delta > 0 then
    if hi == r then h = ((g - b) / delta) % 6
    elseif hi == g then h = (b - r) / delta + 2 else h = (r - g) / delta + 4 end
  end
  return h * 100 / 6, hi == 0 and 0 or delta / hi * 100
end
function C.xy_hex(x, y)
  local r, g, b = C.xy_rgb(x, y)
  if not r then return end
  return string.format("#%02x%02x%02x", round(r * 255), round(g * 255), round(b * 255))
end
function C.effect(v)
  local standard = ({blink = 0, breathe = 1, okay = 2, channel_change = 11,
    finish_effect = 254, stop_effect = 255})[v]
  if v == "none" or v == "stop_hue_effect" or v == "finish_effect" or v == "stop_effect" then
    return string.char(0x20, 0, 0), standard and string.char(standard, 0)
  elseif C.effects[v] then return string.char(0x21, 0, 1, C.effects[v])
  elseif standard then return nil, string.char(standard, 0) end
end
function C.speed(v)
  if C.number(v, 0, 1) then return string.char(0x80, 0, math.floor(v * 255)) end
end
function C.params(scale, offset)
  if C.number(scale, 0, 31, 0.125) and C.number(offset, 0, 31, 0.125) then
    return string.char(0x40, 0, round(scale * 8), round(offset * 8))
  end
end
function C.effect_color(v, observed_effect)
  local x, y = C.color_xy(v)
  if x == nil or y == nil then return end
  local code = C.effects[observed_effect]
  return string.pack("<I2I2I2", code and 0x28 or 8, math.floor(x * 65535), math.floor(y * 65535))
    .. (code and string.char(code) or "")
end
function C.gradient(colors, style, transition)
  if type(colors) ~= "table" or #colors < 1 or #colors > 9 or C.styles[style] == nil then return end
  local count = 0
  for k in pairs(colors) do
    if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or k > #colors then return end
    count = count + 1
  end
  if count ~= #colors then return end
  if transition ~= nil and not C.number(transition, 0, 6553.5) then return end
  local payload = {}
  for i = #colors, 1, -1 do
    local x, y = C.hex_xy(colors[i], false)
    if x == nil then return end
    x, y = round(clamp(x / 0.7347, 0, 1) * 4095), round(clamp(y / 0.8264, 0, 1) * 4095)
    payload[#payload + 1] = string.char(x & 255, ((y & 15) << 4) | (x >> 8), y >> 4)
  end
  return string.pack("<I2I2BBBB", 0x150, transition == nil and 4 or round(transition * 10),
    4 + #colors * 3, #colors << 4, C.styles[style], 0) .. "\0" .. table.concat(payload)
    .. string.char(#colors << 3, 0)
end
function C.gradient_style(observed, style)
  if type(observed) ~= "string" or C.style_names[C.styles[style]] == nil then return end
  return string.pack("<I2", 0x100) .. observed:sub(1, 2)
    .. string.char(C.styles[style]) .. observed:sub(4)
end
function C.native_from(v)
  if type(v) ~= "string" or #v < 2 then return end
  local flags, pos = string.unpack("<I2", v)
  if flags & 0xFE00 ~= 0 then return end
  local fields = {}
  for _, field in ipairs({{1, 1}, {2, 1}, {4, 2}, {8, 4}, {16, 2}, {32, 1}, {256, 0}, {128, 1}, {64, 2}}) do
    if flags & field[1] ~= 0 then
      local size = field[2]
      if field[1] == 256 then
        if pos > #v then return end
        size = v:byte(pos) + 1
      end
      if pos + size - 1 > #v then return end
      fields[field[1]], pos = v:sub(pos, pos + size - 1), pos + size
    end
  end
  if pos ~= #v + 1 then return end
  local d = {}
  if fields[1] and fields[1]:byte() <= 1 then d.switch = fields[1]:byte() == 1 end
  if fields[2] then d.level = C.level_from(fields[2]:byte()) end
  if fields[4] then d.temperature = C.mired_from(string.unpack("<I2", fields[4])) end
  if fields[8] then
    local x, y = string.unpack("<I2I2", fields[8])
    if x ~= 65535 and y ~= 65535 then d.x, d.y = x / 65535, y / 65535 end
  end
  if fields[16] then d.transition = string.unpack("<I2", fields[16]) / 10 end
  if fields[32] then d.effect = C.effect_names[fields[32]:byte()] end
  if fields[128] then d.speed = fields[128]:byte() / 255 end
  if fields[64] then
    local scale, offset = fields[64]:byte(1, 2)
    d.scale, d.offset = scale / 8, offset / 8
  end
  if fields[256] then
    local f = fields[256]
    if #f < 5 then return end
    local size, count_byte, style = f:byte(1, 3)
    local count = count_byte >> 4
    if count < 1 or count > 9 or count_byte & 15 ~= 0 or size ~= 4 + 3 * count
        or #f ~= size + 1 or C.style_names[style] == nil or f:byte(4) ~= 0 or f:byte(5) ~= 0 then return end
    d.colors, d.xy, d.style, d.gradient_raw = {}, {}, C.style_names[style], f
    for i = 0, count - 1 do
      local a, b, c = f:byte(6 + i * 3, 8 + i * 3)
      local x, y = ((b & 15) * 256 + a) / 4095 * 0.7347, (c * 16 + (b >> 4)) / 4095 * 0.8264
      d.colors[#d.colors + 1], d.xy[#d.xy + 1] = C.xy_hex(x, y), {x = x, y = y}
    end
  end
  return d
end
return C
