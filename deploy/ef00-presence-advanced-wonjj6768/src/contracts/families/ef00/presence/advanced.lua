local d,c,bj,k,aP=require"protocol.tuya",require"capabilities.events.all",require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.ef00_presence"local b=d.converter
local S,t=aP.isolated_definition_registry(k.definition_registry)
local function f(as,aA,bd)
return aP.register_presence_definition(t,as,aA,bd)
end
local l,E,an,ac,X,W,Y=aP.ts0601_fingerprints,b.lookup_from_to{on=1,off=0},b.lookup_from_to{standard=0,["local"]=1},b.lookup_from_to{default=0,bathroom=1,bedroom=2,sleeping=3,unknown=4},b.lookup_from_to{only_move=0,exist_move=1},b.lookup_from_to{on=0,off=1,occupied=2,unoccupied=3},{profile="safety-presence-zym10024g-illuminance",package_group="presence-advanced",named_datapoints=true,d.dp_numeric(102,{name="illuminance_threshold_max"}),d.dp_numeric(103,{name="illuminance_threshold_min"}),d.dp_illuminance(104,{emit=c.illuminance()}),d.dp_enum(105,{name="state",read_only=true,emit=c.zym10024gState(),converter=b.lookup_from_to{none=0,presence=1,move=2}}),d.dp_numeric(106,{name="move_sensitivity",emit=c.zym10024gMoveSensitivity(),converter=b.divide_by_from_only(10)}),d.dp_numeric(107,{name="max_range",emit=c.zym10024gMaxRange(),converter=b.divide_by_pair(100)}),d.dp_numeric(109,{name="target_distance",read_only=true,emit=c.zym10024gTargetDistance(),converter=b.divide_by_from_only(100)}),d.dp_numeric(110,{name="presence_timeout",emit=c.zym10024gTimeout()}),d.dp_numeric(111,{name="presence_sensitivity",emit=c.zym10024gSensitivity(),converter=b.divide_by_from_only(10)}),d.dp_presence(112,{emit=c.presence(),converter=b.true_false1()})}
f(Y,l{"_TZE204_ijxvkhd0"})
local function P()
local z=c.presence()
return function(j,value,y,n)
return z(j,value=="presence"or value=="move",y,n)
end
end
local function J(aB)
local z=c.illuminance()
return function(j,value,y,n)
if value==nil then return nil end
local aG,au=os.time(),j:get_field"zym24gv2_last_illuminance_at"if au==nil or aG-au>=aB or aG<au then
j:set_field("zym24gv2_last_illuminance_at",aG,{persist=false})return z(j,value,y,n)end
return nil
end
end
local function L()
local z=c.zym24gv2TargetDistance()
return function(j,value,y,n)
if type(value)=="number"and value>100 then value=0 end
if j:get_field"zym24gv2_last_target_distance"==value then return nil end
j:set_field("zym24gv2_last_target_distance",value,{persist=false})return z(j,value,y,n)
end
end
local N={profile="safety-presence-zym10024gv2-move-range-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_enum(1,{name="state",read_only=true,emit=c.all(c.zym24gv2State(),P()),converter=b.from_only(b.lookup_value{[0]="none",[1]="presence",[2]="move"})}),d.dp_numeric(2,{name="move_sensitivity",emit=c.zym24gv2MoveSensitivity()}),d.dp_numeric(3,{name="min_range",emit=c.zym24gv2MinRange(),converter=b.divide_by_pair(100)}),d.dp_numeric(4,{name="max_range",emit=c.zym24gv2MaxRange(),converter=b.divide_by_pair(100)}),d.dp_numeric(9,{name="target_distance",read_only=true,emit=L(),converter=b.divide_by_from_only(10)}),d.dp_numeric(102,{name="presence_sensitivity",emit=c.zym24gv2Sensitivity()}),d.dp_illuminance(103,{emit=J(60)}),d.dp_numeric(105,{name="presence_timeout",emit=c.zym24gv2Timeout()})}}f(N,l{"_TZE204_7gclukjs"})
local function Q()
local z=c.presence()
return function(j,value,y,n)
return z(j,value=="presence"or value=="move",y,n)
end
end
local ai=b.from_only(b.lookup_value{[0]="none",[1]="presence",[2]="move"})
local function u(az,ay)
return{d.dp_enum(1,{name="presence_state",read_only=true,emit=c.all(c.zym24gv3State(),Q()),converter=ai}),d.dp_numeric(2,{name="move_sensitivity",emit=c.zym24gv3MoveSensitivity()}),d.dp_numeric(3,{name="min_range",emit=az,converter=b.divide_by_pair(100)}),d.dp_numeric(4,{name="max_range",emit=ay,converter=b.divide_by_pair(100)}),d.dp_numeric(9,{name="target_distance",read_only=true,emit=c.zym24gv3TargetDistance(),converter=b.divide_by_from_only(10)}),d.dp_binary(101,{name="find_switch"}),d.dp_numeric(102,{name="presence_sensitivity",emit=c.zym24gv3Sensitivity()}),d.dp_illuminance(103,{emit=c.illuminance()}),d.dp_numeric(105,{name="presence_timeout",emit=c.zym24gv3Timeout()})}
end
local H={profile="safety-presence-zym10024gv3-move-range-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints=u(c.zym24gv3bMinRange(),c.zym24gv3bMaxRange())}f(H,l{"_TZE204_ya4ft0w4","_TZE200_ya4ft0w4"})local G={profile="safety-presence-zym10024gv3a-move-range-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints=u(c.zym24gv3aMinRange(),c.zym24gv3aMaxRange())}f(G,l{"_TZE204_gkfbdvyx","_TZE200_gkfbdvyx"})local aj={profile="safety-presence-yxzbrb58-range-delay-scene-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{emit=c.presence(),converter=b.true_false1()}),d.dp_numeric(2,{name="radar_sensitivity",emit=c.yxzbrb58Sensitivity()}),d.dp_numeric(3,{name="min_range",emit=c.yxzbrb58MinRange(),converter=b.divide_by_pair(100)}),d.dp_numeric(4,{name="max_range",emit=c.yxzbrb58MaxRange(),converter=b.divide_by_pair(100)}),d.dp_illuminance(101,{emit=c.illuminance()}),d.dp_numeric(102,{name="detection_delay",emit=c.yxzbrb58DetectionDelay(),converter=b.divide_by_pair(10)}),d.dp_numeric(103,{name="fading_time",emit=c.yxzbrb58FadingTime(),converter=b.divide_by_pair(10)}),d.dp_enum(104,{name="radar_scene",emit=c.yxzbrb58RadarScene(),converter=ac}),d.dp_numeric(105,{name="target_distance",read_only=true,emit=c.yxzbrb58TargetDistance(),converter=b.divide_by_from_only(100)})}}f(aj,l{"_TZE204_sooucan5","_TZE204_oqtpvx51"})local F={profile="safety-presence-ctlr1-threshold-min-delay-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{emit=c.presence(),converter=b.true_false1()}),d.dp_numeric(2,{name="presence_sensitivity",emit=c.ctlr1Sensitivity()}),d.dp_numeric(4,{name="detection_range",emit=c.ctlr1DetectionRange(),converter=b.divide_by_pair(10)}),d.dp_illuminance(101,{emit=c.illuminance()}),d.dp_numeric(102,{name="illuminance_threshold_max",emit=c.ctlr1ThresholdMax()}),d.dp_numeric(103,{name="illuminance_threshold_min",emit=c.ctlr1ThresholdMin()}),d.dp_numeric(104,{name="detection_delay",emit=c.ctlr1DetectionDelay()}),d.dp_binary(105,{name="light_switch",read_only=true,emit=c.ctlr1LightSwitch(),converter=b.lookup_from_to{ON=true,OFF=false}}),d.dp_enum(106,{name="light_linkage",emit=c.ctlr1LightLinkage(),converter=E}),d.dp_enum(107,{name="indicator_light",emit=c.ctlr1IndicatorLight(),converter=b.lookup_from_to{presence=0,off=1,on=2}}),d.dp_enum(108,{name="detection_method",emit=c.ctlr1DetectionMethod(),converter=X}),d.dp_enum(109,{name="illuminance_switch",emit=c.ctlr1ThresholdSwitch(),converter=E})}}f(F,l{"_TZE204_e9ajs4ft"})local ah={profile="safety-presence-rtzcz03z-range-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{emit=c.presence(),converter=b.true_false(4)}),d.dp_numeric(101,{name="target_distance",read_only=true,emit=c.rtzcz03zTargetDistance()}),d.dp_illuminance(102,{emit=c.illuminance()}),d.dp_numeric(103,{name="fading_time",emit=c.rtzcz03zFadingTime()}),d.dp_binary(104,{name="indicator",emit=c.rtzcz03zIndicator(),converter=b.lookup_from_to{ON=true,OFF=false}}),d.dp_numeric(107,{name="max_distance",emit=c.rtzcz03zMaxDistance()}),d.dp_numeric(108,{name="min_distance",emit=c.rtzcz03zMinDistance()}),d.dp_numeric(111,{name="presence_sensitivity",emit=c.rtzcz03zSensitivity()})}}f(ah,l{"_TZE204_uxllnywp"})
local function M(r,aT,ak)
local ab={d.dp_presence(1,{emit=c.presence(),converter=b.true_false1()}),d.dp_numeric(2,{name="radar_sensitivity",emit=r[1]}),d.dp_numeric(3,{name="shield_range",emit=r[2],converter=b.divide_by_pair(100)}),d.dp_numeric(4,{name="detection_range",emit=r[3],converter=b.divide_by_pair(100)}),d.dp_numeric(6,{name="equipment_status",read_only=true}),d.dp_numeric(9,{name="target_distance",read_only=true,emit=r[4],converter=b.divide_by_from_only(100),
from_device=function(value,_,aL)return(aL and aL.int_value or value)/100 end
}),d.dp_numeric(101,{name="entry_filter_time",emit=r[5],converter=b.divide_by_pair(10)}),d.dp_numeric(102,{name="departure_delay",emit=r[6]}),d.dp_illuminance(104,{emit=c.illuminance(),converter=b.divide_by_from_only(10)}),d.dp_numeric(105,{name="entry_sensitivity",emit=r[7]}),d.dp_numeric(106,{name="entry_distance_indentation",emit=r[8],converter=b.divide_by_pair(100)}),d.dp_enum(107,{name="breaker_mode",emit=r[9],converter=an}),d.dp_enum(108,{name="breaker_status",emit=r[10],converter=b.lookup_from_to{OFF=0,ON=1}}),d.dp_enum(109,{name="status_indication",emit=r[11],converter=b.lookup_from_to{OFF=0,ON=1}}),d.dp_numeric(110,{name="illuminance_threshold",emit=r[12],converter=b.divide_by_pair(10)}),d.dp_numeric(112,{name="block_time",emit=r[13],converter=b.divide_by_pair(10)}),d.dp_enum(115,{name="sensor_state",emit=r[14],converter=W})}if aT then
table.insert(ab,16,d.dp_enum(111,{name="breaker_polarity",emit=aT,converter=b.lookup_from_to{NC=0,NO=1}}))end
if ak then
ab[#ab+1]=d.dp_enum(116,{name="distance_report",emit=ak,converter=b.lookup_from_to{OFF=0,ON=1}})end
return ab
end
local T={profile="safety-presence-mtg075-entry-controls-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints=M({c.mtg075RadarSensitivity(),c.mtg075ShieldRange(),c.mtg075DetectionRange(),c.mtg075TargetDist(),c.mtg075EntryFilterTime(),c.mtg075DepartureDelay(),c.mtg075EntrySensitivity(),c.mtg075EntryIndentation(),c.mtg075BreakerMode(),c.mtg075BreakerStatus(),c.mtg075StatusIndication(),c.mtg075IlluminanceThreshold(),c.mtg075BlockTime(),c.mtg075SensorState()},c.mtg075BreakerPolarity())}f(T,l{"_TZE204_sbyx0lm6","_TZE204_iaeejhvf","_TZE204_mtoaryre","_TZE200_mp902om5","_TZE204_pfayrzcw","_TZE284_4qznlkbu","_TZE200_clrdrnya","_TZE200_sbyx0lm6"})local V={profile="safety-presence-mtg275-entry-controls-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints=M({c.mtg275RadarSensitivity(),c.mtg275ShieldRange(),c.mtg275DetectionRange(),c.mtg275TargetDistance(),c.mtg275EntryFilterTime(),c.mtg275DepartureDelay(),c.mtg275EntrySensitivity(),c.mtg275EntryIndentation(),c.mtg275BreakerMode(),c.mtg275BreakerStatus(),c.mtg275StatusIndication(),c.mtg275IlluminanceThreshold(),c.mtg275BlockTime(),c.mtg275SensorState()},nil,c.mtg275DistanceReport())}f(V,l{"_TZE204_dtzziy1e"})local I,O=b.lookup_from_to{low=0,medium=1,high=2},b.lookup_from_to{["30"]=0,["60"]=1,["120"]=2}local Z={profile="safety-presence-zym100s3-keep-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{emit=c.presence(),converter=b.true_false0()}),d.dp_enum(9,{name="sensitivity",emit=c.zym100s3Sensitivity(),converter=I}),d.dp_enum(10,{name="keep_time",emit=c.zym100s3KeepTime(),converter=O}),d.dp_illuminance(12,{emit=c.illuminance()})}}f(Z,l{"_TZE204_nbkshs6k"})
local function aa()
local z=c.presence()
return function(j,value,y,n)
return z(j,value~="none",y,n)
end
end
local ao={profile="safety-presence-zg205z-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_enum(1,{name="presence_state",read_only=true,emit=c.all(c.zg205zPresenceState(),aa()),converter=b.from_only(b.lookup_value{[0]="none",[1]="presence",[2]="peaceful",[3]="small_movement",[4]="large_movement"})}),d.dp_numeric(101,{name="target_distance",read_only=true,emit=c.zg205zTargetDistance(),converter=b.divide_by_from_only(100)}),d.dp_illuminance(102,{emit=c.illuminance()}),d.dp_numeric(103,{name="none_delay_time",emit=c.zg205zNoneDelayTime()}),d.dp_binary(104,{name="indicator",emit=c.zg205zIndicator(),converter=b.lookup_from_to{ON=true,OFF=false}}),d.dp_numeric(107,{name="move_detection_max",emit=c.zg205zMoveMax(),converter=b.divide_by_pair(100)}),d.dp_numeric(108,{name="move_detection_min",emit=c.zg205zMoveMin(),converter=b.divide_by_pair(100)}),d.dp_numeric(109,{name="breath_detection_max",emit=c.zg205zBreathMax(),converter=b.divide_by_pair(100)}),d.dp_numeric(110,{name="breath_detection_min",emit=c.zg205zBreathMin(),converter=b.divide_by_pair(100)}),d.dp_numeric(114,{name="small_move_detection_max",emit=c.zg205zSmallMoveMax(),converter=b.divide_by_pair(100)}),d.dp_numeric(115,{name="small_move_detection_min",emit=c.zg205zSmallMoveMin(),converter=b.divide_by_pair(100)}),d.dp_numeric(116,{name="move_sensitivity",emit=c.zg205zMoveSensitivity()}),d.dp_numeric(117,{name="small_move_sensitivity",emit=c.zg205zSmallMoveSensitivity()}),d.dp_numeric(118,{name="breath_sensitivity",emit=c.zg205zBreathSensitivity()})}}f(ao,l{"_TZE204_dapwryy7"})local B={profile="safety-presence-zg205za-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{emit=c.presence(),converter=b.true_false1()}),d.dp_numeric(2,{name="large_motion_sensitivity",emit=c.zg205zaLargeSensitivity()}),d.dp_numeric(4,{name="large_motion_distance",emit=c.zg205zaLargeDistance(),converter=b.divide_by_pair(100)}),d.dp_enum(101,{name="motion_state",read_only=true,emit=c.zg205zaMotionState(),converter=b.from_only(b.lookup_value{[0]="none",[1]="large",[2]="medium",[3]="small",[4]="far",[5]="near"})}),d.dp_numeric(102,{name="fading_time",emit=c.zg205zaFadingTime()}),d.dp_numeric(104,{name="medium_motion_distance",emit=c.zg205zaMediumDistance(),converter=b.divide_by_pair(100)}),d.dp_numeric(105,{name="medium_motion_sensitivity",emit=c.zg205zaMediumSensitivity()}),d.dp_illuminance(106,{emit=c.illuminance()}),d.dp_binary(107,{name="indicator",emit=c.zg205zaIndicator(),converter=b.lookup_from_to{ON=true,OFF=false}}),d.dp_numeric(108,{name="small_detection_distance",emit=c.zg205zaSmallDistance(),converter=b.divide_by_pair(100)}),d.dp_numeric(109,{name="small_detection_sensitivity",emit=c.zg205zaSmallSensitivity()}),d.dp_numeric(122,{name="target_distance",read_only=true,emit=c.zg205zaTargetDistance(),converter=b.divide_by_from_only(100)}),d.dp_numeric(123,{name="minimum_range",emit=c.zg205zaMinimumRange(),converter=b.divide_by_pair(100)})}}do
local m=B
m.initial_custom_state_query=false
m.query_on_configure,m.query_on_announce=false,false
m.refresh_state_query=true
m.time_start,m.auto_time,m.force_time_updates="off",false,false
m.mcu_version_request_on_configure,m.respond_to_mcu_version_response=false,false
m.auto_connection_status=false
m.capability_commands={{capability_id="concertmirror08464.zg205zaLargeSensitivity",command_name="setLargeMotionSensitivity",argument_name="largeMotionSensitivity",mapping_name="large_motion_sensitivity"},{capability_id="concertmirror08464.zg205zaLargeDistance",command_name="setLargeMotionDistance",argument_name="largeMotionDistance",mapping_name="large_motion_distance"},{capability_id="concertmirror08464.zg205zaFadingTime",command_name="setFadingTime",argument_name="fadingTime",mapping_name="fading_time"},{capability_id="concertmirror08464.zg205zaMediumDistance",command_name="setMediumMotionDistance",argument_name="mediumMotionDistance",mapping_name="medium_motion_distance"},{capability_id="concertmirror08464.zg205zaMediumSensitivity",command_name="setMediumMotionSensitivity",argument_name="mediumMotionSensitivity",mapping_name="medium_motion_sensitivity"},{capability_id="concertmirror08464.zg205zaIndicator",command_name="setIndicator",argument_name="indicator",mapping_name="indicator"},{capability_id="concertmirror08464.zg205zaSmallDistance",command_name="setSmallDetectionDistance",argument_name="smallDetectionDistance",mapping_name="small_detection_distance"},{capability_id="concertmirror08464.zg205zaSmallSensitivity",command_name="setSmallDetectionSensitivity",argument_name="smallDetectionSensitivity",mapping_name="small_detection_sensitivity"},{capability_id="concertmirror08464.zg205zaMinimumRange",command_name="setMinimumRange",argument_name="minimumRange",mapping_name="minimum_range"}}local aI,bh={[2]=10,[4]=1000,[102]=28800,[104]=600,[105]=10,[106]=100000,[108]=600,[109]=10,[122]=1000,[123]=600},{[4]=100,[104]=100,[108]=100,[123]=100}
local function aQ(j)
local ep=j:get_endpoint(61184)if type(ep)=="number"and ep>=1 and ep<=240 and ep%1==0 then
local aY=j:get_field"tuya_cluster_endpoint"if not aY or aY==ep then return ep end
end
end
local function be(j,value,aw)
if not aQ(j)then return true end
if aw.dp==107 then return value~="ON"and value~="OFF"end
local aR=bh[aw.dp]or 1
return type(value)~="number"or value~=value or value<0
or value>aI[aw.dp]/aR or math.floor(value*aR+0.5)/aR~=value
end
for _,o in ipairs(m.datapoints)do
o.component="main"if o.dp==1 or o.dp==106 then o.read_only=true end
if not o.read_only then
o.command_id,o.transaction=0,256
o.skip,o.suppress_optimistic_state=be,true
end
end
local function aW(p)
local dp,at,aK,value=p.dp,p.datatype,p.length,p.value
if dp==1 then
if at==1 then return aK==1 and type(value)=="boolean"end
return((at==4 and aK==1)or(at==2 and aK==4))and(value==0 or value==1)end
if dp==107 then return at==1 and aK==1 and type(value)=="boolean"end
if dp==101 then return at==4 and aK==1 and value<=5 end
return aI[dp]~=nil and at==2 and aK==4 and value>=0 and value<=aI[dp]
end
local function av(j,ep,aC)
if not aC then return false end
local aZ="zg205za_recent_"..ep
local q,aG=j:get_field(aZ)or{},os.time()for i=#q,1,-1 do
if q[i].expires<=aG then table.remove(q,i)elseif q[i].sequence==aC then return true end
end
if #q>=5 then table.remove(q,1)end
q[#q+1]={sequence=aC,expires=aG+10}j:set_field(aZ,q,{persist=false})return false
end
local aJ={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}m.message={datapoints=false}
m.zigbee_message_handler=function(j,aq)
local a,h=aq.address_header,aq.body and aq.body.zcl_header
if not a or not h or a.cluster.value~=61184 or a.profile.value~=260
or a.dest_endpoint.value~=1 then return end
local ep=aQ(j)if not ep or a.src_endpoint.value~=ep then return end
local af=j:get_short_address()if type(af)=="string"then af=tonumber(af,16)end
local fc,aO=h.frame_ctrl.value,h.cmd.value
if not af or a.src_addr.value~=af or(fc~=9 and fc~=25)then return end
local am=aq.body.zcl_body
if not am or type(am.body_bytes)~="string"then return end
if aO==37 then
if #am.body_bytes==2 then d.send_connection_status(j,nil,"\1")end
return
end
if not aJ[aO]then return end
local R=d.parse_datapoint_report(aq)if not R or R.endpoint~=ep then return end
local au={}for _,p in ipairs(R.datapoints)do au[p.dp]=p end
local aN=false
for _,p in ipairs(R.datapoints)do
if au[p.dp]==p and aW(p)then
if not aN and av(j,ep,h.seqno and h.seqno.value)then return end
aN=true
d.apply_datapoint_mapping(j,p,m.datapoints,{frame=R,endpoint=ep})end
end
end
end
f(B,{k.create_fingerprint("_TZE200_2aaelwxk","TS0225"),k.create_fingerprint("_TZE200_crq3r3la","TS0225"),k.create_fingerprint("HOBEIAN","CK-BL702-MWS-01(7016)"),k.create_fingerprint("_TZE200_crq3r3la","CK-BL702-MWS-01(7016)"),k.create_fingerprint("_TZD200_sjq0qok6","TS0225"),k.create_fingerprint("_TZD200_1a9lu9iy","TS0225"),k.create_fingerprint("HYSYIOT","HS205Z/A"),k.create_fingerprint("HYSYIOT","HS205Z")})local C={profile="safety-presence-zg205zl-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{read_only=true,emit=c.presence(),converter=b.true_false1()}),d.dp_enum(11,{name="motion_state",read_only=true,emit=c.zg205zlMotionState(),converter=b.from_only(b.lookup_value{[0]="none",[1]="large",[2]="small",[3]="static",[4]="far",[5]="near"})}),d.dp_numeric(12,{name="fading_time",emit=c.zg205zlFadingTime()}),d.dp_numeric(13,{name="large_motion_distance",emit=c.zg205zlLargeDistance(),converter=b.divide_by_pair(100)}),d.dp_numeric(14,{name="small_motion_distance",emit=c.zg205zlSmallDistance(),converter=b.divide_by_pair(100)}),d.dp_numeric(15,{name="large_motion_sensitivity",emit=c.zg205zlLargeSensitivity()}),d.dp_numeric(16,{name="small_motion_sensitivity",emit=c.zg205zlSmallSensitivity()}),d.dp_illuminance(20,{read_only=true,emit=c.illuminance()}),d.dp_binary(24,{name="light_mode",emit=c.zg205zlLightMode(),converter=b.lookup_from_to{ON=true,OFF=false}}),d.dp_numeric(101,{name="alarm_time",emit=c.zg205zlAlarmTime()}),d.dp_enum(102,{name="alarm_volume",emit=c.zg205zlAlarmVolume(),converter=b.lookup_from_to{low=0,medium=1,high=2,mute=3}}),d.dp_numeric(103,{name="static_distance",emit=c.zg205zlStaticDistance(),converter=b.divide_by_pair(100)}),d.dp_numeric(104,{name="static_sensitivity",emit=c.zg205zlStaticSensitivity()}),d.dp_enum(105,{name="working_mode",emit=c.zg205zlMode(),converter=b.lookup_from_to{arm=0,off=1,alarm=2,doorbell=3}})}}do
local m=C
m.capability_commands={{capability_id="concertmirror08464.zg205zlFadingTime",command_name="setFadingTime",argument_name="fadingTime",mapping_name="fading_time"},{capability_id="concertmirror08464.zg205zlLargeDistance",command_name="setLargeMotionDistance",argument_name="largeMotionDistance",mapping_name="large_motion_distance"},{capability_id="concertmirror08464.zg205zlSmallDistance",command_name="setSmallMotionDistance",argument_name="smallMotionDistance",mapping_name="small_motion_distance"},{capability_id="concertmirror08464.zg205zlLargeSensitivity",command_name="setLargeMotionSensitivity",argument_name="largeMotionSensitivity",mapping_name="large_motion_sensitivity"},{capability_id="concertmirror08464.zg205zlSmallSensitivity",command_name="setSmallMotionSensitivity",argument_name="smallMotionSensitivity",mapping_name="small_motion_sensitivity"},{capability_id="concertmirror08464.zg205zlLightMode",command_name="setLightMode",argument_name="lightMode",mapping_name="light_mode"},{capability_id="concertmirror08464.zg205zlAlarmTime",command_name="setAlarmTime",argument_name="alarmTime",mapping_name="alarm_time"},{capability_id="concertmirror08464.zg205zlAlarmVolume",command_name="setAlarmVolume",argument_name="alarmVolume",mapping_name="alarm_volume"},{capability_id="concertmirror08464.zg205zlStaticDistance",command_name="setStaticDistance",argument_name="staticDistance",mapping_name="static_distance"},{capability_id="concertmirror08464.zg205zlStaticSensitivity",command_name="setStaticSensitivity",argument_name="staticSensitivity",mapping_name="static_sensitivity"},{capability_id="concertmirror08464.zg205zlMode",command_name="setWorkingMode",argument_name="workingMode",mapping_name="working_mode"}}local ba,bc={[12]={0,3600},[13]={0,1000,100},[14]={0,600,100},[15]={0,10},[16]={0,10},[20]={0,100000},[101]={1,60},[103]={0,600,100},[104]={0,10}},{}
local function aE(_,value,aw,aV)
if aV.component_id and aV.component_id~="main"then return true end
local al=ba[aw.dp]if al then
if type(value)~="number"or value~=value then return true end
local aH=value*(al[3]or 1)return aH<al[1]or aH>al[2]or math.abs(aH-math.floor(aH+0.5))>1e-8
end
if aw.dp==24 then return value~="ON"and value~="OFF"end
if aw.dp==102 then return value~="low"and value~="medium"and value~="high"and value~="mute"end
if aw.dp==105 then return value~="arm"and value~="off"and value~="alarm"and value~="doorbell"end
return true
end
for _,o in ipairs(m.datapoints)do
bc[o.dp]=o
o.component="main"if not o.read_only then
o.command_id,o.transaction=0,256
o.suppress_optimistic_state=true
o.skip=aE
end
end
local function aW(p)
local dp,value=p.dp,p.value
if not bc[dp]then return false end
if p.datatype==1 then
return(dp==1 or dp==24)and p.length==1 and type(value)=="boolean"end
if type(value)~="number"or value<0 then return false end
local ax,bb=p.datatype==2 and p.length==4,p.datatype==4 and p.length==1

if dp==1 then return(ax or bb)and value<=1 end
if dp==11 then return(ax or bb)and value<=5 end
if dp==102 or dp==105 then return(ax or bb)and value<=3 end
local al=ba[dp]return al and ax and value>=al[1]and value<=al[2]
end
m.magic_packet,m.query_on_configure,m.query_on_announce=true,false,false
m.bind_basic_on_configure,m.initial_custom_state_query=false,false
m.mcu_version_request_on_configure,m.respond_to_mcu_version_response=false,false
m.time_start,m.auto_time,m.force_time_updates="off",false,false
m.refresh_state_query=true
local function bg(j,am)
local A,aX
for _,aM in ipairs(am.attr_records or{})do
if(not aM.status or aM.status.value==0)and aM.attr_id and aM.data_type and aM.data then
local id,at,v=aM.attr_id.value,aM.data_type.value,aM.data.value
if id==16384 and at==66 and type(v)=="string"and v~=""then A=v end
if id==1 and at==32 and type(v)=="number"and v>0 and v<=255 then aX=v end
end
end
if A and A~=j:get_field"zg205zl_sw_build"then
j:set_field("zg205zl_sw_build",A,{persist=true})end
local aS=j:get_field"zg205zl_sw_build"or(j.data and j.data.firmwareFullVersion)if type(aS)=="string"and aS~=""then A=aS
elseif aX then A=string.format("%d.%d.%d",aX>>6,(aX>>4)&3,aX&15)end
if A and A~=j:get_field"zg205zl_firmware"then
j:set_field("zg205zl_firmware",A,{persist=true})end
end
local function av(j,ep,bf)
if bf==nil then return false end
local aZ="zg205zl_rx_"..ep
local aG,q=os.time(),j:get_field(aZ)or{}for i=#q,1,-1 do
if q[i].expires<=aG then table.remove(q,i)elseif q[i].seq==bf then return true end
end
if #q>=5 then table.remove(q,1)end
q[#q+1]={seq=bf,expires=aG+10}j:set_field(aZ,q,{persist=false})return false
end
m.message={datapoints=false}m.auto_connection_status=false
local aJ={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
m.zigbee_message_handler=function(j,aF)
local x,ae,am=aF and aF.address_header,aF and aF.body and aF.body.zcl_header,aF and aF.body and aF.body.zcl_body


if not x or not ae or not am or not x.profile or x.profile.value~=260
or not x.src_addr or not x.cluster or not x.src_endpoint then return end
local af=j:get_short_address()if type(af)=="string"then af=tonumber(af,16)end
local aU,ep=x.cluster.value,x.src_endpoint.value
if not af or x.src_addr.value~=af or not ep or ep<1 or ep>240 then return end
local R,aO=ae.frame_ctrl and ae.frame_ctrl.value,ae.cmd and ae.cmd.value

if aU==0 and ep==j:get_endpoint(0)and(R==8 or R==24)and(aO==1 or aO==10)then
bg(j,am)return
end
if aU~=61184 or ep~=j:get_endpoint(61184)or(R~=9 and R~=25)then return end
if aO==37 then
if type(am.body_bytes)=="string"and #am.body_bytes==2 then
d.send_connection_status(j,nil,"\1")end
return
end
if not aJ[aO]then return end
local ar=d.parse_datapoint_report(aF)if not ar or ar.endpoint~=ep or #ar.datapoints==0 then return end
if av(j,ep,ae.seqno and ae.seqno.value)then return end
local au={}for _,p in ipairs(ar.datapoints)do au[p.dp]=p end
for _,p in ipairs(ar.datapoints)do
if au[p.dp]==p and aW(p)then
d.apply_datapoint_mapping(j,p,m.datapoints,{frame=ar,endpoint=ep})end
end
end
end
f(C,{k.create_fingerprint("_TZE200_hl0ss9oa","TS0225"),k.create_fingerprint("ZGAF-205L","CK-BL702-MWS-01(7016)"),k.create_fingerprint("_TZE200_y4mdop0b","TS0225"),k.create_fingerprint("HYSYIOT","HS205ZL")})local D,s,K,w=b.lookup_from_to{on=0,occupied=1,unoccupied=2},b.lookup_from_to{OFF=0,ON=1},b.lookup_from_to{custom=0,toilet=1,kitchen=2,hallway=3,bedroom=4,livingroom=5,meetingroom=6,factory_default=7},b.lookup_from_to{normal=0,occupancy_detection=1}local ag={profile="safety-occupancy-mtd085-illuminance",package_group="presence-advanced",datapoints={d.dp_numeric(101,{name="entry_sensitivity",emit=c.mtd085EntrySensitivity(),command_id=d.SEND_DATA}),d.dp_numeric(102,{name="entry_distance",emit=c.mtd085EntryDistance(),converter=b.divide_by_pair(100),command_id=d.SEND_DATA}),d.dp_numeric(103,{name="departure_delay",emit=c.mtd085DepartureDelay(),command_id=d.SEND_DATA}),d.dp_numeric(104,{name="entry_filter_time",emit=c.mtd085EntryFilterTime(),converter=b.divide_by_pair(100),command_id=d.SEND_DATA}),d.dp_numeric(105,{name="block_time",emit=c.mtd085BlockTime(),converter=b.divide_by_pair(10),command_id=d.SEND_DATA}),d.dp_illuminance(107,{emit=c.illuminance(),converter=b.divide_by_pair(10),read_only=true}),d.dp_enum(108,{name="debug_mode",emit=c.mtd085DebugMode(),converter=s,command_id=d.SEND_DATA}),d.dp_numeric(109,{name="debug_distance",emit=c.mtd085DebugDistance(),converter=b.divide_by_pair(100),read_only=true}),d.dp_numeric(110,{name="debug_countdown",emit=c.mtd085DebugCountdown(),read_only=true}),d.dp_enum(111,{name="scene_preset",emit=c.mtd085ScenePreset(),converter=K,command_id=d.SEND_DATA}),d.dp_enum(112,{name="sensor",emit=c.mtd085Sensor(),converter=D,command_id=d.SEND_DATA}),d.dp_numeric(113,{name="cline",read_only=true}),d.dp_enum(114,{name="status_indication",emit=c.mtd085StatusIndication(),converter=s,command_id=d.SEND_DATA}),d.dp_numeric(115,{name="radar_sensitivity",emit=c.mtd085RadarSensitivity(),command_id=d.SEND_DATA}),d.dp_numeric(116,{name="shield_range",emit=c.mtd085ShieldRange(),converter=b.divide_by_pair(100),command_id=d.SEND_DATA}),d.dp_numeric(117,{name="detection_range",emit=c.mtd085DetectionRange(),converter=b.divide_by_pair(100),command_id=d.SEND_DATA}),d.dp_numeric(118,{name="equipment_status",read_only=true}),d.dp_numeric(119,{name="target_distance",emit=c.mtd085TargetDistance(),converter=b.divide_by_pair(100),read_only=true}),d.dp_enum(120,{name="distance_report_mode",emit=c.mtd085DistanceReportMode(),converter=w,command_id=d.SEND_DATA})},zcl_clusters={bj.occupancy{ias_zone=true,read_only=true}},query_on_configure=false}t(ag,{k.create_fingerprint("_TZ321C_fkzihax8","TS0225"),k.create_fingerprint("_TZ321C_4slreunp","TS0225")})local ap={profile="safety-presence-zp301z-time-cycle-illuminance-battery",package_group="presence-advanced",named_datapoints=true,datapoints={d.dp_presence(1,{emit=c.presence(),converter=b.true_false1()}),d.dp_battery(14,{emit=c.battery()}),d.dp_illuminance(20,{emit=c.illuminance()}),d.dp_numeric(100,{name="brightness_value",emit=c.zp301zBrightnessValue()}),d.dp_numeric(101,{name="illuminance_trigger",emit=c.zp301zIlluminanceTrigger()}),d.dp_numeric(102,{name="presence_time",emit=c.zp301zPresenceTime()}),d.dp_numeric(103,{name="presence_delay",emit=c.zp301zPresenceDelay()}),d.dp_numeric(104,{name="detection_cycle",emit=c.zp301zDetectionCycle()})}}f(ap,{k.create_fingerprint("_TZE284_d4h8j2n6","ZP-301Z"),k.create_fingerprint("B3876M9","ZP-301Z")})local U={profile="safety-presence-mtg235-entry-controls-illuminance",package_group="presence-advanced",named_datapoints=true,datapoints=M({c.mtg235RadarSensitivity(),c.mtg235ShieldRange(),c.mtg235DetectionRange(),c.mtg235TargetDistance(),c.mtg235EntryFilterTime(),c.mtg235DepartureDelay(),c.mtg235EntrySensitivity(),c.mtg235EntryIndentation(),c.mtg235BreakerMode(),c.mtg235BreakerStatus(),c.mtg235StatusIndication(),c.mtg235IlluminanceThreshold(),c.mtg235BlockTime(),c.mtg235SensorState()},nil,c.mtg235DistanceReport())}f(U,l{"_TZE204_clrdrnya"})bj.attach_reporting_capabilities(S,{{14,"rpt-tai"}})return{id="ef00.presence.advanced",registrations=S}
