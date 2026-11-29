local u,n,r="table","function","number"
local function z(q)
local m,P,g,O=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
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
local function o(t,j)
if type(t)~=u or type(j)~=u then
return t
end
for N,e in pairs(j)do
if t[N]==nil then
t[N]=e
end
end
return t
end
local function G(M,...)
local B=m[M]if type(B)==n then
return B(...)end
return nil
end
local function s(l,k)
local i={}if type(l)=="string"then
i.name=l
else
y(i,l)end
y(i,k)return i
end
local function p()
return{
from=function(e)
if type(e)~=r then
return e
end
if e<=0 then
return 0
end
local Q=10 ^((e-1)/10000)return math.floor(Q+0.5)
end,
to=function(e)
if type(e)~=r then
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
local function h(L)
return{
from=function(e)
if type(e)==u then
if L==1 then
if type(e.is_alarm1_set)==n and e:is_alarm1_set()then
return true
end
if type(e.is_alarm2_set)==n and e:is_alarm2_set()then
return true
end
elseif L==4 and type(e.is_tamper_set)==n then
return e:is_tamper_set()elseif e.value~=nil then
e=e.value
else
return e
end
end
if type(e)~=r then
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
if type(e.is_alarm1_set)==n then x=e:is_alarm1_set()end
if type(e.is_alarm2_set)==n then A=e:is_alarm2_set()end
if x==nil and e.value~=nil then e=e.value end
end
if type(e)==r then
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
local I={}for _,j in ipairs{...}do
o(I,j)end
return I
end
local function d(M,B,D)
q[M]=function(l,k)
local i=s(l,k)local f,j=i.configure_reporting,D(i)
i.configure_reporting=nil
if f==false then
j.minimum_interval=nil
j.maximum_interval=nil
j.reportable_change=nil
j.physical_reportable_change=nil
j.reporting_defaults=nil
end
o(i,j)return B(i)
end
end
d("temperature",q.temperature_measurement,function()
return c({emit=m.temperature"C",scale=100},a(30,300,50))
end)
d("humidity",q.relative_humidity,function()
return c({emit=m.humidity(),scale=100},a(30,300,100))
end)
d("battery",q.power_configuration_battery,function()
return c({emit=m.battery(),scale=2},a(300,21600,2))
end)
d("battery_voltage",q.power_configuration_battery_voltage,function()
return c({emit=m.voltage(),scale=10},a(300,21600,1))
end)
d("switch",q.on_off,function(k)
local f=k.configure_reporting
k.configure_reporting=nil
if f==false then
return{emit=m.switch()}end
return c({emit=m.switch()},a(0,300,nil))
end)
d("illuminance",q.illuminance_measurement,function(k)
local f=k.configure_reporting
k.configure_reporting=nil
if f==false then
return{emit=m.illuminance(),converter=p(),read_on_configure=true}end
return c({emit=m.illuminance(),converter=p()},a(30,300,100))
end)
d("pressure",q.pressure_measurement,function()
return c({emit=m.atmospheric_pressure(),scale=10},a(30,300,1))
end)
q.occupancy=function(l,k)
local i=s(l,k)local K,f=i.ias_zone==true,i.configure_reporting

i.ias_zone=nil
i.configure_reporting=nil
if K then
o(i,c({name="occupancy",emit=m.occupancy(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil)))return q.ias_zone(i)end
if f==false then
o(i,{emit=m.occupancy(),
converter={from=function(e)return e==true or(type(e)==r and(e&1)~=0)end},
read_on_configure=true})return q.occupancy_sensing(i)end
o(i,c({emit=m.occupancy(),
converter={from=function(e)return e==true or(type(e)==r and(e&1)~=0)end}
},a(0,300,nil)))return q.occupancy_sensing(i)
end
d("power",q.electrical_measurement_power,function()
return c({emit=m.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
d("current",q.electrical_measurement_current,function()
return c({emit=m.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
d("voltage",q.electrical_measurement_voltage,function()
return c({emit=m.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
d("energy",q.simple_metering,function()
return{emit=m.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
d("contact",q.ias_zone,function()
return c({name="contact",emit=m.contact(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("contact_alarm_1_or_2",q.ias_zone,function()
return c({name="contact",emit=m.contact(),converter=h(3),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("shelly_handle_position",q.ias_zone,function(k)
return c({name="shelly_handle_position",emit=k.emit or m.shellyBluDoorHandlePosition(),converter=w(),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(30,300,nil))
end)
d("water",q.ias_zone,function()
return c({name="water",emit=m.water(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("smoke",q.ias_zone,function()
return c({name="smoke",emit=m.smoke(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("gas",q.ias_zone,function()
return c({name="gas",emit=m.gas(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("gas_alarm_2",q.ias_zone,function()
return c({name="gas",emit=m.gas(),converter=h(2),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("carbon_monoxide",q.ias_zone,function()
return c({name="carbon_monoxide",emit=m.carbon_monoxide(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,180,nil))
end)
d("motion",q.ias_zone,function(k)
local f=k.configure_reporting
k.configure_reporting=nil
local j={name="motion",emit=m.motion(),converter=h(1),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if f==false then
return j
end
return c(j,a(30,300,nil))
end)
d("tamper",q.ias_zone,function()
return c({name="tamper",emit=m.tamper(),converter=h(4),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b},a(0,300,nil))
end)
d("battery_low",q.ias_zone,function(k)
local f=k.configure_reporting
k.configure_reporting=nil
local j={name="battery_low",emit=G"battery_low",converter=h(8),ias_configure_method=g.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=b,read_on_configure=true}if f==false then
return j
end
return c(j,a(0,300,nil))
end)
end
return z
