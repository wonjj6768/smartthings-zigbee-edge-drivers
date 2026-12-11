local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for i in next,c do
assert(i=="id"or i=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(i))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.zcl.lights.aqara_t2_strip_6212"for _,d in ipairs(b(f,"zcl.lights.aqara_t2_strip_6212","contracts.families.zcl.lights.aqara_t2_strip_6212"))do
a[#a+1]=d
end
local g=require"contracts.families.zcl.lights.aqara_t2_downlight_6213"for _,d in ipairs(b(g,"zcl.lights.aqara_t2_downlight_6213","contracts.families.zcl.lights.aqara_t2_downlight_6213"))do
a[#a+1]=d
end
local h=require"contracts.families.zcl.lights.aqara_t1_floor_6207"for _,d in ipairs(b(h,"zcl.lights.aqara_t1_floor_6207","contracts.families.zcl.lights.aqara_t1_floor_6207"))do
a[#a+1]=d
end
return a
