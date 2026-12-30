local d,f,i,L,I,r,v,N,Y,x,D,j,y,J,b,h=require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.zigbee.device_management",require"st.zigbee.messages",require"st.zigbee.zcl",require"st.zigbee.zcl.global_commands",require"contracts.helpers.family",require"protocol.zcl",1,64768,4412,3,1280,{256,257,258,259,264,265,268,269,270},{}

for l,a in ipairs(b)do
h[a]=l<=6 and f.Int16 or f.Uint16
end
local U={[0]="unoccupied","occupied","sitting","on_the_bed","low_posture","falling"}local H={
[2]={f.Uint8,function(e)
local o=d.get_capability_definition("concertmirror08464.owonFds315BreathingRate",1)return o.breathingRate{value=e,unit="breaths/min"}
end},
[3]={f.Int16,function(e)
local o=d.get_capability_definition("concertmirror08464.owonFds315LocationX",1)return o.locationX{value=e,unit="cm"}
end},
[4]={f.Int16,function(e)
local o=d.get_capability_definition("concertmirror08464.owonFds315LocationY",1)return o.locationY{value=e,unit="cm"}
end}
}
local function T(c,t)
local g=r.ZclHeader{cmd=f.ZCLCommandId(t.ID)}g.frame_ctrl:set_mfg_specific()g.mfg_code=f.Uint16(j)local Z=I.ZigbeeMessageTx{address_header=I.AddressHeader(i.HUB.ADDR,i.HUB.ENDPOINT,c:get_short_address(),x,i.HA_PROFILE_ID,D),body=r.ZclMessageBody{zcl_header=g,zcl_body=t}}c:send(Z)
end
local function F(c)
local A={}for l,a in ipairs(b)do A[l]=f.AttributeId(a)end
T(c,v.ReadAttribute(A))
end
local function E(c,e,t)
if t.component~="main"or type(e)~="string"then return false end
local u={}for R in(e ..","):gmatch"([^,]*),"do
local l=#u+1
local a,n=b[l],R:match"^%s*[+-]?%d+%s*$"and math.tointeger(tonumber(R))if not a or not n then return false end
local w=h[a]if w==f.Int16 then
if n<-32768 or n>32767 then return false end
elseif n<0 or n>65535 then
return false
end
u[l]=v.WriteAttribute.AttributeRecord(f.AttributeId(a),f.ZigbeeDataType(w.ID),w(n))end
if #u~=#b then return false end
T(c,v.WriteAttribute(u))return true
end
local function Q(c,X)
local s,g,M=X.address_header,X.body.zcl_header,c:get_short_address()
if type(M)=="string"then M=tonumber(M,16)end
if not g or s.profile.value~=i.HA_PROFILE_ID or s.src_endpoint.value~=x
or s.src_addr.value~=M then return end
local K,B=g.frame_ctrl,g.cmd.value
if K:is_cluster_specific_set()or not K:is_direction_set()or(B~=10 and B~=1)then return end
local k=s.cluster.value
if k==y and not K:is_mfg_specific_set()then
local o=d.get_capability_definition("concertmirror08464.owonFds315Identify",1)c:emit_event(o.action("identify",{state_change=true}))return
end
if k~=D or(g.mfg_code and g.mfg_code.value~=j)then return end
local z={}for _,C in ipairs(X.body.zcl_body.attr_records or{})do
if C.data then
local a,p,e=C.attr_id.value,C.data_type.value,C.data.value
local m,q=H[a],h[a]if a==0 and p==f.Enum8.ID then
local o=d.get_capability_definition("concertmirror08464.owonFds315Status",1)c:emit_event(o.status(U[e]or string.format("Unknown (%d)",e)))elseif m and p==m[1].ID then
c:emit_event(m[2](e))elseif q and p==q.ID then
z[a]=e
end
end
end
local O={}for l,a in ipairs(b)do
if z[a]==nil then return end
O[l]=z[a]end
local o=d.get_capability_definition("concertmirror08464.owonFds315Settings",1)c:emit_event(o.settings(table.concat(O,",")))
end
local G,P=N.definition_registry()P({profile="sensors-owon-fds315-ah",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,
configure=function(S,c)
local W=S.environment_info.hub_zigbee_eui
L.configure_ias_zone(c,i.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,W)for _,V in ipairs{J,0,D}do
Y.bind_cluster(c,V,W,x)end
end,
parent_refresh=F,zigbee_message_handler=Q,capability_commands={{capability_id="concertmirror08464.owonFds315Settings",command_name="setSettings",argument_name="settings",mapping_name="owon_fds315_settings"}},protocol_writers={owon_fds315_settings=E}},{N.create_fingerprint("OWON","FDS315-AH")})return{id="zcl.sensors.owon_fds315_ah",registrations=G}
