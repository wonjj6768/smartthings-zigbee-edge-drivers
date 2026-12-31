local m,o,q="table","function","number"
local function t(C)
local A,J,y,I=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function s(j,E)
if type(j)~=m then
j={}end
if type(E)~=m then
return j
end
for G,a in pairs(E)do
j[G]=a
end
return j
end
local function r(j,b)
if type(j)~=m or type(b)~=m then
return j
end
for G,a in pairs(b)do
if j[G]==nil then
j[G]=a
end
end
return j
end
local function p(e,k)
local f={}if type(e)=="string"then
f.name=e
else
s(f,e)end
s(f,k)return f
end
local function g()
return{
from=function(a)
if type(a)~=q then
return a
end
if a<=0 then
return 0
end
local L=10 ^((a-1)/10000)return math.floor(L+0.5)
end,
to=function(a)
if type(a)~=q then
return a
end
if a<=0 then
return 0
end
local M=10000*(math.log(a)/math.log(10))+1
return math.floor(M+0.5)
end
}
end
local function z(F)
return{
from=function(a)
if type(a)==m then
if F==1 then
if type(a.is_alarm1_set)==o and a:is_alarm1_set()then
return true
end
if type(a.is_alarm2_set)==o and a:is_alarm2_set()then
return true
end
elseif F==4 and type(a.is_tamper_set)==o then
return a:is_tamper_set()elseif a.value~=nil then
a=a.value
else
return a
end
end
if type(a)~=q then
return a
end
return(a&F)~=0
end
}
end
local function l(B)
local n=B and B.body and B.body.zcl_body and B.body.zcl_body.zone_status or nil
if n==nil then
return nil
end
return{raw_value=n.value or n,typed_value=n}
end
local function d(x,w,u)
return{minimum_interval=x,maximum_interval=w,reportable_change=u,read_on_configure=true}
end
local function h(...)
local D={}for _,b in ipairs{...}do
r(D,b)end
return D
end
local function i(K,H,v)
C[K]=function(e,k)
local f=p(e,k)local c,b=f.configure_reporting,v(f)
f.configure_reporting=nil
if c==false then
b.minimum_interval=nil
b.maximum_interval=nil
b.reportable_change=nil
b.physical_reportable_change=nil
b.reporting_defaults=nil
end
r(f,b)return H(f)
end
end
i("temperature",C.temperature_measurement,function()
return h({emit=A.temperature"C",scale=100},d(30,300,50))
end)
i("humidity",C.relative_humidity,function()
return h({emit=A.humidity(),scale=100},d(30,300,100))
end)
i("battery",C.power_configuration_battery,function()
return h({emit=A.battery(),scale=2},d(300,21600,2))
end)
i("illuminance",C.illuminance_measurement,function(k)
local c=k.configure_reporting
k.configure_reporting=nil
if c==false then
return{emit=A.illuminance(),converter=g(),read_on_configure=true}end
return h({emit=A.illuminance(),converter=g()},d(30,300,100))
end)
i("motion",C.ias_zone,function(k)
local c=k.configure_reporting
k.configure_reporting=nil
local b={name="motion",emit=A.motion(),converter=z(1),ias_configure_method=y.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=l,read_on_configure=true}if c==false then
return b
end
return h(b,d(30,300,nil))
end)
end
return t
