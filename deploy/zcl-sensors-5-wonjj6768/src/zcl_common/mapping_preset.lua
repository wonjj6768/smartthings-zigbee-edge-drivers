local h,B,C="table","function","number"
local function m(y)
local v,D,w,A=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function k(e,u)
if type(e)~=h then
e={}end
if type(u)~=h then
return e
end
for x,s in pairs(u)do
e[x]=s
end
return e
end
local function j(e,a)
if type(e)~=h or type(a)~=h then
return e
end
for x,s in pairs(a)do
if e[x]==nil then
e[x]=s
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
local function f(...)
local t={}for _,a in ipairs{...}do
j(t,a)end
return t
end
local function g(E,z,o)
y[E]=function(b,r)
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
g("temperature",y.temperature_measurement,function()
return f({emit=v.temperature"C",scale=100},d(30,300,50))
end)
g("humidity",y.relative_humidity,function()
return f({emit=v.humidity(),scale=100},d(30,300,100))
end)
g("battery",y.power_configuration_battery,function()
return f({emit=v.battery(),scale=2},d(300,21600,2))
end)
end
return m
