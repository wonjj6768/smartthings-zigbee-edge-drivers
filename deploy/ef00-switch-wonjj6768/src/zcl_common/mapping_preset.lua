local f,z,B="table","function","number"
local function k(D)
local A,C,v,y=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function j(e,u)
if type(e)~=f then
e={}end
if type(u)~=f then
return e
end
for w,s in pairs(u)do
e[w]=s
end
return e
end
local function i(e,a)
if type(e)~=f or type(a)~=f then
return e
end
for w,s in pairs(a)do
if e[w]==nil then
e[w]=s
end
end
return e
end
local function h(b,g)
local c={}if type(b)=="string"then
c.name=b
else
j(c,b)end
j(c,g)return c
end
local function l(p,o,m)
return{minimum_interval=p,maximum_interval=o,reportable_change=m,read_on_configure=true}
end
local function q(...)
local t={}for _,a in ipairs{...}do
i(t,a)end
return t
end
local function r(E,x,n)
D[E]=function(b,g)
local c=h(b,g)local d,a=c.configure_reporting,n(c)
c.configure_reporting=nil
if d==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
i(c,a)return x(c)
end
end
r("switch",D.on_off,function(g)
local d=g.configure_reporting
g.configure_reporting=nil
if d==false then
return{emit=A.switch()}end
return q({emit=A.switch()},l(0,300,nil))
end)
end
return k
