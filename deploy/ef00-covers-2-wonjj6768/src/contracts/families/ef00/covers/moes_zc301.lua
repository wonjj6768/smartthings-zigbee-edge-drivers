local N,w,d,P,Y,E=require"contracts.helpers.family",require"protocol.tuya",require"st.capabilities",require"st.zigbee.zcl.clusters",require"st.zigbee.cluster_base",require"st.zigbee.data_types"local C=P.WindowCovering
local n,i,l,m=C.server.commands,61442,"zc301:invert_cover","zc301:sequence"

local B,Q=N.definition_registry()
local function f(a,W)
a:emit_component_event(a.profile.components.main,W)
end
local function e(a,value)
local c=d.get_capability_definition("concertmirror08464.zc301CalibrationCompleted",1)f(a,c.calibrationCompleted(value))
end
local function g(a,value)
local c=d.get_capability_definition("concertmirror08464.zc301InvertCover",1)f(a,c.invertCover(value))
end
local function j(a,t)
local H=a:get_endpoint(C.ID)if not H then return false end
a:send(t:to_endpoint(H))return true
end
local function V(a)
local t=n.Stop(a)t.body.zcl_header.frame_ctrl:unset_disable_default_response()return j(a,t)
end
local function z(value)
return type(value)=="number"and value>=0 and value<=100
end
local function I(a,value)
if a:get_field(l)=="on"then return value end
return 100-value
end
local function A(a,dp,value)
if not a:get_endpoint(61184)then return false end
local J=(a:get_field(m)or 0)%255+1
a:set_field(m,J)return w.send_datapoint(a,dp,w.DP_TYPE_BOOL,value,4,false,J)~=nil
end
local p={enter_mode=0,up_start=1,down_start=2}local U={
cover_state=function(a,value)
if value=="stop"then return V(a)end
local k=({open=n.UpOrOpen,close=n.DownOrClose})[value]if not k then return false end
return j(a,k(a))
end,
cover_position=function(a,value)
if not z(value)then return false end
return j(a,n.GoToLiftPercentage(a,math.floor(I(a,value)+0.5)))
end,
calibration=function(a,value)
if value=="save_limit"then return V(a)end
local X=p[value]if X==nil then return false end
if not j(a,Y.write_attribute(a,E.ClusterId(C.ID),E.AttributeId(i),E.Enum8(X)))then return false end
e(a,"no")return true
end,
close_direction=function(a,value)
if value~="UP"and value~="DOWN"then return false end
return A(a,107,value=="DOWN")
end,
charge_led=function(a,value)
if value~="ON"and value~="OFF"then return false end
return A(a,155,value=="ON")
end,
invert_cover=function(a,value)
if value~="on"and value~="off"then return false end
a:set_field(l,value,{persist=true})g(a,value)return true
end
}
local function h(a,value)
if type(value)=="number"and value%1==0 and value>=0 and value<=3 then
e(a,value==3 and"yes"or"no")end
end
local u,K,o={[0]="standby",[1]="opening",[2]="closing"},{[0]="paused",[1]="opening",[2]="closing"},{[0]="uncharged",[1]="charging",[2]="charged"}local T={
[3]=function(a,value)
if z(value)then
f(a,d.windowShadeLevel.shadeLevel{value=I(a,value),unit="%"})end
end,
[5]=h,
[7]=function(a,value)
if u[value]then
local c=d.get_capability_definition("concertmirror08464.zc301WorkState",1)f(a,c.workState(u[value]))f(a,d.windowShade.windowShade(K[value]))end
end,
[10]=function(a,value)
if type(value)=="number"and value>=0 and value<=120000 then
local c=d.get_capability_definition("concertmirror08464.zc301TravelTime",1)f(a,c.travelTime{value=value/1000,unit="s"})end
end,
[13]=function(a,value)
if z(value)then f(a,d.battery.battery{value=value,unit="%"})end
end,
[101]=function(a,value)
if o[value]then
local c=d.get_capability_definition("concertmirror08464.zc301ChargeState",1)f(a,c.chargeState(o[value]))end
end,
[107]=function(a,value)
if type(value)=="boolean"then
local c=d.get_capability_definition("concertmirror08464.zc301CloseDirection",1)f(a,c.closeDirection(value and"DOWN"or"UP"))end
end,
[155]=function(a,value)
if type(value)=="boolean"then
local c=d.get_capability_definition("concertmirror08464.zc301ChargeLed",1)f(a,c.chargeLed(value and"ON"or"OFF"))end
end
}local x,v={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},{[101]=w.DP_TYPE_ENUM,[107]=w.DP_TYPE_BOOL,[155]=w.DP_TYPE_BOOL}
local function S(a,Z)
local s,F=Z.address_header,Z.body
if not s or not F or not F.zcl_header or not F.zcl_body then return end
local O=F.zcl_header
local y,k,D=s.cluster.value,O.cmd.value,O.frame_ctrl

if s.profile.value~=260 or s.src_endpoint.value~=a:get_endpoint(y)or not D:is_direction_set()or D:is_mfg_specific_set()then return end
if y==C.ID and D:get_frame_type()==0 and(k==1 or k==10)then
for _,r in ipairs(F.zcl_body.attr_records)do
if(not r.status or r.status.value==0)and r.attr_id.value==i
and r.data_type.value==E.Enum8.ID then
h(a,r.data.value)end
end
elseif y==61184 and D:get_frame_type()==1 and x[k]then
local R=w.parse_datapoint_report(Z)if not R then return end
for _,M in ipairs(R.datapoints)do
local L,G=T[M.dp],v[M.dp]if L and(not G or M.datatype==G)then L(a,M.value)end
end
end
end
local q={{capability_id="concertmirror08464.zc301CloseDirection",command_name="setCloseDirection",argument_name="closeDirection",mapping_name="close_direction"},{capability_id="concertmirror08464.zc301ChargeLed",command_name="setChargeLed",argument_name="chargeLed",mapping_name="charge_led"},{capability_id="concertmirror08464.zc301InvertCover",command_name="setInvertCover",argument_name="invertCover",mapping_name="invert_cover"},{capability_id="concertmirror08464.zc301Calibration",command_name="enterMode",value="enter_mode",mapping_name="calibration"},{capability_id="concertmirror08464.zc301Calibration",command_name="startUp",value="up_start",mapping_name="calibration"},{capability_id="concertmirror08464.zc301Calibration",command_name="saveLimit",value="save_limit",mapping_name="calibration"},{capability_id="concertmirror08464.zc301Calibration",command_name="startDown",value="down_start",mapping_name="calibration"}}Q({profile="covers-moes-zc301",package_group="cover",datapoints={},protocol_writers=U,capability_commands=q,zigbee_message_handler=S,magic_packet=false,query_on_configure=false,mcu_version_request_on_configure=false,bind_basic_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,auto_time=false,time_start="off",auto_connection_status=false,respond_to_mcu_version_response=false,post_switch_state_query=false,
configure=function(_,a)w.send_magic_packet(a)end,
runtime_start=function(a)
g(a,a:get_field(l)or"off")
end
},N.create_fingerprints("TS030F",{"_TZ3210_hs01bacp"}))return{id="ef00.covers.moes_zc301",registrations=B}
