-- Nova Digital SWDZ-1-B. Pinned ZHC tuya.ts:246-268,8595-8650.
-- Helpers take numbers, not user-visible strings or default device values.
local codec = {}
local lamps = {[0]="led", "incandescent", "halogen"}
local restore = {[0]="off", "on", "previous"}
local function rounded(value) return math.floor(value + 0.5) end
local function valid(value, low, high)
  return type(value)=="number" and value>=low and value<=high and value%1==0
end
local function index_of(values, value)
  for i=0,2 do if values[i]==value then return i end end
end
function codec.state_to(value)
  if type(value)=="boolean" then return value end
end
function codec.level_to(value)
  if valid(value,0,254) then return rounded(10 + value*990/254) end
end
function codec.percent_to(value)
  if valid(value,0,100) then return codec.level_to(rounded(value*254/100)) end
end
function codec.percent_from(level)
  if valid(level,0,254) then return rounded(level*100/254) end
end
function codec.limit_to(value)
  if valid(value,1,100) then return value*10 end
end
function codec.seconds(value)
  if valid(value,0,86400) then return value end
end
function codec.lamp_to(value) return index_of(lamps,value) end
function codec.restore_to(value) return index_of(restore,value) end

-- The parser supplies both signed and unsigned views. ZHC decodes a four
-- byte number with signed shifts. In particular 0xffffffff clips low, not high.
local function number_from(info)
  if info.datatype==2 and info.length==4 then return info.signed_value end
  if info.datatype==4 and info.length==1 then return info.int_value end
  if info.datatype==5 and (info.length==1 or info.length==2 or info.length==4) then
    if info.length==4 then return info.signed_value end
    return info.int_value
  end
end
function codec.decode(info)
  local dp=info.dp
  if dp==1 then
    if info.datatype==1 and info.length==1 then
      return info.value_bytes:byte(1)==1 and "on" or "off"
    end
    return nil
  end
  -- A numeric lookup in ZHC compares the decoded scalar, not the TX enum
  -- wrapper. Never coerce a raw blob, BOOL or a string into an enum index.
  local value=number_from(info)
  if value==nil then return nil end
  if dp==4 then return lamps[value] end
  if dp==14 then return restore[value] end
  if dp==6 then return codec.seconds(value) end
  local clamped=math.max(10,math.min(1000,value))
  if dp==2 then return rounded((clamped-10)*254/990) end
  if dp==3 or dp==5 then return rounded(clamped/10) end
end
function codec.version(value)
  if valid(value,1,255) then
    return string.format("%d.%d.%d",value>>6,(value>>4)&3,value&15)
  end
end

-- ZHC utils.hasAlreadyProcessedMessage. Called once per complete report.
-- The caller keeps one ordered queue per device and source endpoint.
function codec.duplicate(entries, tsn, now)
  if tsn==nil then return false end
  for _,entry in ipairs(entries) do
    if entry.tsn==tsn and entry.expires>now then return true end
  end
  local oldest
  for index=#entries,1,-1 do
    if entries[index].expires<=now then table.remove(entries,index) end
  end
  if #entries>4 then
    for i,entry in ipairs(entries) do
      if not oldest or entry.expires<entries[oldest].expires then oldest=i end
    end
    table.remove(entries,oldest)
  end
  entries[#entries+1]={tsn=tsn,expires=now+10}
  return false
end
return codec
