local k,D,r="table","function","number"
local function p(A)
local v,E,y,C=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function o(g,x)
if type(g)~=k then
g={}end
if type(x)~=k then
return g
end
for z,h in pairs(x)do
g[z]=h
end
return g
end
local function n(g,a)
if type(g)~=k or type(a)~=k then
return g
end
for z,h in pairs(a)do
if g[z]==nil then
g[z]=h
end
end
return g
end
local function m(b,l)
local c={}if type(b)=="string"then
c.name=b
else
o(c,b)end
o(c,l)return c
end
local function d()
return{
from=function(h)
if type(h)~=r then
return h
end
if h<=0 then
return 0
end
local G=10 ^((h-1)/10000)return math.floor(G+0.5)
end,
to=function(h)
if type(h)~=r then
return h
end
if h<=0 then
return 0
end
local H=10000*(math.log(h)/math.log(10))+1
return math.floor(H+0.5)
end
}
end
local function f(u,t,q)
return{minimum_interval=u,maximum_interval=t,reportable_change=q,read_on_configure=true}
end
local function i(...)
local w={}for _,a in ipairs{...}do
n(w,a)end
return w
end
local function j(F,B,s)
A[F]=function(b,l)
local c=m(b,l)local e,a=c.configure_reporting,s(c)
c.configure_reporting=nil
if e==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
n(c,a)return B(c)
end
end
j("temperature",A.temperature_measurement,function()
return i({emit=v.temperature"C",scale=100},f(30,300,50))
end)
j("humidity",A.relative_humidity,function()
return i({emit=v.humidity(),scale=100},f(30,300,100))
end)
j("illuminance",A.illuminance_measurement,function(l)
local e=l.configure_reporting
l.configure_reporting=nil
if e==false then
return{emit=v.illuminance(),converter=d(),read_on_configure=true}end
return i({emit=v.illuminance(),converter=d()},f(30,300,100))
end)
end
return p
