-- Wire contract pinned to ZHC3602110. Typed API16 ARRAY failure is retained.
local M = {}

function M.scalar(value)
  if type(value) == "table" and value.value ~= nil then return value.value end
  return value
end

function M.integer(value, minimum, maximum)
  value = M.scalar(value)
  if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or
      value < minimum or value > maximum then return nil end
  return value
end

function M.boolean(value)
  value = M.scalar(value)
  if value == true or value == 1 then return true end
  if value == false or value == 0 then return false end
end

function M.enum_from(value, lookup)
  value = M.scalar(value)
  for text, raw in pairs(lookup) do
    if raw == value then return text end
  end
end

function M.enum_to(value, lookup)
  if type(value) == "string" then return lookup[value] end
end

function M.half_seconds(value, minimum, maximum)
  if type(value) ~= "number" or value ~= value or value < minimum or value > maximum or
      (value * 2) % 1 ~= 0 then return nil end
  return math.floor(value * 2)
end

function M.firmware_at_least(value, minimum)
  if type(value) ~= "string" then return false end
  local a, b, c = value:match("^(%d+)%.(%d+)%.(%d+)$")
  if not a then return false end
  local current = {tonumber(a), tonumber(b), tonumber(c)}
  for i=1,3 do
    if current[i] ~= minimum[i] then return current[i] > minimum[i] end
  end
  return true
end

-- One actual atomic inching operation. No state/cache is synthesized for it.
function M.inching(value, endpoint)
  if type(value) ~= "table" or (endpoint ~= 1 and endpoint ~= 2) then return nil end
  if value.control ~= "ENABLE" and value.control ~= "DISABLE" then return nil end
  local mode = value.mode or "ON"
  if mode ~= "ON" and mode ~= "OFF" then return nil end
  local ticks = M.half_seconds(value.seconds, 0.5, 3599.5)
  if not ticks then return nil end
  local flags = (value.control == "ENABLE" and 0x80 or 0) | (mode == "ON" and 1 or 0)
  local p = {1,0x17,7,0x80,flags,endpoint-1,ticks & 255,(ticks >> 8) & 255,0,0}
  local checksum = 0
  for _, byte in ipairs(p) do checksum = checksum ~ byte end
  p[11] = checksum
  return string.char(table.unpack(p))
end

local function boolean_field(value, name)
  return type(value[name]) == "boolean"
end

-- The entire requested sequence is supplied atomically, never patched into
-- remembered assumed device state. Sequence GET is absent from the pin.
function M.sequence(value, sequence)
  if type(value) ~= "table" or not M.integer(sequence,1,4) or
      not boolean_field(value,"enabled") or not boolean_field(value,"doublePress") or
      not M.integer(value.outlet,1,2) or not M.integer(value.intervalMs,0,32767) or
      type(value.steps) ~= "table" or #value.steps ~= 4 then return nil end
  local p = {1,9,1,(value.enabled and 0x80 or 0) | (sequence-1),value.outlet-1,
    (value.doublePress and 0x80 or 0) | ((value.intervalMs >> 8) & 0x7f),
    value.intervalMs & 255}
  for i=1,4 do
    local step = value.steps[i]
    if type(step) ~= "table" or not boolean_field(step,"enabled") or
        not boolean_field(step,"relayOne") or not boolean_field(step,"relayTwo") then return nil end
    p[7+i] = (step.enabled and 0x80 or 0) | (step.relayOne and 1 or 0) | (step.relayTwo and 2 or 0)
  end
  return string.char(table.unpack(p))
end

-- Value bytes of a standard Zigbee ARRAY<Uint8>: element type, countLE, data.
-- API16 ArrayABC has a different inspected serialization shape. This function
-- intentionally does not instantiate/modify that SDK class.
function M.sequence_array_record(value, sequence)
  local payload = M.sequence(value,sequence)
  if not payload then return nil end
  return string.pack("<I2I1I1I2",0x0022,0x48,0x20,#payload) .. payload
end

-- A received SDK array must already retain all Uint8 elements. No fabricated
-- fallback or reinterpretation of a malformed SDK parse is allowed.
function M.received_array(data)
  if type(data) ~= "table" or type(data.elements) ~= "table" or
      M.scalar(data.array_data_type) ~= 0x20 or
      M.scalar(data.num_elements) ~= #data.elements then return nil end
  local bytes = {}
  for i, element in ipairs(data.elements) do
    if type(element) ~= "table" or element.ID ~= 0x20 then return nil end
    local n = M.integer(element,0,255)
    if not n then return nil end
    bytes[i] = n
  end
  return bytes
end

function M.sequence_reports(p)
  if type(p) ~= "table" or p[1] ~= 1 then return nil end
  local count = M.integer(p[3],1,4)
  if not count or #p ~= 3+8*count or p[2] ~= 1+8*count then return nil end
  local out = {}
  for i=0,count-1 do
    local offset = 4+i*8
    local n = (p[offset] & 0x7f)+1
    if n > 4 or out[n] or p[offset+1] > 1 then return nil end
    local value = {enabled=(p[offset] & 0x80) ~= 0,outlet=p[offset+1]+1,
      doublePress=(p[offset+2] & 0x80) ~= 0,
      intervalMs=((p[offset+2] & 0x7f) << 8) | p[offset+3],steps={}}
    for j=0,3 do
      local byte = p[offset+4+j]
      if (byte & 0x7c) ~= 0 then return nil end
      value.steps[j+1] = {enabled=(byte & 0x80) ~= 0,
        relayOne=(byte & 1) ~= 0,relayTwo=(byte & 2) ~= 0}
    end
    out[n] = value
  end
  return out
end

-- Strict, bounded attribute-record walker for the real SDK GenericBody path.
-- Never search for a target byte pattern inside another attribute's value.
-- Unknown/compound sibling datatypes fail closed; fixed-width and string
-- siblings are accepted only when the complete record fits the original body.
local function other_record_end(bytes, offset, kind)
  local width
  if kind == 0x00 then width = 0
  elseif kind >= 0x08 and kind <= 0x0f then width = kind-0x07
  elseif kind == 0x10 or kind == 0x30 then width = 1
  elseif kind >= 0x18 and kind <= 0x1f then width = kind-0x17
  elseif kind >= 0x20 and kind <= 0x27 then width = kind-0x1f
  elseif kind >= 0x28 and kind <= 0x2f then width = kind-0x27
  elseif kind == 0x31 or kind == 0x38 or kind == 0xe8 or kind == 0xe9 then width = 2
  elseif kind == 0x39 or kind == 0xe0 or kind == 0xe1 or kind == 0xe2 or kind == 0xea then width = 4
  elseif kind == 0x3a or kind == 0xf0 then width = 8
  elseif kind == 0xf1 then width = 16
  elseif kind == 0x41 or kind == 0x42 then
    local length = bytes:byte(offset)
    if length == nil or length == 0xff then return nil end
    width = length+1
  elseif kind == 0x43 or kind == 0x44 then
    if offset+1 > #bytes then return nil end
    local length = string.unpack("<I2",bytes,offset)
    if length == 0xffff then return nil end
    width = length+2
  else return nil end
  if offset+width-1 > #bytes then return nil end
  if kind == 0x10 and bytes:byte(offset) > 1 then return nil end
  return offset+width
end

function M.raw_sequence_report(bytes)
  if type(bytes) ~= "string" or #bytes < 9 then return nil end
  local frame = bytes:byte(1)
  -- Global frame, server->client, no manufacturer bit/reserved bits. The
  -- disable-default-response bit may be either value; command MUST be Report.
  if (frame & 0xef) ~= 0x08 or bytes:byte(3) ~= 0x0a then return nil end
  local offset, observed, attributes = 4,nil,{}
  while offset <= #bytes do
    if offset+2 > #bytes then return nil end
    local attribute,kind
    attribute,kind,offset = string.unpack("<I2B",bytes,offset)
    if attributes[attribute] then return nil end
    attributes[attribute] = true
    if attribute == 0x0022 then
      if observed or kind ~= 0x48 or offset+2 > #bytes then return nil end
      local element,count
      element,count,offset = string.unpack("<BI2",bytes,offset)
      if element ~= 0x20 or count < 11 or count > 35 or (count-3)%8 ~= 0 or
          offset+count-1 > #bytes then return nil end
      local array = {bytes:byte(offset,offset+count-1)}
      observed = M.sequence_reports(array)
      if not observed then return nil end
      offset = offset+count
    else
      offset = other_record_end(bytes,offset,kind)
      if not offset then return nil end
    end
  end
  if offset ~= #bytes+1 then return nil end
  return observed
end

function M.summary(value)
  local steps = {}
  for i, step in ipairs(value.steps) do
    steps[i] = string.format("%d:%s/%s/%s",i,step.enabled and "enabled" or "disabled",
      step.relayOne and "on" or "off",step.relayTwo and "on" or "off")
  end
  return string.format("%s; trigger outlet %d; double press %s %d ms; %s",
    value.enabled and "enabled" or "disabled",value.outlet,
    value.doublePress and "enabled" or "disabled",value.intervalMs,table.concat(steps,"; "))
end

return M
