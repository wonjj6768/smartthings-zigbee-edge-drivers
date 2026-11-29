local r,l,h,c,m,aa,ae,T,an,j="string","number","table",require"st.capabilities",require"runtime.capability_metadata",require"runtime.battery_refresh",require"runtime.energy_reset",require"runtime.utf8_text",require"log",{}local y,t,A,s=m.by_emit_name.last_power_response_time,"_tuya_last_power_response_at","waiting",require"runtime.capability_support".is_callable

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
if type(U[ad])==l then
return U[ad]end
return nil
end
local function S(e,z)
if type(e)~=h or type(z)~=r then
return false
end
local ab=e.profile and e.profile.components or nil
local am=type(ab)==h and ab.main or nil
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
if type(V)~=l or V<=0 then
return A
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",V)
end
local function I(e)
local b=y
if type(b)~=h or not S(e,b.capability_id)then
return nil
end
local _,o=i(b.capability_id,b.attribute_name)if not s(o)then
return nil
end
local V=os.time()if type(V)==l then
e:set_field(t,V,{persist=false})end
return o{value=H(e:get_field(t))}
end
local function d(e,b,aj)
if type(e)~=h or type(b)~=h then
return
end
local ak=string.format("__custom_emit_missing__:%s:%s",b.capability_id or"unknown",aj or"unknown")if e.get_field~=nil and e.set_field~=nil and e:get_field(ak)then
return
end
if e.set_field~=nil then
e:set_field(ak,true,{persist=false})end
an.error(string.format("[%s] Custom capability emit binding missing (%s): %s.%s",e.label or e.id or"device",aj or"unknown",b.capability_id or"unknown",b.attribute_name or"unknown"))
end
function j.switch()
return function(_,a)
if a then
return c.switch.switch.on()else
return c.switch.switch.off()end
end
end
function j.contact()
return function(_,a)
if a then
return c.contactSensor.contact.open()else
return c.contactSensor.contact.closed()end
end
end
function j.smoke()
return function(_,a)
if a then
return c.smokeDetector.smoke.detected()else
return c.smokeDetector.smoke.clear()end
end
end
function j.carbon_monoxide()
return function(_,a)
if a then
return c.carbonMonoxideDetector.carbonMonoxide.detected()else
return c.carbonMonoxideDetector.carbonMonoxide.clear()end
end
end
function j.tamper()
return function(_,a)
if a then
return c.tamperAlert.tamper.detected()else
return c.tamperAlert.tamper.clear()end
end
end
function j.presence()
return function(_,a)
if a then
return c.presenceSensor.presence.present()else
return c.presenceSensor.presence.not_present()end
end
end
function j.gas()
return function(_,a)
if a then
return c.gasDetector.gas.detected()else
return c.gasDetector.gas.clear()end
end
end
function j.valve()
return function(_,a)
if a~=nil then
return c.valve.valve(a)end
end
end
function j.occupancy()
return function(_,a)
if a then
return c.occupancySensor.occupancy.occupied()else
return c.occupancySensor.occupancy.unoccupied()end
end
end
function j.alarm()
return function(_,a)
if a=="strobe"then
return c.alarm.alarm.strobe()elseif a=="both"then
return c.alarm.alarm.both()elseif a=="off"then
return c.alarm.alarm.off()elseif a=="siren"or a then
return c.alarm.alarm.siren()else
return c.alarm.alarm.off()end
end
end
function j.temperature(x)
x=x or"C"
return function(_,a)
if a~=nil then
return c.temperatureMeasurement.temperature{value=a,unit=x}end
end
end
function j.humidity()
return function(_,a)
if type(a)==l and a>=0 and a<=100 then
return c.relativeHumidityMeasurement.humidity{value=a}end
end
end
function j.battery()
return function(e,a)
if a~=nil then
aa.note_report(e)local k=a<0 and 0 or(a>100 and 100 or a)local al=math.floor(k+0.5)return c.battery.battery(al)end
end
end
function j.illuminance()
return function(_,a)
if a~=nil then
return c.illuminanceMeasurement.illuminance{value=a}end
end
end
function j.co2()
return function(_,a)
if a~=nil then
return c.carbonDioxideMeasurement.carbonDioxide{value=a,unit="ppm"}end
end
end
function j.voc(x)
x=x or"ppb"
return function(_,a)
if a~=nil then
return c.tvocMeasurement.tvocLevel{value=a,unit=x}end
end
end
function j.formaldehyde(x)
x=x or"mg/m^3"
return function(_,a)
if a~=nil then
return c.formaldehydeMeasurement.formaldehydeLevel{value=a,unit=x}end
end
end
function j.pm25()
return function(_,a)
if a~=nil then
return c.fineDustSensor.fineDustLevel{value=a}end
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
function j.power()
return function(e,a,w,u)
if a~=nil then
local O,E=c.powerMeter.power{value=a,unit="W"},I(e)if E~=nil then
local B=n(u)or n(w)or q(u)or q(w)if B~=nil and B~="main"then
e:emit_event(E)return O
end
return{O,E}end
return O
end
end
end
function j.energy()
return function(e,a,w,u)
if a~=nil then
local B=n(u)or n(w)or q(u)or q(w)return c.energyMeter.energy{value=ae.apply_report(e,a,B),unit="kWh"}end
end
end
function j.voltage()
return function(_,a)
if a~=nil then
return c.voltageMeasurement.voltage{value=a,unit="V"}end
end
end
function j.current()
return function(_,a)
if a~=nil then
return c.currentMeasurement.current{value=a,unit="A"}end
end
end
function j.level()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return c.switchLevel.level(math.floor(k+0.5))end
end
end
function j.soil_moisture()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return c["concertmirror08464.soilMoisture"].soilMoisture{value=k,unit="%"}end
end
end
local function R(b)
return function(e,a)
if a==nil then
return
end
local k,K,J=a,b.event_minimum or(b.default_range and b.default_range.minimum or nil),b.event_maximum or(b.default_range and b.default_range.maximum or nil)
local _,g=i(b.capability_id,b.attribute_name)local G,F=v(g,"minimum"),v(g)if type(G)==l then
if type(K)~=l or G>K then
K=G
end
end
if type(F)==l then
if type(J)~=l or F<J then
J=F
end
end
if type(K)==l and k<K then
k=K
end
if type(J)==l and k>J then
k=J
end
local f=c[b.capability_id]if not s(g)and f and type(f.attributes)==h then
g=f.attributes[b.attribute_name]end
if not s(g)then
if f==nil then
d(e,b,"capability")else
d(e,b,"attribute")end
return
end
local x=b.event_unit or(b.default_range and b.default_range.unit or nil)if x~=nil then
return g{value=k,unit=x}end
return g{value=k}
end
end
local function Y(b)
return function(e,a)
if type(a)=="boolean"and type(b.supported_values)==h then
local ai,ah,ac,ag,C=false,false,false,false,0




for _,N in ipairs(b.supported_values)do
C=C+1
if N=="on"then
ai=true
elseif N=="off"then
ah=true
elseif N=="normal"then
ac=true
elseif N=="low"then
ag=true
end
end
if ai and ah then
a=a and"on"or"off"elseif C==2 and ac and ag then
a=a and"low"or"normal"end
end
if type(a)~=r or a==""then
return
end
local f,g=i(b.capability_id,b.attribute_name)if not s(g)then
if f==nil then
d(e,b,"capability")else
d(e,b,"attribute")end
return
end
return g{value=a}
end
end
local function Z(b,W)
return function(e,a)
if type(a)~=r or(a==""and not(W and W.allow_empty))then
return
end
local f,g=i(b.capability_id,b.attribute_name)if not s(g)then
if f==nil then
d(e,b,"capability")else
d(e,b,"attribute")end
return
end
local D=b.maximum_length or T.length(a)local Q=T.truncate(a,D)if Q==nil then
return
end
return g{value=Q}
end
end
for _,b in ipairs(m.numeric)do
j[b.emit_name]=function()
return R(b)
end
end
for _,b in ipairs(m.enum)do
j[b.emit_name]=function()
return Y(b)
end
end
for _,b in ipairs(m.text)do
j[b.emit_name]=function(W)
return Z(b,W)
end
end
function j.driver_message()
return function(e,a)
if type(a)==r and a~=""then
local b=m.driver_message
local f,g=i(b.capability_id,b.attribute_name)if not s(g)then
if f==nil then
d(e,b,"capability")else
d(e,b,"attribute")end
return
end
local D=b.maximum_length or 512
local Q=T.truncate(a,D)if Q==nil then
return
end
return g{value=Q}end
end
end
function j.thermostat_operating_state()
return function(_,a)
if a~=nil then
return c.thermostatOperatingState.thermostatOperatingState(a)end
end
end
function j.fan_mode()
return function(_,a)
if a~=nil then
return c.fanMode.fanMode(a)end
end
end
function j.color_temperature()
return function(_,a)
if a~=nil then
local k=a<1 and 1 or(a>30000 and 30000 or a)return c.colorTemperature.colorTemperature(k)end
end
end
function j.color_hue()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return c.colorControl.hue(k)end
end
end
function j.color_saturation()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return c.colorControl.saturation(k)end
end
end
function j.value(L,x)
return function(_,a)
if a~=nil then
if x then
return L{value=a,unit=x}else
return L(a)end
end
end
end
return j
