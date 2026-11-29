local k,e,E="table","function","number"
local function v(s)
local m,N,J,L=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function u(h,I)
if type(h)~=k then
h={}end
if type(I)~=k then
return h
end
for G,d in pairs(I)do
h[G]=d
end
return h
end
local function q(h,f)
if type(h)~=k or type(f)~=k then
return h
end
for G,d in pairs(f)do
if h[G]==nil then
h[G]=d
end
end
return h
end
local function p(g,o)
local i={}if type(g)=="string"then
i.name=g
else
u(i,g)end
u(i,o)return i
end
local function y(O,w,D,F)
local r={}for G,d in pairs(O)do
r[d]=G
end
if type(F)==k then
for M,h in pairs(F)do
if r[h]~=nil then
r[M]=r[h]end
end
end
return{
from=function(d)
local x=O[d]if x~=nil then
return x
end
if w~=nil then
return w
end
return d
end,
to=function(d)
local x=r[d]if x~=nil then
return x
end
if D~=nil then
return D
end
return d
end
}
end
local function t()
return y{[0]="off",[1]="auto",[3]="cool",[4]="heat",[5]="emergency heat"}
end
local function l()
return{
from=function(d)
local n=d
if type(d)==k then
if type(d.is_heat_on_set)==e and(d:is_heat_on_set()or(type(d.is_heat_second_stage_on_set)==e and d:is_heat_second_stage_on_set()))then
return"heating"end
if type(d.is_cool_on_set)==e and(d:is_cool_on_set()or(type(d.is_cool_second_stage_on_set)==e and d:is_cool_second_stage_on_set()))then
return"cooling"end
if type(d.is_fan_on_set)==e and(d:is_fan_on_set()or
(type(d.is_fan_second_stage_on_set)==e and d:is_fan_second_stage_on_set())or
(type(d.is_fan_third_stage_on_set)==e and d:is_fan_third_stage_on_set()))then
return"fan only"end
n=d.value
end
if type(n)~=E then
return n
end
if(n&9)~=0 then
return"heating"end
if(n&18)~=0 then
return"cooling"end
if(n&100)~=0 then
return"fan only"end
return"idle"
end
}
end
local function a(C,B,z)
return{minimum_interval=C,maximum_interval=B,reportable_change=z,read_on_configure=true}
end
local function c(...)
local H={}for _,f in ipairs{...}do
q(H,f)end
return H
end
local function b(P,K,A)
s[P]=function(g,o)
local i=p(g,o)local j,f=i.configure_reporting,A(i)
i.configure_reporting=nil
if j==false then
f.minimum_interval=nil
f.maximum_interval=nil
f.reportable_change=nil
f.physical_reportable_change=nil
f.reporting_defaults=nil
end
q(i,f)return K(i)
end
end
b("humidity",s.relative_humidity,function()
return c({emit=m.humidity(),scale=100},a(30,300,100))
end)
b("battery",s.power_configuration_battery,function()
return c({emit=m.battery(),scale=2},a(300,21600,2))
end)
b("switch",s.on_off,function(o)
local j=o.configure_reporting
o.configure_reporting=nil
if j==false then
return{emit=m.switch()}end
return c({emit=m.switch()},a(0,300,nil))
end)
b("power",s.electrical_measurement_power,function()
return c({emit=m.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
b("current",s.electrical_measurement_current,function()
return c({emit=m.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
b("voltage",s.electrical_measurement_voltage,function()
return c({emit=m.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
b("energy",s.simple_metering,function()
return{emit=m.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
b("local_temperature",s.thermostat_local_temperature,function()
return c({emit=m.temperature"C",scale=100},a(30,300,50))
end)
b("heating_setpoint",s.thermostat_heating_setpoint,function()
return c({name="current_heating_setpoint",emit=m.heating_setpoint"C",scale=100},a(30,300,50))
end)
b("system_mode",s.thermostat_system_mode,function()
return c({emit=m.thermostat_mode(),converter=t()},a(1,300,nil))
end)
b("cooling_setpoint",s.thermostat_cooling_setpoint,function()
return c({name="current_cooling_setpoint",emit=m.cooling_setpoint"C",scale=100},a(30,300,50))
end)
b("thermostat_operating_state",s.thermostat_running_state,function()
return c({name="thermostat_operating_state",emit=m.thermostat_operating_state(),converter=l()},a(1,300,nil))
end)
end
return v
