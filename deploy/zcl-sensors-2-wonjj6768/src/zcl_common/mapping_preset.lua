local t,s,r="table","function","number"
local function x(u)
local q,M,j,L=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function w(p,G)
if type(p)~=t then
p={}end
if type(G)~=t then
return p
end
for K,f in pairs(G)do
p[K]=f
end
return p
end
local function m(p,i)
if type(p)~=t or type(i)~=t then
return p
end
for K,f in pairs(i)do
if p[K]==nil then
p[K]=f
end
end
return p
end
local function D(J,...)
local y=q[J]if type(y)==s then
return y(...)end
return nil
end
local function n(h,l)
local d={}if type(h)=="string"then
d.name=h
else
w(d,h)end
w(d,l)return d
end
local function o()
return{
from=function(f)
if type(f)~=r then
return f
end
if f<=0 then
return 0
end
local N=10 ^((f-1)/10000)return math.floor(N+0.5)
end,
to=function(f)
if type(f)~=r then
return f
end
if f<=0 then
return 0
end
local O=10000*(math.log(f)/math.log(10))+1
return math.floor(O+0.5)
end
}
end
local function k(I)
return{
from=function(f)
if type(f)==t then
if I==1 then
if type(f.is_alarm1_set)==s and f:is_alarm1_set()then
return true
end
if type(f.is_alarm2_set)==s and f:is_alarm2_set()then
return true
end
elseif I==4 and type(f.is_tamper_set)==s then
return f:is_tamper_set()elseif f.value~=nil then
f=f.value
else
return f
end
end
if type(f)~=r then
return f
end
return(f&I)~=0
end
}
end
local function a(E)
local v=E and E.body and E.body.zcl_body and E.body.zcl_body.zone_status or nil
if v==nil then
return nil
end
return{raw_value=v.value or v,typed_value=v}
end
local function b(C,B,z)
return{minimum_interval=C,maximum_interval=B,reportable_change=z,read_on_configure=true}
end
local function c(...)
local F={}for _,i in ipairs{...}do
m(F,i)end
return F
end
local function g(J,y,A)
u[J]=function(h,l)
local d=n(h,l)local e,i=d.configure_reporting,A(d)
d.configure_reporting=nil
if e==false then
i.minimum_interval=nil
i.maximum_interval=nil
i.reportable_change=nil
i.physical_reportable_change=nil
i.reporting_defaults=nil
end
m(d,i)return y(d)
end
end
g("temperature",u.temperature_measurement,function()
return c({emit=q.temperature"C",scale=100},b(30,300,50))
end)
g("humidity",u.relative_humidity,function()
return c({emit=q.humidity(),scale=100},b(30,300,100))
end)
g("battery",u.power_configuration_battery,function()
return c({emit=q.battery(),scale=2},b(300,21600,2))
end)
g("battery_voltage",u.power_configuration_battery_voltage,function()
return c({emit=q.voltage(),scale=10},b(300,21600,1))
end)
u.tuya_magic_packet=function(h,l)
local d=n(h,l)m(d,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return u.cluster_attribute(0,65534,d)
end
g("illuminance",u.illuminance_measurement,function(l)
local e=l.configure_reporting
l.configure_reporting=nil
if e==false then
return{emit=q.illuminance(),converter=o(),read_on_configure=true}end
return c({emit=q.illuminance(),converter=o()},b(30,300,100))
end)
u.occupancy=function(h,l)
local d=n(h,l)local H,e=d.ias_zone==true,d.configure_reporting

d.ias_zone=nil
d.configure_reporting=nil
if H then
m(d,c({name="occupancy",emit=q.occupancy(),converter=k(1),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a},b(30,300,nil)))return u.ias_zone(d)end
if e==false then
m(d,{emit=q.occupancy(),
converter={from=function(f)return f==true or(type(f)==r and(f&1)~=0)end},
read_on_configure=true})return u.occupancy_sensing(d)end
m(d,c({emit=q.occupancy(),
converter={from=function(f)return f==true or(type(f)==r and(f&1)~=0)end}
},b(0,300,nil)))return u.occupancy_sensing(d)
end
g("contact",u.ias_zone,function()
return c({name="contact",emit=q.contact(),converter=k(1),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a},b(30,300,nil))
end)
g("water",u.ias_zone,function()
return c({name="water",emit=q.water(),converter=k(1),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a},b(0,300,nil))
end)
g("smoke",u.ias_zone,function()
return c({name="smoke",emit=q.smoke(),converter=k(1),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a},b(0,180,nil))
end)
g("carbon_monoxide",u.ias_zone,function()
return c({name="carbon_monoxide",emit=q.carbon_monoxide(),converter=k(1),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a},b(0,180,nil))
end)
g("motion",u.ias_zone,function(l)
local e=l.configure_reporting
l.configure_reporting=nil
local i={name="motion",emit=q.motion(),converter=k(1),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a,read_on_configure=true}if e==false then
return i
end
return c(i,b(30,300,nil))
end)
g("tamper",u.ias_zone,function()
return c({name="tamper",emit=q.tamper(),converter=k(4),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a},b(0,300,nil))
end)
g("battery_low",u.ias_zone,function(l)
local e=l.configure_reporting
l.configure_reporting=nil
local i={name="battery_low",emit=D"battery_low",converter=k(8),ias_configure_method=j.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=a,read_on_configure=true}if e==false then
return i
end
return c(i,b(0,300,nil))
end)
end
return x
