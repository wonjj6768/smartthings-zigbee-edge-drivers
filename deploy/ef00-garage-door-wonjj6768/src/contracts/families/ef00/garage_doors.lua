local L,A,ai,o,c,e=require"contracts.helpers.family",require"st.zigbee.device_management",require"log",require"protocol.tuya",require"contracts.families.ef00.garage_door_opener",require"contracts.families.ef00.garage_door_opener_countdown"local x,d=L.definition_registry()local v,O,E,h,p,B,C,w,S,I,aa=0,32801,1,"ts0603_garage_bind_pending","ts0603_garage_report_history","ts0603_garage_app_version","ts0603_garage_mcu_version","ts0603_garage_native_build","ts0603_garage_firmware",{[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},c.definition.datapoints

local function F(ah,a)
local D=ah.environment_info
local M=D and D.hub_zigbee_eui
if type(M)~="string"or #M~=8 then
ai.warn"TS0603 garage Basic bind requires the hub Zigbee EUI"return
end
local ab=os.time()if(a:get_field(h)or 0)>ab then return end
a:set_field(h,ab+10,{persist=false})a:send(A.build_bind_request(a,v,M,E))
end
local function u(a,t)
local H=t and t.zdo_body
local m=H and H.status and H.status.value
if m==nil or(a:get_field(h)or 0)<=os.time()then return end
a:set_field(h,nil)if m==0 then
o.send_magic_packet(a)else
ai.warn(string.format("TS0603 garage Basic bind failed with status 0x%02X",m))end
end
local function f(a,af,k)
if a:get_field(af)~=k then
a:set_field(af,k,{persist=true})end
end
local function n(a)
local X=a:get_field(w)or(a.data and a.data.firmwareFullVersion)if type(X)=="string"and X~=""then
f(a,S,X)return
end
local ad=a:get_field(B)if ad==nil then return end
local zigbee_version,mcu=string.format("%d.%d.%d",ad>>6,(ad>>4)&3,ad&15),a:get_field(C)local U=zigbee_version
if mcu then U="Zigbee module: "..zigbee_version..", MCU module: "..mcu end
f(a,S,U)
end
local function V(a,t)
for _,l in ipairs(t.attr_records or{})do
if(l.status==nil or l.status.value==0)and l.data then
local ag,k=l.attr_id.value,l.data.value
if ag==1 and l.data_type.value==32 and k>0 then
f(a,B,k)elseif ag==16384 and l.data_type.value==66 and k~=""then
f(a,w,k)end
end
end
n(a)
end
local function G(a,ac)
if ac==nil then return false end
local ab,j=os.time(),a:get_field(p)or{}for R=#j,1,-1 do
local ae=j[R]if ae.expires<=ab then
table.remove(j,R)elseif ae.tsn==ac then
return true
end
end
if #j==5 then table.remove(j,1)end
j[#j+1]={tsn=ac,expires=ab+10}a:set_field(p,j,{persist=false})return false
end
local function P(a,i,ac)
local J=o.parse_datapoint_report(i)if not J or G(a,ac)then return end
for R=#J.datapoints,1,-1 do
local W=J.datapoints[R]if W.dp==3 then
if W.datatype==o.DP_TYPE_BOOL and W.length==1 and type(W.value)=="boolean"then
o.apply_datapoint_mapping(a,W,aa,{frame=J,endpoint=E})end
return
end
end
end
local function s(a,i)
local q,t=i.address_header,i.body
if not q or not t or q.src_addr.value~=a:get_short_address()then return end
local Z,K,T=q.profile.value,q.cluster.value,q.src_endpoint.value
if Z==0 and K==O and T==0 then
u(a,t)return
end
if Z~=260 or T~=E then return end
local y,Y=t.zcl_header,t.zcl_body
if not y or not Y then return end
local r,Q=y.cmd.value,y.frame_ctrl.value
if K==v and(Q==8 or Q==24)and(r==1 or r==10)then
V(a,Y)return
end
if K~=o.EF00_CLUSTER or(Q~=9 and Q~=25)then return end
if I[r]then
P(a,i,y.seqno and y.seqno.value)elseif r==o.CONNECTION_STATUS then
local m=o.parse_connection_status(i)if m and m.payload_size==#m.payload-2 then o.send_connection_status(a)end
elseif r==o.MCU_VERSION_RESPONSE then
local z=o.parse_mcu_version_response(i)if z and #z.payload==3 and z.version_raw>0 then
f(a,C,z.version)n(a)end
end
end
local b={}for aj,k in pairs(c.definition)do b[aj]=k end
b.configure=F
b.magic_packet=false
b.query_on_configure=false
b.initial_custom_state_query=false
b.time_start="off"b.auto_connection_status=false
b.message={datapoints=false}b.zigbee_message_handler=s
local g={table.unpack(c.fingerprint_groups[1])}g[#g+1]={manufacturer="_TZE608_pnthwqsg",model="TS0603"}d(b,g)d(c.definition,c.fingerprint_groups[2])d(e.definition,e.fingerprint_groups[1])return{id="ef00.garage_doors",registrations=x}
