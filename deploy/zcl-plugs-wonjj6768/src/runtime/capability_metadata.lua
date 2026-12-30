local a,H={},{"off","on","s","previous","ON","OFF","%","toggle","W","restore","childLock","LOCK","UNLOCK","Hz","off_on","on_off","release","press","powerOnBehavior","Reset","indicatorMode","countdown","kWh","overload","off/on","on/off","powerOutageMemory","inverted","enabled","disabled","power_poll_interval","countdownTimerZclTwelveHours","countdownToTurnOff","countdownToTurnOn","acFrequency","powerFactor","indicator_mode","power_outage_memory","identify","resetTotalEnergy","meteringOnlyMode","ts011fPlug1Countdown","bacchusPumpDuration","nousA11zCountdown","hg06620Countdown","nousA6zCountdown","thirdPlugGen3LedBrightness","ledBrightness","thirdPlugGen3CountdownOff","thirdPlugGen3CountdownOn","thirdPlugGen3PowerRiseThreshold","thirdPlugGen3PowerDropThreshold","thirdPlugGen3Frequency","thirdPlugGen3PowerFactor","thirdDualCountdownOffOne","thirdDualCountdownOffTwo","thirdDualCountdownOnOne","thirdDualCountdownOnTwo","thirdDualFrequencyOne","thirdDualFrequencyTwo","thirdDualLedBrightness","thirdDualPowerFactorOne","thirdDualPowerFactorTwo","aqh2OutdoorEnergy","energy","lumi_energy","aqh2OutdoorOutageCount","outageCount","outage_count","aqh2OutdoorOverload","aqh2UkEnergy","aqh2UkOutageCount","aqh2UkOverload","ts011fPlug1PowerOutageMemory","ts011fPlug1IndicatorMode","ts011fPlug1ChildLock","ts011fPlug1SwitchTypeButton","bacchusBeeperOnLeak","bacchusTankFull","normal","full","nousA11zPowerBehavior","nousA11zIndicatorMode","nousA11zChildLock","nousA11zSwitchType","nousA11zIdentify","child_lock","nousA6zPowerMemory","nousA6zIndicator","nousA6zChildLock","nousA6zButtonType","thirdPlugGen3PowerOnBehavior","thirdPlugGen3EnergyReset","thirdPlugGen3MeteringOnlyMode","thirdPlugGen3OverloadProtection","thirdDualEnergyResetOne","thirdDualEnergyResetTwo","thirdDualMeteringOnlyOne","thirdDualMeteringOnlyTwo","thirdDualPowerOnOne","thirdDualPowerOnTwo","aqh2OutdoorChargingProtection","aqh2OutdoorChildLock","aqh2OutdoorFlipIndicator","flipIndicator","flip_indicator","aqh2OutdoorLedIndicator","ledIndicator","led_indicator","aqh2OutdoorPowerBehavior","powerBehavior","power_behavior","aqh2UkChildLockOne","aqh2UkChildLockTwo","aqh2UkFlipIndicator","aqh2UkLedIndicator","aqh2UkMultiClickOne","aqh2UkMultiClickTwo","aqh2UkPowerBehavior","mplChildLock","mplPowerOnBehavior","eyzeeGpoChildLock","eyzeeGpoIndicatorMode","eyzeeGpoPowerMemory","innrOsp240PowerOnBehavior","lastPowerResponseTime"}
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
a.numeric=z({{31,31,"powerPollIntervalV2","powerPollInterval","powerPollIntervalRange",nil,nil,31,"Power poll interval",{5,3600,5,3,nil,1},5,3600,3},{42,nil,42,22,nil,nil,nil,"ts011f_plug1_countdown","Ts011f Plug1Countdown",{0,43200,1,3,nil,2},nil,nil,3},{43,nil,43,"pumpDuration",nil,nil,nil,"bacchus_pump_duration","Bacchus Pump Duration",{0,600,1,3,nil,3},nil,nil,3},{44,nil,44,22,nil,nil,nil,"nous_a11z_countdown","Nous A11z Countdown",{0,43200,1,3,nil,4},nil,nil,3},{32,nil,32,32,nil,nil,nil,"countdown_timer","Countdown Timer Zcl Twelve Hours",{0,43200,1,3,nil,5},nil,nil,3},{45,nil,45,22,nil,nil,nil,"hg06620_countdown","Hg06620Countdown",{nil,nil,nil,3,nil,6},nil,nil,3},{46,nil,46,22,nil,nil,nil,"nous_a6z_countdown","Nous A6z Countdown",{0,43200,1,3,nil,7},nil,nil,3},{47,nil,47,48,nil,nil,nil,"third_reality_gen3_led_brightness","Third Plug Gen3Led Brightness",{0,100,1,7,nil,8},nil,nil,7},{49,nil,49,33,nil,nil,nil,"third_reality_gen3_countdown_to_turn_off","Third Plug Gen3Countdown Off",{0,65535,1,3,nil,9},nil,nil,3},{50,nil,50,34,nil,nil,nil,"third_reality_gen3_countdown_to_turn_on","Third Plug Gen3Countdown On",{0,65535,1,3,nil,10},nil,nil,3},{51,nil,51,"powerRiseThreshold",nil,nil,nil,"third_reality_gen3_power_rise_threshold","Third Plug Gen3Power Rise Threshold",{1,3200,1,9,nil,11},nil,nil,9},{52,nil,52,"powerDropThreshold",nil,nil,nil,"third_reality_gen3_power_drop_threshold","Third Plug Gen3Power Drop Threshold",{1,3200,1,9,nil,12},nil,nil,9},{53,nil,53,35,nil,0,0,"third_reality_gen3_ac_frequency","Third Plug Gen3Frequency",{nil,nil,nil,14,nil,13},nil,nil,14},{54,nil,54,36,nil,0,0,"third_reality_gen3_power_factor","Third Plug Gen3Power Factor",{nil,nil,nil,7,nil,14},nil,nil,7},{55,nil,55,33,nil,nil,nil,"third_dual_countdown_off_one","Third Dual Countdown Off One",{0,65535,1,3,nil,15},nil,nil,3},{56,nil,56,33,nil,nil,nil,"third_dual_countdown_off_two","Third Dual Countdown Off Two",{0,65535,1,3,nil,16},nil,nil,3},{57,nil,57,34,nil,nil,nil,"third_dual_countdown_on_one","Third Dual Countdown On One",{0,65535,1,3,nil,17},nil,nil,3},{58,nil,58,34,nil,nil,nil,"third_dual_countdown_on_two","Third Dual Countdown On Two",{0,65535,1,3,nil,18},nil,nil,3},{59,nil,59,35,nil,0,0,"third_dual_frequency_one","Third Dual Frequency One",{nil,nil,nil,14,nil,19},nil,nil,14},{60,nil,60,35,nil,0,0,"third_dual_frequency_two","Third Dual Frequency Two",{nil,nil,nil,14,nil,20},nil,nil,14},{61,nil,61,48,nil,nil,nil,"third_dual_led_brightness","Third Dual Led Brightness",{0,100,1,7,nil,21},nil,nil,7},{62,nil,62,36,nil,0,0,"third_dual_power_factor_one","Third Dual Power Factor One",{nil,nil,nil,7,nil,22},nil,nil,7},{63,nil,63,36,nil,0,0,"third_dual_power_factor_two","Third Dual Power Factor Two",{nil,nil,nil,7,nil,23},nil,nil,7},{64,nil,64,65,nil,0,0,66,"Aqh2Outdoor Energy",{nil,nil,nil,23,nil,24},nil,nil,23},{67,nil,67,68,nil,0,0,69,"Aqh2Outdoor Outage Count",{nil,nil,nil,nil,nil,25}},{70,nil,70,24,nil,nil,nil,24,"Aqh2Outdoor Overload",{100,3840,nil,9,nil,26},nil,nil,9},{71,nil,71,65,nil,0,0,66,"Aqh2Uk Energy",{nil,nil,nil,23,nil,27},nil,nil,23},{72,nil,72,68,nil,0,0,69,"Aqh2Uk Outage Count",{nil,nil,nil,nil,nil,28}},{73,nil,73,24,nil,nil,nil,24,"Aqh2Uk Overload",{100,3250,nil,9,nil,29},nil,nil,9}},G)a.enum=z({{37,37,21,21,"supportedIndicatorModes",nil,nil,37,"Indicator mode",{1,25,26,2},{1,25,26,2},30,31,30},{38,38,27,27,"supportedPowerOutageMemories",nil,nil,38,"Power outage memory",{1,2,10},{1,2,10},32,33,32},{74,nil,74,27,nil,nil,nil,"ts011f_plug1_power_outage_memory","Ts011f Plug1Power Outage Memory",{1,2,10},{1,2,10},34,35,34},{75,nil,75,21,nil,nil,nil,"ts011f_plug1_indicator_mode","Ts011f Plug1Indicator Mode",{1,15,16,2},{1,15,16,2},36,37,36},{76,nil,76,11,nil,nil,nil,"ts011f_plug1_child_lock","Ts011f Plug1Child Lock",{1,2},{1,2},38,39,38},{77,nil,77,"switchTypeButton",nil,nil,nil,"ts011f_plug1_switch_type_button","Ts011f Plug1Switch Type Button",{17,18},{17,18},40,41,40},{78,nil,78,"beeperOnLeak",nil,nil,nil,"bacchus_beeper_on_leak","Bacchus Beeper On Leak",{1,2},{1,2},42,43,42},{79,nil,79,"tankFull",nil,0,0,"bacchus_tank_full","Bacchus Tank Full",{80,81},{80,81},44,45,44},{82,nil,82,19,nil,nil,nil,"nous_a11z_power_on_behavior","Nous A11z Power Behavior",{1,2,4},{1,2,4},46,47,46},{83,nil,83,21,nil,nil,nil,"nous_a11z_indicator_mode","Nous A11z Indicator Mode",{1,15,16,2},{1,15,16,2},48,49,48},{84,nil,84,11,nil,nil,nil,"nous_a11z_child_lock","Nous A11z Child Lock",{1,2},{1,2},50,51,50},{85,nil,85,"switchType",nil,nil,nil,"nous_a11z_switch_type","Nous A11z Switch Type",{17,18},{17,18},52,53,52},{86,nil,86,39,nil,nil,nil,"nous_a11z_identify","Nous A11z Identify",{39},{39},54,55,54},{11,nil,11,11,nil,nil,nil,87,"Child Lock",{1,2},{1,2},56,57,56},{88,nil,88,"powerMemory",nil,nil,nil,"nous_a6z_power_memory","Nous A6z Power Memory",{1,2,10},{1,2,10},58,59,58},{89,nil,89,"indicator",nil,nil,nil,"nous_a6z_indicator","Nous A6z Indicator",{1,15,16,2},{1,15,16,2},60,61,60},{90,nil,90,11,nil,nil,nil,"nous_a6z_child_lock","Nous A6z Child Lock",{1,2},{1,2},62,63,62},{91,nil,91,"buttonType",nil,nil,nil,"nous_a6z_button_type","Nous A6z Button Type",{17,18},{17,18},64,65,64},{92,nil,92,19,nil,nil,nil,"third_reality_gen3_power_on_behavior","Third Plug Gen3Power On Behavior",{1,2,8,4},{1,2,8,4},66,67,66},{93,nil,93,40,nil,nil,nil,"third_reality_gen3_reset_total_energy","Third Plug Gen3Energy Reset",{20},{20},68,69,68},{94,nil,94,41,nil,nil,nil,"third_reality_gen3_metering_only_mode","Third Plug Gen3Metering Only Mode",{1,2},{1,2},70,71,70},{95,nil,95,"overloadProtection",nil,nil,nil,"third_reality_gen3_overload_protection","Third Plug Gen3Overload Protection",{1,2},{1,2},72,73,72},{96,nil,96,40,nil,nil,nil,"third_dual_energy_reset_one","Third Dual Energy Reset One",{20},{20},74,75,74},{97,nil,97,40,nil,nil,nil,"third_dual_energy_reset_two","Third Dual Energy Reset Two",{20},{20},76,77,76},{98,nil,98,41,nil,nil,nil,"third_dual_metering_only_one","Third Dual Metering Only One",{1,2},{1,2},78,79,78},{99,nil,99,41,nil,nil,nil,"third_dual_metering_only_two","Third Dual Metering Only Two",{1,2},{1,2},80,81,80},{100,nil,100,19,nil,nil,nil,"third_dual_power_on_one","Third Dual Power On One",{1,2,8,4},{1,2,8,4},82,83,82},{101,nil,101,19,nil,nil,nil,"third_dual_power_on_two","Third Dual Power On Two",{1,2,8,4},{1,2,8,4},84,85,84},{102,nil,102,"chargingProtection",nil,nil,nil,"charging_protection","Aqh2Outdoor Charging Protection",{5,6},{5,6},86,87,86},{103,nil,103,11,nil,nil,nil,87,"Aqh2Outdoor Child Lock",{12,13},{12,13},88,89,88},{104,nil,104,105,nil,nil,nil,106,"Aqh2Outdoor Flip Indicator",{5,6},{5,6},90,91,90},{107,nil,107,108,nil,nil,nil,109,"Aqh2Outdoor Led Indicator",{5,6},{5,6},92,93,92},{110,nil,110,111,nil,nil,nil,112,"Aqh2Outdoor Power Behavior",{2,4,1,28},{2,4,1,28},94,95,94},{113,nil,113,"childLockOne",nil,nil,nil,"child_lock_one","Aqh2Uk Child Lock One",{12,13},{12,13},96,97,96},{114,nil,114,"childLockTwo",nil,nil,nil,"child_lock_two","Aqh2Uk Child Lock Two",{12,13},{12,13},98,99,98},{115,nil,115,105,nil,nil,nil,106,"Aqh2Uk Flip Indicator",{5,6},{5,6},100,101,100},{116,nil,116,108,nil,nil,nil,109,"Aqh2Uk Led Indicator",{5,6},{5,6},102,103,102},{117,nil,117,"multiClickOne",nil,nil,nil,"multi_click_one","Aqh2Uk Multi Click One",{29,30},{29,30},104,105,104},{118,nil,118,"multiClickTwo",nil,nil,nil,"multi_click_two","Aqh2Uk Multi Click Two",{29,30},{29,30},106,107,106},{119,nil,119,111,nil,nil,nil,112,"Aqh2Uk Power Behavior",{2,4,1,28},{2,4,1,28},108,109,108},{120,nil,120,"childSafetyLock",nil,nil,nil,"mpl_child_safety_lock","Mpl Child Lock",{5,6},{5,6},110,111,110},{121,nil,121,19,nil,nil,nil,"mpl_power_on_behavior","Mpl Power On Behavior",{1,2,8,4},{1,2,8,4},112,113,112},{122,nil,122,11,nil,nil,nil,"eyzee_gpo_lock","Eyzee Gpo Child Lock",{12,13},{12,13},114,115,114},{123,nil,123,21,nil,nil,nil,"eyzee_gpo_indicator","Eyzee Gpo Indicator Mode",{1,25,26,2},{1,25,26,2},116,117,116},{124,nil,124,27,nil,nil,nil,"eyzee_gpo_memory","Eyzee Gpo Power Memory",{1,2,10},{1,2,10},118,119,118},{125,nil,125,19,nil,nil,nil,"innr_osp240_power_on_behavior","Innr Osp240Power On Behavior",{1,2,8,4},{1,2,8,4},120,121,120}},K)a.text=z({{"last_power_response_time",126,126,0,0,nil,"Last power response time",64}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
