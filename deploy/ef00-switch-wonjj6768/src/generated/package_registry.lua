local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for j in next,c do
assert(j=="id"or j=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(j))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.ef00.switch_basic"for _,d in ipairs(b(f,"ef00.switch.basic","contracts.families.ef00.switch_basic"))do
a[#a+1]=d
end
local g=require"contracts.families.ef00.switch_panel_t3e_mua6ucdj"for _,d in ipairs(b(g,"ef00.switch.panel.t3e_mua6ucdj","contracts.families.ef00.switch_panel_t3e_mua6ucdj"))do
a[#a+1]=d
end
local h=require"contracts.families.ef00.switches.nova_sa6"for _,d in ipairs(b(h,"ef00.switches.nova_sa6","contracts.families.ef00.switches.nova_sa6"))do
a[#a+1]=d
end
local i=require"contracts.families.ef00.switches.milfra_six_gang"for _,d in ipairs(b(i,"ef00.switches.milfra_six_gang","contracts.families.ef00.switches.milfra_six_gang"))do
a[#a+1]=d
end
return a
