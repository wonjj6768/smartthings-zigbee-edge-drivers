local d,w,i,r,z,g,v,B,C,s,h=require"protocol.tuya",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"contracts.helpers.family",require"contracts.helpers.ef00_thermostat_metadata",require"st.zigbee.messages",require"st.zigbee.zcl",require"st.zigbee.data_types",require"st.zigbee.generic_body",require"st.zigbee.constants"local x,F=z.definition_registry()local c=d.converter
local function j(a,n,I,J)
if type(a)~="number"or a~=a or a<n or a>I then return nil end
if math.abs((a-n)/J-math.floor((a-n)/J+0.5))>0.000001 then
return nil
end
return a
end
local function k(a)
if type(a)~="number"then return nil end
if a>=0x80000000 then a=a-4294967296 end
return j(a,-9,9,1)
end
local function D(b,m)
local E,G=m.address_header.src_endpoint.value,os.time()
local K=os.date("!*t",G)K.isdst=false
local L,t=os.difftime(G,os.time(K)),B.ZclHeader{cmd=C.ZCLCommandId(36)}t.frame_ctrl:set_cluster_specific()t.frame_ctrl:set_disable_default_response()b:send(v.ZigbeeMessageTx{address_header=v.AddressHeader(h.HUB.ADDR,h.HUB.ENDPOINT,b:get_short_address(),E,h.HA_PROFILE_ID,61184),body=B.ZclMessageBody{zcl_header=t,zcl_body=s.GenericBody(string.pack("<I2",8)..string.pack(">I4I4",G-946684800,G+L-946684800))}})return true
end
local e={profile="thermostats-floor-jrtvxwvy",magic_packet=true,named_datapoints=true,mcu_version_request_on_configure=true,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,time_start="2000",time_handler=D,force_time_updates=false,d.dp_binary(1,{name="system_mode",endpoint=1,suppress_optimistic_state=true,converter=c.lookup_from_to{off=false,heat=true},emit=i.thermostat_mode()}),d.dp_enum(2,{name="floor_jrt_preset",endpoint=1,suppress_optimistic_state=true,converter=c.lookup_from_to{manual=0,program=1},emit=i.floorJrtPreset()}),d.dp_enum(3,{name="running_state",endpoint=1,read_only=true,
converter=c.from_only(function(a)return({[0]="idle",[1]="heating"})[a]end),
emit=i.thermostat_operating_state()}),d.dp_numeric(16,{name="current_heating_setpoint",endpoint=1,suppress_optimistic_state=true,
from_device=function(a)
if type(a)~="number"then return nil end
return j(a/10,5,45,0.5)
end,
to_device=function(a)
local y=j(a,5,45,0.5)return y and math.floor(y*10+0.5)or nil
end,
emit=i.heating_setpoint"C"}),d.dp_numeric(24,{name="local_temperature",endpoint=1,read_only=true,converter=c.divide_by_pair(10),emit=i.temperature"C"}),d.dp_numeric(27,{name="floor_jrt_calibration",endpoint=1,signed=true,suppress_optimistic_state=true,from_device=k,
to_device=function(a)return j(a,-9,9,1)end,
emit=i.floorJrtCalibration()}),d.dp_binary(40,{name="floor_jrt_child_lock",endpoint=1,suppress_optimistic_state=true,converter=c.lookup_from_to{lock=true,unlock=false},emit=i.floorJrtChildLock()}),d.dp_enum(43,{name="floor_jrt_sensor",endpoint=1,suppress_optimistic_state=true,converter=c.lookup_from_to{internal=0,external=1,both=2},emit=i.floorJrtSensor()}),capability_commands={{capability_id="concertmirror08464.floorJrtCalibration",command_name="setCalibration",argument_name="calibration",mapping_name="floor_jrt_calibration"}}}for _,f in ipairs(e)do
local A,l=f.from_device or(f.converter and f.converter.from),f.datatype
f.from_device=function(a,b,u,H)
if u.datatype~=l or u.length~=(l==d.DP_TYPE_VALUE and 4 or 1)then
return nil
end
if l==d.DP_TYPE_BOOL and u.value_bytes~="\0"and u.value_bytes~="\1"then
return nil
end
return A and A(a,b,u,H)or nil
end
end
e.zcl_configure=false
e.zcl_clusters={w.cluster_attribute(61184,nil,{command_id=10,endpoint=1,read_only=true,
command_extractor=function(m,b)
if b:get_manufacturer()~="_TZE204_jrtvxwvy"or b:get_model()~="TS0601"then
return nil
end
local q=d.parse_datapoint_report(m)if q==nil then return nil end
for _,p in ipairs(q.datapoints)do
d.apply_datapoint_mapping(b,p,e,{frame=q,endpoint=p.endpoint or q.endpoint})end
return nil
end
})}g.attach(e,{"off","heat"},5,45,0.5)local o=e.runtime_start
e.runtime_start=function(b)
o(b)b:emit_component_event({id="main"},r.thermostatOperatingState.supportedThermostatOperatingStates{"idle","heating"})
end
F(e,{z.create_fingerprint("_TZE204_jrtvxwvy","TS0601")})return{id="ef00.thermostats.floor_jrtvxwvy",registrations=x}
