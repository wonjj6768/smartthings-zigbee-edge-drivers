local p,ac,k="table","function","number"
local function z(n)
local s,H,W,L=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function t(o,U)
if type(o)~=p then
o={}end
if type(U)~=p then
return o
end
for Y,value in pairs(U)do
o[Y]=value
end
return o
end
local function q(o,d)
if type(o)~=p or type(d)~=p then
return o
end
for Y,value in pairs(d)do
if o[Y]==nil then
o[Y]=value
end
end
return o
end
local function m(g,e)
local c={}if type(g)=="string"then
c.name=g
else
t(c,g)end
t(c,e)return c
end
local function P(value,O,N)
if value<O then
return O
end
if value>N then
return N
end
return value
end
local function A()
return{
from=function(value)
if type(value)~=k then
return value
end
return math.floor(P(value,0,254)*100/254+0.5)
end,
to=function(value)
if type(value)~=k then
return value
end
return math.floor(P(value,0,100)*254/100+0.5)
end
}
end
local function j()
return{
from=function(value)
if type(value)~=k then
return value
end
return math.floor(P(value,0,254)*100/254+0.5)
end,
to=function(value)
if type(value)~=k then
return value
end
return math.floor(P(value,0,100)*254/100+0.5)
end
}
end
local function w()
local r=1000000
return{
from=function(value)
if type(value)~=k or value<=0 then
return value
end
return math.floor(r/value+0.5)
end,
to=function(value)
if type(value)~=k or value<=0 then
return value
end
return math.floor(r/value+0.5)
end
}
end
local function f(G,F,B)
return{minimum_interval=G,maximum_interval=F,reportable_change=B,read_on_configure=true}
end
local function i(...)
local T={}for _,d in ipairs{...}do
q(T,d)end
return T
end
local function h(af,aa,C)
n[af]=function(g,e)
local c=m(g,e)local b,d=c.configure_reporting,C(c)
c.configure_reporting=nil
if b==false then
d.minimum_interval=nil
d.maximum_interval=nil
d.reportable_change=nil
d.physical_reportable_change=nil
d.reporting_defaults=nil
end
q(c,d)return aa(c)
end
end
h("switch",n.on_off,function(e)
local b=e.configure_reporting
e.configure_reporting=nil
if b==false then
return{emit=s.switch()}end
return i({emit=s.switch()},f(0,300,nil))
end)
n.tuya_magic_packet=function(g,e)
local c=m(g,e)q(c,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return n.cluster_attribute(0,65534,c)
end
h("level",n.level_control,function(e)
local b=e.configure_reporting
e.configure_reporting=nil
local d={name="brightness",emit=s.level(),converter=A()}if b==false then return d end
return i(d,f(1,3600,1))
end)
h("power",n.electrical_measurement_power,function()
return i({emit=s.power(),metering_kind="power",poll_interval=300},f(5,300,1))
end)
h("current",n.electrical_measurement_current,function()
return i({emit=s.current(),scale=1000,metering_kind="current",poll_interval=300},f(5,300,1))
end)
h("voltage",n.electrical_measurement_voltage,function()
return i({emit=s.voltage(),metering_kind="voltage",poll_interval=300},f(5,300,1))
end)
h("energy",n.simple_metering,function()
return{emit=s.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
h("color_temperature",n.color_control_temperature,function(e)
local b=e.configure_reporting
e.configure_reporting=nil
local d={name="color_temperature",emit=s.color_temperature(),converter=w(),tx_command_id=10}if b==false then return d end
return i(d,f(1,300,1))
end)
h("color_hue",n.color_control_hue,function(e)
local b=e.configure_reporting
e.configure_reporting=nil
local d={name="color_hue",emit=s.color_hue(),converter=j(),tx_command_id=0,
to_device=function(value)
local J=j().to(value)return{J,0,0,0,0}
end
}if b==false then return d end
return i(d,f(1,300,1))
end)
h("color_saturation",n.color_control_saturation,function(e)
local b=e.configure_reporting
e.configure_reporting=nil
local d={name="color_saturation",emit=s.color_saturation(),converter=j(),tx_command_id=3,
to_device=function(value)
local J=j().to(value)return{J,0,0,0}
end
}if b==false then return d end
return i(d,f(1,300,1))
end)
n.color=function(g,e)
local c=m(g,e)q(c,{name="color",cluster_id=n.CLUSTER_COLOR_CONTROL,attribute_id=n.ATTR_CURRENT_HUE,write_only=true,tx_command_id=6,
to_device=function(value)
if type(value)~=p then
return value
end
local X,u=j().to(value.hue),j().to(value.saturation)if type(X)~=k or type(u)~=k then
return nil
end
return{X,u,0,0,0}
end
})return n.cluster_attribute(c.cluster_id,c.attribute_id,c)
end
function n.color_xy(e)
local function ab(value,l,v,mapping)
value=type(value)==p and value.value or value
local I="_zcl_color_xy_"..tostring(v.endpoint or 1).."_"l:set_field(I..mapping.name,value)local x,y,ad=l:get_field(I.."color_x"),l:get_field(I.."color_y"),l:get_field(I.."color_mode")if x~=nil and y~=nil and(ad==nil or ad==1)then
local X,u=L(x,y)local M=v.component or{id=v.component_id or"main"}l:emit_component_event(M,s.color_hue()(l,X))l:emit_component_event(M,s.color_saturation()(l,u))end
end
local E={}for _,V in ipairs{{"color_x",3},{"color_y",4},{"color_mode",8}}do
local c=t({},e)c.name,c.read_only,c.from_device=V[1],true,ab
c.data_type=V[2]==8 and H.Enum8 or H.Uint16
E[#E+1]=n.cluster_attribute(n.CLUSTER_COLOR_CONTROL,V[2],c)end
return E
end
function n.send_light_effect(l,mapping,value,v)
local D,Q,command,K=v.endpoint or 1,3,64,nil

if value=="colorloop"or value=="stop_colorloop"then
Q,command=768,1
K=string.char(value=="colorloop"and 1 or 0,value=="colorloop"and 17 or 1,0,0)else
local S=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[value]if S==nil then return false end
K=string.char(S,0)end
local ae=n.send_raw_cluster_command(l,Q,command,K,D)if ae~=false then
l:emit_component_event({id=v.component_id or"main"},mapping.emit(l,value))if value=="stop_colorloop"then
l.thread:call_with_delay(0.1,function()
n.read_mapping(l,n.cluster_attribute(768,0,{endpoint=D}))n.read_mapping(l,n.cluster_attribute(768,8,{endpoint=D}))
end,"light colorloop stopped")
end
end
return ae
end
end
return z
