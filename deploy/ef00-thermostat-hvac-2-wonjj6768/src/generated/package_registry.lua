local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for k in next,d do
assert(k=="id"or k=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(k))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local f=require"contracts.families.ef00.thermostats.wave6a_wall"for _,c in ipairs(b(f,"ef00.thermostats.wave6a_wall","contracts.families.ef00.thermostats.wave6a_wall"))do
a[#a+1]=c
end
local g=require"contracts.families.ef00.thermostats.wave12_wall"for _,c in ipairs(b(g,"ef00.thermostats.wave12_wall","contracts.families.ef00.thermostats.wave12_wall"))do
a[#a+1]=c
end
local h=require"contracts.families.ef00.thermostats.wave12_fcu"for _,c in ipairs(b(h,"ef00.thermostats.wave12_fcu","contracts.families.ef00.thermostats.wave12_fcu"))do
a[#a+1]=c
end
local i=require"contracts.families.ef00.thermostats.z2m_absorption_wall"for _,c in ipairs(b(i,"ef00.thermostats.z2m_absorption_wall","contracts.families.ef00.thermostats.z2m_absorption_wall"))do
a[#a+1]=c
end
local j=require"contracts.families.ef00.thermostats.homycloud_ept"for _,c in ipairs(b(j,"ef00.thermostats.homycloud_ept","contracts.families.ef00.thermostats.homycloud_ept"))do
a[#a+1]=c
end
return a
