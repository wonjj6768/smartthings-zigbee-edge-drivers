local a,H={},{"%","off","on","inactive","toggle","normal","clear","active","low","batteryPercent","s","previous","lx","action","batteryLow","prealarm","critical_alarm","smoke_active","co_active","gas_active","heat_active","stop","smoke_siren","co_siren","alarm","powerOnBehavior","zgZvHoldTime","holdTime","zgZvMotionSensitivity","motionSensitivity","zgZvThHoldTime","zgZvThMotionSensitivity","zgDualFadingTime","zgDualZoneOneMotion","zgDualZoneOneStill","zgDualZoneTwoMotion","zgDualZoneTwoStill","zgDualZoneThreeMotion","zgDualZoneThreeStill","zgDualRadarScans","zgDualIlluminanceRaw","zgDualIlluminance","illuminance","hmS1MBatteryPercent","hmS1MHumidity","hmS1MSmokeLevel","hmS1MShieldingTime","hmS1MTempOffset","tempOffset","hmS1MHumidityOffset","hmS1MReportedCount","reportedCount","hmS1MRejoinCount","rejoinCount","hmS1MRebootCount","rebootCount","hmC1MBatteryPercent","hmC1MCoPpm","hmC1MTempOffset","hmC1MReportedCount","hmC1MRejoinCount","hmC1MRebootCount","thirdScaleBattery","thirdScaleGrams","third_scale_weight","trfBatteryPercent","trfDirtyLevel","trfPressure","easyDs01Battery","easyMs01Battery","easyWs01Battery","hs106zIlluminance","hs106zRaw","zgZvPowerOnBehavior","zgZvAction","zgZvThPowerOnBehavior","zgZvThAction","sbdw302HandlePosition","closed","tilted","open","sbdw302BatteryLow","zgDualPowerOn","zgDualPresenceState","motion","presence","motion_and_presence","zgDualAction","hmS1MTestState","testState","hmS1MAlarmState","alarmState","alarmed","hmS1MInterconnectable","interconnectable","hmS1MSmokeUnit","dB/m","%ft OBS","hmS1MChamberState","light_contamination","medium_contamination","critical_contamination","hmS1MLinkState","linkState","hmS1MSirenMode","sirenMode","hmC1MTestState","hmC1MLifeState","expires_soon","expired","hmC1MAlarmState","warning_alarm","hmC1MPreheatState","preheating","hmC1MInterconnectable","hmC1MSirenMode","hmC1MLinkState","mirSr100Alarm","mirSr100SwitchAction","somfyOpenAlarm","easyDs01BatteryLow","easyMs01BatteryLow","easyWs01BatteryLow","hs106zRawDisplay","lastPowerResponseTime","hmS1MFaultState","faultState","hmS1MMuteState","muteState","hmC1MFaultState","hmC1MMuteState","thirdScaleImperial"}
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
a.numeric=z({{27,nil,27,28,nil,nil,nil,"zgzv_hold_time","Zg Zv Hold Time",{0,524,1,11,nil,1},nil,nil,11},{29,nil,29,30,nil,nil,nil,"zgzv_motion_sensitivity","Zg Zv Motion Sensitivity",{1,254,1,nil,nil,2}},{31,nil,31,28,nil,nil,nil,"zgzv_th_hold_time","Zg Zv Th Hold Time",{0,524,1,11,nil,3},nil,nil,11},{32,nil,32,30,nil,nil,nil,"zgzv_th_motion_sensitivity","Zg Zv Th Motion Sensitivity",{1,254,1,nil,nil,4}},{33,nil,33,"fadingTime",nil,nil,nil,"zg_dual_FadingTime","Zg Dual Fading Time",{nil,nil,nil,11,nil,5},nil,nil,11},{34,nil,34,"zoneOneMotionThreshold",nil,nil,nil,"zg_dual_ZoneOneMotion","Zg Dual Zone One Motion",{nil,nil,nil,nil,nil,6}},{35,nil,35,"zoneOneStillThreshold",nil,nil,nil,"zg_dual_ZoneOneStill","Zg Dual Zone One Still",{nil,nil,nil,nil,nil,7}},{36,nil,36,"zoneTwoMotionThreshold",nil,nil,nil,"zg_dual_ZoneTwoMotion","Zg Dual Zone Two Motion",{nil,nil,nil,nil,nil,8}},{37,nil,37,"zoneTwoStillThreshold",nil,nil,nil,"zg_dual_ZoneTwoStill","Zg Dual Zone Two Still",{nil,nil,nil,nil,nil,9}},{38,nil,38,"zoneThreeMotionThreshold",nil,nil,nil,"zg_dual_ZoneThreeMotion","Zg Dual Zone Three Motion",{nil,nil,nil,nil,nil,10}},{39,nil,39,"zoneThreeStillThreshold",nil,nil,nil,"zg_dual_ZoneThreeStill","Zg Dual Zone Three Still",{nil,nil,nil,nil,nil,11}},{40,nil,40,"radarTriggerScans",nil,nil,nil,"zg_dual_RadarScans","Zg Dual Radar Scans",{nil,nil,nil,nil,nil,12}},{41,nil,41,"illuminanceRaw",nil,0,0,"zg_dual_illuminance_raw","Zg Dual Illuminance Raw",{nil,nil,nil,nil,nil,13}},{42,nil,42,43,nil,0,0,"zg_dual_illuminance","Zg Dual Illuminance",{nil,nil,nil,13,nil,14},nil,nil,13},{44,nil,44,10,nil,0,0,"hm_s1_m_battery","Hm S1MBattery Percent",{nil,nil,nil,1,nil,15},nil,nil,1},{45,nil,45,"humidity",nil,0,0,"hm_s1_m_humidity","Hm S1MHumidity",{nil,nil,nil,1,nil,16},nil,nil,1},{46,nil,46,"smokeLevel",nil,0,0,"hm_s1_m_smoke_level","Hm S1MSmoke Level",{nil,nil,nil,nil,nil,17}},{47,nil,47,"shieldingTime",nil,nil,nil,"hm_s1_m_shielding_sensor_detection","Hm S1MShielding Time",{nil,nil,nil,"min",nil,18},nil,nil,"min"},{48,nil,48,49,nil,nil,nil,"hm_s1_m_temperature_offset","Hm S1MTemp Offset",{nil,nil,nil,"C",nil,19},nil,nil,"C"},{50,nil,50,"humidityOffset",nil,nil,nil,"hm_s1_m_humidity_offset","Hm S1MHumidity Offset",{nil,nil,nil,1,nil,20},nil,nil,1},{51,nil,51,52,nil,0,0,"hm_s1_m_reported_packages","Hm S1MReported Count",{nil,nil,nil,nil,nil,21}},{53,nil,53,54,nil,0,0,"hm_s1_m_rejoin_count","Hm S1MRejoin Count",{nil,nil,nil,nil,nil,22}},{55,nil,55,56,nil,0,0,"hm_s1_m_reboot_count","Hm S1MReboot Count",{nil,nil,nil,nil,nil,23}},{57,nil,57,10,nil,0,0,"hm_c1_m_battery","Hm C1MBattery Percent",{nil,nil,nil,1,nil,24},nil,nil,1},{58,nil,58,"coPpm",nil,0,0,"hm_c1_m_co","Hm C1MCo Ppm",{nil,nil,nil,"ppm",nil,25},nil,nil,"ppm"},{59,nil,59,49,nil,nil,nil,"hm_c1_m_temperature_offset","Hm C1MTemp Offset",{nil,nil,nil,"C",nil,26},nil,nil,"C"},{60,nil,60,52,nil,0,0,"hm_c1_m_reported_packages","Hm C1MReported Count",{nil,nil,nil,nil,nil,27}},{61,nil,61,54,nil,0,0,"hm_c1_m_rejoin_count","Hm C1MRejoin Count",{nil,nil,nil,nil,nil,28}},{62,nil,62,56,nil,0,0,"hm_c1_m_reboot_count","Hm C1MReboot Count",{nil,nil,nil,nil,nil,29}},{63,nil,63,10,nil,0,0,"third_scale_battery","Third Scale Battery",{0,100,0.5,1,nil,30},nil,nil,1},{64,nil,64,"weight",nil,0,0,65,"Third Scale Grams",{-32768,32767,1,"g",nil,31},nil,nil,"g"},{66,nil,66,10,nil,0,0,"trf_battery_percent","Trf Battery Percent",{0,127,0.5,1,nil,32},nil,nil,1},{67,nil,67,"dirtyLevel",nil,0,0,"trf_dirty_level","Trf Dirty Level",{nil,nil,nil,1,nil,33},nil,nil,1},{68,nil,68,"pressure",nil,0,0,"trf_pressure","Trf Pressure",{-32767,32767,1,"hPa",nil,34},nil,nil,"hPa"},{69,nil,69,10,nil,0,0,"easyiot_ds01_battery_percent","Easy Ds01Battery",{0,100,0.5,1,nil,35},nil,nil,1},{70,nil,70,10,nil,0,0,"easyiot_ms01_battery_percent","Easy Ms01Battery",{0,100,0.5,1,nil,36},nil,nil,1},{71,nil,71,10,nil,0,0,"easyiot_ws01_battery_percent","Easy Ws01Battery",{0,100,0.5,1,nil,37},nil,nil,1},{72,nil,72,43,nil,0,0,"hs106z_illuminance","Hs106z Illuminance",{nil,nil,nil,13,nil,38},nil,nil,13},{73,nil,73,"raw",nil,0,0,"hs106z_raw","Hs106z Raw",{0,65534,1,nil,nil,39}}},G)a.enum=z({{74,nil,74,26,nil,nil,nil,"zgzv_power_on_behavior","Zg Zv Power On Behavior",{2,3,5,12},{2,3,5,12},40,41,40},{75,nil,75,14,nil,0,0,"zgzv_action","Zg Zv Action",{3,2,5},{3,2,5},42,43,42},{76,nil,76,26,nil,nil,nil,"zgzv_th_power_on_behavior","Zg Zv Th Power On Behavior",{2,3,5,12},{2,3,5,12},44,45,44},{77,nil,77,14,nil,0,0,"zgzv_th_action","Zg Zv Th Action",{3,2,5},{3,2,5},46,47,46},{78,nil,78,"handlePosition",nil,0,0,"sbdw302_handle_position","Sbdw302Handle Position",{79,80,81},{79,80,81},48,49,48},{82,nil,82,15,nil,0,0,"sbdw302_battery_low","Sbdw302Battery Low",{6,9},{6,9},50,51,50},{83,nil,83,26,nil,nil,nil,"zg_dual_PowerOn","Zg Dual Power On",{2,3,5,12},{2,3,5,12},52,53,52},{84,nil,84,"presenceState",nil,0,0,"zg_dual_PresenceState","Zg Dual Presence State",{7,85,86,87},{7,85,86,87},54,55,54},{88,nil,88,14,nil,0,0,"zg_dual_Action","Zg Dual Action",{3,2,5},{3,2,5},56,57,56},{89,nil,89,90,nil,0,0,"hm_s1_m_test","Hm S1MTest State",{4,8},{4,8},58,59,58},{91,nil,91,92,nil,0,0,"hm_s1_m_alarm_state","Hm S1MAlarm State",{6,16,93,17},{6,16,93,17},60,61,60},{94,nil,94,95,nil,0,0,"hm_s1_m_interconnectable","Hm S1MInterconnectable",{4,8},{4,8},62,63,62},{96,nil,96,"smokeUnit",nil,0,0,"hm_s1_m_smoke_unit","Hm S1MSmoke Unit",{97,98},{97,98},64,65,64},{99,nil,99,"chamberState",nil,0,0,"hm_s1_m_chamber_contamination","Hm S1MChamber State",{6,100,101,102},{6,100,101,102},66,67,66},{103,nil,103,104,nil,0,0,"hm_s1_m_link_available","Hm S1MLink State",{4,18,19,20,21},{4,18,19,20,21},68,69,68},{105,nil,105,106,nil,nil,nil,"hm_s1_m_siren_for_automation_only","Hm S1MSiren Mode",{22,23,24},{22,23,24},70,71,70},{107,nil,107,90,nil,0,0,"hm_c1_m_test","Hm C1MTest State",{4,8},{4,8},72,73,72},{108,nil,108,"lifeState",nil,0,0,"hm_c1_m_endoflife","Hm C1MLife State",{6,109,110},{6,109,110},74,75,74},{111,nil,111,92,nil,0,0,"hm_c1_m_alarm_state","Hm C1MAlarm State",{6,16,112,17},{6,16,112,17},76,77,76},{113,nil,113,"preheatState",nil,0,0,"hm_c1_m_preheating","Hm C1MPreheat State",{6,114},{6,114},78,79,78},{115,nil,115,95,nil,0,0,"hm_c1_m_interconnectable","Hm C1MInterconnectable",{4,8},{4,8},80,81,80},{116,nil,116,106,nil,nil,nil,"hm_c1_m_siren_for_automation_only","Hm C1MSiren Mode",{22,23,24},{22,23,24},82,83,82},{117,nil,117,104,nil,0,0,"hm_c1_m_link_available","Hm C1MLink State",{4,18,19,20,21},{4,18,19,20,21},84,85,84},{118,nil,118,25,nil,0,0,"mir_sr100_alarm","Mir Sr100Alarm",{7,25},{7,25},86,87,86},{119,nil,119,14,nil,0,0,"mir_sr100_switch_action","Mir Sr100Switch Action",{3,2},{3,2},88,89,88},{120,nil,120,25,nil,0,0,"somfy_open_alarm","Somfy Open Alarm",{8,4},{8,4},90,91,90},{121,nil,121,15,nil,0,0,"easyiot_ds01_battery_low","Easy Ds01Battery Low",{7,9},{7,9},92,93,92},{122,nil,122,15,nil,0,0,"easyiot_ms01_battery_low","Easy Ms01Battery Low",{7,9},{7,9},94,95,94},{123,nil,123,15,nil,0,0,"easyiot_ws01_battery_low","Easy Ws01Battery Low",{7,9},{7,9},96,97,96},{124,nil,124,"rawDisplay",nil,nil,nil,"hs106z_raw_display","Hs106z Raw Display",{2,3},{2,3},98,99,98}},K)a.text=z({{"last_power_response_time",125,125,0,0,nil,"Last power response time",64},{126,126,127,0,0,"hm_s1_m_fault_state","Hm S1MFault State",66},{128,128,129,0,0,"hm_s1_m_muted","Hm S1MMute State",87},{130,130,127,0,0,"hm_c1_m_fault_state","Hm C1MFault State",66},{131,131,129,0,0,"hm_c1_m_muted","Hm C1MMute State",87},{132,132,"poundOunce",0,0,65,"Third Scale Imperial",32}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
