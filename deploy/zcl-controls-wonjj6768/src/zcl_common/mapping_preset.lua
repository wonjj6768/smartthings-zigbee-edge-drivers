local n,q,P="table","function","number"
local function B(p)
local u,z,v,X=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function A(l,U)
if type(l)~=n then
l={}end
if type(U)~=n then
return l
end
for R,g in pairs(U)do
l[R]=g
end
return l
end
local function m(l,c)
if type(l)~=n or type(c)~=n then
return l
end
for R,g in pairs(c)do
if l[R]==nil then
l[R]=g
end
end
return l
end
local function r(W,...)
local F=u[W]if type(F)==q then
return F(...)end
return nil
end
local function h(b,j)
local d={}if type(b)=="string"then
d.name=b
else
A(d,b)end
A(d,j)return d
end
local function o(Z,D,L,Q)
local y={}for R,g in pairs(Z)do
y[g]=R
end
if type(Q)==n then
for Y,l in pairs(Q)do
if y[l]~=nil then
y[Y]=y[l]end
end
end
return{
from=function(g)
local E=Z[g]if E~=nil then
return E
end
if D~=nil then
return D
end
return g
end,
to=function(g)
local E=y[g]if E~=nil then
return E
end
if L~=nil then
return L
end
return g
end
}
end
local function x()
return o({[0]="off",[1]="on",[2]="previous"},nil,nil,{restore="previous"})
end
local function K()
return o{[0]="switch",[1]="scene"}
end
local function C()
return o{[0]="command",[1]="event"}
end
local function s(S,O,c)
return function(b,j)
local d,M=h(b,j),c.converter_factory()m(d,{name=c.name,emit=c.emit,converter=M,
to_device=function(g)
return M.to(g)
end,
data_type=z.Enum8,write_type=z.Enum8,attribute_name=c.attribute_name,mfg_code=c.mfg_code,read_on_configure=true})return p.cluster_attribute(S,O,d)
end
end
local function w(V)
return{
from=function(g)
if type(g)==n then
if V==1 then
if type(g.is_alarm1_set)==q and g:is_alarm1_set()then
return true
end
if type(g.is_alarm2_set)==q and g:is_alarm2_set()then
return true
end
elseif V==4 and type(g.is_tamper_set)==q then
return g:is_tamper_set()elseif g.value~=nil then
g=g.value
else
return g
end
end
if type(g)~=P then
return g
end
return(g&V)~=0
end
}
end
local function k(N)
local t=N and N.body and N.body.zcl_body and N.body.zcl_body.zone_status or nil
if t==nil then
return nil
end
return{raw_value=t.value or t,typed_value=t}
end
local function a(J,I,G)
return{minimum_interval=J,maximum_interval=I,reportable_change=G,read_on_configure=true}
end
local function f(...)
local T={}for _,c in ipairs{...}do
m(T,c)end
return T
end
local function e(W,F,H)
p[W]=function(b,j)
local d=h(b,j)local i,c=d.configure_reporting,H(d)
d.configure_reporting=nil
if i==false then
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.physical_reportable_change=nil
c.reporting_defaults=nil
end
m(d,c)return F(d)
end
end
e("temperature",p.temperature_measurement,function()
return f({emit=u.temperature"C",scale=100},a(30,300,50))
end)
e("humidity",p.relative_humidity,function()
return f({emit=u.humidity(),scale=100},a(30,300,100))
end)
e("battery",p.power_configuration_battery,function()
return f({emit=u.battery(),scale=2},a(300,21600,2))
end)
e("battery_voltage",p.power_configuration_battery_voltage,function()
return f({emit=u.voltage(),scale=10},a(300,21600,1))
end)
e("switch",p.on_off,function(j)
local i=j.configure_reporting
j.configure_reporting=nil
if i==false then
return{emit=u.switch()}end
return f({emit=u.switch()},a(0,300,nil))
end)
p.power_on_behavior=s(p.CLUSTER_ON_OFF,32770,{name="power_on_behavior",emit=r"power_on_behavior",attribute_name="tuyaPowerOnBehavior",converter_factory=x})
p.tuya_magic_packet=function(b,j)
local d=h(b,j)m(d,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return p.cluster_attribute(0,65534,d)
end
p.operation_mode=function(b,j)
local d=h(b,j)m(d,{name="operation_mode",emit=r"operation_mode",converter=C(),data_type=z.Enum8,attribute_name="tuyaOperationMode",read_on_configure=true})return p.cluster_attribute(p.CLUSTER_ON_OFF,32772,d)
end
p.switch_mode=s(57345,53248,{name="switch_mode",emit=r"switch_mode",attribute_name="tuyaSwitchMode",mfg_code=4417,converter_factory=K})
e("power",p.electrical_measurement_power,function()
return f({emit=u.power(),metering_kind="power",poll_interval=300},a(5,300,1))
end)
e("current",p.electrical_measurement_current,function()
return f({emit=u.current(),scale=1000,metering_kind="current",poll_interval=300},a(5,300,1))
end)
e("voltage",p.electrical_measurement_voltage,function()
return f({emit=u.voltage(),metering_kind="voltage",poll_interval=300},a(5,300,1))
end)
e("energy",p.simple_metering,function()
return{emit=u.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
e("tamper",p.ias_zone,function()
return f({name="tamper",emit=u.tamper(),converter=w(4),ias_configure_method=v.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=k},a(0,300,nil))
end)
e("battery_low",p.ias_zone,function(j)
local i=j.configure_reporting
j.configure_reporting=nil
local c={name="battery_low",emit=r"battery_low",converter=w(8),ias_configure_method=v.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=k,read_on_configure=true}if i==false then
return c
end
return f(c,a(0,300,nil))
end)
end
return B
