local r,l,h,b,m,ab,ah,V,au,j="string","number","table",require"st.capabilities",require"runtime.capability_metadata",require"runtime.battery_refresh",require"runtime.energy_reset",require"runtime.utf8_text",require"log",{}local y,u,A,s=m.by_emit_name.last_power_response_time,"_tuya_last_power_response_at","waiting",require"runtime.capability_support".is_callable

local function i(z,P)
local f=b[z]local o=f and f[P]or nil
if not s(o)and f and type(f.attributes)==h then
o=f.attributes[P]end
return f,o
end
local function w(o,ap)
if type(o)~=h or type(o.schema)~=h then
return nil
end
local ai=o.schema
if type(ai.properties)~=h or type(ai.properties.value)~=h then
return nil
end
local W,ag=ai.properties.value,ap or"maximum"
if type(W[ag])==l then
return W[ag]end
return nil
end
local function U(e,z)
if type(e)~=h or type(z)~=r then
return false
end
local ac=e.profile and e.profile.components or nil
local as=type(ac)==h and ac.main or nil
local M=type(as)==h and as.capabilities or nil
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
local function H(X)
if type(X)~=l or X<=0 then
return A
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",X)
end
local function I(e)
local c=y
if type(c)~=h or not U(e,c.capability_id)then
return nil
end
local _,o=i(c.capability_id,c.attribute_name)if not s(o)then
return nil
end
local X=os.time()if type(X)==l then
e:set_field(u,X,{persist=false})end
return o{value=H(e:get_field(u))}
end
local function d(e,c,an)
if type(e)~=h or type(c)~=h then
return
end
local ap=string.format("__custom_emit_missing__:%s:%s",c.capability_id or"unknown",an or"unknown")if e.get_field~=nil and e.set_field~=nil and e:get_field(ap)then
return
end
if e.set_field~=nil then
e:set_field(ap,true,{persist=false})end
au.error(string.format("[%s] Custom capability emit binding missing (%s): %s.%s",e.label or e.id or"device",an or"unknown",c.capability_id or"unknown",c.attribute_name or"unknown"))
end
function j.all(...)
local ao={...}
return function(e,a,aq,af)
local Q={}for _,aj in ipairs(ao)do
if type(aj)=="function"then
local ad=aj(e,a,aq,af)if type(ad)==h and ad[1]~=nil then
for _,at in ipairs(ad)do
Q[#Q+1]=at
end
elseif ad~=nil then
Q[#Q+1]=ad
end
end
end
if #Q>0 then
return Q
end
end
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
function j.presence()
return function(_,a)
if a then
return b.presenceSensor.presence.present()else
return b.presenceSensor.presence.not_present()end
end
end
function j.gas()
return function(_,a)
if a then
return b.gasDetector.gas.detected()else
return b.gasDetector.gas.clear()end
end
end
function j.valve()
return function(_,a)
if a~=nil then
return b.valve.valve(a)end
end
end
function j.occupancy()
return function(_,a)
if a then
return b.occupancySensor.occupancy.occupied()else
return b.occupancySensor.occupancy.unoccupied()end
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
function j.temperature(t)
t=t or"C"
return function(_,a)
if a~=nil then
return b.temperatureMeasurement.temperature{value=a,unit=t}end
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
ab.note_report(e)local k=a<0 and 0 or(a>100 and 100 or a)local ar=math.floor(k+0.5)return b.battery.battery(ar)end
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
function j.co2()
return function(_,a)
if a~=nil then
return b.carbonDioxideMeasurement.carbonDioxide{value=a,unit="ppm"}end
end
end
function j.voc(t)
t=t or"ppb"
return function(_,a)
if a~=nil then
return b.tvocMeasurement.tvocLevel{value=a,unit=t}end
end
end
function j.formaldehyde(t)
t=t or"mg/m^3"
return function(_,a)
if a~=nil then
return b.formaldehydeMeasurement.formaldehydeLevel{value=a,unit=t}end
end
end
function j.pm25()
return function(_,a)
if a~=nil then
return b.fineDustSensor.fineDustLevel{value=a}end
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
return function(e,a,x,v)
if a~=nil then
local O,E=b.powerMeter.power{value=a,unit="W"},I(e)if E~=nil then
local B=n(v)or n(x)or q(v)or q(x)if B~=nil and B~="main"then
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
local B=n(v)or n(x)or q(v)or q(x)return b.energyMeter.energy{value=ah.apply_report(e,a,B),unit="kWh"}end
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
function j.level()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return b.switchLevel.level(math.floor(k+0.5))end
end
end
function j.soil_moisture()
return function(_,a)
if a~=nil then
local k=a<0 and 0 or(a>100 and 100 or a)return b["concertmirror08464.soilMoisture"].soilMoisture{value=k,unit="%"}end
end
end
function j.probe_temperature(t)
t=t or"C"
return function(_,a)
if a~=nil then
return b["connectamber53538.probeTemperature"].temperature{value=a,unit=t}end
end
end
function j.soil_ec()
return function(_,a)
if a~=nil then
return b["concertmirror08464.soilEc"].soilEc{value=a,unit="uS/cm"}end
end
end
local function T(c)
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
local f=b[c.capability_id]if not s(g)and f and type(f.attributes)==h then
g=f.attributes[c.attribute_name]end
if not s(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
local t=c.event_unit or(c.default_range and c.default_range.unit or nil)if t~=nil then
return g{value=k,unit=t}end
return g{value=k}
end
end
local function Z(c)
return function(e,a)
if type(a)=="boolean"and type(c.supported_values)==h then
local am,al,ae,ak,C=false,false,false,false,0




for _,N in ipairs(c.supported_values)do
C=C+1
if N=="on"then
am=true
elseif N=="off"then
al=true
elseif N=="normal"then
ae=true
elseif N=="low"then
ak=true
end
end
if am and al then
a=a and"on"or"off"elseif C==2 and ae and ak then
a=a and"low"or"normal"end
end
if type(a)~=r or a==""then
return
end
local f,g=i(c.capability_id,c.attribute_name)if not s(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
return g{value=a}
end
end
local function aa(c,Y)
return function(e,a)
if type(a)~=r or(a==""and not(Y and Y.allow_empty))then
return
end
local f,g=i(c.capability_id,c.attribute_name)if not s(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
local D=c.maximum_length or V.length(a)local R=V.truncate(a,D)if R==nil then
return
end
return g{value=R}
end
end
for _,c in ipairs(m.numeric)do
j[c.emit_name]=function()
return T(c)
end
end
for _,c in ipairs(m.enum)do
j[c.emit_name]=function()
return Z(c)
end
end
for _,c in ipairs(m.text)do
j[c.emit_name]=function(Y)
return aa(c,Y)
end
end
function j.driver_message()
return function(e,a)
if type(a)==r and a~=""then
local c=m.driver_message
local f,g=i(c.capability_id,c.attribute_name)if not s(g)then
if f==nil then
d(e,c,"capability")else
d(e,c,"attribute")end
return
end
local D=c.maximum_length or 512
local R=V.truncate(a,D)if R==nil then
return
end
return g{value=R}end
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
function j.value(L,t)
return function(_,a)
if a~=nil then
if t then
return L{value=a,unit=t}else
return L(a)end
end
end
end
return j
