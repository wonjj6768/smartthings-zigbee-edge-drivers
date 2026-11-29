local o,aT,c,ah,bl,aO,h,bk,ak,aF=require"protocol.zcl",require"contracts.helpers.ewelink_climate",require"contracts.helpers.family",require"contracts.helpers.zcl",require"contracts.helpers.shelly_gen4",require"capabilities.events.all",require"st.capabilities",require"runtime.capability_support".is_callable,require"st.zigbee.device_management",require"st.zigbee.data_types"
local af,a=c.definition_registry()local z,K,C,aL,l,W,aW,ax=5,18,57348,85,"__namron_simplify_pending_press",{pushed=h.button.button.pushed,double=h.button.button.double,held=h.button.button.held,up=h.button.button.up,down=h.button.button.down,up_hold=h.button.button.up_hold,down_hold=h.button.button.down_hold},{[0]="hold",[1]="single",[2]="double",[3]="triple",[4]="quadruple",[5]="quintuple",[300]="N/A",[255]="release"},{single="pushed",double="double",hold="held"}




local function ab(aZ)
if type(aZ)~="number"then
return aZ
end
local aY=math.floor((((aZ-2.0)/1.0)*100)+0.5)if aY<0 then
return 0
end
if aY>100 then
return 100
end
return aY
end
local function Q()
return o.cluster_attribute(o.CLUSTER_POWER_CONFIGURATION,o.ATTR_BATTERY_VOLTAGE,{name="battery",endpoint=1,emit=aO.battery(),scale=10,from_device=ab,read_on_configure=true})
end
local function Z()
return o.cluster_attribute(o.CLUSTER_POWER_CONFIGURATION,o.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=aO.voltage(),scale=10})
end
local function X(w,_,aX)
if aX.raw_value~=255 then return w end
end
local function Y()
return o.cluster_attribute(o.CLUSTER_POWER_CONFIGURATION,o.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=aO.voltage(),scale=10,data_type=aF.Uint8,minimum_interval=3600,maximum_interval=7200,reportable_change=100,read_on_configure=true,read_only=true,from_device=X})
end
local function ay(k)
return k==1 and"main"or("button"..tostring(k))
end
local function aP(b,j,f)
local aK=ax[f]local aB=aK and W[aK]or nil
if aB==nil then
return
end
if type(b.supports_capability_by_id)=="function"and not b:supports_capability_by_id(h.button.ID,j)then
return
end
b:emit_component_event({id=j},aB{state_change=true})o.schedule_battery_refresh_after_button(b)
end
local function U(k)
local j=ay(k)return o.cluster_attribute(K,aL,{name="remote_action",endpoint=k,component=j,emit=aO.remote_action(),
from_device=function(w)
local f=aW[w]if f==nil then
return nil
end
return f.."_"..tostring(k)
end,
handler=function(b,f)
if type(f)~="string"then
return
end
aP(b,j,f:match"^([^_]+)")
end
})
end
local function aa(bc,H)
for k=1,H do
bc[#bc+1]=U(k)end
end
local function t(bj,ac)
return function(P,b)
for k=1,ac do
for _,i in ipairs(bj)do
b:send(ak.build_bind_request(b,i,P.environment_info.hub_zigbee_eui,k))end
end
end
end
local function m(ac)
return t({o.CLUSTER_ON_OFF},ac)
end
local function p(B,...)
local bb=B and B.body and B.body.zcl_body or nil
if type(bb)~="table"then
return nil
end
for _,bz in ipairs{...}do
local w=bb[bz]if type(w)=="table"and w.value~=nil then
return w.value
end
if w~=nil then
return w
end
end
return nil
end
local function x(q)
return q==1 and"main"or("button"..tostring(q))
end
local function aC(_,i,e)
if i~=o.CLUSTER_ON_OFF then
return nil,nil,true
end
local f=({[2]="single",[1]="double",[0]="long"})[e]return f,"main",true
end
local function aD(B,i,e,d)
if type(d)~="number"or d<1 or d>4 then
return nil,nil,true
end
local f
if i==o.CLUSTER_ON_OFF then
f=({[1]="on",[0]="off"})[e]elseif i==o.CLUSTER_LEVEL_CONTROL then
if e==1 or e==5 then
local ba=p(B,"move_mode","movemode","mode")f=ba==0 and"brightness_move_up"or ba==1 and"brightness_move_down"or nil
elseif e==3 or e==7 then
f="brightness_stop"end
end
if f==nil then
return nil,nil,true
end
return f.."_l"..tostring(d),x(d),true
end
local function J(B,i,e,d,b)
if i~=C or e~=0 or d~=1 then
return nil,nil,true
end
local bb=B and B.body and B.body.zcl_body or nil
local N=type(bb)=="table"and bb.body_bytes or nil
if type(N)~="string"or #N<2 then
return nil,nil,true
end
local u,aH=string.byte(N,#N-1),string.byte(N,#N)if u==nil or u<1 or u>6 then
return nil,nil,true
end
local bC,aN=math.floor((u+1)/2),u%2==1 and"up"or"down"local j=x(bC)if aH==0 then
if type(b)=="table"and type(b.set_field)=="function"then
b:set_field(l,u,{persist=false})end
return aN.."_press",j,true
end
if aH==1 then
local ai=type(b)=="table"and type(b.get_field)=="function"and
b:get_field(l)or nil
if ai==u and type(b)=="table"and type(b.set_field)=="function"then
b:set_field(l,nil,{persist=false})end
if ai==u then
return nil,j,true
end
if ai~=nil then
if type(b)=="table"and type(b.set_field)=="function"then
b:set_field(l,nil,{persist=false})end
return nil,j,true
end
return aN.."_press",j,true
end
if aH==2 then
if type(b)=="table"and type(b.set_field)=="function"then
b:set_field(l,nil,{persist=false})end
return aN.."_hold",j,true
end
return nil,j,true
end
local function s(b,rx,bo)
bo=bo or"__shelly_blu_transactions"local be=rx.body.zcl_header
if be.frame_ctrl:is_mfg_specific_set()or be.frame_ctrl:is_direction_set()then return true end
local k,bw=rx.address_header.src_endpoint.value,be.seqno.value
if ah.duplicate_transaction(b,k,bw,bo)then return true end
b:set_field("__zcl_last_remote_action",nil,{persist=false})return false
end
local function aj(rx,i,e,d,b)
local ar={[1]="single",[2]="double",[3]="triple"}if i==o.CLUSTER_ON_OFF and e==2 then
if b and s(b,rx)then return nil,nil,true end
return ar[d],"main",true
end
if i==z and e==5 then
if b and s(b,rx)then return nil,nil,true end
local f=ar[d]return f and(f.."_long")or nil,"main",true
end
return nil,nil,true
end
local function ad(rx,i,e,_,b)
local f
if i==o.CLUSTER_ON_OFF then
f=({[0]="off",[1]="on",[2]="toggle",[64]="off"})[e]elseif i==o.CLUSTER_LEVEL_CONTROL then
if e==0 or e==4 then f="brightness_move_to_level"elseif e==1 or e==5 then
f=p(rx,"move_mode","movemode")==1 and"brightness_move_down"or"brightness_move_up"elseif e==2 or e==6 then
f=p(rx,"step_mode","stepmode")==1 and"brightness_step_down"or"brightness_step_up"elseif e==3 or e==7 then f="brightness_stop"end
end
if f and s(b,rx)then return nil,nil,true end
return f,nil,true
end
local function al(B,i,e,d)
local q
local action_suffix
if i==o.CLUSTER_ON_OFF then
if e==1 then
q=d==1 and 1 or d==2 and 3 or nil
elseif e==0 then
q=d==1 and 2 or d==2 and 4 or nil
elseif e==2 and d~=nil and d>=1 and d<=4 then
q=d
end
action_suffix="single"elseif i==o.CLUSTER_LEVEL_CONTROL and(e==2 or e==6)then
local av=p(B,"step_mode","stepmode","mode")if d==1 then
q=av==0 and 1 or av==1 and 2 or nil
elseif d==2 then
q=av==0 and 3 or av==1 and 4 or nil
end
action_suffix="hold"elseif i==z and e==5 then
local aS=p(B,"sceneid","scene_id")if d~=nil and d>=1 and d<=4 then
q=d
end
action_suffix=({[1]="double",[2]="triple",[11]="single_long",[12]="double_long",[13]="triple_long"})[aS]end
if q==nil or action_suffix==nil then
return nil,nil,true
end
return tostring(q).."_"..action_suffix,x(q),true
end
local function aq(B,i,e,d)
if d~=2 then
return nil,nil,true
end
if i==o.CLUSTER_ON_OFF then
return({[1]="input_1_on",[0]="input_1_off",[2]="input_1_toggle"})[e],"main",true
end
if i==z and e==5 then
local aS=p(B,"sceneid","scene_id")return({[1]="input_1_single",[2]="input_1_double",[3]="input_1_triple",[4]="input_1_hold",[5]="input_1_toggle",[11]="input_1_hold"})[aS],"main",true
end
return nil,nil,true
end
local function r(aE,H,bn)
local y={profile=aE,button_actions=bn and bn.button_actions or{"pushed","double","held"},advanced_remote=true,button_count=H,zcl_initial_writes={{name="operation_mode",value="event"}},zcl_clusters={o.tuya_magic_packet(),o.battery(),Q(),o.operation_mode()}}for bz,w in pairs(bn or{})do
y[bz]=w
end
return y
end
local function g(aE,H,am)
local y={profile=aE,button_actions=am and am.button_actions or{"pushed","double","held"},advanced_remote=true,button_count=H,standard_action_endpoint_suffix=am and am.standard_action_endpoint_suffix==true,zcl_clusters={o.tuya_magic_packet(),o.battery(),Q()}}if am and am.slacky_multistate==true then
aa(y.zcl_clusters,H)end
return y
end
local bf,aI=r("buttons-button-1-battery-operation-mode-remote-action",1,{unprefixed_remote_actions=true}),r("buttons-button-4-battery-voltage-operation-mode-remote-action",4)aI.zcl_clusters[#aI.zcl_clusters+1]=Z()local bg,aV,aR=r("buttons-button-6-battery-operation-mode-remote-action",6),r("buttons-button-4-battery-operation-mode-remote-action",4),r("buttons-button-1-battery-operation-mode-remote-action",1,{knob_remote=true})
local function aJ(b,j,f,B)
if not b:supports_capability_by_id(h.knob.ID,j)then
return
end
local ap,aw,ae,an=p(B,"step_size","stepsize"),p(B,"transition_time","transtime"),{id=j},{state_change=true}if f=="brightness_step_up"or f=="brightness_step_down"then
if type(ap)=="number"then
b:emit_component_event(ae,h["concertmirror08464.tsfKnobStep"].stepSize(ap,an))b:emit_component_event(ae,h["concertmirror08464.tsfKnobBrightnessDelta"].brightnessDelta(f=="brightness_step_up"and ap or-ap,an))end
elseif f=="color_temperature_step_up"or f=="color_temperature_step_down"then
if type(ap)=="number"then
b:emit_component_event(ae,h["concertmirror08464.tsfKnobColorDelta"].colorDelta({value=f=="color_temperature_step_up"and ap or-ap,unit="mired"},an))end
elseif f=="hue_move"or f=="hue_down"or f=="hue_stop"then
local bB=p(B,"rate")if type(bB)=="number"then
b:emit_component_event(ae,h["concertmirror08464.tsfKnobRate"].rate(bB,an))end
end
if type(aw)=="number"then
b:emit_component_event(ae,h["concertmirror08464.tsfKnobTransition"].transitionTime({value=aw/10,unit="s"},an))end
local az,ag=b.preferences or{},h.knob.rotateAmount
local G
if f=="rotate_left"or f=="rotate_right"then
G=tonumber(az.knobEventStep)or 5
if f=="rotate_left"then G=-G end
elseif f=="brightness_step_up"or f=="brightness_step_down"then
if type(ap)~="number"then return end
G=ap*100/255
if f=="brightness_step_down"then G=-G end
elseif f=="color_temperature_step_up"or f=="color_temperature_step_down"then
if type(ap)~="number"then return end
ag=h.knob.heldRotateAmount
G=ap/(tonumber(az.knobHeldMiredsPerPercent)or 10)if f=="color_temperature_step_down"then G=-G end
else
return
end
local by,bF=({0.5,1,2})[tonumber(az["stse.knobSensitivity"])]or 1,G<0 and-1 or 1

if G==0 then return end
G=bF*math.max(1,math.min(100,math.floor(math.abs(G)*by+0.5)))b:emit_component_event({id=j},ag({value=G,unit="%"},{state_change=true}))
end
local function V(w,b)
local bq=({[0]="command",[1]="event",command="command",event="event"})[w]if bq==nil then return nil end
b:set_field("__ts004f_knob_mode",bq,{persist=true})local aG=bq=="event"b:emit_event(h.button.supportedButtonValues(aG and{"pushed","double","held"}or{"pushed","held"}))b:emit_event(h.knob.supportedAttributes(aG and{"rotateAmount"}or{"rotateAmount","heldRotateAmount"}))b:emit_event(h["concertmirror08464.tsfKnobAction"].supportedActions(aG and{"single","double","hold","rotate_left","rotate_right"}or{"toggle","brightness_step_up","brightness_step_down","color_temperature_step_up","color_temperature_step_down","hue_move","hue_down","hue_stop"}))return bq
end
local aA=r("buttons-ts004f-knob",1,{knob_remote=true,remote_action_handler=aJ,remote_action_emit_name="tsfKnobAction",standard_action_button_events={toggle="pushed",hue_move="held",hue_down="held"},
standard_command_action_resolver=function(_,i,e)
local bd={[o.CLUSTER_ON_OFF]={[2]=true},[o.CLUSTER_LEVEL_CONTROL]={[2]=true},[o.CLUSTER_COLOR_CONTROL]={[1]=true,[71]=true,[76]=true}}return nil,nil,not(bd[i]and bd[i][e])
end,
runtime_start=function(b)
V(b:get_field"__ts004f_knob_mode"or"event",b)if b:get_latest_state("main",h.knob.ID,"rotateAmount")==nil then
b:emit_event(h.knob.rotateAmount({value=0,unit="%"},{state_change=false}))end
if b:get_latest_state("main",h.knob.ID,"heldRotateAmount")==nil then
b:emit_event(h.knob.heldRotateAmount({value=0,unit="%"},{state_change=false}))end
end
})aA.zcl_clusters[4]=o.operation_mode{emit=aO.tsfKnobMode(),from_device=V,
to_device=function(w,b)
V(w,b)return({command=0,event=1})[w]
end
}local M,as,at,au,n,v,D=g("buttons-button-1-battery-remote-action",1,{button_actions={"pushed","double"}}),g("buttons-button-1-battery-remote-action",1,{slacky_multistate=true,standard_action_endpoint_suffix=true}),g("buttons-button-2-battery-remote-action",2,{slacky_multistate=true,standard_action_endpoint_suffix=true}),g("buttons-button-4-battery-remote-action",4,{slacky_multistate=true,standard_action_endpoint_suffix=true}),g("buttons-shelly-rc",4,{button_actions={"up","down","up_hold","down_hold"}}),g("buttons-shelly-tough",1,{button_actions={"pushed","double","pushed_3x","held"}}),g("buttons-button-4-battery-remote-action",4,{button_actions={"pushed","double","pushed_3x","held"}})local ao={profile="buttons-shelly-one-input",advanced_remote=true,button_count=1,button_actions={"pushed","double","pushed_3x","held"},unprefixed_remote_actions=true,standard_command_action_resolver=aq,standard_action_button_events={input_1_single="pushed",input_1_double="double",input_1_triple="pushed_3x",input_1_hold="held"},zcl_clusters={o.cluster_attribute(7,0,{name="shelly_one_switch_type",endpoint=2,emit=aO.shellyOneSwitchType(),
from_device=function(w)return({[0]="toggle",[1]="momentary"})[w]end,
to_device=function(w)return({toggle=0,momentary=1})[w]end,
data_type=aF.Enum8,write_type=aF.Enum8,read_on_configure=true,
sender=function(b,_,w)
local input_type=({toggle="switch",momentary="button"})[w]if input_type==nil then return false end
return bl.send_rpc_message(b,'{"id":1,"method":"Input.SetConfig","params":{"id":0,"config":{"type":"'..input_type ..'"}}}')
end
})}}
ao.configure=function(P,b)
for _,i in ipairs{o.CLUSTER_ON_OFF,z}do
b:send(ak.build_bind_request(b,i,P.environment_info.hub_zigbee_eui,2))end
end
local A,O,I=g("buttons-ewelink-button-1-battery-voltage-remote-action",1,{button_actions={"pushed","double","held"}}),g("buttons-button-4-battery-remote-action",4,{button_actions={"up","down","up_hold","down_hold"}}),g("buttons-button-3-battery",3,{button_actions={"up","down","up_hold","down_hold"}})bf.configure=m(1)aI.configure=m(4)bg.configure=m(6)aV.configure=m(1)aR.configure=m(1)aA.configure=m(1)M.configure=m(1)local E={K,o.CLUSTER_ON_OFF,o.CLUSTER_LEVEL_CONTROL,o.CLUSTER_COLOR_CONTROL,z}as.configure=t(E,1)at.configure=t(E,2)au.configure=t(E,4)v.standard_command_action_resolver=aj
v.remote_action_emit_name="shellyToughAction"v.standard_action_button_events={single="pushed",double="double",triple="pushed_3x",single_long="held",double_long="held",triple_long="held"}
v.configure=function(P,b)
for _,k in pairs(b.zigbee_endpoints)do
for _,F in ipairs{o.CLUSTER_ON_OFF,z}do
o.bind_cluster(b,F,P.environment_info.hub_zigbee_eui,k.id)end
end
end
D.zcl_clusters={o.battery()}D.standard_command_action_resolver=al
D.standard_action_button_events={["1_single"]="pushed",["2_single"]="pushed",["3_single"]="pushed",["4_single"]="pushed",["1_double"]="double",["2_double"]="double",["3_double"]="double",["4_double"]="double",["1_triple"]="pushed_3x",["2_triple"]="pushed_3x",["3_triple"]="pushed_3x",["4_triple"]="pushed_3x",["1_hold"]="held",["2_hold"]="held",["3_hold"]="held",["4_hold"]="held",["1_single_long"]="held",["2_single_long"]="held",["3_single_long"]="held",["4_single_long"]="held"}D.configure=t({o.CLUSTER_ON_OFF,o.CLUSTER_LEVEL_CONTROL,z},4)A.zcl_clusters={o.battery{endpoint=1,minimum_interval=3600,maximum_interval=7200,reportable_change=2,from_device=X},Y()}A.standard_command_action_resolver=aC
A.standard_action_button_events={single="pushed",double="double",long="held"}A.configure=m(1)A.device_variants={{manufacturer="eWeLink",model="WB01",endpoint=1,server_clusters={1026,1029,1},absent_server_clusters={1280},definition=aT.create()}}A.auxiliary_profiles={"rpt-sxh"}O.zcl_clusters={o.cluster_attribute(o.CLUSTER_POWER_CONFIGURATION,o.ATTR_BATTERY_PERCENTAGE_REMAINING,{name="battery",endpoint=1,emit=aO.battery(),scale=2})}O.standard_command_action_resolver=aD
O.standard_action_button_events={on_l1="up",on_l2="up",on_l3="up",on_l4="up",off_l1="down",off_l2="down",off_l3="down",off_l4="down",brightness_move_up_l1="up_hold",brightness_move_up_l2="up_hold",brightness_move_up_l3="up_hold",brightness_move_up_l4="up_hold",brightness_move_down_l1="down_hold",brightness_move_down_l2="down_hold",brightness_move_down_l3="down_hold",brightness_move_down_l4="down_hold"}I.zcl_clusters={o.cluster_attribute(o.CLUSTER_POWER_CONFIGURATION,o.ATTR_BATTERY_PERCENTAGE_REMAINING,{name="battery",endpoint=1,emit=aO.battery(),scale=2})}I.standard_command_action_resolver=J
I.standard_action_button_events={up_press="up",down_press="down",up_hold="up_hold",down_hold="down_hold"}
o.register_cluster_command_handler(C,0,function(b,bA,B)
if bA.standard_command_action_resolver~=J then
return
end
local f,j=J(B,C,0,B.address_header.src_endpoint.value,b)local aM=f and I.standard_action_button_events[f]or nil
local aB=aM and W[aM]or nil
if not bk(aB)then
return
end
if type(b.supports_capability_by_id)=="function"and
not b:supports_capability_by_id(h.button.ID,j)then
return
end
b:emit_component_event({id=j},aB{state_change=true})o.schedule_battery_refresh_after_button(b)
end)
n.standard_command_action_resolver=ad
n.remote_action_emit_name="shellyRcAction"n.standard_action_metadata_emit_names={action_group="shellyRcGroup",action_level="shellyRcLevel",action_rate="shellyRcRate",action_step_size="shellyRcStep",action_transition_time="shellyRcTransition"}n.group_component_map={[0]="main",[1]="button2",[2]="button3",[3]="button4"}n.standard_action_button_events={on="up",off="down",brightness_step_up="up_hold",brightness_step_down="down_hold"}
n.configure=function(P,b)
for _,k in pairs(b.zigbee_endpoints)do
for _,F in ipairs(k.client_clusters or{})do
if F==o.CLUSTER_ON_OFF or F==o.CLUSTER_LEVEL_CONTROL then
o.bind_cluster(b,F,P.environment_info.hub_zigbee_eui,k.id)end
end
end
for bv=0,3 do
P:add_hub_to_zigbee_group(bv)end
end
local function R(w,_,aX)
if aX.raw_value~=255 then return w end
end
local function L(aE,aU,T)
local aQ
if T>1 then
aQ={}for k=1,T do aQ[x(k)]=k end
end
return{profile=aE,advanced_remote=true,magic_packet=false,initial_custom_state_query=false,remote_action_emit_name=aU.."Action",standard_action_metadata_emit_names={action_group=aU.."Group"},component_to_endpoint_map=aQ,
standard_command_action_resolver=function(rx,F,bm,k,b)
if T>1 and(k<1 or k>T)then return nil,nil,true end
local f
if F==o.CLUSTER_ON_OFF then
f=({[0]="off",[1]="on",[2]="toggle",[64]="off"})[bm]elseif F==o.CLUSTER_WINDOW_COVERING then
f=({[0]="open",[1]="close",[2]="stop"})[bm]end
if f and s(b,rx,"__somfy_ysia_transactions")then return nil,nil,true end
return f,T>1 and x(k)or"main",true
end,
configure=function(P,b)
for _,k in pairs(b.zigbee_endpoints)do
if T==1 or(k.id>=1 and k.id<=T)then
for _,F in ipairs(k.client_clusters or{})do
if F==o.CLUSTER_ON_OFF or F==o.CLUSTER_WINDOW_COVERING then
o.bind_cluster(b,F,P.environment_info.hub_zigbee_eui,k.id)end
end
end
end
end,
parent_refresh=function(b)
for _,bs in ipairs{33,32}do
pcall(o.read_attribute,b,1,bs,b:get_endpoint(1))end
end,
zcl_clusters={o.battery{read_only=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,from_device=R}}}
end
local bx,bt,br=L("buttons-ysia-one","ysiaOne",1),L("buttons-ysia-five","ysiaFive",5),L("buttons-situo-four","situoFour",4)for _,bE in ipairs{{n,"shellyRcIdentify","shelly_rc"},{v,"shellyToughIdentify","shelly_tough"}}do
local y,capability,aU=table.unpack(bE)local bi=aU.."_identify"y.magic_packet,y.initial_custom_state_query=false,false
y.zcl_clusters={o.battery{read_only=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,from_device=R}}y.protocol_writers={[bi]=ah.identify}y.capability_commands={{capability_id="concertmirror08464."..capability,command_name="identify",mapping_name=bi,value=3},{capability_id="concertmirror08464."..capability,command_name="setIdentifyTime",argument_name="identifyTime",mapping_name=bi}}end
a(aV,c.create_fingerprints("TS004F",{"_TZ3000_g9g2xnch","_TZ3000_pcqjmcud"}))a(aI,c.create_fingerprints("TS004F",{"_TZ3000_nuombroo","_TZ3000_xabckq1v","_TZ3000_czuyt8lz","_TZ3000_0ht8dnxj","_TZ3000_b3mgfu0d","_TZ3000_11pg3ima","_TZ3000_et7afzxz","_TZ3000_pftj0i7z","_TZ3000_xffhmvhv"}))a(bg,c.create_fingerprints("TS004F",{"_TZ3000_r0o2dahu"}))a(bf,c.create_fingerprints("TS004F",{"_TZ3000_kjfzuycl","_TZ3000_ja5osu5g","_TZ3000_egvb1p2g","_TZ3000_lrfvzq1e","_TZ3000_kaflzta4","_TZ3000_wc3gjyp3","HOBEIAN:ZG-101ZL"}))a(M,c.create_fingerprints("TS004F",{"_TZ3000_rco1yzb1"}))a(as,{c.create_fingerprint("Slacky-DIY","TS0041-M001-SlD"),c.create_fingerprint("Slacky-DIY","TS0041-M002-SlD"),c.create_fingerprint("Slacky-DIY","TS0041-M005-SlD")})a(at,{c.create_fingerprint("Slacky-DIY","TS0042-z-SlD"),c.create_fingerprint("Slacky-DIY","TS0042-M003-SlD"),c.create_fingerprint("Slacky-DIY","TS0042-M006-SlD")})a(au,{c.create_fingerprint("Slacky-DIY","TS0044-z-SlD"),c.create_fingerprint("Slacky-DIY","TS0044-M004-SlD")})a(n,{c.create_fingerprint("Shelly","BLU Remote Control ZB")})a(v,{c.create_fingerprint("Shelly","BLU Button Tough 1 ZB")})a(D,{c.create_fingerprint("Shelly","BLU RC Button 4 ZB")})a(ao,{c.create_fingerprint("Shelly","1")})a(A,{c.create_fingerprint("eWeLink","CK-TLSR8656-SS5-01(7000)"),c.create_fingerprint("eWeLink","WB-01"),c.create_fingerprint("eWeLink","WB01"),c.create_fingerprint("eWeLink","SNZB-01"),c.create_fingerprint("SONOFF","CK-TLSR8656-SS5-01(7000)"),c.create_fingerprint("SONOFF","WB01"),c.create_fingerprint("SONOFF","WB-01"),c.create_fingerprint("SONOFF","SNZB-01")})a(O,{c.create_fingerprint("Namron","4512772")})a(I,{c.create_fingerprint("Namron AS","4512793")})a(aR,c.create_fingerprints("TS004F",{"_TZ3000_qja6nq5z","_TZ3000_402vrq2i","_TZ3000_4fjiwweb","_TZ3000_uri7ongn","_TZ3000_ixla93vd","_TZ3000_csflgqj2","_TZ3000_abrsvsou","_TZ3000_ugi8ky6u"}))a(aA,c.create_fingerprints("TS004F",{"_TZ3000_1fqpj6qz","_TZ3000_gwkzibhs"}))a(bx,{c.create_fingerprint("SOMFY","Ysia 1 Zigbee Europe"),c.create_fingerprint("SOMFY","Ysia 1 HP Zigbee"),c.create_fingerprint("SOMFY","Situo 1 Zigbee")})a(bt,{c.create_fingerprint("SOMFY","Ysia 5 HP Zigbee")})a(br,{c.create_fingerprint("SOMFY","Situo 4 Zigbee")})o.attach_reporting_capabilities(af,{{1,"rpt-top"},{2,"rpt-tew"},{3,"rpt-toe"},{4,"rpt-tnc"},{5,"rpt-tfs"},{6,"rpt-tfs"},{7,"rpt-tyq"},{8,"rpt-tom"},{9,"rpt-bii"},{10,"rpt-biz"},{11,"rpt-tom"},{13,"rpt-chu"},{16,"rpt-tnc"},{17,"rpt-teb"},{18,"rpt-ybg"},{19,"rpt-yab"},{20,"rpt-snl"}})return{id="zcl.controls.advanced",registrations=af}
