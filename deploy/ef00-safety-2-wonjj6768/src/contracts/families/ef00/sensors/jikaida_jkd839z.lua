local e,T,I,p=require"protocol.tuya",require"protocol.zcl",require"contracts.helpers.family",require"st.capabilities"local s,L=I.definition_registry()local K,J,N,l,v={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},{[0]="checking",[1]="success",[2]="failure",[3]="others"},{["\0"]="OFF",["\1"]="ON"},"jkd839_native_sw_build",{persist=true}
local function u(E)
if type(E)=="table"then return E.value end
return E
end
local function w(a,x)
for _,h in ipairs(x.attr_records or{})do
if not h.status or u(h.status)==0 then
local id,F,b=u(h.attr_id),u(h.data_type),u(h.data)if id==16384 and F==66 and type(b)=="string"then
a:set_field(l,b~=""and b or nil,v)elseif id==1 and F==32 and type(b)=="number"then
a:set_field("jkd839_app_version",b,v)end
end
end
end
local function C(b)
return string.format("%d.%d.%d",b>>6,(b>>4)&3,b&15)
end
local o=setmetatable({},{__mode="k"})
local function t(a,g)
o[a]=nil
if a:get_manufacturer()~="_TZE204_mqij5jas"or a:get_model()~="TS0601"then return end
local f,y,x=g.address_header,g.body and g.body.zcl_header,g.body and g.body.zcl_body


if not f or not y or not x then return end
if f.profile.value~=260
or f.src_endpoint.value~=1 or f.dest_endpoint.value~=1 then return end
local z=a:get_short_address()if type(z)=="string"then z=tonumber(z,16)end
if not z or f.src_addr.value~=z then return end
local q=y.frame_ctrl
if not q:is_direction_set()or q:is_mfg_specific_set()then return end
local j,n=y.cmd.value,x.body_bytes
if f.cluster.value==0 and q:get_frame_type()==0 and(j==1 or j==10)then
return w(a,x)end
if f.cluster.value~=61184 or q:get_frame_type()~=1 or type(n)~="string"then return end
if K[j]then
o[a]={command=j,payload=n}elseif j==17 and #n==3 and not a:get_field(l)then
local O,Q=a:get_field"jkd839_app_version",n:byte(3)if O and O>0 and Q>0 then
a:set_field("jkd839_module_versions",{zigbee=C(O),mcu=C(Q)},v)end
elseif j==37 and #n==2 then
e.send_connection_status(a)end
end
local function r(F,P,M)
return function(_,a,d,B)
local k,c=o[a],B and B.frame
if not k or not c or k.payload~=c.payload or k.command~=c.command_id
or c.endpoint~=1 or not d or d.datatype~=F or d.length~=P then return nil end
for i=#c.datapoints,1,-1 do
local h=c.datapoints[i]if h.dp==d.dp then
if h==d then return M(d)end
return nil
end
end
end
end
local function A(g,a)
local k=o[a]if not k or k.command~=10 then return nil end
local c=e.parse_datapoint_report(g)if not c then return nil end
for _,S in ipairs(c.datapoints)do
e.apply_datapoint_mapping(a,S,s[1].datapoints,{frame=c,endpoint=c.endpoint})end
return nil
end
local function m(id,G)
return function(a,b)
local D=p.get_capability_definition("concertmirror08464."..id,1)a:emit_event(D[G](b))
end
end
local function H(_,a)
e.send_magic_packet(a)e.send_state_request(a)if not a:get_field(l)then e.send_mcu_version_request(a,512)end
end
L({profile="sensors-jikaida-jkd839z",zigbee_message_handler=t,configure=H,magic_packet=false,query_on_configure=false,mcu_version_request_on_configure=false,query_on_announce=true,initial_custom_state_query=false,refresh_state_query=true,auto_connection_status=false,time_start="off",auto_time=false,zcl_configure=false,zcl_clusters={T.cluster_attribute(61184,nil,{name="jkd839_report_alt",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=A})},capability_commands={{capability_id="concertmirror08464.jkd839Silence",command_name="setSilence",argument_name="silence",mapping_name="jkd839_silence"}},datapoints={e.dp_enum(1,{name="gas",endpoint=1,read_only=true,
from_device=r(e.DP_TYPE_ENUM,1,function(d)
return d.int_value==0 and"detected"or"clear"
end),
emit=function(a,b)a:emit_event(p.gasDetector.gas(b))end
}),e.dp_numeric(2,{name="jkd839_gas_value",endpoint=1,read_only=true,signed=true,
from_device=r(e.DP_TYPE_VALUE,4,function(d)return d.signed_value end),
emit=m("jkd839GasValue","gasValue")}),e.dp_enum(9,{name="jkd839_self_test_result",endpoint=1,read_only=true,
from_device=r(e.DP_TYPE_ENUM,1,function(d)return J[d.int_value]end),
emit=m("jkd839SelfTestResult","selfTestResult")}),e.dp_binary(16,{name="jkd839_silence",endpoint=1,command_id=0,transaction=256,suppress_optimistic_state=true,
from_device=r(e.DP_TYPE_BOOL,1,function(d)return N[d.value_bytes]end),
skip=function(_,b)return b~="ON"and b~="OFF"end,
to_device=function(b)
if b=="ON"then return true end
if b=="OFF"then return false end
end,
emit=m("jkd839Silence","silence")})}},{I.create_fingerprint("_TZE204_mqij5jas","TS0601")})return{id="ef00.sensors.jikaida_jkd839z",registrations=s}
