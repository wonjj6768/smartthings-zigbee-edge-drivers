local a,b,aC,e,ag,af=require"protocol.tuya",require"capabilities.events.all",require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.ef00_presence",require"contracts.helpers.temperature_unit"local g=a.converter
local V,l=ag.isolated_definition_registry(e.definition_registry)
local function c(R,ac,aF)
return ag.register_presence_definition(l,R,ac,aF)
end
local k,d=ag.ts0601_fingerprints,ag.on_off_bool_converter

local O,y,q=d,g.lookup_from_to{ON=true,OFF=false},g.lookup_from_to{only_pir=0,pir_and_radar=1,only_radar=2}

local function A()
return{emit=b.humidity(),scale=1}
end
local m,U=af.handlers{field_name="zg204zv_temperature_unit",capability_id="concertmirror08464.zg204zvTemperatureUnit",capability_emitter=b.zg204zvTemperatureUnit()},{profile="safety-presence-zf24-move-illuminance",package_group="presence-general-2",datapoints={a.dp_presence(1,{emit=b.presence(),converter=g.true_false1(),read_only=true}),a.dp_numeric(2,{name="move_sensitivity",emit=b.zf24MoveSensitivity()}),a.dp_static_detection_distance(4,{name="detection_distance_max",emit=b.zf24DetectionDistanceMax()}),a.dp_target_distance(9,{name="distance",read_only=true,emit=b.zf24Distance()}),a.dp_numeric(101,{name="presence_timeout",emit=b.zf24PresenceTimeout()}),a.dp_illuminance(102,{emit=b.illuminance(),read_only=true}),a.dp_numeric(103,{name="presence_sensitivity",emit=b.zf24PresenceSensitivity()}),a.dp_binary(104,{name="state",emit=b.zf24Function(),converter=d}),a.dp_binary(105,{name="living_room",emit=b.zf24LivingRoom(),converter=d}),a.dp_binary(106,{name="bedroom",emit=b.zf24Bedroom(),converter=d}),a.dp_binary(107,{name="bathroom",emit=b.zf24Bathroom(),converter=d}),a.dp_binary(108,{name="sleep",emit=b.zf24Sleep(),converter=d}),a.dp_binary(109,{name="radar_switch",emit=b.zf24RadarSwitch(),converter=O})},query_on_configure=false}c(U,k{"_TZE284_pzm3wab5","_TZE284_twybxdzl","_TZE284_hgeqeyuv","_TZE28C1000000_hgeqeyuv","_TZE28C1000000_pzm3wab5","_TZE28C1000000_twybxdzl"})local T={profile="safety-presence-zd24-illuminance-battery",package_group="presence-general-2",datapoints={a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_numeric(4,{name="distance",read_only=true,emit=b.zd24Distance()}),a.dp_enum(11,{name="motion_state",read_only=true,emit=b.zd24MotionState(),converter=g.from_only(g.lookup_value{[0]="none",[1]="static",[2]="small",[3]="large"})}),a.dp_numeric(12,{name="fading_time",emit=b.zd24FadingTime()}),a.dp_numeric(15,{name="motion_detection_sensitivity",emit=b.zd24MotionSensitivity()}),a.dp_numeric(16,{name="static_detection_sensitivity",emit=b.zd24StaticSensitivity()}),a.dp_illuminance(20,{emit=b.illuminance()}),a.dp_battery(81,{emit=b.battery()}),a.dp_on_off(101,{name="init",emit=b.zd24Init(),converter=d}),a.dp_enum(102,{datatype=a.DP_TYPE_VALUE,name="motion_detection_mode",emit=b.zd24MotionDetectionMode(),converter=g.lookup_from_to{pir_and_radar=0,only_radar=1,pir_or_radar=2}})},query_on_configure=true}c(T,e.create_fingerprints("TS0601",{"_TZE284_bw4ayyeh","_TZE2841000000_bw4ayyeh"}))local u={profile="safety-presence-zym100l-fixed-illuminance",package_group="presence-general-2",a.dp_presence(1,{emit=b.presence()}),a.dp_numeric(2,{name="presence_sensitivity",emit=b.presenceSensitivityZym100l()}),a.dp_numeric(3,{name="minimum_range",scale=100,emit=b.minimumRangeZym100l()}),a.dp_numeric(4,{name="presence_detection_range",scale=100,emit=b.presenceDetectionRangeZym100l()}),a.dp_enum(6,{name="self_test",read_only=true,emit=b.zym100lSelfTest(),converter=g.from_only(g.lookup_value{[0]="checking",[1]="check_success",[2]="check_failure",[3]="others",[4]="comm_fault",[5]="radar_fault"})}),a.dp_numeric(9,{name="presence_target_distance",scale=100,emit=b.presenceTargetDistanceZym100l()}),a.dp_numeric(101,{name="detection_delay",scale=10,emit=b.detectionDelayZym100l()}),a.dp_numeric(102,{name="presence_fading_time",scale=10,emit=b.presenceFadingTimeZym100l()}),a.dp_illuminance(104,{emit=b.illuminance()})}c(u,k{"_TZE200_ikvncluo","_TZE200_lyetpprm","_TZE200_jva8ink8","_TZE204_xpq2rzhq","_TZE200_holel4dk","_TZE200_xpq2rzhq","_TZE200_wukb7rhc","_TZE204_xsm7l9xa","_TZE204_ztc6ggyl","_TZE200_ztc6ggyl","_TZE200_sgpeacqp","_TZE204_fwondbzy","_TZE284_fwondbzy","_TZE28C1000000_fwondbzy","_TZE284_xpq2rzhq"})c(u,{e.create_fingerprint("Tuya","ZY-M100-L"),e.create_fingerprint("Moes","ZSS-QY-HP")})local r={profile="safety-presence-zym100s1-range-illuminance",package_group="presence-general-2",a.dp_illuminance(104,{emit=b.illuminance()}),a.dp_presence(105,{emit=b.presence(),converter=g.true_false1()}),a.dp_numeric(106,{name="radar_sensitivity",emit=b.zym100s1RadarSensitivity()}),a.dp_numeric(107,{name="maximum_range",scale=100,emit=b.zym100s1MaximumRange()}),a.dp_numeric(108,{name="minimum_range",scale=100,emit=b.zym100s1MinimumRange()}),a.dp_numeric(109,{name="target_distance",scale=100,read_only=true,emit=b.zym100s1TargetDistance()}),a.dp_numeric(110,{name="fading_time",scale=10,emit=b.zym100s1FadingTime()}),a.dp_numeric(111,{name="detection_delay",scale=10,emit=b.zym100s1DetectionDelay()})}c(r,k{"_TZE204_sxm7l9xa","_TZE204_e5m9c5hl"})c(r,{e.create_fingerprint("Wenzhi","WZ-M100-W")})local s={profile="safety-presence-zym100s2-range-illuminance",package_group="presence-general-2",a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_numeric(2,{name="radar_sensitivity",emit=b.zym100s2RadarSensitivity()}),a.dp_numeric(3,{name="minimum_range",scale=100,emit=b.zym100s2MinimumRange()}),a.dp_numeric(4,{name="maximum_range",scale=100,emit=b.zym100s2MaximumRange()}),a.dp_numeric(9,{name="target_distance",scale=100,read_only=true,emit=b.zym100s2TargetDistance()}),a.dp_numeric(101,{name="detection_delay",scale=10,emit=b.zym100s2DetectionDelay()}),a.dp_numeric(102,{name="fading_time",scale=10,emit=b.zym100s2FadingTime()}),a.dp_illuminance(104,{emit=b.illuminance()})}c(s,k{"_TZE204_qasjif9e","_TZE200_qasjif9e","_TZE204_ztqnh5cg","_TZE204_iadro9bf"})c(s,{e.create_fingerprint("iHseno","TY_24G_Sensor_V2")})local v={profile="safety-presence-zym100s2-range-illuminance",package_group="presence-general-2",a.dp_presence(1,{emit=b.presence(),converter=g.true_false0()}),a.dp_numeric(2,{name="radar_sensitivity",emit=b.zym100s2RadarSensitivity()}),a.dp_numeric(3,{name="minimum_range",scale=100,emit=b.zym100s2MinimumRange()}),a.dp_numeric(4,{name="maximum_range",scale=100,emit=b.zym100s2MaximumRange()}),a.dp_numeric(9,{name="target_distance",scale=100,read_only=true,emit=b.zym100s2TargetDistance()}),a.dp_illuminance(12,{emit=b.illuminance()}),a.dp_numeric(101,{name="detection_delay",scale=10,emit=b.zym100s2DetectionDelay()}),a.dp_numeric(102,{name="fading_time",scale=10,emit=b.zym100s2FadingTime()})}c(v,k{"_TZE284_iadro9bf"})local M={a.dp_illuminance(12,{emit=b.illuminance()}),a.dp_occupancy(101,{emit=b.occupancy(),converter=g.true_false0()}),a.dp_numeric(104,{name="presence_timeout",emit=b.zyhps01PresenceTimeout()}),a.dp_numeric(105,{name="move_sensitivity",emit=b.zyhps01MoveSensitivity()}),a.dp_numeric(107,{name="breath_sensitivity",emit=b.zyhps01BreathSensitivity()}),a.dp_numeric(109,{name="move_maximum_range",emit=b.zyhps01MoveMaximumRange()}),a.dp_numeric(110,{name="move_minimum_range",emit=b.zyhps01MoveMinimumRange()}),a.dp_numeric(111,{name="breath_maximum_range",emit=b.zyhps01BreathMaximumRange()}),a.dp_numeric(112,{name="breath_minimum_range",emit=b.zyhps01BreathMinimumRange()})}local o={profile="safety-presence-zy-hps01-illuminance",package_group="presence-general-2",datapoints=M,query_on_configure=true}l(o,k{"_TZE204_ex3rcdha","_TZE204_lbbg34rj"})l(o,{e.create_fingerprint("Nova Digital","ZTS-MM")})local w={profile="safety-presence-zg204zm-illuminance-battery",package_group="presence-general-2",magic_packet=true,query_on_configure=false,time_start="off",a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_static_detection_sensitivity(2,{emit=b.zg204zmStaticSensitivity()}),a.dp_static_detection_distance(4,{name="static_detection_distance",emit=b.zg204zmStaticDistance()}),a.dp_motion_state(101,{read_only=true,emit=b.zg204zmMotionState(),converter=g.from_only(g.lookup_value{[0]="none",[1]="large",[2]="small",[3]="static"})}),a.dp_fading_time(102,{emit=b.zg204zmFadingTime()}),a.dp_illuminance(106,{emit=b.illuminance()}),a.dp_indicator(107,{emit=b.zg204zmIndicator(),converter=d}),a.dp_battery(121,{emit=b.battery()}),a.dp_motion_detection_mode(122,{emit=b.zg204zmMotionDetectionMode(),converter=q}),a.dp_motion_detection_sensitivity(123,{emit=b.zg204zmMotionSensitivity()})}w.zcl_clusters={aC.illuminance{configure_reporting=false,read_only=true}}c(w,{e.create_fingerprint("AOYAN","AY205Z"),e.create_fingerprint("HOBEIAN","ZG-204ZM"),e.create_fingerprint("_TZE200_2aaelwxk","TS0601"),e.create_fingerprint("_TZE200_kb5noeto","TS0601"),e.create_fingerprint("_TZE200_tyffvoij","TS0601"),e.create_fingerprint("_TZE200_yflzeeqj","TS0601")})local K={profile="safety-presence-zg204zk-battery",package_group="presence-general-2",a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_static_detection_sensitivity(2,{emit=b.zg204zkStaticSensitivity()}),a.dp_static_detection_distance(4,{name="detection_distance",emit=b.zg204zkDetectionDistance()}),a.dp_fading_time(102,{emit=b.zg204zkFadingTime()}),a.dp_illuminance(106,{}),a.dp_indicator(107,{emit=b.zg204zkIndicator(),converter=d}),a.dp_battery(121,{emit=b.battery()}),a.dp_binary(122,{name="anti_interference",emit=b.zg204zkAntiInterference(),converter=d}),a.dp_motion_detection_sensitivity(123,{emit=b.zg204zkMotionSensitivity()})}c(K,{e.create_fingerprint("_TZE200_ka8l86iu","TS0601"),e.create_fingerprint("_TZE200_zbfmvj13","TS0601"),e.create_fingerprint("HOBEIAN","ZG-204ZK")})local I={profile="safety-presence-zg204ze-illuminance-battery",package_group="presence-general-2",a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_motion_detection_sensitivity(2,{emit=b.zg204zeMotionSensitivity()}),a.dp_fading_time(102,{emit=b.zg204zeFadingTime()}),a.dp_illuminance(106,{emit=b.illuminance()}),a.dp_illuminance_interval(107,{emit=b.zg204zeIlluminanceInterval()}),a.dp_indicator(108,{emit=b.zg204zeIndicator(),converter=d}),a.dp_battery(110,{emit=b.battery()})}c(I,{e.create_fingerprint("ZG-204ZE","CK-BL702-MWS-01(7016)"),e.create_fingerprint("_TZE200_cq8lu23i","TS0601"),e.create_fingerprint("_TZE200_4pm4pekt","TS0601"),e.create_fingerprint("_TZE200_y8jijhba","TS0601"),e.create_fingerprint("HOBEIAN","ZG-204ZE")})
local function E(z)
local Y=z.from_device or(z.converter and z.converter.from)
z.from_device=function(j,h,au)
local H=h:get_manufacturer()if(H~="AOYAN"and H~="AOYAN "and H~="AOYAN  ")or h:get_model()~="AY204T"or au.raw_value==65535 then return nil end
if Y then return Y(j,h,au,z)end
return j
end
return z
end
local x,f={profile="safety-presence-zg204zv-illuminance-temp-humidity-battery",package_group="presence-general-2",zcl_clusters={E(aC.temperature{endpoint=1,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false}),E(aC.humidity{endpoint=1,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false}),E(aC.illuminance{endpoint=1,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false})},a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_motion_detection_sensitivity(2,{emit=b.zg204zvMotionSensitivity()}),a.dp_humidity(101,A()),a.dp_fading_time(102,{emit=b.zg204zvFadingTime()}),a.dp_humidity_calibration(104,{emit=b.zg204zvHumidityCalibration()}),a.dp_temperature_calibration(105,{emit=b.zg204zvTemperatureCalibration()}),a.dp_illuminance(106,{emit=b.illuminance()}),a.dp_illuminance_interval(107,{emit=b.zg204zvIlluminanceInterval()}),a.dp_indicator(108,{emit=b.zg204zvIndicator(),converter=d}),a.dp_temperature_unit(109,{datatype=a.DP_TYPE_VALUE,emit=m.unit_emitter,converter=m.converter}),a.dp_battery(110,{emit=b.battery()}),a.dp_temperature(111,{emit=m.temperature_emitter,read_only=true})},k{"_TZE200_uli8wasj","_TZE200_grgol3xp","_TZE200_rhgsbacq","HOBEIAN:ZG-204ZV"}f[#f+1]={manufacturer="AOYAN",model="AY204T"}f[#f+1]={manufacturer="AOYAN ",model="AY204T"}f[#f+1]={manufacturer="AOYAN  ",model="AY204T"}c(x,f)local J={profile="safety-presence-zg204zh-illuminance-temp-humidity-battery",package_group="presence-general-2",a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_static_detection_sensitivity(2,{emit=b.zg204zhStaticSensitivity()}),a.dp_numeric(4,{name="static_detection_distance",scale=100,emit=b.zg204zhStaticDistance()}),a.dp_humidity(101,A()),a.dp_fading_time(102,{emit=b.zg204zhFadingTime()}),a.dp_enum(103,{name="motion_state",read_only=true,emit=b.zg204zhMotionState(),converter=g.from_only(g.lookup_value{[0]="none",[1]="large",[2]="small",[3]="static"})}),a.dp_humidity_calibration(104,{emit=b.zg204zhHumidityCalibration()}),a.dp_temperature_calibration(105,{emit=b.zg204zhTemperatureCalibration()}),a.dp_illuminance(106,{emit=b.illuminance()}),a.dp_illuminance_interval(107,{emit=b.zg204zhIlluminanceInterval()}),a.dp_indicator(108,{emit=b.zg204zhIndicator(),converter=d}),a.dp_temperature_unit(109,{datatype=a.DP_TYPE_VALUE,emit=b.zg204zhTemperatureUnit()}),a.dp_battery(110,{emit=b.battery()}),a.dp_temperature(111,{emit=b.temperature()}),a.dp_motion_detection_mode(112,{emit=b.zg204zhMotionDetectionMode()}),a.dp_motion_detection_sensitivity(123,{emit=b.zg204zhMotionSensitivity()})}c(J,k{"_TZE200_vuqzj1ej","_TZE200_hdih4foa","AOYAN:AY208Z","HOBEIAN:ZG-204ZH"})local L={profile="safety-presence-zg204zq-illuminance-temp-humidity-battery",package_group="presence-general-2",datapoints={a.dp_presence(1,{emit=b.presence(),converter=g.true_false1(),read_only=true}),a.dp_humidity(101,{emit=b.humidity(),scale=1,read_only=true}),a.dp_fading_time(102,{emit=b.zg204zqFadingTime()}),a.dp_humidity_calibration(104,{emit=b.zg204zqHumidityCalibration()}),a.dp_temperature_calibration(105,{emit=b.zg204zqTemperatureCalibration()}),a.dp_illuminance(106,{emit=b.illuminance(),read_only=true}),a.dp_illuminance_interval(107,{emit=b.zg204zqIlluminanceInterval()}),a.dp_indicator(108,{emit=b.zg204zqIndicator(),converter=d}),a.dp_temperature_unit(109,{datatype=a.DP_TYPE_VALUE,emit=b.zg204zqTemperatureUnit(),converter=g.lookup_from_to{celsius=0,fahrenheit=1}}),a.dp_battery(110,{emit=b.battery(),read_only=true}),a.dp_temperature(111,{emit=b.temperature"C",converter=g.signed_number_pair(10),signed=true,read_only=true})},query_on_configure=false}l(L,k{"_TZE200_p9zbdqgs"})local N={profile="safety-presence-zis01p-illuminance-battery",package_group="presence-general-2",datapoints={a.dp_occupancy(1,{emit=b.motion(),converter=g.true_false1(),read_only=true}),a.dp_numeric(101,{name="radar_delay",read_only=true}),a.dp_numeric(102,{name="presence_distance",emit=b.zis01pPresenceDistance()}),a.dp_numeric(103,{name="presence_sensitivity",emit=b.zis01pPresenceSensitivity()}),a.dp_binary(104,{name="radar_switch",emit=b.zis01pRadarSwitch(),converter=y}),a.dp_numeric(105,{name="pir_sensitivity",emit=b.zis01pPirSensitivity()}),a.dp_numeric(106,{name="delay_time",emit=b.zis01pDelayTime()}),a.dp_binary(107,{name="led_switch",emit=b.zis01pLedSwitch(),converter=y}),a.dp_illuminance(108,{emit=b.illuminance(),read_only=true}),a.dp_battery(109,{emit=b.battery(),read_only=true}),a.dp_numeric(160,{name="pir_threshold",emit=b.zis01pPirThreshold()}),a.dp_numeric(161,{name="pir_trigger_pulses",read_only=true}),a.dp_numeric(162,{name="pir_trigger_time",read_only=true}),a.dp_numeric(163,{name="pir_lock_time",read_only=true}),a.dp_numeric(164,{name="radar_threshold",emit=b.zis01pRadarThreshold()}),a.dp_numeric(165,{name="radar_distance_door_test",read_only=true})},query_on_configure=false}l(N,k{"_TZE284_vceqncho","_TZE284_who1jxwd"})l({profile="safety-presence-zg204zk-battery",package_group="presence-general-2",datapoints={a.dp_presence(1,{emit=b.presence(),converter=g.true_false1()}),a.dp_static_detection_sensitivity(2,{emit=b.zg204zkStaticSensitivity()}),a.dp_static_detection_distance(4,{name="detection_distance",emit=b.zg204zkDetectionDistance()}),a.dp_fading_time(102,{emit=b.zg204zkFadingTime()}),a.dp_indicator(107,{emit=b.zg204zkIndicator(),converter=d}),a.dp_battery(121,{emit=b.battery()}),a.dp_binary(122,{name="anti_interference",emit=b.zg204zkAntiInterference(),converter=d}),a.dp_motion_detection_sensitivity(123,{emit=b.zg204zkMotionSensitivity()})},query_on_configure=true},{e.create_fingerprint("AOYAN","AY-204ZX")})do
local aA,n,Q,an=x,{profile="safety-presence-hs204zv",package_group="presence-general-2",datapoints={},magic_packet=true,mcu_version_request_on_configure=false,capability_commands={{capability_id="concertmirror08464.hs204zvMotionDetectionSensitivity",command_name="setMotionDetectionSensitivity",argument_name="motionDetectionSensitivity",mapping_name="motion_detection_sensitivity"},{capability_id="concertmirror08464.hs204zvFadingTime",command_name="setFadingTime",argument_name="fadingTime",mapping_name="fading_time"},{capability_id="concertmirror08464.hs204zvHumidityCalibration",command_name="setHumidityCalibration",argument_name="humidityCalibration",mapping_name="humidity_calibration"},{capability_id="concertmirror08464.hs204zvTemperatureCalibration",command_name="setTemperatureCalibration",argument_name="temperatureCalibration",mapping_name="temperature_calibration"},{capability_id="concertmirror08464.hs204zvIlluminanceInterval",command_name="setIlluminanceInterval",argument_name="illuminanceInterval",mapping_name="illuminance_interval"},{capability_id="concertmirror08464.hs204zvIndicator",command_name="setIndicator",argument_name="indicator",mapping_name="indicator"},{capability_id="concertmirror08464.hs204zvTemperatureUnit",command_name="setTemperatureUnit",argument_name="temperatureUnit",mapping_name="temperature_unit"}}},{[2]={0,19}},b.hs204zvTemperatureUnit()

local function aD(aN)return aN/10 end
n.query_on_configure,n.query_on_announce=false,false
n.initial_custom_state_query,n.refresh_state_query=false,true
n.auto_time,n.force_time_updates,n.time_start=false,false,"off"n.auto_connection_status,n.respond_to_mcu_version_response=false,false
n.message={datapoints=false}
local function ap(h)
local ep,av=h:get_endpoint(61184),h:get_field"tuya_cluster_endpoint"if type(ep)=="number"and ep%1==0 and ep>0 and ep<=240 and(not av or ep==av)then
return ep
end
end
Q[102],Q[104],Q[105],Q[107]={0,28800},{-30,30},{-20,20,10},{1,720}
local function aG(h,j,z)
if not ap(h)then return true end
local D=z.dp
if D==103 or D==108 then return j~="on"and j~="off"end
if D==109 then return j~="celsius"and j~="fahrenheit"end
local C=Q[D]if not C or type(j)~="number"or j~=j then return true end
local al=C[3]or 1
return j<C[1]/al or j>C[2]/al
or math.floor(j*al+0.5)/al~=j
end
local ao,aB={[102]=b.hs204zvFadingTime(),[2]=b.hs204zvMotionDetectionSensitivity(),[108]=b.hs204zvIndicator(),[105]=b.hs204zvTemperatureCalibration(),[104]=b.hs204zvHumidityCalibration(),[107]=b.hs204zvIlluminanceInterval()},{}for _,az in ipairs(aA)do
local t={}for aq,j in pairs(az)do t[aq]=j end
local D=t.dp
t.component="main"if ao[D]then t.emit=ao[D]end
t.read_only=D==1 or D==101 or D==106 or D==110 or D==111
if D==109 then
local ah=g.lookup_from_to{celsius=0,fahrenheit=1}t.converter=ah
t.emit=an
t.field,t.persist="hs204_reported_unit",true
elseif D==111 then
t.from_device,t.emit=aD,b.temperature"C"end
if not t.read_only then
t.skip,t.suppress_optimistic_state=aG,true
t.command_id,t.transaction=0,256
end
aB[D]=t
n.datapoints[#n.datapoints+1]=t
end
local function aI(F)
local D,ad,P,j=F.dp,F.datatype,F.length,F.value
if not aB[D]then return false end
if D==103 or D==108 then
return ad==1 and P==1 and type(j)=="boolean"end
if type(j)~="number"or not((ad==2 and P==4)or(ad==4 and P==1)or(ad==5 and(P==1 or P==2 or P==4)))then return false end
if D==1 or D==109 then return j==0 or j==1 end
if D==101 or D==110 then return j>=0 and j<=100 end
if D==106 then return j>=0 and j<=100000 end
if D==111 then return true end
local C=Q[D]return C and j>=C[1]and j<=C[2]
end
local function ax(h,ep,ae)
if ae==nil then return false end
local aq="hs204_recent_"..ep
local B,aK=h:get_field(aq)or{},os.time()for i=#B,1,-1 do
if B[i].expires<=aK then table.remove(B,i)elseif B[i].seq==ae then return true end
end
if #B==5 then table.remove(B,1)end
B[#B+1]={seq=ae,expires=aK+10}h:set_field(aq,B,{persist=false})return false
end
local function S(h,aq,j)
if j and h:get_field(aq)~=j then h:set_field(aq,j,{persist=true})end
end
local function W(h)
local ar=h:get_field"hs204_sw_build"or(h.data and h.data.firmwareFullVersion)if type(ar)=="string"and ar~=""then return ar end
end
local function ak(h,aa)
for _,aj in ipairs(aa.attr_records or{})do
if(not aj.status or aj.status.value==0)and aj.attr_id and aj.data_type and aj.data then
local id,ad,j=aj.attr_id.value,aj.data_type.value,aj.data.value
if id==16384 and ad==66 and type(j)=="string"and j~=""then
S(h,"hs204_sw_build",j)elseif id==1 and ad==32 and type(j)=="number"and j>0 and j<=255 then
S(h,"hs204_app",string.format("%d.%d.%d",j>>6,(j>>4)&3,j&15))end
end
end
local ai=W(h)if h:get_model()~="TS0601"then ai=ai or h:get_field"hs204_app"end
S(h,"hs204_firmware",ai)
end
local ay={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
n.zigbee_message_handler=function(h,Z)
local p,G,aa=Z and Z.address_header,Z and Z.body and Z.body.zcl_header,Z and Z.body and Z.body.zcl_body


if not p or not G or not aa or not p.profile or p.profile.value~=260
or not p.dest_endpoint or p.dest_endpoint.value~=1
or not p.cluster or not p.src_endpoint or not p.src_addr then return end
local as=h:get_short_address()if type(as)=="string"then as=tonumber(as,16)end
if not as or p.src_addr.value~=as then return end
local at,ep,fc,aw=p.cluster.value,p.src_endpoint.value,G.frame_ctrl and G.frame_ctrl.value,G.cmd and G.cmd.value

if at==0 and ep and ep==h:get_endpoint(0)and(fc==8 or fc==24)and(aw==1 or aw==10)then
ak(h,aa)return
end
if at~=61184 or not ep or ep~=ap(h)or(fc~=9 and fc~=25)or type(aa.body_bytes)~="string"then return end
if aw==37 then
if #aa.body_bytes==2 then a.send_connection_status(h,nil,"\1")end
return
end
if aw==17 and h:get_model()=="TS0601"and not W(h)then
local app,mcu=h:get_field"hs204_app",#aa.body_bytes==3 and a.parse_mcu_version_response(Z)if app and mcu and mcu.version_raw~=0 then
S(h,"hs204_firmware","Zigbee module: "..app..", MCU module: "..mcu.version)end
return
end
if not ay[aw]then return end
local X=a.parse_datapoint_report(Z)if not X or X.endpoint~=ep then return end
local aE={}for _,F in ipairs(X.datapoints)do aE[F.dp]=F end
X.hs204_previous_unit=h:get_field"hs204_reported_unit"local am=false
for _,F in ipairs(X.datapoints)do
if aE[F.dp]==F and aI(F)then
if not am and ax(h,ep,G.seqno and G.seqno.value)then return end
am=true
a.apply_datapoint_mapping(h,F,n.datapoints,{frame=X,endpoint=ep})end
end
end
c(n,{e.create_fingerprint("_TZD200_vfh3tuo1","TS0202")})end
return{id="ef00.presence.general.2",registrations=V}
