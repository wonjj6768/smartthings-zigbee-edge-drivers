local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for s in next,d do
assert(s=="id"or s=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(s))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local i=require"contracts.families.zcl.lights.z2m_absorption"for _,c in ipairs(b(i,"zcl.lights.z2m_absorption","contracts.families.zcl.lights.z2m_absorption"))do
a[#a+1]=c
end
local j=require"contracts.families.zcl.lights.shelly_dimmer"for _,c in ipairs(b(j,"zcl.lights.shelly_dimmer","contracts.families.zcl.lights.shelly_dimmer"))do
a[#a+1]=c
end
local k=require"contracts.families.zcl.lights.wave19_exact_aliases"for _,c in ipairs(b(k,"zcl.lights.wave19_exact_aliases","contracts.families.zcl.lights.wave19_exact_aliases"))do
a[#a+1]=c
end
local l=require"contracts.families.zcl.lights.wave19_exact"for _,c in ipairs(b(l,"zcl.lights.wave19.exact","contracts.families.zcl.lights.wave19_exact"))do
a[#a+1]=c
end
local m=require"contracts.families.zcl.lights.philips_flux"for _,c in ipairs(b(m,"zcl.lights.philips_flux","contracts.families.zcl.lights.philips_flux"))do
a[#a+1]=c
end
local n=require"contracts.families.zcl.lights.philips_recent"for _,c in ipairs(b(n,"zcl.lights.philips_recent","contracts.families.zcl.lights.philips_recent"))do
a[#a+1]=c
end
local o=require"contracts.families.zcl.lights.philips_lwm007"for _,c in ipairs(b(o,"zcl.lights.philips_lwm007","contracts.families.zcl.lights.philips_lwm007"))do
a[#a+1]=c
end
local p=require"contracts.families.zcl.lights.philips_lcx049"for _,c in ipairs(b(p,"zcl.lights.philips_lcx049","contracts.families.zcl.lights.philips_lcx049"))do
a[#a+1]=c
end
local q=require"contracts.families.zcl.lights.ikea_kajplats_ws_clear"for _,c in ipairs(b(q,"zcl.lights.ikea_kajplats_ws_clear","contracts.families.zcl.lights.ikea_kajplats_ws_clear"))do
a[#a+1]=c
end
local f=require"contracts.families.zcl.lights.awox_eglo_zmb_tw"for _,c in ipairs(b(f,"zcl.lights.awox_eglo_zmb_tw","contracts.families.zcl.lights.awox_eglo_zmb_tw"))do
a[#a+1]=c
end
local g=require"contracts.families.zcl.lights.philips_tento_wca"for _,c in ipairs(b(g,"zcl.lights.philips_tento_wca","contracts.families.zcl.lights.philips_tento_wca"))do
a[#a+1]=c
end
local h=require"contracts.families.zcl.lights.third_reality_color_bulb"for _,c in ipairs(b(h,"zcl.lights.third_reality_color_bulb","contracts.families.zcl.lights.third_reality_color_bulb"))do
a[#a+1]=c
end
return a
