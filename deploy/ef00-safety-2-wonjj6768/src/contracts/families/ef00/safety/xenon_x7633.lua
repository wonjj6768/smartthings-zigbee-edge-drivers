local m,j,K,A=require"st.capabilities",require"protocol.tuya",require"protocol.zcl",require"contracts.helpers.family"local q,D=A.definition_registry()local n,E,B,h,u="_TZE204_0corc0ph","TS0601","concertmirror08464.","x7633_native_sw_build",{{"Fault","fault",1},{"SeriousFault","seriousFault",2},{"SensorFault","sensorFault",4},{"ProbeFault","probeFault",8},{"PowerFault","powerFault",16}}
local function g(suffix,y,G)
local w=m.get_capability_definition(B .."x7633"..suffix,1)return w[y](G and"on"or"off")
end
local function k(_,_,i)
if i.datatype==j.DP_TYPE_BOOL and i.length==1 then
return i.int_value==1
end
end
local function f(x)
if type(x)=="table"then return x.value end
return x
end
local function l(c,a)
local b,e,H=a.address_header,a.body and a.body.zcl_header,a.body and a.body.zcl_body


if not b or not e or not H or b.cluster.value~=0 or
b.src_endpoint.value~=1 or e.frame_ctrl:get_frame_type()~=0 then return end
local v=e.cmd.value
if v~=1 and v~=10 then return end
for _,p in ipairs(H.attr_records or{})do
if f(p.attr_id)==16384 and f(p.data_type)==66 and
(not p.status or f(p.status)==0)then
local d=f(p.data)if type(d)=="string"then
c:set_field(h,d~=""and d or nil,{persist=true})end
end
end
end
local function z(_,c)
j.send_magic_packet(c)if not c:get_field(h)then
j.send_mcu_version_request(c,512)end
end
local function o(a,c)
if c:get_manufacturer()~=n or c:get_model()~=E then return end
local b,e,t=a.address_header,a.body and a.body.zcl_header,c:get_short_address()

if type(t)=="string"then t=tonumber(t,16)end
if not b or not e or not t or b.src_addr.value~=t or
b.profile.value~=260 or b.cluster.value~=61184 or
b.src_endpoint.value~=1 or e.cmd.value~=10 or
e.frame_ctrl:get_frame_type()~=1 or not e.frame_ctrl:is_direction_set()or
e.frame_ctrl:is_mfg_specific_set()then return end
local r=j.parse_datapoint_report(a)if not r then return end
for _,I in ipairs(r.datapoints)do
j.apply_datapoint_mapping(c,I,q[1].datapoints,{frame=r,endpoint=r.endpoint})end
end
D({profile="safety-xenon-x7633",configure=z,zigbee_message_handler=l,magic_packet=false,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,time_start="off",zcl_configure=false,zcl_clusters={K.cluster_attribute(61184,nil,{name="x7633_report_alt",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=o})},datapoints={j.dp_enum(1,{name="gas",endpoint=1,read_only=true,
from_device=function(_,_,i)
if i.datatype==j.DP_TYPE_ENUM and i.length==1 then
return i.int_value==0 and"detected"or"clear"end
end,
emit=function(_,d)return m.gasDetector.gas(d)end
}),j.dp_binary(10,{name="x7633_preheat",endpoint=1,read_only=true,from_device=k,
emit=function(_,d)return g("Preheat","preheat",d)end
}),j.dp_bitmap(11,{name="x7633_fault_bitmap",endpoint=1,read_only=true,
from_device=function(_,_,i)
if i.datatype==j.DP_TYPE_BITMAP and i.length>0 and i.length<=4 then
return i.int_value
end
end,
emit=function(_,d)
local s={g("FaultAlarm","faultAlarm",d~=0)}for _,C in ipairs(u)do
s[#s+1]=g(C[1],C[2],(d&C[3])~=0)end
return s
end
}),j.dp_binary(12,{name="x7633_end_of_life",endpoint=1,read_only=true,from_device=k,
emit=function(_,d)return g("EndOfLife","endOfLife",not d)end
})}},{A.create_fingerprint(n,E)})return{id="ef00.safety.xenon_x7633",registrations=q}
