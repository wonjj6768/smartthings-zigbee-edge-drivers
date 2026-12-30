local a,H={},{"normal","reversed","opening","closing","motorDirection","ON","OFF","stopped","s","set_up","set_down","%","stop","delete_up","delete_down","charging","calibration","motorState","ms","fully_open","fully_close","none","START","END","FORWARD","BACKWARD","coverLimit","delete_both","start","on","off","favoritePosition","adcbziTotalTime","totalTime","adcbziOpenThreshold","adcbziCloseThreshold","adcbziCurtainStatus","adcbziTotalDistance","adcbziFactoryTest","tsCoverTwoFavoritePosition","znUscCalibrationTime","calibrationTime","cover14A0TotalTime","cover14A0FavoritePosition","zn2sCalibrationTime","moesSfTravelTimeV2","travelTime","sy6872860Favorite","sy6872860TravelTime","gm25TeqMotorDirection","adcbziWorkState","standby","adcbziSituationSet","situationSet","adcbziFault","adcbziChargingStatus","uncharged","charged","adcbziCalibration","calibrate","calibrate_reverse","blTyzMotorDirection","blTyzAutoPower","zsSrCalibration","zsSrMotorSteering","motorSteering","zcLpCharging","not_charging","zcLpAutomaticMode","zcLpSlowMode","slowMode","zcLpButtonPosition","DOWN","fwjzMotorDirection","fwjzCoverLimit","tsCoverTwoMotorState","tsCoverTwoSlowMode","tsCoverTwoMotorDirection","tsCoverTwoCoverType","roman_pole","roller_blind","canopy_curtain","roman_blind","honeycomb_curtain","tsCoverTwoCoverLimit","tsCoverTwoClickControl","down","xSevenCalibration","finish","znUscMotorSteering","zmpOneMotorState","zmpOneMotorDirection","ercSixDirection","forward","back","ercSixRecordRf","record","ercSixClearRf","clear","moesSfCalibration","moesSfBacklight","backlight","moesSfDirection","limitedCoverMotorDirection","cover5PxCalibration","cover5PxBacklight","cover5PxMotorDirection","cover5PxChildLock","cover14A0MotorDirection","cover14A0MotorState","cover14A0SituationSet","fwjz16ebMotorDirection","fwjz16ebCoverLimit","zn2sMotorDirection","sy6872860Direction","sy6872860InvertCover","sy6872860MotorState","lm35eMotorState","lm35eMotorDirection","lm35eCoverLimit","lastPowerResponseTime","adcbziCustomWeekProgOne","adcbziCustomWeekProgTwo","adcbziCustomWeekProgThree","adcbziCustomWeekProgFour"}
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
a.numeric=z({{33,nil,33,34,nil,0,0,"adcbzi_total_time","Adcbzi Total Time",{nil,nil,nil,9,nil,1},nil,nil,9},{35,nil,35,"openThreshold",nil,nil,nil,"adcbzi_open_threshold","Adcbzi Open Threshold",{0,100,1,nil,nil,2}},{36,nil,36,"closeThreshold",nil,nil,nil,"adcbzi_close_threshold","Adcbzi Close Threshold",{0,100,1,nil,nil,3}},{37,nil,37,"curtainStatus",nil,nil,nil,"adcbzi_curtain_status","Adcbzi Curtain Status",{0,255,1,nil,nil,4}},{38,nil,38,"totalDistance",nil,0,0,"adcbzi_total_distance","Adcbzi Total Distance",{nil,nil,nil,"m",nil,5},nil,nil,"m"},{39,nil,39,"factoryTest",nil,0,0,"adcbzi_factory_test","Adcbzi Factory Test",{0,100,1,nil,nil,6}},{40,nil,40,32,nil,nil,nil,"ts_cover_two_favorite_position","Ts Cover Two Favorite Position",{0,100,1,12,nil,7},nil,nil,12},{41,nil,41,42,nil,nil,nil,"zn_usc_calibration_time","Zn Usc Calibration Time",{0,500,1,9,nil,8},nil,nil,9},{43,nil,43,34,nil,0,0,"cover14_a0_total_time","Cover14A0Total Time",{nil,nil,nil,19,nil,9},nil,nil,19},{44,nil,44,32,nil,nil,nil,"cover14_a0_favorite_position","Cover14A0Favorite Position",{0,100,1,12,nil,10},nil,nil,12},{45,nil,45,42,nil,nil,nil,"zn2s_calibration_time","Zn2s Calibration Time",{0,500,1,9,nil,11},nil,nil,9},{46,nil,46,47,nil,nil,nil,"moes_sf_travel_time","Moes Sf Travel Time V2",{nil,nil,nil,9,nil,12},nil,nil,9},{48,nil,48,32,nil,nil,nil,"sy_favorite_position","Sy6872860Favorite",{0,100,1,12,nil,13},nil,nil,12},{49,nil,49,47,nil,0,0,"sy_travel_time","Sy6872860Travel Time",{nil,nil,nil,19,nil,14},nil,nil,19}},G)a.enum=z({{50,nil,50,"gmTwoFiveTeqMotorDirection",nil,nil,nil,"motor_direction","Gm25Teq Motor Direction",{1,2},{1,2},15,16,15},{51,nil,51,"workState",nil,0,0,"adcbzi_work_state","Adcbzi Work State",{52,3,4},{52,3,4},17,18,17},{53,nil,53,54,nil,nil,nil,"adcbzi_situation_set","Adcbzi Situation Set",{20,21},{20,21},19,20,19},{55,nil,55,"fault",nil,0,0,"adcbzi_fault","Adcbzi Fault",{22},{22},21,22,21},{56,nil,56,"chargingStatus",nil,0,0,"adcbzi_charging_status","Adcbzi Charging Status",{22,57,16,58},{22,57,16,58},23,24,23},{59,nil,59,17,nil,nil,nil,"adcbzi_calibration","Adcbzi Calibration",{13,60,61},{13,60,61},25,26,25},{62,nil,62,5,nil,nil,nil,"bl_tyz_motor_direction","Bl Tyz Motor Direction",{1,2},{1,2},27,28,27},{63,nil,63,"autoPower",nil,nil,nil,"bl_tyz_auto_power","Bl Tyz Auto Power",{6,7},{6,7},29,30,29},{64,nil,64,17,nil,nil,nil,"zs_sr_calibration","Zs Sr Calibration",{23,24},{23,24},31,32,31},{65,nil,65,66,nil,nil,nil,"zs_sr_motor_steering","Zs Sr Motor Steering",{25,26},{25,26},33,34,33},{67,nil,67,16,nil,0,0,"zc_lp_charging","Zc Lp Charging",{16,68},{16,68},35,36,35},{69,nil,69,"automaticMode",nil,nil,nil,"zc_lp_automatic_mode","Zc Lp Automatic Mode",{6,7},{6,7},37,38,37},{70,nil,70,71,nil,nil,nil,"zc_lp_slow_mode","Zc Lp Slow Mode",{6,7},{6,7},39,40,39},{72,nil,72,"buttonPosition",nil,nil,nil,"zc_lp_button_position","Zc Lp Button Position",{"UP",73},{"UP",73},41,42,41},{74,nil,74,5,nil,nil,nil,"fwjz_motor_direction","Fwjz Motor Direction",{1,2},{1,2},43,44,43},{75,nil,75,27,nil,nil,nil,"fwjz_cover_limit","Fwjz Cover Limit",{10,11,14,15,28},{10,11,14,15,28},45,46,45},{76,nil,76,18,nil,0,0,"ts_cover_two_motor_state","Ts Cover Two Motor State",{3,4,8},{3,4,8},47,48,47},{77,nil,77,71,nil,nil,nil,"ts_cover_two_slow_mode","Ts Cover Two Slow Mode",{6,7},{6,7},49,50,49},{78,nil,78,5,nil,nil,nil,"ts_cover_two_motor_direction","Ts Cover Two Motor Direction",{1,2},{1,2},51,52,51},{79,nil,79,"coverType",nil,nil,nil,"ts_cover_two_cover_type","Ts Cover Two Cover Type",{80,81,82,83,84},{80,81,82,83,84},53,54,53},{85,nil,85,27,nil,nil,nil,"ts_cover_two_cover_limit","Ts Cover Two Cover Limit",{10,11,14,15,28},{10,11,14,15,28},55,56,55},{86,nil,86,"clickControl",nil,nil,nil,"ts_cover_two_click_control","Ts Cover Two Click Control",{"up",87},{"up",87},57,58,57},{88,nil,88,17,nil,nil,nil,"x_seven_calibration","X Seven Calibration",{29,89},{29,89},59,60,59},{90,nil,90,66,nil,nil,nil,"zn_usc_motor_steering","Zn Usc Motor Steering",{25,26},{25,26},61,62,61},{91,nil,91,18,nil,0,0,"zmp_one_motor_state","Zmp One Motor State",{3,4,8},{3,4,8},63,64,63},{92,nil,92,5,nil,nil,nil,"zmp_one_motor_direction","Zmp One Motor Direction",{1,2},{1,2},65,66,65},{93,nil,93,"direction",nil,nil,nil,"erc_six_direction","Erc Six Direction",{94,95},{94,95},67,68,67},{96,nil,96,"recordRf",nil,nil,nil,"erc_six_record_rf","Erc Six Record Rf",{97,13},{97,13},69,70,69},{98,nil,98,"clearRf",nil,nil,nil,"erc_six_clear_rf","Erc Six Clear Rf",{99,13},{99,13},71,72,71},{100,nil,100,17,nil,nil,nil,"moes_sf_calibration","Moes Sf Calibration",{29,"end"},{29,"end"},73,74,73},{101,nil,101,102,nil,nil,nil,"moes_sf_backlight","Moes Sf Backlight",{30,31},{30,31},75,76,75},{103,nil,103,5,nil,nil,nil,"moes_sf_direction","Moes Sf Direction",{1,2},{1,2},77,78,77},{104,nil,104,5,nil,nil,nil,"limited_cover_motor_direction","Limited Cover Motor Direction",{1,2},{1,2},79,80,79},{105,nil,105,17,nil,nil,nil,"cover5_px_calibration","Cover5Px Calibration",{23,24},{23,24},81,82,81},{106,nil,106,102,nil,nil,nil,"cover5_px_backlight","Cover5Px Backlight",{6,7},{6,7},83,84,83},{107,nil,107,5,nil,nil,nil,"cover5_px_motor_direction","Cover5Px Motor Direction",{1,2},{1,2},85,86,85},{108,nil,108,"childLock",nil,nil,nil,"cover5_px_child_lock","Cover5Px Child Lock",{6,7},{6,7},87,88,87},{109,nil,109,5,nil,nil,nil,"cover14_a0_motor_direction","Cover14A0Motor Direction",{1,2},{1,2},89,90,89},{110,nil,110,18,nil,0,0,"cover14_a0_motor_state","Cover14A0Motor State",{3,4,8},{3,4,8},91,92,91},{111,nil,111,54,nil,nil,nil,"cover14_a0_situation_set","Cover14A0Situation Set",{21,20},{21,20},93,94,93},{112,nil,112,5,nil,nil,nil,"fwjz_16eb_motor_direction","Fwjz16eb Motor Direction",{1,2},{1,2},95,96,95},{113,nil,113,27,nil,nil,nil,"fwjz_16eb_cover_limit","Fwjz16eb Cover Limit",{10,11,14,15},{10,11,14,15},97,98,97},{114,nil,114,5,nil,nil,nil,"zn2s_motor_direction","Zn2s Motor Direction",{1,2},{1,2},99,100,99},{115,nil,115,5,nil,nil,nil,"sy_motor_direction","Sy6872860Direction",{1,2},{1,2},101,102,101},{116,nil,116,"invertCover",nil,nil,nil,"sy_invert_cover","Sy6872860Invert Cover",{31,30},{31,30},103,104,103},{117,nil,117,18,nil,0,0,"sy_motor_state","Sy6872860Motor State",{3,4,8},{3,4,8},105,106,105},{118,nil,118,18,nil,0,0,"lm35e_motor_state","Lm35e Motor State",{3,4,8},{3,4,8},107,108,107},{119,nil,119,5,nil,nil,nil,"lm35e_motor_direction","Lm35e Motor Direction",{1,2},{1,2},109,110,109},{120,nil,120,27,nil,nil,nil,"lm35e_cover_limit","Lm35e Cover Limit",{10,11},{10,11},111,112,111}},K)a.text=z({{"last_power_response_time",121,121,0,0,nil,"Last power response time",64},{122,122,"customWeekProgOne",nil,nil,"adcbzi_custom_week_prog_one","Adcbzi Custom Week Prog One",512},{123,123,"customWeekProgTwo",nil,nil,"adcbzi_custom_week_prog_two","Adcbzi Custom Week Prog Two",512},{124,124,"customWeekProgThree",nil,nil,"adcbzi_custom_week_prog_three","Adcbzi Custom Week Prog Three",512},{125,125,"customWeekProgFour",nil,nil,"adcbzi_custom_week_prog_four","Adcbzi Custom Week Prog Four",512}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
