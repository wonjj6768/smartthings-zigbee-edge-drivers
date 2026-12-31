local g,I,j=require"st.capabilities",require"contracts.helpers.family",require"protocol.tuya"local u,M=I.definition_registry()local c,b,K={},{},"concertmirror08464.g08a"
local function k(t,x,A,s,a)
b[#b+1]={capability_id=t,command_name=x,mapping_name=A,argument_name=s,value=a}
end
local function d(H,V,B,L)
return{name=H,emit=V,from_device=B,to_device=L,command_id=0,transaction=256,suppress_optimistic_state=true}
end
local function f(S,P,route,suffix,T,O,N)
local H,X,r="g08a_"..route,K ..suffix,suffix:sub(1,1):lower()..suffix:sub(2)

k(X,"set"..suffix,H,r)local p
p=P(S,d(H,function(_,a)
local G=g.get_capability_definition(X,1)return G[r]{value=a,unit=N}
end,function(a,_,n)
if n.datatype==p.datatype and n.length==T then return O.from(a)end
end,O.to))
c[#c+1]=p
end
local function m(S,route,suffix,U)
f(S,j.dp_enum,route,suffix,1,j.converter.lookup_from_to(U))
end
local function E(S,route,suffix,F,Q,W,N)
local function z(a)
if type(a)=="number"and a>=F and a<=Q and(a-F)%W==0 then
return a
end
end
f(S,j.dp_numeric,route,suffix,4,{from=z,to=z},N)
end
local J={low=0,middle=1,high=2}m(1,"alarm_state","AlarmState",{alarm=0,normal=1})m(5,"alarm_volume","AlarmVolume",J)E(7,"alarm_repeat_count","AlarmRepeatCount",0,100,1,"times")local e,o,q="g08a_mute",{[true]="muted",[false]="unmuted"},{muted=true,unmuted=false}
c[#c+1]=j.dp_binary(16,d(e,function(_,a)
return g.audioMute.mute(a)
end,function(a,_,n)
if n.datatype==j.DP_TYPE_BOOL and n.length==1 and a~=nil then
return o[a]end
end,function(a)return q[a]end))
k("audioMute","setMute",e,"state")k("audioMute","mute",e,nil,"muted")k("audioMute","unmute",e,nil,"unmuted")m(19,"alarm_mode","AlarmMode",{sound_alarm=0,light_alarm=1,sound_light_alarm=2,disable_alarm=3})m(21,"alarm_ringtone","AlarmRingtone",{ringtone_1=0,ringtone_2=1,ringtone_3=2})m(23,"night_light_mode","NightLightMode",{off=0,auto=1})m(101,"night_light_brightness","NightLightBrightness",J)E(103,"presence_hold_time","PresenceHoldTime",5,60,5,"s")m(104,"voice_prompt","VoicePrompt",{warning_smoke_detected=0,warning_gas_leak_detected=1,warning_carbon_monoxide_detected=2,warning_methane_detected=3,fall_detected=4,abnormal_heart_rate=5,door_opened=6,water_leak_detected=7,motion_detected=8,vibration_detected=9,high_temperature=10,low_temperature=11,high_humidity=12,low_humidity=13,soil_dry=14,high_liquid_level=15,low_liquid_level=16,poor_water_quality=17,high_noise=18,high_pressure=19,high_pm25_level=20,high_carbon_dioxide=21,high_formaldehyde=22,high_voc_level=23,power_on=24,power_off=25,light_on=26,light_off=27,water_valve_open=28,water_valve_closed=29,curtain_open=30,curtain_closed=31})
local function h(R,l)
local C,y=l.address_header,l.body and l.body.zcl_header

if C.profile.value~=260 or C.cluster.value~=j.EF00_CLUSTER
or not y or y.cmd.value~=10 then return end
local D=y.frame_ctrl.value
if D~=9 and D~=25 then return end
local v=j.parse_datapoint_report(l)if not v then return end
for _,n in ipairs(v.datapoints)do
j.apply_datapoint_mapping(R,n,c,{frame=v,endpoint=v.endpoint})end
end
M({profile="safety-lincukoo-g08a-z20t",datapoints=c,named_datapoints=true,capability_commands=b,zigbee_message_handler=h,magic_packet=true,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,time_start="off"},I.create_fingerprints("TS0601",{"_TZE204_euszleja","_TZE200_euszleja","_TZE28C1000000_euszleja"}))return{id="ef00.safety.lincukoo_g08a_z20t",registrations=u}
