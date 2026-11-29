local n,G,y="table","function","number"
local function r(p)
local o,I,C,F=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function q(i,B)
if type(i)~=n then
i={}end
if type(B)~=n then
return i
end
for D,l in pairs(B)do
i[D]=l
end
return i
end
local function m(i,f)
if type(i)~=n or type(f)~=n then
return i
end
for D,l in pairs(f)do
if i[D]==nil then
i[D]=l
end
end
return i
end
local function h(d,k)
local e={}if type(d)=="string"then
e.name=d
else
q(e,d)end
q(e,k)return e
end
local function H(l,x,w)
if l<x then
return x
end
if l>w then
return w
end
return l
end
local function j()
return{
from=function(l)
if type(l)~=y then
return l
end
local z=H(l,0,100)if z<=0 then
return"closed"end
if z>=100 then
return"open"end
return"partially open"
end
}
end
local function a(v,u,s)
return{minimum_interval=v,maximum_interval=u,reportable_change=s,read_on_configure=true}
end
local function c(...)
local A={}for _,f in ipairs{...}do
m(A,f)end
return A
end
local function b(J,E,t)
p[J]=function(d,k)
local e=h(d,k)local g,f=e.configure_reporting,t(e)
e.configure_reporting=nil
if g==false then
f.minimum_interval=nil
f.maximum_interval=nil
f.reportable_change=nil
f.physical_reportable_change=nil
f.reporting_defaults=nil
end
m(e,f)return E(e)
end
end
b("battery",p.power_configuration_battery,function()
return c({emit=o.battery(),scale=2},a(300,21600,2))
end)
b("switch",p.on_off,function(k)
local g=k.configure_reporting
k.configure_reporting=nil
if g==false then
return{emit=o.switch()}end
return c({emit=o.switch()},a(0,300,nil))
end)
p.tuya_magic_packet=function(d,k)
local e=h(d,k)m(e,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return p.cluster_attribute(0,65534,e)
end
b("power",p.electrical_measurement_power,function()
return c({emit=o.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
b("current",p.electrical_measurement_current,function()
return c({emit=o.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
b("voltage",p.electrical_measurement_voltage,function()
return c({emit=o.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
b("energy",p.simple_metering,function()
return{emit=o.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
b("cover_position",p.window_covering_position,function()
return c({emit=o.shade_level()},a(0,600,1))
end)
b("cover_state",p.window_covering_position,function()
return{name="cover_state",write_only=true}
end)
b("cover_tilt",p.window_covering_tilt,function()
return c({name="cover_tilt",emit=o.shade_tilt_level(),tx_command_id=8},a(0,600,1))
end)
b("window_shade_state",p.window_covering_position,function()
return c({name="window_shade_state",emit=o.shade_state(),converter=j()},a(0,600,1))
end)
end
return r
