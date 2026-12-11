-- Pure codecs for ZHC 26.141.0/3602110; no SDK or assumed device state.
local M = {}
M.power_behavior = {on = 0, previous = 1, off = 2, inverted = 3}
M.on_off = {ON = 1, OFF = 0}
M.child_lock = {LOCK = 1, UNLOCK = 0}
M.multi_click = {enabled = 2, disabled = 1}
M.actions = {[0] = "held", [1] = "pushed", [2] = "double", [255] = "up"}

function M.action(value)
  return M.actions[value]
end

function M.finite(v)
  return type(v) == "number" and v == v and v > -math.huge and v < math.huge
end

function M.number(v, lo, hi, integral)
  if not M.finite(v) or (lo and v < lo) or (hi and v > hi) then return nil end
  if integral and v % 1 ~= 0 then return nil end
  return v
end

function M.enum_from(v, lookup)
  if type(v) == "boolean" then v = v and 1 or 0 end
  for name, raw in pairs(lookup) do if raw == v then return name end end
end

function M.enum_to(v, lookup)
  if type(v) == "string" then return lookup[v] end
end

function M.switch(v)
  return M.enum_from(v, {on = 1, off = 0})
end

function M.power(v)
  -- Signed Int16 activePower: unity W, unavailable = -32768.
  return M.number(v, -32767, 32767, true)
end

function M.overload(v, maximum)
  return M.number(v, 100, maximum, false)
end

function M.outages(v)
  -- Upstream numericAttributes2Payload case 5 is exactly raw - 1.
  v = M.number(v, nil, nil, true)
  if v then return v - 1 end
end

local function unpack_value(data, pos, kind)
  local width, signed
  if kind == 0x10 or kind == 0x20 or kind == 0x30 then width = 1
  elseif kind >= 0x21 and kind <= 0x27 then width = kind - 0x1f
  elseif kind >= 0x28 and kind <= 0x2f then width, signed = kind - 0x27, true
  elseif kind == 0x39 then
    if pos + 3 > #data then return nil end
    return string.unpack("<f", data, pos)
  elseif kind == 0x3a then
    if pos + 7 > #data then return nil end
    return string.unpack("<d", data, pos)
  elseif kind >= 0x08 and kind <= 0x0f then width = kind - 7
  elseif kind >= 0x18 and kind <= 0x1f then width = kind - 0x17
  elseif kind == 0x31 then width = 2
  elseif kind == 0x41 or kind == 0x42 then
    local n = data:byte(pos)
    if not n or n == 255 or pos + n > #data then return nil end
    return data:sub(pos + 1, pos + n), pos + n + 1
  else return nil end
  if pos + width - 1 > #data then return nil end
  if width > 6 then
    -- Skip safely; IEEE754 cannot represent all 56/64-bit integer values exactly.
    return false, pos + width
  end
  local value = 0
  for i = width - 1, 0, -1 do value = value * 256 + data:byte(pos + i) end
  if signed and value >= 2 ^ (width * 8 - 1) then value = value - 2 ^ (width * 8) end
  return value, pos + width
end

function M.heartbeat(data)
  if type(data) ~= "string" then return nil, "not octets" end
  local result, pos = {}, 1
  while pos <= #data do
    local tag, kind = data:byte(pos, pos + 1)
    if not kind then return nil, "truncated tag" end
    local value, following = unpack_value(data, pos + 2, kind)
    if value == nil or not following then return nil, "unknown or truncated type" end
    if value ~= false then result[tag] = value end
    pos = following
  end
  return result
end

function M.telemetry(tag, value)
  if tag == 5 then return "outageCount", M.outages(value)
  elseif tag == 100 then return "switch", M.switch(value)
  elseif tag == 149 then return "energy", M.number(value, 0)
  elseif tag == 151 then
    value = M.number(value, 0)
    if value then return "current", value * 0.001 end
  elseif tag == 152 then return "power", M.number(value) end
end

function M.accept_rx(expected, actual)
  return actual and actual.profile == 0x0104 and actual.cluster == expected.cluster
    and actual.endpoint == expected.endpoint
    and (actual.manufacturer == expected.manufacturer
      or (expected.allow_unflagged_manufacturer == true and actual.manufacturer == nil))
    and actual.frame_type == 0 and actual.server_to_client == true
    and (actual.command == 0x0a or actual.command == 0x01)
    and (actual.status == nil or actual.status == 0)
    and (expected.datatype == nil or expected.datatype == actual.datatype)
end

return M
