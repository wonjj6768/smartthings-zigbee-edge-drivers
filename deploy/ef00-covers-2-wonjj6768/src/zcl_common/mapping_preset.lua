local l,G,x="table","function","number"
local function p(w)
local B,I,C,F=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function n(f,A)
if type(f)~=l then
f={}end
if type(A)~=l then
return f
end
for D,i in pairs(A)do
f[D]=i
end
return f
end
local function j(f,c)
if type(f)~=l or type(c)~=l then
return f
end
for D,i in pairs(c)do
if f[D]==nil then
f[D]=i
end
end
return f
end
local function d(a,m)
local b={}if type(a)=="string"then
b.name=a
else
n(b,a)end
n(b,m)return b
end
local function H(i,v,u)
if i<v then
return v
end
if i>u then
return u
end
return i
end
local function h()
return{
from=function(i)
if type(i)~=x then
return i
end
local y=H(i,0,100)if y<=0 then
return"closed"end
if y>=100 then
return"open"end
return"partially open"
end
}
end
local function e(t,s,q)
return{minimum_interval=t,maximum_interval=s,reportable_change=q,read_on_configure=true}
end
local function k(...)
local z={}for _,c in ipairs{...}do
j(z,c)end
return z
end
local function g(J,E,r)
w[J]=function(a,m)
local b=d(a,m)local o,c=b.configure_reporting,r(b)
b.configure_reporting=nil
if o==false then
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.physical_reportable_change=nil
c.reporting_defaults=nil
end
j(b,c)return E(b)
end
end
g("battery",w.power_configuration_battery,function()
return k({emit=B.battery(),scale=2},e(300,21600,2))
end)
w.tuya_magic_packet=function(a,m)
local b=d(a,m)j(b,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return w.cluster_attribute(0,65534,b)
end
g("cover_position",w.window_covering_position,function()
return k({emit=B.shade_level()},e(0,600,1))
end)
g("cover_state",w.window_covering_position,function()
return{name="cover_state",write_only=true}
end)
g("window_shade_state",w.window_covering_position,function()
return k({name="window_shade_state",emit=B.shade_state(),converter=h()},e(0,600,1))
end)
end
return p
