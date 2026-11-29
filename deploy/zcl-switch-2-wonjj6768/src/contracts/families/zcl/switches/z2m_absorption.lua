local i,h,c,A,W,n,aL=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.zcl",require"st.zigbee.device_management",require"st.zigbee.data_types",require"st.zigbee.cluster_base"local S,a=c.definition_registry()
local function d(aC)
return function(aM,g)
for endpoint=1,aC do
g:send(W.build_bind_request(g,i.CLUSTER_ON_OFF,aM.environment_info.hub_zigbee_eui,endpoint))end
end
end
local function v(au,bg)
if bg==1 then
return{profile=au,zcl_clusters={A.switch_cluster()}}end
return{profile=au,zcl_clusters=i.multi_switch(bg)}
end
local k=A.append_clusters
local function C(e,bo)
e.metering_kind=nil
e.scale=bo
return e
end
local function b(bp,aY,aK,aB,aV,bc,m)
m=m or{}return i.cluster_attribute(aY,aK,{name=bp,endpoint=m.endpoint,component=m.component,emit=aB,
from_device=function(j)return aV[type(j)=="table"and j.value or j]end,
to_device=function(j)return bc[j]end,
data_type=m.data_type or n.Enum8,write_type=m.write_type or m.data_type or n.Enum8,mfg_code=m.mfg_code,prefer_plain_attribute_write=m.prefer_plain_attribute_write==true,read_on_configure=m.read_on_configure~=false})
end
local function ar(g,aF,aZ,bj)
return g:get_latest_state("main",aF,aZ)or bj
end
local aJ,Y,t={[1]={enabled_capability="concertmirror08464.nfzb03InchingControlOne",enabled_attribute="inchingControlOne",time_capability="concertmirror08464.nfzb03InchingTimeOne",time_attribute="inchingTimeOne"},[2]={enabled_capability="concertmirror08464.nfzb03InchingControlTwo",enabled_attribute="inchingControlTwo",time_capability="concertmirror08464.nfzb03InchingTimeTwo",time_attribute="inchingTimeTwo"},[3]={enabled_capability="concertmirror08464.nfzb03InchingControlThree",enabled_attribute="inchingControlThree",time_capability="concertmirror08464.nfzb03InchingTimeThree",time_attribute="inchingTimeThree"}},{[1]={enabled_capability="concertmirror08464.nfzbTwoInchingEnabledOne",enabled_attribute="nfzbTwoInchingEnabledOne",time_capability="concertmirror08464.nfzbTwoInchingTimeOne",time_attribute="nfzbTwoInchingTimeOne"},[2]={enabled_capability="concertmirror08464.nfzbTwoInchingEnabledTwo",enabled_attribute="nfzbTwoInchingEnabledTwo",time_capability="concertmirror08464.nfzbTwoInchingTimeTwo",time_attribute="nfzbTwoInchingTimeTwo"}},"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function N(r)
local B={}for l=1,#r,3 do
local u,p,G=r[l],r[l+1],r[l+2]local av,as,aw,ap=math.floor(u/4),((u%4)*16)+math.floor((p or 0)/16),(((p or 0)%16)*4)+math.floor((G or 0)/64),(G or 0)%64
B[#B+1]=t:sub(av+1,av+1)B[#B+1]=t:sub(as+1,as+1)B[#B+1]=p and t:sub(aw+1,aw+1)or"="B[#B+1]=G and t:sub(ap+1,ap+1)or"="end
return table.concat(B)
end
local function ak(P,L,O,ac)
if ac then return N{P,L,O}end
local y={}for _,ab in ipairs{P,L,O}do
if ab<128 then
y[#y+1]=ab
else
y[#y+1]=192+math.floor(ab/64)y[#y+1]=128+(ab%64)end
end
return N(y)
end
local function I(ba)
local l=t:find(ba,1,true)return l and(l-1)or nil
end
local function am(at)
if type(at)~="string"or #at~=4 then return nil end
local u,p,al,af=I(at:sub(1,1)),I(at:sub(2,2)),at:sub(3,3),at:sub(4,4)local G,bb=al=="="and 0 or I(al),af=="="and 0 or I(af)if u==nil or p==nil or G==nil or bb==nil then return nil end
local r={(u*4)+math.floor(p/16)}if al~="="then
r[#r+1]=((p%16)*16)+math.floor(G/4)end
if af~="="then
r[#r+1]=((G%4)*64)+bb
end
return r
end
local function ad(r)
local f,l={},1
while l<=#r do
local u=r[l]if u<128 then
f[#f+1]=u
l=l+1
elseif u>=194 and u<=223 then
local p=r[l+1]if p~=nil and p>=128 and p<=191 then
f[#f+1]=((u-192)*64)+(p-128)l=l+2
else
f[#f+1]=65533
l=l+1
end
elseif u>=224 and u<=239 then
local p,G=r[l+1],r[l+2]local aT=p~=nil and p>=128 and p<=191 and
not(u==224 and p<160)and not(u==237 and p>159)if aT and G~=nil and G>=128 and G<=191 then
f[#f+1]=((u-224)*4096)+
((p-128)*64)+(G-128)l=l+3
else
f[#f+1]=65533
l=l+1
end
else
f[#f+1]=65533
l=l+1
end
end
return f
end
local function ag(j,ac)
if type(j)~="string"or(#j%4)~=0 then
return nil
end
local ah={}for l=1,#j,4 do
local r=am(j:sub(l,l+3))if r==nil then return nil end
local f=ac and r or ad(r)if ac and #f~=3 then return nil end
local P=f[1]if P==nil then return nil end
local q,Z=1,P

while Z>=2 do
q=q+1
Z=math.floor(Z/2)end
ah[q]={enabled=P%2==1 and"enabled"or"disabled",time=f[3]==nil and(math.huge-math.huge)or
((f[2]or 0)*256)+f[3]}end
return ah
end
local function aa(j,br,bd,e)
local ah=ag(j,e.inching_raw_bytes)local q=ah and ah[e.inching_channel]or nil
if q==nil then return nil end
if e.inching_kind=="enabled"and e.inching_enabled_values~=nil then
return q.enabled=="enabled"and e.inching_enabled_values.enabled or
e.inching_enabled_values.disabled
end
return q[e.inching_kind]
end
local function an(g,e,j)
local q=e.inching_channel
local aj,aA=e.inching_contract or aJ[q],e.inching_enabled_values and e.inching_enabled_values.disabled or"disabled"local aW,X=ar(g,aj.enabled_capability,aj.enabled_attribute,aA),tonumber(ar(g,aj.time_capability,aj.time_attribute,1))or 1
if e.inching_kind=="enabled"then aW=j end
if e.inching_kind=="time"then X=tonumber(j)or X end
X=math.max(1,math.min(65535,math.floor(X+0.5)))local aG=e.inching_enabled_values and e.inching_enabled_values.enabled or"enabled"local P=aW==aG and 1 or 0
if q>1 then P=P+(2 ^(q-1))end
local L,O=math.floor(X/256),X%256
return i.send_raw_cluster_command(g,57344,251,ak(P,L,O,e.inching_raw_bytes),1)
end
local function K(q,bk,aB,m)
m=m or{}local bn={enabled=(m.name_prefix or"nfzb03").."_inching_enabled_"..({"one","two","three"})[q],time=(m.name_prefix or"nfzb03").."_inching_time_"..({"one","two","three"})[q]}local e=i.cluster_attribute(57344,53251,{name=bn[bk],emit=aB,from_device=aa,data_type=n.CharString,read_on_configure=false,sender=an})e.inching_channel=q
e.inching_kind=bk
e.inching_contract=m.contracts and m.contracts[q]or nil
e.inching_enabled_values=m.enabled_values
e.inching_raw_bytes=m.raw_bytes
return e
end
local H=v("switches-switch-2-ay301z-two",2)k(H.zcl_clusters,i.tuya_magic_packet(),i.switch_type{name="ay301z_two_switch_type",endpoint=1,component="main",emit=h.ay301zTwoSwitchType()},i.countdown_timer{name="ay301z_two_countdown_one",endpoint=1,component="main",emit=h.ay301zTwoCountdownOne"s"},i.countdown_timer{name="ay301z_two_countdown_two",endpoint=2,component="switch2",emit=h.ay301zTwoCountdownTwo"s"})H.configure=d(2)local x=v("switches-switch-1-mli-tint",1)k(x.zcl_clusters,i.cluster_attribute(i.CLUSTER_ON_OFF,16387,{name="mli_tint_power_on_behavior",emit=h.mliTintPowerOnBehavior(),
from_device=function(j)
return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[j]
end,
to_device=function(j)
return({off=0,on=1,toggle=2,previous=255})[j]
end,
data_type=n.Enum8,write_type=n.Enum8,read_on_configure=true}))x.configure=d(1)local J=v("switches-switch-3-ssw03g",3)k(J.zcl_clusters,i.tuya_magic_packet(),b("ssw03g_power_on_behavior",i.CLUSTER_ON_OFF,32770,h.sswThreePowerOnBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2}),b("ssw03g_backlight_mode",i.CLUSTER_ON_OFF,32769,h.sswThreeBacklightMode(),{[0]="low",[1]="medium",[2]="high"},{low=0,medium=1,high=2}))J.configure=d(3)local aI,aD=v("switches-switch-2-nfzb2",2),{[1]={countdown=h.nfzbTwoCountdownOne(),enabled=h.nfzbTwoInchingEnabledOne(),time=h.nfzbTwoInchingTimeOne()},[2]={countdown=h.nfzbTwoCountdownTwo(),enabled=h.nfzbTwoInchingEnabledTwo(),time=h.nfzbTwoInchingTimeTwo()}}k(aI.zcl_clusters,i.tuya_magic_packet(),b("nfzb2_power_outage_memory",i.CLUSTER_ON_OFF,32770,h.nfzbTwoPowerOutageMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2}),b("nfzb2_indicator_mode",i.CLUSTER_ON_OFF,32769,h.nfzbTwoIndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3}),b("nfzb2_backlight_mode",i.CLUSTER_ON_OFF,20480,h.nfzbTwoBacklightMode(),{[0]="OFF",[1]="ON"},{OFF=0,ON=1},{data_type=n.Enum8,write_type=n.Enum8}))for endpoint=1,2 do
local bq=({"One","Two"})[endpoint]local suffix,ax=bq:lower(),aD[endpoint]k(aI.zcl_clusters,i.countdown_timer{name="nfzb2_countdown_"..suffix,endpoint=endpoint,component=endpoint==1 and"main"or"switch2",emit=ax.countdown},K(endpoint,"enabled",ax.enabled,{name_prefix="nfzb2",contracts=Y,raw_bytes=true,enabled_values={enabled="ENABLE",disabled="DISABLE"}}),K(endpoint,"time",ax.time,{name_prefix="nfzb2",contracts=Y,raw_bytes=true,enabled_values={enabled="ENABLE",disabled="DISABLE"}}))end
aI.configure=d(2)local R,Q=i.switch{endpoint=1,minimum_interval=0,maximum_interval=65535,reportable_change=1},i.switch{endpoint=1,minimum_interval=0,maximum_interval=65535,reportable_change=1}
Q.sender=function(g,_,j,w)
local endpoint=w.endpoint or 1
local bm=i.send_named_command(g,{R},"switch",j,{component_id=w.component_id,endpoint=endpoint})if bm then
i.read_attribute(g,i.CLUSTER_ON_OFF,32768,endpoint)end
return bm
end
local aU={profile="switches-candeo-ssfs",zcl_clusters={Q,C(i.power{endpoint=1,minimum_interval=5,maximum_interval=300,reportable_change=10},1),C(i.voltage{endpoint=1,minimum_interval=5,maximum_interval=600,reportable_change=5},1),C(i.current{endpoint=1,minimum_interval=5,maximum_interval=900,reportable_change=10},1000),C(i.energy{endpoint=1,minimum_interval=5,maximum_interval=1800,reportable_change=50},100),i.power_on_behavior{name="candeo_ssfs_power_on_behavior",endpoint=1,emit=h.candeoSsfsPowerBehavior(),read_on_configure=true},i.child_lock{name="candeo_ssfs_child_lock",endpoint=1,emit=h.candeoSsfsChildLock(),
from_device=function(j)
return(j==true or j==1)and"LOCK"or"UNLOCK"
end,
to_device=function(j)
return j=="LOCK"
end,
read_on_configure=true}}}local V=v("switches-moes-zsus1-ln",1)k(V.zcl_clusters,i.tuya_magic_packet(),b("moes_zsus1_power_on_behavior",57345,53264,h.moesZsus1PowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2}),b("moes_zsus1_switch_type",57345,53296,h.moesZsus1SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2}),b("moes_zsus1_backlight_mode",i.CLUSTER_ON_OFF,20480,h.moesZsus1BacklightMode(),{[0]="off",[1]="on"},{off=0,on=1},{data_type=n.Enum8,write_type=n.Enum8,prefer_plain_attribute_write=true}))V.configure=d(1)a(J,c.create_fingerprints("TS0013",{"_TZ3000_khtlvdfc"}))a(aI,c.create_fingerprints("TS0002",{"_TZ3210_5ksufhqi"}))a(H,{c.create_fingerprint("AOYAN","AY301Z-2CH")})a(x,{c.create_fingerprint("MLI","tint Smart Switch"),c.create_fingerprint("MLI\0","switch01\0")})a(aU,{c.create_fingerprint("Candeo","C-ZB-SSFS")})a(V,{c.create_fingerprint("_TZ3000_bzzgvet0","TS0001")})local z=v("switches-zemismart-kes606",1)z.zcl_clusters[1].maximum_interval=65000
k(z.zcl_clusters,i.tuya_magic_packet{read_on_configure=false},b("kes606_power_on_behavior",57345,53264,h.kes606PowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2},{read_on_configure=false}),b("kes606_indicator_mode",i.CLUSTER_ON_OFF,32769,h.kes606IndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3},{read_on_configure=false}))z.configure=d(1)a(z,{c.create_fingerprint("_TZ3000_w5s3mbyn","TS0001")})local aN={profile="switches-ekaza-ts0003",zcl_clusters={i.switch{endpoint=1,component="main",configure_reporting=false,read_on_configure=false},i.switch{endpoint=2,component="switch2",configure_reporting=false,read_on_configure=false},i.switch{endpoint=3,component="switch3",configure_reporting=false,read_on_configure=false},i.tuya_magic_packet{read_on_configure=false},b("eka_ts0003_switch_type",57345,53296,h.ekaTs0003SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{mfg_code=4417,read_on_configure=false}),b("eka_ts0003_indicator_mode",6,32769,h.ekaTs0003IndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3},{read_on_configure=false}),i.countdown_timer{name="eka_ts0003_countdown_one",endpoint=1,component="main",emit=h.ekaTs0003CountdownOne(),read_on_configure=false},i.countdown_timer{name="eka_ts0003_countdown_two",endpoint=2,component="switch2",emit=h.ekaTs0003CountdownTwo(),read_on_configure=false},i.countdown_timer{name="eka_ts0003_countdown_three",endpoint=3,component="switch3",emit=h.ekaTs0003CountdownThree(),read_on_configure=false}},configure=d(3)}a(aN,{c.create_fingerprint("_TZ3000_f6pgzqob","TS0003")})local s=b("nous_b2z_switch_type",57345,53296,h.nousB2zSwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{read_on_configure=false})
s.sender=function(g,e,j,w)
local aX=aL.write_attribute(g,n.ClusterId(57345),n.AttributeId(53296),n.Enum8(e.to_device(j)))aX.body.zcl_header.frame_ctrl:set_disable_default_response()g:send(aX:to_endpoint(w.endpoint or 1))return true
end
local be={profile="switches-nous-b2z",zcl_clusters={i.switch{endpoint=1,configure_reporting=false,read_on_configure=false},i.electrical_measurement_power{endpoint=1,emit=h.power(),read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=10,
from_device=function(j,g,w)
return i.scale_mapping_value(g,nil,j,{metering_kind="power",scale=1},w)
end
},i.electrical_measurement_voltage{endpoint=1,emit=h.voltage(),read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=5,
from_device=function(j,g,w)
return i.scale_mapping_value(g,nil,j,{metering_kind="voltage",scale=1},w)
end
},i.electrical_measurement_current{endpoint=1,emit=h.current(),scale=1000,read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=50},i.simple_metering{endpoint=1,emit=h.energy(),scale=100,read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=257},i.tuya_magic_packet{read_on_configure=false},s,b("nous_b2z_power_outage_memory",6,32770,h.nousB2zPowerOutageMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2},{read_on_configure=false})},
configure=function(aM,g)
for _,bh in ipairs{6,2820,1794}do
g:send(W.build_bind_request(g,bh,aM.environment_info.hub_zigbee_eui,1))end
end,
parent_refresh=function(g)
for _,aq in ipairs{{6,0},{6,32770},{57345,53296}}do
i.read_attribute(g,aq[1],aq[2],1)end
end
}a(be,{c.create_fingerprint("_TZ3000_ahvrgyac","TS0001")})local M=b("tuya_p26_switch_type",57345,53296,h.tuyaP26SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{read_on_configure=false})M.sender=s.sender
local bf={profile="switches-tuya-p26",zcl_clusters={i.switch{endpoint=1,configure_reporting=false,read_on_configure=false},i.tuya_magic_packet{read_on_configure=false},b("tuya_p26_power_behavior",57345,53264,h.tuyaP26PowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2},{read_on_configure=false}),M,b("tuya_p26_backlight_mode",6,20480,h.tuyaP26BacklightMode(),{[0]="OFF",[1]="ON"},{OFF=0,ON=1},{read_on_configure=false,prefer_plain_attribute_write=true}),b("tuya_p26_indicator_mode",6,32769,h.tuyaP26IndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3},{read_on_configure=false})},configure=d(1),
parent_refresh=function(g)
for _,aq in ipairs{{6,0},{57345,53264},{57345,53296},{6,20480},{6,32769}}do
i.read_attribute(g,aq[1],aq[2],1)end
end
}a(bf,{c.create_fingerprint("_TZ3000_p26flek3","TS0001")})local T=b("qs_s10_switch_type",57345,53296,h.qsS10SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{read_on_configure=false})T.sender=s.sender
local aS={profile="switches-qs-s10-three",zcl_clusters={i.switch{endpoint=1,component="main",configure_reporting=false,read_on_configure=false},i.switch{endpoint=2,component="switch2",configure_reporting=false,read_on_configure=false},i.switch{endpoint=3,component="switch3",configure_reporting=false,read_on_configure=false},i.tuya_magic_packet{read_on_configure=false},T,b("qs_s10_power_memory",6,32770,h.qsS10PowerMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2},{read_on_configure=false})},configure=d(3)}a(aS,{c.create_fingerprint("_TZ3000_ly9apzky","TS0003")})local D={i.switch{endpoint=1,configure_reporting=false,read_on_configure=false,
suppress_optimistic_state=true,from_device=function(j,g,w)
local rx=w.zb_rx
if rx and A.duplicate_transaction(g,w.endpoint,rx.body.zcl_header.seqno.value,"__ewelink_switch_transactions")then return end
return j==true or j==1
end}
}local F={
ewelink_toggle=function(g)return i.send_raw_cluster_command(g,6,2,"",1)end
}local E={{capability_id="momentary",command_name="push",mapping_name="ewelink_toggle"}}local aO,aH={profile="switches-ewelink-sw01",zcl_clusters=D,protocol_writers=F,capability_commands=E},{profile="plugs-ewelink-sa003",zcl_clusters=D,protocol_writers=F,capability_commands=E,configure=d(1)}a(aO,{c.create_fingerprint("eWeLink","ZB-SW01")})a(aH,{c.create_fingerprint("eWeLink","SA-003-Zigbee")})local ao,ay={[0]="off",[1]="on",[2]="toggle",[255]="previous"},{off=0,on=1,toggle=2,previous=255}local ai={
ewelink_multi_toggle=function(g,_,bi)
return i.send_raw_cluster_command(g,6,2,"",g:get_endpoint_for_component_id(bi.component))
end
}local ae={{capability_id="momentary",command_name="push",mapping_name="ewelink_multi_toggle"}}
local function U(au,bl)
local az={}for endpoint,aq in ipairs(bl)do
local aE=endpoint==1 and"main"or"switch"..endpoint
az[#az+1]=i.switch{endpoint=endpoint,component=aE,configure_reporting=false,read_on_configure=false,suppress_optimistic_state=true}az[#az+1]=b(aq[1],6,16387,aq[2],ao,ay,{endpoint=endpoint,component=aE,read_on_configure=false,prefer_plain_attribute_write=true})az[#az].suppress_optimistic_state=true
end
return{profile=au,zcl_clusters=az,protocol_writers=ai,capability_commands=ae}
end
local aP,aQ,aR=U("switches-ewelink-sw02",{{"ewelink_sw02_power_one",h.ewelinkSw02PowerOne()},{"ewelink_sw02_power_two",h.ewelinkSw02PowerTwo()}}),U("switches-ewelink-sw03",{{"ewelink_sw03_power_one",h.ewelinkSw03PowerOne()},{"ewelink_sw03_power_two",h.ewelinkSw03PowerTwo()},{"ewelink_sw03_power_three",h.ewelinkSw03PowerThree()}}),U("switches-ewelink-sw04",{{"ewelink_sw04_power_one",h.ewelinkSw04PowerOne()},{"ewelink_sw04_power_two",h.ewelinkSw04PowerTwo()},{"ewelink_sw04_power_three",h.ewelinkSw04PowerThree()},{"ewelink_sw04_power_four",h.ewelinkSw04PowerFour()}})a(aP,{c.create_fingerprint("eWeLink","ZB-SW02")})a(aQ,{c.create_fingerprint("eWeLink","ZB-SW03")})a(aR,{c.create_fingerprint("eWeLink","ZB-SW04")})i.attach_reporting_capabilities(S,{{1,"rpt-tgv",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree"}},{2,"rpt-tjh",{zr000600001="Switch",zr000600002="SwitchTwo"}},{3,"rpt-aft",{zr000600001="Switch",zr000600002="SwitchTwo"}},{4,"rpt-tqs"},{5,"rpt-cbp"},{6,"rpt-tgk"},{7,"rpt-tesc"},{9,"rpt-tjs"}})return{id="zcl.switches.z2m_absorption",registrations=S}
