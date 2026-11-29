local e,z,A="table","function","number"
local function j(C)
local D,B,v,y=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function h(d,u)
if type(d)~=e then
d={}end
if type(u)~=e then
return d
end
for w,s in pairs(u)do
d[w]=s
end
return d
end
local function g(d,a)
if type(d)~=e or type(a)~=e then
return d
end
for w,s in pairs(a)do
if d[w]==nil then
d[w]=s
end
end
return d
end
local function f(b,q)
local c={}if type(b)=="string"then
c.name=b
else
h(c,b)end
h(c,q)return c
end
local function k(o,n,l)
return{minimum_interval=o,maximum_interval=n,reportable_change=l,read_on_configure=true}
end
local function p(...)
local t={}for _,a in ipairs{...}do
g(t,a)end
return t
end
local function r(E,x,m)
C[E]=function(b,q)
local c=f(b,q)local i,a=c.configure_reporting,m(c)
c.configure_reporting=nil
if i==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
g(c,a)return x(c)
end
end
r("battery",C.power_configuration_battery,function()
return p({emit=D.battery(),scale=2},k(300,21600,2))
end)
end
return j
