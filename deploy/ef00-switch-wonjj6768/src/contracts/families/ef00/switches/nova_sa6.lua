local e,O,L,B,H,u=require"protocol.tuya",require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"runtime.capability_support",require"st.capabilities"local s,E=B.definition_registry()local c,m,d,D,k={},{},{},"concertmirror08464.",{command_id=0,transaction=256}
local function l(J,b,id_suffix,i,q,n,z,F,N)
local M,G,K=D ..id_suffix,n==e.DP_TYPE_VALUE and e.dp_numeric or e.dp_enum,n==e.DP_TYPE_VALUE and 4 or 1


c[#c+1]=G(J,{name=id_suffix,component=b,endpoint=1,send_policy=k,suppress_optimistic_state=true,
from_device=function(a,_,w)
if w.datatype==n and w.length==K then return z(a)end
end,
to_device=F,
emit=function(f,a)
if not H.supports(f,M,b)then return end
local y=u.get_capability_definition(M,1)return y[i]{value=a,unit=N}
end
})m[#m+1]={capability_id=M,component=b,command_name=q,argument_name=i,mapping_name=id_suffix}
end
local function x(a)
if type(a)=="number"and math.tointeger(a)and a>=0 and a<=43200 then
return a
end
end
for channel,word in ipairs{"One","Two","Three","Four","Five","Six"}do
local b=channel==1 and"main"or"switch"..channel
d[b]=1
c[#c+1]=e.dp_on_off(channel,{name="switch",component=b,endpoint=1,emit=L.switch(),send_policy=k,suppress_optimistic_state=true,
from_device=function(a,_,w)
if w.datatype==e.DP_TYPE_BOOL and w.length==1 then return a end
end
})l(channel+6,b,"sa6Channel"..word .."Countdown","channel"..word .."Countdown","setChannel"..word .."Countdown",e.DP_TYPE_VALUE,x,x,"s")end
local function g(J,id_suffix,i,q,C,I)
l(J,"main",id_suffix,i,q,e.DP_TYPE_ENUM,
function(a)return C[a]end,
function(a)return I[a]end)
end
g(14,"sa6PowerOnBehavior","powerOnBehavior","setPowerOnBehavior",{[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2})g(15,"sa6IndicatorMode","indicatorMode","setIndicatorMode",{[0]="none",[1]="relay",[2]="pos"},{none=0,relay=1,pos=2})
local function h(r,f)
local o,v,A=r.address_header,r.body.zcl_header,f:get_short_address()

if type(A)=="string"then A=tonumber(A,16)end
if o.profile.value~=260 or o.src_endpoint.value~=1 or
o.src_addr.value~=A or v.frame_ctrl:get_frame_type()~=1 or
not v.frame_ctrl:is_direction_set()or v.frame_ctrl:is_mfg_specific_set()then return end
local t=e.parse_datapoint_report(r)if t==nil then return end
for _,J in ipairs(t.datapoints)do
e.apply_datapoint_mapping(f,J,c,{frame=t,endpoint=t.endpoint})end
end
E({profile="switches-nova-sa-6",package_group="switch-basic",component_to_endpoint_map=d,endpoint_to_component_map={[1]="main"},datapoints=c,capability_commands=m,
configure=function(_,f)
e.send_magic_packet(f)e.send_magic_packet(f)e.send_mcu_version_request(f,512)
end,
magic_packet=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,time_start="off",auto_connection_status=true,respond_to_mcu_version_response=false,zcl_configure=false,zcl_clusters={O.cluster_attribute(61184,nil,{name="sa6_alternate_report",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=h})}},{B.create_fingerprint("_TZE28C1000000_gxbdnfrh","TS0601")})return{id="ef00.switches.nova_sa6",registrations=s}
