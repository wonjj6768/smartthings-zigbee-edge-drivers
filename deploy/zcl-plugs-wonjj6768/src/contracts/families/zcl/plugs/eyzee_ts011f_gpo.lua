local P,T,V,r,w,s,A=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.zigbee.zcl.global_commands.read_attribute"local G,X=P.definition_registry()local u,o,t,ON={main=1,switch2=2},{"main","switch2"},{"switch2","main"},6
local function k(a,ep)
if not o[ep]then return false end
for _,J in pairs(a.zigbee_endpoints or{})do
if J.id==ep then return true end
end
return false
end
local function p(a,d,ad,af)
local ep=u[d]if not k(a,ep)then return false end
return T.send_raw_cluster_command(a,ON,ad,af,ep)~=false
end
local function B(a,b,c,g)
if type(c)=="boolean"and g.component_id==b.component then
p(a,b.component,c and 1 or 0,"")end
return true
end
local function aa(c)
if type(c)=="number"and c>=0 and c<=6553.4 then
return math.floor(c*10+0.5)end
end
local function ab(a,j,ae,S)
local on,wait=aa(ae),aa(S)if not on or not wait then return false end
return p(a,j.component,66,string.pack("<BI2I2",0,on,wait))
end
local function aj(n)
if n==0 or n==false then return false end
if n==1 or n==true then return true end
end
local at={LOCK=true,UNLOCK=false}
local function Q(n)
local c=aj(n)if c~=nil then return c and"LOCK"or"UNLOCK"end
end
local function z(a,b,c,g)
if b.read_only or not k(a,b.endpoint)or b.component~=g.component_id then
return false
end
local n=b.to_device(c)if n==nil then return false end
local tx=s.write_attribute(a,w.ClusterId(ON),w.AttributeId(b.attribute_id),b.data_type(n))return a:send(tx:to_endpoint(b.endpoint))~=false
end
local function E(a,b,g)
local H=g and g.zb_rx
if not H or not k(a,b.endpoint)then return false end
local f,e=H.address_header,H.body and H.body.zcl_header
if not f or not e or f.profile.value~=260 or f.cluster.value~=ON
or f.src_endpoint.value~=b.endpoint or g.mfg_code~=nil
or e.frame_ctrl:is_mfg_specific_set()or not e.frame_ctrl:is_direction_set()or e.frame_ctrl:get_frame_type()~=0 then return false end
local ak=e.cmd.value
if ak~=1 and ak~=10 then return false end
local K=false
for _,v in ipairs(H.body.zcl_body.attr_records or{})do
if v.attr_id.value==b.attribute_id then
local D=v.status and v.status.value
if K or(ak==1 and D~=0)or(D~=nil and D~=0)or not v.data_type or v.data_type.value~=b.data_type.ID then return false end
K=true
end
end
return K
end
local x={}
local function Z(b)
local al=b.from_device
if b.data_type==w.Enum8 then
local C=b.converter
al=function(n)
if type(n)=="number"then
local c=C.from(n)if type(c)=="string"then return c end
end
end
b.to_device=function(c)
if type(c)=="string"then
local n=C.to(c)if type(n)=="number"and C.from(n)==c then return n end
end
end
end
b.from_device=function(c,a,g)
if E(a,b,g)then return al(c)end
end
b.suppress_optimistic_state=true
b.read_on_configure=false
if not b.read_only and b.sender==nil then b.sender=z end
x[#x+1]=b
end
for ep,d in ipairs(o)do
Z(T.switch{endpoint=ep,component=d,configure_reporting=false,data_type=w.Boolean,from_device=aj,sender=B})Z(T.tuya_power_outage_memory{name="eyzee_gpo_memory",endpoint=ep,component=d,emit=V.eyzeeGpoPowerMemory()})Z(T.indicator_mode{name=ep==1 and"eyzee_gpo_indicator"or"eyzee_gpo_indicator_rx",endpoint=ep,component="main",read_only=ep~=1,read_on_refresh=ep==1,emit=V.eyzeeGpoIndicatorMode()})Z(T.child_lock{name=ep==1 and"eyzee_gpo_lock"or"eyzee_gpo_lock_rx",endpoint=ep,component="main",read_only=ep~=1,read_on_refresh=false,emit=V.eyzeeGpoChildLock(),from_device=Q,
to_device=function(c)return at[c]end
})end
local function W(a,ep,ac,av)
if not k(a,ep)then return end
local q={}for i,id in ipairs(av)do q[i]=w.AttributeId(id)end
local tx=s.read_attribute(a,w.ClusterId(ac),q[1])tx.body.zcl_body=A.ReadAttribute(q)a:send(tx:to_endpoint(ep))
end
local function N(_,a)
local ep=a:get_endpoint(0)if not k(a,ep)then ep=1 end
W(a,ep,0,{4,0,1,5,7,65534})
end
local function ah(a)
W(a,1,ON,{0,32770,32769})W(a,2,ON,{0,32770})return true
end
local function O(a,ep,an)
if an==nil then return false end
local aq="eyzee_gpo_rx_"..ep
local ar,h=os.time(),a:get_field(aq)or{}for L=#h,1,-1 do
if h[L].expires<=ar then table.remove(h,L)elseif h[L].tsn==an then return true end
end
if #h>=5 then table.remove(h,1)end
h[#h+1]={tsn=an,expires=ar+10}a:set_field(aq,h,{persist=false})return false
end
local function am(m)
if type(m)~="string"or #m<6 then return end
local R,y={},3
while y<=#m do
if y+3>#m then return end
local dp,as,Y=string.unpack(">BBI2",m,y)y=y+4
if y+Y-1>#m then return end
if t[dp]then
if as~=1 or Y~=1 then return end
local n=m:byte(y)if n>1 then return end
R[dp]=n==1 and"on"or"off"end
y=y+Y
end
return R
end
local U={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
local function ag(a,H)
local f,e=H.address_header,H.body and H.body.zcl_header
if not f or not e or f.profile.value~=260 or f.cluster.value~=61184
or not U[e.cmd.value]or e.frame_ctrl:get_frame_type()~=1
or e.frame_ctrl:is_mfg_specific_set()or not e.frame_ctrl:is_direction_set()then return end
local ep=f.src_endpoint.value
if not k(a,ep)then return end
local I=H.body.zcl_body
if type(I)~="table"then return end
local m=I.body_bytes
if m==nil and type(I._serialize)=="function"then m=I:_serialize()end
local F=am(m)if not F or O(a,ep,e.seqno and e.seqno.value)then return end
for id,d in ipairs(t)do
if F[id]and k(a,u[d])then
a:emit_component_event({id=d},r.switch.switch(F[id]))end
end
end
X({profile="plugs-eyzee-ts011f-gpo",component_to_endpoint_map=u,
endpoint_to_component=function(_,ep)return o[ep]end,
zcl_clusters=x,zcl_configure=false,configure=N,parent_refresh=ah,zigbee_message_handler=ag,initial_custom_state_query=false,magic_packet=false,bind_basic_on_configure=false,query_on_configure=false,query_on_announce=false,mcu_version_request_on_configure=false,auto_time=false,auto_connection_status=false,respond_to_mcu_version_response=false,refresh_state_query=false,post_switch_state_query=false,capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",mapping_name="eyzee_gpo_toggle",argument_name="button"},{capability_id="concertmirror08464.eyzeeGpoTimedOn",command_name="turnOnFor",mapping_name="eyzee_gpo_timed",argument_name="onTime"},{capability_id="concertmirror08464.eyzeeGpoTimedOn",command_name="waitAfterOff",mapping_name="eyzee_gpo_wait",argument_name="offWaitTime"}},protocol_writers={
switch=function()return true end,
eyzee_gpo_toggle=function(a,c,j)
return c=="powerToggle"and p(a,j.component,2,"")
end,
eyzee_gpo_timed=function(a,c,j)
local wait=j.args and j.args.offWaitTime
return ab(a,j,c,wait==nil and 0 or wait)
end,
eyzee_gpo_wait=function(a,c,j)
return ab(a,j,0,c)
end
},
runtime_start=function(a)
for ep,d in ipairs(o)do
if k(a,ep)then
a:emit_component_event({id=d},r.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end
return true
end
},{P.create_fingerprint("_TZ3000_6ycqll7a","TS011F")})return{id="zcl.plugs.eyzee_ts011f_gpo",registrations=G}
