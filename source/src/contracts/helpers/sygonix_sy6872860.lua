-- ZHC 3602110, src/devices/sygonix.ts:71-139 and src/lib/tuya.ts:1727-1766.
local codec={}
local actions={open=0,stop=1,close=2,continue=3}
local motion={[0]="opening","stopped","closing"}
local direction={[0]="normal","reversed"}
local function integer(value)
  return type(value)=="number" and value%1==0
end
function codec.percent(value)
  if integer(value) and value>=0 and value<=100 then return value end
end
function codec.recall(value)
  if codec.percent(value) and value>0 then return value end
end
function codec.position(value,inverted)
  if not codec.percent(value) then return nil end
  if inverted then return 100-value end
  return value
end
function codec.action(value,inverted)
  local code=actions[value]
  if inverted and (code==0 or code==2) then return 2-code end
  return code
end
function codec.direction_to(value)
  if value=="normal" then return 0 end
  if value=="reversed" then return 1 end
end
function codec.limit_to(value)
  if value=="up" then return 0 end
  if value=="down" then return 1 end
end
-- Tuya lookup receives the decoded primitive, not an inferred TX datatype.
-- ZHC's four-byte numeric path uses signed shifts. Short bitmaps are unsigned.
local function number(info)
  if info.datatype==2 and info.length==4 then return info.signed_value end
  if info.datatype==4 and info.length==1 then return info.int_value end
  if info.datatype==5 then
    if info.length==4 then return info.signed_value end
    if info.length==1 or info.length==2 then return info.int_value end
  end
end
function codec.decode(info,inverted)
  local id=info.dp
  if id==5 and info.datatype==3 then
    -- tubularMotorDirection explicitly compares the whole received string.
    return info.value_bytes=="back" and "reversed" or "normal"
  end
  local value=number(info)
  if not integer(value) then return nil end
  if id==1 then return motion[inverted and 2-value or value] end
  if id==3 then return codec.position(value,inverted) end
  if id==5 then return direction[value] end
  if id==10 then return value end
  if id==13 or id==19 then return codec.percent(value) end
  -- DP2 is a target only. DP16 has a lookup but exposes SET only.
end
function codec.version(value)
  if integer(value) and value>0 and value<=255 then
    return string.format("%d.%d.%d",value>>6,(value>>4)&3,value&15)
  end
end
function codec.duplicate(entries,sequence,now)
  if sequence==nil then return false end
  for _,item in ipairs(entries) do
    if item.sequence==sequence and item.expires>now then return true end
  end
  for i=#entries,1,-1 do
    if entries[i].expires<=now then table.remove(entries,i) end
  end
  if #entries>=5 then
    local oldest=1
    for i=2,#entries do if entries[i].expires<entries[oldest].expires then oldest=i end end
    table.remove(entries,oldest)
  end
  entries[#entries+1]={sequence=sequence,expires=now+10}
  return false
end
return codec
