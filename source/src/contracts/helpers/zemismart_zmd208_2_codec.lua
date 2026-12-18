-- ZHC 3602110 zemismart.ts:269-299,1351-1384 and tuya.ts:1538-1543.
-- The two brightness controls keep all 255 upstream choices.
local codec = {}

local function scale(value, input_span, output_span)
  return (value * output_span * 2 + input_span) // (2 * input_span)
end

function codec.encode(dp, value)
  if dp == 1 or dp == 7 then
    if type(value) == "boolean" then return value end
  elseif dp == 2 or dp == 8 then
    if type(value) == "number" and value >= 0 and value <= 254 and value % 1 == 0 then
      return scale(value, 254, 1000)
    end
  elseif dp == 106 or dp == 107 then
    if type(value) == "string" and #value >= 1 and #value <= 12 and not value:find("[^ -~]") then
      return value .. "\0"
    end
  end
  return nil
end

function codec.decode(dp, datatype, bytes)
  if type(bytes) ~= "string" then return nil end
  if dp == 1 or dp == 7 then
    if datatype == 1 and (bytes == "\0" or bytes == "\1") then return bytes == "\1" end
  elseif dp == 2 or dp == 8 then
    if datatype == 2 and #bytes == 4 then
      local raw = string.unpack(">I4", bytes)
      if raw <= 1000 then return scale(raw, 1000, 254) end
    end
  elseif dp == 106 or dp == 107 then
    -- RX may omit the terminator. A received label is independent of the more
    -- restrictive printable ASCII contract for user edits.
    if datatype == 0 then
      local stop = bytes:find("\0", 1, true)
      local label = stop and bytes:sub(1, stop - 1) or bytes
      return (label:gsub("[\128-\255]", function(ch) return utf8.char(ch:byte()) end))
    end
  end
  return nil
end

return codec
