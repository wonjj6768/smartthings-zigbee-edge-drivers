local a,H={},{"action","off","on","C","s","min","F","%","previous","heating","cooling","countdown","power_on_behavior","indicator_mode","powerOnBehavior","delay","temperatureRange","temperature_range","temperatureCalibration","temperature_calibration","indicatorMode","mode","rjvxCountdown","rjvxTempCSetpoint","rjvxTempFSetpoint","rjvxTemperatureF","rjvxTemperatureRange","rjvxTempCalibration","rjvxCoolingDelay","apiuCountdown","mgzgCountdown1","countdownOne","usb4gCountdownUsba","usb4gCountdownUsbc","usb4gCountdownPlugOne","usb4gCountdownPlugTwo","scimagicTempCalibration","usb4gProducedEnergyStatus","sciThTarget","temperatureTarget","temperature_target","sciThRange","sciThDelayTime","delayTime","delay_time","sciThHumidityTarget","sciThHumidityRange","sciThHumidityCalibration","sciTempCalibration","sciTempTarget","sciTempRange","sciTempDelayTime","off/on","on/off","rjvxAutowork","autowork","rjvxWorkMode","workMode","rjvxTemperatureUnit","celsius","fahrenheit","rjvxCoolingDelaySwitch","usb4gRelayStatus","usb4gBacklight","usb4gChildLock","mgzgPowerOnBehavior","mgzgBacklightMode","scimagicMode","dehumidify","scimagicAutoWork","autoWork","auto_work","scimagicDelay","sciTempAuto","sciTempMode","sciTempDelay","ts6gPowerOnBehavior","memory","ts6gIndicatorMode","none","relay","t3eMuaDp104Action","smart_curtain_open","t3eMuaDp105Action","smart_curtain_stop","t3eMuaDp106Action","smart_curtain_close","t3eMuaDp107Action","roller_shutter_down","t3eMuaDp108Action","roller_shutter_stop","t3eMuaDp109Action","roller_shutter_up","t3eMuaDp10Action","scene_6","t3eMuaDp110Action","blinds_open","t3eMuaDp111Action","blinds_stop","t3eMuaDp112Action","blinds_close","t3eMuaDp115Action","screen_down","t3eMuaDp116Action","screen_stop","t3eMuaDp117Action","screen_up","t3eMuaDp118Action","gauze_curtain_open","t3eMuaDp119Action","gauze_curtain_stop","t3eMuaDp120Action","gauze_curtain_close","t3eMuaDp121Action","smart_window_open","t3eMuaDp122Action","smart_window_stop","t3eMuaDp123Action","smart_window_close","t3eMuaDp124Action","air_conditioner_on","t3eMuaDp125Action","air_conditioner_off","t3eMuaDp126Action","air_conditioner_cooling","t3eMuaDp127Action","air_conditioner_heating","t3eMuaDp130Action","scene_switch_1_1_on","scene_switch_1_1_off","t3eMuaDp131Action","scene_switch_1_2_on","scene_switch_1_2_off","t3eMuaDp132Action","scene_switch_1_3_on","scene_switch_1_3_off","t3eMuaDp133Action","scene_switch_1_4_on","scene_switch_1_4_off","t3eMuaDp134Action","scene_switch_2_1_on","scene_switch_2_1_off","t3eMuaDp135Action","scene_switch_2_2_on","scene_switch_2_2_off","t3eMuaDp136Action","scene_switch_2_3_on","scene_switch_2_3_off","t3eMuaDp137Action","scene_switch_2_4_on","scene_switch_2_4_off","t3eMuaDp138Action","scene_switch_3_1_on","scene_switch_3_1_off","t3eMuaDp139Action","scene_switch_3_2_on","scene_switch_3_2_off","t3eMuaDp140Action","scene_switch_3_3_on","scene_switch_3_3_off","t3eMuaDp141Action","scene_switch_3_4_on","scene_switch_3_4_off","t3eMuaDp5Action","scene_1","t3eMuaDp6Action","scene_2","t3eMuaDp7Action","scene_3","t3eMuaDp8Action","scene_4","t3eMuaDp9Action","scene_5","lastPowerResponseTime"}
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
a.numeric=z({{23,nil,23,12,nil,nil,nil,12,"Rjvx Countdown",{0,86400,1,5,nil,1},nil,nil,5},{24,nil,24,"temperatureCelsiusSetpoint",nil,nil,nil,"temperature_c_setpoint","Rjvx Temp CSetpoint",{-20,102,0.5,4,nil,2},nil,nil,4},{25,nil,25,"temperatureFahrenheitSetpoint",nil,nil,nil,"temperature_f_setpoint","Rjvx Temp FSetpoint",{-4,221,0.5,7,nil,3},nil,nil,7},{26,nil,26,"temperatureFahrenheit",nil,0,0,"temperature_fahrenheit","Rjvx Temperature F",{-4,221,0.1,7,nil,4},nil,nil,7},{27,nil,27,17,nil,nil,nil,18,"Rjvx Temperature Range",{1,9,0.5,4,nil,5},nil,nil,4},{28,nil,28,19,nil,nil,nil,20,"Rjvx Temp Calibration",{-9,9,1,7,nil,6},nil,nil,7},{29,nil,29,"coolingDelay",nil,nil,nil,"cooling_delay","Rjvx Cooling Delay",{0,10,1,6,nil,7},nil,nil,6},{30,nil,30,12,nil,nil,nil,12,"Apiu Countdown",{0,120,1,6,nil,8},nil,nil,6},{31,nil,31,32,nil,nil,nil,12,"Mgzg Countdown1",{0,86400,1,5,nil,9},nil,nil,5},{33,nil,33,32,nil,nil,nil,"countdown_usb_a","Usb4g Countdown Usba",{0,86400,1,5,nil,10},nil,nil,5},{34,nil,34,"countdownTwo",nil,nil,nil,"countdown_usb_c","Usb4g Countdown Usbc",{0,86400,1,5,nil,11},nil,nil,5},{35,nil,35,"countdownThree",nil,nil,nil,"countdown_plug_1","Usb4g Countdown Plug One",{0,86400,1,5,nil,12},nil,nil,5},{36,nil,36,"countdownFour",nil,nil,nil,"countdown_plug_2","Usb4g Countdown Plug Two",{0,86400,1,5,nil,13},nil,nil,5},{37,nil,37,19,nil,nil,nil,20,"Scimagic Temp Calibration",{-10,10,0.5,4,nil,14},nil,nil,4},{38,nil,38,"producedEnergy",nil,0,0,"produced_energy","Usb4g Produced Energy Status",{nil,nil,nil,"kWh",nil,15},nil,nil,"kWh"},{39,nil,39,40,nil,nil,nil,41,"Sci Th Target",{-100,100,0.5,4,nil,16},nil,nil,4},{42,nil,42,17,nil,nil,nil,18,"Sci Th Range",{1,10,0.1,4,nil,17},nil,nil,4},{43,nil,43,44,nil,nil,nil,45,"Sci Th Delay Time",{0,10,1,6,nil,18},nil,nil,6},{46,nil,46,"humidityTarget",nil,nil,nil,"humidity_target","Sci Th Humidity Target",{1,99,1,8,nil,19},nil,nil,8},{47,nil,47,"humidityRange",nil,nil,nil,"humidity_range","Sci Th Humidity Range",{1,10,1,8,nil,20},nil,nil,8},{48,nil,48,"humidityCalibration",nil,nil,nil,"humidity_calibration","Sci Th Humidity Calibration",{-9,9,1,8,nil,21},nil,nil,8},{49,nil,49,19,nil,nil,nil,20,"Sci Temp Calibration",{-10,10,0.5,4,nil,22},nil,nil,4},{50,nil,50,40,nil,nil,nil,41,"Sci Temp Target",{-100,100,0.5,4,nil,23},nil,nil,4},{51,nil,51,17,nil,nil,nil,18,"Sci Temp Range",{1,10,0.1,4,nil,24},nil,nil,4},{52,nil,52,44,nil,nil,nil,45,"Sci Temp Delay Time",{0,10,1,6,nil,25},nil,nil,6}},G)a.enum=z({{14,14,21,21,"supportedIndicatorModes",nil,nil,14,"Indicator mode",{2,53,54,3},{2,53,54,3},26,27,26},{13,13,15,15,"supportedPowerOnBehaviors",nil,nil,13,"Power on behavior",{2,3,9},{2,3,9},28,29,28},{55,nil,55,56,nil,nil,nil,56,"Rjvx Autowork",{2,3},{2,3},30,31,30},{57,nil,57,58,nil,nil,nil,"work_mode","Rjvx Work Mode",{10,11},{10,11},32,33,32},{59,nil,59,"temperatureUnit",nil,nil,nil,"temperature_unit","Rjvx Temperature Unit",{60,61},{60,61},34,35,34},{62,nil,62,"coolingDelaySwitch",nil,nil,nil,"cooling_delay_switch","Rjvx Cooling Delay Switch",{2,3},{2,3},36,37,36},{63,nil,63,"relayStatus",nil,nil,nil,"relay_status","Usb4g Relay Status",{2,3,9},{2,3,9},38,39,38},{64,nil,64,"backlightSwitch",nil,nil,nil,"switch_backlight","Usb4g Backlight",{2,3},{2,3},40,41,40},{65,nil,65,"childLock",nil,nil,nil,"child_lock","Usb4g Child Lock",{2,3},{2,3},42,43,42},{66,nil,66,15,nil,nil,nil,13,"Mgzg Power On Behavior",{2,3,9},{2,3,9},44,45,44},{67,nil,67,"backlightMode",nil,nil,nil,"backlight_mode","Mgzg Backlight Mode",{2,3},{2,3},46,47,46},{68,nil,68,22,nil,nil,nil,22,"Scimagic Mode",{10,69,11,"wet"},{10,69,11,"wet"},48,49,48},{70,nil,70,71,nil,nil,nil,72,"Scimagic Auto Work",{2,3},{2,3},50,51,50},{73,nil,73,16,nil,nil,nil,16,"Scimagic Delay",{2,3},{2,3},52,53,52},{74,nil,74,71,nil,nil,nil,72,"Sci Temp Auto",{3,2},{3,2},54,55,54},{75,nil,75,58,nil,nil,nil,22,"Sci Temp Mode",{10,11},{10,11},56,57,56},{76,nil,76,16,nil,nil,nil,16,"Sci Temp Delay",{3,2},{3,2},58,59,58},{77,nil,77,15,nil,nil,nil,13,"Ts6g Power On Behavior",{2,3,78},{2,3,78},60,61,60},{79,nil,79,21,nil,nil,nil,14,"Ts6g Indicator Mode",{80,81,"pos"},{80,81,"pos"},62,63,62},{82,nil,82,1,nil,0,0,"t3e_mua_dp104_action","T3e Mua Dp104Action",{83},{83},64,65,64},{84,nil,84,1,nil,0,0,"t3e_mua_dp105_action","T3e Mua Dp105Action",{85},{85},66,67,66},{86,nil,86,1,nil,0,0,"t3e_mua_dp106_action","T3e Mua Dp106Action",{87},{87},68,69,68},{88,nil,88,1,nil,0,0,"t3e_mua_dp107_action","T3e Mua Dp107Action",{89},{89},70,71,70},{90,nil,90,1,nil,0,0,"t3e_mua_dp108_action","T3e Mua Dp108Action",{91},{91},72,73,72},{92,nil,92,1,nil,0,0,"t3e_mua_dp109_action","T3e Mua Dp109Action",{93},{93},74,75,74},{94,nil,94,1,nil,0,0,"t3e_mua_dp10_action","T3e Mua Dp10Action",{95},{95},76,77,76},{96,nil,96,1,nil,0,0,"t3e_mua_dp110_action","T3e Mua Dp110Action",{97},{97},78,79,78},{98,nil,98,1,nil,0,0,"t3e_mua_dp111_action","T3e Mua Dp111Action",{99},{99},80,81,80},{100,nil,100,1,nil,0,0,"t3e_mua_dp112_action","T3e Mua Dp112Action",{101},{101},82,83,82},{102,nil,102,1,nil,0,0,"t3e_mua_dp115_action","T3e Mua Dp115Action",{103},{103},84,85,84},{104,nil,104,1,nil,0,0,"t3e_mua_dp116_action","T3e Mua Dp116Action",{105},{105},86,87,86},{106,nil,106,1,nil,0,0,"t3e_mua_dp117_action","T3e Mua Dp117Action",{107},{107},88,89,88},{108,nil,108,1,nil,0,0,"t3e_mua_dp118_action","T3e Mua Dp118Action",{109},{109},90,91,90},{110,nil,110,1,nil,0,0,"t3e_mua_dp119_action","T3e Mua Dp119Action",{111},{111},92,93,92},{112,nil,112,1,nil,0,0,"t3e_mua_dp120_action","T3e Mua Dp120Action",{113},{113},94,95,94},{114,nil,114,1,nil,0,0,"t3e_mua_dp121_action","T3e Mua Dp121Action",{115},{115},96,97,96},{116,nil,116,1,nil,0,0,"t3e_mua_dp122_action","T3e Mua Dp122Action",{117},{117},98,99,98},{118,nil,118,1,nil,0,0,"t3e_mua_dp123_action","T3e Mua Dp123Action",{119},{119},100,101,100},{120,nil,120,1,nil,0,0,"t3e_mua_dp124_action","T3e Mua Dp124Action",{121},{121},102,103,102},{122,nil,122,1,nil,0,0,"t3e_mua_dp125_action","T3e Mua Dp125Action",{123},{123},104,105,104},{124,nil,124,1,nil,0,0,"t3e_mua_dp126_action","T3e Mua Dp126Action",{125},{125},106,107,106},{126,nil,126,1,nil,0,0,"t3e_mua_dp127_action","T3e Mua Dp127Action",{127},{127},108,109,108},{128,nil,128,1,nil,0,0,"t3e_mua_dp130_action","T3e Mua Dp130Action",{129,130},{129,130},110,111,110},{131,nil,131,1,nil,0,0,"t3e_mua_dp131_action","T3e Mua Dp131Action",{132,133},{132,133},112,113,112},{134,nil,134,1,nil,0,0,"t3e_mua_dp132_action","T3e Mua Dp132Action",{135,136},{135,136},114,115,114},{137,nil,137,1,nil,0,0,"t3e_mua_dp133_action","T3e Mua Dp133Action",{138,139},{138,139},116,117,116},{140,nil,140,1,nil,0,0,"t3e_mua_dp134_action","T3e Mua Dp134Action",{141,142},{141,142},118,119,118},{143,nil,143,1,nil,0,0,"t3e_mua_dp135_action","T3e Mua Dp135Action",{144,145},{144,145},120,121,120},{146,nil,146,1,nil,0,0,"t3e_mua_dp136_action","T3e Mua Dp136Action",{147,148},{147,148},122,123,122},{149,nil,149,1,nil,0,0,"t3e_mua_dp137_action","T3e Mua Dp137Action",{150,151},{150,151},124,125,124},{152,nil,152,1,nil,0,0,"t3e_mua_dp138_action","T3e Mua Dp138Action",{153,154},{153,154},126,127,126},{155,nil,155,1,nil,0,0,"t3e_mua_dp139_action","T3e Mua Dp139Action",{156,157},{156,157},128,129,128},{158,nil,158,1,nil,0,0,"t3e_mua_dp140_action","T3e Mua Dp140Action",{159,160},{159,160},130,131,130},{161,nil,161,1,nil,0,0,"t3e_mua_dp141_action","T3e Mua Dp141Action",{162,163},{162,163},132,133,132},{164,nil,164,1,nil,0,0,"t3e_mua_dp5_action","T3e Mua Dp5Action",{165},{165},134,135,134},{166,nil,166,1,nil,0,0,"t3e_mua_dp6_action","T3e Mua Dp6Action",{167},{167},136,137,136},{168,nil,168,1,nil,0,0,"t3e_mua_dp7_action","T3e Mua Dp7Action",{169},{169},138,139,138},{170,nil,170,1,nil,0,0,"t3e_mua_dp8_action","T3e Mua Dp8Action",{171},{171},140,141,140},{172,nil,172,1,nil,0,0,"t3e_mua_dp9_action","T3e Mua Dp9Action",{173},{173},142,143,142}},K)a.text=z({{"last_power_response_time",174,174,0,0,nil,"Last power response time",64}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
