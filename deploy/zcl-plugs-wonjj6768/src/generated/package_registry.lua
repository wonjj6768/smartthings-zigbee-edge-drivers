local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for k in next,d do
assert(k=="id"or k=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(k))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local f=require"contracts.families.zcl.plugs"for _,c in ipairs(b(f,"zcl.plugs","contracts.families.zcl.plugs"))do
a[#a+1]=c
end
local g=require"contracts.families.zcl.plugs.third_reality_gen3"for _,c in ipairs(b(g,"zcl.plugs.third_reality_gen3","contracts.families.zcl.plugs.third_reality_gen3"))do
a[#a+1]=c
end
local h=require"contracts.families.zcl.plugs.third_reality_dual"for _,c in ipairs(b(h,"zcl.plugs.third_reality_dual","contracts.families.zcl.plugs.third_reality_dual"))do
a[#a+1]=c
end
local i=require"contracts.families.zcl.plugs.aqara_h2_uk"for _,c in ipairs(b(i,"zcl.plugs.aqara_h2_uk","contracts.families.zcl.plugs.aqara_h2_uk"))do
a[#a+1]=c
end
local j=require"contracts.families.zcl.plugs.aqara_h2_outdoor"for _,c in ipairs(b(j,"zcl.plugs.aqara_h2_outdoor","contracts.families.zcl.plugs.aqara_h2_outdoor"))do
a[#a+1]=c
end
return a
