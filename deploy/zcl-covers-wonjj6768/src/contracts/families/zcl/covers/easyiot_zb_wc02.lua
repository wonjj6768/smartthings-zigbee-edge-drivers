local L,l,u,z,j=require"contracts.helpers.family",require"contracts.helpers.easyiot_zb_wc02",require"protocol.zcl",require"st.zigbee.data_types",require"st.capabilities"local m,P=L.definition_registry()local o,A,J=258,1796,"wc02:invert_cover"

local function M(b,g)
local v=b:get_endpoint(g)if v and b:supports_server_cluster(g,v)then return v end
for _,q in pairs(b.zigbee_endpoints or{})do
if q.id and b:supports_server_cluster(g,q.id)then return q.id end
end
end
local function k(b,s)
local e={}for _,q in pairs(b.zigbee_endpoints or{})do
if q.id and b:supports_server_cluster(o,q.id)then
e[#e+1]=q.id
end
end
table.sort(e)for _,v in ipairs(e)do
if s then
u.bind_cluster(b,o,s.environment_info.hub_zigbee_eui,v)u.configure_reporting(b,{cluster=o,attribute=8,data_type=z.Uint8,minimum_interval=1,maximum_interval=65000,reportable_change=z.Uint8(1)},v,{auto_endpoint=true})end
u.read_attribute(b,o,8,v)end
return #e>0
end
local function O(y)
return y==nil or y=="main"
end
local function p(b)
return b:get_field(J)=="on"
end
local function n(b)
b:emit_component_event({id="main"},j["concertmirror08464.wc02InvertCover"].invertCover(p(b)and"on"or"off"))
end
local function E(b,X,g,Q)
local a,i=X and X.address_header,X and X.body
local h=i and i.zcl_header
local f,S=h and h.frame_ctrl and h.frame_ctrl.value,Q and 9 or 8

if not a or not h or h.mfg_code~=nil or not h.cmd or(f~=S and f~=S+16)or not a.src_addr or a.src_addr.value~=b:get_short_address()or not a.profile or a.profile.value~=260
or not a.cluster or a.cluster.value~=g
or not a.src_endpoint or not a.src_endpoint.value
or not b:supports_server_cluster(g,a.src_endpoint.value)then return end
return h.cmd.value,i.zcl_body
end
local function B(U,b,R)
local K,i=E(b,R.zb_rx,o,false)if(K~=10 and K~=1)or not i or R.mfg_code~=nil then return end
local I=false
for _,r in ipairs(i.attr_records or{})do
if r.attr_id and r.attr_id.value==8 then
local C=r.status and r.status.value
if I or(K==1 and C~=0)or(C~=nil and C~=0)or not r.data_type or r.data_type.value~=32 or not r.data or r.data.value~=U then return end
I=true
end
end
if I then return l.position(U,p(b))end
end
local function ae(U,b,R)
local T=B(U,b,R)if T~=nil then return T==0 and"closed"or"open"end
end
local function W(b,X)
local K,i=E(b,X,A,true)if K~=1 or not i then return end
local af=l.receive_hex(i.body_bytes)if af~=nil then
b:emit_component_event({id="main"},j["concertmirror08464.wc02LastReceivedCommand"].lastReceivedCommand(af))end
end
local function Z(b,F,d,V)
local v=M(b,o)if not v or not O(V.component_id)then return false end
local id,bytes
if F.name=="cover_position"then
local H=l.position(d,p(b))if H==nil then return false end
id,bytes=5,string.char(H)elseif F.name=="cover_state"then
id,bytes=l.action(d),""end
if id==nil then return false end
return u.send_raw_cluster_command(b,o,id,bytes,v)~=false
end
local function D(b,G,c)
if not G or not O(c.component)then return false end
local v=M(b,A)if not v then return false end
return u.send_raw_cluster_command(b,A,2,G,v,nil,nil,true)~=false
end
local function w(t,d,c,aa)
local N=type(c)=="table"and c.args
if type(N)~="table"or not O(c.component)or type(d)~="string"or N[t]~=d then return false end
if aa then
for ai in pairs(N)do if ai~=t then return false end end
end
return true
end
local function x(t)
return function(b,d,c)
if not w(t,d,c)then return false end
return D(b,l.serial(t,c.args),c)
end
end
local Y={wc02_baud_rate=x"baudRate",wc02_parity=x"parity",wc02_stop_bits=x"stopBits",
wc02_send_command=function(b,d,c)
if not w("sendCommand",d,c,true)then return false end
return D(b,l.send_hex(d),c)
end,
wc02_invert_cover=function(b,d,c)
if not w("invertCover",d,c,true)or(d~="on"and d~="off")then return false end
b:set_field(J,d,{persist=true})n(b)k(b)return true
end
}P({profile="covers-easyiot-zb-wc02",package_group="covers",zcl_clusters={u.cover_position{component="main",data_type=z.Uint8,configure_reporting=false,reporting_defaults={minimum_interval=1,maximum_interval=65000,reportable_change=1,all_endpoints=true},read_on_configure=false,read_on_refresh=false,from_device=B,sender=Z,suppress_optimistic_state=true},u.window_shade_state{component="main",data_type=z.Uint8,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,from_device=ae},u.cover_state{component="main",sender=Z,suppress_optimistic_state=true}},capability_commands={{capability_id="concertmirror08464.wc02SendCommand",command_name="sendCommand",mapping_name="wc02_send_command",argument_name="sendCommand"},{capability_id="concertmirror08464.wc02BaudRate",command_name="setBaudRate",mapping_name="wc02_baud_rate",argument_name="baudRate"},{capability_id="concertmirror08464.wc02Parity",command_name="setParity",mapping_name="wc02_parity",argument_name="parity"},{capability_id="concertmirror08464.wc02StopBits",command_name="setStopBits",mapping_name="wc02_stop_bits",argument_name="stopBits"},{capability_id="concertmirror08464.wc02InvertCover",command_name="setInvertCover",mapping_name="wc02_invert_cover",argument_name="invertCover"}},protocol_writers=Y,runtime_start=n,zigbee_message_handler=W,
configure=function(s,b)return k(b,s)end,
parent_refresh=function(b)return k(b)end
},{L.create_fingerprint("easyiot","ZB-WC02")})u.attach_reporting_capabilities(m,{{1,"rpt-zgw"}})return{id="zcl.covers.easyiot_zb_wc02",registrations=m}
