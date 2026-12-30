local d,aq,u,b,h,g,aJ,y,ah,aD=require"protocol.zcl",require"contracts.helpers.lumi_metering",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.zcl",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.zigbee.device_management",require"st.zigbee.zcl.clusters".OnOff,require"st.zigbee.constants"
local x,a=b.definition_registry()
local function t(aK,be)
local ad={}for _,bf in ipairs(be)do
ad[#ad+1]=b.create_fingerprint(aK,bf)end
return ad
end
local function j(an,D)
return{profile=an,zcl_clusters=D}
end
local function i(V,as,az)
return function(B,f)
for _,m in ipairs(V)do
f:send(y.build_bind_request(f,d.CLUSTER_ON_OFF,B.environment_info.hub_zigbee_eui,m))if as then
d.configure_reporting(f,{cluster=ah.ID,attribute=ah.attributes.OnOff.ID,data_type=ah.attributes.OnOff.base_type,minimum_interval=0,maximum_interval=3600},m,{auto_endpoint=not az,defer_on_override=true})end
end
end
end
local function R(an,V,ac)
ac=ac or{}local D={}for aG,m in ipairs(V)do
D[#D+1]=d.switch{endpoint=m,component=aG==1 and"main"or("switch"..tostring(aG))}end
h.append_clusters(D,h.metering_clusters{endpoint=V[1],include_switch=false,include_current=true,energy_scale=100})if ac.tuya_magic then
h.append_clusters(D,d.tuya_magic_packet())end
if ac.power_outage_memory then
h.append_clusters(D,d.tuya_power_outage_memory())end
local F=j(an,D)if ac.bind_on_off then
F.configure=i(V,ac.configure_on_off_reporting,true)end
return F
end
local function G(aF)
return h.metering_clusters{include_switch=true,include_current=aF}
end
local A,s=j("plugs-switch",{d.switch()}),j("plugs-switch",{d.switch(),d.tuya_magic_packet()})s.configure=i({1},true)local Z=j("plugs-lidl-hg06337",{d.switch{endpoint=11,component="main"},d.tuya_magic_packet(),d.indicator_mode{endpoint=11}})Z.configure=i({11},true,true)local ag=j("plugs-switch-child-lock",{d.switch(),d.tuya_magic_packet(),d.child_lock()})ag.configure=i({1},true)local af=j("plugs-switch-tuya-options",{d.switch(),d.tuya_magic_packet(),d.tuya_power_outage_memory(),d.indicator_mode(),d.child_lock(),d.countdown_timer()})af.configure=i({1},true)local Q=j("plugs-zemismart-zmo606-20a",{d.switch(),d.tuya_magic_packet(),d.indicator_mode(),d.child_lock(),d.countdown_timer()})Q.configure=i({1},true)
local function aw(c)
if type(c)=="table"and type(c.is_alarm1_set)=="function"and type(c.is_alarm2_set)=="function"then
return{water=c:is_alarm1_set(),tank=c:is_alarm2_set()and"full"or"normal"}end
if type(c)=="table"and c.value~=nil then
c=c.value
end
if type(c)~="number"then
return nil
end
return{water=c%2==1,tank=math.floor(c/2)%2==1 and"full"or"normal"}
end
local function ar(aV)
local aZ=aV and aV.body and aV.body.zcl_body or nil
local K=aZ and(aZ.zone_status or aZ.zonestatus)or nil
if K==nil then
return nil
end
return{raw_value=type(K)=="table"and K.value or K,typed_value=K}
end
local e={}for m=1,5 do
e[#e+1]=d.switch{endpoint=m,component=m==1 and"main"or("switch"..tostring(m))}end
for m=1,3 do
e[#e+1]=d.cluster_attribute(d.CLUSTER_ON_OFF,61443,{name="bacchus_pump_duration",endpoint=m,component=m==1 and"main"or("switch"..tostring(m)),emit=u.bacchusPumpDuration(),data_type=g.Uint16,write_type=g.Uint16,numeric_range={minimum=0,maximum=600,step=1},read_on_configure=true})end
e[#e+1]=d.cluster_attribute(d.CLUSTER_ON_OFF,61445,{name="bacchus_beeper_on_leak",endpoint=1,component="main",emit=u.bacchusBeeperOnLeak(),
from_device=function(c)return c and"on"or"off"end,
to_device=function(c)return c=="on"end,
data_type=g.Boolean,write_type=g.Boolean,read_on_configure=true})local al,aa=u.water(),u.bacchusTankFull()e[#e+1]=d.ias_zone{name="bacchus_tank_full",endpoint=6,component="tank",
emit=function(f,c)
return al(f,c.water)
end,
handler=function(f,c)
local aE=aa(f,c.tank)if aE~=nil then
f:emit_component_event({id="tank"},aE)end
end,
from_device=aw,prefer_typed_value=true,ias_configure_method=aD.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=ar}local L=j("plugs-bacchus-water-station",e)
L.configure=function(B,f)
i({1,2,3,4,5},true,true)(B,f)f:send(y.build_bind_request(f,d.CLUSTER_IAS_ZONE,B.environment_info.hub_zigbee_eui,6))
end
local aj=j("plugs-switch-2",{d.switch{endpoint=1,component="main"},d.switch{endpoint=7,component="switch2"},d.tuya_magic_packet()})aj.configure=i{1,7}local aL,o,l=j("plugs-switch-power-energy-voltage",G(false)),j("plugs-switch-power-energy-voltage-current",G(true)),j("plugs-switch-power-energy-voltage-current",{d.switch(),d.power(),d.energy{scale=100},d.voltage(),d.current(),d.tuya_magic_packet()})
l.configure=function(B,f)
for _,M in ipairs{d.CLUSTER_ON_OFF,2820,1794}do
f:send(y.build_bind_request(f,M,B.environment_info.hub_zigbee_eui,1))end
end
local v=j("plugs-switch-power-voltage-current",{d.switch(),d.power(),d.voltage(),d.current()})
v.configure=function(B,f)
for _,M in ipairs{d.CLUSTER_ON_OFF,2820}do
f:send(y.build_bind_request(f,M,B.environment_info.hub_zigbee_eui,1))end
end
local av,ae,aC=j("switch-power-energy",{d.switch(),d.power(),d.energy()}),j("switches-switch-1-power-energy-voltage-current",h.metering_clusters{endpoint=2,switch_component="main",include_current=true}),R("plugs-wp30-power-strip",{1,2,3},{tuya_magic=true,power_outage_memory=true,bind_on_off=true,configure_on_off_reporting=true})
local function ay(aP)
return function(c)
if type(c)=="table"then c=c.value end
return aP[c]
end
end
local function aB(aP)
return function(c)
return aP[c]
end
end
local function k(bh,m,ai,M,aI,bd,aQ,aX)
return d.cluster_attribute(M,aI,{name=bh,endpoint=m,component=ai,emit=bd,from_device=ay(aQ),to_device=aB(aX),data_type=g.Enum8,write_type=g.Enum8,read_on_configure=true})
end
local function U(an,at)
local F=j(an,{d.switch(),d.power(),d.energy{scale=100},d.voltage(),d.current(),d.tuya_magic_packet(),k("ts011f_plug1_power_outage_memory",1,"main",d.CLUSTER_ON_OFF,32770,u.ts011fPlug1PowerOutageMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2}),k("ts011f_plug1_indicator_mode",1,"main",d.CLUSTER_ON_OFF,32769,u.ts011fPlug1IndicatorMode(),{[0]="off",[1]="off_on",[2]="on_off",[3]="on"},{off=0,off_on=1,on_off=2,on=3}),d.cluster_attribute(d.CLUSTER_ON_OFF,32768,{name="ts011f_plug1_child_lock",endpoint=1,component="main",emit=u.ts011fPlug1ChildLock(),data_type=g.Boolean,write_type=g.Boolean,
from_device=function(c)return c and"on"or"off"end,
to_device=function(c)return c=="on"end,read_on_configure=true
}),d.countdown_timer{name="ts011f_plug1_countdown",endpoint=1,component="main",emit=u.ts011fPlug1Countdown()}})if at then
h.append_clusters(F.zcl_clusters,k("ts011f_plug1_switch_type_button",1,"main",57345,53296,u.ts011fPlug1SwitchTypeButton(),{[0]="release",[1]="press"},{release=0,press=1}))end
F.configure=l.configure
return F
end
local aO,ak,O=U("plugs-switch-power-energy-voltage-current-ts011f-plug1",true),U("plugs-switch-power-energy-voltage-current-ts011f-plug1-no-button",false),k("nous_a6z_button_type",1,"main",57345,53296,u.nousA6zButtonType(),{[0]="release",[1]="press"},{release=0,press=1})
O.sender=function(f,n,c,T)
local aR=n.to_device(c)if aR==nil then return false end
local aT=aJ.write_attribute(f,g.ClusterId(57345),g.AttributeId(53296),g.Enum8(aR))aT.body.zcl_header.frame_ctrl:set_disable_default_response()f:send(aT:to_endpoint(T.endpoint or 1))return true
end
local ap=j("plugs-nous-a6z",{d.switch{endpoint=1,configure_reporting=false},d.power{endpoint=1,read_only=true,poll_interval=false,minimum_interval=5,maximum_interval=3600,reportable_change=10},d.energy{endpoint=1,read_only=true,poll_interval=false,scale=100,ignore_reported_scaler=true,minimum_interval=5,maximum_interval=3600,reportable_change=257},d.voltage{endpoint=1,read_only=true,poll_interval=false,minimum_interval=5,maximum_interval=3600,reportable_change=5},d.current{endpoint=1,read_only=true,poll_interval=false,ignore_reported_scaler=true,minimum_interval=5,maximum_interval=3600,reportable_change=50},d.tuya_magic_packet(),k("nous_a6z_power_memory",1,"main",d.CLUSTER_ON_OFF,32770,u.nousA6zPowerMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2}),k("nous_a6z_indicator",1,"main",d.CLUSTER_ON_OFF,32769,u.nousA6zIndicator(),{[0]="off",[1]="off_on",[2]="on_off",[3]="on"},{off=0,off_on=1,on_off=2,on=3}),d.cluster_attribute(d.CLUSTER_ON_OFF,32768,{name="nous_a6z_child_lock",endpoint=1,emit=u.nousA6zChildLock(),data_type=g.Boolean,write_type=g.Boolean,read_on_configure=true,
from_device=function(c)return c and"on"or"off"end,
to_device=function(c)return c=="on"end
}),d.countdown_timer{name="nous_a6z_countdown",endpoint=1,emit=u.nousA6zCountdown(),
from_device=function(c,_,T)
local rx=T.zb_rx
for _,p in ipairs(rx and rx.body.zcl_body.attr_records or{})do
if p.attr_id.value==16386 and(not p.status or p.status.value==0)and p.data_type and p.data_type.value==33 and p.data then return nil end
end
return c
end,
to_device=function(c)
if type(c)~="number"or c%1~=0 or c<0 or c>43200 then return nil end
return string.pack("<BI2I2",0,c,c)
end},
d.cluster_attribute(d.CLUSTER_ON_OFF,16386,{name="nous_a6z_off_wait_time",endpoint=1,read_only=true,data_type=g.Uint16,read_on_configure=true,emit=u.nousA6zCountdown()}),O,d.cluster_attribute(3,0,{name="nous_a6z_identify",endpoint=1,write_only=true,tx_command_id=0,
to_device=function(c)
if type(c)~="number"or c%1~=0 or c<1 or c>30 then return nil end
return string.pack("<I2",c)
end
})})for _,n in ipairs(ap.zcl_clusters)do n.suppress_optimistic_state=true end
ap.configure=l.configure
ap.capability_commands={{capability_id="concertmirror08464.nousA6zCountdown",command_name="setCountdown",mapping_name="nous_a6z_countdown",argument_name="countdown"},{capability_id="concertmirror08464.nousA6zIdentify",command_name="identify",mapping_name="nous_a6z_identify",value=3},{capability_id="concertmirror08464.nousA6zIdentify",command_name="setIdentifyTime",mapping_name="nous_a6z_identify",argument_name="identifyTime"}}
local function ao(f,_,c,T)
if c~="identify"then
return false
end
return d.send_raw_cluster_command(f,3,0,string.char(3,0),T.endpoint or 1)
end
local z=R("plugs-nous-a11z",{1,2,3})h.append_clusters(z.zcl_clusters,d.tuya_magic_packet())for aG,m in ipairs{1,2,3}do
local ai=aG==1 and"main"or("switch"..tostring(aG))h.append_clusters(z.zcl_clusters,k("nous_a11z_power_on_behavior",m,ai,57345,53264,u.nousA11zPowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2}),d.countdown_timer{name="nous_a11z_countdown",endpoint=m,component=ai,emit=u.nousA11zCountdown()})end
h.append_clusters(z.zcl_clusters,k("nous_a11z_indicator_mode",1,"main",d.CLUSTER_ON_OFF,32769,u.nousA11zIndicatorMode(),{[0]="off",[1]="off_on",[2]="on_off",[3]="on"},{off=0,off_on=1,on_off=2,on=3}),d.cluster_attribute(d.CLUSTER_ON_OFF,32768,{name="nous_a11z_child_lock",endpoint=1,component="main",emit=u.nousA11zChildLock(),
from_device=function(c)return c and"on"or"off"end,
to_device=function(c)return c=="on"end,
data_type=g.Boolean,write_type=g.Boolean,read_on_configure=true}),k("nous_a11z_switch_type",1,"main",57345,53296,u.nousA11zSwitchType(),{[0]="release",[1]="press"},{release=0,press=1}),d.cluster_attribute(3,nil,{name="nous_a11z_identify",endpoint=1,component="main",write_only=true,enum_values={"identify"},sender=ao}))a(s,b.create_fingerprints("TS011F",{"_TZ3000_oiymh3qu"}))a(s,b.create_fingerprints("TS0101",{"_TZ3000_pnzfdr9y","_TYZB01_ijihzffk"}))a(A,b.create_fingerprints("TS0101",{"_TZ3210_eymunffl","_TZ3210_tfxwxklq","_TZ3210_2dfy6tol"}))a(aj,b.create_fingerprints("TS0108",{"_TYZB01_7yidyqxd"}))a(ag,b.create_fingerprints("TS011F",{"_TZ3000_wxtp7c5y","_TYZB01_mtunwanm"}))a(af,b.create_fingerprints("TS011F",{"_TZ3000_hyfvrar3","_TZ3000_v1pdxuqq","_TZ3000_8a833yls","_TZ3000_bfn1w0mm","_TZ3000_nzkqcvvs","_TZ3000_rtcrrvia","_TZ3000_ysiog9xi","_TZ3000_o1jzcxou","_TZ3000_bd5rxyna","_TZ3210_nhqka112","_TZ3000_uyrhiafs"}))a(s,b.create_fingerprints("TS011F",{"_TZ3000_8fdayfch","_TZ3000_1hwjutgo","_TZ3000_lnggrqqi","_TZ3000_tvuarksa"}))a(Z,b.create_fingerprints("TS011F",{"_TZ3000_00mk2xzy","_TZ3000_upjrsxh1","_TZ3000_plyvnuf5","_TZ3000_wamqdr3f"}))a(Q,b.create_fingerprints("TS011F",{"_TZ3000_b1q8kwmh"}))a(L,{b.create_fingerprint("Bacchus","Water_Station"),b.create_fingerprint("Bacchus","Water_Station.Modkam")})a(l,b.create_fingerprints("TS011F",{"_TZ3000_ko6v90pg","_TZ3008_1a8m8wd6","_TZ3008_reatplte","_TZ3210_2putqrmw","_TZ3210_2uollq9d","_TZ3210_4ux0ondb","_TZ3210_zifx0xoj","_TZ3000_4ux0ondb","_TZ3000_b28wrpvx","_TZ3000_2uollq9d","_TZ3000_cehuw1lw","_TZ3000_9ni6xxld","_TZ3210_5ct6e7ye","_TZ3000_2putqrmw","_TZ3000_ksw8qtmt","_TZ3000_yujkchbz","_TZ3000_ss98ec5d","_TZ3000_y4ona9me","_TZ3000_266azbg3","_TZ3000_3ias4w4o","_TZ3210_ddigca5n","_TZ3210_rwmitwj4","_TZ3000_gjnozsaz","_TZ3210_jlf1nepw","_TZ3000_cjrngdr3","_TZ3210_cjrngdr3","_TZ3000_amdymr7l","_TZ3000_zloso4jk"}))a(aO,b.create_fingerprints("TS011F",{"_TZ3008_tary5dvv","_TZ3210_iooniers","_TZ3008_iooniers","_TZ3008_xvfd3nkp","_TZ3008_qziabvzj","_TZ3210_w0qqde0g","_TZ3000_npg02xft"}))a(ak,b.create_fingerprints("TS011F",{"_TZ3000_w0qqde0g"}))a(l,{{manufacturer="AOYAN  ",model="TS011F"}})a(aq.adapt(aL,false,"plugs-lumi-metering"),{b.create_fingerprint("LUMI","lumi.ctrl_86plug"),b.create_fingerprint("LUMI","lumi.ctrl_86plug.aq1"),b.create_fingerprint("LUMI","lumi.plug"),b.create_fingerprint("LUMI","lumi.plug.aq1"),b.create_fingerprint("LUMI","lumi.plug.mitw01")})a(aq.adapt(o,true,"plugs-lumi-metering-current"),{b.create_fingerprint("LUMI","lumi.plug.aeu001"),b.create_fingerprint("LUMI","lumi.plug.macn01"),b.create_fingerprint("LUMI","lumi.plug.maus01"),b.create_fingerprint("LUMI","lumi.plug.mmeu01"),b.create_fingerprint("LUMI","lumi.plug.sacn02")})a(ae,{b.create_fingerprint("frient A/S","SMRZB-153")})a(av,{b.create_fingerprint("Schneider Electric","SMARTPLUG/1")})a(l,b.create_fingerprints("TS011F",{"_TZ3000_3uimvkn6","_TZ3000_j1v25l17","_TZ3000_ynmowqk2","_TZ3000_0yxeawjt"}))a(v,{b.create_fingerprint("AduroSmart ERIA","ONOFF_METER_RELAY"),b.create_fingerprint("HEIMAN","SmartPlug-N")})a(A,{b.create_fingerprint("Third Reality, Inc","3RSP019BZ")})a(o,{b.create_fingerprint("Third Reality, Inc","3RSP02028BZ"),b.create_fingerprint("Third Reality, Inc","3RSPE01044BZ")})a(o,{b.create_fingerprint("Heiman","SmartPlug"),b.create_fingerprint("HEIMAN","SmartPlug"),b.create_fingerprint("HEIMAN","SmartPlug-EF-3.0")})a(A,t("LEDVANCE",{"Outdoor Plug","PLUG COMPACT EU T","PLUG OUTDOOR EU T","Plug Value"}))a(o,t("LEDVANCE",{"PLUG COMPACT OUTDOOR EU EM T","PLUG COMPACT EU EM T"}))a(A,t("OSRAM",{"Plug 01","Plug Z3"}))a(aC,b.create_fingerprints("TS011F",{"_TZ3000_c7nc9w3c","_TZ3210_c7nc9w3c"}))a(z,b.create_fingerprints("TS011F",{"_TZ3210_6cmeijtd"}))
local function N()
local r,C=require"contracts.helpers.family",require"contracts.helpers.zcl"local aH,aM=r.definition_registry()local au,S={profile="plugs-switch-power-energy-voltage",zcl_clusters=C.metering_clusters{include_switch=true,include_current=false}},{profile="plugs-switch-power-energy-voltage",zcl_clusters=C.metering_clusters{include_switch=true}}for _,n in ipairs(S.zcl_clusters)do
if n.name=="power"or n.name=="voltage"then
n.cluster_id=64529
n.attribute_id=n.name=="power"and 28678 or 28677
n.endpoint=1
n.data_type=g.Uint32
n.scale=1000
n.read_only=true
n.ignore_reported_scaler=true
if n.name=="power"then
n.from_device=function(c,f)
return f:get_latest_state("main","switch","switch")=="on"and c or 0
end
end
end
end
aM(S,{r.create_fingerprint("SONOFF","S60ZBTPG")})aM(au,{r.create_fingerprint("Innr","SP 242"),r.create_fingerprint("Innr","SP 244")})return aH
end
for _,aN in ipairs(N())do
x[#x+1]=aN
end
local P=j("plugs-switch-power-energy-voltage-current",{d.switch(),d.power{configure_reporting=false},d.energy{scale=100},d.voltage{configure_reporting=false},d.current{configure_reporting=false},d.tuya_magic_packet()})a(P,{b.create_fingerprint("_TZ3000_okaz9tjs","TS011F")})local E=j("plugs-switch-power-energy-voltage-current",{d.switch(),d.power{configure_reporting=false},d.energy{scale=100},d.voltage(),d.current(),d.tuya_magic_packet()})a(E,b.create_fingerprints("TS011F",{"_TZ3000_ww6drja5","Zbeacon","_TZ3000_cicwjqth"}))local J=u.hg06620Countdown()
local function H(_,_,T)
local ab=T.zb_rx
if ab.__hg06620_countdown~=nil then
return ab.__hg06620_countdown
end
local aS,Y
for _,p in ipairs(ab.body.zcl_body.attr_records)do
local c=p.data and p.data.value
if(p.status==nil or p.status.value==0)and
type(c)=="number"and c>=0 and c<=65535 and c%1==0 then
if p.attr_id.value==16385 then
aS=c
elseif p.attr_id.value==16386 then
Y=c
end
end
end
local aW={value=Y~=nil and Y or aS}ab.__hg06620_countdown=aW
return aW
end
local function X(f,ab)
if ab.value==nil or ab.emitted then
return nil
end
ab.emitted=true
return J(f,ab.value)
end
local function W(c)
if type(c)~="number"or c<0 or c>43200 or c%1~=0 then
return nil
end
return{0,c,c}
end
local function am(f,_,c)
if type(c)~="boolean"then
return false
end
local bc=c and ah.server.commands.On or ah.server.commands.Off
f:send(bc(f):to_endpoint(1))local aE=J(f,0)if aE~=nil then
f:emit_event_for_endpoint(1,aE)end
return true
end
local I=j("plugs-lidl-hg06620",{d.switch{endpoint=1,component="main",minimum_interval=0,maximum_interval=3600,reporting_defaults={key="zr00060000auto",minimum_interval=0,maximum_interval=3600},sender=am},d.tuya_magic_packet(),d.cluster_attribute(d.CLUSTER_ON_OFF,16385,{name="hg06620_countdown",endpoint=1,component="main",data_type=g.Uint16,from_device=H,emit=X,tx_command_id=66,to_device=W,suppress_optimistic_state=true,read_on_configure=false,read_on_refresh=true}),d.cluster_attribute(d.CLUSTER_ON_OFF,16386,{name="hg06620_countdown_offwait_rx",endpoint=1,component="main",data_type=g.Uint16,from_device=H,emit=X,read_only=true,read_on_configure=false,read_on_refresh=false})})
I.configure=function(B,f)
i{1}(B,f)d.configure_reporting(f,{cluster=ah.ID,attribute=ah.attributes.OnOff.ID,data_type=ah.attributes.OnOff.base_type,minimum_interval=0,maximum_interval=3600},1,{auto_endpoint=true})
end
I.time_start="off"a(I,b.create_fingerprints("TS0101",{"_TZ3000_br3laukf"}))a(ap,b.create_fingerprints("TS011F",{"_TZ3008_avdpejns"}))
local function w(c,f)
if not f:get_field"__somfy_plug_duplicate"then return c end
end
local q={profile="plugs-somfy-metering",magic_packet=false,initial_custom_state_query=false,
component_to_endpoint=function()return 12 end,
endpoint_to_component=function()return"main"end,
parent_refresh=function(f)d.read_attribute(f,6,0,12)end,
zcl_clusters={d.switch{endpoint=12,component="main",read_on_configure=false,suppress_optimistic_state=true,configure_reporting=false,reporting_defaults={minimum_interval=1,maximum_interval=3600}},d.cluster_attribute(1794,1024,{name="power",endpoint=12,component="main",read_only=true,data_type=g.Int24,emit=u.power(),metering_kind="demand",read_on_configure=false,from_device=w,reporting_defaults={minimum_interval=5,maximum_interval=3600,reportable_change=1}}),d.cluster_attribute(1794,0,{name="energy",endpoint=12,component="main",read_only=true,data_type=g.Uint48,emit=u.energy(),metering_kind="summation",read_on_configure=false,from_device=w,reporting_defaults={minimum_interval=5,maximum_interval=3600,reportable_change=257}}),d.cluster_attribute(1794,1,{name="produced_energy",endpoint=12,component="export",read_only=true,data_type=g.Uint48,emit=u.energy(),metering_kind="summation",read_on_configure=false,from_device=w,reporting_defaults={minimum_interval=5,maximum_interval=3600,reportable_change=257}})}}
q.configure=function(B,f)
for _,bb in ipairs{0,3,6,1794}do
d.bind_cluster(f,bb,B.environment_info.hub_zigbee_eui,12)end
for _,n in ipairs(q.zcl_clusters)do
local aU=d.mapping_meta(n)local aA=aU.reporting_defaults
d.configure_reporting(f,{cluster=aU.cluster_id,attribute=aU.attribute_id,data_type=aU.data_type,minimum_interval=aA.minimum_interval,maximum_interval=aA.maximum_interval,reportable_change=aA.reportable_change},12,{defer_on_override=true})end
end
q.zigbee_message_handler=function(f,rx)
local ax=rx.body.zcl_header
f:set_field("__somfy_plug_duplicate",false,{persist=false})if rx.address_header.src_endpoint.value~=12 or rx.address_header.cluster.value~=1794
or ax.frame_ctrl:is_cluster_specific_set()or ax.frame_ctrl:is_mfg_specific_set()or(ax.cmd.value~=1 and ax.cmd.value~=10)then return end
f:set_field("__somfy_plug_duplicate",h.duplicate_transaction(f,12,ax.seqno.value,"__somfy_plug_transactions"),{persist=false})for _,p in ipairs(rx.body.zcl_body.attr_records or{})do
local id=p.attr_id.value
if(id==769 or id==770)and p.data and(not p.status or p.status.value==0)then
d.handle_internal_attribute(f,1794,id,p.data,{endpoint=12,zcl_clusters=q.zcl_clusters})end
end
end
a(q,{b.create_fingerprint("SOMFY","1822647")})a(o,{b.create_fingerprint("LUMI","lumi.plug.maeu01")})d.attach_reporting_capabilities(x,{{1,"rpt-zvs"},{2,"rpt-zvs"},{3,"rpt-zvs"},{4,"rpt-zef",{zr000600001="Switch",zr000600007="SwitchTwo"}},{5,"rpt-tpg"},{6,"rpt-tct"},{7,"rpt-zvs"},{8,"rpt-tqr"},{9,"rpt-tcp"},{10,"rpt-wzp",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree",zr000600004="SwitchFour",zr000600005="SwitchFive"}},{11,"rpt-tcb"},{12,"rpt-txn"},{13,"rpt-trp"},{14,"rpt-tcb"},{15,"rpt-lsuxk"},{16,"rpt-tpp"},{17,"rpt-sho"},{18,"rpt-sbv"},{19,"rpt-tcb"},{20,"rpt-ogk"},{21,"rpt-zvs"},{22,"rpt-tcb"},{23,"rpt-tcb"},{24,"rpt-zvs"},{25,"rpt-tcb"},{26,"rpt-zvs"},{27,"rpt-txa",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree"}},{28,"rpt-ttq",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree"}},{29,"rpt-lsuxk"},{30,"rpt-lsu"},{31,"rpt-tpp"},{32,"rpt-tzo"},{33,"rpt-toma"},{34,"rpt-txe"},{35,"rpt-zay"},{36,"rpt-tcb"}})return{id="zcl.plugs",registrations=x}
