local p,K,X="table","function","number"
local function w(q)
local C,l,U,W=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function u(i,R)
if type(i)~=p then
i={}end
if type(R)~=p then
return i
end
for N,c in pairs(R)do
i[N]=c
end
return i
end
local function g(i,d)
if type(i)~=p or type(d)~=p then
return i
end
for N,c in pairs(d)do
if i[N]==nil then
i[N]=c
end
end
return i
end
local function n(T,...)
local z=C[T]if type(z)==K then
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
local function r(Z,x,F,M)
local t={}for N,c in pairs(Z)do
t[c]=N
end
if type(M)==p then
for Y,i in pairs(M)do
if t[i]~=nil then
t[Y]=t[i]end
end
end
return{
from=function(c)
local y=Z[c]if y~=nil then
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
if F~=nil then
return F
end
return c
end
}
end
local function V(c,J,I)
if c<J then
return J
end
if c>I then
return I
end
return c
end
local function v()
return r({[0]="off",[1]="off/on",[2]="on/off",[3]="on"},nil,nil,{off_on="off/on",on_off="on/off",normal="off/on",inverted="on/off"})
end
local function s()
return r({[0]="off",[1]="on",[2]="restore"},nil,nil,{previous="restore"})
end
local function encode_uint16_le(c)
local O=math.floor(V(tonumber(c)or 0,0,65535)+0.5)return string.char(O&255,(O>>8)&255)
end
local function o(P,L,d)
return function(a,f)
local b,G=e(a,f),d.converter_factory()g(b,{name=d.name,emit=d.emit,converter=G,
to_device=function(c)
return G.to(c)
end,
data_type=l.Enum8,write_type=l.Enum8,attribute_name=d.attribute_name,mfg_code=d.mfg_code,read_on_configure=true})return q.cluster_attribute(P,L,b)
end
end
local function h(E,D,A)
return{minimum_interval=E,maximum_interval=D,reportable_change=A,read_on_configure=true}
end
local function m(...)
local Q={}for _,d in ipairs{...}do
g(Q,d)end
return Q
end
local function j(T,z,B)
q[T]=function(a,f)
local b=e(a,f)local k,d=b.configure_reporting,B(b)
b.configure_reporting=nil
if k==false then
d.minimum_interval=nil
d.maximum_interval=nil
d.reportable_change=nil
d.physical_reportable_change=nil
d.reporting_defaults=nil
end
g(b,d)return z(b)
end
end
j("switch",q.on_off,function(f)
local k=f.configure_reporting
f.configure_reporting=nil
if k==false then
return{emit=C.switch()}end
return m({emit=C.switch()},h(0,300,nil))
end)
q.indicator_mode=o(q.CLUSTER_ON_OFF,32769,{name="indicator_mode",emit=n"indicator_mode",attribute_name="tuyaBacklightMode",converter_factory=v})q.tuya_power_outage_memory=o(q.CLUSTER_ON_OFF,32770,{name="power_outage_memory",emit=n"power_outage_memory",attribute_name="moesStartUpOnOff",converter_factory=s})
q.child_lock=function(a,f)
local b=e(a,f)g(b,{name="child_lock",emit=n"childLock",
from_device=function(c)
return c and"on"or"off"
end,
to_device=function(c)
return c==true or c=="on"or c=="lock"or c=="LOCK"
end,
data_type=l.Boolean,write_type=l.Boolean,attribute_name="tuyaChildLock",read_on_configure=true})return q.cluster_attribute(q.CLUSTER_ON_OFF,32768,b)
end
q.tuya_magic_packet=function(a,f)
local b=e(a,f)g(b,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return q.cluster_attribute(0,65534,b)
end
q.countdown_timer=function(a,f)
local b=e(a,f)g(b,{name="countdown_timer",emit=n("countdownTimerZclTwelveHours","s"),data_type=l.Uint16,write_type=l.Uint16,tx_command_id=66,
to_device=function(c)
local H=V(tonumber(c)or 0,0,43200)return string.char(0)..encode_uint16_le(H)..encode_uint16_le(H)
end,
numeric_range={minimum=0,maximum=43200,step=1,unit="s"},attribute_name="onTime",read_on_configure=true})return q.cluster_attribute(q.CLUSTER_ON_OFF,16385,b)
end
j("power",q.electrical_measurement_power,function()
return m({emit=C.power(),metering_kind="power",poll_interval=300},h(5,300,1))
end)
j("current",q.electrical_measurement_current,function()
return m({emit=C.current(),scale=1000,metering_kind="current",poll_interval=300},h(5,300,1))
end)
j("voltage",q.electrical_measurement_voltage,function()
return m({emit=C.voltage(),metering_kind="voltage",poll_interval=300},h(5,300,1))
end)
j("energy",q.simple_metering,function()
return{emit=C.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return w
