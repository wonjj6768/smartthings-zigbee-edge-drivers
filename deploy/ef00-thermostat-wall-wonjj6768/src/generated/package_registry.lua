local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for i in next,c do
assert(i=="id"or i=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(i))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.ef00.thermostats.wall"for _,d in ipairs(b(f,"ef00.thermostats.wall","contracts.families.ef00.thermostats.wall"))do
a[#a+1]=d
end
local g=require"contracts.families.ef00.thermostats.floor_jrtvxwvy"for _,d in ipairs(b(g,"ef00.thermostats.floor_jrtvxwvy","contracts.families.ef00.thermostats.floor_jrtvxwvy"))do
a[#a+1]=d
end
local h=require"contracts.families.ef00.thermostats.knockautx_wtfha025"for _,d in ipairs(b(h,"ef00.thermostats.knockautx_wtfha025","contracts.families.ef00.thermostats.knockautx_wtfha025"))do
a[#a+1]=d
end
return a
