local y,k,K,s,L,i=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.zcl.clusters".OnOff,require"st.zigbee.data_types"
local u,B=y.definition_registry()local m,j,d,h,n,r,l,p,o=1,6,1794,769,770,1024,0,"_sercomm_telstra_reporting","statelessPowerToggleButton"



local function b(a,D,c,x,P,H)
k.configure_reporting(a,{cluster=D,attribute=c,data_type=x,minimum_interval=P,maximum_interval=65000,reportable_change=H},m)
end
local function t(a)
k.read_attribute(a,d,h,m)k.read_attribute(a,d,n,m)
end
local function g(a)
k.read_attribute(a,d,r,m)k.read_attribute(a,d,l,m)
end
local A={k.switch{endpoint=m,component="main",configure_reporting=false},k.cluster_attribute(d,r,{name="power",endpoint=m,read_only=true,data_type=i.Int24,emit=K.power(),metering_kind="demand"}),k.cluster_attribute(d,l,{name="energy",endpoint=m,read_only=true,data_type=i.Uint48,emit=K.energy(),metering_kind="summation"})}
local function w(J,a)
local N=J.environment_info.hub_zigbee_eui
a:set_field(p,{})k.bind_cluster(a,j,N,m)b(a,j,0,i.Boolean,0)k.read_attribute(a,j,0,m)k.bind_cluster(a,d,N,m)t(a)
end
local function G(a)
k.read_attribute(a,j,0,m)g(a)
end
local function F(a,O)
local q,z=O.address_header,O.body.zcl_header
local I,v=z.cmd.value,z.frame_ctrl
if q.profile.value~=260 or q.src_endpoint.value~=m
or q.cluster.value~=d or v:is_mfg_specific_set()or v:is_cluster_specific_set()or not v:is_direction_set()or(I~=1 and I~=10)then return end
local f=a:get_field(p)for _,e in ipairs(O.body.zcl_body.attr_records or{})do
local c=e.attr_id.value
if(c==h or c==n)and(I==10 or(e.status and e.status.value==0))and e.data_type and e.data_type.value==i.Uint24.ID
and e.data.value>0 and e.data.value<0xFFFFFF then
k.handle_internal_attribute(a,d,c,e.data,{endpoint=m})if f then f[c]=e.data.value end
end
end
if f and f[h]and f[n]then
a:set_field(p,nil)local C=f[n]/f[h]b(a,d,r,i.Int24,10,i.Int24(math.floor(0.005*C)))b(a,d,l,i.Uint48,10,i.Uint48(math.floor(0.1*C)))g(a)end
end
B({profile="plugs-sercomm-telstra",package_group="zcl-plugs",magic_packet=false,zcl_clusters=A,protocol_writers={
sercomm_telstra_toggle=function(a,M,E)
if M~="powerToggle"or(E.component or"main")~="main"or not a:supports_server_cluster(j,m)then return false end
local Q=L.server.commands.Toggle(a):to_endpoint(m)Q.body.zcl_header.frame_ctrl:set_disable_default_response()a:send(Q)return true
end
},capability_commands={{capability_id=o,command_name="setButton",argument_name="button",mapping_name="sercomm_telstra_toggle"}},
runtime_start=function(a)
if a:supports_server_cluster(j,m)then
a:emit_component_event({id="main"},s.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end,
zcl_configure=false,configure=w,parent_refresh=G,zigbee_message_handler=F},{y.create_fingerprint("Sercomm Corp.","SZ-ESW02N-CZ3")})return{id="zcl.plugs.sercomm_telstra",registrations=u}
