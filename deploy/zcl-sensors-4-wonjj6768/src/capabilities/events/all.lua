local r,k,h,c,m,aa,ae,T,an,j="string","number","table",require"st.capabilities",require"runtime.capability_metadata",require"runtime.battery_refresh",require"runtime.energy_reset",require"runtime.utf8_text",require"log",{}local x,t,z,s=m.by_emit_name.last_power_response_time,"_tuya_last_power_response_at","waiting",require"runtime.capability_support".is_callable

local function i(y,O)
local f=c[y]local o=f and f[O]or nil
if not s(o)and f and type(f.attributes)==h then
o=f.attributes[O]end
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
if type(U[ad])==k then
return U[ad]end
return nil
end
local function S(e,y)
if type(e)~=h or type(y)~=r then
return false
end
local ab=e.profile and e.profile.components or nil
local am=type(ab)==h and ab.main or nil
local L=type(am)==h and am.capabilities or nil
if type(L)~=h then
return false
end
for _,f in ipairs(L)do
if type(f)==h and f.id==y then
return true
end
end
return false
end
local function G(V)
if type(V)~=k or V<=0 then
return z
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",V)
end
local function H(e)
local a=x
if type(a)~=h or not S(e,a.capability_id)then
return nil
end
local _,o=i(a.capability_id,a.attribute_name)if not s(o)then
return nil
end
local V=os.time()if type(V)==k then
e:set_field(t,V,{persist=false})end
return o{value=G(e:get_field(t))}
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
function j.switch()
return function(_,b)
if b then
return c.switch.switch.on()else
return c.switch.switch.off()end
end
end
function j.contact()
return function(_,b)
if b then
return c.contactSensor.contact.open()else
return c.contactSensor.contact.closed()end
end
end
function j.motion()
return function(_,b)
if b then
return c.motionSensor.motion.active()else
return c.motionSensor.motion.inactive()end
end
end
function j.water()
return function(_,b)
if b then
return c.waterSensor.water.wet()else
return c.waterSensor.water.dry()end
end
end
function j.smoke()
return function(_,b)
if b then
return c.smokeDetector.smoke.detected()else
return c.smokeDetector.smoke.clear()end
end
end
function j.carbon_monoxide()
return function(_,b)
if b then
return c.carbonMonoxideDetector.carbonMonoxide.detected()else
return c.carbonMonoxideDetector.carbonMonoxide.clear()end
end
end
function j.tamper()
return function(_,b)
if b then
return c.tamperAlert.tamper.detected()else
return c.tamperAlert.tamper.clear()end
end
end
function j.presence()
return function(_,b)
if b then
return c.presenceSensor.presence.present()else
return c.presenceSensor.presence.not_present()end
end
end
function j.valve()
return function(_,b)
if b~=nil then
return c.valve.valve(b)end
end
end
function j.occupancy()
return function(_,b)
if b then
return c.occupancySensor.occupancy.occupied()else
return c.occupancySensor.occupancy.unoccupied()end
end
end
function j.alarm()
return function(_,b)
if b=="strobe"then
return c.alarm.alarm.strobe()elseif b=="both"then
return c.alarm.alarm.both()elseif b=="off"then
return c.alarm.alarm.off()elseif b=="siren"or b then
return c.alarm.alarm.siren()else
return c.alarm.alarm.off()end
end
end
function j.temperature(Q)
Q=Q or"C"
return function(_,b)
if b~=nil then
return c.temperatureMeasurement.temperature{value=b,unit=Q}end
end
end
function j.humidity()
return function(_,b)
if type(b)==k and b>=0 and b<=100 then
return c.relativeHumidityMeasurement.humidity{value=b}end
end
end
function j.battery()
return function(e,b)
if b~=nil then
aa.note_report(e)local l=b<0 and 0 or(b>100 and 100 or b)local al=math.floor(l+0.5)return c.battery.battery(al)end
end
end
function j.illuminance()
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
function j.power()
return function(e,b,w,u)
if b~=nil then
local N,D=c.powerMeter.power{value=b,unit="W"},H(e)if D~=nil then
local A=n(u)or n(w)or q(u)or q(w)if A~=nil and A~="main"then
e:emit_event(D)return N
end
return{N,D}end
return N
end
end
end
function j.energy()
return function(e,b,w,u)
if b~=nil then
local A=n(u)or n(w)or q(u)or q(w)return c.energyMeter.energy{value=ae.apply_report(e,b,A),unit="kWh"}end
end
end
function j.voltage()
return function(_,b)
if b~=nil then
return c.voltageMeasurement.voltage{value=b,unit="V"}end
end
end
function j.current()
return function(_,b)
if b~=nil then
return c.currentMeasurement.current{value=b,unit="A"}end
end
end
function j.level()
return function(_,b)
if b~=nil then
local l=b<0 and 0 or(b>100 and 100 or b)return c.switchLevel.level(math.floor(l+0.5))end
end
end
local function R(a)
return function(e,b)
if b==nil then
return
end
local l,J,I=b,a.event_minimum or(a.default_range and a.default_range.minimum or nil),a.event_maximum or(a.default_range and a.default_range.maximum or nil)
local _,g=i(a.capability_id,a.attribute_name)local F,E=v(g,"minimum"),v(g)if type(F)==k then
if type(J)~=k or F>J then
J=F
end
end
if type(E)==k then
if type(I)~=k or E<I then
I=E
end
end
if type(J)==k and l<J then
l=J
end
if type(I)==k and l>I then
l=I
end
local f=c[a.capability_id]if not s(g)and f and type(f.attributes)==h then
g=f.attributes[a.attribute_name]end
if not s(g)then
if f==nil then
d(e,a,"capability")else
d(e,a,"attribute")end
return
end
local Q=a.event_unit or(a.default_range and a.default_range.unit or nil)if Q~=nil then
return g{value=l,unit=Q}end
return g{value=l}
end
end
local function X(a)
return function(e,b)
if type(b)=="boolean"and type(a.supported_values)==h then
local ai,ah,ac,ag,B=false,false,false,false,0




for _,M in ipairs(a.supported_values)do
B=B+1
if M=="on"then
ai=true
elseif M=="off"then
ah=true
elseif M=="normal"then
ac=true
elseif M=="low"then
ag=true
end
end
if ai and ah then
b=b and"on"or"off"elseif B==2 and ac and ag then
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
local C=a.maximum_length or T.length(b)local P=T.truncate(b,C)if P==nil then
return
end
return g{value=P}
end
end
for _,a in ipairs(m.numeric)do
j[a.emit_name]=function()
return R(a)
end
end
for _,a in ipairs(m.enum)do
j[a.emit_name]=function()
return X(a)
end
end
for _,a in ipairs(m.text)do
j[a.emit_name]=function(W)
return Y(a,W)
end
end
function j.driver_message()
return function(e,b)
if type(b)==r and b~=""then
local a=m.driver_message
local f,g=i(a.capability_id,a.attribute_name)if not s(g)then
if f==nil then
d(e,a,"capability")else
d(e,a,"attribute")end
return
end
local C=a.maximum_length or 512
local P=T.truncate(b,C)if P==nil then
return
end
return g{value=P}end
end
end
function j.thermostat_operating_state()
return function(_,b)
if b~=nil then
return c.thermostatOperatingState.thermostatOperatingState(b)end
end
end
function j.fan_mode()
return function(_,b)
if b~=nil then
return c.fanMode.fanMode(b)end
end
end
function j.color_temperature()
return function(_,b)
if b~=nil then
local l=b<1 and 1 or(b>30000 and 30000 or b)return c.colorTemperature.colorTemperature(l)end
end
end
function j.color_hue()
return function(_,b)
if b~=nil then
local l=b<0 and 0 or(b>100 and 100 or b)return c.colorControl.hue(l)end
end
end
function j.color_saturation()
return function(_,b)
if b~=nil then
local l=b<0 and 0 or(b>100 and 100 or b)return c.colorControl.saturation(l)end
end
end
function j.value(K,Q)
return function(_,b)
if b~=nil then
if Q then
return K{value=b,unit=Q}else
return K(b)end
end
end
end
return j
