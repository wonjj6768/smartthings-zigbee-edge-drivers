local function c(a,d,module_name)
assert(type(a)=="table","Canonical catalog must return a table: "..module_name)for h in next,a do
assert(h=="id"or h=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(h))end
assert(a.id==d,"Canonical catalog id mismatch: "..module_name)assert(type(a.registrations)=="table","Canonical catalog registrations missing: "..module_name)return a.registrations
end
local b={}local f=require"contracts.families.ef00.switch_basic"for _,e in ipairs(c(f,"ef00.switch.basic","contracts.families.ef00.switch_basic"))do
b[#b+1]=e
end
local g=require"contracts.families.ef00.switch_panel_t3e_mua6ucdj"for _,e in ipairs(c(g,"ef00.switch.panel.t3e_mua6ucdj","contracts.families.ef00.switch_panel_t3e_mua6ucdj"))do
b[#b+1]=e
end
return b
