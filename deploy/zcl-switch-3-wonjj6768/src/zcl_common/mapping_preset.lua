local m,A,L="table","function","number"
local function o(p)
local t,w,H,K=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function n(i,E)
if type(i)~=m then
i={}end
if type(E)~=m then
return i
end
for J,l in pairs(E)do
i[J]=l
end
return i
end
local function j(i,c)
if type(i)~=m or type(c)~=m then
return i
end
for J,l in pairs(c)do
if i[J]==nil then
i[J]=l
end
end
return i
end
local function B(G,...)
local q=t[G]if type(q)==A then
return q(...)end
return nil
end
local function d(a,g)
local b={}if type(a)=="string"then
b.name=a
else
n(b,a)end
n(b,g)return b
end
local function I(l,z,y)
if l<z then
return z
end
if l>y then
return y
end
return l
end
local function encode_uint16_le(l)
local C=math.floor(I(tonumber(l)or 0,0,65535)+0.5)return string.char(C&255,(C>>8)&255)
end
local function e(v,u,r)
return{minimum_interval=v,maximum_interval=u,reportable_change=r,read_on_configure=true}
end
local function k(...)
local D={}for _,c in ipairs{...}do
j(D,c)end
return D
end
local function f(G,q,s)
p[G]=function(a,g)
local b=d(a,g)local h,c=b.configure_reporting,s(b)
b.configure_reporting=nil
if h==false then
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.physical_reportable_change=nil
c.reporting_defaults=nil
end
j(b,c)return q(b)
end
end
f("switch",p.on_off,function(g)
local h=g.configure_reporting
g.configure_reporting=nil
if h==false then
return{emit=t.switch()}end
return k({emit=t.switch()},e(0,300,nil))
end)
p.tuya_magic_packet=function(a,g)
local b=d(a,g)j(b,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return p.cluster_attribute(0,65534,b)
end
p.countdown_timer=function(a,g)
local b=d(a,g)j(b,{name="countdown_timer",emit=B("countdownTimerZclTwelveHours","s"),data_type=w.Uint16,write_type=w.Uint16,tx_command_id=66,
to_device=function(l)
local x=I(tonumber(l)or 0,0,43200)return string.char(0)..encode_uint16_le(x)..encode_uint16_le(x)
end,
numeric_range={minimum=0,maximum=43200,step=1,unit="s"},attribute_name="onTime",read_on_configure=true})return p.cluster_attribute(p.CLUSTER_ON_OFF,16385,b)
end
f("power",p.electrical_measurement_power,function()
return k({emit=t.power(),metering_kind="power",poll_interval=300},e(5,300,1))
end)
f("current",p.electrical_measurement_current,function()
return k({emit=t.current(),scale=1000,metering_kind="current",poll_interval=300},e(5,300,1))
end)
f("voltage",p.electrical_measurement_voltage,function()
return k({emit=t.voltage(),metering_kind="voltage",poll_interval=300},e(5,300,1))
end)
f("energy",p.simple_metering,function()
return{emit=t.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
end
return o
