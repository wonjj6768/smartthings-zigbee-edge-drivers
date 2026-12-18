local e,aF,g,j=require"protocol.tuya",require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family"local d=e.converter
local G,b=j.definition_registry()local L={profile="safety-gas-detector-spacetronik-zb-dg02",query_on_configure=false,time_start="off",e.dp_enum(1,{name="gas",emit=g.gas(),read_only=true,
converter=d.from_only(function(f)
return type(f)=="number"and f==0
end)
})}b(L,j.create_fingerprints("TS0601",{"_TZE204_uc0iv1hb"}))local K={profile="safety-gas-nous-e9",query_on_configure=false,time_start="off",initial_custom_state_query=false,refresh_state_query=false,e.dp_enum(1,{name="gas",emit=g.gas(),read_only=true,
converter=d.from_only(function(f)
return type(f)=="number"and f==0
end)
}),e.dp_binary(10,{name="nous_e9_warming_up",emit=g.nousE9WarmingUp(),read_only=true,
converter=d.from_only(function(f)
return f==true and"on"or"off"
end)
}),e.dp_bitmap(11,{name="fault",emit=g.hardware_fault(),read_only=true,
converter=d.from_only(function(f)
return(tonumber(f)or 0)~=0
end)
}),e.dp_binary(12,{name="nous_e9_end_of_life",emit=g.nousE9EndOfLife(),read_only=true,
converter=d.from_only(function(f)
return f==false and"on"or"off"
end)
})}b(K,j.create_fingerprints("TS0601",{"_TZE204_qvxrkeif"}))local F={profile="safety-co-moes-zc-hm",magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=false,query_on_announce=false,time_start="off",initial_custom_state_query=false,refresh_state_query=false,e.dp_numeric(1,{name="carbon_monoxide",emit=g.carbon_monoxide(),read_only=true,
converter=d.from_only(function(f)
return type(f)=="number"and f==0
end)
}),e.dp_numeric(2,{name="moes_zc_hm_co",emit=g.moesZcHmCo(),read_only=true,
from_device=function(f,_,R)return R and R.int_value or f end
}),e.dp_numeric(9,{name="moes_zc_hm_self_test_result",emit=g.moesZcHmSelfTestResult(),read_only=true,converter=d.from_only(d.lookup_value{[0]="checking",[1]="success",[2]="failure",[3]="others"})}),e.dp_battery(15,{emit=g.battery(),read_only=true}),e.dp_binary(16,{name="moes_zc_hm_silence",emit=g.moesZcHmSilence(),converter=d.lookup_from_to{off=false,on=true}})}b(F,j.create_fingerprints("TS0601",{"_TZE200_hr0tdd47","_TZE200_rjxqso4a","_TZE284_rjxqso4a","JM720ES-EF-3.0"}))local x,O,S,am,an,H,P,p,q=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"}),{[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},{[0]="water_presence",[1]="water_absence"},{[0]="muted",[1]="tone_1",[2]="tone_2",[3]="tone_3"},"nous_e13_native_build","nous_e13_app_version","nous_e13_firmware",{persist=true}
local function k(v)
if type(v)=="table"then return v.value end
return v
end
local function C(c)
if not c or type(c.get_manufacturer)~="function"or type(c.get_model)~="function"then return false end
local m=c:get_manufacturer()return c:get_model()=="TS0601"and(m=="_TZE284_1di7ujzp"or m=="_TZE284_pfbtmgo1")
end
local function M(v)
return string.format("%d.%d.%d",v>>6,(v>>4)&3,v&15)
end
local function al(c,av,ag)
local A,ap=3,#ag
while A<=ap do
if A+3>ap then return false end
A=A+4+string.unpack(">I2",ag,A+2)end
if A~=ap+1 then return false end
if av==nil then return true end
local az,r=os.time(),O[c]if not r then r={};O[c]=r end
for i=#r,1,-1 do
local W=r[i]if W.expires<=az then
table.remove(r,i)elseif W.id==av then
return false
end
end
if #r==5 then table.remove(r,1)end
r[#r+1]={id=av,expires=az+10}return true
end
local function aa(c,rx)
x[c]=nil
if not C(c)or not rx or not rx.body then return end
local a,h,ah=rx.address_header,rx.body.zcl_header,rx.body.zcl_body
if not a or not h or not h.frame_ctrl or not ah then return end
local X=c:get_short_address()if type(X)=="string"then X=tonumber(X,16)end
if not X or k(a.src_addr)~=X or k(a.dest_addr)~=0 or
k(a.profile)~=260 or k(a.src_endpoint)~=1 or k(a.dest_endpoint)~=1 then return end
local fc,ae,ad=h.frame_ctrl,k(h.cmd),k(a.cluster)if not fc:is_direction_set()or fc:is_mfg_specific_set()then return end
if ad==0 and fc:get_frame_type()==0 and(ae==1 or ae==10)then
for _,I in ipairs(ah.attr_records or{})do
if I.status==nil or k(I.status)==0 then
local id,at,f=k(I.attr_id),k(I.data_type),k(I.data)if id==16384 and at==66 and type(f)=="string"then
c:set_field(H,f~=""and f or nil,q)if f~=""and c:get_field(p)then
c:set_field(p,nil,q)end
elseif id==1 and at==32 and type(f)=="number"and f%1==0 and f>=0 and f<256 then
if c:get_field(P)~=f and c:get_field(p)then
c:set_field(p,nil,q)end
c:set_field(P,f,q)end
end
end
return
end
if ad~=61184 or fc:get_frame_type()~=1 or type(ah.body_bytes)~="string"then return end
local J=ah.body_bytes
if S[ae]and #J>=6 and al(c,k(h.seqno),J)then
x[c]={command=ae,bytes=J}elseif ae==37 and #J==2 then
e.send_connection_status(c)elseif ae==17 and #J==3 and not c:get_field(H)then
local ar,ay=c:get_field(P),J:byte(3)if ar and ar>0 and ay>0 then
c:set_field(p,{zigbee=M(ar),mcu=M(ay)},q)end
end
end
local function B(o)
local t,n=o.datatype,o.length
if t==2 and n==4 then return o.signed_value end
if t==4 and n==1 then return o.int_value end
if t==5 and(n==1 or n==2 or n==4)then return o.int_value end
end
local function D(as)
return function(_,c,o,af)
local l,s=x[c],af and af.frame
if not l or not s or not o or s.endpoint~=1 or
l.command~=s.command_id or l.bytes~=s.payload or not C(c)then return nil end
if not l.last then
l.last={}for _,W in ipairs(s.datapoints)do l.last[W.dp]=W end
end
if l.last[o.dp]==o then
l.last[o.dp]=nil
return as(o)end
end
end
local function z(aj)
return function(c,f)c:set_field(aj,f)end
end
local function V(dp,aj,ac,au)
local Y={}for f,ax in pairs(ac)do Y[ax]=f end
return e.dp_enum(dp,{name=aj,field=false,handler=z(aj),endpoint=1,command_id=0,transaction=256,suppress_optimistic_state=true,emit=au,
from_device=D(function(o)
if o.datatype==4 and o.length==1 then return ac[o.int_value]end
end),
skip=function(c,f)return not C(c)or Y[f]==nil end,
to_device=function(f)return Y[f]end
})
end
local Z=g.battery()local N={e.dp_numeric(1,{name="water",field=false,handler=z"water",endpoint=1,read_only=true,emit=g.water(),
from_device=D(function(o)
local v=B(o)if v~=nil then return v==1 end
end)
}),e.dp_battery(4,{field=false,handler=z"battery",endpoint=1,read_only=true,
emit=function(c,f)
local ai=Z(c,f)if ai then ai.value.unit="%"end
return ai
end,
from_device=D(function(o)
local v=B(o)if v and v>=0 and v<=100 then return v end
end)
}),V(101,"nous_e13_alarm_mode",am,g.nousE13AlarmMode()),e.dp_numeric(102,{name="nous_e13_water_leak_alarm",field=false,handler=z"nous_e13_water_leak_alarm",endpoint=1,read_only=true,emit=g.nousE13WaterLeakAlarm(),
from_device=D(function(o)
local v=B(o)if v~=nil then return v==1 and"detected"or"clear"end
end)
}),V(103,"nous_e13_ringtone",an,g.nousE13Ringtone())}
local function aq(rx,c)
local l=x[c]if not l or l.command~=10 then return end
local s=e.parse_datapoint_report(rx)if not s or s.payload~=l.bytes or s.command_id~=10 then return end
for _,o in ipairs(s.datapoints)do
e.apply_datapoint_mapping(c,o,N,{frame=s,endpoint=s.endpoint})end
end
local E={profile="safety-water-nous-e13",query_on_configure=false,query_on_announce=false,time_start="off",auto_time=false,initial_custom_state_query=false,refresh_state_query=false,magic_packet=false,mcu_version_request_on_configure=false,auto_connection_status=false,
configure=function(_,c)
if not C(c)then return end
e.send_magic_packet(c)if not c:get_field(H)then e.send_mcu_version_request(c,512)end
end,
zigbee_message_handler=aa,zcl_configure=false,zcl_clusters={aF.cluster_attribute(61184,nil,{name="nous_e13_alt_report",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=aq})},datapoints=N}b(E,j.create_fingerprints("TS0601",{"_TZE284_1di7ujzp","_TZE284_pfbtmgo1"}))local w={profile="safety-water-lincukoo-szw08",query_on_configure=false,time_start="off",initial_custom_state_query=false,refresh_state_query=false,e.dp_battery(4,{emit=g.battery(),read_only=true}),e.dp_numeric(102,{name="lincukoo_szw08_alarm_status",emit=g.lincukooSzw08AlarmStatus(),read_only=true,converter=d.from_only(d.lookup_value{[0]="normal",[1]="alarm"})}),e.dp_enum(103,{name="lincukoo_szw08_alarm_ringtone",emit=g.lincukooSzw08Ringtone(),converter=d.lookup_from_to{mute=0,ring1=1,ring2=2,ring3=3}}),e.dp_enum(101,{name="lincukoo_szw08_mode",emit=g.lincukooSzw08Mode(),converter=d.lookup_from_to{leakage=0,shortage=1}})}b(w,j.create_fingerprints("TS0601",{"_TZE284_ajhu0zqb","_TZE2841000000_ajhu0zqb"}))local y={profile="safety-water-leak-battery-immax-07519l",query_on_configure=false,time_start="off",initial_custom_state_query=false,refresh_state_query=false,e.dp_enum(1,{name="water_leak",emit=g.water(),converter=d.true_false0(),read_only=true}),e.dp_battery(4,{emit=g.battery(),read_only=true}),e.dp_enum(101,{name="immax_07519l_silent_mode",emit=g.immax07519lSilentMode(),converter=d.lookup_from_to{ON=0,OFF=1}}),e.dp_enum(102,{name="immax_07519l_ringtone",emit=g.immax07519lRingtone(),converter=d.lookup_from_to{tone_1=0,tone_2=1,tone_3=2}})}b(y,j.create_fingerprints("TS0601",{"_TZE284_rhocfd6y"}))local u={profile="safety-siren-moes-mg-bjq002-core",query_on_configure=false,time_start="off",initial_custom_state_query=false,refresh_state_query=false,alarm_command_modes=true,e.dp_enum(1,{name="alarm",emit=g.alarm(),converter=d.lookup_from_to{siren=0,strobe=1,both=2,off=3}}),e.dp_on_off(22,{name="switch",emit=g.switch()})}b(u,j.create_fingerprints("TS0601",{"_TZE20C_tjz9ad5g"}))local T={profile="safety-novato-zas01p",magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=true,query_on_announce=true,announce_delay=0,time_start="off",alarm_command_modes=true,datapoints={e.dp_enum(1,{name="alarm",emit=g.alarm(),converter=d.lookup_from_to{siren=0,strobe=1,both=2,off=3}}),e.dp_enum(5,{name="zas01p_volume",emit=g.zas01pVolume(),converter=d.lookup_from_to{low=0,medium=1,high=2}}),e.dp_numeric(7,{name="zas01p_duration",emit=g.zas01pDuration()}),e.dp_enum(21,{name="zas01p_melody",emit=g.zas01pMelody(),converter=d.lookup_from_to{doorbell=0,alarm_1=1,alarm_2=2,alarm_clock=3,notification=4,countdown=5,emergency_button=6,fall_detected=7,equipment_moved=8,carbon_dioxide=9,circuit_breaker=10,door_open=11,window_open=12,air_quality=13,motion_detected=14,person_detected=15,camera=16,vibration=17,ambient_temperature=18,target_temperature_reached=19,heating=20,water_level_alarm=21,valve_closed=22,scheduled_task=23,door_lock_alarm=24,smoke_alarm=25,gas_alarm=26,low_battery=27,water_leak_alarm=28,device_offline=29,alarm_system_disarmed=30,alarm_system_armed=31}}),e.dp_on_off(22,{name="switch",emit=g.switch()}),e.dp_enum(23,{name="zas01p_light_mode",emit=g.zas01pLightMode(),converter=d.lookup_from_to{breathing=0,red_flash=1,white=2}})}}b(T,j.create_fingerprints("TS0601",{"_TZE20C_ycab9txf"}))local U={profile="safety-avatto-zsd20",magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=false,time_start="off",datapoints={e.dp_enum(1,{name="smoke",read_only=true,emit=g.smoke(),converter=d.true_false0()}),e.dp_binary(8,{name="zsd20_self_check",emit=g.zsd20SelfCheck(),converter=d.lookup_from_to{ON=true,OFF=false}}),e.dp_battery(15,{read_only=true,emit=g.battery()}),e.dp_binary(16,{name="zsd20_muffling",emit=g.zsd20Muffling(),converter=d.lookup_from_to{ON=true,OFF=false}})}}b(U,j.create_fingerprints("TS0601",{"_TZE284_uqzwwjas","_TZE284_zeeqkb0p"}))local ab={profile="safety-rain-hs118z-tuya",magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=false,query_on_announce=false,time_start="off",datapoints={e.dp_enum(1,{name="rainwater",read_only=true,emit=g.water(),converter=d.true_false1()}),e.dp_numeric(2,{name="hs118z_tuya_sensitivity",emit=g.hs118zTuyaSensitivity()}),e.dp_numeric(101,{name="hs118z_tuya_illuminance_sampling",emit=g.hs118zTuyaIlluminanceSampling()}),e.dp_illuminance(102,{read_only=true,emit=g.illuminance()}),e.dp_battery(104,{read_only=true,emit=g.battery()})}}b(ab,{j.create_fingerprint("_TZE200_gt1gge3x","TS0601")})local Q={profile="safety-rain-hs118z-hysyiot",magic_packet=true,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,time_start="off",datapoints={e.dp_enum(1,{name="rainwater",read_only=true,emit=g.water(),converter=d.true_false1()}),e.dp_numeric(2,{name="hs118z_sensitivity",emit=g.hs118zSensitivity()}),e.dp_numeric(101,{name="hs118z_illuminance_sampling",emit=g.hs118zIlluminanceSampling()}),e.dp_illuminance(102,{read_only=true,emit=g.illuminance()}),e.dp_battery(104,{read_only=true,emit=g.battery()})}}b(Q,{j.create_fingerprint("HYSYIOT","HS118Z")})return{id="ef00.safety.z2m_absorption",registrations=G}
