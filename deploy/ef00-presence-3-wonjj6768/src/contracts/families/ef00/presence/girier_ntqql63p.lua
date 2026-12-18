local m,i,u,h,z=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.girier_ntqql63p_codec",require"log"local n,w=u.definition_registry()local f,k,o=i.presence(),i.motion(),i.girierPresenceState()
local function g(A,a,s)
if type(s)~="table"then return nil end
local q=h.decode(s.dp,s.datatype,s.value_bytes)if q==nil then z.info"Girier ntqql63p: ignored invalid DP value/type/width"end
return q
end
local l={profile="presence-girier-ntqql63p",named_datapoints=true,message={datapoints=false},magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=true,query_on_announce=false,initial_custom_state_query=false,time_start="off",force_time_updates=false,m.dp_enum(1,{name="girier_presence_state",endpoint=1,read_only=true,from_device=g,
emit=function(a,x)
local r,v=h.presence_flags(x)if r==nil then return nil end
return{o(a,x),f(a,r),k(a,v)}
end
}),m.dp_numeric(106,{name="girier_presence_delay",endpoint=1,command_id=0,suppress_optimistic_state=true,from_device=g,to_device=h.delay_to_value,emit=i.girierPresenceDelay()}),m.dp_raw(117,{name="girier_detection_distance",endpoint=1,command_id=0,suppress_optimistic_state=true,from_device=g,to_device=h.distance_to_raw,emit=i.girierDetectionDistance()}),capability_commands={{capability_id="concertmirror08464.girierPresenceDelay",command_name="setDelay",argument_name="delay",mapping_name="girier_presence_delay"},{capability_id="concertmirror08464.girierDetectionDistance",command_name="setDistance",argument_name="distance",mapping_name="girier_detection_distance"}}}local b=10
local y={[1]=true,[2]=true,[5]=true,[6]=true,[b]=true}
l.zigbee_message_handler=function(a,c)
local e=c.address_header
if e.profile.value~=260 or e.cluster.value~=61184
or e.src_endpoint.value~=1 then return end
local j=c.body and c.body.zcl_header
if not j or not y[j.cmd.value]then return end
local p=j.frame_ctrl.value
if p~=9 and p~=25 then return end
local d=m.parse_datapoint_report(c)if not d or d.endpoint~=1 then return end
for _,t in ipairs(d.datapoints)do
m.apply_datapoint_mapping(a,t,l,{frame=d,endpoint=d.endpoint})end
end
w(l,{u.create_fingerprint("_TZE28C1000000_ntqql63p","TS0601")})return{id="ef00.presence.girier_ntqql63p",registrations=n}
