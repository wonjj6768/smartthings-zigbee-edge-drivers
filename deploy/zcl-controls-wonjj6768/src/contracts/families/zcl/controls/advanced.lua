local m,bf,b,S,bv,aX,h,bu,as,U,bl=require"protocol.zcl",require"contracts.helpers.ewelink_climate",require"contracts.helpers.family",require"contracts.helpers.zcl",require"contracts.helpers.shelly_gen4",require"capabilities.events.all",require"st.capabilities",require"runtime.capability_support".is_callable,require"st.zigbee.device_management",require"st.zigbee.data_types",require"st.zigbee.cluster_base"
local ao,c=b.definition_registry()local A,P,D,aT,l,ab,bi,aE=5,18,57348,85,"__namron_simplify_pending_press",{pushed=h.button.button.pushed,double=h.button.button.double,held=h.button.button.held,up=h.button.button.up,down=h.button.button.down,up_hold=h.button.button.up_hold,down_hold=h.button.button.down_hold},{[0]="hold",[1]="single",[2]="double",[3]="triple",[4]="quadruple",[5]="quintuple",[300]="N/A",[255]="release"},{single="pushed",double="double",hold="held"}




local function ak(bj)
if type(bj)~="number"then
return bj
end
local av=math.floor((((bj-2.0)/1.0)*100)+0.5)if av<0 then
return 0
end
if av>100 then
return 100
end
return av
end
local function W()
return m.cluster_attribute(m.CLUSTER_POWER_CONFIGURATION,m.ATTR_BATTERY_VOLTAGE,{name="battery",endpoint=1,emit=aX.battery(),scale=10,from_device=ak,read_on_configure=true})
end
local function af()
return m.cluster_attribute(m.CLUSTER_POWER_CONFIGURATION,m.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=aX.voltage(),scale=10})
end
local function ad(x,_,H)
if H.raw_value~=255 then return x end
end
local function ae()
return m.cluster_attribute(m.CLUSTER_POWER_CONFIGURATION,m.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=aX.voltage(),scale=10,data_type=U.Uint8,minimum_interval=3600,maximum_interval=7200,reportable_change=100,read_on_configure=true,read_only=true,from_device=ad})
end
local function aG(j)
return j==1 and"main"or("button"..tostring(j))
end
local function aY(a,k,f)
local aR=aE[f]local aJ=aR and ab[aR]or nil
if aJ==nil then
return
end
if type(a.supports_capability_by_id)=="function"and not a:supports_capability_by_id(h.button.ID,k)then
return
end
a:emit_component_event({id=k},aJ{state_change=true})m.schedule_battery_refresh_after_button(a)
end
local function aa(j)
local k=aG(j)return m.cluster_attribute(P,aT,{name="remote_action",endpoint=j,component=k,emit=aX.remote_action(),
from_device=function(x)
local f=bi[x]if f==nil then
return nil
end
return f.."_"..tostring(j)
end,
handler=function(a,f)
if type(f)~="string"then
return
end
aY(a,k,f:match"^([^_]+)")
end
})
end
local function ai(bm,L)
for j=1,L do
bm[#bm+1]=aa(j)end
end
local function u(bt,al)
return function(O,a)
for j=1,al do
for _,i in ipairs(bt)do
a:send(as.build_bind_request(a,i,O.environment_info.hub_zigbee_eui,j))end
end
end
end
local function n(al)
return u({m.CLUSTER_ON_OFF},al)
end
local function q(y,...)
local aF=y and y.body and y.body.zcl_body or nil
if type(aF)~="table"then
return nil
end
for _,bJ in ipairs{...}do
local x=aF[bJ]if type(x)=="table"and x.value~=nil then
return x.value
end
if x~=nil then
return x
end
end
return nil
end
local function s(p)
return p==1 and"main"or("button"..tostring(p))
end
local function aK(_,i,e)
if i~=m.CLUSTER_ON_OFF then
return nil,nil,true
end
local f=({[2]="single",[1]="double",[0]="long"})[e]return f,"main",true
end
local function aL(y,i,e,d)
if type(d)~="number"or d<1 or d>4 then
return nil,nil,true
end
local f
if i==m.CLUSTER_ON_OFF then
f=({[1]="on",[0]="off"})[e]elseif i==m.CLUSTER_LEVEL_CONTROL then
if e==1 or e==5 then
local bk=q(y,"move_mode","movemode","mode")f=bk==0 and"brightness_move_up"or bk==1 and"brightness_move_down"or nil
elseif e==3 or e==7 then
f="brightness_stop"end
end
if f==nil then
return nil,nil,true
end
return f.."_l"..tostring(d),s(d),true
end
local function N(y,i,e,d,a)
if i~=D or e~=0 or d~=1 then
return nil,nil,true
end
local aF=y and y.body and y.body.zcl_body or nil
local T=type(aF)=="table"and aF.body_bytes or nil
if type(T)~="string"or #T<2 then
return nil,nil,true
end
local v,aO=string.byte(T,#T-1),string.byte(T,#T)if v==nil or v<1 or v>6 then
return nil,nil,true
end
local bM,aW=math.floor((v+1)/2),v%2==1 and"up"or"down"local k=s(bM)if aO==0 then
if type(a)=="table"and type(a.set_field)=="function"then
a:set_field(l,v,{persist=false})end
return aW.."_press",k,true
end
if aO==1 then
local aq=type(a)=="table"and type(a.get_field)=="function"and
a:get_field(l)or nil
if aq==v and type(a)=="table"and type(a.set_field)=="function"then
a:set_field(l,nil,{persist=false})end
if aq==v then
return nil,k,true
end
if aq~=nil then
if type(a)=="table"and type(a.set_field)=="function"then
a:set_field(l,nil,{persist=false})end
return nil,k,true
end
return aW.."_press",k,true
end
if aO==2 then
if type(a)=="table"and type(a.set_field)=="function"then
a:set_field(l,nil,{persist=false})end
return aW.."_hold",k,true
end
return nil,k,true
end
local function t(a,rx,by)
by=by or"__shelly_blu_transactions"local I=rx.body.zcl_header
if I.frame_ctrl:is_mfg_specific_set()or I.frame_ctrl:is_direction_set()then return true end
local j,bd=rx.address_header.src_endpoint.value,I.seqno.value
if S.duplicate_transaction(a,j,bd,by)then return true end
a:set_field("__zcl_last_remote_action",nil,{persist=false})return false
end
local function ar(rx,i,e,d,a)
local ay={[1]="single",[2]="double",[3]="triple"}if i==m.CLUSTER_ON_OFF and e==2 then
if a and t(a,rx)then return nil,nil,true end
return ay[d],"main",true
end
if i==A and e==5 then
if a and t(a,rx)then return nil,nil,true end
local f=ay[d]return f and(f.."_long")or nil,"main",true
end
return nil,nil,true
end
local function an(rx,i,e,_,a)
local f
if i==m.CLUSTER_ON_OFF then
f=({[0]="off",[1]="on",[2]="toggle",[64]="off"})[e]elseif i==m.CLUSTER_LEVEL_CONTROL then
if e==0 or e==4 then f="brightness_move_to_level"elseif e==1 or e==5 then
f=q(rx,"move_mode","movemode")==1 and"brightness_move_down"or"brightness_move_up"elseif e==2 or e==6 then
f=q(rx,"step_mode","stepmode")==1 and"brightness_step_down"or"brightness_step_up"elseif e==3 or e==7 then f="brightness_stop"end
end
if f and t(a,rx)then return nil,nil,true end
return f,nil,true
end
local function at(y,i,e,d,a)
local p,action_suffix
if i==m.CLUSTER_ON_OFF then
if e==1 then
p=d==1 and 1 or d==2 and 3 or nil
elseif e==0 then
p=d==1 and 2 or d==2 and 4 or nil
elseif e==2 and d~=nil and d>=1 and d<=4 then
p=d
end
action_suffix="single"elseif i==m.CLUSTER_LEVEL_CONTROL and(e==2 or e==6)then
local aC=q(y,"step_mode","stepmode","mode")if d==1 then
p=aC==0 and 1 or aC==1 and 2 or nil
elseif d==2 then
p=aC==0 and 3 or aC==1 and 4 or nil
end
action_suffix="hold"elseif i==A and e==5 then
local bc=q(y,"sceneid","scene_id")if d~=nil and d>=1 and d<=4 then
p=d
end
action_suffix=({[1]="double",[2]="triple",[11]="single_long",[12]="double_long",[13]="triple_long"})[bc]end
if p==nil or action_suffix==nil then return nil,nil,true end
local I=y and y.body and y.body.zcl_header
local bd=I and I.seqno and I.seqno.value
if a and S.duplicate_transaction(a,d,bd,"__shelly_four_button_transactions")then
return"",s(p),true
end
if a then a:set_field("__zcl_last_remote_action",nil,{persist=false})end
return tostring(p).."_"..action_suffix,s(p),true
end
local function ax(y,i,e,d)
if d~=2 then
return nil,nil,true
end
if i==m.CLUSTER_ON_OFF then
return({[1]="input_1_on",[0]="input_1_off",[2]="input_1_toggle"})[e],"main",true
end
if i==A and e==5 then
local bc=q(y,"sceneid","scene_id")return({[1]="input_1_single",[2]="input_1_double",[3]="input_1_triple",[4]="input_1_hold",[5]="input_1_toggle",[11]="input_1_hold"})[bc],"main",true
end
return nil,nil,true
end
local function r(aM,L,bx)
local z={profile=aM,button_actions=bx and bx.button_actions or{"pushed","double","held"},advanced_remote=true,button_count=L,zcl_initial_writes={{name="operation_mode",value="event"}},zcl_clusters={m.tuya_magic_packet(),m.battery(),W(),m.operation_mode()}}for bJ,x in pairs(bx or{})do
z[bJ]=x
end
return z
end
local function g(aM,L,au)
local z={profile=aM,button_actions=au and au.button_actions or{"pushed","double","held"},advanced_remote=true,button_count=L,standard_action_endpoint_suffix=au and au.standard_action_endpoint_suffix==true,zcl_clusters={m.tuya_magic_packet(),m.battery(),W()}}if au and au.slacky_multistate==true then
ai(z.zcl_clusters,L)end
return z
end
local bp,aP=r("buttons-button-1-battery-operation-mode-remote-action",1,{unprefixed_remote_actions=true}),r("buttons-button-4-battery-voltage-operation-mode-remote-action",4)aP.zcl_clusters[#aP.zcl_clusters+1]=af()local bq,bh,ba=r("buttons-button-6-battery-operation-mode-remote-action",6),r("buttons-button-4-battery-operation-mode-remote-action",4),r("buttons-button-1-battery-operation-mode-remote-action",1,{knob_remote=true})
local function aQ(a,k,f,y)
if not a:supports_capability_by_id(h.knob.ID,k)then
return
end
local ah,aD,ac,am=q(y,"step_size","stepsize"),q(y,"transition_time","transtime"),{id=k},{state_change=true}if f=="brightness_step_up"or f=="brightness_step_down"then
if type(ah)=="number"then
a:emit_component_event(ac,h["concertmirror08464.tsfKnobStep"].stepSize(ah,am))a:emit_component_event(ac,h["concertmirror08464.tsfKnobBrightnessDelta"].brightnessDelta(f=="brightness_step_up"and ah or-ah,am))end
elseif f=="color_temperature_step_up"or f=="color_temperature_step_down"then
if type(ah)=="number"then
if ah>=0 and ah<=255 then
a:emit_component_event(ac,h["concertmirror08464.tsfKnobStep"].stepSize(ah,am))end
a:emit_component_event(ac,h["concertmirror08464.tsfKnobColorDelta"].colorDelta({value=f=="color_temperature_step_up"and ah or-ah,unit="mired"},am))end
elseif f=="hue_move"or f=="hue_down"or f=="hue_stop"then
local bL=q(y,"rate")if type(bL)=="number"then
a:emit_component_event(ac,h["concertmirror08464.tsfKnobRate"].rate(bL,am))end
end
if type(aD)=="number"then
a:emit_component_event(ac,h["concertmirror08464.tsfKnobTransition"].transitionTime({value=aD/10,unit="s"},am))end
local aI,ap=a.preferences or{},h.knob.rotateAmount
local K
if f=="rotate_left"or f=="rotate_right"then
K=tonumber(aI.knobEventStep)or 5
if f=="rotate_left"then K=-K end
elseif f=="brightness_step_up"or f=="brightness_step_down"then
if type(ah)~="number"then return end
K=ah*100/255
if f=="brightness_step_down"then K=-K end
elseif f=="color_temperature_step_up"or f=="color_temperature_step_down"then
if type(ah)~="number"then return end
ap=h.knob.heldRotateAmount
K=ah/(tonumber(aI.knobHeldMiredsPerPercent)or 10)if f=="color_temperature_step_down"then K=-K end
else
return
end
local bI,bR=({0.5,1,2})[tonumber(aI["stse.knobSensitivity"])]or 1,K<0 and-1 or 1

if K==0 then return end
K=bR*math.max(1,math.min(100,math.floor(math.abs(K)*bI+0.5)))a:emit_component_event({id=k},ap({value=K,unit="%"},{state_change=true}))
end
local function aj(a,aH)
local aN=aH=="event"a:emit_event(h.button.supportedButtonValues(aN and{"pushed","double","held"}or{"pushed","held"}))a:emit_event(h.knob.supportedAttributes(aN and{"rotateAmount"}or{"rotateAmount","heldRotateAmount"}))a:emit_event(h["concertmirror08464.tsfKnobAction"].supportedActions(aN and{"single","double","hold","rotate_left","rotate_right"}or{"toggle","brightness_step_up","brightness_step_down","color_temperature_step_up","color_temperature_step_down","hue_move","hue_down","hue_stop"}))
end
local function bb(a,H,G,aU,bQ)
local rx=H and H.zb_rx
local F,aF=rx and rx.address_header,rx and rx.body
local I=aF and aF.zcl_header
local bH,fc=I and I.cmd and I.cmd.value,I and I.frame_ctrl and I.frame_ctrl.value

if not F or(bH~=1 and bH~=10)or(fc~=8 and fc~=24)or I.mfg_code~=nil or H.mfg_code~=nil
or not F.src_endpoint or F.src_endpoint.value~=1
or not F.cluster or F.cluster.value~=G
or not F.profile or F.profile.value~=260
or not F.src_addr or F.src_addr.value~=a:get_short_address()then return end
local bz
for _,ag in ipairs(aF.zcl_body and aF.zcl_body.attr_records or{})do
if ag.attr_id and ag.attr_id.value==aU then
local br=ag.status and ag.status.value
if bz~=nil or(bH==1 and br~=0)or(br~=nil and br~=0)or not ag.data_type or ag.data_type.value~=bQ
or not ag.data or type(ag.data.value)~="number"then return end
bz=ag.data.value
end
end
return bz
end
local function be(x,a,H)
local aH=({[0]="command",[1]="event"})[x]if not aH or bb(a,H,6,32772,48)~=x then return end
a:set_field("__ts004f_observed_mode",aH,{persist=true})aj(a,aH)return aH
end
local C=r("buttons-ts004f-knob",1,{knob_remote=true,remote_action_handler=aQ,remote_action_emit_name="tsfKnobAction",standard_action_button_events={toggle="pushed",hue_move="held",hue_down="held"},
standard_command_action_resolver=function(rx,i,e,j,a)
local F=rx.address_header
if j~=1 or not F.src_addr or F.src_addr.value~=a:get_short_address()or not F.profile or F.profile.value~=260 then return nil,nil,true end
local bn={[m.CLUSTER_ON_OFF]={[2]=true},[m.CLUSTER_LEVEL_CONTROL]={[2]=true,[6]=true},[m.CLUSTER_COLOR_CONTROL]={[1]=true,[71]=true,[76]=true}}return nil,nil,not(bn[i]and bn[i][e])
end,
runtime_start=function(a)
local aH=a:get_field"__ts004f_observed_mode"if aH=="command"or aH=="event"then
aj(a,aH)else
a:emit_event(h.knob.supportedAttributes{"rotateAmount","heldRotateAmount"})end
end
})C.zcl_clusters[2]=m.battery{
from_device=function(av,a,H)
local bo=bb(a,H,1,33,32)if bo and bo>=0 and bo<=200 and av==bo/2 then return av end
end
}C.zcl_clusters[3]=m.cluster_attribute(1,32,{name="battery_voltage",endpoint=1,read_only=true,read_on_configure=true})C.zcl_clusters[4]=m.operation_mode{endpoint=1,read_on_configure=false,suppress_optimistic_state=true,emit=aX.tsfKnobMode(),from_device=be,
sender=function(a,_,x,H)
local bo=({command=0,event=1})[x]if bo==nil or(H.component_id or"main")~="main"then return false end
local bO=bl.write_attribute(a,U.ClusterId(6),U.AttributeId(32772),U.Enum8(bo))if a:send(bO:to_endpoint(1))==false then return false end
m.read_attribute(a,6,32772,1)return true
end
}local R,az,aA,aB,o,w,E=g("buttons-button-1-battery-remote-action",1,{button_actions={"pushed","double"}}),g("buttons-button-1-battery-remote-action",1,{slacky_multistate=true,standard_action_endpoint_suffix=true}),g("buttons-button-2-battery-remote-action",2,{slacky_multistate=true,standard_action_endpoint_suffix=true}),g("buttons-button-4-battery-remote-action",4,{slacky_multistate=true,standard_action_endpoint_suffix=true}),g("buttons-shelly-rc",4,{button_actions={"up","down","up_hold","down_hold"}}),g("buttons-shelly-tough",1,{button_actions={"pushed","double","pushed_3x","held"}}),g("buttons-button-4-battery-remote-action",4,{button_actions={"pushed","double","pushed_3x","held"}})local aw={profile="buttons-shelly-one-input",advanced_remote=true,button_count=1,button_actions={"pushed","double","pushed_3x","held"},unprefixed_remote_actions=true,standard_command_action_resolver=ax,standard_action_button_events={input_1_single="pushed",input_1_double="double",input_1_triple="pushed_3x",input_1_hold="held"},zcl_clusters={m.cluster_attribute(7,0,{name="shelly_one_switch_type",endpoint=2,emit=aX.shellyOneSwitchType(),
from_device=function(x)return({[0]="toggle",[1]="momentary"})[x]end,
to_device=function(x)return({toggle=0,momentary=1})[x]end,
data_type=U.Enum8,write_type=U.Enum8,read_on_configure=true,
sender=function(a,_,x)
local input_type=({toggle="switch",momentary="button"})[x]if input_type==nil then return false end
return bv.send_rpc_message(a,'{"id":1,"method":"Input.SetConfig","params":{"id":0,"config":{"type":"'..input_type ..'"}}}')
end
}),m.switch{endpoint=1,component="main",minimum_interval=0,maximum_interval=65000,read_on_configure=true}}}
aw.configure=function(O,a)
for _,i in ipairs{m.CLUSTER_ON_OFF,A}do
a:send(as.build_bind_request(a,i,O.environment_info.hub_zigbee_eui,2))end
end
local B,V,M=g("buttons-ewelink-button-1-battery-voltage-remote-action",1,{button_actions={"pushed","double","held"}}),g("buttons-button-4-battery-remote-action",4,{button_actions={"up","down","up_hold","down_hold"}}),g("buttons-button-3-battery",3,{button_actions={"up","down","up_hold","down_hold"}})bp.configure=n(1)aP.configure=n(4)bq.configure=n(6)bh.configure=n(1)ba.configure=n(1)C.zcl_initial_writes=nil
C.zcl_configure=false
local bD=n(1)
C.configure=function(O,a)
m.start_configuration(a,C.zcl_clusters)m.send_named_command(a,C.zcl_clusters,"operation_mode","event",{endpoint=1,component_id="main"})m.read_attribute(a,57345,53265,1)bD(O,a)
end
R.configure=n(1)local J={P,m.CLUSTER_ON_OFF,m.CLUSTER_LEVEL_CONTROL,m.CLUSTER_COLOR_CONTROL,A}az.configure=u(J,1)aA.configure=u(J,2)aB.configure=u(J,4)w.standard_command_action_resolver=ar
w.remote_action_emit_name="shellyToughAction"w.standard_action_button_events={single="pushed",double="double",triple="pushed_3x",single_long="held",double_long="held",triple_long="held"}
w.configure=function(O,a)
for _,j in pairs(a.zigbee_endpoints)do
for _,G in ipairs{m.CLUSTER_ON_OFF,A}do
m.bind_cluster(a,G,O.environment_info.hub_zigbee_eui,j.id)end
end
end
E.zcl_clusters={m.battery()}E.standard_command_action_resolver=at
E.standard_action_button_events={["1_single"]="pushed",["2_single"]="pushed",["3_single"]="pushed",["4_single"]="pushed",["1_double"]="double",["2_double"]="double",["3_double"]="double",["4_double"]="double",["1_triple"]="pushed_3x",["2_triple"]="pushed_3x",["3_triple"]="pushed_3x",["4_triple"]="pushed_3x",["1_hold"]="held",["2_hold"]="held",["3_hold"]="held",["4_hold"]="held",["1_single_long"]="held",["2_single_long"]="held",["3_single_long"]="held",["4_single_long"]="held"}E.configure=u({m.CLUSTER_ON_OFF,m.CLUSTER_LEVEL_CONTROL,A},4)B.zcl_clusters={m.battery{endpoint=1,minimum_interval=3600,maximum_interval=7200,reportable_change=2,from_device=ad},ae()}B.standard_command_action_resolver=aK
B.standard_action_button_events={single="pushed",double="double",long="held"}B.configure=n(1)B.device_variants={{manufacturer="eWeLink",model="WB01",endpoint=1,server_clusters={1026,1029,1},absent_server_clusters={1280},definition=bf.create()}}B.auxiliary_profiles={"rpt-sxh"}V.zcl_clusters={m.cluster_attribute(m.CLUSTER_POWER_CONFIGURATION,m.ATTR_BATTERY_PERCENTAGE_REMAINING,{name="battery",endpoint=1,emit=aX.battery(),scale=2})}V.standard_command_action_resolver=aL
V.standard_action_button_events={on_l1="up",on_l2="up",on_l3="up",on_l4="up",off_l1="down",off_l2="down",off_l3="down",off_l4="down",brightness_move_up_l1="up_hold",brightness_move_up_l2="up_hold",brightness_move_up_l3="up_hold",brightness_move_up_l4="up_hold",brightness_move_down_l1="down_hold",brightness_move_down_l2="down_hold",brightness_move_down_l3="down_hold",brightness_move_down_l4="down_hold"}M.zcl_clusters={m.cluster_attribute(m.CLUSTER_POWER_CONFIGURATION,m.ATTR_BATTERY_PERCENTAGE_REMAINING,{name="battery",endpoint=1,emit=aX.battery(),scale=2})}M.standard_command_action_resolver=N
M.standard_action_button_events={up_press="up",down_press="down",up_hold="up_hold",down_hold="down_hold"}
m.register_cluster_command_handler(D,0,function(a,bK,y)
if bK.standard_command_action_resolver~=N then
return
end
local f,k=N(y,D,0,y.address_header.src_endpoint.value,a)local aV=f and M.standard_action_button_events[f]or nil
local aJ=aV and ab[aV]or nil
if not bu(aJ)then
return
end
if type(a.supports_capability_by_id)=="function"and
not a:supports_capability_by_id(h.button.ID,k)then
return
end
a:emit_component_event({id=k},aJ{state_change=true})m.schedule_battery_refresh_after_button(a)
end)
o.standard_command_action_resolver=an
o.remote_action_emit_name="shellyRcAction"o.standard_action_metadata_emit_names={action_group="shellyRcGroup",action_level="shellyRcLevel",action_rate="shellyRcRate",action_step_size="shellyRcStep",action_transition_time="shellyRcTransition"}o.group_component_map={[0]="main",[1]="button2",[2]="button3",[3]="button4"}o.standard_action_button_events={on="up",off="down",brightness_step_up="up_hold",brightness_step_down="down_hold"}
o.configure=function(O,a)
for _,j in pairs(a.zigbee_endpoints)do
for _,G in ipairs(j.client_clusters or{})do
if G==m.CLUSTER_ON_OFF or G==m.CLUSTER_LEVEL_CONTROL then
m.bind_cluster(a,G,O.environment_info.hub_zigbee_eui,j.id)end
end
end
for bF=0,3 do
O:add_hub_to_zigbee_group(bF)end
end
local function X(x,_,H)
if H.raw_value~=255 then return x end
end
local function Q(aM,bg,Z)
local aZ
if Z>1 then
aZ={}for j=1,Z do aZ[s(j)]=j end
end
return{profile=aM,advanced_remote=true,magic_packet=false,initial_custom_state_query=false,remote_action_emit_name=bg.."Action",standard_action_metadata_emit_names={action_group=bg.."Group"},component_to_endpoint_map=aZ,
standard_command_action_resolver=function(rx,G,bw,j,a)
if Z>1 and(j<1 or j>Z)then return nil,nil,true end
local f
if G==m.CLUSTER_ON_OFF then
f=({[0]="off",[1]="on",[2]="toggle",[64]="off"})[bw]elseif G==m.CLUSTER_WINDOW_COVERING then
f=({[0]="open",[1]="close",[2]="stop"})[bw]end
if f and t(a,rx,"__somfy_ysia_transactions")then return nil,nil,true end
return f,Z>1 and s(j)or"main",true
end,
configure=function(O,a)
for _,j in pairs(a.zigbee_endpoints)do
if Z==1 or(j.id>=1 and j.id<=Z)then
for _,G in ipairs(j.client_clusters or{})do
if G==m.CLUSTER_ON_OFF or G==m.CLUSTER_WINDOW_COVERING then
m.bind_cluster(a,G,O.environment_info.hub_zigbee_eui,j.id)end
end
end
end
end,
parent_refresh=function(a)
for _,aU in ipairs{33,32}do
pcall(m.read_attribute,a,1,aU,a:get_endpoint(1))end
end,
zcl_clusters={m.battery{read_only=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,from_device=X}}}
end
local bG,bE,bB=Q("buttons-ysia-one","ysiaOne",1),Q("buttons-ysia-five","ysiaFive",5),Q("buttons-situo-four","situoFour",4)for _,bP in ipairs{{o,"shellyRcIdentify","shelly_rc"},{w,"shellyToughIdentify","shelly_tough"}}do
local z,capability,bg=table.unpack(bP)local bs=bg.."_identify"z.magic_packet,z.initial_custom_state_query=false,false
z.zcl_clusters={m.battery{read_only=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,from_device=X}}z.protocol_writers={[bs]=S.identify}z.capability_commands={{capability_id="concertmirror08464."..capability,command_name="identify",mapping_name=bs,value=3},{capability_id="concertmirror08464."..capability,command_name="setIdentifyTime",argument_name="identifyTime",mapping_name=bs}}end
c(bh,b.create_fingerprints("TS004F",{"_TZ3000_g9g2xnch","_TZ3000_pcqjmcud"}))c(aP,b.create_fingerprints("TS004F",{"_TZ3000_nuombroo","_TZ3000_xabckq1v","_TZ3000_czuyt8lz","_TZ3000_0ht8dnxj","_TZ3000_b3mgfu0d","_TZ3000_11pg3ima","_TZ3000_et7afzxz","_TZ3000_pftj0i7z","_TZ3000_xffhmvhv"}))c(bq,b.create_fingerprints("TS004F",{"_TZ3000_r0o2dahu"}))c(bp,b.create_fingerprints("TS004F",{"_TZ3000_kjfzuycl","_TZ3000_ja5osu5g","_TZ3000_egvb1p2g","_TZ3000_lrfvzq1e","_TZ3000_kaflzta4","_TZ3000_wc3gjyp3","HOBEIAN:ZG-101ZL"}))c(R,b.create_fingerprints("TS004F",{"_TZ3000_rco1yzb1"}))c(az,{b.create_fingerprint("Slacky-DIY","TS0041-M001-SlD"),b.create_fingerprint("Slacky-DIY","TS0041-M002-SlD"),b.create_fingerprint("Slacky-DIY","TS0041-M005-SlD")})c(aA,{b.create_fingerprint("Slacky-DIY","TS0042-z-SlD"),b.create_fingerprint("Slacky-DIY","TS0042-M003-SlD"),b.create_fingerprint("Slacky-DIY","TS0042-M006-SlD")})c(aB,{b.create_fingerprint("Slacky-DIY","TS0044-z-SlD"),b.create_fingerprint("Slacky-DIY","TS0044-M004-SlD")})c(o,{b.create_fingerprint("Shelly","BLU Remote Control ZB")})c(w,{b.create_fingerprint("Shelly","BLU Button Tough 1 ZB")})c(E,{b.create_fingerprint("Shelly","BLU RC Button 4 ZB"),b.create_fingerprint("Shelly","BLU Wall Switch 4 ZB")})c(aw,{b.create_fingerprint("Shelly","1")})c(B,{b.create_fingerprint("eWeLink","CK-TLSR8656-SS5-01(7000)"),b.create_fingerprint("eWeLink","WB-01"),b.create_fingerprint("eWeLink","WB01"),b.create_fingerprint("eWeLink","SNZB-01"),b.create_fingerprint("SONOFF","CK-TLSR8656-SS5-01(7000)"),b.create_fingerprint("SONOFF","WB01"),b.create_fingerprint("SONOFF","WB-01"),b.create_fingerprint("SONOFF","SNZB-01")})c(V,{b.create_fingerprint("Namron","4512772")})c(M,{b.create_fingerprint("Namron AS","4512793")})c(ba,b.create_fingerprints("TS004F",{"_TZ3000_qja6nq5z","_TZ3000_402vrq2i","_TZ3000_4fjiwweb","_TZ3000_uri7ongn","_TZ3000_ixla93vd","_TZ3000_csflgqj2","_TZ3000_abrsvsou","_TZ3000_ugi8ky6u"}))c(C,{b.create_fingerprint("_TZ3000_1fqpj6qz","TS004F"),b.create_fingerprint("_TZ3000_gwkzibhs","TS004F"),b.create_fingerprint("HYSYIOT","HS101Z_D_1"),b.create_fingerprint("HYSYIOT","HS101ZD")})c(bG,{b.create_fingerprint("SOMFY","Ysia 1 Zigbee Europe"),b.create_fingerprint("SOMFY","Ysia 1 HP Zigbee"),b.create_fingerprint("SOMFY","Situo 1 Zigbee")})c(bE,{b.create_fingerprint("SOMFY","Ysia 5 HP Zigbee")})c(bB,{b.create_fingerprint("SOMFY","Situo 4 Zigbee")})m.attach_reporting_capabilities(ao,{{1,"rpt-top"},{2,"rpt-tew"},{3,"rpt-toe"},{4,"rpt-tnc"},{5,"rpt-tfs"},{6,"rpt-tfs"},{7,"rpt-tyq"},{8,"rpt-tom"},{9,"rpt-bii"},{10,"rpt-biz"},{11,"rpt-tom"},{12,"rpt-znw"},{13,"rpt-chu"},{16,"rpt-tnc"},{17,"rpt-teb"},{18,"rpt-ybg"},{19,"rpt-yab"},{20,"rpt-snl"}})return{id="zcl.controls.advanced",registrations=ao}
