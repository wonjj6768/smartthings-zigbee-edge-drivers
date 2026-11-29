local h,B,C="table","function","number"
local function m(w)
local s,D,x,A=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function k(e,v)
if type(e)~=h then
e={}end
if type(v)~=h then
return e
end
for y,t in pairs(v)do
e[y]=t
end
return e
end
local function j(e,a)
if type(e)~=h or type(a)~=h then
return e
end
for y,t in pairs(a)do
if e[y]==nil then
e[y]=t
end
end
return e
end
local function i(b,r)
local c={}if type(b)=="string"then
c.name=b
else
k(c,b)end
k(c,r)return c
end
local function d(q,p,n)
return{minimum_interval=q,maximum_interval=p,reportable_change=n,read_on_configure=true}
end
local function g(...)
local u={}for _,a in ipairs{...}do
j(u,a)end
return u
end
local function f(E,z,o)
w[E]=function(b,r)
local c=i(b,r)local l,a=c.configure_reporting,o(c)
c.configure_reporting=nil
if l==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
j(c,a)return z(c)
end
end
f("power",w.electrical_measurement_power,function()
return g({emit=s.power(),metering_kind="power",poll_interval=300},d(5,300,1))
end)
f("current",w.electrical_measurement_current,function()
return g({emit=s.current(),scale=1000,metering_kind="current",poll_interval=300},d(5,300,1))
end)
f("voltage",w.electrical_measurement_voltage,function()
return g({emit=s.voltage(),metering_kind="voltage",poll_interval=300},d(5,300,1))
end)
f("energy",w.simple_metering,function()
return{emit=s.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return m
