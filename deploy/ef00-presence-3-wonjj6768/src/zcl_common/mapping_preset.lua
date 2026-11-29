local o,q,n="table","function","number"
local function v(B)
local y,K,s,J=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function u(m,E)
if type(m)~=o then
m={}end
if type(E)~=o then
return m
end
for H,a in pairs(E)do
m[H]=a
end
return m
end
local function h(m,d)
if type(m)~=o or type(d)~=o then
return m
end
for H,a in pairs(d)do
if m[H]==nil then
m[H]=a
end
end
return m
end
local function l(e,k)
local b={}if type(e)=="string"then
b.name=e
else
u(b,e)end
u(b,k)return b
end
local function i()
return{
from=function(a)
if type(a)~=n then
return a
end
if a<=0 then
return 0
end
local M=10 ^((a-1)/10000)return math.floor(M+0.5)
end,
to=function(a)
if type(a)~=n then
return a
end
if a<=0 then
return 0
end
local N=10000*(math.log(a)/math.log(10))+1
return math.floor(N+0.5)
end
}
end
local function t(G)
return{
from=function(a)
if type(a)==o then
if G==1 then
if type(a.is_alarm1_set)==q and a:is_alarm1_set()then
return true
end
if type(a.is_alarm2_set)==q and a:is_alarm2_set()then
return true
end
elseif G==4 and type(a.is_tamper_set)==q then
return a:is_tamper_set()elseif a.value~=nil then
a=a.value
else
return a
end
end
if type(a)~=n then
return a
end
return(a&G)~=0
end
}
end
local function g(C)
local p=C and C.body and C.body.zcl_body and C.body.zcl_body.zone_status or nil
if p==nil then
return nil
end
return{raw_value=p.value or p,typed_value=p}
end
local function f(A,z,w)
return{minimum_interval=A,maximum_interval=z,reportable_change=w,read_on_configure=true}
end
local function j(...)
local D={}for _,d in ipairs{...}do
h(D,d)end
return D
end
local function r(L,I,x)
B[L]=function(e,k)
local b=l(e,k)local c,d=b.configure_reporting,x(b)
b.configure_reporting=nil
if c==false then
d.minimum_interval=nil
d.maximum_interval=nil
d.reportable_change=nil
d.physical_reportable_change=nil
d.reporting_defaults=nil
end
h(b,d)return I(b)
end
end
r("battery",B.power_configuration_battery,function()
return j({emit=y.battery(),scale=2},f(300,21600,2))
end)
r("illuminance",B.illuminance_measurement,function(k)
local c=k.configure_reporting
k.configure_reporting=nil
if c==false then
return{emit=y.illuminance(),converter=i(),read_on_configure=true}end
return j({emit=y.illuminance(),converter=i()},f(30,300,100))
end)
B.occupancy=function(e,k)
local b=l(e,k)local F,c=b.ias_zone==true,b.configure_reporting

b.ias_zone=nil
b.configure_reporting=nil
if F then
h(b,j({name="occupancy",emit=y.occupancy(),converter=t(1),ias_configure_method=s.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=g},f(30,300,nil)))return B.ias_zone(b)end
if c==false then
h(b,{emit=y.occupancy(),
converter={from=function(a)return a==true or(type(a)==n and(a&1)~=0)end},
read_on_configure=true})return B.occupancy_sensing(b)end
h(b,j({emit=y.occupancy(),
converter={from=function(a)return a==true or(type(a)==n and(a&1)~=0)end}
},f(0,300,nil)))return B.occupancy_sensing(b)
end
r("motion",B.ias_zone,function(k)
local c=k.configure_reporting
k.configure_reporting=nil
local d={name="motion",emit=y.motion(),converter=t(1),ias_configure_method=s.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=g,read_on_configure=true}if c==false then
return d
end
return j(d,f(30,300,nil))
end)
end
return v
