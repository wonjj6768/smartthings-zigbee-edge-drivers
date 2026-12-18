local u,p,s="table","function","number"
local function z(r)
local m,P,h,O=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function y(t,J)
if type(t)~=u then
t={}end
if type(J)~=u then
return t
end
for N,e in pairs(J)do
t[N]=e
end
return t
end
local function n(t,l)
if type(t)~=u or type(l)~=u then
return t
end
for N,e in pairs(l)do
if t[N]==nil then
t[N]=e
end
end
return t
end
local function G(M,...)
local B=m[M]if type(B)==p then
return B(...)end
return nil
end
local function o(k,j)
local g={}if type(k)=="string"then
g.name=k
else
y(g,k)end
y(g,j)return g
end
local function q()
return{
from=function(e)
if type(e)~=s then
return e
end
if e<=0 then
return 0
end
local Q=10 ^((e-1)/10000)return math.floor(Q+0.5)
end,
to=function(e)
if type(e)~=s then
return e
end
if e<=0 then
return 0
end
local R=10000*(math.log(e)/math.log(10))+1
return math.floor(R+0.5)
end
}
end
local function i(L)
return{
from=function(e)
if type(e)==u then
if L==1 then
if type(e.is_alarm1_set)==p and e:is_alarm1_set()then
return true
end
if type(e.is_alarm2_set)==p and e:is_alarm2_set()then
return true
end
elseif L==4 and type(e.is_tamper_set)==p then
return e:is_tamper_set()elseif e.value~=nil then
e=e.value
else
return e
end
end
if type(e)~=s then
return e
end
return(e&L)~=0
end
}
end
local function w()
return{
from=function(e)
local x
local A
if type(e)==u then
if type(e.is_alarm1_set)==p then x=e:is_alarm1_set()end
if type(e.is_alarm2_set)==p then A=e:is_alarm2_set()end
if x==nil and e.value~=nil then e=e.value end
end
if type(e)==s then
x=(e&1)~=0
A=(e&2)~=0
end
if x==nil or A==nil then return e end
if not x and not A then return"closed"end
if x and not A then return"tilted"end
return"open"
end
}
end
local function b(H)
local v=H and H.body and H.body.zcl_body and H.body.zcl_body.zone_status or nil
if v==nil then
return nil
end
return{raw_value=v.value or v,typed_value=v}
end
local function a(F,E,C)
return{minimum_interval=F,maximum_interval=E,reportable_change=C,read_on_configure=true}
end
local function c(...)
local I={}for _,l in ipairs{...}do
n(I,l)end
return I
end
local function d(M,B,D)
r[M]=function(k,j)
local g=o(k,j)local f,l=g.configure_reporting,D(g)
g.configure_reporting=nil
if f==false then
l.minimum_interval=nil
l.maximum_interval=nil
l.reportable_change=nil
l.physical_reportable_change=nil
l.reporting_defaults=nil
end
n(g,l)return B(g)
end
end
d("temperature",r.temperature_measurement,function()
return c({emit=m.temperature"C",scale=100},a(30,300,50))
end)
d("humidity",r.relative_humidity,function()
return c({emit=m.humidity(),scale=100},a(30,300,100))
end)
d("battery",r.power_configuration_battery,function()
return c({emit=m.battery(),scale=2},a(300,21600,2))
end)
d("battery_voltage",r.power_configuration_battery_voltage,function()
return c({emit=m.voltage(),scale=10},a(300,21600,1))
end)
d("switch",r.on_off,function(j)
local f=j.configure_reporting
j.configure_reporting=nil
if f==false then
return{emit=m.switch()}end
return c({emit=m.switch()},a(0,300,nil))
end)
r.tuya_magic_packet=function(k,j)
local g=o(k,j)n(g,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return r.cluster_attribute(0,65534,g)
end
d("illuminance",r.illuminance_measurement,function(j)
local f=j.configure_reporting
j.configure_reporting=nil
if f==false then
return{emit=m.illuminance(),converter=q(),read_on_configure=true}end
return c({emit=m.illuminance(),converter=q()},a(30,300,100))
end)
r.occupancy=function(k,j)
local g=o(k,j)local K,f=g.ias_zone==true,g.configure_reporting

g.ias_zone=nil
g.configure_reporting=nil
if K then
n(g,c({name="occupancy",emit=m.occupancy(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil)))return r.ias_zone(g)end
if f==false then
n(g,{emit=m.occupancy(),
converter={from=function(e)return e==true or(type(e)==s and(e&1)~=0)end},
read_on_configure=true})return r.occupancy_sensing(g)end
n(g,c({emit=m.occupancy(),
converter={from=function(e)return e==true or(type(e)==s and(e&1)~=0)end}
},a(0,300,nil)))return r.occupancy_sensing(g)
end
d("power",r.electrical_measurement_power,function()
return c({emit=m.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
d("current",r.electrical_measurement_current,function()
return c({emit=m.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
d("voltage",r.electrical_measurement_voltage,function()
return c({emit=m.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
d("energy",r.simple_metering,function()
return{emit=m.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
d("contact",r.ias_zone,function()
return c({name="contact",emit=m.contact(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("contact_alarm_1_or_2",r.ias_zone,function()
return c({name="contact",emit=m.contact(),converter=i(3),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("shelly_handle_position",r.ias_zone,function(j)
return c({name="shelly_handle_position",emit=j.emit or m.shellyBluDoorHandlePosition(),converter=w(),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("water",r.ias_zone,function()
return c({name="water",emit=m.water(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("smoke",r.ias_zone,function()
return c({name="smoke",emit=m.smoke(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("carbon_monoxide",r.ias_zone,function()
return c({name="carbon_monoxide",emit=m.carbon_monoxide(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("motion",r.ias_zone,function(j)
local f=j.configure_reporting
j.configure_reporting=nil
local l={name="motion",emit=m.motion(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if f==false then
return l
end
return c(l,a(30,300,nil))
end)
d("tamper",r.ias_zone,function()
return c({name="tamper",emit=m.tamper(),converter=i(4),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("battery_low",r.ias_zone,function(j)
local f=j.configure_reporting
j.configure_reporting=nil
local l={name="battery_low",emit=G"battery_low",converter=i(8),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if f==false then
return l
end
return c(l,a(0,300,nil))
end)
d("alarm",r.ias_zone,function()
return c({name="alarm",emit=m.alarm(),converter=i(1),ias_configure_method=h.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
end
return z
