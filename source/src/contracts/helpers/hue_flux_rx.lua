-- Parse the complete Philips FC03 OctetString before any cache/event changes.
-- Field order and widths are the pinned philips.ts/Bifrost contract.
local rx = {}
local WIDTHS = {{1,1},{2,1},{4,2},{8,4},{16,2},{32,1},{256,0},{128,1},{64,2}}
local EFFECTS = {[0]=true,[1]=true,[2]=true,[3]=true,[9]=true,[10]=true,[11]=true,
  [12]=true,[13]=true,[14]=true,[15]=true,[16]=true,[17]=true}
local STYLES = {[0]=true,[2]=true,[4]=true}

function rx.decode(value)
  if type(value) ~= "string" or #value < 2 then return nil end
  local flags, position = string.unpack("<I2", value)
  if flags & 0xFE00 ~= 0 then return nil end
  local fields = {}
  for _, spec in ipairs(WIDTHS) do
    if flags & spec[1] ~= 0 then
      local width = spec[2]
      if width == 0 then
        if position > #value then return nil end
        width = value:byte(position) + 1
      end
      if position + width - 1 > #value then return nil end
      fields[spec[1]] = value:sub(position, position + width - 1)
      position = position + width
    end
  end
  if position ~= #value + 1 then return nil end
  if fields[1] and fields[1]:byte() > 1 then return nil end
  if fields[2] and fields[2]:byte() > 254 then return nil end
  if fields[4] then
    local mired = string.unpack("<I2", fields[4])
    if mired < 50 or mired > 1000 then return nil end
  end
  if fields[32] and not EFFECTS[fields[32]:byte()] then return nil end
  if fields[64] and (fields[64]:byte(1) > 248 or fields[64]:byte(2) > 248) then return nil end
  if fields[256] then
    local gradient = fields[256]
    if #gradient < 5 then return nil end
    local count = gradient:byte(2) >> 4
    if count < 1 or count > 9 or gradient:byte(2) & 15 ~= 0 or #gradient ~= 5 + count * 3
        or not STYLES[gradient:byte(3)] or gradient:byte(4) ~= 0 or gradient:byte(5) ~= 0 then
      return nil
    end
  end
  return fields
end

return rx
