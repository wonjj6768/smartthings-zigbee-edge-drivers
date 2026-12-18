local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for i in next,c do
assert(i=="id"or i=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(i))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.ef00.sensors"for _,d in ipairs(b(f,"ef00.sensors","contracts.families.ef00.sensors"))do
a[#a+1]=d
end
local g=require"contracts.families.ef00.sensors.air_quality_vw5ufrvc"for _,d in ipairs(b(g,"ef00.sensors.air_quality_vw5ufrvc","contracts.families.ef00.sensors.air_quality_vw5ufrvc"))do
a[#a+1]=d
end
local h=require"contracts.families.ef00.sensors.lincukoo_n02"for _,d in ipairs(b(h,"ef00.sensors.lincukoo_n02","contracts.families.ef00.sensors.lincukoo_n02"))do
a[#a+1]=d
end
return a
