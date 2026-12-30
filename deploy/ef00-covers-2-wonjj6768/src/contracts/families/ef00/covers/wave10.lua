local k,ac,j,Q,Z,J=require"protocol.tuya",require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.cluster_base",require"st.zigbee.data_types"local f=k.converter
local L,e=Q.definition_registry()
local function u(q)
return type(q)=="table"and type(q.preferences)=="table"and q.preferences.reverse==true
end
local function X(g,q,aa,W,Y)
local l=tonumber(g)if l==nil then return nil end
if W and l>100 then
l=l>150 and 0 or 100
end
if aa then l=100-l end
if Y and u(q)then l=100-l end
return l
end
local function A(m)
m=m or{}return f.from_to(
function(g,q)
return X(g,q,m.invert_wire==true,m.overflow_guard==true,m.reverse_from~=false)
end,
function(g,q)
local l=tonumber(g)if l==nil then return nil end
if m.invert_wire==true then l=100-l end
if m.reverse_to~=false and u(q)then l=100-l end
return l
end
)
end
local function B(m)
local ad=A(m)
return f.from_only(function(g,q)
local H=ad.from(g,q)if H==nil then return nil end
if H<=0 then return"closed"end
if H>=100 then return"open"end
return"partially open"
end)
end
local function F()
return f.from_to(
function(g)
return({[0]="open",[1]="paused",[2]="closed",[3]="partially open"})[tonumber(g)]
end,
function(g)
return({open=0,stop=1,close=2})[g]
end
)
end
local function K(M,I)
return f.from_to(
function(g,q)
local G,l=u(q)and I or M,tonumber(g)
if l==G.open then return"open"end
if l==G.stop then return"paused"end
if l==G.close then return"closed"end
return nil
end,
function(g,q)
local G=u(q)and I or M
return({open=G.open,stop=G.stop,close=G.close})[g]
end
)
end
local function w(M,I)
return f.from_only(function(g,q)
local G,l=u(q)and I or M,tonumber(g)
if l==G.opening then return"opening"end
if l==G.closing then return"closing"end
if G.stopped~=nil and l==G.stopped then return"stopped"end
return nil
end)
end
local function s(M,I)
local ad=f.lookup_from_to{[M]=0,[I]=1}return f.from_to(
function(g)
if type(g)=="string"then return g=="back"and I or M end
return ad.from(g)
end,
ad.to)
end
local function h(r,dp,m)
m=m or{}r.datapoints[#r.datapoints+1]=k.dp_numeric(dp,{name=m.name or"cover_position",read_only=m.read_only==true,write_only=m.write_only==true,command_id=m.command_id,converter=A(m),emit=j.shade_level()})r.datapoints[#r.datapoints+1]=k.dp_numeric(dp,{name=(m.name or"cover_position").."_shade_state",read_only=true,converter=B(m),emit=j.shade_state()})
end
local function p(r,dp,m)
m=m or{}r.datapoints[#r.datapoints+1]=k.dp_enum(dp,{name=m.name or"cover_state",read_only=m.read_only==true,write_only=m.write_only==true,command_id=m.command_id,converter=F(),emit=m.emit==false and nil or j.shade_state()})
end
local function v(r,dp)
r.datapoints[#r.datapoints+1]=k.dp_battery(dp,{read_only=true,emit=j.battery()})
end
local function n(ah)
return{profile=ah,package_group="cover",magic_packet=true,datapoints={}}
end
local y,o=Q.create_fingerprints,n"covers-wave10-moes-adcbzi01"
o.magic_packet=false
o.query_on_configure=true
o.zcl_clusters={ac.tuya_magic_packet(),ac.cover_position{read_only=false,converter=A{invert_wire=true}},ac.window_shade_state{read_only=true,
converter=f.from_only(function(g)
local l=tonumber(g)if l==nil then return nil end
if l<=0 then return"open"end
if l>=100 then return"closed"end
return"partially open"
end)
},ac.cover_state{read_only=false},ac.cluster_attribute(258,61442,{name="adcbzi_calibration",read_only=false,attribute_name="tuyaMotorReversal",data_type=J.Enum8,write_type=J.Enum8,read_on_configure=true,converter=f.lookup_from_to{stop=0,calibrate=1,calibrate_reverse=2},emit=j.adcbziCalibration(),
sender=function(q,C,g,T)
local ai=C.converter.to(g,q,T)if ai==nil then return false end
local U=Z.write_attribute(q,J.ClusterId(258),J.AttributeId(61442),J.Enum8(ai))if T~=nil and T.endpoint~=nil
and U.address_header~=nil and U.address_header.dest_endpoint~=nil then
U.address_header.dest_endpoint.value=T.endpoint
end
q:send(U)return true
end
})}o.datapoints[#o.datapoints+1]=k.dp_numeric(1,{name="adcbzi_cover_state_report",read_only=true,converter=K({open=0,stop=1,close=2},{open=0,stop=1,close=2}),emit=j.shade_state()})h(o,2,{name="adcbzi_position_control_report",read_only=true})h(o,3,{name="adcbzi_position_report",read_only=true,invert_wire=true})o.datapoints[#o.datapoints+1]=k.dp_numeric(7,{name="adcbzi_work_state",read_only=true,
converter=f.from_only(function(g)
return({[0]="standby",[1]="opening",[2]="closing"})[tonumber(g)]
end),
emit=j.adcbziWorkState()})o.datapoints[#o.datapoints+1]=k.dp_numeric(10,{name="adcbzi_total_time",read_only=true,emit=j.adcbziTotalTime()})o.datapoints[#o.datapoints+1]=k.dp_numeric(11,{name="adcbzi_situation_set",converter=f.lookup_from_to{fully_open=0,fully_close=1},emit=j.adcbziSituationSet()})o.datapoints[#o.datapoints+1]=k.dp_numeric(12,{name="adcbzi_fault",read_only=true,
converter=f.from_only(function(g)return tonumber(g)==0 and"none"or nil end),
emit=j.adcbziFault()})v(o,13)o.datapoints[#o.datapoints+1]=k.dp_numeric(101,{name="adcbzi_charging_status",read_only=true,
converter=f.from_only(function(g)
return({[0]="none",[1]="uncharged",[2]="charging",[3]="charged"})[tonumber(g)]
end),
emit=j.adcbziChargingStatus()})for ae,aj in ipairs{"adcbzi_custom_week_prog_one","adcbzi_custom_week_prog_two","adcbzi_custom_week_prog_three","adcbzi_custom_week_prog_four"}do
local ag=({j.adcbziCustomWeekProgOne,j.adcbziCustomWeekProgTwo,j.adcbziCustomWeekProgThree,j.adcbziCustomWeekProgFour})[ae]o.datapoints[#o.datapoints+1]=k.dp_string(102+ae,{name=aj,emit=ag()})end
o.datapoints[#o.datapoints+1]=k.dp_illuminance(107,{read_only=true,emit=j.illuminance()})for _,C in ipairs{{108,"adcbzi_open_threshold",j.adcbziOpenThreshold},{109,"adcbzi_close_threshold",j.adcbziCloseThreshold},{110,"adcbzi_curtain_status",j.adcbziCurtainStatus},{111,"adcbzi_factory_test",j.adcbziFactoryTest,true},{112,"adcbzi_total_distance",j.adcbziTotalDistance,true}}do
o.datapoints[#o.datapoints+1]=k.dp_numeric(C[1],{name=C[2],read_only=C[4],emit=C[3]()})end
e(o,y("TS030F",{"_TZ3210_sxtfesc6","_TZ3210_rundhkxp"}))local P=n"covers-wave10-manhot-bl82-tyz1"P.respond_to_mcu_version_response=true
p(P,1)h(P,2)h(P,3,{name="position_report",read_only=true})P.datapoints[#P.datapoints+1]=k.dp_enum(5,{name="bl_tyz_motor_direction",converter=f.lookup_from_to{normal=0,reversed=1},emit=j.blTyzMotorDirection()})v(P,13)P.datapoints[#P.datapoints+1]=k.dp_binary(6,{name="bl_tyz_auto_power",converter=f.lookup_from_to{ON=true,OFF=false},emit=j.blTyzAutoPower()})e(P,y("TS0601",{"_TZE284_7qc2wlqr","_TZE2841000000_7qc2wlqr"}))local S=n"covers-wave10-moes-zs-sr-euc"p(S,1)h(S,2,{overflow_guard=true,reverse_from=false})S.datapoints[#S.datapoints+1]=k.dp_enum(3,{name="zs_sr_calibration",converter=f.lookup_from_to{START=0,END=1},emit=j.zsSrCalibration()})S.datapoints[#S.datapoints+1]=k.dp_enum(8,{name="zs_sr_motor_steering",converter=f.lookup_from_to{FORWARD=0,BACKWARD=1},emit=j.zsSrMotorSteering()})e(S,y("TS0601",{"_TZE204_srmahpwl"}))local D=n"covers-wave10-moes-zc-lp01"D.datapoints[#D.datapoints+1]=k.dp_numeric(102,{name="cover_state",command_id=k.SEND_DATA,converter=K({open=0,stop=2,close=1},{open=1,stop=2,close=0}),emit=j.shade_state()})h(D,104,{command_id=k.SEND_DATA})v(D,4)D.datapoints[#D.datapoints+1]=k.dp_numeric(105,{name="zc_lp_charging",read_only=true,
converter=f.from_only(function(g)
return tonumber(g)==1 and"charging"or"not_charging"
end),
emit=j.zcLpCharging()})D.datapoints[#D.datapoints+1]=k.dp_numeric(106,{name="zc_lp_automatic_mode",command_id=k.SEND_DATA,converter=f.lookup_from_to{ON=1,OFF=0},emit=j.zcLpAutomaticMode()})D.datapoints[#D.datapoints+1]=k.dp_enum(110,{name="zc_lp_slow_mode",command_id=k.SEND_DATA,converter=f.lookup_from_to{ON=1,OFF=0},emit=j.zcLpSlowMode()})D.datapoints[#D.datapoints+1]=k.dp_numeric(112,{name="zc_lp_button_position",command_id=k.SEND_DATA,converter=f.lookup_from_to{UP=1,DOWN=0},emit=j.zcLpButtonPosition()})e(D,y("TS0601",{"_TZ3210_5rta89nj"}))local z=n"covers-wave10-moes-fwjzceh18a001"z.mcu_version_request_on_configure=true
z.query_on_configure=false
z.query_on_announce=false
z.refresh_state=false
z.refresh_state_query=false
z.time_start="off"p(z,1)
z.datapoints[1].from_device=function(g)
return({[0]="open",[1]="partially open",[2]="closed",[3]="partially open"})[g]
end
h(z,9)h(z,8,{name="position_report",read_only=true})z.datapoints[#z.datapoints+1]=k.dp_enum(11,{name="fwjz_motor_direction",converter=f.lookup_from_to{normal=0,reversed=1},receive_datatypes={4,3},
from_device=function(g)
if type(g)=="string"then return g=="back"and"reversed"or"normal"end
return({[0]="normal",[1]="reversed"})[g]
end,
emit=j.fwjzMotorDirection()})z.datapoints[#z.datapoints+1]=k.dp_raw(13,{name="battery",read_only=true,
converter=f.from_only(function(g)
if type(g)~="string"or #g<4 then return nil end
local a,b,c,d=string.byte(g,1,4)return(((a*256)+b)*256+c)*256+d
end),
emit=j.battery()})z.datapoints[#z.datapoints+1]=k.dp_enum(16,{name="fwjz_cover_limit",converter=f.lookup_from_to{set_up=0,set_down=1,delete_up=2,delete_down=3,delete_both=4},emit=j.fwjzCoverLimit()})e(z,y("TS0601",{"_TZE284_qoi1aqxg"}))local i=n"covers-wave10-tuya-ts0301-cover-two"p(i,1)i.datapoints[#i.datapoints+1]=k.dp_enum(3,{name="ts_cover_two_motor_state",read_only=true,converter=w({opening=0,closing=1,stopped=2},{opening=0,closing=1,stopped=2}),emit=j.tsCoverTwoMotorState()})i.datapoints[#i.datapoints+1]=k.dp_enum(7,{name="ts_cover_two_slow_mode",converter=f.lookup_from_to{ON=1,OFF=0},emit=j.tsCoverTwoSlowMode()})h(i,9)h(i,8,{name="position_report",read_only=true})i.datapoints[#i.datapoints+1]=k.dp_enum(11,{name="ts_cover_two_motor_direction",converter=f.lookup_from_to{normal=0,reversed=1},emit=j.tsCoverTwoMotorDirection()})v(i,13)i.datapoints[#i.datapoints+1]=k.dp_enum(15,{name="ts_cover_two_cover_type",converter=f.lookup_from_to{roman_pole=0,roller_blind=1,canopy_curtain=2,roman_blind=3,honeycomb_curtain=4},emit=j.tsCoverTwoCoverType()})i.datapoints[#i.datapoints+1]=k.dp_enum(16,{name="ts_cover_two_cover_limit",converter=f.lookup_from_to{set_up=0,set_down=1,delete_up=2,delete_down=3,delete_both=4},emit=j.tsCoverTwoCoverLimit()})i.datapoints[#i.datapoints+1]=k.dp_numeric(19,{name="ts_cover_two_favorite_position",emit=j.tsCoverTwoFavoritePosition()})i.datapoints[#i.datapoints+1]=k.dp_enum(20,{name="ts_cover_two_click_control",converter=f.lookup_from_to{up=0,down=1},emit=j.tsCoverTwoClickControl()})e(i,y("TS0301",{"_TZE210_xgzzuerd"}))local O=n"covers-wave10-xenon-x7726"p(O,1)h(O,2)h(O,3,{name="position_report",read_only=true})O.datapoints[#O.datapoints+1]=k.dp_enum(102,{name="x_seven_calibration",converter=f.lookup_from_to{start=0,finish=1},emit=j.xSevenCalibration()})O.datapoints[#O.datapoints+1]=k.dp_numeric(103,{name="temperature",read_only=true,emit=j.temperature"C"})e(O,y("TS0601",{"_TZE284_hbjwgkdh"}))local N=n"covers-wave10-zemismart-zn-usc1u-ht"p(N,1)h(N,2)N.datapoints[#N.datapoints+1]=k.dp_enum(8,{name="zn_usc_motor_steering",converter=s("FORWARD","BACKWARD"),emit=j.znUscMotorSteering()})N.datapoints[#N.datapoints+1]=k.dp_numeric(10,{name="zn_usc_calibration_time",emit=j.znUscCalibrationTime()})e(N,y("TS0601",{"_TZE204_mpg22jc1"}))local x=n"covers-wave10-zemismart-zmp1"x.datapoints[#x.datapoints+1]=k.dp_enum(1,{name="cover_state",converter=K({open=0,stop=1,close=2},{open=2,stop=1,close=0}),emit=j.shade_state()})h(x,2)h(x,3,{name="position_report",read_only=true})x.datapoints[#x.datapoints+1]=k.dp_enum(5,{name="zmp_one_motor_direction",converter=f.lookup_from_to{normal=0,reversed=1},emit=j.zmpOneMotorDirection()})x.datapoints[#x.datapoints+1]=k.dp_enum(7,{name="zmp_one_motor_state",read_only=true,converter=w({opening=0,closing=1},{opening=1,closing=0}),emit=j.zmpOneMotorState()})v(x,13)e(x,y("TS0601",{"_TZE284_6hrnp30w"}))local t=n"covers-zemismart-zn2s-usc1u"t.initial_custom_state_query=false
t.time_start="off"t.mcu_version_request_on_configure=true
p(t,1)h(t,2)t.datapoints[#t.datapoints+1]=k.dp_enum(8,{name="zn2s_motor_direction",emit=j.zn2sMotorDirection(),converter=s("normal","reversed")})t.datapoints[#t.datapoints+1]=k.dp_numeric(10,{name="zn2s_calibration_time",emit=j.zn2sCalibrationTime()})for _,C in ipairs(t.datapoints)do
if not C.read_only then C.transaction=1 end
end
e(t,y("TS0601",{"_TZE28C1000000_19jwhi8c"}))
local function R(g)
if type(g)=="number"and g>=0 and g<=100 then
return 100-g
end
end
local function E(g,_,V)
if V.datatype==k.DP_TYPE_VALUE then return R(g)end
end
local ab={profile="covers-lm35e",query_on_configure=true,query_on_announce=false,initial_custom_state_query=false,time_start="off",datapoints={k.dp_enum(1,{name="cover_state",converter=F(),write_only=true}),k.dp_enum(3,{name="lm35e_motor_state",read_only=true,field=false,converter=w{opening=0,closing=1,stopped=2},emit=j.lm35eMotorState and j.lm35eMotorState()}),k.dp_numeric(8,{name="cover_position_report",read_only=true,field=false,from_device=E,emit=j.shade_level()}),k.dp_numeric(8,{name="window_shade_state",read_only=true,field=false,
from_device=function(g,q,V)
local H=E(g,q,V)if H==nil then return nil end
if H==0 then return"closed"end
if H==100 then return"open"end
return"partially open"
end,
emit=j.shade_state()}),k.dp_numeric(9,{name="cover_position",write_only=true,to_device=R}),k.dp_enum(11,{name="lm35e_motor_direction",field=false,suppress_optimistic_state=true,converter=s("normal","reversed"),emit=j.lm35eMotorDirection and j.lm35eMotorDirection()}),k.dp_enum(16,{name="lm35e_cover_limit",field=false,suppress_optimistic_state=true,converter=f.lookup_from_to{set_up=0,set_down=1},emit=j.lm35eCoverLimit and j.lm35eCoverLimit()})}}e(ab,y("TS0601",{"_TZE284_n4ekmbve"}))ac.attach_reporting_capabilities(L,{{1,"rpt-thj"}})return{id="ef00.covers.wave10",registrations=L}
