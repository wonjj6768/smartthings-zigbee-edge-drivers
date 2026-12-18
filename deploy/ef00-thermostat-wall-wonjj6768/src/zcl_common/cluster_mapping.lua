local e,h,n,w,o,p,x,y,z="Thermostat","THERMOSTAT","ElectricalMeasurement","ELECTRICAL_MEASUREMENT","MeasuredValue","ColorControl","PowerConfiguration","WindowCovering","COLOR_CONTROL"
local function L(u)
local T,M,s,N,O,i,g,k,m,l=require"log",{ON_OFF="OnOff",LEVEL_CONTROL="Level",POWER_CONFIGURATION=x,TEMPERATURE="TemperatureMeasurement",RELATIVE_HUMIDITY="RelativeHumidity",ILLUMINANCE="IlluminanceMeasurement",PRESSURE="PressureMeasurement",IAS_ZONE="IASZone",ELECTRICAL_MEASUREMENT=n,SIMPLE_METERING="SimpleMetering",OCCUPANCY_SENSING="OccupancySensing",THERMOSTAT=e,FAN_CONTROL="FanControl",WINDOW_COVERING=y,COLOR_CONTROL=p},{ON_OFF={"OnOff","OnOff"},LEVEL_CURRENT_LEVEL={"Level","CurrentLevel"},BATTERY_PERCENTAGE_REMAINING={x,"BatteryPercentageRemaining"},BATTERY_VOLTAGE={x,"BatteryVoltage"},TEMPERATURE_MEASURED_VALUE={"TemperatureMeasurement",o},HUMIDITY_MEASURED_VALUE={"RelativeHumidity",o},ILLUMINANCE_MEASURED_VALUE={"IlluminanceMeasurement",o},PRESSURE_MEASURED_VALUE={"PressureMeasurement",o},ZONE_STATUS={"IASZone","ZoneStatus"},ACTIVE_POWER={n,"ActivePower"},RMS_VOLTAGE={n,"RMSVoltage"},RMS_CURRENT={n,"RMSCurrent"},CURRENT_SUMMATION_DELIVERED={"SimpleMetering","CurrentSummationDelivered"},OCCUPANCY={"OccupancySensing","Occupancy"},LOCAL_TEMPERATURE={e,"LocalTemperature"},OCCUPIED_HEATING_SETPOINT={e,"OccupiedHeatingSetpoint"},OCCUPIED_COOLING_SETPOINT={e,"OccupiedCoolingSetpoint"},SYSTEM_MODE={e,"SystemMode"},THERMOSTAT_RUNNING_STATE={e,"ThermostatRunningState"},THERMOSTAT_LOCAL_TEMPERATURE_CALIBRATION={e,"LocalTemperatureCalibration"},THERMOSTAT_PI_HEATING_DEMAND={e,"PIHeatingDemand"},FAN_MODE={"FanControl","FanMode"},CURRENT_POSITION_LIFT_PERCENTAGE={y,"CurrentPositionLiftPercentage"},CURRENT_POSITION_TILT_PERCENTAGE={y,"CurrentPositionTiltPercentage"},COLOR_TEMPERATURE_MIREDS={p,"ColorTemperatureMireds"},CURRENT_HUE={p,"CurrentHue"},CURRENT_SATURATION={p,"CurrentSaturation"}},{"name","emit","converter","from_device","to_device","scale","ignore_reported_scaler","use_reported_unity_scaler","component","endpoint","read_only","write_only","suppress_optimistic_state","handler","sender","command_id","command_extractor","tx_command_id","tx_command_direction","minimum_interval","maximum_interval","reportable_change","physical_reportable_change","reporting_defaults","read_on_configure","read_on_refresh","poll_interval","ias_configure_method","data_type","write_type","numeric_range","prefer_typed_value","prefer_plain_attribute_write","attribute_name","complex_type","mfg_code","profile_id","metering_kind"},{{"temperature_measurement","temperature","TEMPERATURE","TEMPERATURE_MEASURED_VALUE"},{"relative_humidity","humidity","RELATIVE_HUMIDITY","HUMIDITY_MEASURED_VALUE"},{"illuminance_measurement","illuminance","ILLUMINANCE","ILLUMINANCE_MEASURED_VALUE"},{"pressure_measurement","pressure","PRESSURE","PRESSURE_MEASURED_VALUE"},{"on_off","switch","ON_OFF","ON_OFF"},{"level_control","brightness","LEVEL_CONTROL","LEVEL_CURRENT_LEVEL"},{"power_configuration_battery","battery","POWER_CONFIGURATION","BATTERY_PERCENTAGE_REMAINING"},{"power_configuration_battery_voltage","battery_voltage","POWER_CONFIGURATION","BATTERY_VOLTAGE"},{"ias_zone","zone_status","IAS_ZONE","ZONE_STATUS"},{"electrical_measurement_power","power",w,"ACTIVE_POWER"},{"electrical_measurement_voltage","voltage",w,"RMS_VOLTAGE"},{"electrical_measurement_current","current",w,"RMS_CURRENT"},{"simple_metering","energy","SIMPLE_METERING","CURRENT_SUMMATION_DELIVERED"},{"occupancy_sensing","occupancy","OCCUPANCY_SENSING","OCCUPANCY"},{"thermostat_local_temperature","local_temperature",h,"LOCAL_TEMPERATURE"},{"thermostat_heating_setpoint","current_heating_setpoint",h,"OCCUPIED_HEATING_SETPOINT"},{"thermostat_cooling_setpoint","current_cooling_setpoint",h,"OCCUPIED_COOLING_SETPOINT"},{"thermostat_system_mode","system_mode",h,"SYSTEM_MODE"},{"thermostat_running_state","thermostat_operating_state",h,"THERMOSTAT_RUNNING_STATE"},{"thermostat_local_temperature_calibration","local_temperature_calibration",h,"THERMOSTAT_LOCAL_TEMPERATURE_CALIBRATION"},{"thermostat_pi_heating_demand","pi_heating_demand",h,"THERMOSTAT_PI_HEATING_DEMAND"},{"fan_control_mode","fan_mode","FAN_CONTROL","FAN_MODE"},{"window_covering_position","cover_position","WINDOW_COVERING","CURRENT_POSITION_LIFT_PERCENTAGE"},{"window_covering_tilt","cover_tilt","WINDOW_COVERING","CURRENT_POSITION_TILT_PERCENTAGE"},{"color_control_temperature","color_temperature",z,"COLOR_TEMPERATURE_MIREDS"},{"color_control_hue","color_hue",z,"CURRENT_HUE"},{"color_control_saturation","color_saturation",z,"CURRENT_SATURATION"}},{},{},{},{},{}
local function F(W,U,Q)
for name,X in pairs(Q)do
W[U..name]=X
end
end
local function C(A)
if A==nil then
return nil
end
if i[A]~=nil then
return i[A]end
return u.get_generated_cluster_id(A)
end
local function t(r,d)
if r==nil then
return nil
end
if g[r]~=nil then
return g[r]end
if d~=nil then
local B=u.get_generated_attribute_by_name(d,r)return B and B.ID or nil
end
return nil
end
local function j(b,c)
if b==nil or c==nil then
return false
end
local R=string.format("%04X:%04X",b,c)if m[R]then
return false
end
m[R]=true
k[#k+1]={cluster_id=b,attribute_id=c}return true
end
local function K(E)
local f={protocol="zcl"}for _,R in ipairs(N)do
f[R]=E[R]end
if f.write_type==nil then
f.write_type=E.data_type
end
return f
end
local function I()
for H,d in pairs(M)do
local b=u.get_generated_cluster_id(d)if b==nil then
T.warn(string.format("missing generated ZCL cluster '%s'",d))else
i[H]=b
end
end
end
local function G()
for H,V in pairs(s)do
local d,J=V[1],V[2]local B=u.get_generated_attribute_by_name(d,J)if B==nil then
T.warn(string.format("missing generated ZCL attribute '%s.%s'",d,J))else
g[H]=B.ID
end
end
end
function u.cluster_attribute(b,c,E)
local f=K(E or{})f.cluster_id=b
f.attribute_id=c
return f
end
function u.register_attribute(b,c)
return j(b,c)
end
function u.register_attributes_from_mappings(v)
if type(v)~="table"then
return v
end
for _,f in ipairs(v)do
if type(f)=="table"then
j(f.cluster_id,f.attribute_id)end
end
return v
end
function u.register_mapping(a)
local d=a.cluster_name or M[a.cluster]or a.cluster
local b=a.cluster_id or C(a.cluster)or C(d)local c=a.attribute_id or
t(a.attribute,d)or
t(a.attribute_name,d)if a.factory_name==nil or b==nil or c==nil then
T.warn(string.format("skip invalid zcl mapping definition factory=%s cluster=%s attribute=%s",tostring(a.factory_name),tostring(d),tostring(a.attribute_name or a.attribute)))return nil
end
local D={factory_name=a.factory_name,default_name=a.default_name,cluster_id=b,attribute_id=c,cluster_name=d,attribute_name=a.attribute_name or
(s[a.attribute]and s[a.attribute][2])or
a.attribute}l[#l+1]=D
j(b,c)
u[D.factory_name]=function(E)
local f=u.cluster_attribute(b,c,E)if f.name==nil then
f.name=D.default_name
end
return f
end
return D
end
I()G()u.CLUSTERS=i
u.ATTRIBUTES=g
u.MAPPING_DEFINITIONS=l
u.REGISTERED_ATTRIBUTES=k
F(u,"CLUSTER_",i)F(u,"ATTR_",g)for _,a in ipairs(O)do
u.register_mapping{factory_name=a[1],default_name=a[2],cluster=a[3],attribute=a[4]}end
function u.build_attribute_handlers(P)
local q={}for _,S in ipairs(u.REGISTERED_ATTRIBUTES)do
local b,c=S.cluster_id,S.attribute_id

q[b]=q[b]or{}q[b][c]=P(b,c)end
return q
end
end
return L
