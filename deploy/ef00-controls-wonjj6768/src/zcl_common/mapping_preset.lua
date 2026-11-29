local i,g,B="table","function","number"
local function o(J)
local K,I,v,H=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function n(f,D)
if type(f)~=i then
f={}end
if type(D)~=i then
return f
end
for G,b in pairs(D)do
f[G]=b
end
return f
end
local function m(f,a)
if type(f)~=i or type(a)~=i then
return f
end
for G,b in pairs(a)do
if f[G]==nil then
f[G]=b
end
end
return f
end
local function z(F,...)
local q=K[F]if type(q)==g then
return q(...)end
return nil
end
local function l(c,k)
local d={}if type(c)=="string"then
d.name=c
else
n(d,c)end
n(d,k)return d
end
local function w(E)
return{
from=function(b)
if type(b)==i then
if E==1 then
if type(b.is_alarm1_set)==g and b:is_alarm1_set()then
return true
end
if type(b.is_alarm2_set)==g and b:is_alarm2_set()then
return true
end
elseif E==4 and type(b.is_tamper_set)==g then
return b:is_tamper_set()elseif b.value~=nil then
b=b.value
else
return b
end
end
if type(b)~=B then
return b
end
return(b&E)~=0
end
}
end
local function h(A)
local j=A and A.body and A.body.zcl_body and A.body.zcl_body.zone_status or nil
if j==nil then
return nil
end
return{raw_value=j.value or j,typed_value=j}
end
local function p(u,t,r)
return{minimum_interval=u,maximum_interval=t,reportable_change=r,read_on_configure=true}
end
local function x(...)
local C={}for _,a in ipairs{...}do
m(C,a)end
return C
end
local function y(F,q,s)
J[F]=function(c,k)
local d=l(c,k)local e,a=d.configure_reporting,s(d)
d.configure_reporting=nil
if e==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
m(d,a)return q(d)
end
end
y("battery_low",J.ias_zone,function(k)
local e=k.configure_reporting
k.configure_reporting=nil
local a={name="battery_low",emit=z"battery_low",converter=w(8),ias_configure_method=v.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=h,read_on_configure=true}if e==false then
return a
end
return x(a,p(0,300,nil))
end)
end
return o
