local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for l in next,d do
assert(l=="id"or l=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(l))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local f=require"contracts.families.zcl.switches.sonoff_legacy_additions"for _,c in ipairs(b(f,"zcl.switches.sonoff_legacy_additions","contracts.families.zcl.switches.sonoff_legacy_additions"))do
a[#a+1]=c
end
local g=require"contracts.families.zcl.switches.sonoff_mini_zb2gs"for _,c in ipairs(b(g,"zcl.switches.sonoff_mini_zb2gs","contracts.families.zcl.switches.sonoff_mini_zb2gs"))do
a[#a+1]=c
end
local h=require"contracts.families.zcl.switches.sonoff_mini_zb2gs_l"for _,c in ipairs(b(h,"zcl.switches.sonoff_mini_zb2gs_l","contracts.families.zcl.switches.sonoff_mini_zb2gs_l"))do
a[#a+1]=c
end
local i=require"contracts.families.zcl.switches.engo_erel16zb"for _,c in ipairs(b(i,"zcl.switches.engo_erel16zb","contracts.families.zcl.switches.engo_erel16zb"))do
a[#a+1]=c
end
local j=require"contracts.families.zcl.switches.easyiot_zb_sw"for _,c in ipairs(b(j,"zcl.switches.easyiot_zb_sw","contracts.families.zcl.switches.easyiot_zb_sw"))do
a[#a+1]=c
end
local k=require"contracts.families.zcl.switches.ts0003_three_gang"for _,c in ipairs(b(k,"zcl.switches.ts0003_three_gang","contracts.families.zcl.switches.ts0003_three_gang"))do
a[#a+1]=c
end
return a
