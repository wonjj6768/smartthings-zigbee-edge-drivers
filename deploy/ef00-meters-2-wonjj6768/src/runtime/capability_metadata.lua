local a,H={},{"ON","OFF","kWh","s","V","var","VA","A","off","Hz","mA","reactivePower","apparentPower","powerFactor","on","previous","countdown","overCurrentThreshold","overVoltageThreshold","underVoltageThreshold","zm7lt3ForwardEnergy","zm7lt3ReverseEnergy","zm7lt3CombinedEnergy","zm7lt3ReactivePower","zm7lt3ApparentPower","zm7lt3AcFrequency","zm7lt3PowerFactor","zm7lt3Phase1ReactivePower","zm7lt3Phase1ApparentPower","zm7lt3Phase1PowerFactor","zm7lt3Phase2ReactivePower","zm7lt3Phase2ApparentPower","zm7lt3Phase2PowerFactor","zm7lt3Phase3ReactivePower","zm7lt3Phase3ApparentPower","zm7lt3Phase3PowerFactor","zm7lt3AlarmStatus","zwpm16DailyEnergy","zwpm16TwoDailyEnergyL1","zwpm16TwoDailyEnergyL2","moesZmSixAcFrequency","acFrequency","moesZmSixReverseEnergy","reverseEnergy","moesZmSixActiveEnergy","moesZmSixFault","moesZmSixCountdown","nousDFiveCountdown","nousDFiveInchingMinutes","nousDFiveInchingSeconds","nousDFiveProducedEnergy","nousDFiveLeakageCurrent","nousDFiveReclosingDelay","nousDFiveReclosingCount","nousDFiveEnergyBalance","nousDFiveEnergyBalanceAdd","nousDFiveLeakageThreshold","nousDFiveTemperatureThreshold","nousDFiveOverCurrentTime","nousDFiveOverCurrentThreshold","nousDFiveOverVoltageThreshold","nousDFiveUnderVoltageThreshold","nousDFiveLostFlowThreshold","nousDFiveLostFlowTime","qaQaszpReactivePowerThreshold","qaQaszpMaxEffectivePower","zot60Countdown","zot60Energy","zm7lt3OverCurrentThreshold","zm7lt3OverVoltageThreshold","zm7lt3UnderVoltageThreshold","moesZmSixClearEvent","moesZmSixOnlineState","offline","online","moesZmSixDeviceRestart","nousDFivePowerOnBehavior","nousDFiveInchingState","nousDFiveStatus","consumption","production","nousDFiveReclosing","nousDFivePrepayment","nousDFiveEnergyBalanceReset","RESET","idle","nousDFiveLeakageAlarm","nousDFiveTemperatureAlarm","nousDFiveOverCurrentAlarm","nousDFiveOverVoltageAlarm","nousDFiveUnderVoltageAlarm","nousDFiveLostFlowAlarm","qaQaszpStatusReport","qaQaszpSwitchStatus","zot60PowerBehavior","zot60BacklightMode","lastPowerResponseTime","nousDFiveFaults"}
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
a.numeric=z({{38,nil,38,"zwpmOneSixDailyEnergy",nil,0,0,"daily_energy","Zwpm16Daily Energy",{nil,nil,nil,3,nil,1},nil,nil,3},{39,nil,39,"zwpmOneSixTwoDailyEnergyLOne",nil,0,0,"daily_energy_l1","Zwpm16Two Daily Energy L1",{nil,nil,nil,3,nil,2},nil,nil,3},{40,nil,40,"zwpmOneSixTwoDailyEnergyLTwo",nil,0,0,"daily_energy_l2","Zwpm16Two Daily Energy L2",{nil,nil,nil,3,nil,3},nil,nil,3},{41,nil,41,42,nil,0,0,"moes_zm_six_ac_frequency","Moes Zm Six Ac Frequency",{nil,nil,nil,10,nil,4},nil,nil,10},{43,nil,43,44,nil,0,0,"moes_zm_six_reverse_energy","Moes Zm Six Reverse Energy",{nil,nil,nil,3,nil,5},nil,nil,3},{45,nil,45,"activeEnergy",nil,0,0,"moes_zm_six_active_energy","Moes Zm Six Active Energy",{nil,nil,nil,3,nil,6},nil,nil,3},{46,nil,46,"fault",nil,0,0,"moes_zm_six_fault","Moes Zm Six Fault",{nil,nil,nil,nil,nil,7}},{47,nil,47,17,nil,nil,nil,"moes_zm_six_countdown","Moes Zm Six Countdown",{0,2000,1,4,nil,8},nil,nil,4},{48,nil,48,17,nil,nil,nil,"nous_d_five_countdown","Nous DFive Countdown",{0,86400,1,4,nil,9},nil,nil,4},{49,nil,49,"inchingMinutes",nil,nil,nil,"nous_d_five_inching_minutes","Nous DFive Inching Minutes",{0,1440,1,"m",nil,10},nil,nil,"m"},{50,nil,50,"inchingSeconds",nil,nil,nil,"nous_d_five_inching_seconds","Nous DFive Inching Seconds",{0,59,1,4,nil,11},nil,nil,4},{51,nil,51,"producedEnergy",nil,0,0,"nous_d_five_produced_energy","Nous DFive Produced Energy",{nil,nil,nil,3,nil,12},nil,nil,3},{52,nil,52,"leakageCurrent",nil,0,0,"nous_d_five_leakage_current","Nous DFive Leakage Current",{nil,nil,nil,11,nil,13},nil,nil,11},{53,nil,53,"reclosingDelay",nil,nil,nil,"nous_d_five_reclosing_delay","Nous DFive Reclosing Delay",{1,99,1,4,nil,14},nil,nil,4},{54,nil,54,"reclosingCount",nil,nil,nil,"nous_d_five_reclosing_count","Nous DFive Reclosing Count",{0,30,1,nil,nil,15}},{55,nil,55,"energyBalance",nil,0,0,"nous_d_five_energy_balance","Nous DFive Energy Balance",{nil,nil,nil,3,nil,16},nil,nil,3},{56,nil,56,"energyBalanceAdd",nil,nil,nil,"nous_d_five_energy_balance_add","Nous DFive Energy Balance Add",{0,999999,0.01,3,nil,17},nil,nil,3},{57,nil,57,"leakageThreshold",nil,nil,nil,"nous_d_five_leakage_threshold","Nous DFive Leakage Threshold",{1,99,1,11,nil,18},nil,nil,11},{58,nil,58,"temperatureThreshold",nil,nil,nil,"nous_d_five_temperature_threshold","Nous DFive Temperature Threshold",{10,85,1,"°C",nil,19},nil,nil,"°C"},{59,nil,59,"overCurrentTime",nil,nil,nil,"nous_d_five_over_current_time","Nous DFive Over Current Time",{0,999,1,4,nil,20},nil,nil,4},{60,nil,60,18,nil,nil,nil,"nous_d_five_over_current_threshold","Nous DFive Over Current Threshold",{1,80,0.1,8,nil,21},nil,nil,8},{61,nil,61,19,nil,nil,nil,"nous_d_five_over_voltage_threshold","Nous DFive Over Voltage Threshold",{120,300,1,5,nil,22},nil,nil,5},{62,nil,62,20,nil,nil,nil,"nous_d_five_under_voltage_threshold","Nous DFive Under Voltage Threshold",{80,210,1,5,nil,23},nil,nil,5},{63,nil,63,"lostFlowThreshold",nil,nil,nil,"nous_d_five_lost_flow_threshold","Nous DFive Lost Flow Threshold",{1,100,0.1,8,nil,24},nil,nil,8},{64,nil,64,"lostFlowTime",nil,nil,nil,"nous_d_five_lost_flow_time","Nous DFive Lost Flow Time",{0,999,1,4,nil,25},nil,nil,4},{65,nil,65,"reactivePowerThreshold",nil,nil,nil,"qa_qaszp_reactive_power_threshold","Qa Qaszp Reactive Power Threshold",{3,30,0.1,"W",nil,26},nil,nil,"W"},{66,nil,66,"maxEffectivePower",nil,nil,nil,"qa_qaszp_max_effective_power","Qa Qaszp Max Effective Power",{0,4800,1,"W",nil,27},nil,nil,"W"},{67,nil,67,17,nil,nil,nil,"zot60_countdown","Zot60Countdown",{0,43200,1,4,nil,28},nil,nil,4},{68,nil,68,"energy",nil,nil,nil,"zot60_energy","Zot60Energy",{0,100000,0.1,3,nil,29},nil,nil,3},{21,nil,21,"forwardEnergy",nil,0,0,21,"Zm7lt3Forward Energy",{-21474836.48,21474836.47,0.01,3,nil,30},nil,nil,3},{22,nil,22,44,nil,0,0,22,"Zm7lt3Reverse Energy",{-21474836.48,21474836.47,0.01,3,nil,31},nil,nil,3},{23,nil,23,"combinedEnergy",nil,0,0,23,"Zm7lt3Combined Energy",{-21474836.48,21474836.47,0.01,3,nil,32},nil,nil,3},{24,nil,24,12,nil,0,0,24,"Zm7lt3Reactive Power",{-2147483648,2147483647,1,6,nil,33},nil,nil,6},{25,nil,25,13,nil,0,0,25,"Zm7lt3Apparent Power",{-2147483648,2147483647,1,7,nil,34},nil,nil,7},{26,nil,26,42,nil,0,0,26,"Zm7lt3Ac Frequency",{-21474836.48,21474836.47,0.01,10,nil,35},nil,nil,10},{27,nil,27,14,nil,0,0,27,"Zm7lt3Power Factor",{-21474836.48,21474836.47,0.01,nil,nil,36}},{28,nil,28,12,nil,0,0,28,"Zm7lt3pHase1Reactive Power",{-16777215,16777215,1,6,nil,37},nil,nil,6},{29,nil,29,13,nil,0,0,29,"Zm7lt3pHase1Apparent Power",{0,16777215,1,7,nil,38},nil,nil,7},{30,nil,30,14,nil,0,0,30,"Zm7lt3pHase1Power Factor",{0,2.55,0.01,nil,nil,39}},{31,nil,31,12,nil,0,0,31,"Zm7lt3pHase2Reactive Power",{-16777215,16777215,1,6,nil,40},nil,nil,6},{32,nil,32,13,nil,0,0,32,"Zm7lt3pHase2Apparent Power",{0,16777215,1,7,nil,41},nil,nil,7},{33,nil,33,14,nil,0,0,33,"Zm7lt3pHase2Power Factor",{0,2.55,0.01,nil,nil,42}},{34,nil,34,12,nil,0,0,34,"Zm7lt3pHase3Reactive Power",{-16777215,16777215,1,6,nil,43},nil,nil,6},{35,nil,35,13,nil,0,0,35,"Zm7lt3pHase3Apparent Power",{0,16777215,1,7,nil,44},nil,nil,7},{36,nil,36,14,nil,0,0,36,"Zm7lt3pHase3Power Factor",{0,2.55,0.01,nil,nil,45}},{69,nil,69,18,nil,nil,nil,18,"Zm7lt3Over Current Threshold",{1,63,1,8,nil,46},0,65535,8},{70,nil,70,19,nil,nil,nil,19,"Zm7lt3Over Voltage Threshold",{230,300,1,5,nil,47},0,65535,5},{71,nil,71,20,nil,nil,nil,20,"Zm7lt3Under Voltage Threshold",{90,190,1,5,nil,48},0,65535,5}},G)a.enum=z({{72,nil,72,"clearEvent",nil,nil,nil,"moes_zm_six_clear_event","Moes Zm Six Clear Event",{1,2},{1,2},49,50,49},{73,nil,73,"onlineState",nil,0,0,"moes_zm_six_online_state","Moes Zm Six Online State",{74,75},{74,75},51,52,51},{76,nil,76,"deviceRestart",nil,nil,nil,"moes_zm_six_device_restart","Moes Zm Six Device Restart",{1,2},{1,2},53,54,53},{77,nil,77,"powerOnBehavior",nil,nil,nil,"nous_d_five_power_on_behavior","Nous DFive Power On Behavior",{9,15,16},{9,15,16},55,56,55},{78,nil,78,"inchingState",nil,nil,nil,"nous_d_five_inching_state","Nous DFive Inching State",{1,2},{1,2},57,58,57},{79,nil,79,"status",nil,0,0,"nous_d_five_status","Nous DFive Status",{9,80,81},{9,80,81},59,60,59},{82,nil,82,"reclosing",nil,nil,nil,"nous_d_five_reclosing","Nous DFive Reclosing",{1,2},{1,2},61,62,61},{83,nil,83,"prepayment",nil,nil,nil,"nous_d_five_prepayment","Nous DFive Prepayment",{1,2},{1,2},63,64,63},{84,nil,84,"energyBalanceReset",nil,nil,nil,"nous_d_five_energy_balance_reset","Nous DFive Energy Balance Reset",{85,86},{85,86},65,66,65},{87,nil,87,"leakageAlarm",nil,nil,nil,"nous_d_five_leakage_alarm","Nous DFive Leakage Alarm",{1,2},{1,2},67,68,67},{88,nil,88,"temperatureAlarm",nil,nil,nil,"nous_d_five_temperature_alarm","Nous DFive Temperature Alarm",{1,2},{1,2},69,70,69},{89,nil,89,"overCurrentAlarm",nil,nil,nil,"nous_d_five_over_current_alarm","Nous DFive Over Current Alarm",{1,2},{1,2},71,72,71},{90,nil,90,"overVoltageAlarm",nil,nil,nil,"nous_d_five_over_voltage_alarm","Nous DFive Over Voltage Alarm",{1,2},{1,2},73,74,73},{91,nil,91,"underVoltageAlarm",nil,nil,nil,"nous_d_five_under_voltage_alarm","Nous DFive Under Voltage Alarm",{1,2},{1,2},75,76,75},{92,nil,92,"lostFlowAlarm",nil,nil,nil,"nous_d_five_lost_flow_alarm","Nous DFive Lost Flow Alarm",{1,2},{1,2},77,78,77},{93,nil,93,"statusReport",nil,nil,nil,"qa_qaszp_status_report","Qa Qaszp Status Report",{1,2},{1,2},79,80,79},{94,nil,94,"switchStatus",nil,0,0,"qa_qaszp_switch_status","Qa Qaszp Switch Status",{1,2},{1,2},81,82,81},{95,nil,95,"powerBehavior",nil,nil,nil,"zot60_power_behavior","Zot60Power Behavior",{9,15,16},{9,15,16},83,84,83},{96,nil,96,"backlightMode",nil,nil,nil,"zot60_backlight_mode","Zot60Backlight Mode",{1,2},{1,2},85,86,85}},K)a.text=z({{"last_power_response_time",97,97,0,0,nil,"Last power response time",64},{98,98,"faults",0,0,"nous_d_five_faults","Nous DFive Faults",256},{37,37,"alarmStatus",0,0,37,"Zm7lt3Alarm Status",90}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
