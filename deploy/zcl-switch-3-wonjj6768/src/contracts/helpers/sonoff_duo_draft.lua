local C,e,B,p,az,aI,ad,D,P,ae,ap,M=require"protocol.zcl",require"contracts.helpers.sonoff_duo_codec",require"contracts.helpers.sonoff_duo_pending",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.capabilities",require"st.zigbee.messages",require"st.zigbee.constants",require"st.zigbee.zcl",require"st.zigbee.generic_body",require"log",{}local av,x={[16]=p.Boolean,[24]=p.Bitmap8,[32]=p.Uint8,[33]=p.Uint16,[41]=p.Int16,[48]=p.Enum8,[66]=p.CharString},{[1]="main",[2]="switchTwo"}
local function ag(value)
value=e.scalar(value)if type(value)=="number"then return value end
if type(value)=="string"then return tonumber(value,16)end
end
local function L(b,y)
local g,ac=ag(y.address_header.src_addr),ag(b:get_short_address())return g~=nil and ac~=nil and g==ac
end
local function ah(b,w,v,endpoint,l,ar,ab)
local y=w and w.zb_rx
if not y or not y.body or not y.body.zcl_header or not L(b,y)then return nil end
local a,h=y.address_header,y.body.zcl_header
if e.scalar(a.profile)~=260 or e.scalar(a.cluster)~=v or
e.scalar(a.src_endpoint)~=endpoint or h.frame_ctrl:is_mfg_specific_set()then return nil end
local n,o=e.scalar(h.cmd),e.integer(h.seqno,0,255)if o==nil then return nil end
if ab then
if h.frame_ctrl:get_frame_type()~=1 or h.frame_ctrl:is_direction_set()or n~=2 or
e.scalar(y.body_length)~=3 then return nil end
return{rx=y,command=n,sequence=o}end
if h.frame_ctrl:get_frame_type()~=0 or not h.frame_ctrl:is_direction_set()or
(n~=1 and n~=10)then return nil end
for _,s in ipairs(y.body.zcl_body.attr_records or{})do
if e.scalar(s.attr_id)==l then
if s.status and e.scalar(s.status)~=0 then return nil end
if e.scalar(s.data_type)~=ar then return nil end
return{rx=y,command=n,sequence=o,data=s.data}end
end
end
local function u(b,an,id,l,value,aD,aF)
if value==nil then return end
local aM,S=aI.get_capability_definition(id,1),aD and{value=value,unit=aD}or value
b:emit_component_event({id=an},aM[l](S,aF and{state_change=true}or nil))
end
local function U(b,endpoint,v,l,aj,value)
local tx=az.write_attribute(b,p.ClusterId(v),p.AttributeId(l),av[aj](value))tx.body.zcl_header.frame_ctrl:unset_disable_default_response()b:send(tx:to_endpoint(endpoint))
end
local function af(b,s)
local tx=ad.ZigbeeMessageTx{address_header=ad.AddressHeader(D.HUB.ADDR,D.HUB.ENDPOINT,b:get_short_address(),1,D.HA_PROFILE_ID,64529),body=P.ZclMessageBody{zcl_header=P.ZclHeader{cmd=p.ZCLCommandId(2)},zcl_body=ae.GenericBody(s)}}b:send(tx:to_endpoint(1))
end
function M.build(spec)
local t,Y,H,al,G={},{},{},{},{}H[1]={capability_id="momentary",command_name="push",mapping_name="toggle"}
Y.toggle=function(b,_,q)
local ep=({main=1,switchTwo=2})[q.component or"main"]if not ep then return false end
C.send_raw_cluster_command(b,6,2,"",ep,nil,nil,false)C.read_attribute(b,6,0,ep)return true
end
local E="__"..spec.prefix.."_"
local function A(aL,v,l,endpoint,aj,fn,as,k)
k=k or{}k.name,k.endpoint,k.component=aL,endpoint,x[endpoint]k.data_type=av[aj]k.read_only,k.configure_reporting=true,false
k.read_on_configure,k.read_on_refresh,k.suppress_optimistic_state=false,false,true
k.handler=function(b,aw,w)
local g=ah(b,w,v,endpoint,l,aj)if g then fn(b,e.scalar(aw),g,w)end
end
local R=C.cluster_attribute(v,l,k)t[#t+1]=R
if as then al[#al+1]={v,l,endpoint}end
return R
end
local function n(setting,fn)
H[#H+1]={capability_id=setting.id,command_name=setting.command,argument_name=setting.argument,mapping_name=setting.mapping}
Y[setting.mapping]=function(b,value,q)
if(q.component or"main")~=setting.component then return false end
local aa=fn(b,value,q)if aa~=true then ap.warn(spec.model.." rejected "..setting.mapping)else ap.info(spec.model.." accepted "..setting.mapping.."; no physical request-state echo")end
return aa==true
end
end
for ep=1,2 do
local endpoint=ep
local R=A("observed_switch_"..ep,6,0,ep,16,function(b,value)
local ax=e.boolean(value)if ax~=nil then u(b,x[endpoint],"switch","switch",ax and"on"or"off")end
end,true)
R.reporting_defaults={minimum_interval=1,maximum_interval=1800,reportable_change=0}G[#G+1]={cluster=6,attribute=0,data_type=p.Boolean,endpoint=ep,minimum_interval=1,maximum_interval=1800,reportable_change=0}t[#t+1]=C.cluster_attribute(6,nil,{name="switch",endpoint=ep,component=x[ep],write_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,suppress_optimistic_state=true,
sender=function(b,_,value,w)
if w.endpoint~=endpoint or type(value)~="boolean"then return false end
C.send_raw_cluster_command(b,6,value and 1 or 0,"",endpoint,nil,nil,false)C.read_attribute(b,6,0,endpoint)return true
end
})end
local X={}for _,setting in ipairs(spec.settings)do
if setting.kind=="detach"then
X[#X+1]=setting
else
local row=setting
A("observed_"..row.mapping,row.cluster,row.attribute,row.endpoint,row.datatype,
function(b,value)
local Q
if row.kind=="number"then
local aw=e.integer(value,0,65535)Q=aw and aw/2 or nil
elseif row.datatype==16 then
local aA=e.boolean(value)if aA~=nil then Q=aA and"enabled"or"disabled"end
else Q=e.enum_from(value,row.lookup)end
u(b,row.component,row.id,row.attribute_name,Q,row.unit)
end,true)
n(row,function(b,value)
local z
if row.kind=="number"then z=e.half_seconds(value,0.5,3599.5)else z=e.enum_to(value,row.lookup)end
if z==nil then return false end
if row.datatype==16 then z=z==1 end
U(b,row.endpoint,row.cluster,row.attribute,row.datatype,z)C.read_attribute(b,row.cluster,row.attribute,row.endpoint)return true
end)
end
end
A("observed_detach_mask",64529,25,1,24,function(b,value,g)
local V=e.integer(value,0,255)if not V then return end
for _,row in ipairs(X)do
u(b,row.component,row.id,row.attribute_name,(V&(1<<row.bit))~=0 and"enabled"or"disabled")end
local r=b:get_field(E.."detach_pending")if r and g.command==1 and g.sequence==r.sequence then
b:set_field(E.."detach_pending",nil)for aH,aE in pairs(r.bits)do
if aE then V=V|(1<<aH)else V=V&(~(1<<aH)&255)end
end
U(b,1,64529,25,24,V)C.read_attribute(b,64529,25,1)end
end,true)
for _,setting in ipairs(X)do
local row=setting
n(row,function(b,value)
if value~="enabled"and value~="disabled"then return false end
local r=b:get_field(E.."detach_pending")if r then r.bits[row.bit]=value=="enabled";return true end
local o=((b:get_field(E.."rmw_sequence")or 0)%255)+1
b:set_field(E.."rmw_sequence",o)local tx=az.read_attribute(b,p.ClusterId(64529),p.AttributeId(25)):to_endpoint(1)tx.body.zcl_header.seqno=p.Uint8(o)r={sequence=o,bits={[row.bit]=value=="enabled"}}b:set_field(E.."detach_pending",r)b:send(tx)
b.thread:call_with_delay(10,function()
if b:get_field(E.."detach_pending")==r then
b:set_field(E.."detach_pending",nil)ap.warn(spec.model.." detach read timed out; pending request discarded")end
end)
return true
end)
end
A("actual_firmware",0,16384,1,66,function(b,value)
if type(value)=="string"then b:set_field(E.."firmware",value)end
end,true)
local function T(b,endpoint,value,g)
local J=E.."action_"..endpoint
local Z=tostring(e.scalar(g.rx.address_header.cluster))..":"..
tostring(g.command)..":"..tostring(g.sequence)..":"..value
local ak,aB=b:get_field(J),os.time()if ak and ak.signature==Z and aB>=ak.at and aB-ak.at<=2 then return end
b:set_field(J,{signature=Z,at=aB})local row=spec.actions[endpoint]u(b,row.component,row.id,"action",value,nil,true)
end
for ep=1,2 do
local endpoint=ep
A(spec.actions[ep].mapping,64529,40,ep,32,function(b,value,g)
if g.command~=10 or not e.firmware_at_least(b:get_field(E.."firmware"),spec.minimum_firmware)then return end
local am=({[2]="double_click",[3]="long_press",[4]="switch_on",[5]="switch_off"})[value]if am then T(b,endpoint,am,g)end
end,false)
local aC=C.cluster_attribute(6,nil,{name="observed_toggle_"..ep,endpoint=ep,component=x[ep],read_only=true,command_id=2,configure_reporting=false,read_on_configure=false,read_on_refresh=false,
command_extractor=function(y,b)
local g=ah(b,{zb_rx=y},6,endpoint,nil,nil,true)if g then T(b,endpoint,"toggle",g)end
end
})t[#t+1]=aC
G[#G+1]={cluster=64529,attribute=22,data_type=p.Uint8,endpoint=ep,minimum_interval=0,maximum_interval=3600,reportable_change=1}end
local function N(b,value,endpoint)
local S=e.inching(value,endpoint)if not S then return false end
return C.send_raw_cluster_command(b,64529,1,S,endpoint,nil,4742,false)
end
local function K(b,value,o)
local s=e.sequence_array_record(value,o)if not s then return false end
af(b,s)return true
end
for _,setting in ipairs(spec.inching or{})do
local row=setting
n(row,function(b,value)
return N(b,value,row.endpoint)
end)
end
for _,setting in ipairs(spec.sequences or{})do
local row=setting
n(row,function(b,value)
return K(b,value,row.sequence)
end)
end
if spec.sequences then
A(spec.stepper_mapping,64529,34,1,72,function(b,_,g)
if g.command~=10 then return end
local W=e.received_array(g.data)local O=W and e.sequence_reports(W)if not O then ap.warn(spec.model.." stepper SDK array rejected");return end
for i,value in pairs(O)do
local row=spec.sequences[i]u(b,"main",row.id,"summary",e.summary(value))end
end,false)
end
local function I(b,y)
if not spec.sequences or not y or not y.address_header or not y.body or
y.body.NAME~="GenericBody"or y.body.zcl_header~=nil or
type(y.body.body_bytes)~="string"or not L(b,y)then return end
local a,W=y.address_header,y.body.body_bytes
if e.scalar(a.profile)~=260 or e.scalar(a.cluster)~=64529 or
e.scalar(a.src_endpoint)~=1 or e.scalar(a.dest_endpoint)~=D.HUB.ENDPOINT or
e.scalar(y.body_length)~=#W then return end
local O=e.raw_sequence_report(W)if not O then return end
for i,value in pairs(O)do
local row=spec.sequences[i]u(b,"main",row.id,"summary",e.summary(value))end
end
B.attach(spec.pending_groups,n,u,N,K)
local function ai(b)
for _,row in ipairs(al)do C.read_attribute(b,row[1],row[2],row[3])end
end
return{profile=spec.profile,magic_packet=false,initial_custom_state_query=false,query_on_announce=false,component_to_endpoint_map={main=1,switchTwo=2},endpoint_to_component_map=x,zcl_clusters=t,protocol_writers=Y,capability_commands=H,parent_refresh=ai,zigbee_message_handler=spec.sequences and I or nil,
runtime_start=function(b)
b:set_field(E.."detach_pending",nil)b:set_field(E.."firmware",nil)for ep=1,2 do b:set_field(E.."action_"..ep,nil)end
B.restore(b,spec.pending_groups,u)
end,
configure=function(ao,b)
ap.info(spec.model.." configure; read only actual getter attributes")for ep=1,2 do
C.bind_cluster(b,6,ao.environment_info.hub_zigbee_eui,ep)C.bind_cluster(b,64529,ao.environment_info.hub_zigbee_eui,ep)end
for _,aq in ipairs(G)do C.configure_reporting(b,aq,aq.endpoint)end
ai(b)for _,row in ipairs(spec.configure_extra_reads or{})do
C.read_attribute(b,row[1],row[2],row[3])end
end,
announce_handler=function()return true end
}
end
return M
