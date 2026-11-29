local h,k,z="table","function","number"
local function r(H)
local G,I,w,F=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function q(f,B)
if type(f)~=h then
f={}end
if type(B)~=h then
return f
end
for D,b in pairs(B)do
f[D]=b
end
return f
end
local function n(f,a)
if type(f)~=h or type(a)~=h then
return f
end
for D,b in pairs(a)do
if f[D]==nil then
f[D]=b
end
end
return f
end
local function m(c,l)
local d={}if type(c)=="string"then
d.name=c
else
q(d,c)end
q(d,l)return d
end
local function x(C)
return{
from=function(b)
if type(b)==h then
if C==1 then
if type(b.is_alarm1_set)==k and b:is_alarm1_set()then
return true
end
if type(b.is_alarm2_set)==k and b:is_alarm2_set()then
return true
end
elseif C==4 and type(b.is_tamper_set)==k then
return b:is_tamper_set()elseif b.value~=nil then
b=b.value
else
return b
end
end
if type(b)~=z then
return b
end
return(b&C)~=0
end
}
end
local function g(y)
local i=y and y.body and y.body.zcl_body and y.body.zcl_body.zone_status or nil
if i==nil then
return nil
end
return{raw_value=i.value or i,typed_value=i}
end
local function j(v,u,s)
return{minimum_interval=v,maximum_interval=u,reportable_change=s,read_on_configure=true}
end
local function o(...)
local A={}for _,a in ipairs{...}do
n(A,a)end
return A
end
local function p(J,E,t)
H[J]=function(c,l)
local d=m(c,l)local e,a=d.configure_reporting,t(d)
d.configure_reporting=nil
if e==false then
a.minimum_interval=nil
a.maximum_interval=nil
a.reportable_change=nil
a.physical_reportable_change=nil
a.reporting_defaults=nil
end
n(d,a)return E(d)
end
end
p("battery",H.power_configuration_battery,function()
return o({emit=G.battery(),scale=2},j(300,21600,2))
end)
p("motion",H.ias_zone,function(l)
local e=l.configure_reporting
l.configure_reporting=nil
local a={name="motion",emit=G.motion(),converter=x(1),ias_configure_method=w.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=g,read_on_configure=true}if e==false then
return a
end
return o(a,j(30,300,nil))
end)
end
return r
