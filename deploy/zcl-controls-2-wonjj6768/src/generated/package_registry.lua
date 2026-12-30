local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for n in next,d do
assert(n=="id"or n=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(n))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local f=require"contracts.families.zcl.controls.z2m_absorption"for _,c in ipairs(b(f,"zcl.controls.z2m_absorption","contracts.families.zcl.controls.z2m_absorption"))do
a[#a+1]=c
end
local g=require"contracts.families.zcl.controls.jethome"for _,c in ipairs(b(g,"zcl.controls.jethome","contracts.families.zcl.controls.jethome"))do
a[#a+1]=c
end
local h=require"contracts.families.zcl.controls.sonoff"for _,c in ipairs(b(h,"zcl.controls.sonoff","contracts.families.zcl.controls.sonoff"))do
a[#a+1]=c
end
local i=require"contracts.families.zcl.controls.ikea_e1766"for _,c in ipairs(b(i,"zcl.controls.ikea_e1766","contracts.families.zcl.controls.ikea_e1766"))do
a[#a+1]=c
end
local j=require"contracts.families.zcl.controls.ikea_bilresa_e2489"for _,c in ipairs(b(j,"zcl.controls.ikea_bilresa_e2489","contracts.families.zcl.controls.ikea_bilresa_e2489"))do
a[#a+1]=c
end
local k=require"contracts.families.zcl.controls.ikea_bilresa_e2490"for _,c in ipairs(b(k,"zcl.controls.ikea_bilresa_e2490","contracts.families.zcl.controls.ikea_bilresa_e2490"))do
a[#a+1]=c
end
local l=require"contracts.families.zcl.controls.vimar_remote"for _,c in ipairs(b(l,"zcl.controls.vimar_remote","contracts.families.zcl.controls.vimar_remote"))do
a[#a+1]=c
end
local m=require"contracts.families.zcl.controls.halemeier_ha_zgmw2_s"for _,c in ipairs(b(m,"zcl.controls.halemeier_ha_zgmw2_s","contracts.families.zcl.controls.halemeier_ha_zgmw2_s"))do
a[#a+1]=c
end
return a
