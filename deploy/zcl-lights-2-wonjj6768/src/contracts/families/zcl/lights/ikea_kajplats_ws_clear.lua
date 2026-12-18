local Z,g,J,U,E,m,Q,av=require"contracts.helpers.family",require"contracts.helpers.kajplats_clear",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"log"local R,ap=Z.definition_registry()local O,u,k,l,af,p,z,n=1,6,8,768,3,15,17,"kaj_clear_"


local function x(a,cluster,attr)
return J.read_attribute(a,cluster,attr,O)
end
local function tx(a,cluster,f,i)
if i==nil or f==nil then return false end
local aC=J.send_raw_cluster_command(a,cluster,f,i,O)if aC==false then return false end
av.info(string.format("KAJPLATS EP1 TX %04x/%02x length %d",cluster,f,#i))return true
end
local function D(a,cluster,attr,y,t)
if t==nil then return false end
local au=Q.write_attribute(a,m.ClusterId(cluster),m.AttributeId(attr),y(t)):to_endpoint(O)if a:send(au)==false then return false end
x(a,cluster,attr)return true
end
local function ah(Y,cluster)
if not Y or Y.address_header.src_endpoint.value~=O or Y.address_header.profile.value~=260
or Y.address_header.cluster.value~=cluster then return false end
local h=Y.body.zcl_header
return h~=nil and(h.frame_ctrl.value&15)==8
end
local function F(I,y)
return(not I.status or I.status.value==0)and I.data_type
and I.data_type.value==y and I.data and I.data.ID==y
end
local function r(cluster,attr,y,al)
return function(t,a,H)
local Y=H and H.zb_rx
if not ah(Y,cluster)then return end
local aq=Y.body.zcl_header.cmd.value
if aq~=1 and aq~=10 then return end
for _,G in ipairs(Y.body.zcl_body.attr_records or{})do
if G.attr_id.value==attr and G.data==H.typed_value and F(G,y)then
if y==24 then return al(G.data.value,a)end
return al(t,a)end
end
end
end
local function q(a)
x(a,u,0)x(a,k,0)
end
local function P(a)
x(a,l,7)x(a,l,8)
end
local function L(a,kind,o,ao)
local key=n..kind .."_timer"local as=a:get_field(key)if as then a.thread:cancel_timer(as)end
a:set_field(key,a.thread:call_with_delay(o,function()
a:set_field(key,nil)ao(a)
end,"KAJPLATS "..kind .." observed readback"))
end
local function V(cluster,attr)
return n..cluster.."_"..attr
end
local function ae(a,key,c)
a:set_field(key,nil)if c.timer then a.thread:cancel_timer(c.timer)end
end
local function S(a,cluster,attr,c)
local key,ay=V(cluster,attr),Q.read_attribute(a,m.ClusterId(cluster),m.AttributeId(attr)):to_endpoint(O)c.seqno=(a:get_field(n.."sequence")or 0)%255+1
a:set_field(n.."sequence",c.seqno)ay.body.zcl_header.seqno=m.Uint8(c.seqno)a:set_field(key,c)
c.timer=a.thread:call_with_delay(10,function()
if a:get_field(key)==c then
a:set_field(key,nil)av.info("KAJPLATS timed out "..key)end
end,"KAJPLATS pending read")
if a:send(ay)==false then ae(a,key,c);return false end
return true
end
local function C(cluster,ak)
return function(a,_,value)
if value~="on"and value~="off"then return false end
local c,aw=a:get_field(V(cluster,p)),value=="on"and ak or 0
if c then
c.mask=c.mask|ak
c.bits=(c.bits&~ak)|aw
return true
end
return S(a,cluster,p,{mask=ak,bits=aw})
end
end
local function j(a)
local key=V(k,z)local c=a:get_field(key)if c then ae(a,key,c)end
end
local function B(a,value,s,K)
local i=g.level(value,s,K)if not i then return false end
j(a)if not tx(a,k,K and 0 or 4,i)then return false end
if not K then
if value==0 and a:get_field(n.."power")==true then
a:set_field(n.."before_off",a:get_field(n.."level"))end
a:set_field(n.."off_transition",value==0 or nil)end
L(a,"level",(s or 0)+0.5,q)return true
end
local function ai(a,s)
if s==nil and not a:get_field(n.."off_transition")then
j(a)if not tx(a,u,1,"")then return false end
q(a)return true
end
if s~=nil and not g.transition(s)then return false end
local c=a:get_field(V(k,z))if c then c.seconds=s or 0;return true end
return S(a,k,z,{seconds=s or 0})
end
local function N(a,c,t)
if t==0 or t==255 then
t=a:get_field(n.."before_off")or a:get_field(n.."level")or 254
end
if t==0 then t=1 end
return B(a,t,c.seconds,false)
end
local function ad(a,Y)
local cluster=Y.address_header.cluster.value
if(cluster~=k and cluster~=l)or not ah(Y,cluster)then return end
local h,an=Y.body.zcl_header,Y.body.zcl_body
for _,attr in ipairs{p,z}do
local key=V(cluster,attr)local c=a:get_field(key)if c and h.seqno and h.seqno.value==c.seqno then
if h.cmd.value==11 and an.cmd.value==0 and an.status.value~=0 then
ae(a,key,c)av.info("KAJPLATS read rejected "..key)elseif h.cmd.value==1 then
for _,G in ipairs(an.attr_records or{})do
if G.attr_id.value==attr then
ae(a,key,c)if attr==p and F(G,24)and g.integer(G.data.value,0,255)then
D(a,cluster,p,m.Bitmap8,(G.data.value&~c.mask)|c.bits)elseif attr==z then
if F(G,32)and g.integer(G.data.value,0,255)then
N(a,c,G.data.value)elseif G.status and G.status.value==134 then
N(a,c,255)end
end
break
end
end
end
end
end
end
local function aj(a,_,value)
if value==true or value=="on"then return ai(a)end
if value~=false and value~="off"then return false end
j(a)if not tx(a,u,0,"")then return false end
a:set_field(n.."off_transition",nil)x(a,u,0)return true
end
local function M(a,value,o)
if not tx(a,l,10,g.cct(value,o))then return false end
L(a,"cct",(o or 0)+0.1,P)return true
end
local function W(am)
return function(a,value)
local aq,i=g.level_move(value,am)if not i then return false end
j(a)if not tx(a,k,aq,i)then return false end
if value==0 then L(a,"level",0.5,q)end
return true
end
end
local function X(am)
return function(a,value,f)
local o=f.args.transition
local i=g.level_step(value,o)if not i then return false end
j(a)if not tx(a,k,am and 6 or 2,i)then return false end
L(a,"level",(o or 0)+0.5,q)return true
end
end
local function T(a,i,aD)
if not tx(a,l,75,i)then return false end
if aD then L(a,"cct",0.1,P)end
return true
end
local function ag(t,ak)
if g.integer(t,0,255)then return t&ak~=0 and"on"or"off"end
end
local function ab(t,a)
if t==true or t==false or t==0 or t==1 then
local on=t==1 or t==true
a:set_field(n.."power",on)return on
end
end
local function aa(t,a)
local ar=g.level_from(t)if ar~=nil then a:set_field(n.."level",t)end
return ar
end
local aA={profile="lights-ikea-kajplats-ws-clear",component_to_endpoint_map={main=O},color_temperature_range={minimum=2203,maximum=6536},auto_on_before_light_command=false,initial_custom_state_query=false,zigbee_message_handler=ad,capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",argument_name="button",mapping_name="kaj_clear_toggle"},{capability_id="concertmirror08464.kajClearPowerOn",command_name="setPowerOn",argument_name="powerOn",mapping_name="kaj_clear_power_on"},{capability_id="concertmirror08464.kajClearStartupLevel",command_name="setStartupLevel",argument_name="startupLevel",mapping_name="kaj_clear_startup_level"},{capability_id="concertmirror08464.kajClearStartupLevel",command_name="useMinimum",value=0,mapping_name="kaj_clear_level_minimum"},{capability_id="concertmirror08464.kajClearStartupLevel",command_name="usePrevious",value=255,mapping_name="kaj_clear_level_previous"},{capability_id="concertmirror08464.kajClearStartupMired",command_name="setStartupMired",argument_name="startupMired",mapping_name="kaj_clear_startup_mired"},{capability_id="concertmirror08464.kajClearStartupMired",command_name="usePrevious",value=65535,mapping_name="kaj_clear_mired_previous"},{capability_id="concertmirror08464.kajClearStartupMired",command_name="setPreset",argument_name="preset",mapping_name="kaj_clear_startup_preset"},{capability_id="concertmirror08464.kajClearTransition",command_name="setTransition",argument_name="transition",mapping_name="kaj_clear_transition"},{capability_id="concertmirror08464.kajClearLevelIfOff",command_name="setLevelIfOff",argument_name="levelIfOff",mapping_name="kaj_clear_level_if_off"},{capability_id="concertmirror08464.kajClearDimToWarm",command_name="setDimToWarm",argument_name="dimToWarm",mapping_name="kaj_clear_dim_to_warm"},{capability_id="concertmirror08464.kajClearColorIfOff",command_name="setColorIfOff",argument_name="colorIfOff",mapping_name="kaj_clear_color_if_off"},{capability_id="concertmirror08464.kajClearIdentify",command_name="identify",value=3,mapping_name="kaj_clear_identify"},{capability_id="concertmirror08464.kajClearIdentify",command_name="identifyFor",argument_name="duration",mapping_name="kaj_clear_identify"},{capability_id="concertmirror08464.kajClearEffect",command_name="triggerEffect",argument_name="effect",mapping_name="kaj_clear_effect"},{capability_id="concertmirror08464.kajClearTimedOn",command_name="turnOnFor",argument_name="onTime",mapping_name="kaj_clear_timed_on"},{capability_id="concertmirror08464.kajClearTimedOn",command_name="waitAfterOff",argument_name="offWaitTime",mapping_name="kaj_clear_off_wait"},{capability_id="concertmirror08464.kajClearRawLevel",command_name="setBrightness",argument_name="brightness",mapping_name="kaj_clear_raw_level"},{capability_id="concertmirror08464.kajClearRawLevel",command_name="keepPower",argument_name="brightness",mapping_name="kaj_clear_keep_power"},{capability_id="concertmirror08464.kajClearRawLevel",command_name="fadeOn",argument_name="transition",mapping_name="kaj_clear_fade_on"},{capability_id="concertmirror08464.kajClearRawLevel",command_name="fadeOff",argument_name="transition",mapping_name="kaj_clear_fade_off"},{capability_id="concertmirror08464.kajClearLevelMove",command_name="move",argument_name="rate",mapping_name="kaj_clear_move"},{capability_id="concertmirror08464.kajClearLevelMove",command_name="moveWithPower",argument_name="rate",mapping_name="kaj_clear_move_power"},{capability_id="concertmirror08464.kajClearLevelMove",command_name="stop",value=0,mapping_name="kaj_clear_move"},{capability_id="concertmirror08464.kajClearLevelStep",command_name="step",argument_name="step",mapping_name="kaj_clear_step"},{capability_id="concertmirror08464.kajClearLevelStep",command_name="stepWithPower",argument_name="step",mapping_name="kaj_clear_step_power"},{capability_id="concertmirror08464.kajClearMired",command_name="setMired",argument_name="mired",mapping_name="kaj_clear_mired"},{capability_id="concertmirror08464.kajClearMired",command_name="setPercent",argument_name="percent",mapping_name="kaj_clear_mired_percent"},{capability_id="concertmirror08464.kajClearMired",command_name="setPreset",argument_name="preset",mapping_name="kaj_clear_mired_preset"},{capability_id="concertmirror08464.kajClearMiredMove",command_name="move",argument_name="rate",mapping_name="kaj_clear_mired_move"},{capability_id="concertmirror08464.kajClearMiredMove",command_name="moveLegacy",argument_name="direction",mapping_name="kaj_clear_mired_legacy"},{capability_id="concertmirror08464.kajClearMiredMove",command_name="stop",value=0,mapping_name="kaj_clear_mired_stop"},{capability_id="concertmirror08464.kajClearMiredStep",command_name="step",argument_name="step",mapping_name="kaj_clear_mired_step"}},zcl_clusters={J.switch{endpoint=O,configure_reporting=false,suppress_optimistic_state=true,sender=aj,from_device=r(u,0,16,ab)},J.level{endpoint=O,configure_reporting=false,suppress_optimistic_state=true,
sender=function(a,_,value,H)
local o=H.transition_time
if o~=nil and not g.integer(o,0,6553)then return false end
return B(a,g.percent(value),o,false)
end,from_device=r(k,0,32,aa)},
J.color_temperature{endpoint=O,configure_reporting=false,suppress_optimistic_state=true,
sender=function(a,_,value)return M(a,g.mired(value))end,
from_device=r(l,7,33,g.kelvin)},J.cluster_attribute(l,8,{name="kaj_clear_color_mode",endpoint=O,read_only=true,
data_type=m.Enum8,from_device=r(l,8,48,function(t)
return({[0]="color",[1]="color",[2]="colorTemperature"})[t]
end),
handler=function(a,aB)
a:emit_component_event({id="main"},E.colorMode.colorMode(aB))
end}),
J.cluster_attribute(u,16387,{name="kaj_clear_power_on",endpoint=O,suppress_optimistic_state=true,data_type=m.Enum8,emit=U.kajClearPowerOn(),from_device=r(u,16387,48,g.power_from),
sender=function(a,_,value)
return D(a,u,16387,m.Enum8,g.power_to(value))
end}),
J.cluster_attribute(k,16384,{name="kaj_clear_startup_level",endpoint=O,suppress_optimistic_state=true,data_type=m.Uint8,emit=U.kajClearStartupLevel(),
from_device=r(k,16384,32,function(v)if g.integer(v,0,255)then return v end end),
sender=function(a,_,value)
return g.integer(value,1,254)and D(a,k,16384,m.Uint8,value)
end}),
J.cluster_attribute(l,16400,{name="kaj_clear_startup_mired",endpoint=O,suppress_optimistic_state=true,data_type=m.Uint16,emit=U.kajClearStartupMired(),from_device=r(l,16400,33,g.startup_mired),
sender=function(a,_,value)
return g.integer(value,153,454)and D(a,l,16400,m.Uint16,value)
end}),
J.cluster_attribute(k,16,{name="kaj_clear_transition",endpoint=O,suppress_optimistic_state=true,data_type=m.Uint16,emit=U.kajClearTransition(),
from_device=r(k,16,33,function(v)if g.integer(v,0,65535)then return v/10 end end),
sender=function(a,_,value)
return D(a,k,16,m.Uint16,g.transition(value))
end}),
J.cluster_attribute(k,p,{name="kaj_clear_level_if_off",endpoint=O,suppress_optimistic_state=true,data_type=m.Bitmap8,emit=U.kajClearLevelIfOff(),
from_device=r(k,p,24,function(v)return ag(v,1)end),
sender=C(k,1)}),J.cluster_attribute(k,p,{name="kaj_clear_dim_to_warm",endpoint=O,suppress_optimistic_state=true,data_type=m.Bitmap8,emit=U.kajClearDimToWarm(),
from_device=r(k,p,24,function(v)return ag(v,2)end),
sender=C(k,2)}),J.cluster_attribute(l,p,{name="kaj_clear_color_if_off",endpoint=O,suppress_optimistic_state=true,data_type=m.Bitmap8,emit=U.kajClearColorIfOff(),
from_device=r(l,p,24,function(v)return ag(v,1)end),
sender=C(l,1)})},protocol_writers={
kaj_clear_toggle=function(a,value)
if value~="powerToggle"then return false end
j(a)if not tx(a,u,2,"")then return false end
a:set_field(n.."off_transition",nil)q(a)return true
end,
kaj_clear_timed_on=function(a,value,f)
local i=g.timed(value,f.args.offWaitTime)if not i then return false end
j(a)if not tx(a,u,66,i)then return false end
a:set_field(n.."off_transition",nil)x(a,u,0)
if value>0 then L(a,"timed",value+0.1,function(d)x(d,u,0)end)end
return true
end,
kaj_clear_off_wait=function(a,value)
if value==nil then return false end
local i=g.timed(0,value)if not i then return false end
j(a)if not tx(a,u,66,i)then return false end
a:set_field(n.."off_transition",nil)x(a,u,0)return true
end,
kaj_clear_level_minimum=function(a)return D(a,k,16384,m.Uint8,0)end,
kaj_clear_level_previous=function(a)return D(a,k,16384,m.Uint8,255)end,
kaj_clear_mired_previous=function(a)return D(a,l,16400,m.Uint16,65535)end,
kaj_clear_startup_preset=function(a,value)
return D(a,l,16400,m.Uint16,g.preset(value))
end,
kaj_clear_identify=function(a,value)return tx(a,af,0,g.identify(value))end,
kaj_clear_effect=function(a,value)return tx(a,af,64,g.effect(value))end,
kaj_clear_raw_level=function(a,value,f)
return B(a,value,f.args.transition,false)
end,
kaj_clear_keep_power=function(a,value,f)
return B(a,value,f.args.transition,true)
end,
kaj_clear_fade_on=function(a,value)
return value~=nil and ai(a,value)
end,
kaj_clear_fade_off=function(a,value)
return value~=nil and B(a,0,value,false)
end,
kaj_clear_move=W(false),kaj_clear_move_power=W(true),kaj_clear_step=X(false),kaj_clear_step_power=X(true),
kaj_clear_mired=function(a,value,f)
return M(a,value,f.args.transition)
end,
kaj_clear_mired_preset=function(a,value,f)
return M(a,g.preset(value),f.args.transition)
end,
kaj_clear_mired_percent=function(a,value,f)
return M(a,g.mired_percent(value),f.args.transition)
end,
kaj_clear_mired_move=function(a,value,f)
return T(a,g.cct_move(value,f.args.minimum,f.args.maximum),value==0)
end,
kaj_clear_mired_legacy=function(a,value,f)
return T(a,g.legacy_move(value,f.args.rate),value=="stop")
end,
kaj_clear_mired_stop=function(a)return T(a,g.cct_move(0),true)end,
kaj_clear_mired_step=function(a,value,f)
local o=f.args.transition
if not tx(a,l,76,g.cct_step(value,o))then return false end
L(a,"cct",(o or 0)+0.1,function(d)x(d,l,7)end)
return true
end
},
configure=function(_,a)
for _,attr in ipairs{16394,16395,16396}do x(a,l,attr)end
end,
runtime_start=function(a)
a:emit_component_event({id="main"},E.colorTemperature.colorTemperatureRange{value={minimum=2203,maximum=6536},unit="K"})a:emit_component_event({id="main"},E.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})return true
end,
parent_refresh=function(a)
q(a)x(a,u,16387)for _,attr in ipairs{16,18,19,16384,z,p}do x(a,k,attr)end
x(a,l,8)x(a,l,7)x(a,l,16400)x(a,l,p)return true
end
}ap(aA,{Z.create_fingerprint("IKEA of Sweden","KAJPLATS E27 WS G95 clear 806lm"),Z.create_fingerprint("IKEA of Sweden","KAJPLATS E27 WS G60 clear 470lm")})return{id="zcl.lights.ikea_kajplats_ws_clear",registrations=R}
