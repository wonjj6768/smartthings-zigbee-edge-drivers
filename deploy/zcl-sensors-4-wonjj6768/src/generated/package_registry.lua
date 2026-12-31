local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for x in next,d do
assert(x=="id"or x=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(x))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local n=require"contracts.families.zcl.sensors.zigbeetlc_dual"for _,c in ipairs(b(n,"zcl.sensors.zigbeetlc_dual","contracts.families.zcl.sensors.zigbeetlc_dual"))do
a[#a+1]=c
end
local o=require"contracts.families.zcl.sensors.multir_mirsr100"for _,c in ipairs(b(o,"zcl.sensors.multir_mirsr100","contracts.families.zcl.sensors.multir_mirsr100"))do
a[#a+1]=c
end
local p=require"contracts.families.zcl.sensors.heiman_m_safety"for _,c in ipairs(b(p,"zcl.sensors.heiman_m_safety","contracts.families.zcl.sensors.heiman_m_safety"))do
a[#a+1]=c
end
local q=require"contracts.families.zcl.sensors.somfy_opening"for _,c in ipairs(b(q,"zcl.sensors.somfy_opening","contracts.families.zcl.sensors.somfy_opening"))do
a[#a+1]=c
end
local r=require"contracts.families.zcl.sensors.shelly_outdoor"for _,c in ipairs(b(r,"zcl.sensors.shelly_outdoor","contracts.families.zcl.sensors.shelly_outdoor"))do
a[#a+1]=c
end
local s=require"contracts.families.zcl.sensors.zigbeetlc_zgzv_additions"for _,c in ipairs(b(s,"zcl.sensors.zigbeetlc_zgzv_additions","contracts.families.zcl.sensors.zigbeetlc_zgzv_additions"))do
a[#a+1]=c
end
local t=require"contracts.families.zcl.sensors.contact_water_additions"for _,c in ipairs(b(t,"zcl.sensors.contact_water_additions","contracts.families.zcl.sensors.contact_water_additions"))do
a[#a+1]=c
end
local u=require"contracts.families.zcl.sensors.passive_alarm_additions"for _,c in ipairs(b(u,"zcl.sensors.passive_alarm_additions","contracts.families.zcl.sensors.passive_alarm_additions"))do
a[#a+1]=c
end
local v=require"contracts.families.zcl.sensors.thirdreality_filter"for _,c in ipairs(b(v,"zcl.sensors.thirdreality_filter","contracts.families.zcl.sensors.thirdreality_filter"))do
a[#a+1]=c
end
local f=require"contracts.families.zcl.sensors.third_reality_scale"for _,c in ipairs(b(f,"zcl.sensors.third_reality_scale","contracts.families.zcl.sensors.third_reality_scale"))do
a[#a+1]=c
end
local g=require"contracts.families.zcl.sensors.easyiot_ds01"for _,c in ipairs(b(g,"zcl.sensors.easyiot_ds01","contracts.families.zcl.sensors.easyiot_ds01"))do
a[#a+1]=c
end
local h=require"contracts.families.zcl.sensors.easyiot_ms01"for _,c in ipairs(b(h,"zcl.sensors.easyiot_ms01","contracts.families.zcl.sensors.easyiot_ms01"))do
a[#a+1]=c
end
local i=require"contracts.families.zcl.sensors.easyiot_ws01"for _,c in ipairs(b(i,"zcl.sensors.easyiot_ws01","contracts.families.zcl.sensors.easyiot_ws01"))do
a[#a+1]=c
end
local j=require"contracts.families.zcl.sensors.hysyiot_hs106z"for _,c in ipairs(b(j,"zcl.sensors.hysyiot_hs106z","contracts.families.zcl.sensors.hysyiot_hs106z"))do
a[#a+1]=c
end
local k=require"contracts.families.zcl.sensors.owon_fds315_ah"for _,c in ipairs(b(k,"zcl.sensors.owon_fds315_ah","contracts.families.zcl.sensors.owon_fds315_ah"))do
a[#a+1]=c
end
local l=require"contracts.families.zcl.sensors.tcl_p2_wt"for _,c in ipairs(b(l,"zcl.sensors.tcl_p2_wt","contracts.families.zcl.sensors.tcl_p2_wt"))do
a[#a+1]=c
end
local m=require"contracts.families.zcl.sensors.zp01"for _,c in ipairs(b(m,"zcl.sensors.zp01","contracts.families.zcl.sensors.zp01"))do
a[#a+1]=c
end
return a
