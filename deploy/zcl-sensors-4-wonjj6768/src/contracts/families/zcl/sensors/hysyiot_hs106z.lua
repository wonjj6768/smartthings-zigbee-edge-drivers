local S,y,F,s,j=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types"local r,U=S.definition_registry()local D,J,p,o=F.hs106zIlluminance(),F.hs106zRawDisplay(),F.battery(),"hs106z:illuminance_raw"
local function t(a)
return a:get_manufacturer()=="HYSYIOT"and a:get_model()=="HS106Z"
end
local function C(a,E)
if E then a:emit_event(E)end
end
local function q(a)
if t(a)then
C(a,J(a,a:get_field(o)==true and"on"or"off"))end
end
local function K(a,_,value,b)
if not t(a)or(b.component_id and b.component_id~="main")or(value~="on"and value~="off")then return false end
a:set_field(o,value=="on",{persist=true})q(a)return true
end
local function L(a,g,z,P)
if not t(a)or not g then return end
local c,G=g.address_header,g.body and g.body.zcl_header

local O,ep=G and G.frame_ctrl,c and c.src_endpoint and c.src_endpoint.value

if not O or not ep or ep<1 or ep>240 or not c.cluster or c.cluster.value~=z
or not c.profile or c.profile.value~=260 or not G.cmd
or O:get_frame_type()~=P or not O:is_direction_set()or O:is_mfg_specific_set()then return end
local k=a:get_short_address()if type(k)=="string"then k=tonumber(k,16)end
if not k or not c.src_addr or c.src_addr.value~=k then return end
local i=false
for _,n in pairs(a.zigbee_endpoints or{})do
i=true
if n.id==ep then return G.cmd.value end
end
if not i then return G.cmd.value end
end
local function d(a,b,z,V)
local Z=L(a,b.zb_rx,z,0)if Z~=1 and Z~=10 then return end
if b.mfg_code or type(b.typed_value)~="table"or b.typed_value.ID~=V.ID then return end
local value=b.raw_value
if type(value)=="number"and value>=0 and value%1==0 then return value end
end
local function I(_,a,b)
local f=d(a,b,1024,j.Uint16)if f and f<65535 then return f==0 and 0 or 10 ^((f-1)/10000)end
end
local function v(_,a,b)
if a:get_field(o)~=true then return end
local f=d(a,b,1024,j.Uint16)if f and f<65535 then return f end
end
local function Q(_,a,b)
local f=d(a,b,1,j.Uint8)if f and f<=200 then return f/2 end
end
local function X(_,a,b)
local f=d(a,b,1,j.Uint8)if f and f<255 then return f/10 end
end
local function ad(_,a,b)
local f=d(a,b,1,j.Bitmap32)if f and f<=0xFFFFFFFF then return(f&15744015)~=0 end
end
local function H(_,ai)
if ai then return s.batteryLevel.battery.critical()end
return s.batteryLevel.battery.normal()
end
local function M(h,m,A,l)
if(A==2 and l==4)or(A==4 and l==1)or(A==5 and(l==1 or l==2 or l==4))then
local value=0
for af=m,m+l-1 do value=value*256+h:byte(af)end
if value<0x80000000 then return value end
end
end
local function aa(a,g)
local Z=L(a,g,61184,1)if Z~=1 and Z~=2 then return end
local N=g.body.zcl_body
local h=N and N.body_bytes
if type(h)~="string"or #h<2 then return end
local m,ab,u=3,nil,nil
while m<=#h do
if m+3>#h then return end
local dp,A,hi,lo=h:byte(m,m+3)local l=hi*256+lo
m=m+4
if m+l-1>#h then return end
if dp==2 then ab=M(h,m,A,l)elseif dp==4 then u=M(h,m,A,l)end
m=m+l
end
if ab then C(a,D(a,ab))end
if u and u<=100 then C(a,p(a,u))end
end
local function B(R,ag,V,Y,E)
return y.cluster_attribute(1,R,{name=ag,data_type=V,read_only=true,read_on_configure=false,read_on_refresh=false,from_device=Y,emit=E})
end
local function w(a,T)
if not t(a)then return end
local i=false
for _,n in pairs(a.zigbee_endpoints or{})do
i=true
if a:supports_server_cluster(1024,n.id)then
y.read_named_attribute(a,T.zcl_clusters,"hs106z_illuminance",{endpoint=n.id})end
end
if not i then
y.read_named_attribute(a,T.zcl_clusters,"hs106z_illuminance")end
end
local x={profile="sensors-hysyiot-hs106z",magic_packet=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,zcl_configure=false,parent_refresh=w,runtime_start=q,zigbee_message_handler=aa,zcl_clusters={
y.tuya_magic_packet{endpoint=function(a)
local W=a.zigbee_endpoints and a.zigbee_endpoints[1]return W and W.id or a:get_endpoint(0)
end},
y.illuminance{name="hs106z_illuminance",read_only=true,read_on_configure=false,minimum_interval=10,maximum_interval=3600,reportable_change=5,from_device=I,emit=D},y.cluster_attribute(1024,0,{name="hs106z_raw",data_type=j.Uint16,read_only=true,read_on_configure=false,read_on_refresh=false,from_device=v,emit=F.hs106zRaw()}),y.cluster_attribute(1024,nil,{name="hs106z_raw_display",component="main",write_only=true,read_on_configure=false,read_on_refresh=false,suppress_optimistic_state=true,sender=K}),B(33,"battery",j.Uint8,Q,p),B(32,"battery_voltage",j.Uint8,X,F.voltage()),B(62,"battery_alarm_state",j.Bitmap32,ad,H)}}
x.configure=function(_,a)
if not t(a)then return end
y.start_configuration(a,x.zcl_clusters)w(a,x)
end
U(x,{S.create_fingerprint("HYSYIOT","HS106Z")})y.attach_reporting_capabilities(r,{{1,"rpt-hzm"}})return{id="zcl.sensors.hysyiot_hs106z",registrations=r}
