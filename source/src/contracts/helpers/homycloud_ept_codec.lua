-- HomyCloud EPT-A30Z/GY-PL, ZHC 3602110 homycloud.ts:9-126.
-- Pure conversions. DP1 and DP4 are observations, never inferred from a write.
local codec = {}
local modes = { "auto", "cool", "heat", "dryair", "fanonly" }
local enums = {
  [4] = modes, -- upstream dry / fan_only -> thermostatMode dryair / fanonly
  [5] = { "low", "medium", "high", "auto" },
  [103] = { "full", "low", "off" },
  [104] = { "always_on", "10s", "30s", "1min", "5min", "10min", "30min" },
  [106] = { "low", "medium", "high" },
  [107] = { "ac", "fresh_air", "floor" },
  [111] = { "AC", "HE", "AH", "NF", "AN", "NH", "AL" },
}
local binary = { [1] = true, [101] = true, [102] = true, [105] = true, [108] = true }

function codec.decode(dp, kind, bytes)
  if type(bytes) ~= "string" then return nil end
  if dp == 210 then
    -- The lookup is strict numeric 1. Its physical carrier is not identified.
    -- getDataValue emits numbers for enum, number and bitmap, not bool/string.
    if (kind == 4 and #bytes == 1) or (kind == 2 and #bytes == 4)
        or (kind == 5 and (#bytes == 1 or #bytes == 2 or #bytes == 4)) then
      if string.unpack(">I" .. #bytes, bytes) == 1 then return "screen_wake" end
    end
    return nil
  end
  if enums[dp] then
    if kind ~= 4 or #bytes ~= 1 then return nil end
    return enums[dp][bytes:byte() + 1]
  end
  if binary[dp] then
    if kind ~= 1 or (bytes ~= "\0" and bytes ~= "\1") then return nil end
    local on = bytes == "\1"
    if dp == 108 then return on and "heat" or "off" end
    if dp == 102 then return on and "ON" or "OFF" end
    return on
  end
  if (dp == 2 or dp == 3 or dp == 109) and kind == 2 and #bytes == 4 then
    local raw = string.unpack(">i4", bytes)
    if dp == 3 then
      -- Standard temperatureMeasurement value envelope. No guessed sensor range.
      if raw >= -4600 and raw <= 100000 then return raw / 10 end
    elseif raw >= 160 and raw <= 320 and raw % 5 == 0 then
      return raw / 10
    end
  end
end

function codec.encode(dp, value)
  if enums[dp] then
    for index, label in ipairs(enums[dp]) do
      if label == value then return index - 1 end
    end
  elseif dp == 2 or dp == 109 then
    if type(value) == "number" and value >= 16 and value <= 32 and value % 0.5 == 0 then
      return math.floor(value * 10)
    end
  elseif dp == 102 then
    if value == "ON" or value == "OFF" then return value == "ON" end
  elseif dp == 108 then
    if value == "heat" or value == "off" then return value == "heat" end
  elseif dp == 1 or dp == 101 or dp == 105 then
    if type(value) == "boolean" then return value end
  end
  return nil
end

function codec.observed_mode(power, mode)
  if power == false then return "off" end
  if power == true and codec.encode(4, mode) ~= nil then return mode end
end

-- Shared encoder packs >I2. Use 0x0100 to transmit ZCL UINT16 seq 1 (01 00).
function codec.mode_writes(_, mode, context)
  local component = context and context.component_id
  if component == "floor" then
    local heat = codec.encode(108, mode)
    if heat == nil then return nil end
    return { dp = 108, datatype = 1, command_id = 0, transaction = 0x0100, value = heat }
  end
  if component ~= "ac" then return nil end
  local power = { dp = 1, datatype = 1, command_id = 0, transaction = 0x0100, value = mode ~= "off" }
  if mode == "off" then return power end
  local raw = codec.encode(4, mode)
  if raw == nil then return nil end
  -- send_items splits distinct explicit/default command policies into ordered
  -- calls. Both resolve to dataRequest (0x00), with seq=1 for EACH frame.
  -- A single combined DP1+4 frame would violate homycloud.ts:67-68.
  return { power, { dp = 4, datatype = 4, transaction = 0x0100, value = raw } }
end

return codec
