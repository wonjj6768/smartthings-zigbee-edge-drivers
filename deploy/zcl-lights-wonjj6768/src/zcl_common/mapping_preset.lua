local u,ag,l="table","function","number"
local function I(k)
local v,j,at,ab=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function A(r,aq)
if type(r)~=u then
r={}end
if type(aq)~=u then
return r
end
for al,value in pairs(aq)do
r[al]=value
end
return r
end
local function h(r,f)
if type(r)~=u or type(f)~=u then
return r
end
for al,value in pairs(f)do
if r[al]==nil then
r[al]=value
end
end
return r
end
local function p(as,...)
local M=v[as]if type(M)==ag then
return M(...)end
return nil
end
local function d(c,e)
local b={}if type(c)=="string"then
b.name=c
else
A(b,c)end
A(b,e)return b
end
local function s(aB,J,V,aj)
local H={}for al,value in pairs(aB)do
H[value]=al
end
if type(aj)==u then
for aA,r in pairs(aj)do
if H[r]~=nil then
H[aA]=H[r]end
end
end
return{
from=function(value)
local L=aB[value]if L~=nil then
return L
end
if J~=nil then
return J
end
return value
end,
to=function(value)
local L=H[value]if L~=nil then
return L
end
if V~=nil then
return V
end
return value
end
}
end
local function z(value,af,ae)
if value<af then
return af
end
if value>ae then
return ae
end
return value
end
local function K()
return{
from=function(value)
if type(value)~=l then
return value
end
return math.floor(z(value,0,254)*100/254+0.5)
end,
to=function(value)
if type(value)~=l then
return value
end
return math.floor(z(value,0,100)*254/100+0.5)
end
}
end
local function o()
return{
from=function(value)
if type(value)~=l then
return value
end
return math.floor(z(value,0,254)*100/254+0.5)
end,
to=function(value)
if type(value)~=l then
return value
end
return math.floor(z(value,0,100)*254/100+0.5)
end
}
end
local function ah()
return s{[0]="off",[1]="low",[2]="medium",[3]="high",[4]="on",[5]="auto",[6]="turbo"}
end
local function F()
return s({[0]="off",[1]="on",[2]="previous"},nil,nil,{restore="previous"})
end
local function D()
return s{[0]="momentary",[1]="toggle",[2]="state"}
end
local function W()
return s{[0]="led",[1]="incandescent",[2]="halogen"}
end
local function Q(value)
local N=math.floor(z(tonumber(value)or 0,0,0xFFFFFFFF)+0.5)return string.char(N&255,(N>>8)&255,(N>>16)&255,(N>>24)&255)
end
local function t()
return{
from=function(value)
if type(value)~=l then
return value
end
return math.floor(z(value,0,1000)*254/1000+1+0.5)
end,
to=function(value)
if type(value)~=l then
return value
end
return math.floor((z(value,1,255)-1)*1000/254+0.5)
end
}
end
local function G(an,ai,f)
return function(c,e)
local b,ad=d(c,e),f.converter_factory()h(b,{name=f.name,emit=f.emit,converter=ad,
to_device=function(value)
return ad.to(value)
end,
data_type=j.Enum8,write_type=j.Enum8,attribute_name=f.attribute_name,mfg_code=f.mfg_code,read_on_configure=true})return k.cluster_attribute(an,ai,b)
end
end
local function E()
local w=1000000
return{
from=function(value)
if type(value)~=l or value<=0 then
return value
end
return math.floor(w/value+0.5)
end,
to=function(value)
if type(value)~=l or value<=0 then
return value
end
return math.floor(w/value+0.5)
end
}
end
local function i(U,T,O)
return{minimum_interval=U,maximum_interval=T,reportable_change=O,read_on_configure=true}
end
local function n(...)
local ap={}for _,f in ipairs{...}do
h(ap,f)end
return ap
end
local function m(as,M,P)
k[as]=function(c,e)
local b=d(c,e)local g,f=b.configure_reporting,P(b)
b.configure_reporting=nil
if g==false then
f.minimum_interval=nil
f.maximum_interval=nil
f.reportable_change=nil
f.physical_reportable_change=nil
f.reporting_defaults=nil
end
h(b,f)return M(b)
end
end
m("switch",k.on_off,function(e)
local g=e.configure_reporting
e.configure_reporting=nil
if g==false then
return{emit=v.switch()}end
return n({emit=v.switch()},i(0,300,nil))
end)
k.power_on_behavior=G(k.CLUSTER_ON_OFF,32770,{name="power_on_behavior",emit=p"power_on_behavior",attribute_name="tuyaPowerOnBehavior",converter_factory=F})
k.tuya_magic_packet=function(c,e)
local b=d(c,e)h(b,{name="tuya_magic_packet",read_only=true,read_on_configure=true})return k.cluster_attribute(0,65534,b)
end
k.ts110e_countdown_timer=function(c,e)
local b=d(c,e)local Y=b.emit or p("countdownTsOneTenHours","s")h(b,{name="countdown_timer",emit=Y,data_type=j.Uint32,tx_command_id=240,
to_device=function(value)
return Q(z(tonumber(value)or 0,0,43200))
end,
numeric_range={minimum=0,maximum=43200,step=1,unit="s"},attribute_name="tuyaCountdown",read_on_configure=true})return k.cluster_attribute(k.CLUSTER_ON_OFF,16385,b)
end
m("level",k.level_control,function(e)
local g=e.configure_reporting
e.configure_reporting=nil
local f={name="brightness",emit=v.level(),converter=K()}if g==false then return f end
return n(f,i(1,3600,1))
end)
k.tuya_dimmer_level=function(c,e)
local b=d(c,e)h(b,{name="brightness",emit=v.level(),data_type=j.Uint16,write_type=j.Uint16,attribute_name="tuyaCurrentLevel",
from_device=function(value)
if type(value)~=l then
return value
end
return math.floor(z(value,0,1000)/10+0.5)
end,
to_device=function(value)
if type(value)~=l then
return value
end
local aw=z(value,0,100)return math.floor(10+aw*990/100+0.5)
end,
read_on_configure=true})return k.cluster_attribute(k.CLUSTER_LEVEL_CONTROL,61440,b)
end
m("power",k.electrical_measurement_power,function()
return n({emit=v.power(),metering_kind="power",poll_interval=300},i(5,300,1))
end)
m("current",k.electrical_measurement_current,function()
return n({emit=v.current(),scale=1000,metering_kind="current",poll_interval=300},i(5,300,1))
end)
m("voltage",k.electrical_measurement_voltage,function()
return n({emit=v.voltage(),metering_kind="voltage",poll_interval=300},i(5,300,1))
end)
m("energy",k.simple_metering,function()
return{emit=v.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
m("fan_mode",k.fan_control_mode,function()
return n({name="fan_mode",emit=v.fan_mode(),converter=ah()},i(1,300,nil))
end)
m("color_temperature",k.color_control_temperature,function(e)
local g=e.configure_reporting
e.configure_reporting=nil
local f={name="color_temperature",emit=v.color_temperature(),converter=E(),tx_command_id=10}if g==false then return f end
return n(f,i(1,300,1))
end)
k.min_brightness=function(c,e)
local b=d(c,e)h(b,{name="min_brightness",emit=p"minBrightnessZclThousand",data_type=j.Uint16,write_type=j.Uint16,attribute_name="tuyaMinBrightness",read_on_configure=true})return k.cluster_attribute(k.CLUSTER_LEVEL_CONTROL,64515,b)
end
k.ts110e_min_brightness=function(c,e)
local b=d(c,e)h(b,{name="min_brightness",emit=p"minimumBrightnessTsOneTenMax",converter=t(),data_type=j.Uint16,write_type=j.Uint16,attribute_name="tuyaMinBrightness",read_on_configure=true})return k.cluster_attribute(k.CLUSTER_LEVEL_CONTROL,64515,b)
end
k.ts110e_max_brightness=function(c,e)
local b=d(c,e)h(b,{name="max_brightness",emit=p"maxBrightnessTsOneTenMax",converter=t(),data_type=j.Uint16,write_type=j.Uint16,attribute_name="tuyaMaxBrightness",read_on_configure=true})return k.cluster_attribute(k.CLUSTER_LEVEL_CONTROL,64516,b)
end
k.ts110e_switch_type=function(c,e)
local b=d(c,e)h(b,{name="switch_type",emit=p"switch_type",converter=D(),data_type=j.Enum8,write_type=j.Enum8,attribute_name="tuyaSwitchType",read_on_configure=true})return k.cluster_attribute(k.CLUSTER_LEVEL_CONTROL,64514,b)
end
k.light_type=function(c,e)
local b=d(c,e)h(b,{name="light_type",emit=p"light_type",converter=W(),data_type=j.Enum8,attribute_name="tuyaLightType",read_on_configure=true})return k.cluster_attribute(k.CLUSTER_LEVEL_CONTROL,64514,b)
end
m("color_hue",k.color_control_hue,function(e)
local g=e.configure_reporting
e.configure_reporting=nil
local f={name="color_hue",emit=v.color_hue(),converter=o(),tx_command_id=0,
to_device=function(value)
local Z=o().to(value)return{Z,0,0,0,0}
end
}if g==false then return f end
return n(f,i(1,300,1))
end)
m("color_saturation",k.color_control_saturation,function(e)
local g=e.configure_reporting
e.configure_reporting=nil
local f={name="color_saturation",emit=v.color_saturation(),converter=o(),tx_command_id=3,
to_device=function(value)
local Z=o().to(value)return{Z,0,0,0}
end
}if g==false then return f end
return n(f,i(1,300,1))
end)
k.color=function(c,e)
local b=d(c,e)h(b,{name="color",cluster_id=k.CLUSTER_COLOR_CONTROL,attribute_id=k.ATTR_CURRENT_HUE,write_only=true,tx_command_id=6,
to_device=function(value)
if type(value)~=u then
return value
end
local au,B=o().to(value.hue),o().to(value.saturation)if type(au)~=l or type(B)~=l then
return nil
end
return{au,B,0,0,0}
end
})return k.cluster_attribute(b.cluster_id,b.attribute_id,b)
end
function k.color_xy(e)
local function ax(value,q,C,mapping)
value=type(value)==u and value.value or value
local X="_zcl_color_xy_"..tostring(C.endpoint or 1).."_"q:set_field(X..mapping.name,value)local x,y,ay=q:get_field(X.."color_x"),q:get_field(X.."color_y"),q:get_field(X.."color_mode")if x~=nil and y~=nil and(ay==nil or ay==1)then
local au,B=ab(x,y)local ac=C.component or{id=C.component_id or"main"}q:emit_component_event(ac,v.color_hue()(q,au))q:emit_component_event(ac,v.color_saturation()(q,B))end
end
local S={}for _,ar in ipairs{{"color_x",3},{"color_y",4},{"color_mode",8}}do
local b=A({},e)b.name,b.read_only,b.from_device=ar[1],true,ax
b.data_type=ar[2]==8 and j.Enum8 or j.Uint16
S[#S+1]=k.cluster_attribute(k.CLUSTER_COLOR_CONTROL,ar[2],b)end
return S
end
function k.send_light_effect(q,mapping,value,C)
local R,ak,command,aa=C.endpoint or 1,3,64,nil

if value=="colorloop"or value=="stop_colorloop"then
ak,command=768,1
aa=string.char(value=="colorloop"and 1 or 0,value=="colorloop"and 17 or 1,0,0)else
local ao=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[value]if ao==nil then return false end
aa=string.char(ao,0)end
local az=k.send_raw_cluster_command(q,ak,command,aa,R)if az~=false then
q:emit_component_event({id=C.component_id or"main"},mapping.emit(q,value))if value=="stop_colorloop"then
q.thread:call_with_delay(0.1,function()
k.read_mapping(q,k.cluster_attribute(768,0,{endpoint=R}))k.read_mapping(q,k.cluster_attribute(768,8,{endpoint=R}))
end,"light colorloop stopped")
end
end
return az
end
end
return I
