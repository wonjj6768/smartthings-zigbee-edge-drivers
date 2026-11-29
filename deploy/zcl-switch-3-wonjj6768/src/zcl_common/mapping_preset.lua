local i,B,C="table","function","number"
local function n(t)
local s,D,x,A=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function m(g,w)
if type(g)~=i then
g={}end
if type(w)~=i then
return g
end
for y,u in pairs(w)do
g[y]=u
end
return g
end
local function l(g,a)
if type(g)~=i or type(a)~=i then
return g
end
for y,u in pairs(a)do
if g[y]==nil then
g[y]=u
end
end
return g
end
local function k(b,j)
local d={}if type(b)=="string"then
d.name=b
else
m(d,b)end
m(d,j)return d
end
local function c(r,q,o)
return{minimum_interval=r,maximum_interval=q,reportable_change=o,read_on_configure=true}
end
local function h(...)
local v={}for _,a in ipairs{...}do
l(v,a)end
return v
end
local function e(E,z,p)
t[E]=function(b,j)
local d=k(b,j)local f,a=d.configure_reporting,p(d)
d.configure_reporting=nil
if f==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
l(d,a)return z(d)
end
end
e("switch",t.on_off,function(j)
local f=j.configure_reporting
j.configure_reporting=nil
if f==false then
return{emit=s.switch()}end
return h({emit=s.switch()},c(0,300,nil))
end)
e("power",t.electrical_measurement_power,function()
return h({emit=s.power(),metering_kind="power",poll_interval=300},c(5,300,1))
end)
e("current",t.electrical_measurement_current,function()
return h({emit=s.current(),scale=1000,metering_kind="current",poll_interval=300},c(5,300,1))
end)
e("voltage",t.electrical_measurement_voltage,function()
return h({emit=s.voltage(),metering_kind="voltage",poll_interval=300},c(5,300,1))
end)
e("energy",t.simple_metering,function()
return{emit=s.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return n
