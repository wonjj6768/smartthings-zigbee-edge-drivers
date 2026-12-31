local b,d,o,p,c=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00",require"contracts.helpers.ef00_thermostats"local j=b.converter
local k,e=o.definition_registry()local h,i,m,f,g=c.power_mode_from_device,c.enum_mode_from_device,c.power_mode_write,"hhst001_tenths_power_state","hhst001_tenths_system_mode_device"



local function a(u,t)
return j.from_to(
function(l)
if l>=u and l<=t then return l end
return l/10
end,
function(l)return l*10 end
)
end
local function s(v,n)
local q,r=b.dp_fan_mode(28,{converter=j.lookup_from_to{auto=0,high=1,medium=2,low=3,off=4},emit=d.fan_mode()}),b.dp_current_heating_setpoint(16,{scale=10,emit=d.heating_setpoint"C"})return{profile=v,named_mapping={named_mappings={system_mode=m(1,2,{cool=0,heat=1,fanonly=2,fan_only=2}),current_heating_setpoint=r,fan_mode=q}},b.dp_binary(1,{name="state",from_device=h(f,g,"cool"),emit=d.thermostat_mode()}),b.dp_system_mode(2,{from_device=i(f,g,{[0]="cool",[1]="heat",[2]="fanonly"}),emit=d.thermostat_mode(),read_only=true}),r,b.dp_max_temperature_limit(19,{name="max_temperature",converter=a(35,45),emit=d.hhstMaxTemperature()}),b.dp_temperature(21,{name="local_temperature_f",scale=1,read_only=true,emit=d.hhstLocalTemperatureF()}),b.dp_local_temperature(24,{scale=10,emit=d.temperature"C"}),b.dp_min_temperature_limit(26,{name="min_temperature",converter=a(5,15),emit=d.hhstMinTemperature()}),q,b.dp_child_lock(40,{converter=b.converter.lookup_from_to{["unlock"]=false,["lock"]=true},emit=d.hhstChildLock()}),b.dp_temperature_unit(46,{name="temperature_scale",emit=d.hhstTemperatureScale()}),b.dp_binary(101,{datatype=b.DP_TYPE_ENUM,name="manual_mode",converter=j.lookup_from_to{auto=0,manual=1,temporary=2},emit=d.manualModeHhstAutoManualTemp()}),b.dp_local_temperature_calibration(102,{scale=10,emit=d.hhstTempCalibration()}),b.dp_deadzone_temperature(104,{scale=n,emit=d.hhstDeadzoneTemperature()}),b.dp_humidity(113,{scale=1,emit=d.humidity()})}
end
e(s("thermostats-fcu-thermostat-hhst001-tenths",10),p.ts0601_fingerprints{"_TZE284_6l44ypoc","_TZE284_qvmmpbye"})return{id="ef00.thermostats.hhst001_tenths",registrations=k}
