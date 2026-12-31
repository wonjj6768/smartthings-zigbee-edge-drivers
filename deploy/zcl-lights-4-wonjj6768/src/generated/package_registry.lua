local function b(c,e,module_name)
assert(type(c)=="table","Canonical catalog must return a table: "..module_name)for i in next,c do
assert(i=="id"or i=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(i))end
assert(c.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(c.registrations)=="table","Canonical catalog registrations missing: "..module_name)return c.registrations
end
local a={}local f=require"contracts.families.zcl.lights.hzc_d726_zg"for _,d in ipairs(b(f,"zcl.lights.hzc_d726_zg","contracts.families.zcl.lights.hzc_d726_zg"))do
a[#a+1]=d
end
local g=require"contracts.families.zcl.lights.freelux_frx104"for _,d in ipairs(b(g,"zcl.lights.freelux_frx104","contracts.families.zcl.lights.freelux_frx104"))do
a[#a+1]=d
end
local h=require"contracts.families.zcl.lights.adeo_zbek_30"for _,d in ipairs(b(h,"zcl.lights.adeo_zbek_30","contracts.families.zcl.lights.adeo_zbek_30"))do
a[#a+1]=d
end
return a
