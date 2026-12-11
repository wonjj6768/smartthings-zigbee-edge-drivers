local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for i in next,c do
assert(i=="id"or i=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(i))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.zcl.plugs"for _,d in ipairs(b(f,"zcl.plugs","contracts.families.zcl.plugs"))do
a[#a+1]=d
end
local g=require"contracts.families.zcl.plugs.third_reality_gen3"for _,d in ipairs(b(g,"zcl.plugs.third_reality_gen3","contracts.families.zcl.plugs.third_reality_gen3"))do
a[#a+1]=d
end
local h=require"contracts.families.zcl.plugs.third_reality_dual"for _,d in ipairs(b(h,"zcl.plugs.third_reality_dual","contracts.families.zcl.plugs.third_reality_dual"))do
a[#a+1]=d
end
return a
