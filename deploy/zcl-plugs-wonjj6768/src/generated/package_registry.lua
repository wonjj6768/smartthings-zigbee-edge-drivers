local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for s in next,d do
assert(s=="id"or s=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(s))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local i=require"contracts.families.zcl.plugs"for _,c in ipairs(b(i,"zcl.plugs","contracts.families.zcl.plugs"))do
a[#a+1]=c
end
local j=require"contracts.families.zcl.plugs.third_reality_gen3"for _,c in ipairs(b(j,"zcl.plugs.third_reality_gen3","contracts.families.zcl.plugs.third_reality_gen3"))do
a[#a+1]=c
end
local k=require"contracts.families.zcl.plugs.third_reality_dual"for _,c in ipairs(b(k,"zcl.plugs.third_reality_dual","contracts.families.zcl.plugs.third_reality_dual"))do
a[#a+1]=c
end
local l=require"contracts.families.zcl.plugs.aqara_h2_uk"for _,c in ipairs(b(l,"zcl.plugs.aqara_h2_uk","contracts.families.zcl.plugs.aqara_h2_uk"))do
a[#a+1]=c
end
local m=require"contracts.families.zcl.plugs.aqara_h2_outdoor"for _,c in ipairs(b(m,"zcl.plugs.aqara_h2_outdoor","contracts.families.zcl.plugs.aqara_h2_outdoor"))do
a[#a+1]=c
end
local n=require"contracts.families.zcl.plugs.easyiot_zb_mpl01"for _,c in ipairs(b(n,"zcl.plugs.easyiot_zb_mpl01","contracts.families.zcl.plugs.easyiot_zb_mpl01"))do
a[#a+1]=c
end
local o=require"contracts.families.zcl.plugs.sonoff_s60zbtpf"for _,c in ipairs(b(o,"zcl.plugs.sonoff_s60zbtpf","contracts.families.zcl.plugs.sonoff_s60zbtpf"))do
a[#a+1]=c
end
local p=require"contracts.families.zcl.plugs.eyzee_ts011f_gpo"for _,c in ipairs(b(p,"zcl.plugs.eyzee_ts011f_gpo","contracts.families.zcl.plugs.eyzee_ts011f_gpo"))do
a[#a+1]=c
end
local q=require"contracts.families.zcl.plugs.lupus_ls12136"for _,c in ipairs(b(q,"zcl.plugs.lupus_ls12136","contracts.families.zcl.plugs.lupus_ls12136"))do
a[#a+1]=c
end
local f=require"contracts.families.zcl.plugs.sercomm_telstra"for _,c in ipairs(b(f,"zcl.plugs.sercomm_telstra","contracts.families.zcl.plugs.sercomm_telstra"))do
a[#a+1]=c
end
local g=require"contracts.families.zcl.plugs.innr_osp240"for _,c in ipairs(b(g,"zcl.plugs.innr_osp240","contracts.families.zcl.plugs.innr_osp240"))do
a[#a+1]=c
end
local h=require"contracts.families.zcl.plugs.led_trading_9134"for _,c in ipairs(b(h,"zcl.plugs.led_trading_9134","contracts.families.zcl.plugs.led_trading_9134"))do
a[#a+1]=c
end
return a
