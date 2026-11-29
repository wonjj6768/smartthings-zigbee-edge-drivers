local m,I,k="table","function","number"
local function r(F)
local z,J,C,H=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function q(h,B)
if type(h)~=m then
h={}end
if type(B)~=m then
return h
end
for E,c in pairs(B)do
h[E]=c
end
return h
end
local function p(h,b)
if type(h)~=m or type(b)~=m then
return h
end
for E,c in pairs(b)do
if h[E]==nil then
h[E]=c
end
end
return h
end
local function n(e,d)
local f={}if type(e)=="string"then
f.name=e
else
q(f,e)end
q(f,d)return f
end
local function D(c,y,x)
if c<y then
return y
end
if c>x then
return x
end
return c
end
local function s()
return{
from=function(c)
if type(c)~=k then
return c
end
return math.floor(D(c,0,254)*100/254+0.5)
end,
to=function(c)
if type(c)~=k then
return c
end
return math.floor(D(c,0,100)*254/100+0.5)
end
}
end
local function o()
local i=1000000
return{
from=function(c)
if type(c)~=k or c<=0 then
return c
end
return math.floor(i/c+0.5)
end,
to=function(c)
if type(c)~=k or c<=0 then
return c
end
return math.floor(i/c+0.5)
end
}
end
local function g(w,v,t)
return{minimum_interval=w,maximum_interval=v,reportable_change=t,read_on_configure=true}
end
local function j(...)
local A={}for _,b in ipairs{...}do
p(A,b)end
return A
end
local function l(K,G,u)
F[K]=function(e,d)
local f=n(e,d)local a,b=f.configure_reporting,u(f)
f.configure_reporting=nil
if a==false then
b.minimum_interval=nil
b.maximum_interval=nil
b.reportable_change=nil
b.physical_reportable_change=nil
b.reporting_defaults=nil
end
p(f,b)return G(f)
end
end
l("switch",F.on_off,function(d)
local a=d.configure_reporting
d.configure_reporting=nil
if a==false then
return{emit=z.switch()}end
return j({emit=z.switch()},g(0,300,nil))
end)
l("level",F.level_control,function(d)
local a=d.configure_reporting
d.configure_reporting=nil
local b={name="brightness",emit=z.level(),converter=s()}if a==false then return b end
return j(b,g(1,3600,1))
end)
l("color_temperature",F.color_control_temperature,function(d)
local a=d.configure_reporting
d.configure_reporting=nil
local b={name="color_temperature",emit=z.color_temperature(),converter=o(),tx_command_id=10}if a==false then return b end
return j(b,g(1,300,1))
end)
end
return r
