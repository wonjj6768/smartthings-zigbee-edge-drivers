local m,D,c,f,u=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.data_types",require"st.zigbee.device_management"local n,a=c.definition_registry()local b,e,h=1282,0,2


local function y(g,x,w)
if g<x then
return x
end
if g>w then
return w
end
return g
end
local function p(g,o,s,r,A)
if type(g)~="number"then
return nil
end
if o==s then
return r
end
local G=(g-o)/(s-o)return r+((A-r)*G)
end
local function j(g)
if type(g)~="number"then
return g
end
local t=p(g,100,10,0,100)if t==nil then
return nil
end
return math.floor(y(t,0,100)+0.5)
end
local function l(g)
if type(g)~="number"then
return g
end
local t=p(y(g,0,100),0,100,100,10)if t==nil then
return nil
end
return math.floor(y(t,10,100)+0.5)
end
local function k()
return m.cluster_attribute(1282,61440,{name="tuya_siren_alarm_report",data_type=f.Uint8,read_only=true,read_on_configure=false,read_on_refresh=false,
from_device=function(g)return g~=0 end,emit=D.alarm()
})
end
local C,q,i={profile="safety-alarm-battery-volume",zcl_clusters={m.alarm(),k(),m.battery(),m.cluster_attribute(b,h,{name="volume",emit=D.audio_volume(),from_device=j,to_device=l,data_type=f.Uint8,write_type=f.Uint8,read_on_configure=true})}},{profile="safety-alarm-volume",zcl_clusters={m.alarm(),k(),m.cluster_attribute(b,h,{name="volume",emit=D.audio_volume(),from_device=j,to_device=l,data_type=f.Uint8,write_type=f.Uint8,read_on_configure=true})}},{profile="safety-alarm-battery",zcl_clusters={m.alarm(),m.battery(),m.cluster_attribute(b,e,{name="max_duration",data_type=f.Uint16,write_type=f.Uint16,read_on_configure=true})}}local v={profile="safety-siren-frient-sirzb112",zcl_clusters={m.switch{endpoint=43,component="main"},m.alarm_1_or_2{endpoint=43},m.tamper{endpoint=43},m.battery_low{endpoint=43},m.battery{endpoint=43},m.cluster_attribute(b,e,{name="max_duration",endpoint=43,data_type=f.Uint16,write_type=f.Uint16,read_on_configure=true})},
configure=function(F,B)
for _,z in ipairs{m.CLUSTER_ON_OFF,m.CLUSTER_POWER_CONFIGURATION}do
B:send(u.build_bind_request(B,z,F.environment_info.hub_zigbee_eui,43))end
end
}a(C,c.create_fingerprints("TS0219",{"_TYZB01_bwsijaty","_TYZB01_rs7ff6o7","_TYZB01_ynsiasng"}))a(q,c.create_fingerprints("TS0219",{"_TZ3000_vdfwjopk"}))a(i,c.create_fingerprints("TS0216",{"_TYZB01_4obovpbi","_TYZB01_8scntis1"}))a(i,{c.create_fingerprint("AduroSmart Eria","Smart Siren"),c.create_fingerprint("Heiman","WarningDevice")})a(v,{c.create_fingerprint("frient A/S","SIRZB-112")})local d={}for H,g in pairs(i)do d[H]=g end
d.zcl_clusters={}for _,E in ipairs(i.zcl_clusters)do
d.zcl_clusters[#d.zcl_clusters+1]=E
end
d.zcl_clusters[#d.zcl_clusters+1]=k()a(d,c.create_fingerprints("TS0216",{"_TYZB01_sbpc1zrb"}))m.attach_reporting_capabilities(n,{{1,"rpt-tbv"},{2,"rpt-tkjy"},{3,"rpt-tiuv"},{4,"rpt-tiuv"},{5,"rpt-swk"},{6,"rpt-tiuv"}})return{id="zcl.sensors.sirens",registrations=n}
