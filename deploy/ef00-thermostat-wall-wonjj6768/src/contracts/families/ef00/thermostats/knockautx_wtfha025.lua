local J,n,i,v,C,t,G,o,B=require"contracts.helpers.family",require"contracts.helpers.ef00_thermostat_metadata",require"protocol.tuya",require"capabilities.events.all",require"st.zigbee.messages",require"st.zigbee.zcl",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.zigbee.generic_body"local y,M=J.definition_registry()local S,h,E,H,p={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},"knockautx_wtfha025_recent_sequences",{heat=0,auto=1},{[0]="heat",[1]="auto"},{command_id=0,transaction=256}
local function j(f)
if f.datatype==i.DP_TYPE_VALUE and f.length==4 then
return string.unpack(">i4",f.value_bytes)/10
end
end
local function e(dp,X,w,P,Y,V)
local function O(c)
return type(c)=="number"and c>=w and c<=P and(c-w)%Y==0
end
return i.dp_numeric(dp,{name=X,endpoint=1,signed=w<0,send_policy=p,suppress_optimistic_state=true,emit=V,
from_device=function(_,_,f)
local c=j(f)if O(c)then return c end
end,
to_device=function(c)
if O(c)then return c*10 end
end
})
end
local function r(_,_,f)
local c=j(f)if c~=nil and c>=-460 and c<=10000 then return c end
end
local function K(c,_,f)
if f.datatype==i.DP_TYPE_ENUM and f.length==1 then return H[c]end
end
local m={e(109,"knockautx_calibration",-9,9,1,v.knockautxCalibration()),e(110,"knockautx_deadzone",0.5,2.5,0.5,v.knockautxDeadzone()),e(123,"knockautx_auto_setpoint",5,35,0.5,v.knockautxAutoSetpoint()),e(126,"current_heating_setpoint",5,35,0.5,v.heating_setpoint"C"),i.dp_numeric(127,{name="local_temperature",endpoint=1,signed=true,read_only=true,from_device=r,emit=v.temperature"C"}),i.dp_enum(128,{name="system_mode",endpoint=1,send_policy=p,suppress_optimistic_state=true,from_device=K,
to_device=function(c)return E[c]end,
emit=v.thermostat_mode()})}
local function l(a,b)
local u,d,I=b.address_header,b.body and b.body.zcl_header,a:get_short_address()

if type(I)=="string"then I=tonumber(I,16)end
if u.profile.value==260 and u.cluster.value==61184 and u.src_addr.value==I
and d and(d.frame_ctrl.value==9 or d.frame_ctrl.value==25)then
return d
end
end
local function N(a,b,k,Q)
local d=t.ZclHeader{cmd=G.ZCLCommandId(k)}d.frame_ctrl:set_cluster_specific()d.frame_ctrl:set_disable_default_response()a:send(C.ZigbeeMessageTx{address_header=C.AddressHeader(o.HUB.ADDR,o.HUB.ENDPOINT,a:get_short_address(),b.address_header.src_endpoint.value,o.HA_PROFILE_ID,i.EF00_CLUSTER),body=t.ZclMessageBody{zcl_header=d,zcl_body=B.GenericBody(Q)}})return true
end
local function L(a,b)
if not l(a,b)then return false end
local x=os.time()local W=os.date("!*t",x)W.isdst=os.date("*t",x).isdst
local U=os.difftime(x,os.time(W))return N(a,b,36,string.pack("<I2>I4I4",8,x,x+U))
end
local function q(a,D)
local x,g=os.time(),a:get_field(h)or{}for A=#g,1,-1 do
local T=g[A]if T.expires<=x then
table.remove(g,A)elseif T.sequence==D then
return true
end
end
if #g==5 then table.remove(g,1)end
g[#g+1]={sequence=D,expires=x+10}a:set_field(h,g,{persist=false})return false
end
local function R(a,b)
local d=l(a,b)if not d then return end
local k=d.cmd.value
if k==37 and i.parse_connection_status(b)then
N(a,b,k,"\1\0\1")return
end
if not S[k]or b.address_header.src_endpoint.value~=1 then return end
local z=i.parse_datapoint_report(b)if z==nil or q(a,d.seqno.value)then return end
for _,F in ipairs(m)do
for A=#z.datapoints,1,-1 do
local f=z.datapoints[A]if f.dp==F.dp and F.from_device(f.value,a,f)~=nil then
i.apply_datapoint_mapping(a,f,m,{frame=z,endpoint=1})break
end
end
end
end
local s={profile="thermostats-knockautx-wtfha025",datapoints=m,named_datapoints=true,zigbee_message_handler=R,message={datapoints=false},magic_packet=false,
configure=function(_,a)
i.send_magic_packet(a)
a.thread:call_with_delay(1,function()
i.send_mcu_version_request(a,512)
end)
end,
query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,time_start="1970",time_handler=L,auto_connection_status=false}n.attach(s,{"heat","auto"},5,35,0.5)M(s,{J.create_fingerprint("_TZE200_kafooqvr","TS0601")})return{id="ef00.thermostats.knockautx_wtfha025",registrations=y}
