local i,F,r="table","function","number"
local function o(G)
local z,H,A,E=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function n(f,y)
if type(f)~=i then
f={}end
if type(y)~=i then
return f
end
for C,e in pairs(y)do
f[C]=e
end
return f
end
local function k(f,a)
if type(f)~=i or type(a)~=i then
return f
end
for C,e in pairs(a)do
if f[C]==nil then
f[C]=e
end
end
return f
end
local function j(c,g)
local d={}if type(c)=="string"then
d.name=c
else
n(d,c)end
n(d,g)return d
end
local function B(e,w,v)
if e<w then
return w
end
if e>v then
return v
end
return e
end
local function p()
return{
from=function(e)
if type(e)~=r then
return e
end
return math.floor(B(e,0,254)*100/254+0.5)
end,
to=function(e)
if type(e)~=r then
return e
end
return math.floor(B(e,0,100)*254/100+0.5)
end
}
end
local function h(u,t,q)
return{minimum_interval=u,maximum_interval=t,reportable_change=q,read_on_configure=true}
end
local function l(...)
local x={}for _,a in ipairs{...}do
k(x,a)end
return x
end
local function m(I,D,s)
G[I]=function(c,g)
local d=j(c,g)local b,a=d.configure_reporting,s(d)
d.configure_reporting=nil
if b==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
k(d,a)return D(d)
end
end
m("switch",G.on_off,function(g)
local b=g.configure_reporting
g.configure_reporting=nil
if b==false then
return{emit=z.switch()}end
return l({emit=z.switch()},h(0,300,nil))
end)
m("level",G.level_control,function(g)
local b=g.configure_reporting
g.configure_reporting=nil
local a={name="brightness",emit=z.level(),converter=p()}if b==false then return a end
return l(a,h(1,3600,1))
end)
end
return o
