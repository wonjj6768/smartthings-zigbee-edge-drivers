local e,ak,I=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family"local U,j,w,O=I.create_fingerprint,require"st.zigbee.data_types",require"st.capabilities",require"st.zigbee.device_management"
local B,l=I.definition_registry()
local function A(d,_,h)
if h and h.raw_value==255 then return nil end
return d
end
local function E(d,_,h)
local ag=h.zb_rx.body.zcl_body
local r=type(ag.get_attribute_data)=="function"and ag:get_attribute_data(32)if type(r)=="table"then r=r.value end
if type(r)=="number"and r<255 then return end
if h.raw_value~=255 then return d end
end
local function s(i)
i.from_device=i.from_device or A
return e.battery(i)
end
local function F(i)
i.from_device=i.from_device or A
return e.battery_voltage(i)
end
local function H(Y,ae)
return function(_,d)
if d==255 then return end
return{w.battery.battery(math.floor(math.max(0,math.min(100,(d-Y)*100/(ae-Y)))+0.5)),w.voltageMeasurement.voltage{value=d/10,unit="V"}}
end
end
local function z(_,d)
return(d&0xF03C0F)~=0 and w.batteryLevel.battery.critical()or w.batteryLevel.battery.normal()
end
local function f(_,d)
return d and w.batteryLevel.battery.critical()or w.batteryLevel.battery.normal()
end
local function Q(a)
local g=a:get_endpoint(2818)if g~=nil then
pcall(e.send_raw_cluster_command,a,2818,0,"",g)end
local K=a:get_endpoint(1)if K~=nil then
for _,q in ipairs{33,32}do
pcall(e.read_attribute,a,1,q,K)end
end
local u=a:get_endpoint(1026)if u~=nil then
pcall(e.read_attribute,a,1026,0,u)end
end
local function V(c,ad)
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.read_on_configure=false
c.emit=function(a,d,h)
if h.command_id==0 then return ad(a,d)end
end
return c
end
local function b(c)
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
return c
end
local function J(x,i,N)
local G={x(i),e.tamper(i),e.battery_low(i)}G[3].emit=f
if not N then
for ai,c in ipairs(G)do G[ai]=V(c,c.emit)end
end
return G
end
local function D(a)
for _,q in ipairs{33,32}do
pcall(e.read_attribute,a,1,q,a:get_endpoint(1))end
end
do
local function p(a,_,h)
return h and h.zb_rx and h.endpoint or a:get_endpoint(1)
end
local function n(C,a)
local k=a:get_endpoint(1)for _,q in ipairs{33,32}do
e.bind_cluster(a,1,C.environment_info.hub_zigbee_eui,k)e.configure_reporting(a,{cluster=1,attribute=q,data_type=j.Uint8,minimum_interval=3600,maximum_interval=65000,reportable_change=10},k,{auto_endpoint=true})pcall(e.read_attribute,a,1,q,k)end
end
local function o(C,a)
for _,k in pairs(a.zigbee_endpoints)do
if a:supports_server_cluster(1026,k.id)then
e.bind_cluster(a,1026,C.environment_info.hub_zigbee_eui,k.id)e.configure_reporting(a,{cluster=1026,attribute=0,data_type=j.Int16,minimum_interval=10,maximum_interval=3600,reportable_change=100},k.id,{auto_endpoint=true})pcall(e.read_attribute,a,1026,0,k.id)end
end
end
do
local t={profile="safety-contact-sengled-g73",magic_packet=false,parent_refresh=D,configure=n,zcl_clusters={b(e.contact{component="main",read_on_configure=false,read_on_refresh=false,ias_configure_method=0}),b(e.tamper{component="main",read_on_configure=false,read_on_refresh=false,ias_configure_method=0}),b(e.battery_low{component="main",read_on_configure=false,read_on_refresh=false,ias_configure_method=0,emit=f})}}for _,x in ipairs{s,F}do
t.zcl_clusters[#t.zcl_clusters+1]=b(x{endpoint=p,component="main",read_on_configure=false,read_on_refresh=false,reporting_defaults={minimum_interval=3600,maximum_interval=65000,reportable_change=10}})end
l(t,{U("sengled","E1D-G73"),U("sengled","E2D-G73")})end
do
local S={profile="safety-sound-ecolink-ffzb1",magic_packet=false,
parent_refresh=function(a)
pcall(e.read_attribute,a,1026,0,a:get_endpoint(1026))D(a)
end,
configure=o,zcl_clusters={b(e.alarm{component="main",read_only=true,read_on_configure=false,read_on_refresh=false,ias_configure_method=0,
emit=function(_,d)return d and w.soundSensor.sound.detected()or w.soundSensor.sound.not_detected()end}),
b(e.tamper{component="main",read_only=true,read_on_configure=false,read_on_refresh=false,ias_configure_method=0}),b(e.battery_low{component="main",read_only=true,read_on_configure=false,read_on_refresh=false,ias_configure_method=0,emit=f}),b(e.temperature{component="main",data_type=j.Int16,read_only=true,read_on_configure=false,read_on_refresh=false,reporting_defaults={minimum_interval=10,maximum_interval=3600,reportable_change=100,all_endpoints=true}}),b(s{component="main",read_only=true,read_on_configure=false,read_on_refresh=false,from_device=E}),e.cluster_attribute(1,32,{name="ecolink_sound_voltage",component="main",data_type=j.Uint8,read_only=true,read_on_configure=false,read_on_refresh=false,emit=H(22,30)})}}l(S,{U("Ecolink","FFZB1-SM-ECO")})end
do
local function L(T,a)
local ab,aj=false,false
for _,ah in ipairs(T.body.zcl_body.alert_structure_list or{})do
local d=ah.value
if(d&12288)~=0 then
if(d&255)==130 then aj=true else ab=true end
end
end
a:emit_event(ab and w.waterSensor.water.wet()or w.waterSensor.water.dry())a:emit_event(f(nil,aj))
end
local v={profile="safety-water-waxman-8840100h",magic_packet=false,parent_refresh=Q,
configure=function(C,a)
if a:supports_server_cluster(1280)then O.configure_ias_zone(a,1,C.environment_info.hub_zigbee_eui)end
local g=a:get_endpoint(2818)if g~=nil then
e.bind_cluster(a,2818,C.environment_info.hub_zigbee_eui,g)end
n(C,a)o(C,a)
end,
zcl_clusters={{cluster_id=2818,command_id=0,command_extractor=L,read_only=true},{cluster_id=2818,command_id=1,command_extractor=L,read_only=true},b(e.temperature{component="main",data_type=j.Int16,read_only=true,read_on_configure=false,read_on_refresh=false,reporting_defaults={minimum_interval=10,maximum_interval=3600,reportable_change=100,all_endpoints=true}}),e.cluster_attribute(1,62,{name="waxman_battery_alarm",component="main",data_type=j.Bitmap32,read_only=true,read_on_configure=false,read_on_refresh=false,emit=z})}}for _,x in ipairs{s,F}do
v.zcl_clusters[#v.zcl_clusters+1]=b(x{endpoint=p,component="main",read_on_configure=false,read_on_refresh=false,reporting_defaults={minimum_interval=3600,maximum_interval=65000,reportable_change=10}})end
l(v,{U("WAXMAN","leakSMART Water Sensor V2")})end
end
do
local function y(af,x,ac)
local G=J(x,{component="main",read_only=true,read_on_configure=false,read_on_refresh=false,configure_reporting=false,ias_configure_method=1})if ac then
for _,c in ipairs{s,F}do
G[#G+1]=b(c{component="main",read_only=true,read_on_configure=false,read_on_refresh=false})end
G[#G+1]=e.cluster_attribute(1,62,{name="battery_alarm",component="main",data_type=j.Bitmap32,read_only=true,read_on_configure=false,read_on_refresh=false,emit=z})end
return{profile=af,magic_packet=false,zcl_clusters=G}
end
local R=y("safety-contact-aurora-window",e.contact,true)l(R,{U("Aurora","WindowSensor51AU")})local M=y("safety-contact-livingwise-lvs",e.contact)l(M,{U("ORVIBO","e70f96b3773a4c9283c6862dbafb6a99")})local W=y("safety-water-orvibo-sw21",e.water)l(W,{U("HEIMAN","da2edf1ded0d44e1815d06f45ce02029"),U("Heiman","2f077707a13f4120846e0775df7e2efe")})local Z=y("safety-co-climax-co8",e.carbon_monoxide,true)l(Z,{U("ClimaxTechnology","CO_00.00.00.15TC"),U("ClimaxTechnology","CO_00.00.00.22TC")})end
do
local X,P,m={[16]=1,[17]=15,[18]=30,[19]=30,[20]=50,[21]=50,[22]=70,[23]=70,[24]=90,[25]=90,[26]=100,[27]=100,[28]=100},ak.battery(),{profile="safety-motion-smartthings-pgc314",magic_packet=false,additional_zcl_profiles={64513},zcl_clusters=J(e.motion,{component="main",read_only=true,read_on_configure=false,read_on_refresh=false,configure_reporting=false,ias_configure_method=1})}m.zcl_clusters[#m.zcl_clusters+1]={cluster_id=64516,command_id=0,mfg_code=4362,profile_id=64513,read_only=true,
command_extractor=function(T,a)
if T.address_header.profile.value~=64513 then return end
local d=T.body.zcl_body.body_bytes:byte()if(d&1)==0 then
local r=d>>2
a:emit_event(P(a,X[math.min(28,r)]or 0))a:emit_event(w.voltageMeasurement.voltage{value=r/10,unit="V"})end
a:emit_event((d&2)~=0 and w.motionSensor.motion.active()or w.motionSensor.motion.inactive())
end
}l(m,{U("SmartThings","PGC314")})end
e.attach_reporting_capabilities(B,{{1,"rpt-edw"},{2,"rpt-fws"},{3,"rpt-ldr"}})return{id="zcl.sensors.passive_alarm_additions",registrations=B}
