local B,H,w,f,m,v=require"contracts.helpers.family",require"protocol.zcl",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.zigbee.zcl.global_commands.read_attribute"local y,E=B.definition_registry()local s,A,j,g,p={"main","switch2"},{main=1,switch2=2},6,{},{}

local function D(b,endpoint,I,Q)
local k={}for O,P in ipairs(Q)do k[O]=f.AttributeId(P)end
local o=m.read_attribute(b,f.ClusterId(I),k[1])o.body.zcl_body=v.ReadAttribute(k)b:send(o:to_endpoint(endpoint))
end
local function x(b,e,c,d)
if type(c)=="boolean"and d.component_id==e.component then
H.send_raw_cluster_command(b,j,c and 1 or 0,"",e.endpoint)end
return true
end
local function t(b,e,c,d)
local F=e.to_device(c)if F==nil or d.component_id~=e.component then return false end
local o=m.write_attribute(b,f.ClusterId(j),f.AttributeId(e.attribute_id),e.data_type(F))return b:send(o:to_endpoint(e.endpoint))~=false
end
local function i(feature,u,J,P,q,C,endpoint,h,n)
local l,N,z="concertmirror08464."..feature,feature .."_"..endpoint,{}

for c,F in pairs(C)do z[F]=c end
g[#g+1]=H.cluster_attribute(j,P,{name=N,endpoint=endpoint,component=h,data_type=q,read_only=n,configure_reporting=false,read_on_configure=false,read_on_refresh=false,suppress_optimistic_state=true,
sender=t,to_device=function(c)return C[c]end,
from_device=function(c,_,d)
local G=d and d.typed_value
if d and(d.mfg_code~=nil or(type(G)=="table"and G.ID~=q.ID))then return end
if q==f.Boolean then
if c==0 then c=false elseif c==1 then c=true end
end
return z[c]
end,
emit=function(_,c)
local r=w.get_capability_definition(l,1)return r and r[u]{value=c}
end
})if not n then
p[#p+1]={capability_id=l,command_name=J,argument_name=u,mapping_name=N}end
end
for endpoint,h in ipairs(s)do
g[#g+1]=H.switch{endpoint=endpoint,component=h,data_type=f.Boolean,configure_reporting=false,suppress_optimistic_state=true,sender=x}local M=endpoint==1 and"lupusLs12136PowerMemory"or"lupusLs12136RightPowerMemory"i(M,"powerOutageMemory","setPowerOutageMemory",32770,f.Enum8,{off=0,on=1,restore=2},endpoint,h,endpoint~=1)i("lupusLs12136Indicator","indicatorMode","setIndicatorMode",32769,f.Enum8,{off=0,["off/on"]=1,["on/off"]=2,on=3},endpoint,"main",endpoint~=1)i("lupusLs12136ChildLock","childLock","setChildLock",32768,f.Boolean,{LOCK=true,UNLOCK=false},endpoint,"main",endpoint~=1)end
E({profile="plugs-lupus-ls12136",component_to_endpoint_map=A,
endpoint_to_component=function(_,endpoint)return s[endpoint]end,
zcl_clusters=g,capability_commands=p,zcl_configure=false,magic_packet=false,bind_basic_on_configure=false,query_on_configure=false,query_on_announce=false,mcu_version_request_on_configure=false,auto_time=false,auto_connection_status=false,respond_to_mcu_version_response=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,
protocol_writers={switch=function()return true end},
configure=function(L,b)
D(b,b:get_endpoint(0),0,{4,0,1,5,7,65534})H.bind_cluster(b,j,L.environment_info.hub_zigbee_eui,1)
end,
parent_refresh=function(b)
D(b,1,j,{0,32770,32769})D(b,2,j,{0})return true
end
},{B.create_fingerprint("_TZ3000_9dm33lp8","TS011F")})return{id="zcl.plugs.lupus_ls12136",registrations=y}
