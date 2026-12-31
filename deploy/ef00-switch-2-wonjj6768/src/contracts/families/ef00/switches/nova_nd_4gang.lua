local b=require"protocol.tuya"local u,J,H,v,n,C=b.converter,require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.capabilities",require"runtime.capability_support"
local l,A=v.definition_registry()local a,g,f={},{},{command_id=0,transaction=256}for channel=1,4 do
a[channel]=b.dp_on_off(channel,{name="switch",component=channel==1 and"main"or"switch"..channel,endpoint=1,emit=H.switch(),send_policy=f,suppress_optimistic_state=true})end
local function j(F,suffix,k,B,o,E)
local I,w="concertmirror08464."..suffix,u.lookup_from_to(E)
local q={name=suffix,endpoint=1,send_policy=f,
from_device=function(t,_,D)
if D.datatype==o and D.length==1 then return w.from(t)end
end,
to_device=w.to,
emit=function(c,t)
if not C.supports(c,I,"main")then return end
return n.get_capability_definition(I,1)[k]{value=t}
end
}if o==b.DP_TYPE_BOOL then
a[#a+1]=b.dp_binary(F,q)else
a[#a+1]=b.dp_enum(F,q)end
g[#g+1]={capability_id=I,command_name=B,argument_name=k,mapping_name=suffix}
end
j(14,"novaNd4PowerBehavior","powerBehavior","setPowerBehavior",b.DP_TYPE_ENUM,{off=0,on=1,previous=2})j(15,"novaNd4BacklightMode","backlightMode","setBacklightMode",b.DP_TYPE_ENUM,{off=0,relay=1,position=2})j(16,"novaNd4Backlight","backlight","setBacklight",b.DP_TYPE_BOOL,{ON=true,OFF=false})
local function e(d,c)
local h,p,s=d.address_header,d.body.zcl_header,c:get_short_address()

if type(s)=="string"then s=tonumber(s,16)end
if h.profile.value~=260 or h.src_endpoint.value~=1 or
h.src_addr.value~=s or p.frame_ctrl:get_frame_type()~=1 or
not p.frame_ctrl:is_direction_set()or p.frame_ctrl:is_mfg_specific_set()then return end
local m=b.parse_datapoint_report(d)if m==nil then return end
for _,F in ipairs(m.datapoints)do
b.apply_datapoint_mapping(c,F,a,{frame=m,endpoint=m.endpoint})end
end
local function z(c,d)
local x=os.time()local G=os.date("!*t",x)G.isdst=os.date("*t",x).isdst
local r=x+os.difftime(x,os.time(G))return b.apply_time_request_with_offset(c,d,946684800,x,r)
end
A({profile="switches-nova-nd-4gang",magic_packet=true,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,time_start="2000",time_handler=z,datapoints=a,capability_commands=g,zcl_clusters={J.cluster_attribute(61184,nil,{name="nova_nd_4gang_report_alt",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=e})}},{v.create_fingerprint("_TZE204_tayx2ud6","TS0601")})return{id="ef00.switches.nova_nd_4gang",registrations=l}
