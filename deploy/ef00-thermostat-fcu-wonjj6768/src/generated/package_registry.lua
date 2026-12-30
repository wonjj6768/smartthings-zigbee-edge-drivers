local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for i in next,c do
assert(i=="id"or i=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(i))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.ef00.thermostats.fcu"for _,d in ipairs(b(f,"ef00.thermostats.fcu","contracts.families.ef00.thermostats.fcu"))do
a[#a+1]=d
end
local g=require"contracts.families.ef00.thermostats.legacy"for _,d in ipairs(b(g,"ef00.thermostats.legacy","contracts.families.ef00.thermostats.legacy"))do
a[#a+1]=d
end
local h=require"contracts.families.ef00.thermostats.hhst001_tenths"for _,d in ipairs(b(h,"ef00.thermostats.hhst001_tenths","contracts.families.ef00.thermostats.hhst001_tenths"))do
a[#a+1]=d
end
return a
