local a,H={},{"%","off","on","normal","inactive","low","toggle","clear","active","batteryPercent","s","batteryLow","previous","lx","action","prealarm","critical_alarm","smoke_active","co_active","gas_active","heat_active","stop","smoke_siren","co_siren","alarm","battery_low","powerOnBehavior","zgZvHoldTime","holdTime","zgZvMotionSensitivity","motionSensitivity","zgZvThHoldTime","zgZvThMotionSensitivity","zgDualFadingTime","zgDualZoneOneMotion","zgDualZoneOneStill","zgDualZoneTwoMotion","zgDualZoneTwoStill","zgDualZoneThreeMotion","zgDualZoneThreeStill","zgDualRadarScans","zgDualIlluminanceRaw","zgDualIlluminance","illuminance","hmS1MBatteryPercent","hmS1MHumidity","hmS1MSmokeLevel","hmS1MShieldingTime","hmS1MTempOffset","tempOffset","hmS1MHumidityOffset","hmS1MReportedCount","reportedCount","hmS1MRejoinCount","rejoinCount","hmS1MRebootCount","rebootCount","hmC1MBatteryPercent","hmC1MCoPpm","hmC1MTempOffset","hmC1MReportedCount","hmC1MRejoinCount","hmC1MRebootCount","thirdScaleBattery","thirdScaleGrams","third_scale_weight","trfBatteryPercent","trfDirtyLevel","trfPressure","easyDs01Battery","easyMs01Battery","easyWs01Battery","hs106zIlluminance","hs106zRaw","zgZvPowerOnBehavior","zgZvAction","zgZvThPowerOnBehavior","zgZvThAction","sbdw302HandlePosition","closed","tilted","open","sbdw302BatteryLow","zgDualPowerOn","zgDualPresenceState","motion","presence","motion_and_presence","zgDualAction","hmS1MTestState","testState","hmS1MAlarmState","alarmState","alarmed","hmS1MInterconnectable","interconnectable","hmS1MSmokeUnit","dB/m","%ft OBS","hmS1MChamberState","light_contamination","medium_contamination","critical_contamination","hmS1MLinkState","linkState","hmS1MSirenMode","sirenMode","hmC1MTestState","hmC1MLifeState","expires_soon","expired","hmC1MAlarmState","warning_alarm","hmC1MPreheatState","preheating","hmC1MInterconnectable","hmC1MSirenMode","hmC1MLinkState","mirSr100Alarm","mirSr100SwitchAction","somfyOpenAlarm","easyDs01BatteryLow","easyMs01BatteryLow","easyWs01BatteryLow","hs106zRawDisplay","zp01Sensitivity","medium","zp01KeepTime","lastPowerResponseTime","hmS1MFaultState","faultState","hmS1MMuteState","muteState","hmC1MFaultState","hmC1MMuteState","thirdScaleImperial"}
local function b(g)
if type(g)=="number"then return H[g]end
return g
end
local function p(g)local suffix=b(g);if suffix==nil then return nil end;return"concertmirror08464."..suffix end
local t={}
local function q(k)
if type(k)~="number"then return{}end
local x=t[k]if x~=nil then return x end
local n={}t[k]=n
return n
end
local function s(D,k)
if type(D)~="table"then return nil end
local n=q(k)for A,g in ipairs(D)do n[A]=b(g)end
return n
end
local function i(g,E)
if g==nil then return E end
if g==0 then return nil end
return b(g)
end
local function m(attribute_name)
if type(attribute_name)~="string"or attribute_name==""then return nil end
return"set"..attribute_name:sub(1,1):upper()..attribute_name:sub(2)
end
local function J(g)
if type(g)~="table"then return nil end
local n=q(g[6])n.minimum=g[1]n.maximum=g[2]n.step=g[3]n.unit=b(g[4])n.allowed_values=s(g[5],g[7])return n
end
local function w(j,k)
if j==nil and k==nil then return nil end
local n=q(k)n.allowed_values=j
return n
end
local function G(f)
local attribute_name=b(f[4])return{kind="numeric",emit_name=b(f[1]),range_key=b(f[2]),capability_id=p(f[3]),attribute_name=attribute_name,range_attribute_name=b(f[5]),command_name=i(f[6],m(attribute_name)),argument_name=i(f[7],attribute_name),mapping_name=b(f[8]),label=b(f[9]),default_range=J(f[10]),event_minimum=f[11],event_maximum=f[12],event_unit=b(f[13])}
end
local function K(f)
local attribute_name,u,r=b(f[4]),s(f[10],f[12]),s(f[11],f[14])local d=w(r,f[13])return{kind="enum",emit_name=b(f[1]),range_key=b(f[2]),capability_id=p(f[3]),attribute_name=attribute_name,supported_attribute_name=b(f[5]),command_name=i(f[6],m(attribute_name)),argument_name=i(f[7],attribute_name),mapping_name=b(f[8]),label=b(f[9]),supported_values=u,default_range=d}
end
local function M(f)
local attribute_name=b(f[3])return{kind="text",emit_name=b(f[1]),capability_id=p(f[2]),attribute_name=attribute_name,command_name=i(f[4],m(attribute_name)),argument_name=i(f[5],attribute_name),mapping_name=b(f[6]),label=b(f[7]),maximum_length=f[8]}
end
local function z(L,F)
local n={}for _,f in ipairs(L)do n[#n+1]=F(f)end
return n
end
a.numeric=z({{28,nil,28,29,nil,nil,nil,"zgzv_hold_time","Zg Zv Hold Time",{0,524,1,11,nil,1},nil,nil,11},{30,nil,30,31,nil,nil,nil,"zgzv_motion_sensitivity","Zg Zv Motion Sensitivity",{1,254,1,nil,nil,2}},{32,nil,32,29,nil,nil,nil,"zgzv_th_hold_time","Zg Zv Th Hold Time",{0,524,1,11,nil,3},nil,nil,11},{33,nil,33,31,nil,nil,nil,"zgzv_th_motion_sensitivity","Zg Zv Th Motion Sensitivity",{1,254,1,nil,nil,4}},{34,nil,34,"fadingTime",nil,nil,nil,"zg_dual_FadingTime","Zg Dual Fading Time",{nil,nil,nil,11,nil,5},nil,nil,11},{35,nil,35,"zoneOneMotionThreshold",nil,nil,nil,"zg_dual_ZoneOneMotion","Zg Dual Zone One Motion",{nil,nil,nil,nil,nil,6}},{36,nil,36,"zoneOneStillThreshold",nil,nil,nil,"zg_dual_ZoneOneStill","Zg Dual Zone One Still",{nil,nil,nil,nil,nil,7}},{37,nil,37,"zoneTwoMotionThreshold",nil,nil,nil,"zg_dual_ZoneTwoMotion","Zg Dual Zone Two Motion",{nil,nil,nil,nil,nil,8}},{38,nil,38,"zoneTwoStillThreshold",nil,nil,nil,"zg_dual_ZoneTwoStill","Zg Dual Zone Two Still",{nil,nil,nil,nil,nil,9}},{39,nil,39,"zoneThreeMotionThreshold",nil,nil,nil,"zg_dual_ZoneThreeMotion","Zg Dual Zone Three Motion",{nil,nil,nil,nil,nil,10}},{40,nil,40,"zoneThreeStillThreshold",nil,nil,nil,"zg_dual_ZoneThreeStill","Zg Dual Zone Three Still",{nil,nil,nil,nil,nil,11}},{41,nil,41,"radarTriggerScans",nil,nil,nil,"zg_dual_RadarScans","Zg Dual Radar Scans",{nil,nil,nil,nil,nil,12}},{42,nil,42,"illuminanceRaw",nil,0,0,"zg_dual_illuminance_raw","Zg Dual Illuminance Raw",{nil,nil,nil,nil,nil,13}},{43,nil,43,44,nil,0,0,"zg_dual_illuminance","Zg Dual Illuminance",{nil,nil,nil,14,nil,14},nil,nil,14},{45,nil,45,10,nil,0,0,"hm_s1_m_battery","Hm S1MBattery Percent",{nil,nil,nil,1,nil,15},nil,nil,1},{46,nil,46,"humidity",nil,0,0,"hm_s1_m_humidity","Hm S1MHumidity",{nil,nil,nil,1,nil,16},nil,nil,1},{47,nil,47,"smokeLevel",nil,0,0,"hm_s1_m_smoke_level","Hm S1MSmoke Level",{nil,nil,nil,nil,nil,17}},{48,nil,48,"shieldingTime",nil,nil,nil,"hm_s1_m_shielding_sensor_detection","Hm S1MShielding Time",{nil,nil,nil,"min",nil,18},nil,nil,"min"},{49,nil,49,50,nil,nil,nil,"hm_s1_m_temperature_offset","Hm S1MTemp Offset",{nil,nil,nil,"C",nil,19},nil,nil,"C"},{51,nil,51,"humidityOffset",nil,nil,nil,"hm_s1_m_humidity_offset","Hm S1MHumidity Offset",{nil,nil,nil,1,nil,20},nil,nil,1},{52,nil,52,53,nil,0,0,"hm_s1_m_reported_packages","Hm S1MReported Count",{nil,nil,nil,nil,nil,21}},{54,nil,54,55,nil,0,0,"hm_s1_m_rejoin_count","Hm S1MRejoin Count",{nil,nil,nil,nil,nil,22}},{56,nil,56,57,nil,0,0,"hm_s1_m_reboot_count","Hm S1MReboot Count",{nil,nil,nil,nil,nil,23}},{58,nil,58,10,nil,0,0,"hm_c1_m_battery","Hm C1MBattery Percent",{nil,nil,nil,1,nil,24},nil,nil,1},{59,nil,59,"coPpm",nil,0,0,"hm_c1_m_co","Hm C1MCo Ppm",{nil,nil,nil,"ppm",nil,25},nil,nil,"ppm"},{60,nil,60,50,nil,nil,nil,"hm_c1_m_temperature_offset","Hm C1MTemp Offset",{nil,nil,nil,"C",nil,26},nil,nil,"C"},{61,nil,61,53,nil,0,0,"hm_c1_m_reported_packages","Hm C1MReported Count",{nil,nil,nil,nil,nil,27}},{62,nil,62,55,nil,0,0,"hm_c1_m_rejoin_count","Hm C1MRejoin Count",{nil,nil,nil,nil,nil,28}},{63,nil,63,57,nil,0,0,"hm_c1_m_reboot_count","Hm C1MReboot Count",{nil,nil,nil,nil,nil,29}},{64,nil,64,10,nil,0,0,"third_scale_battery","Third Scale Battery",{0,100,0.5,1,nil,30},nil,nil,1},{65,nil,65,"weight",nil,0,0,66,"Third Scale Grams",{-32768,32767,1,"g",nil,31},nil,nil,"g"},{67,nil,67,10,nil,0,0,"trf_battery_percent","Trf Battery Percent",{0,127,0.5,1,nil,32},nil,nil,1},{68,nil,68,"dirtyLevel",nil,0,0,"trf_dirty_level","Trf Dirty Level",{nil,nil,nil,1,nil,33},nil,nil,1},{69,nil,69,"pressure",nil,0,0,"trf_pressure","Trf Pressure",{-32767,32767,1,"hPa",nil,34},nil,nil,"hPa"},{70,nil,70,10,nil,0,0,"easyiot_ds01_battery_percent","Easy Ds01Battery",{0,100,0.5,1,nil,35},nil,nil,1},{71,nil,71,10,nil,0,0,"easyiot_ms01_battery_percent","Easy Ms01Battery",{0,100,0.5,1,nil,36},nil,nil,1},{72,nil,72,10,nil,0,0,"easyiot_ws01_battery_percent","Easy Ws01Battery",{0,100,0.5,1,nil,37},nil,nil,1},{73,nil,73,44,nil,0,0,"hs106z_illuminance","Hs106z Illuminance",{nil,nil,nil,14,nil,38},nil,nil,14},{74,nil,74,"raw",nil,0,0,"hs106z_raw","Hs106z Raw",{0,65534,1,nil,nil,39}}},G)a.enum=z({{26,26,12,12,nil,0,0,26,"Battery low",{4,6},{4,6},40,41,40},{75,nil,75,27,nil,nil,nil,"zgzv_power_on_behavior","Zg Zv Power On Behavior",{2,3,7,13},{2,3,7,13},42,43,42},{76,nil,76,15,nil,0,0,"zgzv_action","Zg Zv Action",{3,2,7},{3,2,7},44,45,44},{77,nil,77,27,nil,nil,nil,"zgzv_th_power_on_behavior","Zg Zv Th Power On Behavior",{2,3,7,13},{2,3,7,13},46,47,46},{78,nil,78,15,nil,0,0,"zgzv_th_action","Zg Zv Th Action",{3,2,7},{3,2,7},48,49,48},{79,nil,79,"handlePosition",nil,0,0,"sbdw302_handle_position","Sbdw302Handle Position",{80,81,82},{80,81,82},50,51,50},{83,nil,83,12,nil,0,0,"sbdw302_battery_low","Sbdw302Battery Low",{4,6},{4,6},52,53,52},{84,nil,84,27,nil,nil,nil,"zg_dual_PowerOn","Zg Dual Power On",{2,3,7,13},{2,3,7,13},54,55,54},{85,nil,85,"presenceState",nil,0,0,"zg_dual_PresenceState","Zg Dual Presence State",{8,86,87,88},{8,86,87,88},56,57,56},{89,nil,89,15,nil,0,0,"zg_dual_Action","Zg Dual Action",{3,2,7},{3,2,7},58,59,58},{90,nil,90,91,nil,0,0,"hm_s1_m_test","Hm S1MTest State",{5,9},{5,9},60,61,60},{92,nil,92,93,nil,0,0,"hm_s1_m_alarm_state","Hm S1MAlarm State",{4,16,94,17},{4,16,94,17},62,63,62},{95,nil,95,96,nil,0,0,"hm_s1_m_interconnectable","Hm S1MInterconnectable",{5,9},{5,9},64,65,64},{97,nil,97,"smokeUnit",nil,0,0,"hm_s1_m_smoke_unit","Hm S1MSmoke Unit",{98,99},{98,99},66,67,66},{100,nil,100,"chamberState",nil,0,0,"hm_s1_m_chamber_contamination","Hm S1MChamber State",{4,101,102,103},{4,101,102,103},68,69,68},{104,nil,104,105,nil,0,0,"hm_s1_m_link_available","Hm S1MLink State",{5,18,19,20,21},{5,18,19,20,21},70,71,70},{106,nil,106,107,nil,nil,nil,"hm_s1_m_siren_for_automation_only","Hm S1MSiren Mode",{22,23,24},{22,23,24},72,73,72},{108,nil,108,91,nil,0,0,"hm_c1_m_test","Hm C1MTest State",{5,9},{5,9},74,75,74},{109,nil,109,"lifeState",nil,0,0,"hm_c1_m_endoflife","Hm C1MLife State",{4,110,111},{4,110,111},76,77,76},{112,nil,112,93,nil,0,0,"hm_c1_m_alarm_state","Hm C1MAlarm State",{4,16,113,17},{4,16,113,17},78,79,78},{114,nil,114,"preheatState",nil,0,0,"hm_c1_m_preheating","Hm C1MPreheat State",{4,115},{4,115},80,81,80},{116,nil,116,96,nil,0,0,"hm_c1_m_interconnectable","Hm C1MInterconnectable",{5,9},{5,9},82,83,82},{117,nil,117,107,nil,nil,nil,"hm_c1_m_siren_for_automation_only","Hm C1MSiren Mode",{22,23,24},{22,23,24},84,85,84},{118,nil,118,105,nil,0,0,"hm_c1_m_link_available","Hm C1MLink State",{5,18,19,20,21},{5,18,19,20,21},86,87,86},{119,nil,119,25,nil,0,0,"mir_sr100_alarm","Mir Sr100Alarm",{8,25},{8,25},88,89,88},{120,nil,120,15,nil,0,0,"mir_sr100_switch_action","Mir Sr100Switch Action",{3,2},{3,2},90,91,90},{121,nil,121,25,nil,0,0,"somfy_open_alarm","Somfy Open Alarm",{9,5},{9,5},92,93,92},{122,nil,122,12,nil,0,0,"easyiot_ds01_battery_low","Easy Ds01Battery Low",{8,6},{8,6},94,95,94},{123,nil,123,12,nil,0,0,"easyiot_ms01_battery_low","Easy Ms01Battery Low",{8,6},{8,6},96,97,96},{124,nil,124,12,nil,0,0,"easyiot_ws01_battery_low","Easy Ws01Battery Low",{8,6},{8,6},98,99,98},{125,nil,125,"rawDisplay",nil,nil,nil,"hs106z_raw_display","Hs106z Raw Display",{2,3},{2,3},100,101,100},{126,nil,126,"sensitivity",nil,nil,nil,"zp01_sensitivity","Zp01Sensitivity",{6,127,"high"},{6,127,"high"},102,103,102},{128,nil,128,"keepTime",nil,nil,nil,"zp01_keep_time","Zp01Keep Time",{"30","60","120"},{"30","60","120"},104,105,104}},K)a.text=z({{"last_power_response_time",129,129,0,0,nil,"Last power response time",64},{130,130,131,0,0,"hm_s1_m_fault_state","Hm S1MFault State",66},{132,132,133,0,0,"hm_s1_m_muted","Hm S1MMute State",87},{134,134,131,0,0,"hm_c1_m_fault_state","Hm C1MFault State",66},{135,135,133,0,0,"hm_c1_m_muted","Hm C1MMute State",87},{136,136,"poundOunce",0,0,66,"Third Scale Imperial",32}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
local function o(y)
for _,e in ipairs(y)do
a.by_emit_name[e.emit_name]=e
if type(e.capability_id)=="string"and e.capability_id~=""then a.by_capability_id[e.capability_id]=e end
if type(e.range_key)=="string"and e.range_key~=""then a.by_range_key[e.range_key]=e end
end
end
o(a.numeric)o(a.enum)o(a.text)a.by_emit_name[a.driver_message.emit_name]=a.driver_message
a.by_capability_id[a.driver_message.capability_id]=a.driver_message
local function l(j)
if type(j)~="table"then return nil end
local B={}for A,g in ipairs(j)do B[A]=g end
return B
end
function a.resolve_range(v,e)
if type(e)~="table"then return nil end
local d,C=type(e.default_range)=="table"and e.default_range or nil,type(v)=="table"and v.presence_capability_ranges or nil

local h=type(C)=="table"and C[e.range_key]or nil
if type(h)~="table"then h=d end
if type(h)~="table"then return nil end
return{minimum=type(h.minimum)=="number"and h.minimum or(d and d.minimum or nil),maximum=type(h.maximum)=="number"and h.maximum or(d and d.maximum or nil),step=type(h.step)=="number"and h.step or(d and d.step or nil),unit=type(h.unit)=="string"and h.unit or(d and d.unit or nil),allowed_values=type(h.allowed_values)=="table"and l(h.allowed_values)or l(d and d.allowed_values or nil)}
end
return a
