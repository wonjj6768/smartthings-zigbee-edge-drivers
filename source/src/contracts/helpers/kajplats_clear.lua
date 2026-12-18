-- IKEA KAJPLATS_WS_clear. Pure ZCL conversions, no state or SDK globals.
-- Source pin 3602110c7ac87dcf74a3b5091403547c3434f935.
local codec = {}
local pack = string.pack
local function integer(v, low, high)
  return type(v) == "number" and v >= low and v <= high and v % 1 == 0
end
codec.integer = integer

local function ticks(seconds, upper)
  if seconds == nil then return 0 end
  if type(seconds) ~= "number" or not (seconds >= 0 and seconds <= upper / 10) then return end
  local t = math.floor(seconds * 10 + 0.5)
  if math.abs(t - seconds * 10) <= 1e-8 then return t end
end
function codec.transition(seconds)
  if seconds ~= nil then return ticks(seconds, 65535) end
end
function codec.timed(on, wait)
  if on == nil then return end
  local t, w = ticks(on, 65534), ticks(wait, 65534)
  if t and w then return pack("<BI2I2", 0, t, w) end
end

-- ZHC brightness_percent maps to 0..255, then aliases 255 to 254. RX currentLevel is 0..254.
function codec.percent(value)
  if integer(value, 0, 100) then return math.min(254, math.floor(value * 255 / 100 + 0.5)) end
end
function codec.level_from(raw)
  if integer(raw, 0, 254) then return math.floor(raw * 100 / 254 + 0.5) end
end
function codec.level(raw, seconds, keep_power)
  local time = ticks(seconds, 65535)
  if not time or not integer(raw, 0, 254) then return end
  -- state:null promotes zero to one first. These bulbs turn off at one.
  if raw == 1 or (raw == 0 and keep_power) then raw = 2 end
  return pack("<BI2BB", raw, time, 0, 0)
end
function codec.level_move(rate, onoff)
  if not integer(rate, -255, 255) then return end
  if rate == 0 then return 3, "\0\0" end
  return onoff and 5 or 1, pack("BBBB", rate > 0 and 0 or 1, math.abs(rate), 0, 0)
end
function codec.level_step(step, seconds)
  local time = ticks(seconds, 65535)
  if time and integer(step, -255, 255) then
    return pack("<BBI2BB", step > 0 and 0 or 1, math.abs(step), time, 0, 0)
  end
end

function codec.kelvin(raw)
  if integer(raw, 153, 454) then return math.floor(1000000 / raw + 0.5) end
end
function codec.mired(kelvin)
  if integer(kelvin, 2203, 6536) then return math.floor(1000000 / kelvin + 0.5) end
end
function codec.mired_percent(value)
  if integer(value, 0, 100) then return 153 + math.floor(value * 301 / 100 + 0.5) end
end
function codec.cct(raw, seconds)
  local time = ticks(seconds, 65535)
  if time and integer(raw, 153, 454) then return pack("<I2I2BB", raw, time, 0, 0) end
end
function codec.cct_step(step, seconds)
  local time = ticks(seconds, 65535)
  if time and integer(step, -65535, 65535) then
    return pack("<BI2I2I2I2BB", step > 0 and 1 or 3, math.abs(step), time, 0, 600, 0, 0)
  end
end
function codec.cct_move(rate, minimum, maximum)
  if minimum == nil then minimum = 0 end
  if maximum == nil then maximum = 600 end
  if not integer(rate, -65535, 65535) or not integer(minimum, 0, 65535)
      or not integer(maximum, 0, 65535) or minimum >= maximum then return end
  local mode = rate == 0 and 0 or (rate > 0 and 1 or 3)
  return pack("<BI2I2I2BB", mode, rate == 0 and 1 or math.abs(rate), minimum, maximum, 0, 0)
end
function codec.legacy_move(direction, rate)
  if rate == nil then rate = 55 end
  if not integer(rate, 1, 65535) then return end
  if direction == "up" then return codec.cct_move(rate, 153, 370) end
  if direction == "down" then return codec.cct_move(-rate, 153, 370) end
  if direction == "stop" then return codec.cct_move(0, 153, 370) end
end

local temperatures = {coolest = 153, cool = 250, neutral = 370, warm = 454, warmest = 454}
function codec.preset(v) return temperatures[v] end
function codec.startup_mired(v)
  if v == 65535 or integer(v, 153, 454) then return v end
end
local power = {[0] = "off", [1] = "on", [2] = "toggle", [255] = "previous"}
function codec.power_from(raw) return power[raw] end
function codec.power_to(v)
  for raw, state in pairs(power) do if v == state then return raw end end
end
local effects = {blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255}
function codec.effect(name)
  if effects[name] then return string.char(effects[name], 0) end
end
function codec.identify(duration)
  if integer(duration, 1, 30) then return pack("<I2", duration) end
end
return codec
