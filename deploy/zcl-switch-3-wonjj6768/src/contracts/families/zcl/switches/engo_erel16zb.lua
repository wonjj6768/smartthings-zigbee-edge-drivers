local T,codec,ad,g,x,s,y,F=require"contracts.helpers.family",require"contracts.helpers.engo_erel16zb",require"protocol.zcl",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.zigbee.device_management",require"st.zigbee.zcl.global_commands.read_attribute"local G,P=T.definition_registry()local j,z,l={},{},"erel16zb:"local n={profile="switch-engo-erel16zb",component_to_endpoint_map={main=1},zcl_clusters={},protocol_writers=j,capability_commands=z,magic_packet=false,bind_basic_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,auto_time=false,auto_connection_status=false,respond_to_mcu_version_response=false}
local function e(a)
for _,ep in pairs(a.zigbee_endpoints or{})do if ep.id==1 then return true end end
return false
end
local function w(a,b)
return e(a)and(not b or b.component==nil or b.component=="main")
end
local function L(a,f,aa)
if not e(a)then return false end
local X,o=s.read_attribute(a,x.ClusterId(f),x.AttributeId(aa[1])),{}for _,id in ipairs(aa)do o[#o+1]=x.AttributeId(id)end
X.body.zcl_body=F.ReadAttribute(o)return a:send(X:to_endpoint(1))~=false
end
local function E(a,b,f,id,i,k)
if not w(a,b)then return false end
return ad.send_raw_cluster_command(a,f,id,i,1,nil,nil,k)~=false
end
local function q(a,b,f,M,c,k)
if not w(a,b)or c==nil then return false end
local X=s.write_attribute(a,x.ClusterId(f),x.AttributeId(M),x.Enum8(c)):to_endpoint(1)if k then X.body.zcl_header.frame_ctrl:set_disable_default_response()end
return a:send(X)~=false
end
local function H(K,b,U,O)
z[#z+1]={capability_id=K,command_name=b,mapping_name=U,argument_name=O}
end
j.switch=function(a,c,b)
if type(c)~="boolean"then return false end
return E(a,b,6,c and 1 or 0,"")
end
j.erel_switch_type=function(a,c,b)
return q(a,b,57345,53296,codec.enum_to("switch_type",c),true)
end
j.erel_power_on=function(a,c,b)
return q(a,b,57345,53264,codec.enum_to("power_on",c),false)
end
j.erel_indicator=function(a,c,b)
return q(a,b,6,32769,codec.enum_to("indicator",c),false)
end
j.erel_countdown=function(a,c,b)
local i=codec.countdown_to(c)return i~=nil and E(a,b,6,66,i)
end
j.erel_toggle=function(a,_,b)return E(a,b,6,2,"")end
j.erel_state_countdown=function(a,_,b)
local V=b and b.args or{}local C,i=codec.state_command(V.state),codec.countdown_to(V.countdown)if C==nil or i==nil or not w(a,b)then return false end
if not E(a,b,6,C,"")then return false end
return E(a,b,6,66,i)
end
j.erel_state_countdown_text=function(a,_,b)
local C,i=codec.state_countdown_text(b and b.args and b.args.request)if C==nil or not w(a,b)then return false end
if not E(a,b,6,C,"")then return false end
return E(a,b,6,66,i)
end
H("concertmirror08464.erelSwitchType","setSwitchType","erel_switch_type","switchType")H("concertmirror08464.erelPowerOn","setPowerOn","erel_power_on","powerOn")H("concertmirror08464.erelIndicatorMode","setIndicatorMode","erel_indicator","indicatorMode")H("concertmirror08464.erelCountdown","setCountdown","erel_countdown","countdown")H("concertmirror08464.erelCountdown","toggle","erel_toggle")H("concertmirror08464.erelCountdown","setStateCountdown","erel_state_countdown")H("concertmirror08464.erelCountdown","setStateCountdownText","erel_state_countdown_text")
n.parent_refresh=function(a)
L(a,6,{0,16385,32769})L(a,57345,{53296,53264})return true
end
local Q={4,0,1,5,7,65534}
n.configure=function(W,a)
if not e(a)then return end
L(a,0,Q)a:send(y.build_bind_request(a,6,W.environment_info.hub_zigbee_eui,1))L(a,0,Q)
end
local function h(a,Y)a:emit_component_event({id="main"},Y)end
local function J(p)
if type(p)~="table"then return end
if type(p.body_bytes)=="string"then return p.body_bytes end
if type(p._serialize)=="function"then return p:_serialize()end
end
local function A(a,I)
local N=a:get_field(l.."app_version")if a:get_field(l.."native_firmware")or not N or not I then return end
a:set_field(l.."firmware_id","Zigbee module: "..codec.version(N)..", MCU module: "..codec.version(I),{persist=true})
end
n.zigbee_message_handler=function(a,Z)
local v,t=Z.address_header,Z.body and Z.body.zcl_header
if not v or not t or v.profile.value~=260 or v.src_endpoint.value~=1 or not e(a)or
t.frame_ctrl:is_mfg_specific_set()or not t.frame_ctrl:is_direction_set()then return end
local f,b,p,B=v.cluster.value,t.cmd.value,Z.body.zcl_body,t.frame_ctrl:get_frame_type()

if B==1 then
if f==61184 then
local R=J(p)if b==37 then
local S=codec.gateway_reply(R)if S then E(a,nil,61184,37,S,true)end
elseif b==17 then
A(a,codec.mcu_version(R))end
end
return
end
if B~=0 or(b~=10 and b~=1)or type(p)~="table"then return end
for _,m in ipairs(p.attr_records or{})do
if(m.status==nil or m.status.value==0)and m.attr_id and m.data_type and m.data then
local r,D,c=m.attr_id.value,m.data_type.value,m.data.value
if f==6 then
if r==0 and D==16 and(c==true or c==false or c==0 or c==1)then
h(a,g.switch.switch((c==true or c==1)and"on"or"off"))elseif(r==16385 or r==16386)and D==33 and codec.countdown_from(c)then
h(a,g["concertmirror08464.erelCountdown"].countdown{value=c,unit="s"})elseif r==32769 and D==48 then
local u=codec.enum_from("indicator",c)if u then h(a,g["concertmirror08464.erelIndicatorMode"].indicatorMode(u))end
end
elseif f==57345 and D==48 then
if r==53296 then
local u=codec.enum_from("switch_type",c)if u then h(a,g["concertmirror08464.erelSwitchType"].switchType(u))end
elseif r==53264 then
local u=codec.enum_from("power_on",c)if u then h(a,g["concertmirror08464.erelPowerOn"].powerOn(u))end
end
elseif f==0 then
if r==1 and D==32 and codec.version(c)then
a:set_field(l.."app_version",c,{persist=true})if not a:get_field(l.."native_firmware")and not a:get_field(l.."firmware_id")then
a:set_field(l.."firmware_id",codec.version(c),{persist=true})end
elseif r==16384 and D==66 and type(c)=="string"and #c>0 then
a:set_field(l.."native_firmware",c,{persist=true})a:set_field(l.."firmware_id",c,{persist=true})end
end
end
end
end
P(n,{{manufacturer="_TZ3218_sfjr4fnz",model="TS0002"}})return{id="zcl.switches.engo_erel16zb",registrations=G}
