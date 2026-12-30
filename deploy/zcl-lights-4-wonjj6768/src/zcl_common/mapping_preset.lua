local n,W,k="table","function","number"
local function w(r)
local s,F,R,J=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function t(m,P)
if type(m)~=n then
m={}end
if type(P)~=n then
return m
end
for T,a in pairs(P)do
m[T]=a
end
return m
end
local function p(m,c)
if type(m)~=n or type(c)~=n then
return m
end
for T,a in pairs(c)do
if m[T]==nil then
m[T]=a
end
end
return m
end
local function l(i,f)
local d={}if type(i)=="string"then
d.name=i
else
t(d,i)end
t(d,f)return d
end
local function N(a,M,L)
if a<M then
return M
end
if a>L then
return L
end
return a
end
local function z()
return{
from=function(a)
if type(a)~=k then
return a
end
return math.floor(N(a,0,254)*100/254+0.5)
end,
to=function(a)
if type(a)~=k then
return a
end
return math.floor(N(a,0,100)*254/100+0.5)
end
}
end
local function j()
return{
from=function(a)
if type(a)~=k then
return a
end
return math.floor(N(a,0,254)*100/254+0.5)
end,
to=function(a)
if type(a)~=k then
return a
end
return math.floor(N(a,0,100)*254/100+0.5)
end
}
end
local function v()
local o=1000000
return{
from=function(a)
if type(a)~=k or a<=0 then
return a
end
return math.floor(o/a+0.5)
end,
to=function(a)
if type(a)~=k or a<=0 then
return a
end
return math.floor(o/a+0.5)
end
}
end
local function e(E,D,A)
return{minimum_interval=E,maximum_interval=D,reportable_change=A,read_on_configure=true}
end
local function h(...)
local O={}for _,c in ipairs{...}do
p(O,c)end
return O
end
local function g(Y,U,B)
r[Y]=function(i,f)
local d=l(i,f)local b,c=d.configure_reporting,B(d)
d.configure_reporting=nil
if b==false then
c.minimum_interval=nil
c.maximum_interval=nil
c.reportable_change=nil
c.physical_reportable_change=nil
c.reporting_defaults=nil
end
p(d,c)return U(d)
end
end
g("switch",r.on_off,function(f)
local b=f.configure_reporting
f.configure_reporting=nil
if b==false then
return{emit=s.switch()}end
return h({emit=s.switch()},e(0,300,nil))
end)
g("level",r.level_control,function(f)
local b=f.configure_reporting
f.configure_reporting=nil
local c={name="brightness",emit=s.level(),converter=z()}if b==false then return c end
return h(c,e(1,3600,1))
end)
g("power",r.electrical_measurement_power,function()
return h({emit=s.power(),metering_kind="power",poll_interval=300},e(5,300,1))
end)
g("current",r.electrical_measurement_current,function()
return h({emit=s.current(),scale=1000,metering_kind="current",poll_interval=300},e(5,300,1))
end)
g("voltage",r.electrical_measurement_voltage,function()
return h({emit=s.voltage(),metering_kind="voltage",poll_interval=300},e(5,300,1))
end)
g("energy",r.simple_metering,function()
return{emit=s.energy(),read_on_configure=true,metering_kind="energy",poll_interval=900}
end)
g("color_temperature",r.color_control_temperature,function(f)
local b=f.configure_reporting
f.configure_reporting=nil
local c={name="color_temperature",emit=s.color_temperature(),converter=v(),tx_command_id=10}if b==false then return c end
return h(c,e(1,300,1))
end)
g("color_hue",r.color_control_hue,function(f)
local b=f.configure_reporting
f.configure_reporting=nil
local c={name="color_hue",emit=s.color_hue(),converter=j(),tx_command_id=0,
to_device=function(a)
local I=j().to(a)return{I,0,0,0,0}
end
}if b==false then return c end
return h(c,e(1,300,1))
end)
g("color_saturation",r.color_control_saturation,function(f)
local b=f.configure_reporting
f.configure_reporting=nil
local c={name="color_saturation",emit=s.color_saturation(),converter=j(),tx_command_id=3,
to_device=function(a)
local I=j().to(a)return{I,0,0,0}
end
}if b==false then return c end
return h(c,e(1,300,1))
end)
r.color=function(i,f)
local d=l(i,f)p(d,{name="color",cluster_id=r.CLUSTER_COLOR_CONTROL,attribute_id=r.ATTR_CURRENT_HUE,write_only=true,tx_command_id=6,
to_device=function(a)
if type(a)~=n then
return a
end
local S,u=j().to(a.hue),j().to(a.saturation)if type(S)~=k or type(u)~=k then
return nil
end
return{S,u,0,0,0}
end
})return r.cluster_attribute(d.cluster_id,d.attribute_id,d)
end
function r.color_xy(f)
local function V(a,q,H,mapping)
a=type(a)==n and a.value or a
local G="_zcl_color_xy_"..tostring(H.endpoint or 1).."_"q:set_field(G..mapping.name,a)local x,y,X=q:get_field(G.."color_x"),q:get_field(G.."color_y"),q:get_field(G.."color_mode")if x~=nil and y~=nil and(X==nil or X==1)then
local S,u=J(x,y)local K=H.component or{id=H.component_id or"main"}q:emit_component_event(K,s.color_hue()(q,S))q:emit_component_event(K,s.color_saturation()(q,u))end
end
local C={}for _,Q in ipairs{{"color_x",3},{"color_y",4},{"color_mode",8}}do
local d=t({},f)d.name,d.read_only,d.from_device=Q[1],true,V
d.data_type=Q[2]==8 and F.Enum8 or F.Uint16
C[#C+1]=r.cluster_attribute(r.CLUSTER_COLOR_CONTROL,Q[2],d)end
return C
end
end
return w
