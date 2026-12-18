local e,L,r,g,f,p,x,F,G,w,ad=require"protocol.tuya",require"contracts.helpers.family",require"contracts.helpers.homycloud_ept_codec",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.constants",require"st.zigbee.messages",require"st.zigbee.zcl",require"st.zigbee.data_types",require"st.zigbee.generic_body",require"log"local z,O=L.definition_registry()local v,A,I="homycloud_ac_power","homycloud_ac_mode","homycloud_rx_sequences"
local function S(_,a,d,C)
local l=r.decode(d.dp,d.datatype,d.value_bytes)if l==nil then return nil end
if d.dp~=1 and d.dp~=4 then return l end
local ab=d.dp==1 and v or A
a:set_field(ab,l,{persist=true})if C and C.defer_ac then return nil end
return r.observed_mode(a:get_field(v),a:get_field(A))
end
local function P(l,_,Y)
return r.encode(Y.dp,l)
end
local function n(c)
local B=c.address_header
if B.profile.value~=260 or B.cluster.value~=61184 then return nil end
local b=c.body and c.body.zcl_header
if not b then return nil end
local D=b.frame_ctrl.value
if D==9 or D==25 then return b end
end
local function o(a,c,m,R)
local b=F.ZclHeader{cmd=G.ZCLCommandId(m)}b.frame_ctrl:set_cluster_specific()b.frame_ctrl:set_disable_default_response()a:send(x.ZigbeeMessageTx{address_header=x.AddressHeader(p.HUB.ADDR,p.HUB.ENDPOINT,a:get_short_address(),c.address_header.src_endpoint.value,p.HA_PROFILE_ID,61184),body=F.ZclMessageBody{zcl_header=b,zcl_body=w.GenericBody(R)}})return true
end
local function H(a,c)
local b=n(c)if not b or b.cmd.value~=36 then return false end
local u=os.time()local X=os.date("!*t",u)X.isdst=os.date("*t",u).isdst
local U=os.difftime(u,os.time(X))return o(a,c,36,string.pack("<I2>I4I4",8,u,u+U))
end
local function W(a)
local function s(J,Q,N)
local y,M={id=J},{visibility={displayed=false}}if Q then
a:emit_component_event(y,f.thermostatMode.supportedThermostatModes(Q,M))a:emit_component_event(y,f.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=16,maximum=32,step=0.5},unit="C"})end
if N then
a:emit_component_event(y,f.fanMode.supportedFanModes(N,M))end
end
s("ac",{"off","auto","cool","heat","dryair","fanonly"},{"low","medium","high","auto"})s("floor",{"off","heat"})s("freshAir",nil,{"low","medium","high"})
end
local function Z(_,l)
return f["concertmirror08464.homyEptScreenWake"].action({value=l},{state_change=true})
end
local k={profile="thermostats-homycloud-ept",package_group="fcu",component_to_endpoint_map={main=1,ac=1,floor=1,freshAir=1},endpoint_to_component_map={[1]="main"},named_mapping={named_mappings={system_mode=r.mode_writes}},runtime_start=W,magic_packet=false,mcu_version_request_on_configure=false,
configure=function(_,a)
e.send_magic_packet(a)
a.thread:call_with_delay(1,function()
e.send_mcu_version_request(a,512)
end)
end,
query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,post_switch_state_query=false,time_start="1970",time_handler=H,force_time_updates=false,auto_connection_status=false,message={datapoints=false},e.dp_binary(1,{name="system_mode",component="ac",emit=g.thermostat_mode()}),e.dp_numeric(2,{name="current_heating_setpoint",component="ac",emit=g.heating_setpoint"C"}),e.dp_numeric(3,{name="local_temperature",component="ac",read_only=true,emit=g.temperature"C",
handler=function(a,l)
a:emit_component_event({id="floor"},f.temperatureMeasurement.temperature{value=l,unit="C"})
end
}),e.dp_enum(4,{name="system_mode",component="ac",emit=g.thermostat_mode()}),e.dp_enum(5,{name="fan_mode",component="ac",emit=g.fan_mode()}),e.dp_binary(101,{name="switch",component="main",emit=g.switch()}),e.dp_binary(102,{name="homy_ept_frost",component="main",emit=g.homyEptFrostProtection()}),e.dp_enum(103,{name="homy_ept_backlight",component="main",emit=g.homyEptBacklightState()}),e.dp_enum(104,{name="homy_ept_timeout",component="main",emit=g.homyEptBacklightTimeout()}),e.dp_binary(105,{name="switch",component="freshAir",emit=g.switch()}),e.dp_enum(106,{name="fan_mode",component="freshAir",emit=g.fan_mode()}),e.dp_enum(107,{name="homy_ept_page",component="main",emit=g.homyEptDisplayPage()}),e.dp_binary(108,{name="system_mode",component="floor",emit=g.thermostat_mode()}),e.dp_numeric(109,{name="current_heating_setpoint",component="floor",emit=g.heating_setpoint"C"}),e.dp_enum(111,{name="homy_ept_config",component="main",emit=g.homyEptSystemConfig()}),e.dp_enum(210,{name="homy_ept_wake",component="main",read_only=true,emit=Z})}for _,h in ipairs(k)do
h.endpoint=1
h.field=nil
h.from_device=S
if not h.read_only then
h.command_id,h.transaction=0,256
h.suppress_optimistic_state=true
h.to_device=P
end
end
local function K(a,b)
local V=b.seqno and b.seqno.value
if V==nil then return false end
local u,j=os.time(),a:get_field(I)or{}for i=#j,1,-1 do
if j[i].expires<=u then
table.remove(j,i)elseif j[i].seq==V then
return true
end
end
if #j>=5 then table.remove(j,1)end
j[#j+1]={seq=V,expires=u+10}a:set_field(I,j,{persist=false})return false
end
local T={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
k.zigbee_message_handler=function(a,c)
local b=n(c)if not b then return end
local m=b.cmd.value
if m==37 then
if e.parse_connection_status(c)then o(a,c,m,"\1\0\1")end
return
end
if not T[m]or c.address_header.src_endpoint.value~=1 then return end
local q=e.parse_datapoint_report(c)if not q or q.endpoint~=1 then
ad.info"HomyCloud EPT ignored a malformed report"return
end
if K(a,b)then return end
local E,t
for _,d in ipairs(q.datapoints)do
if(d.dp==1 or d.dp==4 or d.dp==210)and r.decode(d.dp,d.datatype,d.value_bytes)~=nil then
if d.dp==210 then t=d else E=d end
end
end
for _,d in ipairs(q.datapoints)do
if d.dp~=210 or d==t then
e.apply_datapoint_mapping(a,d,k,{frame=q,endpoint=q.endpoint,defer_ac=d~=E})end
end
end
O(k,{L.create_fingerprint("_TZE200_urvgsb2x","TS0601")})return{id="ef00.thermostats.homycloud_ept",registrations=z}
