-- easyiot ZB-WC02. ZHC 3602110 easyiot.ts 355-364, 471-490, 1028-1105.
-- No device state here. Both serial configuration names use the same wire.
local codec = {}
local rates = {
  ["1200"]=1200, ["2400"]=2400, ["4800"]=4800, ["9600"]=9600,
  ["19200"]=19200, ["38400"]=38400, ["57600"]=57600, ["115200"]=115200,
  ["230400"]=230400, ["460800"]=460800, ["921600"]=921600,
}
local parity = {none=0, even=1, odd=2}
local stops = {["1"]=0, ["1.5"]=1, ["2"]=2}

function codec.position(value, inverted)
  if type(value) ~= "number" or value % 1 ~= 0 or value < 0 or value > 100 then return end
  if inverted then return value end
  return 100 - value
end

function codec.action(value)
  -- invert_cover only affects the percentage and its derived state.
  return ({open=0, close=1, stop=2, on=0, off=1})[value]
end

function codec.send_hex(text)
  if type(text) ~= "string" or #text < 2 or #text > 2048 or #text % 2 ~= 0 or text:find("[^0-9A-Fa-f]") then
    return nil
  end
  local data = text:gsub("..", function(pair) return string.char(tonumber(pair, 16)) end)
  return "\0\0" .. data
end

function codec.receive_hex(payload)
  -- UINT16_LE tunnelId is framing. ZHC accepts data from any tunnel.
  if type(payload) ~= "string" or #payload < 2 or #payload > 1026 then return nil end
  return (payload:sub(3):gsub(".", function(byte) return string.format("%02x", byte:byte()) end))
end

-- Named arguments may omit parity. Positional clients can encode the same
-- subset as setStopBits(stopBits, baudRate). Wire order never follows pairs().
local fields = {
  baudRate = {baudRate=true, parity=true, stopBits=true},
  parity = {parity=true, stopBits=true},
  stopBits = {stopBits=true, baudRate=true},
}
function codec.serial(first, args)
  local allowed = fields[first]
  if not allowed or type(args) ~= "table" or args[first] == nil then return nil end
  for name, value in pairs(args) do
    if not allowed[name] or type(value) ~= "string" then return nil end
  end
  local parts = {"\x01\x00"}
  if args.baudRate then
    local n = rates[args.baudRate]
    if not n then return nil end
    parts[#parts + 1] = "\x01\x02\x04\x23" .. string.pack("<I4", n)
  end
  if args.parity then
    local n = parity[args.parity]
    if n == nil then return nil end
    parts[#parts + 1] = "\x05\x02\x01\x30" .. string.char(n)
  end
  if args.stopBits then
    local n = stops[args.stopBits]
    if n == nil then return nil end
    parts[#parts + 1] = "\x09\x02\x01\x30" .. string.char(n)
  end
  return table.concat(parts)
end

return codec
