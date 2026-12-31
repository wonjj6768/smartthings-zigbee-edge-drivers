local o,l,C="table","function","number"
local function t(D)
local B,K,m,J=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function s(j,F)
if type(j)~=o then
j={}end
if type(F)~=o then
return j
end
for I,e in pairs(F)do
j[I]=e
end
return j
end
local function r(j,a)
if type(j)~=o or type(a)~=o then
return j
end
for I,e in pairs(a)do
if j[I]==nil then
j[I]=e
end
end
return j
end
local function z(H,...)
local u=B[H]if type(u)==l then
return u(...)end
return nil
end
local function q(f,k)
local g={}if type(f)=="string"then
g.name=f
else
s(g,f)end
s(g,k)return g
end
local function n(G)
return{
from=function(e)
if type(e)==o then
if G==1 then
if type(e.is_alarm1_set)==l and e:is_alarm1_set()then
return true
end
if type(e.is_alarm2_set)==l and e:is_alarm2_set()then
return true
end
elseif G==4 and type(e.is_tamper_set)==l then
return e:is_tamper_set()elseif e.value~=nil then
e=e.value
else
return e
end
end
if type(e)~=C then
return e
end
return(e&G)~=0
end
}
end
local function b(A)
local p=A and A.body and A.body.zcl_body and A.body.zcl_body.zone_status or nil
if p==nil then
return nil
end
return{raw_value=p.value or p,typed_value=p}
end
local function d(y,x,v)
return{minimum_interval=y,maximum_interval=x,reportable_change=v,read_on_configure=true}
end
local function h(...)
local E={}for _,a in ipairs{...}do
r(E,a)end
return E
end
local function i(H,u,w)
D[H]=function(f,k)
local g=q(f,k)local c,a=g.configure_reporting,w(g)
g.configure_reporting=nil
if c==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
r(g,a)return u(g)
end
end
i("battery",D.power_configuration_battery,function()
return h({emit=B.battery(),scale=2},d(300,21600,2))
end)
i("battery_voltage",D.power_configuration_battery_voltage,function()
return h({emit=B.voltage(),scale=10},d(300,21600,1))
end)
i("motion",D.ias_zone,function(k)
local c=k.configure_reporting
k.configure_reporting=nil
local a={name="motion",emit=B.motion(),converter=n(1),ias_configure_method=m.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if c==false then
return a
end
return h(a,d(30,300,nil))
end)
i("tamper",D.ias_zone,function()
return h({name="tamper",emit=B.tamper(),converter=n(4),ias_configure_method=m.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},d(0,300,nil))
end)
i("battery_low",D.ias_zone,function(k)
local c=k.configure_reporting
k.configure_reporting=nil
local a={name="battery_low",emit=z"battery_low",converter=n(8),ias_configure_method=m.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if c==false then
return a
end
return h(a,d(0,300,nil))
end)
end
return t
