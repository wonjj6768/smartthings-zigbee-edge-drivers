local a,H={},{"off","on","s","%","previous","Hz","restore","off_on","on_off","childLock","release","press","toggle","Reset","countdown","indicatorMode","powerOnBehavior","power_poll_interval","countdownTimerZclTwelveHours","countdownToTurnOff","countdownToTurnOn","acFrequency","powerFactor","indicator_mode","power_outage_memory","powerOutageMemory","identify","resetTotalEnergy","meteringOnlyMode","ts011fPlug1Countdown","bacchusPumpDuration","nousA11zCountdown","hg06620Countdown","nousA6zCountdown","thirdPlugGen3LedBrightness","ledBrightness","thirdPlugGen3CountdownOff","thirdPlugGen3CountdownOn","thirdPlugGen3PowerRiseThreshold","thirdPlugGen3PowerDropThreshold","thirdPlugGen3Frequency","thirdPlugGen3PowerFactor","thirdDualCountdownOffOne","thirdDualCountdownOffTwo","thirdDualCountdownOnOne","thirdDualCountdownOnTwo","thirdDualFrequencyOne","thirdDualFrequencyTwo","thirdDualLedBrightness","thirdDualPowerFactorOne","thirdDualPowerFactorTwo","off/on","on/off","ts011fPlug1PowerOutageMemory","ts011fPlug1IndicatorMode","ts011fPlug1ChildLock","ts011fPlug1SwitchTypeButton","bacchusBeeperOnLeak","bacchusTankFull","normal","full","nousA11zPowerBehavior","nousA11zIndicatorMode","nousA11zChildLock","nousA11zSwitchType","nousA11zIdentify","nousA6zPowerMemory","nousA6zIndicator","nousA6zChildLock","nousA6zButtonType","thirdPlugGen3PowerOnBehavior","thirdPlugGen3EnergyReset","thirdPlugGen3MeteringOnlyMode","thirdPlugGen3OverloadProtection","thirdDualEnergyResetOne","thirdDualEnergyResetTwo","thirdDualMeteringOnlyOne","thirdDualMeteringOnlyTwo","thirdDualPowerOnOne","thirdDualPowerOnTwo","lastPowerResponseTime"}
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
a.numeric=z({{18,18,"powerPollIntervalV2","powerPollInterval","powerPollIntervalRange",nil,nil,18,"Power poll interval",{5,3600,5,3,nil,1},5,3600,3},{30,nil,30,15,nil,nil,nil,"ts011f_plug1_countdown","Ts011f Plug1Countdown",{0,43200,1,3,nil,2},nil,nil,3},{31,nil,31,"pumpDuration",nil,nil,nil,"bacchus_pump_duration","Bacchus Pump Duration",{0,600,1,3,nil,3},nil,nil,3},{32,nil,32,15,nil,nil,nil,"nous_a11z_countdown","Nous A11z Countdown",{0,43200,1,3,nil,4},nil,nil,3},{19,nil,19,19,nil,nil,nil,"countdown_timer","Countdown Timer Zcl Twelve Hours",{0,43200,1,3,nil,5},nil,nil,3},{33,nil,33,15,nil,nil,nil,"hg06620_countdown","Hg06620Countdown",{nil,nil,nil,3,nil,6},nil,nil,3},{34,nil,34,15,nil,nil,nil,"nous_a6z_countdown","Nous A6z Countdown",{0,43200,1,3,nil,7},nil,nil,3},{35,nil,35,36,nil,nil,nil,"third_reality_gen3_led_brightness","Third Plug Gen3Led Brightness",{0,100,1,4,nil,8},nil,nil,4},{37,nil,37,20,nil,nil,nil,"third_reality_gen3_countdown_to_turn_off","Third Plug Gen3Countdown Off",{0,65535,1,3,nil,9},nil,nil,3},{38,nil,38,21,nil,nil,nil,"third_reality_gen3_countdown_to_turn_on","Third Plug Gen3Countdown On",{0,65535,1,3,nil,10},nil,nil,3},{39,nil,39,"powerRiseThreshold",nil,nil,nil,"third_reality_gen3_power_rise_threshold","Third Plug Gen3Power Rise Threshold",{1,3200,1,"W",nil,11},nil,nil,"W"},{40,nil,40,"powerDropThreshold",nil,nil,nil,"third_reality_gen3_power_drop_threshold","Third Plug Gen3Power Drop Threshold",{1,3200,1,"W",nil,12},nil,nil,"W"},{41,nil,41,22,nil,0,0,"third_reality_gen3_ac_frequency","Third Plug Gen3Frequency",{nil,nil,nil,6,nil,13},nil,nil,6},{42,nil,42,23,nil,0,0,"third_reality_gen3_power_factor","Third Plug Gen3Power Factor",{nil,nil,nil,4,nil,14},nil,nil,4},{43,nil,43,20,nil,nil,nil,"third_dual_countdown_off_one","Third Dual Countdown Off One",{0,65535,1,3,nil,15},nil,nil,3},{44,nil,44,20,nil,nil,nil,"third_dual_countdown_off_two","Third Dual Countdown Off Two",{0,65535,1,3,nil,16},nil,nil,3},{45,nil,45,21,nil,nil,nil,"third_dual_countdown_on_one","Third Dual Countdown On One",{0,65535,1,3,nil,17},nil,nil,3},{46,nil,46,21,nil,nil,nil,"third_dual_countdown_on_two","Third Dual Countdown On Two",{0,65535,1,3,nil,18},nil,nil,3},{47,nil,47,22,nil,0,0,"third_dual_frequency_one","Third Dual Frequency One",{nil,nil,nil,6,nil,19},nil,nil,6},{48,nil,48,22,nil,0,0,"third_dual_frequency_two","Third Dual Frequency Two",{nil,nil,nil,6,nil,20},nil,nil,6},{49,nil,49,36,nil,nil,nil,"third_dual_led_brightness","Third Dual Led Brightness",{0,100,1,4,nil,21},nil,nil,4},{50,nil,50,23,nil,0,0,"third_dual_power_factor_one","Third Dual Power Factor One",{nil,nil,nil,4,nil,22},nil,nil,4},{51,nil,51,23,nil,0,0,"third_dual_power_factor_two","Third Dual Power Factor Two",{nil,nil,nil,4,nil,23},nil,nil,4}},G)a.enum=z({{24,24,16,16,"supportedIndicatorModes",nil,nil,24,"Indicator mode",{1,52,53,2},{1,52,53,2},24,25,24},{25,25,26,26,"supportedPowerOutageMemories",nil,nil,25,"Power outage memory",{1,2,7},{1,2,7},26,27,26},{54,nil,54,26,nil,nil,nil,"ts011f_plug1_power_outage_memory","Ts011f Plug1Power Outage Memory",{1,2,7},{1,2,7},28,29,28},{55,nil,55,16,nil,nil,nil,"ts011f_plug1_indicator_mode","Ts011f Plug1Indicator Mode",{1,8,9,2},{1,8,9,2},30,31,30},{56,nil,56,10,nil,nil,nil,"ts011f_plug1_child_lock","Ts011f Plug1Child Lock",{1,2},{1,2},32,33,32},{57,nil,57,"switchTypeButton",nil,nil,nil,"ts011f_plug1_switch_type_button","Ts011f Plug1Switch Type Button",{11,12},{11,12},34,35,34},{58,nil,58,"beeperOnLeak",nil,nil,nil,"bacchus_beeper_on_leak","Bacchus Beeper On Leak",{1,2},{1,2},36,37,36},{59,nil,59,"tankFull",nil,0,0,"bacchus_tank_full","Bacchus Tank Full",{60,61},{60,61},38,39,38},{62,nil,62,17,nil,nil,nil,"nous_a11z_power_on_behavior","Nous A11z Power Behavior",{1,2,5},{1,2,5},40,41,40},{63,nil,63,16,nil,nil,nil,"nous_a11z_indicator_mode","Nous A11z Indicator Mode",{1,8,9,2},{1,8,9,2},42,43,42},{64,nil,64,10,nil,nil,nil,"nous_a11z_child_lock","Nous A11z Child Lock",{1,2},{1,2},44,45,44},{65,nil,65,"switchType",nil,nil,nil,"nous_a11z_switch_type","Nous A11z Switch Type",{11,12},{11,12},46,47,46},{66,nil,66,27,nil,nil,nil,"nous_a11z_identify","Nous A11z Identify",{27},{27},48,49,48},{10,nil,10,10,nil,nil,nil,"child_lock","Child Lock",{1,2},{1,2},50,51,50},{67,nil,67,"powerMemory",nil,nil,nil,"nous_a6z_power_memory","Nous A6z Power Memory",{1,2,7},{1,2,7},52,53,52},{68,nil,68,"indicator",nil,nil,nil,"nous_a6z_indicator","Nous A6z Indicator",{1,8,9,2},{1,8,9,2},54,55,54},{69,nil,69,10,nil,nil,nil,"nous_a6z_child_lock","Nous A6z Child Lock",{1,2},{1,2},56,57,56},{70,nil,70,"buttonType",nil,nil,nil,"nous_a6z_button_type","Nous A6z Button Type",{11,12},{11,12},58,59,58},{71,nil,71,17,nil,nil,nil,"third_reality_gen3_power_on_behavior","Third Plug Gen3Power On Behavior",{1,2,13,5},{1,2,13,5},60,61,60},{72,nil,72,28,nil,nil,nil,"third_reality_gen3_reset_total_energy","Third Plug Gen3Energy Reset",{14},{14},62,63,62},{73,nil,73,29,nil,nil,nil,"third_reality_gen3_metering_only_mode","Third Plug Gen3Metering Only Mode",{1,2},{1,2},64,65,64},{74,nil,74,"overloadProtection",nil,nil,nil,"third_reality_gen3_overload_protection","Third Plug Gen3Overload Protection",{1,2},{1,2},66,67,66},{75,nil,75,28,nil,nil,nil,"third_dual_energy_reset_one","Third Dual Energy Reset One",{14},{14},68,69,68},{76,nil,76,28,nil,nil,nil,"third_dual_energy_reset_two","Third Dual Energy Reset Two",{14},{14},70,71,70},{77,nil,77,29,nil,nil,nil,"third_dual_metering_only_one","Third Dual Metering Only One",{1,2},{1,2},72,73,72},{78,nil,78,29,nil,nil,nil,"third_dual_metering_only_two","Third Dual Metering Only Two",{1,2},{1,2},74,75,74},{79,nil,79,17,nil,nil,nil,"third_dual_power_on_one","Third Dual Power On One",{1,2,13,5},{1,2,13,5},76,77,76},{80,nil,80,17,nil,nil,nil,"third_dual_power_on_two","Third Dual Power On Two",{1,2,13,5},{1,2,13,5},78,79,78}},K)a.text=z({{"last_power_response_time",81,81,0,0,nil,"Last power response time",64}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
