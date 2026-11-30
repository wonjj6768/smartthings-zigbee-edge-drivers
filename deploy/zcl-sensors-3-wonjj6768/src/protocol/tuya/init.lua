local x,l,m,t,r,p=require"st.zigbee.data_types",require"st.zigbee.constants",require"st.zigbee.zcl",require"st.zigbee.messages",require"st.zigbee.generic_body",{EF00_CLUSTER=61184,GET_DATA=1,SET_DATA_RESPONSE=2,REPORT_STATUS=5,ACTIVE_STATUS_REPORT=6,MCU_VERSION_RESPONSE=17,SET_TIME=36,CONNECTION_STATUS=37}require"protocol.tuya.runtime.read_only_datapoints"(p,true)
local function u(a,d,payload,j)
j=j or p.EF00_CLUSTER
local q=a:get_endpoint(j)if not q then return false end
local s=m.ZclHeader{cmd=x.ZCLCommandId(d)}if j~=0 then s.frame_ctrl:set_cluster_specific()end
s.frame_ctrl:set_disable_default_response()a:send(t.ZigbeeMessageTx{address_header=t.AddressHeader(l.HUB.ADDR,l.HUB.ENDPOINT,a:get_short_address(),q,l.HA_PROFILE_ID,j),body=m.ZclMessageBody{zcl_header=s,zcl_body=r.GenericBody(payload)}})return true
end
function p.build_base_preset(b)
local f={datapoints=b.datapoints,zcl_clusters=b.zcl_clusters}
function f:start_configuration(a)
local k=false
if b.magic_packet==true then k=self:send_magic_packet(a)end
if b.query_on_configure==true then return self:send_state_request(a)end
return k
end
function f:start_query_timer(...)return false end
function f:stop_query_timer(...)return false end
function f:send_magic_packet(a)
if b.magic_packet~=true then return false end
return u(a,0,string.pack("<I2I2I2I2I2I2",4,0,1,5,7,65534),0)
end
function f:send_state_request(a)
if b.query_on_configure~=true and b.query_on_announce~=true then return false end
return u(a,b.query_command_id or 3,"")
end
function f:apply_preferences_changed(...)return false end
function f:apply_announce(a)
local k=false
if type(b.announce_handler)=="function"then
k=b.announce_handler(a,b)~=false
end
if b.query_on_announce~=true then return k end
a.thread:call_with_delay(b.announce_delay or 0.5,function()self:send_state_request(a)end)
return true
end
function f:send_named_mapping(a,C,A,n)
local y=n and n.component_id or"main"for _,e in ipairs(self.datapoints or{})do
if e.name==C and e.read_only~=true and(e.component or"main")==y then
local o,c=e.to_device or(e.converter and e.converter.to),A
if o then c=o(A,a,n)end
if o and c==nil then return false end
local h,payload=e.datatype
if h==1 and type(c)=="boolean"then
payload=string.char(c and 1 or 0)elseif(h==2 or h==4)and type(c)=="number"and c%1==0
and c>=0 and c<=(h==4 and 255 or 4294967295)then
payload=h==4 and string.char(c)or string.pack(">I4",c)else
return false
end
local v=((a:get_field"__tuya_hybrid_sequence"or 0)+1)%65536
a:set_field("__tuya_hybrid_sequence",v)return u(a,e.command_id or 0,string.pack(">I2",v)..string.char(e.dp,h)..string.pack(">I2",#payload)..payload)end
end
return false
end
function f:apply_message(a,i)
local d=i.body and i.body.zcl_header and i.body.zcl_header.cmd.value
if d==37 and b.auto_connection_status~=false then
local payload=i.body.zcl_body and i.body.zcl_body.body_bytes
if type(payload)=="string"and #payload>=2 then
return u(a,37,string.char(1,0,1))end
return false
end
if b.force_time_updates==true and b.time_start~="off"and
(d==1 or d==2 or d==5 or d==6 or d==36)then
local w=os.time()if d==p.SET_TIME or w>(a:get_field"__tuya_hybrid_time_due"or 0)then
local z,B=b.time_start=="2000"and 946684800 or 0,os.date("!*t",w)
B.isdst=false
local D=os.difftime(w,os.time(B))a:set_field("__tuya_hybrid_time_due",w+3600)u(a,36,string.pack("<I2",8)..string.pack(">I4I4",w-z,w+D-z))end
end
return p.apply_read_only_datapoints(a,i,self.datapoints)
end
return f
end
return p
