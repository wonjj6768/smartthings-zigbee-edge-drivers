local H,L,k,aa,j,J,ai,ac,T,al=require"contracts.helpers.family",require"protocol.zcl",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.zigbee.messages",require"st.zigbee.zdo",require"st.zigbee.generic_body",require"st.zigbee.device_management",require"log"local o,Y=H.definition_registry()local B,V,r,l="concertmirror08464.easyDs01Battery","concertmirror08464.easyDs01BatteryLow","easyiot_ds01_node_tsn",setmetatable({},{__mode="k"})
local function S(b)
local Z=b:get_model()return b:get_manufacturer()=="easyiot"and(Z=="DS01"or Z=="ZB-DS01")
end
local function c(X)
if type(X)=="table"then return X.value end
return X
end
local function e(y,ad)
return type(y)=="number"and y>=0 and y<=ad and y%1==0
end
local function n(b)
local d=l[b]return d~=nil and d.role==2 and d.address==b:get_short_address()and S(b)
end
local function D(b,g)
local s=b:get_endpoint(g)if e(s,240)and s>0 and b:supports_server_cluster(g,s)then return s end
end
local function z(b)
return n(b)and D(b,1)~=nil
end
local function P(b)
local s=D(b,1)if s then
L.read_attribute(b,1,33,s)L.read_attribute(b,1,32,s)end
end
local function F(b,C)
if D(b,1280)then
T.configure_ias_zone(b,j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,C)end
local s=D(b,1)if s then
L.bind_cluster(b,1,C,s)L.configure_reporting(b,{cluster=1,attribute=33,data_type=aa.Uint8,minimum_interval=3600,maximum_interval=65000,reportable_change=10},s,{auto_endpoint=true})L.read_attribute(b,1,33,s)end
end
local function x(b,C,U)
local m=b:get_short_address()if not S(b)or not e(m,65527)or m==j.HUB.ADDR then return end
local d=l[b]if not d or d.address~=m then
d={address=m}l[b]=d
end
if d.role~=nil then
if d.role==2 then
if C then F(b,C)end
if U then P(b)end
end
return
end
d.eui=C or d.eui
d.read=U or d.read
local ah=os.time()if d.sequence and ah<d.expires then return end
local A=((b:get_field(r)or 0)+1)%256
b:set_field(r,A,{persist=true})d.sequence,d.expires=A,ah+30
b:send(J.ZigbeeMessageTx{address_header=J.AddressHeader(j.HUB.ADDR,0,m,0,0,2),body=ai.ZdoMessageBody{zdo_header=ai.ZdoHeader(A),zdo_body=ac.GenericBody(string.pack("<I2",m))}})
end
local function Q(b,q)
local d,t,f=l[b],q.address_header,q.body
if not d or not d.sequence or d.address~=b:get_short_address()or
os.time()>=d.expires or c(t.src_endpoint)~=0 or c(t.dest_endpoint)~=0 or
c(t.cluster)~=32770 or c(t.src_addr)~=d.address or
c(t.dest_addr)~=j.HUB.ADDR or not f.zdo_header or
c(f.zdo_header.seqno)~=d.sequence or c(q.body_length)~=17 then return end
local p=f.zdo_body and f.zdo_body.body_bytes
if type(p)~="string"or #p~=16 or p:byte(1)~=0 or
string.unpack("<I2",p,2)~=d.address then return end
local C,U=d.eui,d.read
d.role=p:byte(4)&7
d.sequence,d.eui,d.read=nil,nil,nil
if d.role~=2 then
al.info"easyiot ZB-DS01 non-EndDevice node descriptor"return
end
local R=o[1]if R.reporting_settings then R.runtime_start(b,R)end
if C then F(b,C)end
if U then P(b)end
end
local function I(b,q,g)
if not n(b)or not q or not q.body or not q.address_header then return end
local a,h=q.address_header,q.body.zcl_header
local s=c(a.src_endpoint)if not h or not h.frame_ctrl or c(a.profile)~=260 or c(a.cluster)~=g or
c(a.src_addr)~=b:get_short_address()or c(a.dest_addr)~=j.HUB.ADDR or
c(a.dest_endpoint)~=j.HUB.ENDPOINT or not e(s,240)or s==0 or
not b:supports_server_cluster(g,s)or h.frame_ctrl:is_mfg_specific_set()or
not h.frame_ctrl:is_direction_set()then return end
return q.body.zcl_body,c(h.cmd),h.frame_ctrl:get_frame_type()
end
local function E(f,i,w,id,W)
if w~=0 or(i~=1 and i~=10)then return end
local K
for _,u in ipairs(f.attr_records or{})do
if c(u.attr_id)==id then
if K~=nil or(i==1 and c(u.status)~=0)or
c(u.data_type)~=W or c(u.data)==nil then return end
K=c(u.data)end
end
return K
end
local function M(y,b,N)
local f,i,w=I(b,N and N.zb_rx,1)if not f then return end
local O=E(f,i,w,33,32)if e(O,200)and c(y)==O then return O end
end
local function G(b,O)
if n(b)and e(O,200)and b:supports_capability_by_id(B,"main")then
local ab=k.get_capability_definition(B,1)b:emit_component_event({id="main"},ab.batteryPercent{value=O/2,unit="%"})end
end
local function ae(b,q)
if not q or not q.address_header or not q.body or not S(b)then return end
if c(q.address_header.profile)==0 then
Q(b,q)return
end
local g=c(q.address_header.cluster)if g~=1280 and g~=1 then return end
if not n(b)then
if c(q.address_header.src_addr)==b:get_short_address()then x(b)end
return
end
local f,i,w=I(b,q,1280)if not f then return end
local v
if w==1 and i==0 then
if c(q.body_length)~=9 or not e(c(f.extended_status),255)or
not e(c(f.zone_id),255)or not e(c(f.delay),65535)then return end
v=c(f.zone_status)else
v=E(f,i,w,2,25)end
if not e(v,65535)then return end
if b:supports_capability_by_id("contactSensor","main")then
local ag=(v&1)~=0 and k.contactSensor.contact.open()or k.contactSensor.contact.closed()b:emit_component_event({id="main"},ag)end
if b:supports_capability_by_id(V,"main")then
local am=k.get_capability_definition(V,1)b:emit_component_event({id="main"},am.batteryLow((v&8)~=0 and"low"or"clear"))end
end
Y({profile="sensors-easyiot-ds01",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,zcl_configure=false,zigbee_message_handler=ae,
runtime_start=function(b)x(b)end,
configure=function(af,b)x(b,af.environment_info.hub_zigbee_eui)end,
parent_refresh=function(b)x(b,nil,true)end,
zcl_clusters={L.cluster_attribute(1,33,{name="easyiot_ds01_battery_percent",component="main",data_type=aa.Uint8,read_only=true,read_on_configure=false,read_on_refresh=false,suppress_optimistic_state=true,reporting_defaults={minimum_interval=3600,maximum_interval=65000,reportable_change=10,supported=z},from_device=M,handler=G})}},{H.create_fingerprint("easyiot","DS01"),H.create_fingerprint("easyiot","ZB-DS01")})L.attach_reporting_capabilities(o,{{1,"rpt-dre"}})return{id="zcl.sensors.easyiot_ds01",registrations=o}
