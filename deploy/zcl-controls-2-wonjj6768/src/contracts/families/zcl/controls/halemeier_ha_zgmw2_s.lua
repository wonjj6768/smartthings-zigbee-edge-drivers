local i,M,R,s,D,z,g,O,N,V,U,h=require"st.capabilities",require"st.zigbee.data_types",require"contracts.helpers.family",require"contracts.helpers.zcl",require"protocol.zcl","concertmirror08464.halemeierMw2RemoteIdentify",1,5,6,8,768,{"main","channel2","channel3","channel4"}
local r={O,N,V,U}
local function u(S,ab,b)
local function a(ah)return ab[ah]and ab[ah].value end
if type(S)=="function"then return S(a,b)end
return S
end
local function k(a,b)
b.action_level=a"level"b.action_transition_time=a"transition_time"/10
return"brightness_move_to_level"
end
local function p(a,b)
b.action_rate=a"rate"return a"move_mode"==1 and"brightness_move_down"or"brightness_move_up"
end
local function L(C,G,E)
return function(a,b)
local ae=a"step_mode"local up=G==nil and ae~=1 or ae==G
b.action_step_size=a"step_size"b.action_transition_time=a"transition_time"/10
if E then b.action_color_temperature_delta=up and b.action_step_size or-b.action_step_size end
return C..(up and"up"or"down")
end
end
local q,j,n,B=L"brightness_step_",{[0]="color_temperature_move_stop",[1]="color_temperature_move_up",[3]="color_temperature_move_down"},{[1]="hue_move",[3]="hue_down"},{[0]="deactivate",[1]="activate_from_color_loop_start_enhanced_hue",[2]="activate_from_enhanced_current_hue"}
local function K(f,ac)
local W=10 ^ ac
return math.floor(f*W+0.5)/W
end
local function l(C)
return function(a)
local scene=a"scene_id"if scene~=nil then return C..scene end
end
end
local X={[N]={[0]="off",[1]="on",[2]="toggle",[64]="off"},[O]={[0]="add",[2]="remove",[3]="remove_all",[4]=l"store_",[5]=l"recall_"},[V]={[0]=k,[1]=p,[2]=q,[3]="brightness_stop",[4]=k,[5]=p,[6]=q,[7]="brightness_stop"},[U]={
[0]=function(a,b)
b.action_hue=a"hue"b.action_direction=a"direction"==0 and"decrement"or"increment"b.action_transition_time=a"transition_time"/10
return"move_to_hue"
end,
[1]=function(a,b)
b.action_rate=a"rate"return n[a"move_mode"]or"hue_stop"
end,
[2]=L("color_hue_step_",1),
[3]=function(a,b)
b.action_saturation=a"saturation"b.action_transition_time=a"transition_time"return"move_to_saturation"
end,
[5]=L("color_saturation_step_",1),
[6]=function(a,b)
b.action_hue=a"hue"b.action_saturation=a"saturation"b.action_transition_time=a"transition_time"return"move_to_hue_and_saturation"
end,
[7]=function(a,b)
b.action_color={x=K(a"color_x"/65535,3),y=K(a"color_y"/65535,3)}b.action_transition_time=a"transition_time"return"color_move"
end,
[10]=function(a,b)
b.action_color_temperature=a"color_temperature_mireds"b.action_transition_time=a"transition_time"return"color_temperature_move"
end,
[67]=function(a,b)
b.action_enhanced_hue=a"enhanced_hue"b.action_hue=K(b.action_enhanced_hue*360/65535,1)b.action_saturation=a"saturation"b.action_transition_time=a"transition_time"return"enhanced_move_to_hue_and_saturation"
end,
[68]=function(a,b)
local w=a"update_flags"b.action_update_flags={action=w&1~=0,direction=w&2~=0,time=w&4~=0,start_hue=w&8~=0}b.action_action=B[a"action"]b.action_direction=a"direction"==0 and"decrement"or"increment"b.action_time=a"time"b.action_start_hue=a"start_hue"return"color_loop_set"
end,
[71]="stop_move_step",
[75]=function(a,b)
b.action_rate=a"rate"b.action_minimum=a"color_temperature_minimum_mireds"b.action_maximum=a"color_temperature_maximum_mireds"return j[a"move_mode"]
end,
[76]=L("color_temperature_step_",1,true)}}
local function aa(c,rx)
local m,o=rx.address_header,rx.body.zcl_header
local A,endpoint=X[m.cluster.value],m.src_endpoint.value
local t=h[endpoint]if not A or not t or not o or m.profile.value~=260 then return end
local I=o.frame_ctrl
if not I:is_cluster_specific_set()or I:is_direction_set()or I:is_mfg_specific_set()then return end
local F=A[o.cmd.value]if not F then return end
local b={}local P=u(F,rx.body.zcl_body,b)if not P or s.duplicate_transaction(c,endpoint,o.seqno.value,"halemeierMw2Transactions")then return end
local J=m.dest_addr.value
if J>=1 and J<=65527 then b.action_group=J end
local H=i.get_capability_definition("concertmirror08464.halemeierMw2RemoteAction",1)c:emit_component_event({id=t},H.action(P.."_"..endpoint,{state_change=true,data=next(b)and b or nil}))
end
local function Q(ad,c)
local ag,e=ad.environment_info.hub_zigbee_eui,c:get_endpoint(g)
D.bind_cluster(c,g,ag,e)D.configure_reporting(c,{cluster=g,attribute=33,data_type=M.Uint8,minimum_interval=3600,maximum_interval=65000,reportable_change=M.Uint8(10)},e,{auto_endpoint=true})D.read_attribute(c,g,33,e)for _,endpoint in pairs(c.zigbee_endpoints)do
if h[endpoint.id]then
for _,Y in ipairs(r)do
D.bind_cluster(c,Y,ag,endpoint.id)end
end
end
end
local v,T=R.definition_registry()T({profile="controls-halemeier-ha-zgmw2-s",package_group="controls",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,zcl_configure=false,component_to_endpoint_map={main=1,channel2=2,channel3=3,channel4=4},zcl_clusters={D.cluster_attribute(g,33,{name="battery",read_only=true,data_type=M.Uint8,configure_reporting=false,read_on_configure=false,read_on_refresh=false,
from_device=function(f,_,Z)
if h[Z.src_endpoint]and type(f)=="number"and f>=0 and f<=200 then
return f/2
end
end,
handler=function(c,f)
c:emit_event(i.battery.battery(math.floor(f+0.5),{data={percentage=f}}))
end
})},zigbee_message_handler=aa,configure=Q,
parent_refresh=function(c)
local endpoint=c:get_endpoint(g)D.read_attribute(c,g,33,endpoint)D.read_attribute(c,g,32,endpoint)return true
end,
capability_commands={{capability_id=z,command_name="identify",mapping_name="halemeier_mw2_identify",value=3},{capability_id=z,command_name="setIdentifyTime",mapping_name="halemeier_mw2_identify",argument_name="identifyTime"}},protocol_writers={halemeier_mw2_identify=s.identify}},{R.create_fingerprint("Halemeier GmbH","HA-ZGMW2-S")})return{id="zcl.controls.halemeier_ha_zgmw2_s",registrations=v}
