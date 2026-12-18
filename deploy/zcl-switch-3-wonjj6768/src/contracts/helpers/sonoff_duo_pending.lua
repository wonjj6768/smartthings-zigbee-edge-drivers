local p,s,M=require"contracts.helpers.sonoff_duo_codec",require"log",{}
local function m(item,a)
if item.values then
for _,q in ipairs(item.values)do if a==q then return true end end
return false
end
return type(a)=="number"and a==a and a>=item.minimum and
a<=item.maximum and(a-item.minimum)%item.step==0
end
local function e(item)
return"__sonoff_duo_local_pending_v1:"..item.id
end
local function o(d,c)
local a=c.kind=="sequence"and{steps={{},{},{},{}}}or{}for _,item in ipairs(c.items)do
local f=d:get_field(e(item))if not m(item,f)then return nil,item.id end
local r=item.step_index and a.steps[item.step_index]or a
if item.boolean then f=f=="enabled"end
r[item.field]=f
end
return a
end
function M.attach(j,k,h,l,i)
for _,n in ipairs(j or{})do
local c=n
for _,g in ipairs(c.items)do
local item=g
k({id=item.id,component=c.component,command="setPending",argument="pending",
mapping=item.mapping},function(d,a)
if not m(item,a)then return false end
d:set_field(e(item),a,{persist=true})h(d,c.component,item.id,"pending",a,item.unit)s.info(item.id .." saved LOCAL pending value; no Zigbee transmission")return true
end)
end
k({id=c.apply_id,component=c.component,command="apply",
mapping=c.apply_mapping},function(d)
local a,missing=o(d,c)if not a then
s.warn(c.apply_id .." incomplete local pending configuration: "..missing)return false
end
if c.kind=="inching"then
if not p.inching(a,c.endpoint)then return false end
return l(d,a,c.endpoint)end
if not p.sequence_array_record(a,c.sequence)then return false end
return i(d,a,c.sequence)
end)
end
end
function M.restore(d,j,h)
for _,c in ipairs(j or{})do
for _,item in ipairs(c.items)do
local a=d:get_field(e(item))if m(item,a)then h(d,c.component,item.id,"pending",a,item.unit)end
end
end
end
return M
