local r,j,h,c,m,Z,ae,T,an,l="string","number","table",require"st.capabilities",require"runtime.capability_metadata",require"runtime.battery_refresh",require"runtime.energy_reset",require"runtime.utf8_text",require"log",{}local y,t,A,s=m.by_emit_name.last_power_response_time,"_tuya_last_power_response_at","waiting",require"runtime.capability_support".is_callable

local function i(z,P)
local f=c[z]local o=f and f[P]or nil
if not s(o)and f and type(f.attributes)==h then
o=f.attributes[P]end
return f,o
end
local function v(o,ak)
if type(o)~=h or type(o.schema)~=h then
return nil
end
local af=o.schema
if type(af.properties)~=h or type(af.properties.value)~=h then
return nil
end
local U,ad=af.properties.value,ak or"maximum"
if type(U[ad])==j then
return U[ad]end
return nil
end
local function S(e,z)
if type(e)~=h or type(z)~=r then
return false
end
local aa=e.profile and e.profile.components or nil
local am=type(aa)==h and aa.main or nil
local M=type(am)==h and am.capabilities or nil
if type(M)~=h then
return false
end
for _,f in ipairs(M)do
if type(f)==h and f.id==z then
return true
end
end
return false
end
local function H(V)
if type(V)~=j or V<=0 then
return A
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",V)
end
local function I(e)
local a=y
if type(a)~=h or not S(e,a.capability_id)then
return nil
end
local _,o=i(a.capability_id,a.attribute_name)if not s(o)then
return nil
end
local V=os.time()if type(V)==j then
e:set_field(t,V,{persist=false})end
return o{value=H(e:get_field(t))}
end
local function d(e,a,aj)
if type(e)~=h or type(a)~=h then
return
end
local ak=string.format("__custom_emit_missing__:%s:%s",a.capability_id or"unknown",aj or"unknown")if e.get_field~=nil and e.set_field~=nil and e:get_field(ak)then
return
end
if e.set_field~=nil then
e:set_field(ak,true,{persist=false})end
an.error(string.format("[%s] Custom capability emit binding missing (%s): %s.%s",e.label or e.id or"device",aj or"unknown",a.capability_id or"unknown",a.attribute_name or"unknown"))
end
function l.switch()
return function(_,b)
if b then
return c.switch.switch.on()else
return c.switch.switch.off()end
end
end
function l.gas()
return function(_,b)
if b then
return c.gasDetector.gas.detected()else
return c.gasDetector.gas.clear()end
end
end
function l.valve()
return function(_,b)
if b~=nil then
return c.valve.valve(b)end
end
end
function l.occupancy()
return function(_,b)
if b then
return c.occupancySensor.occupancy.occupied()else
return c.occupancySensor.occupancy.unoccupied()end
end
end
function l.alarm()
return function(_,b)
if b=="strobe"then
return c.alarm.alarm.strobe()elseif b=="both"then
return c.alarm.alarm.both()elseif b=="off"then
return c.alarm.alarm.off()elseif b=="siren"or b then
return c.alarm.alarm.siren()else
return c.alarm.alarm.off()end
end
end
function l.temperature(x)
x=x or"C"
return function(_,b)
if b~=nil then
return c.temperatureMeasurement.temperature{value=b,unit=x}end
end
end
function l.humidity()
return function(_,b)
if type(b)==j and b>=0 and b<=100 then
return c.relativeHumidityMeasurement.humidity{value=b}end
end
end
function l.battery()
return function(e,b)
if b~=nil then
Z.note_report(e)local k=b<0 and 0 or(b>100 and 100 or b)local al=math.floor(k+0.5)return c.battery.battery(al)end
end
end
function l.illuminance()
return function(_,b)
if b~=nil then
return c.illuminanceMeasurement.illuminance{value=b}end
end
end
local function n(p)
if type(p)~=h then
return nil
end
if type(p.component_id)==r and p.component_id~=""then
return p.component_id
end
if type(p.component)==h
and type(p.component.id)==r
and p.component.id~=""then
return p.component.id
end
return nil
end
local function q(p)
if type(p)==h and type(p.component)==r and p.component~=""then
return p.component
end
return nil
end
function l.power()
return function(e,b,w,u)
if b~=nil then
local O,E=c.powerMeter.power{value=b,unit="W"},I(e)if E~=nil then
local B=n(u)or n(w)or q(u)or q(w)if B~=nil and B~="main"then
e:emit_event(E)return O
end
return{O,E}end
return O
end
end
end
function l.energy()
return function(e,b,w,u)
if b~=nil then
local B=n(u)or n(w)or q(u)or q(w)return c.energyMeter.energy{value=ae.apply_report(e,b,B),unit="kWh"}end
end
end
function l.voltage()
return function(_,b)
if b~=nil then
return c.voltageMeasurement.voltage{value=b,unit="V"}end
end
end
function l.current()
return function(_,b)
if b~=nil then
return c.currentMeasurement.current{value=b,unit="A"}end
end
end
function l.level()
return function(_,b)
if b~=nil then
local k=b<0 and 0 or(b>100 and 100 or b)return c.switchLevel.level(math.floor(k+0.5))end
end
end
function l.heating_setpoint(x)
x=x or"C"
return function(_,b)
if b~=nil then
return c.thermostatHeatingSetpoint.heatingSetpoint{value=b,unit=x}end
end
end
function l.cooling_setpoint(x)
x=x or"C"
return function(_,b)
if b~=nil then
return c.thermostatCoolingSetpoint.coolingSetpoint{value=b,unit=x}end
end
end
local function R(a)
return function(e,b)
if b==nil then
return
end
local k,K,J=b,a.event_minimum or(a.default_range and a.default_range.minimum or nil),a.event_maximum or(a.default_range and a.default_range.maximum or nil)
local _,g=i(a.capability_id,a.attribute_name)local G,F=v(g,"minimum"),v(g)if type(G)==j then
if type(K)~=j or G>K then
K=G
end
end
if type(F)==j then
if type(J)~=j or F<J then
J=F
end
end
if type(K)==j and k<K then
k=K
end
if type(J)==j and k>J then
k=J
end
local f=c[a.capability_id]if not s(g)and f and type(f.attributes)==h then
g=f.attributes[a.attribute_name]end
if not s(g)then
if f==nil then
d(e,a,"capability")else
d(e,a,"attribute")end
return
end
local x=a.event_unit or(a.default_range and a.default_range.unit or nil)if x~=nil then
return g{value=k,unit=x}end
return g{value=k}
end
end
local function X(a)
return function(e,b)
if type(b)=="boolean"and type(a.supported_values)==h then
local ai,ah,ab,ag,C=false,false,false,false,0




for _,N in ipairs(a.supported_values)do
C=C+1
if N=="on"then
ai=true
elseif N=="off"then
ah=true
elseif N=="normal"then
ab=true
elseif N=="low"then
ag=true
end
end
if ai and ah then
b=b and"on"or"off"elseif C==2 and ab and ag then
b=b and"low"or"normal"end
end
if type(b)~=r or b==""then
return
end
local f,g=i(a.capability_id,a.attribute_name)if not s(g)then
if f==nil then
d(e,a,"capability")else
d(e,a,"attribute")end
return
end
return g{value=b}
end
end
local function Y(a,W)
return function(e,b)
if type(b)~=r or(b==""and not(W and W.allow_empty))then
return
end
local f,g=i(a.capability_id,a.attribute_name)if not s(g)then
if f==nil then
d(e,a,"capability")else
d(e,a,"attribute")end
return
end
local D=a.maximum_length or T.length(b)local Q=T.truncate(b,D)if Q==nil then
return
end
return g{value=Q}
end
end
for _,a in ipairs(m.numeric)do
l[a.emit_name]=function()
return R(a)
end
end
for _,a in ipairs(m.enum)do
l[a.emit_name]=function()
return X(a)
end
end
for _,a in ipairs(m.text)do
l[a.emit_name]=function(W)
return Y(a,W)
end
end
function l.driver_message()
return function(e,b)
if type(b)==r and b~=""then
local a=m.driver_message
local f,g=i(a.capability_id,a.attribute_name)if not s(g)then
if f==nil then
d(e,a,"capability")else
d(e,a,"attribute")end
return
end
local D=a.maximum_length or 512
local Q=T.truncate(b,D)if Q==nil then
return
end
return g{value=Q}end
end
end
function l.thermostat_mode()
return function(_,b)
if b~=nil then
return c.thermostatMode.thermostatMode(b)end
end
end
function l.thermostat_operating_state()
return function(_,b)
if b~=nil then
return c.thermostatOperatingState.thermostatOperatingState(b)end
end
end
function l.fan_mode()
return function(_,b)
if b~=nil then
return c.fanMode.fanMode(b)end
end
end
function l.color_temperature()
return function(_,b)
if b~=nil then
local k=b<1 and 1 or(b>30000 and 30000 or b)return c.colorTemperature.colorTemperature(k)end
end
end
function l.color_hue()
return function(_,b)
if b~=nil then
local k=b<0 and 0 or(b>100 and 100 or b)return c.colorControl.hue(k)end
end
end
function l.color_saturation()
return function(_,b)
if b~=nil then
local k=b<0 and 0 or(b>100 and 100 or b)return c.colorControl.saturation(k)end
end
end
function l.value(L,x)
return function(_,b)
if b~=nil then
if x then
return L{value=b,unit=x}else
return L(b)end
end
end
end
return l
