local a,b,G,aj,au=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00_presence",require"contracts.helpers.temperature_unit"local c=a.converter
local ak,e=aj.isolated_definition_registry(G.definition_registry)
local function k(af,ar,aX)
return aj.register_presence_definition(e,af,ar,aX)
end
local f,l,V,Q,B,T,n=aj.ts0601_fingerprints,aj.on_off_bool_converter,c.lookup_from_to{on=0,off=1},c.lookup_from_to{default=0,area=1,toilet=2,bedroom=3,parlour=4,office=5,hotel=6},"hps_force_time_update_timer",60*60,au.handlers{field_name="zg204zx_temperature_unit",capability_id="concertmirror08464.temperatureUnitZg204zx",capability_attribute="tempUnitZgTwoFour",capability_emitter=b.temperatureUnitZg204zx()}



local function F(g,aW)
if g.thread==nil or type(g.thread.call_with_delay)~="function"or
type(g.get_field)~="function"or type(g.set_field)~="function"then
return false
end
local H=g:get_field(B)if H~=nil and type(H.cancel)=="function"then g.thread:cancel_timer(H)end
local M
M=function()
local ba=g.thread:call_with_delay(T,function()
aW:send_time(g)M()
end,"HPS hourly time update")
g:set_field(B,ba,{persist=false})
end
M()return true
end
local ab=c.from_only(function(h)
local al=tonumber(h)return al~=nil and al~=0
end)
local N,ax=aj.msa201_presence_converter,{profile="safety-presence-basic-delay-battery",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),read_only=true,converter=c.true_false0()}),a.dp_battery(4,{emit=b.battery(),read_only=true}),a.dp_enum(9,{datatype=a.DP_TYPE_VALUE,name="sensitivity",emit=b.ihsenoPresenceSensitivity(),converter=c.lookup_from_to{low=0,middle=1,high=2}}),a.dp_enum(10,{datatype=a.DP_TYPE_VALUE,name="delay_time",emit=b.ihsenoPresenceDelayTime(),converter=c.lookup_from_to{["15s"]=0,["30s"]=1,["60s"]=2}})},query_on_configure=false}
k(ax,f{"_TZE284_debczeci","_TZE284_1lvln0x6","_TZE204_debczeci"})local av={profile="safety-presence-pir24g-dedicated-illuminance-battery",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),read_only=true}),a.dp_battery(4,{emit=b.battery(),read_only=true}),a.dp_illuminance(12,{emit=b.illuminance(),read_only=true}),a.dp_numeric(101,{name="detection_distance",emit=b.pir24gDetectionDistance()}),a.dp_numeric(103,{name="fading_time",emit=b.pir24gFadingTime()}),a.dp_enum(104,{name="last_time",emit=b.pir24gLastTime(),converter=c.lookup_from_to{pir=0,none=1},read_only=true}),a.dp_numeric(105,{name="static_detection_sensitivity",emit=b.pir24gStaticSensitivity()}),a.dp_numeric(106,{name="motion_detection_sensitivity",emit=b.pir24gMotionSensitivity()})},query_on_configure=false}k(av,f{"_TZE200_juzago6i"})local A={profile="safety-presence-illuminance-temp-humidity-battery-zg204zx",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1(),read_only=true}),a.dp_numeric(123,{name="motion_detection_sensitivity",emit=b.motionDetectionSensitivityZg204zx()}),a.dp_static_detection_sensitivity(2,{emit=b.staticDetectionSensitivityZg204zx()}),a.dp_static_detection_distance(4,{name="detection_distance",emit=b.presenceDetectionRangeZg204zx()}),a.dp_fading_time(102,{name="fading_time",emit=b.presenceFadingTimeZg204zx()}),a.dp_binary(103,{name="anti_interference",emit=b.antiInterferenceZg204zx(),converter=l}),a.dp_humidity_calibration(104,{emit=b.humidityCalibrationZg204zx()}),a.dp_temperature_calibration(105,{emit=b.temperatureCalibrationZg204zx()}),a.dp_illuminance(106,{emit=b.illuminance(),read_only=true}),a.dp_illuminance_interval(107,{emit=b.illuminanceIntervalZg204zx()}),a.dp_binary(108,{name="indicator",emit=b.indicatorZg204zx(),converter=l}),a.dp_temperature_unit(109,{datatype=a.DP_TYPE_VALUE,emit=n.unit_emitter,converter=n.converter}),a.dp_battery(110,{emit=b.battery(),read_only=true}),a.dp_temperature(111,{emit=n.temperature_emitter,scale=10,read_only=true}),a.dp_humidity(101,{emit=b.humidity(),scale=1,read_only=true})},query_on_configure=false}k(A,f{"_TZE200_w0ap83qu","_TZE200_w0ap83qu:ZG-204ZX","HOBEIAN:ZG-204ZX"})local D={profile="safety-presence-excellux-zg301a",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1(),read_only=true}),a.dp_binary(13,{name="light_trigger",emit=b.zg301aLightTrigger(),converter=l}),a.dp_battery(14,{emit=b.battery(),read_only=true}),a.dp_illuminance(20,{emit=b.illuminance(),read_only=true}),a.dp_numeric(100,{name="bright_value",emit=b.zg301aBrightValue()}),a.dp_numeric(101,{name="illuminance_trig",emit=b.zg301aIlluminanceTrigger()}),a.dp_numeric(102,{name="presence_time",emit=b.zg301aPresenceTime()}),a.dp_numeric(103,{name="presence_delay",emit=b.zg301aPresenceDelay()}),a.dp_numeric(104,{name="detection_cycle",emit=b.zg301aDetectionCycle()})},query_on_configure=false}k(D,{G.create_fingerprint("C6B7KM9","Excellux")})local K={profile="safety-presence-mirhe200-illuminance-fall",package_group="presence-general-1",a.dp_presence(1,{emit=b.presence(),converter=c.true_false1()}),a.dp_numeric(2,{name="radar_sensitivity",emit=b.mirhe200RadarSensitivity()}),a.dp_occupancy(102,{emit=b.occupancy(),converter=c.true_false1()}),a.dp_illuminance(103,{emit=b.illuminance()}),a.dp_enum(105,{datatype=a.DP_TYPE_VALUE,name="tumble_switch",emit=b.mirhe200TumbleSwitch(),converter=V}),a.dp_numeric(106,{name="tumble_alarm_time",emit=b.mirhe200TumbleAlarmTime()}),a.dp_enum(112,{datatype=a.DP_TYPE_VALUE,name="radar_scene",emit=b.mirhe200RadarScene(),converter=Q}),a.dp_enum(114,{name="motion_direction",read_only=true,emit=b.mirhe200MotionDirection(),converter=c.from_only(c.lookup_value{[0]="standing_still",[1]="moving_forward",[2]="moving_backward"})}),a.dp_numeric(115,{name="motion_speed",read_only=true,emit=b.mirhe200MotionSpeed()}),a.dp_enum(116,{name="fall_down_status",read_only=true,emit=b.mirhe200FallDownStatus(),converter=c.from_only(c.lookup_value{[0]="none",[1]="maybe_fall",[2]="fall"})}),a.dp_numeric(117,{name="static_dwell_alarm",read_only=true,emit=b.mirhe200StaticDwellAlarm()}),a.dp_numeric(118,{name="fall_sensitivity",emit=b.mirhe200FallSensitivity()})}k(K,f{"_TZE200_lu01t0zl","_TZE200_vrfecyku","_TZE200_ypprdwsl","_TZE200_jkbljri7"})local P={profile="safety-presence-zy-zhps01-24g",package_group="presence-general-1",datapoints={a.dp_presence(101,{name="presence",read_only=true,emit=b.presence(),
from_device=function(h)
if type(h)=="string"then h=string.byte(h,1)end
return tonumber(h)==0
end
}),a.dp_illuminance(12,{name="illuminance",read_only=true,emit=b.illuminance()})}}k(P,f{"_TZE204_bvfld3xc"})local ah={profile="safety-presence-y1in-dedicated-illuminance",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1(),read_only=true}),a.dp_fading_time(102,{emit=b.y1inFadingTime()}),a.dp_illuminance(103,{emit=b.illuminance(),read_only=true}),a.dp_numeric(110,{name="keep_sensitivity",emit=b.y1inKeepSensitivity()}),a.dp_numeric(114,{name="trigger_sensitivity",emit=b.y1inTriggerSensitivity()}),a.dp_numeric(182,{name="target_distance",converter=c.divide_by_pair(10),emit=b.y1inTargetDistance(),read_only=true})},query_on_configure=false}e(ah,f{"_TZE204_bmdsp6bs"})local aa={profile="safety-presence-wzm100-range-delay-illuminance",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1(),read_only=true}),a.dp_numeric(2,{name="sensitivity",emit=b.wzM100Sensitivity()}),a.dp_numeric(3,{name="minimum_range",converter=c.divide_by_pair(100),emit=b.wzM100MinimumRange()}),a.dp_numeric(4,{name="maximum_range",converter=c.divide_by_pair(100),emit=b.wzM100MaximumRange()}),a.dp_numeric(9,{name="target_distance",converter=c.divide_by_pair(100),emit=b.wzM100TargetDistance(),read_only=true}),a.dp_illuminance(103,{emit=b.illuminance(),read_only=true}),a.dp_numeric(104,{name="interval_time",emit=b.wzM100IntervalTime()}),a.dp_numeric(105,{name="detection_delay",converter=c.divide_by_pair(10),emit=b.wzM100DetectionDelay()}),a.dp_numeric(106,{name="fading_time",converter=c.divide_by_pair(10),emit=b.wzM100FadingTime()})},query_on_configure=false}e(aa,f{"_TZE204_laokfqwu"})local aJ={profile="safety-presence-hps-duration-led",package_group="presence-general-1",time_start="1970",runtime_start=F,datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1(),read_only=true}),a.dp_numeric(101,{name="duration_of_attendance",emit=b.hpsAttendanceDuration(),read_only=true}),a.dp_numeric(102,{name="duration_of_absence",emit=b.hpsAbsenceDuration(),read_only=true}),a.dp_binary(103,{name="led_state",emit=b.hpsLedState(),converter=l})},query_on_configure=false}e(aJ,f{"_TZE200_0u3bj3rc","_TZE200_v6ossqfy","_TZE200_mx6u6l4y"})local U={profile="safety-presence-gnpflcoq-illuminance-temp-humidity-battery",package_group="presence-general-1",datapoints={a.dp_enum(1,{name="presence",read_only=true,converter=c.true_false0(),
emit=function(g,h)
return{b.presence()(g,h),b.motion()(g,h)}
end
}),a.dp_battery(4,{emit=b.battery(),read_only=true}),a.dp_temperature(7,{emit=b.temperature"C",converter=c.signed_number_pair(10),signed=true,read_only=true}),a.dp_humidity(8,{emit=b.humidity(),scale=1,read_only=true}),a.dp_enum(9,{name="pir_sensitivity",emit=b.gnpPirSensitivity(),converter=c.lookup_from_to{low=0,middle=1,high=2}}),a.dp_illuminance(11,{emit=b.illuminance(),read_only=true}),a.dp_numeric(12,{name="pir_delay",emit=b.gnpPirDelay()}),a.dp_numeric(101,{name="sensor_sampling",emit=b.gnpSensorSampling()}),a.dp_numeric(102,{name="temp_compensate",emit=b.gnpTempCompensation(),converter=c.signed_number_pair(10),signed=true}),a.dp_numeric(103,{name="humidity_compensation",emit=b.gnpHumidityCompensation(),converter=c.signed_number_pair(1),signed=true})},query_on_configure=false}e(U,f{"_TZE284_gnpflcoq"})local ag={profile="safety-motion-tamper-battery",package_group="presence-general-1",datapoints={a.dp_occupancy(1,{emit=b.motion(),converter=c.true_false0()}),a.dp_battery(4,{emit=b.battery()}),a.dp_binary(5,{name="tamper",emit=b.tamper(),converter=ab})},query_on_configure=true}e(ag,f{"_TZE200_mgxy2d9f"})local W={profile="safety-presence-msa201-illuminance",package_group="presence-general-1",datapoints={a.dp_enum(1,{name="presence",emit=b.presence(),converter=N}),a.dp_numeric(2,{name="trigger_distance",scale=10,emit=b.msa201zTriggerDistance()}),a.dp_illuminance(101,{emit=b.illuminance()}),a.dp_numeric(102,{name="lux_difference_value"}),a.dp_enum(103,{name="ai_self_learning"}),a.dp_enum(104,{name="factory_reset"}),a.dp_enum(105,{name="fast_setting"}),a.dp_numeric(106,{name="hold_delay_time",emit=b.msa201zHoldDelayTime()}),a.dp_indicator(107,{emit=b.msa201zIndicator(),converter=l}),a.dp_enum(108,{name="current_status"}),a.dp_binary(109,{name="enable_sensor"}),a.dp_enum(110,{name="sensitivity",emit=b.msa201zSensitivity(),converter=c.lookup_from_to{low=3,medium=2,high=1}}),a.dp_binary(112,{name="status_flip"}),a.dp_raw(113,{name="interference_positions"}),a.dp_numeric(114,{name="forbidden_area",scale=10,emit=b.msa201zForbiddenArea()}),a.dp_numeric(115,{name="daylight_threshold"}),a.dp_numeric(116,{name="sensor_mode",emit=b.msa201zSensorMode(),converter=c.lookup_from_to{presence=1,motion=2}}),a.dp_binary(117,{name="single_mode"}),a.dp_binary(118,{name="find_device"}),a.dp_enum(119,{name="lux_mode"}),a.dp_enum(120,{name="lux_report_mode"}),a.dp_numeric(121,{name="lux_difference_threshold"}),a.dp_numeric(122,{name="lux_timed_interval"}),a.dp_binary(123,{name="absence_circling_report"}),a.dp_numeric(124,{name="absence_circling_interval"}),a.dp_enum(125,{name="home_environment"})},query_on_configure=true}e(W,f{"_TZE284_ajuasrmx","_TZE200_hyhl5y36","_TZE284_ozf4e02o"})local ae={profile="safety-presence-szr07u-range-delay",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1()}),a.dp_numeric(13,{name="detection_range",scale=100,emit=b.szr07uDetectionRange()}),a.dp_numeric(16,{name="radar_sensitivity",emit=b.szr07uRadarSensitivity()}),a.dp_numeric(19,{name="target_distance",read_only=true,emit=b.szr07uTargetDistance()}),a.dp_indicator(101,{emit=b.szr07uIndicator(),converter=l}),a.dp_raw(102,{name="presence_notification_toggle"}),a.dp_numeric(103,{name="fading_time",emit=b.szr07uFadingTime()})},query_on_configure=true}e(ae,f{"_TZE204_muvkrjr5"})
local q=c.from_only(function(h)
local p=tonumber(h)return p~=nil and p~=0
end)
local x=c.from_only(function(h)
local p=tonumber(h)if p==nil or p==0 then
return"none"end
if p==1 then
return"presence"end
return"move"
end)
local d,j,z,t,u,w,s,m,v=c.lookup_from_to{disable=0,enable=1},c.lookup_from_to{off=0,on=1},c.lookup_from_to{silence=0,status=1},c.lookup_from_to{large_move=0,small_move=1,custom_move=2},c.lookup_from_to{start=0,ongoing=1,complete=2},c.lookup_from_to{start=0},c.lookup_from_to{no_action=0,restart=1,reset_param=2},c.lookup_from_to{high=0,medium=1,low=2,custom=3},c.lookup_from_to{custom=0,toilet=1,kitchen=2,corridor=3,bedroom=4,living_room=5,meeting_room=6}local S={profile="safety-presence-mtd285-illuminance",package_group="presence-general-1",datapoints={a.dp_numeric(1,{name="presence",emit=b.presence(),converter=q,read_only=true}),a.dp_numeric(1,{name="state",emit=b.mtd285State(),converter=x,read_only=true}),a.dp_numeric(3,{name="min_distance",emit=b.mtd285MinDistance(),converter=c.divide_by_pair(10)}),a.dp_numeric(4,{name="max_distance",emit=b.mtd285MaxDistance(),converter=c.divide_by_pair(10)}),a.dp_numeric(9,{name="target_distance",emit=b.mtd285TargetDistance(),converter=c.divide_by_pair(10),read_only=true}),a.dp_enum(101,{name="gate_enable_01",emit=b.mtd285GateEnable01(),converter=d}),a.dp_enum(102,{name="gate_enable_02",emit=b.mtd285GateEnable02(),converter=d}),a.dp_enum(103,{name="gate_enable_03",emit=b.mtd285GateEnable03(),converter=d}),a.dp_enum(104,{name="gate_enable_04",emit=b.mtd285GateEnable04(),converter=d}),a.dp_enum(105,{name="gate_enable_05",emit=b.mtd285GateEnable05(),converter=d}),a.dp_enum(106,{name="gate_enable_06",emit=b.mtd285GateEnable06(),converter=d}),a.dp_enum(107,{name="gate_enable_07",emit=b.mtd285GateEnable07(),converter=d}),a.dp_enum(108,{name="gate_enable_08",emit=b.mtd285GateEnable08(),converter=d}),a.dp_enum(109,{name="gate_enable_09",emit=b.mtd285GateEnable09(),converter=d}),a.dp_enum(110,{name="gate_enable_10",emit=b.mtd285GateEnable10(),converter=d}),a.dp_enum(111,{name="gate_enable_11",emit=b.mtd285GateEnable11(),converter=d}),a.dp_numeric(112,{name="configuration_gate",emit=b.mtd285ConfigurationGate()}),a.dp_numeric(113,{name="move_threshold",emit=b.mtd285MoveThreshold()}),a.dp_numeric(114,{name="presence_threshold",emit=b.mtd285PresenceThreshold()}),a.dp_numeric(115,{name="nearest_target_gate",emit=b.mtd285NearestTargetGate(),read_only=true}),a.dp_numeric(116,{name="target_countdown",emit=b.mtd285TargetCountdown(),read_only=true}),a.dp_numeric(117,{name="target_velocity",emit=b.mtd285TargetVelocity(),converter=c.signed_number_pair(100),read_only=true}),a.dp_enum(118,{name="debug_switch",emit=b.mtd285DebugSwitch(),converter=j}),a.dp_enum(119,{name="led_mode",emit=b.mtd285LedMode(),converter=z}),a.dp_numeric(120,{name="delay_time",emit=b.mtd285DelayTime()}),a.dp_numeric(121,{name="block_time",emit=b.mtd285BlockTime(),converter=c.divide_by_pair(10)}),a.dp_enum(122,{name="judge_logic",emit=b.mtd285JudgeLogic(),converter=t}),a.dp_enum(123,{name="noise_collect_status",emit=b.mtd285NoiseCollectStatus(),converter=u,read_only=true}),a.dp_enum(123,{name="start_noise_collect",converter=w,write_only=true}),a.dp_enum(124,{name="device_control",emit=b.mtd285DeviceControl(),converter=s}),a.dp_illuminance(125,{emit=b.illuminance(),read_only=true}),a.dp_enum(126,{name="presence_sensitivity",emit=b.mtd285PresenceSensitivity(),converter=m}),a.dp_enum(127,{name="move_sensitivity",emit=b.mtd285MoveSensitivity(),converter=m}),a.dp_enum(128,{name="scene_mode",emit=b.mtd285SceneMode(),converter=v}),a.dp_enum(129,{name="illuminance_report",emit=b.mtd285IlluminanceReport(),converter=j}),a.dp_enum(130,{name="move_detect",emit=b.mtd285MoveDetect(),converter=j}),a.dp_enum(131,{name="distance_report",emit=b.mtd285DistanceReport(),converter=j}),a.dp_enum(132,{name="speed_report",emit=b.mtd285SpeedReport(),converter=j})},query_on_configure=false}e(S,f{"_TZE284_aai5grix","_TZE204_aai5grix"})local X={profile="safety-presence-pj3201a-illuminance",package_group="presence-general-1",datapoints={a.dp_presence(104,{emit=b.presence(),converter=c.true_false1()}),a.dp_occupancy(112,{name="occupancy",emit=b.motion(),converter=c.true_false0()}),a.dp_numeric(9,{name="closest_target_distance",converter=c.divide_by_pair(100),read_only=true,emit=b.pj3201aClosestTargetDistance()}),a.dp_numeric(101,{name="movement_timeout",emit=b.pj3201aMovementTimeout()}),a.dp_numeric(102,{name="idle_timeout",emit=b.pj3201aIdleTimeout()}),a.dp_illuminance(103,{emit=b.illuminance(),scale=10}),a.dp_numeric(105,{name="far_movement_sensitivity",emit=b.pj3201aFarMovementSensitivity()}),a.dp_numeric(110,{name="near_movement_sensitivity",emit=b.pj3201aNearMovementSensitivity()}),a.dp_numeric(109,{name="near_presence_sensitivity",emit=b.pj3201aNearPresenceSensitivity()}),a.dp_numeric(111,{name="far_presence_sensitivity",emit=b.pj3201aFarPresenceSensitivity()}),a.dp_numeric(3,{name="closest_detection_distance",converter=c.divide_by_pair(100),emit=b.pj3201aClosestDetectionDistance()}),a.dp_numeric(4,{name="largest_movement_detection_distance",converter=c.divide_by_pair(100),emit=b.pj3201aLargestMovementDistance()}),a.dp_numeric(108,{name="largest_presence_detection_distance",converter=c.divide_by_pair(100),emit=b.pj3201aLargestPresenceDistance()}),a.dp_enum(106,{datatype=a.DP_TYPE_BOOL,name="restore_factory",emit=b.pj3201aRestoreFactory(),converter=c.lookup_from_to{on=false,off=true}}),a.dp_enum(107,{datatype=a.DP_TYPE_BOOL,name="led_indicator",emit=b.pj3201aLedIndicator(),converter=c.lookup_from_to{on=false,off=true}})},query_on_configure=false}e(X,f{"_TZE204_eaulras5"})local O={profile="safety-motion-nas-ps09b2",package_group="presence-general-1",datapoints={a.dp_occupancy(1,{emit=b.motion(),converter=c.true_false1(),read_only=true}),a.dp_enum(11,{name="human_motion_state",emit=b.nasps09b2MotionState(),converter=c.lookup_from_to{none=0,small=1,large=2},read_only=true}),a.dp_numeric(12,{name="departure_delay",emit=b.nasps09b2DepartureDelay()}),a.dp_numeric(13,{name="radar_range",emit=b.nasps09b2RadarRange()}),a.dp_numeric(15,{name="radar_sensitivity",emit=b.nasps09b2RadarSensitivity()}),a.dp_numeric(16,{name="presence_sensitivity",emit=b.nasps09b2PresenceSensitivity()}),a.dp_numeric(19,{name="dis_current",read_only=true,emit=b.nasps09b2DisCurrent()})},query_on_configure=false}e(O,f{"_TZE204_kyhbrfyl"})local Z={profile="safety-presence-rtsc11r-illuminance",package_group="presence-general-1",datapoints={a.dp_presence(1,{emit=b.presence(),converter=c.true_false1(),read_only=true}),a.dp_numeric(12,{name="detection_delay",converter=c.divide_by_pair(10),emit=b.rtsc11rDetectionDelay()}),a.dp_numeric(19,{name="detection_distance",read_only=true,emit=b.rtsc11rDetectionDistance()}),a.dp_illuminance(20,{emit=b.illuminance(),read_only=true}),a.dp_numeric(101,{name="sensitivity",converter=c.divide_by_pair(10),emit=b.rtsc11rSensitivity()}),a.dp_numeric(102,{name="keep_time",emit=b.rtsc11rKeepTime()}),a.dp_numeric(111,{name="minimum_range",converter=c.divide_by_pair(100),emit=b.rtsc11rMinimumRange()}),a.dp_numeric(112,{name="maximum_range",converter=c.divide_by_pair(100),emit=b.rtsc11rMaximumRange()})},query_on_configure=false}e(Z,f{"_TZE204_mhxn2jso"})local Y={profile="safety-presence-rd24g01-range",package_group="presence-general-1",datapoints={a.dp_enum(1,{name="presence_state",read_only=true,emit=b.rd24g01PresenceState(),converter=c.from_only(c.lookup_value{[0]="none",[1]="motion",[2]="stationary"})}),a.dp_numeric(3,{name="near_detection",scale=100,emit=b.rd24g01NearDetection()}),a.dp_numeric(4,{name="far_detection",scale=100,emit=b.rd24g01FarDetection()}),a.dp_numeric(9,{name="target_distance_closest",scale=100,read_only=true,emit=b.rd24g01TargetDistanceClosest()}),a.dp_numeric(101,{name="static_sensitivity",emit=b.rd24g01StaticSensitivity()}),a.dp_numeric(102,{name="motion_sensitivity",emit=b.rd24g01MotionSensitivity()})},query_on_configure=true}e(Y,f{"_TZE204_no6qtgtl"})do
local aQ,o,ad,aE=A.datapoints,{profile="safety-presence-hs204zx",package_group="presence-general-1",datapoints={},magic_packet=false,mcu_version_request_on_configure=false,capability_commands={{capability_id="concertmirror08464.hs204zxStaticDetectionSensitivity",command_name="setStaticDetectionSensitivity",argument_name="staticDetectionSensitivity",mapping_name="static_detection_sensitivity"},{capability_id="concertmirror08464.hs204zxDetectionDistance",command_name="setDetectionDistance",argument_name="detectionDistance",mapping_name="detection_distance"},{capability_id="concertmirror08464.hs204zxFadingTime",command_name="setFadingTime",argument_name="fadingTime",mapping_name="fading_time"},{capability_id="concertmirror08464.hs204zxAntiInterference",command_name="setAntiInterference",argument_name="antiInterference",mapping_name="anti_interference"},{capability_id="concertmirror08464.hs204zxHumidityCalibration",command_name="setHumidityCalibration",argument_name="humidityCalibration",mapping_name="humidity_calibration"},{capability_id="concertmirror08464.hs204zxTemperatureCalibration",command_name="setTemperatureCalibration",argument_name="temperatureCalibration",mapping_name="temperature_calibration"},{capability_id="concertmirror08464.hs204zxIlluminanceInterval",command_name="setIlluminanceInterval",argument_name="illuminanceInterval",mapping_name="illuminance_interval"},{capability_id="concertmirror08464.hs204zxIndicator",command_name="setIndicator",argument_name="indicator",mapping_name="indicator"},{capability_id="concertmirror08464.hs204zxTemperatureUnit",command_name="setTemperatureUnit",argument_name="temperatureUnit",mapping_name="temperature_unit"},{capability_id="concertmirror08464.hs204zxMotionDetectionSensitivity",command_name="setMotionDetectionSensitivity",argument_name="motionDetectionSensitivity",mapping_name="motion_detection_sensitivity"}}},{[2]={0,10},[4]={0,500,100},[123]={0,10}},b.hs204zxTemperatureUnit()

local function aS(bh,_,_,aT)
local aw=bh/10
if aT.frame.hs204_previous_unit=="fahrenheit"then aw=(aw-32)*5/9 end
return math.floor(aw*100+0.5)/100
end
o.query_on_configure,o.query_on_announce=false,false
o.initial_custom_state_query,o.refresh_state_query=false,true
o.auto_time,o.force_time_updates,o.time_start=false,false,"off"o.auto_connection_status,o.respond_to_mcu_version_response=false,false
o.message={datapoints=false}
local function ap(g)
local ep,aL=g:get_endpoint(61184),g:get_field"tuya_cluster_endpoint"if type(ep)=="number"and ep%1==0 and ep>0 and ep<=240 and(not aL or ep==aL)then
return ep
end
end
ad[102],ad[104],ad[105],ad[107]={0,28800},{-30,30},{-20,20,10},{1,720}
local function aY(g,h,aU)
if not ap(g)then return true end
local J=aU.dp
if J==103 or J==108 then return h~="on"and h~="off"end
if J==109 then return h~="celsius"and h~="fahrenheit"end
local I=ad[J]if not I or type(h)~="number"or h~=h then return true end
local aC=I[3]or 1
return h<I[1]/aC or h>I[2]/aC
or math.floor(h*aC+0.5)/aC~=h
end
local aF,aR={[102]=b.hs204zxFadingTime(),[103]=b.hs204zxAntiInterference(),[4]=b.hs204zxDetectionDistance(),[2]=b.hs204zxStaticDetectionSensitivity(),[123]=b.hs204zxMotionDetectionSensitivity(),[108]=b.hs204zxIndicator(),[105]=b.hs204zxTemperatureCalibration(),[104]=b.hs204zxHumidityCalibration(),[107]=b.hs204zxIlluminanceInterval()},{}for _,aP in ipairs(aQ)do
local y={}for aG,h in pairs(aP)do y[aG]=h end
local J=y.dp
y.component="main"if aF[J]then y.emit=aF[J]end
y.read_only=J==1 or J==101 or J==106 or J==110 or J==111
if J==109 then
local ay=c.lookup_from_to{celsius=0,fahrenheit=1}y.converter=ay
y.emit=aE
y.field,y.persist="hs204_reported_unit",true
elseif J==111 then
y.from_device,y.emit=aS,b.temperature"C"end
if not y.read_only then
y.skip,y.suppress_optimistic_state=aY,true
y.command_id,y.transaction=0,256
end
aR[J]=y
o.datapoints[#o.datapoints+1]=y
end
local function bb(L)
local J,as,ac,h=L.dp,L.datatype,L.length,L.value
if not aR[J]then return false end
if J==103 or J==108 then
return as==1 and ac==1 and type(h)=="boolean"end
if type(h)~="number"or not((as==2 and ac==4)or(as==4 and ac==1)or(as==5 and(ac==1 or ac==2 or ac==4)))then return false end
if J==1 or J==109 then return h==0 or h==1 end
if J==101 or J==110 then return h>=0 and h<=100 end
if J==106 then return h>=0 and h<=100000 end
if J==111 then return true end
local I=ad[J]return I and h>=I[1]and h<=I[2]
end
local function aN(g,ep,at)
if at==nil then return false end
local aG="hs204_recent_"..ep
local E,bd=g:get_field(aG)or{},os.time()for i=#E,1,-1 do
if E[i].expires<=bd then table.remove(E,i)elseif E[i].seq==at then return true end
end
if #E==5 then table.remove(E,1)end
E[#E+1]={seq=at,expires=bd+10}g:set_field(aG,E,{persist=false})return false
end
local function ai(g,aG,h)
if h and g:get_field(aG)~=h then g:set_field(aG,h,{persist=true})end
end
local function C(g)
local aH=g:get_field"hs204_sw_build"or(g.data and g.data.firmwareFullVersion)if type(aH)=="string"and aH~=""then return aH end
end
local function aB(g,ao)
for _,aA in ipairs(ao.attr_records or{})do
if(not aA.status or aA.status.value==0)and aA.attr_id and aA.data_type and aA.data then
local id,as,h=aA.attr_id.value,aA.data_type.value,aA.data.value
if id==16384 and as==66 and type(h)=="string"and h~=""then
ai(g,"hs204_sw_build",h)elseif id==1 and as==32 and type(h)=="number"and h>0 and h<=255 then
ai(g,"hs204_app",string.format("%d.%d.%d",h>>6,(h>>4)&3,h&15))end
end
end
local az=C(g)if g:get_model()~="TS0601"then az=az or g:get_field"hs204_app"end
ai(g,"hs204_firmware",az)
end
local aO={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
o.zigbee_message_handler=function(g,an)
local r,R,ao=an and an.address_header,an and an.body and an.body.zcl_header,an and an.body and an.body.zcl_body


if not r or not R or not ao or not r.profile or r.profile.value~=260
or not r.dest_endpoint or r.dest_endpoint.value~=1
or not r.cluster or not r.src_endpoint or not r.src_addr then return end
local aI=g:get_short_address()if type(aI)=="string"then aI=tonumber(aI,16)end
if not aI or r.src_addr.value~=aI then return end
local aK,ep,fc,aM=r.cluster.value,r.src_endpoint.value,R.frame_ctrl and R.frame_ctrl.value,R.cmd and R.cmd.value

if aK==0 and ep and ep==g:get_endpoint(0)and(fc==8 or fc==24)and(aM==1 or aM==10)then
aB(g,ao)return
end
if aK~=61184 or not ep or ep~=ap(g)or(fc~=9 and fc~=25)or type(ao.body_bytes)~="string"then return end
if aM==37 then
if #ao.body_bytes==2 then a.send_connection_status(g,nil,"\1")end
return
end
if aM==17 and g:get_model()=="TS0601"and not C(g)then
local app,mcu=g:get_field"hs204_app",#ao.body_bytes==3 and a.parse_mcu_version_response(an)if app and mcu and mcu.version_raw~=0 then
ai(g,"hs204_firmware","Zigbee module: "..app..", MCU module: "..mcu.version)end
return
end
if not aO[aM]then return end
local am=a.parse_datapoint_report(an)if not am or am.endpoint~=ep then return end
local aV={}for _,L in ipairs(am.datapoints)do aV[L.dp]=L end
am.hs204_previous_unit=g:get_field"hs204_reported_unit"local aD=false
for _,L in ipairs(am.datapoints)do
if aV[L.dp]==L and bb(L)then
if not aD and aN(g,ep,R.seqno and R.seqno.value)then return end
aD=true
a.apply_datapoint_mapping(g,L,o.datapoints,{frame=am,endpoint=ep})end
end
end
o.configure=function(_,g)
if not a.send_magic_packet(g)or C(g)then return end
g.thread:call_with_delay(1,function()
if g:get_model()=="TS0601"and ap(g)and not C(g)then
a.send_mcu_version_request(g,512)end
end)
end
k(o,{G.create_fingerprint("_TZD200_5ziwcyoe","TS0601")})end
return{id="ef00.presence.general.1",registrations=ak}
