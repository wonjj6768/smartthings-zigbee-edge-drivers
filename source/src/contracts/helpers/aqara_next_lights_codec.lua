-- ZHC 3602110: FC0F lumi.ts:18-363; standard ColorControl lib/color.ts.
-- Pure Lua 5.3: no SDK, network, files, device state or default measurements.
local M = {}
local floor = math.floor
local function round(v) return floor(v + 0.5) end

function M.number(v, low, high, step)
  return type(v) == "number" and v == v and v >= low and v <= high
    and (not step or math.abs(v / step - round(v / step)) < 0.000001)
end

function M.level_to_wire(v)
  if M.number(v, 0, 100, 1) then return round(v * 254 / 100) end
end

function M.level_from_wire(v)
  if M.number(v, 0, 254, 1) then return round(v * 100 / 254) end
end

function M.kelvin_to_mired(v)
  if M.number(v, 2000, 9009, 1) then return math.max(111, math.min(500, round(1000000 / v))) end
end

function M.mired_to_kelvin(v)
  if M.number(v, 111, 500, 1) then return round(1000000 / v) end
end

function M.startup(v)
  if v == 65535 or M.number(v, 111, 500, 1) then return v end
end

function M.fade(v)
  if M.number(v, 0, 10, 0.5) then return round(v * 10) end
end

function M.option(raw, mask, enabled)
  if not M.number(raw, 0, 255, 1) or (enabled ~= "on" and enabled ~= "off") then return end
  return (raw & (0xff ~ mask)) | (enabled == "on" and mask or 0)
end

function M.hsv_to_rgb(h, s) -- public standard capability h,s are percent
  if not M.number(h, 0, 100) or not M.number(s, 0, 100) then return end
  local sector = (h % 100) * 6 / 100
  local i, f, low = floor(sector), sector % 1, 1 - s / 100
  local down, up = 1 - s / 100 * f, 1 - s / 100 * (1 - f)
  local rgb = ({{1, up, low}, {down, 1, low}, {low, 1, up},
    {low, down, 1}, {up, low, 1}, {1, low, down}})[i + 1]
  return rgb[1] * 255, rgb[2] * 255, rgb[3] * 255
end

function M.rgb_to_xy(r, g, b)
  if not M.number(r, 0, 255) or not M.number(g, 0, 255) or not M.number(b, 0, 255) then return end
  local function gamma(v)
    v = v / 255
    return v > 0.04045 and ((v + 0.055) / 1.055) ^ 2.4 or v / 12.92
  end
  r, g, b = gamma(r), gamma(g), gamma(b)
  local x = r * 0.4124564 + g * 0.3575761 + b * 0.1804375
  local y = r * 0.2126729 + g * 0.7151522 + b * 0.072175
  local z = r * 0.0193339 + g * 0.119192 + b * 0.9503041
  if x + y + z == 0 then return end -- black is omitted for segments; invalid for scene colors
  return x / (x + y + z), y / (x + y + z)
end

-- Standard ColorControl uses ZHC lib/color.ts Wide RGB D65, independently of FC0F sRGB scenes.
local function standard_rgb_to_xy(r, g, b, gamma)
  if not M.number(r,0,255) or not M.number(g,0,255) or not M.number(b,0,255) then return end
  local function component(v)
    v = v / 255
    if not gamma then return v end -- ZHC HSV.toXY calls toRGB().toXY directly
    return v > 0.04045 and ((v + 0.055) / 1.055) ^ 2.4 or v / 12.92
  end
  r,g,b = component(r),component(g),component(b)
  local X = r*0.664511 + g*0.154324 + b*0.162028
  local Y = r*0.283881 + g*0.668433 + b*0.047685
  local Z = r*0.000088 + g*0.07231 + b*0.986039
  if X+Y+Z == 0 then return end
  -- toZigbee light_color rounds converted XY to four decimal places before wire scaling.
  return round(X/(X+Y+Z)*10000)/10000,round(Y/(X+Y+Z)*10000)/10000
end

function M.xy_to_hsv(x, y)
  if not M.number(x,0,65279,1) or not M.number(y,1,65279,1) then return end
  -- fromZigbee color_colortemp reads XY at four decimal places.
  x,y = round(x/65535*10000)/10000,round(y/65535*10000)/10000
  if y == 0 then return end
  local X,Z = x/y,(1-x-y)/y
  local r = math.max(0,1.656492*X - 0.354851 - 0.255038*Z)
  local g = math.max(0,-0.707196*X + 1.655397 + 0.036152*Z)
  local b = math.max(0,0.051713*X - 0.121364 + 1.01153*Z)
  local high,low = math.max(r,g,b),math.min(r,g,b)
  local delta,h = high-low,0
  if delta ~= 0 then
    if high == r then h = ((g-b)/delta)%6
    elseif high == g then h = (b-r)/delta+2
    else h = (r-g)/delta+4 end
  end
  -- ColorXY.toHSV().rounded(0), then degrees -> standard capability percent.
  return (round(h*60)%360)/3.6,high == 0 and 0 or round(delta*100/high)
end

function M.color_xy(color, standard)
  local x, y
  if type(color) == "string" then
    local hex = color:match("^#?(%x%x%x%x%x%x)$")
    if not hex then return end
    local convert = standard and standard_rgb_to_xy or M.rgb_to_xy
    x, y = convert(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16), true)
  elseif type(color) == "table" then
    if color.x ~= nil then
      if not M.number(color.x, 0, 1) or not M.number(color.y, 0, 1) then return end
      x, y = color.x, color.y
    elseif color.r ~= nil then
      local convert = standard and standard_rgb_to_xy or M.rgb_to_xy
      x, y = convert(color.r, color.g, color.b, true)
    elseif color.hue ~= nil then
      -- Upstream JSON scene hue is degrees, standard colorControl hue is percent.
      local h = color.hue
      if not standard then
        if not M.number(h, 0, 360) then return end
        h = h / 3.6
      end
      local r, g, b = M.hsv_to_rgb(h, color.saturation == nil and 100 or color.saturation)
      if r then
        local convert = standard and standard_rgb_to_xy or M.rgb_to_xy
        x, y = convert(r,g,b,false)
      end
    elseif color.hex ~= nil then return M.color_xy(color.hex, standard) end
  end
  if not x then return end
  return round(x * 65535), round(y * 65535)
end

local function uint(major, v, force32)
  assert(M.number(v, 0, 0xffffffff, 1), "CBOR unsigned integer")
  local prefix = major << 5
  if force32 then return string.char(prefix | 26) .. string.pack(">I4", v) end
  if v < 24 then return string.char(prefix | v)
  elseif v < 256 then return string.char(prefix | 24, v)
  elseif v < 65536 then return string.char(prefix | 25) .. string.pack(">I2", v)
  else return string.char(prefix | 26) .. string.pack(">I4", v) end
end
M.cbor_uint = uint

M.effects = {breathing=1, twinkle=2, rainbow_fade=3, color_fade=5, segment_fade=6,
  wave=7, running_wave=8, hard_switch=9, marquee=10, marquee_2=11, marquee_fast=12,
  marquee_reverse=13, alternating_dim=15, color_wipe=16, comet=17, comet_reverse=18, fill=19}

local function color_entry(color, width)
  local x, y = M.color_xy(color)
  assert(x, "scene color must be a nonblack RGB/HS/XY color")
  return (width and "\xa2\x09\x01" or "\xa1") .. "\x04" .. uint(0, (x << 16) | y, true)
end

local function scene_buffer(head, key, colors, width)
  assert(type(colors) == "table" and #colors >= 1 and #colors <= 23, "colors must have 1..23 entries")
  local parts = {head, string.char(key, 0x80 + #colors)}
  for _, color in ipairs(colors) do parts[#parts + 1] = color_entry(color, width) end
  local data = table.concat(parts)
  assert(#data <= 70, "scene exceeds 70 unfragmented bytes")
  return data
end

function M.static_scene(mode, colors)
  assert(mode == "repeat" or mode == "stretch" or mode == "gradient", "invalid scene mode")
  local repeat_mode = mode == "repeat"
  local head = "\x01\x00" .. (repeat_mode and "\xa4\x00\x03\x01\x01" or
    "\xa5\x00\x03\x01\x02\x0e" .. (mode == "gradient" and "\xf5" or "\xf4"))
  assert(type(colors) == "table", "scene colors required")
  return scene_buffer(head .. "\x0f" .. uint(0, #colors), 0x10, colors, repeat_mode)
end

function M.effect_scene(effect, speed, colors)
  local id = type(effect) == "string" and M.effects[effect] or effect
  assert(M.number(id, 1, 19, 1) and id ~= 4 and id ~= 14, "effect has no evidenced ID")
  speed = speed == nil and 50 or speed -- upstream command parameter default, never a state
  assert(M.number(speed, 1, 100, 1), "speed must be 1..100")
  assert(type(colors) == "table", "effect colors required")
  return scene_buffer("\x01\x00\xa5\x00\x01\x07" .. uint(0, id) .. "\x08" .. uint(0, speed)
    .. "\x13" .. uint(0, #colors), 0x14, colors, false)
end

function M.segments(items)
  assert(type(items) == "table" and #items > 0, "segment list required")
  local zones = {}
  for _, item in ipairs(items) do
    assert(type(item) == "table" and M.number(item.segment, 1, 18, 1), "segment must be 1..18")
    local c = item.color
    assert(type(c) == "table" and M.number(c.r, 0, 255) and M.number(c.g, 0, 255)
      and M.number(c.b, 0, 255), "segment RGB must be 0..255")
    local x, y = M.rgb_to_xy(c.r, c.g, c.b)
    zones[item.segment] = x and (round(x * 65535) << 16 | round(y * 65535)) or nil
  end
  local runs = {}
  for zone = 18, 1, -1 do
    local last = runs[#runs]
    if last and last.xy == zones[zone] then last.count = last.count + 1
    else runs[#runs + 1] = {xy=zones[zone], count=1} end
  end
  local parts = {"\x01\x00\xa4\x00\x03\x01\x04\x0f", uint(0, #runs), "\x10", uint(4, #runs)}
  for _, run in ipairs(runs) do
    parts[#parts + 1] = run.xy and "\xa2\x04" .. uint(0, run.xy) .. "\x09" .. uint(0, run.count)
      or "\xa1\x09" .. uint(0, run.count)
  end
  local data = table.concat(parts)
  -- Upstream segments has no explicit length guard. Candidate does not assume fragmentation.
  assert(#data <= 70, "segment scene requires unverified fragmentation; use fewer runs")
  return data
end

function M.generic_effect(value)
  local id = ({blink=0, breathe=1, okay=2, channel_change=11, finish_effect=254, stop_effect=255})[value]
  if id then return 3, 0x40, string.char(id, 0) end
  -- ZHC effect -> light_hue_saturation_move, NOT ColorLoopSet (0x44).
  if value == "colorloop" then return 0x0300, 1, string.char(1, 17, 0, 0) end
  if value == "stop_colorloop" then return 0x0300, 1, string.char(0, 1, 0, 0) end
end

function M.motion(kind, value)
  local step = kind:match("_step$") ~= nil
  local temperature = kind:match("^temp_") ~= nil
  local limit = temperature and 65535 or step and 255 or 254
  if not M.number(value,-limit,limit,1) then return end
  local amount = math.abs(value)
  if kind == "level_move" then
    if value == 0 then return 8,3,"\x00\x00" end
    return 8,1,string.char(value > 0 and 0 or 1,amount,0,0)
  elseif kind == "level_step" then
    return 8,2,string.pack("<BBI2BB",value > 0 and 0 or 1,amount,0,0,0)
  elseif kind == "temp_move" then
    return 0x300,0x4b,string.pack("<BI2I2I2BB",value == 0 and 0 or value > 0 and 1 or 3,
      value == 0 and 1 or amount,0,600,0,0)
  elseif kind == "temp_step" then
    return 0x300,0x4c,string.pack("<BI2I2I2I2BB",value > 0 and 1 or 3,amount,0,0,600,0,0)
  elseif kind == "hue_move" or kind == "sat_move" then
    return 0x300,kind == "hue_move" and 1 or 4,string.char(value == 0 and 0 or value > 0 and 1 or 3,
      value == 0 and 1 or amount,0,0)
  elseif kind == "hue_step" or kind == "sat_step" then
    return 0x300,kind == "hue_step" and 2 or 5,string.char(value > 0 and 1 or 3,amount,0,0,0)
  end
end

return M
