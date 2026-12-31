local i,j=require"protocol.tuya",require"contracts.helpers.family"local e,n=j.definition_registry()local b,a,f={},{},{command_id=i.SET_DATA,transaction=256}
local function h(q,_,l)
if l.datatype==i.DP_TYPE_BOOL and l.length==1 then return q end
end
for channel=1,6 do
local d=channel==1 and"main"or"switch"..channel
a[d]=1
b[channel]=i.dp_on_off(channel,{component=d,endpoint=1,from_device=h,send_policy=f,suppress_optimistic_state=true})end
local function m(p,o)
local k=os.time()local r=os.date("!*t",k)r.isdst=os.date("*t",k).isdst
local g=k+os.difftime(k,os.time(r))return i.apply_time_request(p,o,k,g)
end
n({profile="switches-switch-6",package_group="switch-basic",component_to_endpoint_map=a,endpoint_to_component_map={[1]="main"},datapoints=b,magic_packet=true,query_on_configure=true,query_on_announce=true,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,mcu_version_request_on_configure=false,time_start="1970",time_handler=m},{j.create_fingerprint("_TZE204_ylthygdv","TS0601")})return{id="ef00.switches.milfra_six_gang",registrations=e}
