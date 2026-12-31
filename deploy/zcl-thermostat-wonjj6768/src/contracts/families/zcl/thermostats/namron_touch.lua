local j,l,i,f,c=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.capabilities",require"st.zigbee.data_types"local d,e=i.definition_registry()local t=i.create_fingerprint
local function p(a)
if type(a)=="table"then return a.value end
return a
end
local function m(a)
return({[0]="off",[1]="auto",[4]="heat",[8]="dryair"})[p(a)]
end
local function n(a)
return({off=0,auto=1,heat=4,dryair=8})[a]
end
local function k(a)
if type(a)~="number"then return nil end
a=math.max(0,math.min(40,math.floor(a*10+0.5)/10))return a
end
local g={profile="thermostats-namron-touch-core",thermostat_supported_modes={"off","auto","dryair","heat"},heating_setpoint_range={minimum=0,maximum=40,step=0.1,unit="C"},
runtime_start=function(h)
h:emit_component_event({id="main"},f.thermostatMode.supportedThermostatModes({"off","auto","dryair","heat"},{visibility={displayed=false}}))h:emit_component_event({id="main"},f.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=0,maximum=40,step=0.1},unit="C"})h:emit_component_event({id="main"},f.thermostatOperatingState.supportedThermostatOperatingStates({"idle","heating"},{visibility={displayed=false}}))
end,
zcl_clusters={j.local_temperature{endpoint=1,read_only=true,minimum_interval=0,maximum_interval=3600,reportable_change=50},j.heating_setpoint{endpoint=1,name="current_heating_setpoint",minimum_interval=0,maximum_interval=3600,reportable_change=10,scale=100,to_device=k},j.thermostat_system_mode{endpoint=1,name="system_mode",emit=l.thermostat_mode(),read_on_configure=true,minimum_interval=0,maximum_interval=3600,reportable_change=0,from_device=m,to_device=n},j.thermostat_running_state{endpoint=1,name="thermostat_operating_state",read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,reportable_change=0,emit=l.thermostat_operating_state()},j.cluster_attribute(516,1,{endpoint=1,name="namron_zcl_touch_child_lock",data_type=c.Enum8,read_on_configure=true,minimum_interval=0,maximum_interval=3600,reportable_change=0,
from_device=function(a)
local s=p(a)if s==0 then return"UNLOCK"end
if s==1 then return"LOCK"end
end,
to_device=function(a)
if a=="LOCK"then return 1 end
if a=="UNLOCK"then return 0 end
end,
emit=l.namronZclTouchChildLock()}),j.cluster_attribute(2820,1291,{endpoint=1,name="power",data_type=c.Int16,metering_kind="power",scale=1,read_only=true,read_on_configure=true,minimum_interval=10,maximum_interval=3600,reportable_change=15,emit=l.power()}),j.cluster_attribute(2820,1285,{endpoint=1,name="voltage",data_type=c.Uint16,metering_kind="voltage",scale=1,read_only=true,read_on_configure=true,minimum_interval=10,maximum_interval=3600,reportable_change=20,emit=l.voltage()}),j.cluster_attribute(2820,1288,{endpoint=1,name="current",data_type=c.Uint16,metering_kind="current",scale=1,read_only=true,read_on_configure=true,minimum_interval=10,maximum_interval=3600,reportable_change=10,emit=l.current()}),j.cluster_attribute(1794,0,{endpoint=1,name="energy",data_type=c.Uint48,metering_kind="energy",scale=1,read_only=true,read_on_configure=true,minimum_interval=300,maximum_interval=3600,reportable_change=257,emit=l.energy()})}}
local function o(r,h)
local u=r.environment_info.hub_zigbee_eui
for _,q in ipairs{513,516,1794,2820}do
j.bind_cluster(h,q,u,1)end
for _,b in ipairs(g.zcl_clusters)do
if b.minimum_interval~=nil and b.attribute_id~=nil then
j.configure_reporting(h,{cluster=b.cluster_id,attribute=b.attribute_id,data_type=b.data_type,minimum_interval=b.minimum_interval,maximum_interval=b.maximum_interval,reportable_change=b.reportable_change},1,{disable_default_response=true})end
end
end
g.configure=o
e(g,{t("NAMRON AS","4512737"),t("NAMRON AS","4512738")})j.attach_reporting_capabilities(d,{{1,"rpt-zld"}})return{id="zcl.thermostats.namron_touch",registrations=d}
