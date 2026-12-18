local l,B,C="table","function","number"
local function n(t)
local s,D,x,A=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function m(h,w)
if type(h)~=l then
h={}end
if type(w)~=l then
return h
end
for y,u in pairs(w)do
h[y]=u
end
return h
end
local function k(h,c)
if type(h)~=l or type(c)~=l then
return h
end
for y,u in pairs(c)do
if h[y]==nil then
h[y]=u
end
end
return h
end
local function g(a,j)
local b={}if type(a)=="string"then
b.name=a
else
m(b,a)end
m(b,j)return b
end
local function d(r,q,o)
return{minimum_interval=r,maximum_interval=q,reportable_change=o,read_on_configure=true}
end
local function i(...)
local v={}for _,c in ipairs{...}do
k(v,c)end
return v
end
local function e(E,z,p)
t[E]=function(a,j)
local b=g(a,j)local f,c=b.configure_reporting,p(b)
b.configure_reporting=nil
if f==false then
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.physical_reportable_change=nil
c.reporting_defaults=nil
end
k(b,c)return z(b)
end
end
e("switch",t.on_off,function(j)
local f=j.configure_reporting
j.configure_reporting=nil
if f==false then
return{emit=s.switch()}end
return i({emit=s.switch()},d(0,300,nil))
end)
t.tuya_magic_packet=function(a,j)
local b=g(a,j)k(b,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return t.cluster_attribute(0,65534,b)
end
e("power",t.electrical_measurement_power,function()
return i({emit=s.power(),metering_kind="power",poll_interval=300},d(5,300,1))
end)
e("current",t.electrical_measurement_current,function()
return i({emit=s.current(),scale=1000,metering_kind="current",poll_interval=300},d(5,300,1))
end)
e("voltage",t.electrical_measurement_voltage,function()
return i({emit=s.voltage(),metering_kind="voltage",poll_interval=300},d(5,300,1))
end)
e("energy",t.simple_metering,function()
return{emit=s.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return n
