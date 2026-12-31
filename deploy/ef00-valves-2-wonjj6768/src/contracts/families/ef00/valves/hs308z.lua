local c=require"protocol.tuya"local B,P,L,F,E,K=c.converter,require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.capabilities",require"runtime.capability_support"
local C,J=F.definition_registry()local v,r={},{command_id=0,transaction=256}
local function A(_,_,k)
if k.datatype~=c.DP_TYPE_BOOL then return nil end
if k.value_bytes=="\0"then return false end
if k.value_bytes=="\1"then return true end
end
local function l(j)
return function(b)
if type(b)=="number"and b%1==0 and b>=0 and b<=j then
return b
end
end
end
local function u(j)
local O=l(j)
return function(b,_,k)
if k.datatype==c.DP_TYPE_VALUE and k.length==4 then return O(b)end
end
end
local function a(h,z,o,t,M)
if t then
v[#v+1]={capability_id=h,command_name=t,argument_name=z,mapping_name=o}end
return{name=o,endpoint=1,read_only=t==nil,send_policy=t and r or nil,
emit=function(n,b)
if not K.supports(n,h,"main")then return end
local G=E.get_capability_definition(h,1)return G[z](M and{value=b,unit=M}or{value=b})
end
}
end
local function e(d,N)
local I=B.lookup_from_to(N)
d.from_device=function(b,_,k)
if k.datatype==c.DP_TYPE_ENUM and k.length==1 then return I.from(b)end
end
if not d.read_only then d.to_device=I.to end
return d
end
local function f(d,j)
d.from_device=u(j)if not d.read_only then d.to_device=l(j)end
return d
end
local g,m,q=a("concertmirror08464.hs308zWeatherOnOff","weatherOnOff","hs308z_weather_onoff","setWeatherOnOff"),a("concertmirror08464.hs308zGetWeather","getWeather","hs308z_get_weather"),B.lookup_from_to{OFF=false,ON=true}
local function i(b,n,k)
return q.from(A(b,n,k))
end
g.from_device=i
g.to_device=q.to
m.from_device=i
local w={c.dp_on_off(1,{endpoint=1,emit=L.switch(),from_device=A,send_policy=r,suppress_optimistic_state=true}),c.dp_numeric(7,{name="battery",endpoint=1,read_only=true,from_device=u(100),emit=L.battery()}),c.dp_numeric(9,f(a("concertmirror08464.hs308zTotalIrrigationDuration","totalIrrigationDuration","hs308z_total_irrigation_duration",nil,"s"),0x7FFFFFFF)),c.dp_enum(10,e(a("concertmirror08464.hs308zWeatherDelay","weatherDelay","hs308z_weather_delay","setWeatherDelay"),{cancel=0,hour_12h=1,hour_24h=2,hour_48h=3,hour_72h=4})),c.dp_numeric(11,f(a("concertmirror08464.hs308zCountdown","countdown","hs308z_countdown","setCountdown","s"),86400)),c.dp_enum(12,e(a("concertmirror08464.hs308zValveStatus","valveStatus","hs308z_valve_status"),{auto=0,manual=1,idle=2})),c.dp_enum(13,e(a("concertmirror08464.hs308zCurrentWeather","currentWeather","hs308z_current_weather","setCurrentWeather"),{sunny=0,clear=1,cloud=2,cloudy=3,rainy=4,snow=5,fog=6})),c.dp_binary(14,g),c.dp_numeric(15,f(a("concertmirror08464.hs308zValveDuration","valveDuration","hs308z_valve_duration",nil,"s"),0x7FFFFFFF)),c.dp_enum(101,e(a("concertmirror08464.hs308zWeatherStatus","weatherStatus","hs308z_weather_status"),{sunny=0,cloudy=1,rainy=2,snow=3,null=4})),c.dp_binary(102,m)}
local function p(y,n)
local s,x,H=y.address_header,y.body.zcl_header,n:get_short_address()

if type(H)=="string"then H=tonumber(H,16)end
if s.profile.value~=260 or s.cluster.value~=61184 or
s.src_addr.value~=H or s.src_endpoint.value~=1 or x.cmd.value~=10 or
x.frame_ctrl:get_frame_type()~=1 or not x.frame_ctrl:is_direction_set()or
x.frame_ctrl:is_mfg_specific_set()then return end
local D=c.parse_datapoint_report(y)if D==nil then return end
for _,R in ipairs(D.datapoints)do
c.apply_datapoint_mapping(n,R,w,{frame=D,endpoint=D.endpoint})end
end
J({profile="valves-hs308z",magic_packet=true,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,time_start="off",datapoints=w,capability_commands=v,zcl_clusters={P.cluster_attribute(61184,nil,{name="hs308z_report_alt",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=p})}},{F.create_fingerprint("HYSYIOT","HS308Z"),F.create_fingerprint("_TZD200_y0rvjm11","TS0601")})return{id="ef00.valves.hs308z",registrations=C}
