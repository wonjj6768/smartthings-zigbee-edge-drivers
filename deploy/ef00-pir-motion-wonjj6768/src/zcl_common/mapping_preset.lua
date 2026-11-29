local function p(E)
local D,F,u,C=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function o(f,y)
if type(f)~="table"then
f={}end
if type(y)~="table"then
return f
end
for A,b in pairs(y)do
f[A]=b
end
return f
end
local function l(f,a)
if type(f)~="table"or type(a)~="table"then
return f
end
for A,b in pairs(a)do
if f[A]==nil then
f[A]=b
end
end
return f
end
local function k(c,j)
local d={}if type(c)=="string"then
d.name=c
else
o(d,c)end
o(d,j)return d
end
local function v(z)
return{
from=function(b)
if type(b)=="table"then
if z==1 then
if type(b.is_alarm1_set)=="function"and b:is_alarm1_set()then
return true
end
if type(b.is_alarm2_set)=="function"and b:is_alarm2_set()then
return true
end
elseif z==4 and type(b.is_tamper_set)=="function"then
return b:is_tamper_set()elseif b.value~=nil then
b=b.value
else
return b
end
end
if type(b)~="number"then
return b
end
return(b&z)~=0
end
}
end
local function g(w)
local h=w and w.body and w.body.zcl_body and w.body.zcl_body.zone_status or nil
if h==nil then
return nil
end
return{raw_value=h.value or h,typed_value=h}
end
local function i(t,s,q)
return{minimum_interval=t,maximum_interval=s,reportable_change=q,read_on_configure=true}
end
local function m(...)
local x={}for _,a in ipairs{...}do
l(x,a)end
return x
end
local function n(G,B,r)
E[G]=function(c,j)
local d=k(c,j)local e,a=d.configure_reporting,r(d)
d.configure_reporting=nil
if e==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
l(d,a)return B(d)
end
end
n("battery",E.power_configuration_battery,function()
return m({emit=D.battery(),scale=2},i(300,21600,2))
end)
n("motion",E.ias_zone,function(j)
local e=j.configure_reporting
j.configure_reporting=nil
local a={name="motion",emit=D.motion(),converter=v(1),ias_configure_method=u.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=g,read_on_configure=true}if e==false then
return a
end
return m(a,i(30,300,nil))
end)
end
return p
