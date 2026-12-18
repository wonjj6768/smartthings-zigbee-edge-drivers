local P,e,k,c=require"contracts.helpers.family",require"contracts.helpers.nova_swdz_1_b",require"protocol.tuya",require"st.capabilities"local x,O=P.definition_registry()local g,R="nova_swdz_1_b:",{[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
local function o(a)return a:get_endpoint(61184)end
local function d(M,w)
return{name=M,component="main",write_only=true,to_device=w,suppress_optimistic_state=true,command_id=0,transaction=256,match_transaction=false,
skip=function(a,f,_,B)
return(B.component_id and B.component_id~="main")or
not o(a)or w(f)==nil
end
}
end
local D={k.dp_binary(1,d("switch",e.state_to)),k.dp_numeric(2,d("swdz_brightness",e.level_to)),k.dp_numeric(3,d("swdz_brightness_min",e.limit_to)),k.dp_enum(4,d("swdz_light_type",e.lamp_to)),k.dp_numeric(5,d("swdz_brightness_max",e.limit_to)),k.dp_numeric(6,d("swdz_countdown",e.seconds)),k.dp_enum(14,d("swdz_power_on",e.restore_to))}
local function h(state)
return function(a,f,u)
if u and u.component and u.component~="main"then return false end
local I
if state==nil then I=e.percent_to(f)else I=e.level_to(f)end
if I==nil or not o(a)then return false end
if state~=nil and a:get_field(g.."state")~=state then
if not k.send_datapoint(a,1,1,state=="on",0,false,256)then return false end
end
return k.send_datapoint(a,2,2,I,0,false,256)~=nil
end
end
local S={brightness=h(nil),swdz_on_brightness=h"on",swdz_off_brightness=h"off"}
local function m(Z,M,K,Q)
return{capability_id=Z,command_name=M,argument_name=K,mapping_name=Q}
end
local L={m("concertmirror08464.swdzBrightness","setBrightness","brightness","swdz_brightness"),m("concertmirror08464.swdzBrightness","setOnBrightness","brightness","swdz_on_brightness"),m("concertmirror08464.swdzBrightness","setOffBrightness","brightness","swdz_off_brightness"),m("concertmirror08464.swdzBrightnessMin","setBrightnessMin","brightnessMin","swdz_brightness_min"),m("concertmirror08464.swdzLightType","setLightType","lightType","swdz_light_type"),m("concertmirror08464.swdzBrightnessMax","setBrightnessMax","brightnessMax","swdz_brightness_max"),m("concertmirror08464.swdzCountdown","setCountdown","countdown","swdz_countdown"),m("concertmirror08464.swdzPowerOn","setPowerOn","powerOn","swdz_power_on")}
local function i(a,Y)
a:emit_component_event({id="main"},Y)
end
local function v(a,W,ep,ae)
local F=k.parse_datapoint_report(W)if not F or #F.datapoints==0 then return end
local aa=g.."tsn:"..ep
local C=a:get_field(aa)or{}if e.duplicate(C,ae,os.time())then return end
a:set_field(aa,C,{persist=false})local state={}for _,T in ipairs(F.datapoints)do state[T.dp]=e.decode(T)end
if state[1]then
a:set_field(g.."state",state[1],{persist=false})i(a,c.switch.switch(state[1]))end
if state[2]then
i(a,c.switchLevel.level{value=e.percent_from(state[2]),unit="%"})i(a,c["concertmirror08464.swdzBrightness"].brightness(state[2]))end
if state[3]then i(a,c["concertmirror08464.swdzBrightnessMin"].brightnessMin{value=state[3],unit="%"})end
if state[4]then i(a,c["concertmirror08464.swdzLightType"].lightType(state[4]))end
if state[5]then i(a,c["concertmirror08464.swdzBrightnessMax"].brightnessMax{value=state[5],unit="%"})end
if state[6]then i(a,c["concertmirror08464.swdzCountdown"].countdown{value=state[6],unit="s"})end
if state[14]then i(a,c["concertmirror08464.swdzPowerOn"].powerOn(state[14]))end
end
local function j(a)
local f=a:get_field(g.."native")or(a.data and a.data.firmwareFullVersion)if type(f)=="string"and f~=""then return f end
end
local function n(a)
local s=j(a)if not s then
local app,mcu=e.version(a:get_field(g.."app")),e.version(a:get_field(g.."mcu"))if not app or not mcu then return end
s="Zigbee module: "..app..", MCU module: "..mcu
end
if s~=a:get_field(g.."firmware")then
a:set_field(g.."firmware",s,{persist=true})end
end
local function N(a,t)
for _,l in ipairs(t.attr_records or{})do
if(not l.status or l.status.value==0)and l.attr_id and l.data_type and l.data then
local Z,U,f=l.attr_id.value,l.data_type.value,l.data.value
if Z==1 and U==32 and e.version(f)then
a:set_field(g.."app",f,{persist=false})elseif Z==16384 and U==66 and type(f)=="string"and #f>0 then
a:set_field(g.."native",f,{persist=true})end
end
end
n(a)
end
local function H(a)
local J=os.time()local ab=os.date("!*t",J)ab.isdst=os.date("*t",J).isdst
local V=os.difftime(J,os.time(ab))k.send_time(a,J,J+V)
end
local function G(a,W)
local q,t=W.address_header,W.body
local p=t and t.zcl_header
if not q or not p or not t.zcl_body or q.profile.value~=260 then return end
local y=p.frame_ctrl
if not y:is_direction_set()or y:is_mfg_specific_set()then return end
local z,ep,A=q.cluster.value,q.src_endpoint.value,p.cmd.value
if z==0 and ep==a:get_endpoint(0)and y:get_frame_type()==0 and(A==1 or A==10)then
N(a,t.zcl_body)return
end
if z~=61184 or ep~=o(a)or y:get_frame_type()~=1 then return end
if R[A]then
v(a,W,ep,p.seqno and p.seqno.value)return
end
local r=t.zcl_body.body_bytes
if type(r)~="string"then return end
if A==17 and #r==3 and not j(a)and e.version(r:byte(3))then
a:set_field(g.."mcu",r:byte(3),{persist=false})n(a)elseif A==36 and #r==2 then
H(a)elseif A==37 and #r==2 then
k.send_connection_status(a)end
end
local E={profile="switches-nova-swdz-1-b",package_group="switch-panel",datapoints=D,named_datapoints=true,protocol_writers=S,capability_commands=L,auto_on_before_light_command=false,post_switch_state_query=false,initial_custom_state_query=false,refresh_state_query=false,magic_packet=false,mcu_version_request_on_configure=false,bind_basic_on_configure=false,query_on_configure=false,query_on_announce=false,respond_to_mcu_version_response=false,auto_time=false,time_start="1970",force_time_updates=false,auto_connection_status=false,zigbee_message_handler=G,
configure=function(_,a)
k.send_magic_packet(a)if o(a)and not j(a)then
k.send_raw(a,16,"\x02\x00")end
end
}O(E,{{manufacturer="_TZE28C1000000_1co7rppm",model="TS0601"}})return{id="ef00.switches.nova_swdz_1_b",registrations=x}
