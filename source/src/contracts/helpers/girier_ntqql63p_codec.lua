-- Pure codec from pinned ZHC girier.ts:21-98. No device state or SDK dependency.
local codec = {}
local PRESENCE = { [0] = "absence", [1] = "presence", [2] = "sensor_close" }

local function finite(value)
  return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function codec.delay_to_value(value)
  if not finite(value) or value % 1 ~= 0 or value < 0 or value > 1800 then return nil end
  return value
end

function codec.distance_to_raw(value)
  if not finite(value) or value < 0 or value > 7 then return nil end
  local count = math.floor(value / 0.7 + 0.5)
  if math.abs(value / 0.7 - count) > 1e-8 then return nil end
  return string.rep("\1", count) .. string.rep("\0", 10 - count)
end

function codec.distance_from_raw(bytes)
  if type(bytes) ~= "string" or #bytes ~= 10 then return nil end
  local count, ended = 0, false
  for i = 1, 10 do
    local value = bytes:byte(i)
    if value == 0 then
      ended = true
    elseif value == 1 and not ended then
      count = count + 1
    else
      return nil
    end
  end
  return count * 7 / 10
end

-- Candidate scalar RX datatype guards are expectations, not hardware captures.
-- DP117 RAW and ten-byte shape are explicit in upstream. Never salvage a prefix.
function codec.decode(dp, datatype, bytes)
  if type(bytes) ~= "string" then return nil end
  if dp == 1 and datatype == 4 and #bytes == 1 then
    return PRESENCE[bytes:byte(1)]
  elseif dp == 106 and datatype == 2 and #bytes == 4 then
    return codec.delay_to_value(string.unpack(">I4", bytes))
  elseif dp == 117 and datatype == 0 then
    return codec.distance_from_raw(bytes)
  end
  return nil
end

function codec.encode_delay(value)
  local checked = codec.delay_to_value(value)
  if checked == nil then return nil end
  return string.pack(">I4", checked)
end

function codec.presence_flags(state)
  if state == "absence" then return false, false end
  if state == "presence" or state == "sensor_close" then return true, true end
  return nil, nil
end

return codec
