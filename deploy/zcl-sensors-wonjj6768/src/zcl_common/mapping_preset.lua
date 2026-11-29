local u,m,p="table","function","number"
local function C(o)
local j,ab,f,Z=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function B(s,U)
if type(s)~=u then
s={}end
if type(U)~=u then
return s
end
for S,e in pairs(U)do
s[S]=e
end
return s
end
local function q(s,k)
if type(s)~=u or type(k)~=u then
return s
end
for S,e in pairs(k)do
if s[S]==nil then
s[S]=e
end
end
return s
end
local function P(X,...)
local G=j[X]if type(G)==m then
return G(...)end
return nil
end
local function r(n,l)
local i={}if type(n)=="string"then
i.name=n
else
B(i,n)end
B(i,l)return i
end
local function x(ac,D,L,R)
local z={}for S,e in pairs(ac)do
z[e]=S
end
if type(R)==u then
for aa,s in pairs(R)do
if z[s]~=nil then
z[aa]=z[s]end
end
end
return{
from=function(e)
local F=ac[e]if F~=nil then
return F
end
if D~=nil then
return D
end
return e
end,
to=function(e)
local F=z[e]if F~=nil then
return F
end
if L~=nil then
return L
end
return e
end
}
end
local function Y(e,N,M)
if e<N then
return N
end
if e>M then
return M
end
return e
end
local function E()
return{
from=function(e)
if type(e)~=p then
return e
end
return math.floor(Y(e,0,254)*100/254+0.5)
end,
to=function(e)
if type(e)~=p then
return e
end
return math.floor(Y(e,0,100)*254/100+0.5)
end
}
end
local function t()
return{
from=function(e)
if type(e)~=p then
return e
end
if e<=0 then
return 0
end
local ad=10 ^((e-1)/10000)return math.floor(ad+0.5)
end,
to=function(e)
if type(e)~=p then
return e
end
if e<=0 then
return 0
end
local ae=10000*(math.log(e)/math.log(10))+1
return math.floor(ae+0.5)
end
}
end
local function A()
return x{[0]="off",[1]="auto",[3]="cool",[4]="heat",[5]="emergency heat"}
end
local function O()
return x{[0]="off",[1]="low",[2]="medium",[3]="high",[4]="on",[5]="auto",[6]="turbo"}
end
local function v()
return{
from=function(e)
local y=e
if type(e)==u then
if type(e.is_heat_on_set)==m and(e:is_heat_on_set()or(type(e.is_heat_second_stage_on_set)==m and e:is_heat_second_stage_on_set()))then
return"heating"end
if type(e.is_cool_on_set)==m and(e:is_cool_on_set()or(type(e.is_cool_second_stage_on_set)==m and e:is_cool_second_stage_on_set()))then
return"cooling"end
if type(e.is_fan_on_set)==m and(e:is_fan_on_set()or
(type(e.is_fan_second_stage_on_set)==m and e:is_fan_second_stage_on_set())or
(type(e.is_fan_third_stage_on_set)==m and e:is_fan_third_stage_on_set()))then
return"fan only"end
y=e.value
end
if type(y)~=p then
return y
end
if(y&9)~=0 then
return"heating"end
if(y&18)~=0 then
return"cooling"end
if(y&100)~=0 then
return"fan only"end
return"idle"
end
}
end
local function g(W)
return{
from=function(e)
if type(e)==u then
if W==1 then
if type(e.is_alarm1_set)==m and e:is_alarm1_set()then
return true
end
if type(e.is_alarm2_set)==m and e:is_alarm2_set()then
return true
end
elseif W==4 and type(e.is_tamper_set)==m then
return e:is_tamper_set()elseif e.value~=nil then
e=e.value
else
return e
end
end
if type(e)~=p then
return e
end
return(e&W)~=0
end
}
end
local function b(Q)
local w=Q and Q.body and Q.body.zcl_body and Q.body.zcl_body.zone_status or nil
if w==nil then
return nil
end
return{raw_value=w.value or w,typed_value=w}
end
local function a(K,J,H)
return{minimum_interval=K,maximum_interval=J,reportable_change=H,read_on_configure=true}
end
local function c(...)
local T={}for _,k in ipairs{...}do
q(T,k)end
return T
end
local function d(X,G,I)
o[X]=function(n,l)
local i=r(n,l)local h,k=i.configure_reporting,I(i)
i.configure_reporting=nil
if h==false then
k.minimum_interval=nil
k.maximum_interval=nil
k.reportable_change=nil
k.physical_reportable_change=nil
k.reporting_defaults=nil
end
q(i,k)return G(i)
end
end
d("temperature",o.temperature_measurement,function()
return c({emit=j.temperature"C",scale=100},a(30,300,50))
end)
d("humidity",o.relative_humidity,function()
return c({emit=j.humidity(),scale=100},a(30,300,100))
end)
d("battery",o.power_configuration_battery,function()
return c({emit=j.battery(),scale=2},a(300,21600,2))
end)
d("battery_voltage",o.power_configuration_battery_voltage,function()
return c({emit=j.voltage(),scale=10},a(300,21600,1))
end)
d("switch",o.on_off,function(l)
local h=l.configure_reporting
l.configure_reporting=nil
if h==false then
return{emit=j.switch()}end
return c({emit=j.switch()},a(0,300,nil))
end)
o.tuya_magic_packet=function(n,l)
local i=r(n,l)q(i,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return o.cluster_attribute(0,65534,i)
end
d("level",o.level_control,function(l)
local h=l.configure_reporting
l.configure_reporting=nil
local k={name="brightness",emit=j.level(),converter=E()}if h==false then return k end
return c(k,a(1,3600,1))
end)
d("illuminance",o.illuminance_measurement,function(l)
local h=l.configure_reporting
l.configure_reporting=nil
if h==false then
return{emit=j.illuminance(),converter=t(),read_on_configure=true}end
return c({emit=j.illuminance(),converter=t()},a(30,300,100))
end)
d("pressure",o.pressure_measurement,function()
return c({emit=j.atmospheric_pressure(),scale=10},a(30,300,1))
end)
o.occupancy=function(n,l)
local i=r(n,l)local V,h=i.ias_zone==true,i.configure_reporting

i.ias_zone=nil
i.configure_reporting=nil
if V then
q(i,c({name="occupancy",emit=j.occupancy(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil)))return o.ias_zone(i)end
if h==false then
q(i,{emit=j.occupancy(),
converter={from=function(e)return e==true or(type(e)==p and(e&1)~=0)end},
read_on_configure=true})return o.occupancy_sensing(i)end
q(i,c({emit=j.occupancy(),
converter={from=function(e)return e==true or(type(e)==p and(e&1)~=0)end}
},a(0,300,nil)))return o.occupancy_sensing(i)
end
d("power",o.electrical_measurement_power,function()
return c({emit=j.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
d("current",o.electrical_measurement_current,function()
return c({emit=j.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
d("voltage",o.electrical_measurement_voltage,function()
return c({emit=j.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
d("energy",o.simple_metering,function()
return{emit=j.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
d("local_temperature",o.thermostat_local_temperature,function()
return c({emit=j.temperature"C",scale=100},a(30,300,50))
end)
d("heating_setpoint",o.thermostat_heating_setpoint,function()
return c({name="current_heating_setpoint",emit=j.heating_setpoint"C",scale=100},a(30,300,50))
end)
d("system_mode",o.thermostat_system_mode,function()
return c({emit=j.thermostat_mode(),converter=A()},a(1,300,nil))
end)
d("cooling_setpoint",o.thermostat_cooling_setpoint,function()
return c({name="current_cooling_setpoint",emit=j.cooling_setpoint"C",scale=100},a(30,300,50))
end)
d("thermostat_operating_state",o.thermostat_running_state,function()
return c({name="thermostat_operating_state",emit=j.thermostat_operating_state(),converter=v()},a(1,300,nil))
end)
d("local_temperature_calibration",o.thermostat_local_temperature_calibration,function()
return c({emit=j.ecozyLocalTemperatureCalibration(),scale=10},a(1,300,1))
end)
d("pi_heating_demand",o.thermostat_pi_heating_demand,function()
return c({emit=j.ecozyPiHeatingDemand(),read_only=true},a(1,300,1))
end)
d("fan_mode",o.fan_control_mode,function()
return c({name="fan_mode",emit=j.fan_mode(),converter=O()},a(1,300,nil))
end)
d("contact",o.ias_zone,function()
return c({name="contact",emit=j.contact(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("contact_alarm_1_or_2",o.ias_zone,function()
return c({name="contact",emit=j.contact(),converter=g(3),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("water",o.ias_zone,function()
return c({name="water",emit=j.water(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("water_alarm_1_or_2",o.ias_zone,function()
return c({name="water",emit=j.water(),converter=g(3),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("smoke",o.ias_zone,function()
return c({name="smoke",emit=j.smoke(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("smoke_alarm_1_or_2",o.ias_zone,function()
return c({name="smoke",emit=j.smoke(),converter=g(3),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("gas",o.ias_zone,function()
return c({name="gas",emit=j.gas(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("gas_alarm_2",o.ias_zone,function()
return c({name="gas",emit=j.gas(),converter=g(2),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("gas_alarm_1_or_2",o.ias_zone,function()
return c({name="gas",emit=j.gas(),converter=g(3),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("carbon_monoxide",o.ias_zone,function()
return c({name="carbon_monoxide",emit=j.carbon_monoxide(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("carbon_monoxide_alarm_1_or_2",o.ias_zone,function()
return c({name="carbon_monoxide",emit=j.carbon_monoxide(),converter=g(3),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("motion",o.ias_zone,function(l)
local h=l.configure_reporting
l.configure_reporting=nil
local k={name="motion",emit=j.motion(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if h==false then
return k
end
return c(k,a(30,300,nil))
end)
d("tamper",o.ias_zone,function()
return c({name="tamper",emit=j.tamper(),converter=g(4),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("battery_low",o.ias_zone,function(l)
local h=l.configure_reporting
l.configure_reporting=nil
local k={name="battery_low",emit=P"battery_low",converter=g(8),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if h==false then
return k
end
return c(k,a(0,300,nil))
end)
d("hardware_fault",o.ias_zone,function()
return c({name="hardware_fault",emit=j.hardware_fault(),converter=g(64),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("alarm",o.ias_zone,function()
return c({name="alarm",emit=j.alarm(),converter=g(1),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("alarm_1_or_2",o.ias_zone,function()
return c({name="alarm",emit=j.alarm(),converter=g(3),ias_configure_method=f.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
end
return C
