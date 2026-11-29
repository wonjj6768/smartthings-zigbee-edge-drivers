local g,A,C="table","function","number"
local function m(x)
local B,D,v,z=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function k(d,u)
if type(d)~=g then
d={}end
if type(u)~=g then
return d
end
for w,s in pairs(u)do
d[w]=s
end
return d
end
local function i(d,a)
if type(d)~=g or type(a)~=g then
return d
end
for w,s in pairs(a)do
if d[w]==nil then
d[w]=s
end
end
return d
end
local function h(b,r)
local c={}if type(b)=="string"then
c.name=b
else
k(c,b)end
k(c,r)return c
end
local function e(q,p,n)
return{minimum_interval=q,maximum_interval=p,reportable_change=n,read_on_configure=true}
end
local function j(...)
local t={}for _,a in ipairs{...}do
i(t,a)end
return t
end
local function f(E,y,o)
x[E]=function(b,r)
local c=h(b,r)local l,a=c.configure_reporting,o(c)
c.configure_reporting=nil
if l==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
i(c,a)return y(c)
end
end
f("battery",x.power_configuration_battery,function()
return j({emit=B.battery(),scale=2},e(300,21600,2))
end)
f("cover_position",x.window_covering_position,function()
return j({emit=B.shade_level()},e(0,600,1))
end)
f("cover_state",x.window_covering_position,function()
return{name="cover_state",write_only=true}
end)
end
return m
