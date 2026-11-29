local o,J,l="table","function","number"
local function s(p)
local q,K,F,I=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function r(m,E)
if type(m)~=o then
m={}end
if type(E)~=o then
return m
end
for G,d in pairs(E)do
m[G]=d
end
return m
end
local function n(m,c)
if type(m)~=o or type(c)~=o then
return m
end
for G,d in pairs(c)do
if m[G]==nil then
m[G]=d
end
end
return m
end
local function k(h,i)
local g={}if type(h)=="string"then
g.name=h
else
r(g,h)end
r(g,i)return g
end
local function C(d,B,A)
if d<B then
return B
end
if d>A then
return A
end
return d
end
local function t()
return{
from=function(d)
if type(d)~=l then
return d
end
return math.floor(C(d,0,254)*100/254+0.5)
end,
to=function(d)
if type(d)~=l then
return d
end
return math.floor(C(d,0,100)*254/100+0.5)
end
}
end
local function j()
return{
from=function(d)
if type(d)~=l then
return d
end
return math.floor(C(d,0,254)*100/254+0.5)
end,
to=function(d)
if type(d)~=l then
return d
end
return math.floor(C(d,0,100)*254/100+0.5)
end
}
end
local function a(x,w,u)
return{minimum_interval=x,maximum_interval=w,reportable_change=u,read_on_configure=true}
end
local function f(...)
local D={}for _,c in ipairs{...}do
n(D,c)end
return D
end
local function e(M,H,v)
p[M]=function(h,i)
local g=k(h,i)local b,c=g.configure_reporting,v(g)
g.configure_reporting=nil
if b==false then
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.physical_reportable_change=nil
c.reporting_defaults=nil
end
n(g,c)return H(g)
end
end
e("temperature",p.temperature_measurement,function()
return f({emit=q.temperature"C",scale=100},a(30,300,50))
end)
e("battery",p.power_configuration_battery,function()
return f({emit=q.battery(),scale=2},a(300,21600,2))
end)
e("battery_voltage",p.power_configuration_battery_voltage,function()
return f({emit=q.voltage(),scale=10},a(300,21600,1))
end)
e("switch",p.on_off,function(i)
local b=i.configure_reporting
i.configure_reporting=nil
if b==false then
return{emit=q.switch()}end
return f({emit=q.switch()},a(0,300,nil))
end)
p.tuya_magic_packet=function(h,i)
local g=k(h,i)n(g,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return p.cluster_attribute(0,65534,g)
end
e("level",p.level_control,function(i)
local b=i.configure_reporting
i.configure_reporting=nil
local c={name="brightness",emit=q.level(),converter=t()}if b==false then return c end
return f(c,a(1,3600,1))
end)
e("power",p.electrical_measurement_power,function()
return f({emit=q.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
e("current",p.electrical_measurement_current,function()
return f({emit=q.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
e("voltage",p.electrical_measurement_voltage,function()
return f({emit=q.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
e("energy",p.simple_metering,function()
return{emit=q.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
e("color_hue",p.color_control_hue,function(i)
local b=i.configure_reporting
i.configure_reporting=nil
local c={name="color_hue",emit=q.color_hue(),converter=j(),tx_command_id=0,
to_device=function(d)
local z=j().to(d)return{z,0,0,0,0}
end
}if b==false then return c end
return f(c,a(1,300,1))
end)
e("color_saturation",p.color_control_saturation,function(i)
local b=i.configure_reporting
i.configure_reporting=nil
local c={name="color_saturation",emit=q.color_saturation(),converter=j(),tx_command_id=3,
to_device=function(d)
local z=j().to(d)return{z,0,0,0}
end
}if b==false then return c end
return f(c,a(1,300,1))
end)
p.color=function(h,i)
local g=k(h,i)n(g,{name="color",cluster_id=p.CLUSTER_COLOR_CONTROL,attribute_id=p.ATTR_CURRENT_HUE,write_only=true,tx_command_id=6,
to_device=function(d)
if type(d)~=o then
return d
end
local L,y=j().to(d.hue),j().to(d.saturation)if type(L)~=l or type(y)~=l then
return nil
end
return{L,y,0,0,0}
end
})return p.cluster_attribute(g.cluster_id,g.attribute_id,g)
end
end
return s
