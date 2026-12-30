local h,t,i,a,r=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.data_types",require"st.zigbee.cluster_base"local p,x=i.definition_registry()local b,f,k,d,s,m,j=8,15,"hzc_d726_options","hzc_d726_pending_execute_if_off",{[0]="trailing_edge",[1]="leading_edge"},{trailing_edge=0,leading_edge=1},{off=0,on=1}


local function g(e,o,u,w)
local y=r.write_attribute(e,a.ClusterId(b),a.AttributeId(f),a.Bitmap8((o&254)|u))e:send(y:to_endpoint(w))
end
local function l(e,_,c,n)
local u=j[c]if u==nil then return false end
local o=e:get_field(k)if o==nil then
e:set_field(d,u)return h.read_attribute(e,b,f,n.endpoint)end
g(e,o,u,n.endpoint)return true
end
local function q(c,e,n)
if type(c)=="table"then c=c.value end
e:set_field(k,c)local v=e:get_field(d)if v~=nil then
e:set_field(d,nil)g(e,c,v,n.endpoint)end
return(c&1)==1 and"on"or"off"
end
x({profile="lights-hzc-d726-zg",capability_commands={{capability_id="concertmirror08464.hzcD726OnLevel",command_name="usePreviousOnLevel",mapping_name="hzc_d726_on_level",value="previous"}},zcl_clusters={h.switch{minimum_interval=0,maximum_interval=65000},h.level{minimum_interval=5,maximum_interval=65000,reportable_change=1},h.power{scale=10,ignore_reported_scaler=true,poll_interval=0,read_on_configure=true,minimum_interval=10,maximum_interval=65000,reportable_change=50},h.voltage{scale=10,ignore_reported_scaler=true,poll_interval=0,read_on_configure=true,minimum_interval=10,maximum_interval=65000,reportable_change=50},h.current{scale=100,ignore_reported_scaler=true,poll_interval=0,read_on_configure=true,minimum_interval=10,maximum_interval=65000,reportable_change=5},h.energy{scale=100,ignore_reported_scaler=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,reportable_change=10},h.cluster_attribute(h.CLUSTER_SIMPLE_METERING,1024,{name="hzc_d726_instantaneous_demand",data_type=a.Int24,read_only=true,read_on_refresh=false,
from_device=function(c)return c*10 end,emit=t.power()
}),h.cluster_attribute(b,20,{name="hzc_d726_dimming_speed",data_type=a.Uint8,write_type=a.Uint8,prefer_plain_attribute_write=true,numeric_range={minimum=1,maximum=10,step=1},read_on_configure=true,suppress_optimistic_state=true,emit=t.hzcD726DimmingSpeed()}),h.cluster_attribute(b,45056,{name="hzc_d726_dimmer_mode",data_type=a.Enum8,write_type=a.Enum8,
from_device=function(c)return s[c]end,
to_device=function(c)return m[c]end,
read_on_configure=true,suppress_optimistic_state=true,emit=t.hzcD726DimmerMode()}),h.cluster_attribute(b,17,{name="hzc_d726_on_level",data_type=a.Uint8,write_type=a.Uint8,numeric_range={minimum=1,maximum=254,step=1},
to_device=function(c)
if c=="previous"then return 255 end
return math.tointeger(c)
end,
read_on_configure=true,suppress_optimistic_state=true,emit=t.hzcD726OnLevel()}),h.cluster_attribute(b,f,{name="hzc_d726_execute_if_off",data_type=a.Bitmap8,from_device=q,sender=l,read_on_configure=true,suppress_optimistic_state=true,emit=t.hzcD726ExecuteIfOff()})}},{i.create_fingerprint("HZC","D726-ZG")})h.attach_reporting_capabilities(p,{{1,"rpt-dro"}})return{id="zcl.lights.hzc_d726_zg",registrations=p}
