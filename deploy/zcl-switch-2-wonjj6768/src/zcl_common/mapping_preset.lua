local r,L,Y="table","function","number"
local function w(q)
local C,n,V,X=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function u(i,S)
if type(i)~=r then
i={}end
if type(S)~=r then
return i
end
for O,c in pairs(S)do
i[O]=c
end
return i
end
local function g(i,d)
if type(i)~=r or type(d)~=r then
return i
end
for O,c in pairs(d)do
if i[O]==nil then
i[O]=c
end
end
return i
end
local function l(U,...)
local z=C[U]if type(z)==L then
return z(...)end
return nil
end
local function e(a,f)
local b={}if type(a)=="string"then
b.name=a
else
u(b,a)end
u(b,f)return b
end
local function p(aa,x,G,N)
local t={}for O,c in pairs(aa)do
t[c]=O
end
if type(N)==r then
for Z,i in pairs(N)do
if t[i]~=nil then
t[Z]=t[i]end
end
end
return{
from=function(c)
local y=aa[c]if y~=nil then
return y
end
if x~=nil then
return x
end
return c
end,
to=function(c)
local y=t[c]if y~=nil then
return y
end
if G~=nil then
return G
end
return c
end
}
end
local function W(c,K,J)
if c<K then
return K
end
if c>J then
return J
end
return c
end
local function v()
return p({[0]="off",[1]="off/on",[2]="on/off",[3]="on"},nil,nil,{off_on="off/on",on_off="on/off",normal="off/on",inverted="on/off"})
end
local function s()
return p({[0]="off",[1]="on",[2]="previous"},nil,nil,{restore="previous"})
end
local function F()
return p{[0]="toggle",[1]="state",[2]="momentary"}
end
local function encode_uint16_le(c)
local P=math.floor(W(tonumber(c)or 0,0,65535)+0.5)return string.char(P&255,(P>>8)&255)
end
local function j(Q,M,d)
return function(a,f)
local b,H=e(a,f),d.converter_factory()g(b,{name=d.name,emit=d.emit,converter=H,
to_device=function(c)
return H.to(c)
end,
data_type=n.Enum8,write_type=n.Enum8,attribute_name=d.attribute_name,mfg_code=d.mfg_code,read_on_configure=true})return q.cluster_attribute(Q,M,b)
end
end
local function h(E,D,A)
return{minimum_interval=E,maximum_interval=D,reportable_change=A,read_on_configure=true}
end
local function o(...)
local R={}for _,d in ipairs{...}do
g(R,d)end
return R
end
local function k(U,z,B)
q[U]=function(a,f)
local b=e(a,f)local m,d=b.configure_reporting,B(b)
b.configure_reporting=nil
if m==false then
d.minimum_interval=nil
d.maximum_interval=nil
d.reportable_change=nil
d.physical_reportable_change=nil
d.reporting_defaults=nil
end
g(b,d)return z(b)
end
end
k("switch",q.on_off,function(f)
local m=f.configure_reporting
f.configure_reporting=nil
if m==false then
return{emit=C.switch()}end
return o({emit=C.switch()},h(0,300,nil))
end)
q.indicator_mode=j(q.CLUSTER_ON_OFF,32769,{name="indicator_mode",emit=l"indicator_mode",attribute_name="tuyaBacklightMode",converter_factory=v})q.power_on_behavior=j(q.CLUSTER_ON_OFF,32770,{name="power_on_behavior",emit=l"power_on_behavior",attribute_name="tuyaPowerOnBehavior",converter_factory=s})
q.child_lock=function(a,f)
local b=e(a,f)g(b,{name="child_lock",emit=l"childLock",
from_device=function(c)
return c and"on"or"off"
end,
to_device=function(c)
return c==true or c=="on"or c=="lock"or c=="LOCK"
end,
data_type=n.Boolean,write_type=n.Boolean,attribute_name="tuyaChildLock",read_on_configure=true})return q.cluster_attribute(q.CLUSTER_ON_OFF,32768,b)
end
q.tuya_magic_packet=function(a,f)
local b=e(a,f)g(b,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return q.cluster_attribute(0,65534,b)
end
q.switch_type=j(57345,53296,{name="switch_type",emit=l"switch_type",attribute_name="tuyaExternalSwitchType",mfg_code=4417,converter_factory=F})
q.countdown_timer=function(a,f)
local b=e(a,f)g(b,{name="countdown_timer",emit=l("countdownTimerZclTwelveHours","s"),data_type=n.Uint16,write_type=n.Uint16,tx_command_id=66,
to_device=function(c)
local I=W(tonumber(c)or 0,0,43200)return string.char(0)..encode_uint16_le(I)..encode_uint16_le(I)
end,
numeric_range={minimum=0,maximum=43200,step=1,unit="s"},attribute_name="onTime",read_on_configure=true})return q.cluster_attribute(q.CLUSTER_ON_OFF,16385,b)
end
k("power",q.electrical_measurement_power,function()
return o({emit=C.power(),metering_kind="power",poll_interval=300},h(5,300,1))
end)
k("current",q.electrical_measurement_current,function()
return o({emit=C.current(),scale=1000,metering_kind="current",poll_interval=300},h(5,300,1))
end)
k("voltage",q.electrical_measurement_voltage,function()
return o({emit=C.voltage(),metering_kind="voltage",poll_interval=300},h(5,300,1))
end)
k("energy",q.simple_metering,function()
return{emit=C.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return w
