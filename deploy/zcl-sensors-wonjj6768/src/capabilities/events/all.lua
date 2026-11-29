local s,l,h,b,m,aa,ae,U,an,j="string","number","table",require"st.capabilities",require"runtime.capability_metadata",require"runtime.battery_refresh",require"runtime.energy_reset",require"runtime.utf8_text",require"log",{}local y,u,A,t=m.by_emit_name.last_power_response_time,"_tuya_last_power_response_at","waiting",require"runtime.capability_support".is_callable

local function i(z,P)
local f=b[z]local p=f and f[P]or nil
if not t(p)and f and type(f.attributes)==h then
p=f.attributes[P]end
return f,p
end
local function w(p,ak)
if type(p)~=h or type(p.schema)~=h then
return nil
end
local af=p.schema
if type(af.properties)~=h or type(af.properties.value)~=h then
return nil
end
local V,ad=af.properties.value,ak or"maximum"
if type(V[ad])==l then
return V[ad]end
return nil
end
local function T(e,z)
if type(e)~=h or type(z)~=s then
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
local function H(W)
if type(W)~=l or W<=0 then
return A
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",W)
end
local function I(e)
local c=y
if type(c)~=h or not T(e,c.capability_id)then
return nil
end
local _,p=i(c.capability_id,c.attribute_name)if not t(p)then
return nil
end
local W=os.time()if type(W)==l then
e:set_field(u,W,{persist=false})end
return p{value=H(e:get_field(u))}
end
local function d(e,c,aj)
if type(e)~=h or type(c)~=h then
return
end
local ak=string.format("__custom_emit_missing__:%s:%s",c.capability_id or"unknown",aj or"unknown")if e.get_field~=nil and e.set_field~=nil and e:get_field(ak)then
return
end
if e.set_field~=nil then
e:set_field(ak,true,{persist=false})end
an.error(string.format("[%s] Custom capability emit binding missing (%s): %s.%s",e.label or e.id or"device",aj or"unknown",c.capability_id or"unknown",c.attribute_name or"unknown"))
end
function j.switch()
return function(_,a)
if a then
return b.switch.switch.on()else
return b.switch.switch.off()end
end
end
function j.contact()
return function(_,a)
if a then
return b.contactSensor.contact.open()else
return b.contactSensor.contact.closed()end
end
end
function j.motion()
return function(_,a)
if a then
return b.motionSensor.motion.active()else
return b.motionSensor.motion.inactive()end
end
end
function j.water()
return function(_,a)
if a then
return b.waterSensor.water.wet()else
return b.waterSensor.water.dry()end
end
end
function j.smoke()
return function(_,a)
if a then
return b.smokeDetector.smoke.detected()else
return b.smokeDetector.smoke.clear()end
end
end
function j.carbon_monoxide()
return function(_,a)
if a then
return b.carbonMonoxideDetector.carbonMonoxide.detected()else
return b.carbonMonoxideDetector.carbonMonoxide.clear()end
end
end
function j.tamper()
return function(_,a)
if a then
return b.tamperAlert.tamper.detected()else
return b.tamperAlert.tamper.clear()end
end
end
function j.gas()
return function(_,a)
if a then
return b.gasDetector.gas.detected()else
return b.gasDetector.gas.clear()end
end
end
function j.hardware_fault()
return function(_,a)
if a then
return b.hardwareFault.hardwareFault.detected()end
return b.hardwareFault.hardwareFault.clear()
end
end
function j.occupancy()
return function(_,a)
if a then
return b.occupancySensor.occupancy.occupied()else
return b.occupancySensor.occupancy.unoccupied()end
end
end
function j.acceleration()
return function(_,a)
if a then
return b.accelerationSensor.acceleration.active()else
return b.accelerationSensor.acceleration.inactive()end
end
end
function j.alarm()
return function(_,a)
if a=="strobe"then
return b.alarm.alarm.strobe()elseif a=="both"then
return b.alarm.alarm.both()elseif a=="off"then
return b.alarm.alarm.off()elseif a=="siren"or a then
return b.alarm.alarm.siren()else
return b.alarm.alarm.off()end
end
end
function j.temperature(o)
o=o or"C"
return function(_,a)
if a~=nil then
return b.temperatureMeasurement.temperature{value=a,unit=o}end
end
end
function j.humidity()
return function(_,a)
if type(a)==l and a>=0 and a<=100 then
return b.relativeHumidityMeasurement.humidity{value=a}end
end
end
function j.battery()
return function(e,a)
if a~=nil then
aa.note_report(e)local k=a<0 and 0 or(a>100 and 100 or a)local al=math.floor(k+0.5)return b.battery.battery(al)end
end
end
function j.illuminance()
return function(_,a)
if a~=nil then
return b.illuminanceMeasurement.illuminance{value=a}end
end
end
function j.atmospheric_pressure()
return function(_,a)
if a~=nil then
return b.atmosphericPressureMeasurement.atmosphericPressure{value=a,unit="kPa"}end
end
end
function j.voc(o)
o=o or"ppb"
return function(_,a)
if a~=nil then
return b.tvocMeasurement.tvocLevel{value=a,unit=o}end
end
end
function j.formaldehyde(o)
o=o or"mg/m^3"
return function(_,a)
if a~=nil then
return b.formaldehydeMeasurement.formaldehydeLevel{value=a,unit=o}end
end
end
function j.pm25()
return function(_,a)
if a~=nil then
return b.fineDustSensor.fineDustLevel{value=a}end
end
end
local function n(q)
if type(q)~=h then
return nil
end
if type(q.component_id)==s and q.component_id~=""then
return q.component_id
end
if type(q.component)==h
and type(q.component.id)==s
and q.component.id~=""then
return q.component.id
end
return nil
end
local function r(q)
if type(q)==h and type(q.component)==s and q.component~=""then
return q.component
end
return nil
end
function j.power()
return function(e,a,x,v)
if a~=nil then
local O,E=b.powerMeter.power{value=a,unit="W"},I(e)if E~=nil then
local B=n(v)or n(x)or r(v)or r(x)if B~=nil and B~="main"then
e:emit_event(E)return O
end
return{O,E}end
return O
end
end
end
function j.energy()
return function(e,a,x,v)
if a~=nil then
local B=n(v)or n(x)or r(v)or r(x)return b.energyMeter.energy{value=ae.apply_report(e,a,B),unit="kWh"}end
end
end
function j.voltage()
return function(_,a)
if a~=nil then
return b.voltageMeasurement.voltage{value=a,unit="V"}end
end
end
function j.current()
return function(_,a)
if a~=nil then
return b.currentMeasurement.current{value=a,unit="A"}end
end
end
function j.audio_volume()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return b.audioVolume.volume(math.floor(k+0.5))end
end
end
function j.level()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return b.switchLevel.level(math.floor(k+0.5))end
end
end
function j.heating_setpoint(o)
o=o or"C"
return function(_,a)
if a~=nil then
return b.thermostatHeatingSetpoint.heatingSetpoint{value=a,unit=o}end
end
end
function j.cooling_setpoint(o)
o=o or"C"
return function(_,a)
if a~=nil then
return b.thermostatCoolingSetpoint.coolingSetpoint{value=a,unit=o}end
end
end
local function S(c)
return function(e,a)
if a==nil then
return
end
local k,K,J=a,c.event_minimum or(c.default_range and c.default_range.minimum or nil),c.event_maximum or(c.default_range and c.default_range.maximum or nil)
local _,g=i(c.capability_id,c.attribute_name)local G,F=w(g,"minimum"),w(g)if type(G)==l then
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
local f=b[c.capability_id]if not t(g)and f and type(f.attributes)==h then
g=f.attributes[c.attribute_name]end
if not t(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
local o=c.event_unit or(c.default_range and c.default_range.unit or nil)if o~=nil then
return g{value=k,unit=o}end
return g{value=k}
end
end
local function Y(c)
return function(e,a)
if type(a)=="boolean"and type(c.supported_values)==h then
local ai,ah,ac,ag,C=false,false,false,false,0




for _,N in ipairs(c.supported_values)do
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
if type(a)~=s or a==""then
return
end
local f,g=i(c.capability_id,c.attribute_name)if not t(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
return g{value=a}
end
end
local function Z(c,X)
return function(e,a)
if type(a)~=s or(a==""and not(X and X.allow_empty))then
return
end
local f,g=i(c.capability_id,c.attribute_name)if not t(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
local D=c.maximum_length or U.length(a)local Q=U.truncate(a,D)if Q==nil then
return
end
return g{value=Q}
end
end
for _,c in ipairs(m.numeric)do
j[c.emit_name]=function()
return S(c)
end
end
for _,c in ipairs(m.enum)do
j[c.emit_name]=function()
return Y(c)
end
end
for _,c in ipairs(m.text)do
j[c.emit_name]=function(X)
return Z(c,X)
end
end
function j.driver_message()
return function(e,a)
if type(a)==s and a~=""then
local c=m.driver_message
local f,g=i(c.capability_id,c.attribute_name)if not t(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
local D=c.maximum_length or 512
local Q=U.truncate(a,D)if Q==nil then
return
end
return g{value=Q}end
end
end
function j.thermostat_mode()
return function(_,a)
if a~=nil then
return b.thermostatMode.thermostatMode(a)end
end
end
function j.thermostat_operating_state()
return function(_,a)
if a~=nil then
return b.thermostatOperatingState.thermostatOperatingState(a)end
end
end
function j.fan_mode()
return function(_,a)
if a~=nil then
return b.fanMode.fanMode(a)end
end
end
function j.color_temperature()
return function(_,a)
if a~=nil then
local k=a<1 and 1 or(a>30000 and 30000 or a)return b.colorTemperature.colorTemperature(k)end
end
end
function j.color_hue()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return b.colorControl.hue(k)end
end
end
function j.color_saturation()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return b.colorControl.saturation(k)end
end
end
function j.value(L,o)
return function(_,a)
if a~=nil then
if o then
return L{value=a,unit=o}else
return L(a)end
end
end
end
return j
