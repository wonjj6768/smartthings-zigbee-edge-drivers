local f,g,c,C,ac,m,aP=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.zcl",require"st.zigbee.device_management",require"st.zigbee.data_types",require"st.zigbee.cluster_base"local Y,a=c.definition_registry()
local function d(aI)
return function(aQ,l)
for endpoint=1,aI do
l:send(ac.build_bind_request(l,f.CLUSTER_ON_OFF,aQ.environment_info.hub_zigbee_eui,endpoint))end
end
end
local function r(aB,bl)
if bl==1 then
return{profile=aB,zcl_clusters={C.switch_cluster()}}end
return{profile=aB,zcl_clusters=f.multi_switch(bl)}
end
local e=C.append_clusters
local function E(h,bu)
h.metering_kind=nil
h.scale=bu
return h
end
local function b(bv,bc,aO,aH,aZ,bg,o)
o=o or{}return f.cluster_attribute(bc,aO,{name=bv,endpoint=o.endpoint,component=o.component,emit=aH,
from_device=function(k)return aZ[type(k)=="table"and k.value or k]end,
to_device=function(k)return bg[k]end,
data_type=o.data_type or m.Enum8,write_type=o.write_type or o.data_type or m.Enum8,mfg_code=o.mfg_code,prefer_plain_attribute_write=o.prefer_plain_attribute_write==true,read_on_configure=o.read_on_configure~=false})
end
local function ay(l,aJ,bd,bo)
return l:get_latest_state("main",aJ,bd)or bo
end
local aN,z,v={[1]={enabled_capability="concertmirror08464.nfzb03InchingControlOne",enabled_attribute="inchingControlOne",time_capability="concertmirror08464.nfzb03InchingTimeOne",time_attribute="inchingTimeOne"},[2]={enabled_capability="concertmirror08464.nfzb03InchingControlTwo",enabled_attribute="inchingControlTwo",time_capability="concertmirror08464.nfzb03InchingTimeTwo",time_attribute="inchingTimeTwo"},[3]={enabled_capability="concertmirror08464.nfzb03InchingControlThree",enabled_attribute="inchingControlThree",time_capability="concertmirror08464.nfzb03InchingTimeThree",time_attribute="inchingTimeThree"}},{[1]={enabled_capability="concertmirror08464.nfzbTwoInchingEnabledOne",enabled_attribute="nfzbTwoInchingEnabledOne",time_capability="concertmirror08464.nfzbTwoInchingTimeOne",time_attribute="nfzbTwoInchingTimeOne"},[2]={enabled_capability="concertmirror08464.nfzbTwoInchingEnabledTwo",enabled_attribute="nfzbTwoInchingEnabledTwo",time_capability="concertmirror08464.nfzbTwoInchingTimeTwo",time_attribute="nfzbTwoInchingTimeTwo"}},"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function R(s)
local D={}for n=1,#s,3 do
local w,p,J=s[n],s[n+1],s[n+2]local aC,az,aD,aw=math.floor(w/4),((w%4)*16)+math.floor((p or 0)/16),(((p or 0)%16)*4)+math.floor((J or 0)/64),(J or 0)%64
D[#D+1]=v:sub(aC+1,aC+1)D[#D+1]=v:sub(az+1,az+1)D[#D+1]=p and v:sub(aD+1,aD+1)or"="D[#D+1]=J and v:sub(aw+1,aw+1)or"="end
return table.concat(D)
end
local function ar(V,P,U,ai)
if ai then return R{V,P,U}end
local A={}for _,ag in ipairs{V,P,U}do
if ag<128 then
A[#A+1]=ag
else
A[#A+1]=192+math.floor(ag/64)A[#A+1]=128+(ag%64)end
end
return R(A)
end
local function N(be)
local n=v:find(be,1,true)return n and(n-1)or nil
end
local function at(aA)
if type(aA)~="string"or #aA~=4 then return nil end
local w,p,as,al=N(aA:sub(1,1)),N(aA:sub(2,2)),aA:sub(3,3),aA:sub(4,4)local J,bf=as=="="and 0 or N(as),al=="="and 0 or N(al)if w==nil or p==nil or J==nil or bf==nil then return nil end
local s={(w*4)+math.floor(p/16)}if as~="="then
s[#s+1]=((p%16)*16)+math.floor(J/4)end
if al~="="then
s[#s+1]=((J%4)*64)+bf
end
return s
end
local function aj(s)
local i,n={},1
while n<=#s do
local w=s[n]if w<128 then
i[#i+1]=w
n=n+1
elseif w>=194 and w<=223 then
local p=s[n+1]if p~=nil and p>=128 and p<=191 then
i[#i+1]=((w-192)*64)+(p-128)n=n+2
else
i[#i+1]=65533
n=n+1
end
elseif w>=224 and w<=239 then
local p,J=s[n+1],s[n+2]local aX=p~=nil and p>=128 and p<=191 and
not(w==224 and p<160)and not(w==237 and p>159)if aX and J~=nil and J>=128 and J<=191 then
i[#i+1]=((w-224)*4096)+
((p-128)*64)+(J-128)n=n+3
else
i[#i+1]=65533
n=n+1
end
else
i[#i+1]=65533
n=n+1
end
end
return i
end
local function am(k,ai)
if type(k)~="string"or(#k%4)~=0 then
return nil
end
local an={}for n=1,#k,4 do
local s=at(k:sub(n,n+3))if s==nil then return nil end
local i=ai and s or aj(s)if ai and #i~=3 then return nil end
local V=i[1]if V==nil then return nil end
local q,ae=1,V

while ae>=2 do
q=q+1
ae=math.floor(ae/2)end
an[q]={enabled=V%2==1 and"enabled"or"disabled",time=i[3]==nil and(math.huge-math.huge)or
((i[2]or 0)*256)+i[3]}end
return an
end
local function af(k,bw,bh,h)
local an=am(k,h.inching_raw_bytes)local q=an and an[h.inching_channel]or nil
if q==nil then return nil end
if h.inching_kind=="enabled"and h.inching_enabled_values~=nil then
return q.enabled=="enabled"and h.inching_enabled_values.enabled or
h.inching_enabled_values.disabled
end
return q[h.inching_kind]
end
local function au(l,h,k)
local q=h.inching_channel
local aq,aG=h.inching_contract or aN[q],h.inching_enabled_values and h.inching_enabled_values.disabled or"disabled"local ba,ad=ay(l,aq.enabled_capability,aq.enabled_attribute,aG),tonumber(ay(l,aq.time_capability,aq.time_attribute,1))or 1
if h.inching_kind=="enabled"then ba=k end
if h.inching_kind=="time"then ad=tonumber(k)or ad end
ad=math.max(1,math.min(65535,math.floor(ad+0.5)))local aK=h.inching_enabled_values and h.inching_enabled_values.enabled or"enabled"local V=ba==aK and 1 or 0
if q>1 then V=V+(2 ^(q-1))end
local P,U=math.floor(ad/256),ad%256
return f.send_raw_cluster_command(l,57344,251,ar(V,P,U,h.inching_raw_bytes),1)
end
local function t(q,bp,aH,o)
o=o or{}local bt={enabled=(o.name_prefix or"nfzb03").."_inching_enabled_"..({"one","two","three"})[q],time=(o.name_prefix or"nfzb03").."_inching_time_"..({"one","two","three"})[q]}local h=f.cluster_attribute(57344,53251,{name=bt[bp],emit=aH,from_device=af,data_type=m.CharString,read_on_configure=false,sender=au})h.inching_channel=q
h.inching_kind=bp
h.inching_contract=o.contracts and o.contracts[q]or nil
h.inching_enabled_values=o.enabled_values
h.inching_raw_bytes=o.raw_bytes
return h
end
local K=r("switches-switch-2-ay301z-two",2)e(K.zcl_clusters,f.tuya_magic_packet(),f.switch_type{name="ay301z_two_switch_type",endpoint=1,component="main",emit=g.ay301zTwoSwitchType()},f.countdown_timer{name="ay301z_two_countdown_one",endpoint=1,component="main",emit=g.ay301zTwoCountdownOne"s"},f.countdown_timer{name="ay301z_two_countdown_two",endpoint=2,component="switch2",emit=g.ay301zTwoCountdownTwo"s"})K.configure=d(2)local y=r("switches-switch-1-mli-tint",1)e(y.zcl_clusters,f.cluster_attribute(f.CLUSTER_ON_OFF,16387,{name="mli_tint_power_on_behavior",emit=g.mliTintPowerOnBehavior(),
from_device=function(k)
return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[k]
end,
to_device=function(k)
return({off=0,on=1,toggle=2,previous=255})[k]
end,
data_type=m.Enum8,write_type=m.Enum8,read_on_configure=true}))y.configure=d(1)local O=r("switches-switch-3-ssw03g",3)e(O.zcl_clusters,f.tuya_magic_packet(),b("ssw03g_power_on_behavior",f.CLUSTER_ON_OFF,32770,g.sswThreePowerOnBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2}),b("ssw03g_backlight_mode",f.CLUSTER_ON_OFF,32769,g.sswThreeBacklightMode(),{[0]="low",[1]="medium",[2]="high"},{low=0,medium=1,high=2}))O.configure=d(3)local aM,ap=r("switches-switch-2-nfzb2",2),{[1]={countdown=g.nfzbTwoCountdownOne(),enabled=g.nfzbTwoInchingEnabledOne(),time=g.nfzbTwoInchingTimeOne()},[2]={countdown=g.nfzbTwoCountdownTwo(),enabled=g.nfzbTwoInchingEnabledTwo(),time=g.nfzbTwoInchingTimeTwo()}}e(aM.zcl_clusters,f.tuya_magic_packet(),b("nfzb2_power_outage_memory",f.CLUSTER_ON_OFF,32770,g.nfzbTwoPowerOutageMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2}),b("nfzb2_indicator_mode",f.CLUSTER_ON_OFF,32769,g.nfzbTwoIndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3}),b("nfzb2_backlight_mode",f.CLUSTER_ON_OFF,20480,g.nfzbTwoBacklightMode(),{[0]="OFF",[1]="ON"},{OFF=0,ON=1},{data_type=m.Enum8,write_type=m.Enum8}))for endpoint=1,2 do
local bk=({"One","Two"})[endpoint]local suffix,L=bk:lower(),ap[endpoint]e(aM.zcl_clusters,f.countdown_timer{name="nfzb2_countdown_"..suffix,endpoint=endpoint,component=endpoint==1 and"main"or"switch2",emit=L.countdown},t(endpoint,"enabled",L.enabled,{name_prefix="nfzb2",contracts=z,raw_bytes=true,enabled_values={enabled="ENABLE",disabled="DISABLE"}}),t(endpoint,"time",L.time,{name_prefix="nfzb2",contracts=z,raw_bytes=true,enabled_values={enabled="ENABLE",disabled="DISABLE"}}))end
aM.configure=d(2)local T=r("switches-switch-2-ts0002-basic",2)e(T.zcl_clusters,f.tuya_magic_packet(),b("nfzb2_indicator_mode",f.CLUSTER_ON_OFF,32769,g.nfzbTwoIndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3}),b("nfzb2_backlight_mode",f.CLUSTER_ON_OFF,20480,g.nfzbTwoBacklightMode(),{[0]="OFF",[1]="ON"},{OFF=0,ON=1},{data_type=m.Enum8,write_type=m.Enum8}))for endpoint=1,2 do
local bk=({"One","Two"})[endpoint]local suffix,L=bk:lower(),ap[endpoint]e(T.zcl_clusters,f.countdown_timer{name="nfzb2_countdown_"..suffix,endpoint=endpoint,component=endpoint==1 and"main"or"switch2",emit=L.countdown},t(endpoint,"enabled",L.enabled,{name_prefix="nfzb2",contracts=z,raw_bytes=true,enabled_values={enabled="ENABLE",disabled="DISABLE"}}),t(endpoint,"time",L.time,{name_prefix="nfzb2",contracts=z,raw_bytes=true,enabled_values={enabled="ENABLE",disabled="DISABLE"}}))end
T.configure=d(2)
local function M()
return f.cluster_attribute(57345,53264,{name="power_on_behavior",emit=g.power_on_behavior(),
from_device=function(k)
return({[0]="off",[1]="on",[2]="previous"})[k]
end,
to_device=function(k)
return({off=0,on=1,previous=2})[k]
end,
data_type=m.Enum8,write_type=m.Enum8,read_on_configure=true})
end
local F=r("switches-switch-2-ts0002-limited",2)e(F.zcl_clusters,f.tuya_magic_packet(),f.indicator_mode(),b("nfzb2_backlight_mode",f.CLUSTER_ON_OFF,20480,g.nfzbTwoBacklightMode(),{[0]="OFF",[1]="ON"},{OFF=0,ON=1},{data_type=m.Enum8,write_type=m.Enum8}),f.countdown_timer{name="nfzb2_countdown_one",endpoint=1,component="main",emit=g.nfzbTwoCountdownOne()},f.countdown_timer{name="nfzb2_countdown_two",endpoint=2,component="switch2",emit=g.nfzbTwoCountdownTwo()},f.switch_type{endpoint=1,component="main"},f.switch_type{endpoint=2,component="switch2"})for endpoint,ah in ipairs{"main","switch2"}do
local S=M()S.endpoint=endpoint
S.component=ah
e(F.zcl_clusters,S)end
F.configure=d(2)local X,W=f.switch{endpoint=1,minimum_interval=0,maximum_interval=65535,reportable_change=1},f.switch{endpoint=1,minimum_interval=0,maximum_interval=65535,reportable_change=1}
W.sender=function(l,_,k,x)
local endpoint=x.endpoint or 1
local br=f.send_named_command(l,{X},"switch",k,{component_id=x.component_id,endpoint=endpoint})if br then
f.read_attribute(l,f.CLUSTER_ON_OFF,32768,endpoint)end
return br
end
local aY={profile="switches-candeo-ssfs",zcl_clusters={W,E(f.power{endpoint=1,minimum_interval=5,maximum_interval=300,reportable_change=10},1),E(f.voltage{endpoint=1,minimum_interval=5,maximum_interval=600,reportable_change=5},1),E(f.current{endpoint=1,minimum_interval=5,maximum_interval=900,reportable_change=10},1000),E(f.energy{endpoint=1,minimum_interval=5,maximum_interval=1800,reportable_change=50},100),f.power_on_behavior{name="candeo_ssfs_power_on_behavior",endpoint=1,emit=g.candeoSsfsPowerBehavior(),read_on_configure=true},f.child_lock{name="candeo_ssfs_child_lock",endpoint=1,emit=g.candeoSsfsChildLock(),
from_device=function(k)
return(k==true or k==1)and"LOCK"or"UNLOCK"
end,
to_device=function(k)
return k=="LOCK"
end,
read_on_configure=true}}}local ab=r("switches-moes-zsus1-ln",1)e(ab.zcl_clusters,f.tuya_magic_packet(),b("moes_zsus1_power_on_behavior",57345,53264,g.moesZsus1PowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2}),b("moes_zsus1_switch_type",57345,53296,g.moesZsus1SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2}),b("moes_zsus1_backlight_mode",f.CLUSTER_ON_OFF,20480,g.moesZsus1BacklightMode(),{[0]="off",[1]="on"},{off=0,on=1},{data_type=m.Enum8,write_type=m.Enum8,prefer_plain_attribute_write=true}))ab.configure=d(1)a(O,c.create_fingerprints("TS0013",{"_TZ3000_khtlvdfc"}))a(aM,c.create_fingerprints("TS0002",{"_TZ3210_5ksufhqi"}))a(K,{c.create_fingerprint("AOYAN","AY301Z-2CH")})a(y,{c.create_fingerprint("MLI","tint Smart Switch"),c.create_fingerprint("MLI\0","switch01\0")})a(aY,{c.create_fingerprint("Candeo","C-ZB-SSFS")})a(ab,{c.create_fingerprint("_TZ3000_bzzgvet0","TS0001")})local B=r("switches-zemismart-kes606",1)B.zcl_clusters[1].maximum_interval=65000
e(B.zcl_clusters,f.tuya_magic_packet{read_on_configure=false},b("kes606_power_on_behavior",57345,53264,g.kes606PowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2},{read_on_configure=false}),b("kes606_indicator_mode",f.CLUSTER_ON_OFF,32769,g.kes606IndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3},{read_on_configure=false}))B.configure=d(1)a(B,{c.create_fingerprint("_TZ3000_w5s3mbyn","TS0001")})local aR={profile="switches-ekaza-ts0003",zcl_clusters={f.switch{endpoint=1,component="main",configure_reporting=false,read_on_configure=false},f.switch{endpoint=2,component="switch2",configure_reporting=false,read_on_configure=false},f.switch{endpoint=3,component="switch3",configure_reporting=false,read_on_configure=false},f.tuya_magic_packet{read_on_configure=false},b("eka_ts0003_switch_type",57345,53296,g.ekaTs0003SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{mfg_code=4417,read_on_configure=false}),b("eka_ts0003_indicator_mode",6,32769,g.ekaTs0003IndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3},{read_on_configure=false}),f.countdown_timer{name="eka_ts0003_countdown_one",endpoint=1,component="main",emit=g.ekaTs0003CountdownOne(),read_on_configure=false},f.countdown_timer{name="eka_ts0003_countdown_two",endpoint=2,component="switch2",emit=g.ekaTs0003CountdownTwo(),read_on_configure=false},f.countdown_timer{name="eka_ts0003_countdown_three",endpoint=3,component="switch3",emit=g.ekaTs0003CountdownThree(),read_on_configure=false}},configure=d(3)}a(aR,{c.create_fingerprint("_TZ3000_f6pgzqob","TS0003")})local u=b("nous_b2z_switch_type",57345,53296,g.nousB2zSwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{read_on_configure=false})
u.sender=function(l,h,k,x)
local bb=aP.write_attribute(l,m.ClusterId(57345),m.AttributeId(53296),m.Enum8(h.to_device(k)))bb.body.zcl_header.frame_ctrl:set_disable_default_response()l:send(bb:to_endpoint(x.endpoint or 1))return true
end
local bi={profile="switches-nous-b2z",zcl_clusters={f.switch{endpoint=1,configure_reporting=false,read_on_configure=false},f.electrical_measurement_power{endpoint=1,emit=g.power(),read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=10,
from_device=function(k,l,x)
return f.scale_mapping_value(l,nil,k,{metering_kind="power",scale=1},x)
end
},f.electrical_measurement_voltage{endpoint=1,emit=g.voltage(),read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=5,
from_device=function(k,l,x)
return f.scale_mapping_value(l,nil,k,{metering_kind="voltage",scale=1},x)
end
},f.electrical_measurement_current{endpoint=1,emit=g.current(),scale=1000,read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=50},f.simple_metering{endpoint=1,emit=g.energy(),scale=100,read_only=true,minimum_interval=5,maximum_interval=3600,reportable_change=257},f.tuya_magic_packet{read_on_configure=false},u,b("nous_b2z_power_outage_memory",6,32770,g.nousB2zPowerOutageMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2},{read_on_configure=false})},
configure=function(aQ,l)
for _,bm in ipairs{6,2820,1794}do
l:send(ac.build_bind_request(l,bm,aQ.environment_info.hub_zigbee_eui,1))end
end,
parent_refresh=function(l)
for _,ax in ipairs{{6,0},{6,32770},{57345,53296}}do
f.read_attribute(l,ax[1],ax[2],1)end
end
}a(bi,{c.create_fingerprint("_TZ3000_ahvrgyac","TS0001")})local Q=b("tuya_p26_switch_type",57345,53296,g.tuyaP26SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{read_on_configure=false})Q.sender=u.sender
local bj={profile="switches-tuya-p26",zcl_clusters={f.switch{endpoint=1,configure_reporting=false,read_on_configure=false},f.tuya_magic_packet{read_on_configure=false},b("tuya_p26_power_behavior",57345,53264,g.tuyaP26PowerBehavior(),{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2},{read_on_configure=false}),Q,b("tuya_p26_backlight_mode",6,20480,g.tuyaP26BacklightMode(),{[0]="OFF",[1]="ON"},{OFF=0,ON=1},{read_on_configure=false,prefer_plain_attribute_write=true}),b("tuya_p26_indicator_mode",6,32769,g.tuyaP26IndicatorMode(),{[0]="off",[1]="off/on",[2]="on/off",[3]="on"},{off=0,["off/on"]=1,["on/off"]=2,on=3},{read_on_configure=false})},configure=d(1),
parent_refresh=function(l)
for _,ax in ipairs{{6,0},{57345,53264},{57345,53296},{6,20480},{6,32769}}do
f.read_attribute(l,ax[1],ax[2],1)end
end
}a(bj,{c.create_fingerprint("_TZ3000_p26flek3","TS0001")})local Z=b("qs_s10_switch_type",57345,53296,g.qsS10SwitchType(),{[0]="toggle",[1]="state",[2]="momentary"},{toggle=0,state=1,momentary=2},{read_on_configure=false})Z.sender=u.sender
local aW={profile="switches-qs-s10-three",zcl_clusters={f.switch{endpoint=1,component="main",configure_reporting=false,read_on_configure=false},f.switch{endpoint=2,component="switch2",configure_reporting=false,read_on_configure=false},f.switch{endpoint=3,component="switch3",configure_reporting=false,read_on_configure=false},f.tuya_magic_packet{read_on_configure=false},Z,b("qs_s10_power_memory",6,32770,g.qsS10PowerMemory(),{[0]="off",[1]="on",[2]="restore"},{off=0,on=1,restore=2},{read_on_configure=false})},configure=d(3)}a(aW,{c.create_fingerprint("_TZ3000_ly9apzky","TS0003")})local G={f.switch{endpoint=1,configure_reporting=false,read_on_configure=false,
suppress_optimistic_state=true,from_device=function(k,l,x)
local rx=x.zb_rx
if rx and C.duplicate_transaction(l,x.endpoint,rx.body.zcl_header.seqno.value,"__ewelink_switch_transactions")then return end
return k==true or k==1
end}
}local I={
ewelink_toggle=function(l)return f.send_raw_cluster_command(l,6,2,"",1)end
}local H={{capability_id="momentary",command_name="push",mapping_name="ewelink_toggle"}}local aS,aL={profile="switches-ewelink-sw01",zcl_clusters=G,protocol_writers=I,capability_commands=H},{profile="plugs-ewelink-sa003",zcl_clusters=G,protocol_writers=I,capability_commands=H,configure=d(1)}a(aS,{c.create_fingerprint("eWeLink","ZB-SW01")})a(aL,{c.create_fingerprint("eWeLink","SA-003-Zigbee")})local av,aE={[0]="off",[1]="on",[2]="toggle",[255]="previous"},{off=0,on=1,toggle=2,previous=255}local ao={
ewelink_multi_toggle=function(l,_,bn)
return f.send_raw_cluster_command(l,6,2,"",l:get_endpoint_for_component_id(bn.component))
end
}local ak={{capability_id="momentary",command_name="push",mapping_name="ewelink_multi_toggle"}}
local function aa(aB,bq)
local aF={}for endpoint,ax in ipairs(bq)do
local ah=endpoint==1 and"main"or"switch"..endpoint
aF[#aF+1]=f.switch{endpoint=endpoint,component=ah,configure_reporting=false,read_on_configure=false,suppress_optimistic_state=true}aF[#aF+1]=b(ax[1],6,16387,ax[2],av,aE,{endpoint=endpoint,component=ah,read_on_configure=false,prefer_plain_attribute_write=true})aF[#aF].suppress_optimistic_state=true
end
return{profile=aB,zcl_clusters=aF,protocol_writers=ao,capability_commands=ak}
end
local aT,aU,aV=aa("switches-ewelink-sw02",{{"ewelink_sw02_power_one",g.ewelinkSw02PowerOne()},{"ewelink_sw02_power_two",g.ewelinkSw02PowerTwo()}}),aa("switches-ewelink-sw03",{{"ewelink_sw03_power_one",g.ewelinkSw03PowerOne()},{"ewelink_sw03_power_two",g.ewelinkSw03PowerTwo()},{"ewelink_sw03_power_three",g.ewelinkSw03PowerThree()}}),aa("switches-ewelink-sw04",{{"ewelink_sw04_power_one",g.ewelinkSw04PowerOne()},{"ewelink_sw04_power_two",g.ewelinkSw04PowerTwo()},{"ewelink_sw04_power_three",g.ewelinkSw04PowerThree()},{"ewelink_sw04_power_four",g.ewelinkSw04PowerFour()}})a(aT,{c.create_fingerprint("eWeLink","ZB-SW02")})a(aU,{c.create_fingerprint("eWeLink","ZB-SW03")})a(aV,{c.create_fingerprint("eWeLink","ZB-SW04")})a(T,{c.create_fingerprint("_TZ3210_jqg2a5yn","TS0002")})a(F,{c.create_fingerprint("_TZ3000_sjb7pafq","TS0002")})f.attach_reporting_capabilities(Y,{{1,"rpt-tgv",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree"}},{2,"rpt-tjh",{zr000600001="Switch",zr000600002="SwitchTwo"}},{3,"rpt-aft",{zr000600001="Switch",zr000600002="SwitchTwo"}},{4,"rpt-tqs"},{5,"rpt-cbp"},{6,"rpt-tgk"},{7,"rpt-tesc"},{9,"rpt-tjs"},{17,"rpt-tax",{zr000600001="Switch",zr000600002="SwitchTwo"}},{18,"rpt-taz",{zr000600001="Switch",zr000600002="SwitchTwo"}}})return{id="zcl.switches.z2m_absorption",registrations=Y}
