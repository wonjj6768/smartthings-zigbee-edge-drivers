local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for j in next,c do
assert(j=="id"or j=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(j))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.ef00.presence.general_2"for _,d in ipairs(b(f,"ef00.presence.general.2","contracts.families.ef00.presence.general_2"))do
a[#a+1]=d
end
local g=require"contracts.families.ef00.presence.hs206z"for _,d in ipairs(b(g,"ef00.presence.hs206z","contracts.families.ef00.presence.hs206z"))do
a[#a+1]=d
end
local h=require"contracts.families.ef00.presence.hs209z"for _,d in ipairs(b(h,"ef00.presence.hs209z","contracts.families.ef00.presence.hs209z"))do
a[#a+1]=d
end
local i=require"contracts.families.ef00.presence.hs207z"for _,d in ipairs(b(i,"ef00.presence.hs207z","contracts.families.ef00.presence.hs207z"))do
a[#a+1]=d
end
return a
