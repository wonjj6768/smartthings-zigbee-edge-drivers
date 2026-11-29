local v,Q,ao="table","function","number"
local function T(p)
local O,B,aC,aG=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function R(w,ax)
if type(w)~=v then
w={}end
if type(ax)~=v then
return w
end
for G,h in pairs(ax)do
w[G]=h
end
return w
end
local function n(w,g)
if type(w)~=v or type(g)~=v then
return w
end
for G,h in pairs(g)do
if w[G]==nil then
w[G]=h
end
end
return w
end
local function d(aB,...)
local W=O[aB]if type(W)==Q then
return W(...)end
return nil
end
local function f(a,c)
local e={}if type(a)=="string"then
e.name=a
else
R(e,a)end
R(e,c)return e
end
local function s(aK,U,ac,aq)
local N={}for G,h in pairs(aK)do
N[h]=G
end
if type(aq)==v then
for aI,w in pairs(aq)do
if N[w]~=nil then
N[aI]=N[w]end
end
end
return{
from=function(h)
local V=aK[h]if V~=nil then
return V
end
if U~=nil then
return U
end
return h
end,
to=function(h)
local V=N[h]if V~=nil then
return V
end
if ac~=nil then
return ac
end
return h
end
}
end
local function am(h,ak,aj)
if h<ak then
return ak
end
if h>aj then
return aj
end
return h
end
local function S()
return s({[0]="off",[1]="off/on",[2]="on/off",[3]="on"},nil,nil,{off_on="off/on",on_off="on/off",normal="off/on",inverted="on/off"})
end
local function F()
return s({[0]="off",[1]="on",[2]="previous"},nil,nil,{restore="previous"})
end
local function K()
return s({[0]="off",[1]="on",[2]="restore"},nil,nil,{previous="restore"})
end
local function ab()
return s{[0]="toggle",[1]="state",[2]="momentary"}
end
local function H()
return s{[0]="momentary",[1]="toggle",[2]="state"}
end
local function E()
return s{[0]="off",[1]="on"}
end
local function encode_uint16_le(h)
local q=math.floor(am(tonumber(h)or 0,0,65535)+0.5)return string.char(q&255,(q>>8)&255)
end
local function encode_uint32_be(h)
local q=math.floor(am(tonumber(h)or 0,0,0xFFFFFFFF)+0.5)return string.char((q>>24)&255,(q>>16)&255,(q>>8)&255,q&255)
end
local function m(ar,an,g)
return function(a,c)
local e,ag=f(a,c),g.converter_factory()n(e,{name=g.name,emit=g.emit,converter=ag,
to_device=function(h)
return ag.to(h)
end,
data_type=B.Enum8,write_type=B.Enum8,attribute_name=g.attribute_name,mfg_code=g.mfg_code,read_on_configure=true})return p.cluster_attribute(ar,an,e)
end
end
local function I(J,al,af,aE)
if type(J)==v and type(J.get_latest_state)==Q then
local av=J:get_latest_state("main",al,af)if av~=nil then
return av
end
end
return aE
end
local function L(y)
local i=y and y.body and y.body.zcl_body and y.body.zcl_body.body_bytes or nil
if type(i)~="string"or #i<4 then
return nil
end
local M,P={},1
while P+3<=#i do
local G=string.byte(i,P)if G==nil then
break
end
M[G]={state=string.byte(i,P+1)or 0,value=(((string.byte(i,P+2)or 0)*256)+(string.byte(i,P+3)or 0))}P=P+4
end
return M
end
local function b(as,G,aJ)
return function(y)
local ae=y and y.body and y.body.zcl_header and y.body.zcl_header.cmd and y.body.zcl_header.cmd.value or nil
if ae~=as then
return nil
end
local M=L(y)local at=type(M)==v and M[G]or nil
if type(at)~=v then
return nil
end
if aJ=="state"then
return at.state
end
return at.value
end
end
local function D(y)
local i=y and y.body and y.body.zcl_body and y.body.zcl_body.body_bytes or nil
if type(i)~="string"or #i<12 then
return nil
end
local aD,ai,G=string.byte(i,3),string.byte(i,7),string.byte(i,8)if aD~=10 or G~=11 or(ai~=5 and ai~=6)then
return nil
end
local aH=((string.byte(i,9)or 0)*16777216)+
((string.byte(i,10)or 0)*65536)+
((string.byte(i,11)or 0)*256)+
(string.byte(i,12)or 0)return math.floor(aH/60+0.5)
end
local function C(G,ap,ad)
local q=tonumber(ad)if type(q)~=ao then
return nil
end
q=math.floor(q+0.5)if q<0 then
q=0
elseif q>65535 then
q=65535
end
local au=ap=="on"and 1 or 0
return string.char(G,au,(q>>8)&255,q&255)
end
local function l(G,z,x)
return function(h,J)
local au=I(J,z,x,"off")return C(G,au,h)
end
end
local function j(G,z,x)
return function(h,J)
local ay=I(J,z,x,0)return C(G,h,ay)
end
end
local function r(aa,Z,X)
return{minimum_interval=aa,maximum_interval=Z,reportable_change=X,read_on_configure=true}
end
local function u(...)
local aw={}for _,g in ipairs{...}do
n(aw,g)end
return aw
end
local function t(aB,W,Y)
p[aB]=function(a,c)
local e=f(a,c)local A,g=e.configure_reporting,Y(e)
e.configure_reporting=nil
if A==false then
g.minimum_interval=nil
g.maximum_interval=nil
g.reportable_change=nil
g.physical_reportable_change=nil
g.reporting_defaults=nil
end
n(e,g)return W(e)
end
end
t("temperature",p.temperature_measurement,function()
return u({emit=O.temperature"C",scale=100},r(30,300,50))
end)
t("battery",p.power_configuration_battery,function()
return u({emit=O.battery(),scale=2},r(300,21600,2))
end)
t("switch",p.on_off,function(c)
local A=c.configure_reporting
c.configure_reporting=nil
if A==false then
return{emit=O.switch()}end
return u({emit=O.switch()},r(0,300,nil))
end)
p.indicator_mode=m(p.CLUSTER_ON_OFF,32769,{name="indicator_mode",emit=d"indicator_mode",attribute_name="tuyaBacklightMode",converter_factory=S})p.power_on_behavior=m(p.CLUSTER_ON_OFF,32770,{name="power_on_behavior",emit=d"power_on_behavior",attribute_name="tuyaPowerOnBehavior",converter_factory=F})p.power_outage_memory=m(p.CLUSTER_ON_OFF,32770,{name="power_on_behavior",emit=d"power_on_behavior",attribute_name="moesStartUpOnOff",converter_factory=F})p.tuya_power_outage_memory=m(p.CLUSTER_ON_OFF,32770,{name="power_outage_memory",emit=d"power_outage_memory",attribute_name="moesStartUpOnOff",converter_factory=K})
p.child_lock=function(a,c)
local e=f(a,c)n(e,{name="child_lock",emit=d"childLock",
from_device=function(h)
return h and"on"or"off"
end,
to_device=function(h)
return h==true or h=="on"or h=="lock"or h=="LOCK"
end,
data_type=B.Boolean,write_type=B.Boolean,attribute_name="tuyaChildLock",read_on_configure=true})return p.cluster_attribute(p.CLUSTER_ON_OFF,32768,e)
end
p.tuya_magic_packet=function(a,c)
local e=f(a,c)n(e,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return p.cluster_attribute(0,65534,e)
end
p.switch_type=m(57345,53296,{name="switch_type",emit=d"switch_type",attribute_name="tuyaExternalSwitchType",mfg_code=4417,converter_factory=ab})p.gen_on_off_switch_type=m(p.CLUSTER_ON_OFF,32769,{name="switch_type",emit=d"switch_type",attribute_name="tuyaExternalSwitchType",mfg_code=4417,converter_factory=H})
p.countdown_timer=function(a,c)
local e=f(a,c)n(e,{name="countdown_timer",emit=d("countdownTimerZclTwelveHours","s"),data_type=B.Uint16,write_type=B.Uint16,tx_command_id=66,
to_device=function(h)
local ah=am(tonumber(h)or 0,0,43200)return string.char(0)..encode_uint16_le(ah)..encode_uint16_le(ah)
end,
numeric_range={minimum=0,maximum=43200,step=1,unit="s"},attribute_name="onTime",read_on_configure=true})return p.cluster_attribute(p.CLUSTER_ON_OFF,16385,e)
end
p.ts0049_countdown_timer=function(a,c)
local e=f(a,c)n(e,{name="countdown_timer",emit=d("valveCountdownTs0049Minutes","min"),tx_command_id=254,command_id=10,command_extractor=D,
to_device=function(h)
local aF=math.floor(am(tonumber(h)or 0,0,255)+0.5)return string.char(11)..encode_uint32_be(aF*60)
end,
numeric_range={minimum=0,maximum=255,step=1,unit="min"},attribute_name="tuyaTs0049Countdown",read_on_configure=false})return p.cluster_attribute(57345,111,e)
end
local function o(a,c,g)
local e=f(a,c)n(e,g)return p.cluster_attribute(57345,g.attribute_id,e)
end
local function k(a,c,g)
local e=f(a,c)n(e,g)return p.cluster_attribute(57345,g.attribute_id,e)
end
p.temperature_threshold=function(a,c)
return o(a,c,{name="temperature_threshold",emit=d"temperature_threshold",tx_command_id=230,command_id=230,command_extractor=b(230,5,"value"),to_device=l(5,"concertmirror08464.temperatureBreaker","temperatureBreaker"),attribute_id=61701})
end
p.temperature_breaker=function(a,c)
return k(a,c,{name="temperature_breaker",emit=d"temperature_breaker",converter=E(),tx_command_id=230,command_id=230,command_extractor=b(230,5,"state"),to_device=j(5,"concertmirror08464.temperatureThreshold","temperatureThreshold"),attribute_id=61829})
end
p.power_threshold=function(a,c)
return o(a,c,{name="power_threshold",emit=d"power_threshold",tx_command_id=230,command_id=230,command_extractor=b(230,7,"value"),to_device=l(7,"concertmirror08464.powerBreaker","powerBreaker"),attribute_id=61703})
end
p.power_breaker=function(a,c)
return k(a,c,{name="power_breaker",emit=d"power_breaker",converter=E(),tx_command_id=230,command_id=230,command_extractor=b(230,7,"state"),to_device=j(7,"concertmirror08464.powerThreshold","powerThreshold"),attribute_id=61831})
end
p.over_current_threshold=function(a,c)
return o(a,c,{name="over_current_threshold",emit=d"over_current_threshold",tx_command_id=231,command_id=231,command_extractor=b(231,1,"value"),to_device=l(1,"concertmirror08464.overCurrentBreaker","overCurrentBreaker"),attribute_id=61697})
end
p.over_current_breaker=function(a,c)
return k(a,c,{name="over_current_breaker",emit=d"over_current_breaker",converter=E(),tx_command_id=231,command_id=231,command_extractor=b(231,1,"state"),to_device=j(1,"concertmirror08464.overCurrentThreshold","overCurrentThreshold"),attribute_id=61825})
end
p.over_voltage_threshold=function(a,c)
return o(a,c,{name="over_voltage_threshold",emit=d"over_voltage_threshold",tx_command_id=231,command_id=231,command_extractor=b(231,3,"value"),to_device=l(3,"concertmirror08464.overVoltageBreaker","overVoltageBreaker"),attribute_id=61699})
end
p.over_voltage_breaker=function(a,c)
return k(a,c,{name="over_voltage_breaker",emit=d"over_voltage_breaker",converter=E(),tx_command_id=231,command_id=231,command_extractor=b(231,3,"state"),to_device=j(3,"concertmirror08464.overVoltageThreshold","overVoltageThreshold"),attribute_id=61827})
end
p.under_voltage_threshold=function(a,c)
return o(a,c,{name="under_voltage_threshold",emit=d"under_voltage_threshold",tx_command_id=231,command_id=231,command_extractor=b(231,4,"value"),to_device=l(4,"concertmirror08464.underVoltageBreaker","underVoltageBreaker"),attribute_id=61700})
end
p.under_voltage_breaker=function(a,c)
return k(a,c,{name="under_voltage_breaker",emit=d"under_voltage_breaker",converter=E(),tx_command_id=231,command_id=231,command_extractor=b(231,4,"state"),to_device=j(4,"concertmirror08464.underVoltageThreshold","underVoltageThreshold"),attribute_id=61828})
end
t("power",p.electrical_measurement_power,function()
return u({emit=O.power(),metering_kind="power",poll_interval=300},r(5,300,1))
end)
t("current",p.electrical_measurement_current,function()
return u({emit=O.current(),scale=1000,metering_kind="current",poll_interval=300},r(5,300,1))
end)
t("voltage",p.electrical_measurement_voltage,function()
return u({emit=O.voltage(),metering_kind="voltage",poll_interval=300},r(5,300,1))
end)
t("energy",p.simple_metering,function()
return{emit=O.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return T
