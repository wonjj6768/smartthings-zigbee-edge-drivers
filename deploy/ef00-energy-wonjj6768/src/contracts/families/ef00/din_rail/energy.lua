local d,c,h,bc=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00_din_rail"local aD,e=h.definition_registry()local f,j,l,F,be,bd,av,k,n=d.converter,bc.emit_metric_bundle,bc.circuit_breaker_faults_converter,bc.BREAKER_EVENT_LOOKUP,c.voltage(),c.current(),c.power(),{ignore=0,alarm=1,trip=2},{closed=0,alarm=1,trip=2}



local C={profile="din-rail-switch-power-energy-voltage-current-din1",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant1(6,{emit=j{voltage=true,current=true}}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_numeric(101,{name="total_energy",scale=100,read_only=true,emit=c.din1TotalEnergy()}),d.dp_energy(102,{name="produced_energy",scale=100,emit=c.producedEnergyDin()}),d.dp_power(103,{scale=1,emit=c.power()}),d.dp_ac_frequency(105,{scale=100,read_only=true,emit=c.din1AcFrequency()}),d.dp_numeric(109,{name="energy_reactive",scale=100,read_only=true,emit=c.din1EnergyReactive()}),d.dp_numeric(110,{name="power_reactive",emit=c.reactivePowerDin1()}),d.dp_power_factor(111,{scale=10,read_only=true,emit=c.din1PowerFactor()}),d.dp_numeric(9,{name="faults",read_only=true,emit=c.din1Faults(),converter=l}),d.dp_raw(17,{name="alarm_set_1"}),d.dp_raw(18,{name="alarm_set_2"})}e(C,h.create_fingerprints("TS0601",{"_TZE200_bkkmqmyo","_TZE200_eaac7dkw","_TZE204_bkkmqmyo"}))e(C,{h.create_fingerprint("Hiking","DDS238-2"),h.create_fingerprint("Tuya","RC-MCB")})local D={profile="din-rail-switch-power-energy-voltage-current-din2",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_numeric(3,{name="monthly_energy"}),d.dp_numeric(4,{name="daily_energy"}),d.dp_phase_variant2(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_enum(10,{name="fault",read_only=true,emit=c.din2Fault(),converter=f.from_only(f.lookup_value{[0]="clear",[1]="over_current_threshold",[2]="over_power_threshold",[4]="over_voltage_threshold",[8]="wrong_frequency_threshold"})}),d.dp_raw(11,{name="frozen"}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_threshold(17,{}),d.dp_string(18,{name="meter_id",read_only=true,emit=c.din2MeterId()}),d.dp_on_off(20,{name="clear_fault",emit=c.clearFaultDin2(),converter=f.lookup_from_to{on=true,off=false}}),d.dp_numeric(21,{name="forward_energy_t1"}),d.dp_numeric(22,{name="forward_energy_t2"}),d.dp_numeric(23,{name="forward_energy_t3"}),d.dp_numeric(24,{name="forward_energy_t4"})}e(D,h.create_fingerprints("TS0601",{"_TZE200_lsanae15","_TZE204_l6llgoxq","_TZE204_lsanae15"}))e(D,{h.create_fingerprint("MatSee Plus","DAC2161C")})local E={profile="din-rail-switch-power-energy-voltage-current-din3",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_energy(2,{name="produced_energy",scale=100,emit=c.producedEnergyDin()}),d.dp_numeric(3,{name="monthly_energy"}),d.dp_numeric(4,{name="daily_energy"}),d.dp_phase_variant2(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_enum(10,{name="fault",read_only=true,emit=c.din3Fault(),converter=f.from_only(f.lookup_value{[0]="clear",[1]="over_current_threshold",[2]="over_power_threshold",[4]="over_voltage_threshold",[8]="wrong_frequency_threshold"})}),d.dp_raw(11,{name="frozen"}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_threshold(17,{}),d.dp_string(18,{name="meter_id",read_only=true,emit=c.din3MeterId()}),d.dp_on_off(20,{name="clear_fault",emit=c.clearFaultDin3(),converter=f.lookup_from_to{on=true,off=false}}),d.dp_numeric(21,{name="forward_energy_t1"}),d.dp_numeric(22,{name="forward_energy_t2"}),d.dp_numeric(23,{name="forward_energy_t3"}),d.dp_numeric(24,{name="forward_energy_t4"})}e(E,h.create_fingerprints("TS0601",{"_TZE200_rhblgy0z","_TZE204_rhblgy0z"}))e(E,{h.create_fingerprint("XOCA","DAC2161C")})local Q={package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_on_off(16,{name="switch",emit=c.switch()})}e(Q,h.create_fingerprints("TS0601",{"_TZE200_byzdayie","_TZE200_ewxhg6o9","_TZE200_fsb6zw01"}))local ab={profile="din-rail-switch-power-energy-voltage-current-din4",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_numeric(9,{name="faults",read_only=true,emit=c.din4Faults(),converter=l}),d.dp_binary(12,{name="clear_energy",emit=c.din4ClearEnergy(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_numeric(15,{name="leakage",read_only=true,emit=c.din4Leakage()}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_numeric(102,{name="reclosing_allowed_times",emit=c.din4ReclosingTimes()}),d.dp_temperature(103,{name="temperature",scale=1,read_only=true,emit=c.din4Temperature()}),d.dp_binary(104,{name="reclosing_enable",emit=c.din4ReclosingEnable(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_numeric(105,{name="timer",emit=c.din4Timer()}),d.dp_enum(127,{name="status",read_only=true,emit=c.din4Status(),converter=f.from_only(f.lookup_value{[0]="standby",[1]="active"})}),d.dp_power_on_behavior(134,{emit=c.din4PowerOnBehavior()})}e(ab,h.create_fingerprints("TS0601",{"_TZE200_abatw3kj","_TZE204_4bjixefp","_TZE204_fhvdgeuh"}))local P={profile="din-rail-switch-power-energy-voltage-current-leakage-protector",package_group="energy",query_on_configure=true,named_datapoints=true,datapoints={d.dp_on_off(1,{name="switch",component="main",emit=c.switch()}),d.dp_energy(17,{emit=c.energy(),scale=100}),d.dp_current(18,{emit=c.current(),scale=100}),d.dp_power(19,{emit=c.power(),scale=10}),d.dp_voltage(20,{emit=c.voltage(),scale=10}),d.dp_numeric(9,{name="faults",read_only=true,emit=c.smkg2knlFaults(),converter=l}),d.dp_numeric(41,{name="leakage_threshold",emit=c.leakageThresholdProtector100ma()}),d.dp_numeric(42,{name="over_voltage_threshold",emit=c.smkg2knlOverVoltageThreshold()}),d.dp_numeric(43,{name="under_voltage_threshold",emit=c.smkg2knlUnderVoltageThreshold()}),d.dp_numeric(44,{name="over_current_threshold",emit=c.smkg2knlOverCurrentThreshold()}),d.dp_numeric(45,{name="temperature_threshold",emit=c.smkg2knlTemperatureThreshold()}),d.dp_temperature(47,{name="temperature",scale=1,read_only=true,emit=c.temperature()}),d.dp_numeric(53,{name="leakage_current",emit=c.leakageCurrentProtector()})}}e(P,h.create_fingerprints("TS0601",{"_TZE284_5m4nchbm"}))local ar=c.zjsbl7Trip()local m={profile="din-rail-switch-power-energy-voltage-current-rcbo",package_group="energy",capability_commands={{capability_id="concertmirror08464.zjsbl7ClearData",command_name="clearData",mapping_name="clear_device_data",value=true},{capability_id="concertmirror08464.zjsbl7Trip",command_name="clearTrip",mapping_name="clear_trip",value=true}},datapoints={d.dp_on_off(1,{name="switch",emit=c.switch(),
handler=function(g,i)
if i==true then
g:set_field("trip","clear",{persist=true})g:emit_event(ar(g,"clear"))end
end
}),d.dp_numeric(9,{name="countdown_timer",emit=c.rcboCountdownTimer()}),d.dp_enum(26,{name="alarm",read_only=true,emit=c.rcboAlarm(),converter=f.from_only(f.lookup_value{[0]="clear",[1]="over_voltage_threshold",[2]="under_voltage_threshold",[4]="over_current_threshold",[8]="over_temperature_threshold",[10]="over_leakage_current_threshold",[16]="trip_test",[128]="safety_lock"})}),d.dp_power_on_behavior(27,{name="power_on_behavior",command_id=4,emit=c.rcboPowerOnBehavior(),converter=f.lookup_from_to{off=0,on=1,previous=2}}),d.dp_child_lock(29,{name="child_lock",emit=c.rcboChildLock(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_raw(101,{name="voltage",read_only=true,converter=f.raw_uint_be(10,{length=2}),emit=be}),d.dp_raw(102,{name="current",read_only=true,converter=f.raw_uint_be(1000,{start=2,length=2}),emit=bd}),d.dp_raw(103,{name="power",read_only=true,converter=f.raw_uint_be(10,{start=2,length=2}),emit=av}),d.dp_temperature(105,{name="temperature",scale=1,read_only=true,emit=c.temperature()}),d.dp_energy(113,{emit=c.energy(),scale=100,read_only=true,
from_device=function(i,_,s)return(s and s.int_value or i)/100 end
}),d.dp_string(114,{name="meter_number",read_only=true,emit=c.zjsbl7MeterNumber(),
from_device=function(i)return i:match"^%s*(.-)%s*$"end
}),d.dp_binary(115,{name="clear_device_data",write_only=true,command_id=4}),d.dp_binary(116,{name="trip",read_only=true,persist=true,emit=ar,converter=f.from_only(f.lookup_value{[true]="trip",[false]="clear"})}),d.dp_binary(116,{name="clear_trip",write_only=true,command_id=4}),d.dp_raw(118,{name="voltage_rms",read_only=true,converter=f.raw_uint_be(10,{length=2}),emit=c.zjsbl7VoltageRms()}),d.dp_raw(119,{name="current_average",read_only=true,converter=f.raw_uint_be(1000,{start=2,length=2}),emit=c.rcboCurrentAverage()})}}for phase=1,3 do
local bE=3*phase+2
local bz=f.raw_uint_be(10,{start=bE,length=2}).from
m.datapoints[#m.datapoints+1]=d.dp_raw(103,{name="power_l"..phase,component="l"..phase,read_only=true,emit=av,
from_device=function(i)
if #i>=bE+1 then return bz(i)end
end
})end
for _,bD in ipairs{{109,{{"self_test_auto_days",c.zjsbl7SelfTestAutoDays(),1,1,0},{"self_test_auto_hours",c.zjsbl7SelfTestAutoHours(),1,1,0},{"self_test_auto",c.zjsbl7SelfTestAuto(),1,"flag","off"},{"over_leakage_current_threshold",c.zjsbl7OverLeakageThreshold(),2,1,30,10,100},{"over_leakage_current_trip",c.zjsbl7OverLeakageTrip(),1,"flag","off",true},{"over_leakage_current_alarm",c.zjsbl7OverLeakageAlarm(),1,"flag","off",true},{"self_test",c.zjsbl7SelfTest(),1,"test","clear"}}},{110,{{"over_voltage_threshold",c.zjsbl7OverVoltageThreshold(),2,10,280,200,300},{"over_voltage_trip",c.zjsbl7OverVoltageTrip(),1,"flag","off",true},{"over_voltage_alarm",c.zjsbl7OverVoltageAlarm(),1,"flag","off",true},{"under_voltage_threshold",c.zjsbl7UnderVoltageThreshold(),2,10,150,100,215},{"under_voltage_trip",c.zjsbl7UnderVoltageTrip(),1,"flag","off",true},{"under_voltage_alarm",c.zjsbl7UnderVoltageAlarm(),1,"flag","off",true}}},{111,{{"over_current_threshold",c.zjsbl7OverCurrentThreshold(),3,1000,63,1,100},{"over_current_trip",c.zjsbl7OverCurrentTrip(),1,"flag","off",true},{"over_current_alarm",c.zjsbl7OverCurrentAlarm(),1,"flag","off",true}}},{112,{{"over_temperature_threshold",c.zjsbl7OverTempThreshold(),1,"signed",80,30,100},{"over_temperature_trip",c.zjsbl7OverTempTrip(),1,"flag","off",true},{"over_temperature_alarm",c.zjsbl7OverTempAlarm(),1,"flag","off",true}}}}do
local dp,bh,bi=bD[1],bD[2],">!1"for _,field in ipairs(bh)do bi=bi.."I"..field[3]end
local bl=1
for _,field in ipairs(bh)do
local G,bn=field[4],field[6]~=nil
local bz=f.raw_uint_be(type(G)=="number"and G or 1,{start=bl,length=field[3]}).from
m.datapoints[#m.datapoints+1]=d.dp_raw(dp,{name=field[1],emit=field[2],read_only=not bn,persist=true,command_id=4,suppress_optimistic_state=true,
from_device=function(i)
i=bz(i)if i==nil then return nil end
if G=="flag"then return i~=0 and"on"or"off"end
if G=="test"then return i~=0 and"test"or"clear"end
if G=="signed"and i>127 then return 128-i end
return i
end,
to_device=bn and function(i,g)
if G=="flag"then
if i~="on"and i~="off"then return nil end
elseif type(i)~="number"or i%1~=0 or i<field[6]or i>field[7]then
return nil
end
local bx={}for bO,W in ipairs(bh)do
local x=W==field and i or g:get_field(W[1])if x==nil then x=W[5]end
if W[4]=="test"then x=0
elseif W[4]=="flag"then x=x=="on"and 1 or 0
elseif W[4]=="signed"then x=x<0 and 128-x or x
else x=math.floor(x*W[4]+0.5)end
bx[bO]=x
end
return string.pack(bi,table.unpack(bx))
end or nil
})bl=bl+field[3]end
end
e(m,{h.create_fingerprint("_TZE200_hkdl5fmv","TS0601"),h.create_fingerprint("_TZE284_hkdl5fmv","TS0601"),h.create_fingerprint("HOCH","ZJSBL7-100Z"),h.create_fingerprint("WDYK","ZJSBL7-100Z")})local ax=j{voltage=true,current=true}
local function az(g,i,aw,U)
if type(i)~="table"then return nil end
local q=ax(g,i,aw,U)or{}if i.power~=nil then
local ak=av(g,i.power)if ak[1]~=nil then
for _,bs in ipairs(ak)do q[#q+1]=bs end
else
q[#q+1]=ak
end
end
return #q>0 and q or nil
end
local X={profile="din-rail-switch-power-energy-voltage-current-toqjzt",package_group="energy",query_on_configure=true,respond_to_mcu_version_response=true,default_power_poll_interval_seconds=10,d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{emit=az}),d.dp_numeric(13,{name="test1"}),d.dp_numeric(15,{name="leakage_current",emit=c.leakageCurrentToqJzt()}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_ac_frequency(32,{name="ac_frequency",
converter=f.from_only(function(i)return i>100 and i/100 or i end),
read_only=true,emit=c.toqjztAcFrequencyV2()}),d.dp_power_factor(50,{name="power_factor",converter=f.signed_number_pair(1),read_only=true,emit=c.toqjztPowerFactorV2()}),d.dp_enum(102,{name="over_voltage_setting",emit=c.toqjztOverVoltageSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(103,{name="under_voltage_setting",emit=c.toqjztUnderVoltageSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(104,{name="over_current_setting",emit=c.toqjztOverCurrentSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(105,{name="over_power_setting",emit=c.toqjztOverPowerSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(107,{name="temperature_setting",emit=c.toqjztTemperatureSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(108,{name="control_mode",emit=c.toqjztControlMode(),converter=f.lookup_from_to{local_lock=0,local_mode=1,remote_mode=2,full_control=3}}),d.dp_enum(110,{name="event",read_only=true,emit=c.toqjztEvent(),converter=f.from_only(f.lookup_value(F))}),d.dp_numeric(114,{name="over_current_threshold",emit=c.toqjztOverCurrentThreshold()}),d.dp_numeric(115,{name="over_voltage_threshold",emit=c.toqjztOverVoltageThreshold()}),d.dp_numeric(116,{name="under_voltage_threshold",emit=c.toqjztUnderVoltageThreshold()}),d.dp_temperature(118,{name="temperature_threshold",converter=f.signed_number_pair(10),signed=true,emit=c.toqjztTemperatureThreshold()}),d.dp_numeric(119,{name="over_power_threshold",emit=c.toqjztOverPowerThreshold()}),d.dp_numeric(125,{name="test5"}),d.dp_temperature(131,{name="temperature",converter=f.signed_number_pair(10),signed=true,read_only=true,emit=c.temperature()})}e(X,{h.create_fingerprint("_TZE284_6ocnqlhn","TS0601")})local ap={profile="din-rail-switch-power-energy-voltage-current-towsmr1",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_numeric(15,{name="leakage_current",read_only=true,emit=c.towsmr1LeakageCurrent()}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_enum(102,{name="over_voltage_setting",emit=c.towsmr1OverVoltageSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(103,{name="under_voltage_setting",emit=c.towsmr1UnderVoltageSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(104,{name="over_current_setting",emit=c.towsmr1OverCurrentSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(105,{name="over_power_setting",emit=c.towsmr1OverPowerSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(107,{name="temperature_setting",emit=c.towsmr1TemperatureSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(108,{name="leakage_setting",emit=c.towsmr1LeakageSetting(),converter=f.lookup_from_to(k)}),d.dp_enum(110,{name="event",read_only=true,emit=c.towsmr1Event(),converter=f.from_only(f.lookup_value(F))}),d.dp_on_off(112,{name="auto_reclosing",emit=c.towsmr1AutoReclosing(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_on_off(113,{name="restore_default",emit=c.towsmr1RestoreDefault(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_numeric(114,{name="over_current_threshold",emit=c.towsmr1OverCurrentThreshold()}),d.dp_numeric(115,{name="over_voltage_threshold",emit=c.towsmr1OverVoltageThreshold()}),d.dp_numeric(116,{name="under_voltage_threshold",emit=c.towsmr1UnderVoltageThreshold()}),d.dp_numeric(117,{name="leakage_threshold",emit=c.towsmr1LeakageThreshold()}),d.dp_temperature(118,{name="temperature_threshold",scale=10,emit=c.towsmr1TemperatureThreshold()}),d.dp_numeric(119,{name="over_power_threshold",emit=c.towsmr1OverPowerThreshold()}),d.dp_temperature(131,{name="temperature",scale=10,read_only=true,emit=c.temperature()}),d.dp_on_off(143,{name="overcurrent_recloser",emit=c.towsmr1OvercurrentRecloser(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_on_off(144,{name="leakage_recloser",emit=c.towsmr1LeakageRecloser(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_on_off(145,{name="overpower_recloser",emit=c.towsmr1OverpowerRecloser(),converter=f.lookup_from_to{off=false,on=true}})}
local function aW(i,_,aw)
if type(i)~="number"then return end
if aw and(aw.datatype==2 or aw.datatype==5)and aw.length==4 then
return aw.signed_value
end
return i
end
local function p(dp,name,bs,aC,aX)
aX=aX or 1
return d.dp_numeric(dp,{name=name,emit=bs,read_only=aC==false,signed=dp==118,
from_device=function(i,g,aw)
local bw=aW(i,g,aw)if bw~=nil then return bw/aX end
end,
to_device=aC~=false and function(i)
if type(i)~="number"or i~=i or i==math.huge or i==-math.huge then return end
if aC and(i<aC[1]or i>aC[2])then return end
return i*aX
end or nil
})
end
local aH=c.temperature()
local function am(g,i)
if type(i)=="number"and i>=-460 and i<=10000 then
return aH(g,i)end
end
local al,ay,aM,aN,aU,u,t,O=require"st.zigbee.zcl.clusters".Basic,"towsmr1:native_sw_build_id","towsmr1:app_version","towsmr1:firmware_id","towsmr1:custom_firmware_id","towsmr1:native_probe",{persist=true},{persist=false}

local function z(g)
local i=g:get_field(ay)return type(i)=="string"and i~=""
end
local function towsmr_version(i)
return string.format("%d.%d.%d",i>>6,(i&48)>>4,i&15)
end
local function T(g,i,bJ)
g:set_field(aN,i,t)g:set_field(aU,bJ,t)
end
local function w(g,o)
if g:get_field(u)~=o then return end
g:set_field(u,nil,O)if o.timer then g.thread:cancel_timer(o.timer)end
if not z(g)then
return d.send_raw(g,16,"\x02\x00")end
end
local function aL(_,g)
local V=g:get_field(u)if V then
g:set_field(u,nil,O)if V.timer then g.thread:cancel_timer(V.timer)end
end
d.send_magic_packet(g)d.send_state_request(g)if z(g)then return end
local o={}g:set_field(u,o,O)
o.timer=g.thread:call_with_delay(10,function()
if g:get_field(u)==o then
o.timer=nil
w(g,o)end
end,"TOWSMR1 native firmware read timeout")
local bS=pcall(g.send,g,al.attributes.SWBuildID:read(g))if not bS then w(g,o)end
end
local function at(g,rx)
local aP,aQ=rx.address_header,rx.body
local I=aQ and aQ.zcl_header
if not aP or not I or aP.src_endpoint.value~=1 then return end
if I.frame_ctrl:is_mfg_specific_set()or not I.frame_ctrl:is_direction_set()then return end
local bq,aq,ao=aP.cluster.value,I.cmd.value,aQ.zcl_body
if bq==0 and not I.frame_ctrl:is_cluster_specific_set()then
local o=g:get_field(u)if(aq==1 or aq==10)and type(ao.attr_records)=="table"then
local af=false
for _,v in ipairs(ao.attr_records)do
local id,br,bL,i=v.attr_id.value,not v.status or v.status.value==0,v.data_type and v.data_type.value,v.data and v.data.value



if id==1 and br and bL==32 and type(i)=="number"then
g:set_field(aM,i,t)elseif id==16384 then
af=true
if br and bL==66 and type(i)=="string"and i~=""then
g:set_field(ay,i,t)T(g,i,false)end
end
end
if o and((aq==1 and(af or #ao.attr_records==0))or(af and z(g)))then
w(g,o)end
elseif aq==11 and o and ao.cmd and ao.cmd.value==0
and ao.status and ao.status.value~=0 then
w(g,o)end
elseif bq==61184 and I.frame_ctrl:is_cluster_specific_set()and aq==17 then
local aR=ao.body_bytes
if type(aR)~="string"or #aR~=3 or z(g)then return end
local bp,bQ=g:get_field(aM),aR:byte(3)if type(bp)=="number"and bp~=0 and bQ~=0 then
T(g,"Zigbee module: "..towsmr_version(bp)..", MCU module: "..towsmr_version(bQ),true)end
end
end
local function R(g,G,M)
local bF=os.time()if G=="1970"then return d.send_time(g,bF,bF+M*3600)end
if G=="2000"then return d.send_time_with_offset(g,946684800,bF,bF+M*3600)end
return false
end
local aY,aT,aZ=f.lookup_from_to{ignore=0,alarm=1,trip=2},f.lookup_from_to{off=false,on=true},f.from_only(f.lookup_value(F))
local function N(bH,bm,q,aK,bG)
local function r(name)return bm.."_"..name end
local H,K=r"time_start",r"time_zone"
local function aJ(dp,name)
return d.dp_enum(dp,{name=r(name),converter=aY,emit=q[name]})
end
local function aB(dp,name)
return d.dp_on_off(dp,{name=r(name),converter=aT,emit=q[name]})
end
return{profile=bH,package_group="energy",default_power_poll_interval_seconds=10,configure=aL,magic_packet=false,query_on_configure=false,mcu_version_request_on_configure=false,query_on_announce=false,refresh_state_query=true,time_start="off",
time_handler=function(g)
return R(g,g:get_field(H)or"off",g:get_field(K)or 0)
end,
protocol_writers={
[r"time_start"]=function(g,G)
if G~="off"and G~="1970"and G~="2000"then return false end
if G~="off"and not R(g,G,g:get_field(K)or 0)then return false end
g:set_field(H,G,t)return true
end,
[r"time_zone"]=function(g,M)
if type(M)~="number"or M~=M or M<-12 or M>14 or M*4~=math.floor(M*4)then return false end
local G=g:get_field(H)or"off"if G~="off"and not R(g,G,M)then return false end
g:set_field(K,M,t)return true
end
},
runtime_start=function(g)
g:emit_component_event({id="main"},q.time_start(g,g:get_field(H)or"off"))g:emit_component_event({id="main"},q.time_zone(g,g:get_field(K)or 0))
end,
force_time_updates=false,respond_to_mcu_version_response=false,zigbee_message_handler=at,p(1,"energy",c.energy(),false,100),d.dp_phase_variant2(6,{read_only=true,emit=j{voltage=true,current=true,power=true}}),p(15,r"leakage_current",q.leakage_current,false),d.dp_on_off(16,{name="switch",emit=c.switch()}),aJ(102,"over_voltage_setting"),aJ(103,"under_voltage_setting"),aJ(104,"over_current_setting"),aJ(105,"over_power_setting"),aJ(107,"temperature_setting"),aJ(108,"leakage_setting"),d.dp_enum(110,{name=r"event",read_only=true,converter=aZ,emit=q.event}),aB(112,"auto_reclosing"),aB(113,"restore_default"),p(114,r"over_current_threshold",q.over_current_threshold,aK and{1,aK}or nil),p(115,r"over_voltage_threshold",q.over_voltage_threshold,{240,295}),p(116,r"under_voltage_threshold",q.under_voltage_threshold,{145,220}),p(117,r"leakage_threshold",q.leakage_threshold,bG and{30,100}or nil),p(118,r"temperature_threshold",q.temperature_threshold,{-25,100},10),p(119,r"over_power_threshold",q.over_power_threshold,{5,25000}),p(131,"temperature",am,false,10),aB(143,"overcurrent_recloser"),aB(144,"leakage_recloser"),aB(145,"overpower_recloser")}
end
local Y=N("energy-towsmr1-20ac","towsmr20ac",{leakage_current=c.towsmr20AcLeakageCurrent(),event=c.towsmr20AcEvent(),time_start=c.towsmr20AcTimeStart(),time_zone=c.towsmr20AcTimeZone(),over_voltage_setting=c.towsmr20AcOverVoltageSetting(),over_voltage_threshold=c.towsmr20AcOverVoltageThreshold(),under_voltage_setting=c.towsmr20AcUnderVoltageSetting(),under_voltage_threshold=c.towsmr20AcUnderVoltageThreshold(),over_current_setting=c.towsmr20AcOverCurrentSetting(),over_current_threshold=c.towsmr20AcOverCurrentThreshold(),over_power_setting=c.towsmr20AcOverPowerSetting(),over_power_threshold=c.towsmr20AcOverPowerThreshold(),temperature_setting=c.towsmr20AcTemperatureSetting(),temperature_threshold=c.towsmr20AcTemperatureThreshold(),leakage_setting=c.towsmr20AcLeakageSetting(),leakage_threshold=c.towsmr20AcLeakageThreshold(),auto_reclosing=c.towsmr20AcAutoReclosing(),restore_default=c.towsmr20AcRestoreDefault(),overcurrent_recloser=c.towsmr20AcOvercurrentRecloser(),leakage_recloser=c.towsmr20AcLeakageRecloser(),overpower_recloser=c.towsmr20AcOverpowerRecloser()},20,true)e(Y,h.create_fingerprints("TS0601",{"_TZE284_tuhfx7tf","_TZE204_tuhfx7tf"}))local Z=N("energy-towsmr1-40ac","towsmr40ac",{leakage_current=c.towsmr40AcLeakageCurrent(),event=c.towsmr40AcEvent(),time_start=c.towsmr40AcTimeStart(),time_zone=c.towsmr40AcTimeZone(),over_voltage_setting=c.towsmr40AcOverVoltageSetting(),over_voltage_threshold=c.towsmr40AcOverVoltageThreshold(),under_voltage_setting=c.towsmr40AcUnderVoltageSetting(),under_voltage_threshold=c.towsmr40AcUnderVoltageThreshold(),over_current_setting=c.towsmr40AcOverCurrentSetting(),over_current_threshold=c.towsmr40AcOverCurrentThreshold(),over_power_setting=c.towsmr40AcOverPowerSetting(),over_power_threshold=c.towsmr40AcOverPowerThreshold(),temperature_setting=c.towsmr40AcTemperatureSetting(),temperature_threshold=c.towsmr40AcTemperatureThreshold(),leakage_setting=c.towsmr40AcLeakageSetting(),leakage_threshold=c.towsmr40AcLeakageThreshold(),auto_reclosing=c.towsmr40AcAutoReclosing(),restore_default=c.towsmr40AcRestoreDefault(),overcurrent_recloser=c.towsmr40AcOvercurrentRecloser(),leakage_recloser=c.towsmr40AcLeakageRecloser(),overpower_recloser=c.towsmr40AcOverpowerRecloser()},40,true)e(Z,h.create_fingerprints("TS0601",{"_TZE204_kobbcyum","_TZE284_432zhuwe","_TZE204_432zhuwe"}))local ae=N("energy-towsmr1-40a","towsmr40a",{event=c.towsmr40AEvent(),time_start=c.towsmr40ATimeStart(),time_zone=c.towsmr40ATimeZone(),over_voltage_setting=c.towsmr40AOverVoltageSetting(),over_voltage_threshold=c.towsmr40AOverVoltageThreshold(),under_voltage_setting=c.towsmr40AUnderVoltageSetting(),under_voltage_threshold=c.towsmr40AUnderVoltageThreshold(),over_current_setting=c.towsmr40AOverCurrentSetting(),over_current_threshold=c.towsmr40AOverCurrentThreshold(),over_power_setting=c.towsmr40AOverPowerSetting(),over_power_threshold=c.towsmr40AOverPowerThreshold(),temperature_setting=c.towsmr40ATemperatureSetting(),temperature_threshold=c.towsmr40ATemperatureThreshold(),auto_reclosing=c.towsmr40AAutoReclosing(),restore_default=c.towsmr40ARestoreDefault(),overcurrent_recloser=c.towsmr40AOvercurrentRecloser(),leakage_recloser=c.towsmr40ALeakageRecloser(),overpower_recloser=c.towsmr40AOverpowerRecloser()},40,false)e(ae,h.create_fingerprints("TS0601",{"_TZE284_s5vuaadg"}))local aa=N("energy-towsmr1-base","towsmr1base",{event=c.towsmr1BaseEvent(),time_start=c.towsmr1BaseTimeStart(),time_zone=c.towsmr1BaseTimeZone(),over_voltage_setting=c.towsmr1BaseOverVoltageSetting(),over_voltage_threshold=c.towsmr1BaseOverVoltageThreshold(),under_voltage_setting=c.towsmr1BaseUnderVoltageSetting(),under_voltage_threshold=c.towsmr1BaseUnderVoltageThreshold(),over_power_setting=c.towsmr1BaseOverPowerSetting(),over_power_threshold=c.towsmr1BaseOverPowerThreshold(),temperature_setting=c.towsmr1BaseTemperatureSetting(),temperature_threshold=c.towsmr1BaseTemperatureThreshold(),auto_reclosing=c.towsmr1BaseAutoReclosing(),restore_default=c.towsmr1BaseRestoreDefault(),overcurrent_recloser=c.towsmr1BaseOvercurrentRecloser(),leakage_recloser=c.towsmr1BaseLeakageRecloser(),overpower_recloser=c.towsmr1BaseOverpowerRecloser()},nil,false)e(aa,h.create_fingerprints("TS0601",{"_TZE284_kobbcyum","_TZE284_hecsejsb"}))e(ap,{h.create_fingerprint("Tongou","TOWSMR1-40A-AC"),h.create_fingerprint("Tongou","TOWSMR1-40A-A"),h.create_fingerprint("Tongou","TOWSMR1-20A-AC")})local aj={profile="din-rail-switch-power-energy-voltage-current-zbnjt63",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_numeric(3,{name="monthly_energy"}),d.dp_numeric(4,{name="daily_energy"}),d.dp_phase_variant3(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_enum(10,{name="fault",read_only=true,emit=c.zbnjt63Fault(),converter=f.from_only(f.lookup_value{[0]="clear",[1]="ov_cr",[2]="unbalance_alarm",[4]="ov_vol",[8]="undervoltage_alarm",[16]="miss_phase_alarm",[32]="outage_alarm",[64]="magnetism_alarm",[128]="terminal_alarm",[256]="cover_alarm",[512]="credit_alarm",[1024]="no_balance_alarm",[2048]="battery_alarm",[4096]="meter_hardware_alarm"})}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_raw(18,{name="meter_id",read_only=true,emit=c.zbnjt63MeterId(),
converter=f.from_only(function(i)
if type(i)~="string"or #i<4 then return nil end
local by=string.unpack(">I4",i)return tostring(by)
end)
}),d.dp_power_outage_memory(23,{datatype=d.DP_TYPE_VALUE,name="power_outage_memory",emit=c.zbnjt63PowerOutageMemory(),converter=f.lookup_from_to{on=0,off=1,restore=2}})}e(aj,h.create_fingerprints("TS0601",{"_TZE204_jcwbwckh"}))local ad={profile="din-rail-switch-power-energy-voltage-current",package_group="energy",d.dp_on_off(1,{name="switch",emit=c.switch()}),d.dp_energy(17,{emit=c.energy(),scale=100}),d.dp_current(18,{emit=c.current(),scale=1000}),d.dp_power(19,{emit=c.power(),scale=10}),d.dp_voltage(20,{emit=c.voltage(),scale=10})}e(ad,h.create_fingerprints("TS0601",{"_TZE204_byzdayie"}))local A={profile="din-rail-switch-power-energy-voltage-current-rmdzb1pnl63",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{signed_power=true,emit=j{voltage=true,current=true,power=true}}),d.dp_numeric(9,{name="faults",read_only=true,emit=c.rmdzb1pnl63Faults(),converter=l}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_threshold(17,{}),d.dp_threshold(18,{}),d.dp_temperature(103,{name="temperature",scale=1,read_only=true,emit=c.temperature()})}e(A,h.create_fingerprints("TS0601",{"_TZE204_m64smti7"}))e(A,{h.create_fingerprint("TNCE","RMDZB-1PNL63")})local ba,bo,S,aA,ah="zxb3:app_version","zxb3:hardware_version","zxb3:pending_phases","zxb3:version_read_at",{}
local function y(bb,bg)
if type(bb)~="table"or #bb~=#bg then return false end
local as={}for _,id in ipairs(bb)do as[id]=(as[id]or 0)+1 end
for _,id in ipairs(bg)do
if as[id]~=1 then return false end
as[id]=nil
end
return next(as)==nil
end
local function ag(g)
if g:get_manufacturer()~="_TZE204_wbhaespm"or g:get_model()~="TS0601"then return false end
local aE,count={},0
for _,bf in pairs(g.zigbee_endpoints or{})do
aE[bf.id],count=bf,count+1
end
local a,b=aE[1],aE[242]return count==2 and a~=nil and b~=nil
and a.profile_id==260 and a.device_id==81
and b.profile_id==41440 and b.device_id==97
and y(a.server_clusters,{0,4,5,61184})and y(a.client_clusters,{10,25})and y(b.server_clusters,{})and y(b.client_clusters,{33})
end
local function aI(g)
if not ag(g)then return false end
local bp,bj=g:get_field(ba),g:get_field(bo)if bp==nil or bj==nil then return nil end
return bp==74 and bj==1
end
local function ac(g)
if not ag(g)or aI(g)~=nil then return end
local bR,V=os.time(),g:get_field(aA)if V~=nil and bR-V<30 then return end
g:set_field(aA,bR,{persist=false})for _,bu in ipairs{al.attributes.ApplicationVersion,al.attributes.HWVersion}do
g:send(bu:read(g):to_endpoint(1))end
end
local function an(g,s,U)
local bM=aI(g)if bM==nil then
local o=g:get_field(S)or{}o[s.dp]={datapoint=s,endpoint=U.endpoint}g:set_field(S,o,{persist=false})ac(g)return
end
local r=ah[s.dp][bM and 2 or 1]d.apply_datapoint_mapping(g,s,{r},{dp=s.dp,endpoint=U.endpoint,frame=U.frame})
end
local function aO(dp,phase,bv,aS,aG)
local function r(bP,bN)
return d.dp_phase_variant2(dp,{signed_power=true,phase=bP,component=bN,emit=j{voltage=true,current=true,power=true}})
end
ah[dp]={r(phase,bv),r(aS,aG)}return d.dp_raw(dp,{name="phase_"..phase,read_only=true,
handler=function(g,_,s,U)an(g,s,U)end
})
end
local function au(g,rx)
if not ag(g)or rx.address_header.cluster.value~=0
or rx.address_header.src_endpoint.value~=1 then return end
local I,ao=rx.body.zcl_header,rx.body.zcl_body
if I.frame_ctrl:is_cluster_specific_set()or I.frame_ctrl:is_mfg_specific_set()or not I.frame_ctrl:is_direction_set()or(I.cmd.value~=1 and I.cmd.value~=10)then return end
for _,v in ipairs(ao.attr_records or{})do
local id=v.attr_id.value
local field=id==1 and ba or(id==3 and bo or nil)if field then
if v.status and v.status.value~=0 then
g:set_field(field,false,{persist=true})elseif v.data_type and v.data_type.value==32 and v.data then
g:set_field(field,v.data.value,{persist=true})end
end
end
if aI(g)~=nil then
local o=g:get_field(S)or{}g:set_field(S,nil,{persist=false})for _,bK in pairs(o)do an(g,bK.datapoint,{endpoint=bK.endpoint})end
end
end
local B={profile="din-rail-switch-power-energy-3phase-stb3l125zj",package_group="energy",runtime_start=ac,zigbee_message_handler=au,d.dp_energy(1,{emit=c.energy(),scale=100}),aO(6,"a","l1","c","l3"),d.dp_phase_variant2(7,{signed_power=true,phase="b",component="l2",emit=j{voltage=true,current=true,power=true}}),aO(8,"c","l3","a","l1"),d.dp_numeric(9,{name="faults",read_only=true,emit=c.stb3l125zjFaults(),converter=l}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_threshold(17,{}),d.dp_threshold(18,{}),d.dp_on_off(21,{name="leakage_test",emit=c.stb3l125zjLeakageTest(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_temperature(102,{name="temperature",scale=10,read_only=true,emit=c.temperature()})}e(B,h.create_fingerprints("TS0601",{"_TZE200_wbhaespm","_TZE204_wbhaespm","_TZE284_wbhaespm"}))e(B,{h.create_fingerprint("SUTON","STB3L-125/ZJ")})local ai={profile="din-rail-switch-power-energy-voltage-current-zbndj63",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{emit=j{voltage=true,current=true,power=true}}),d.dp_enum(9,{name="faults",read_only=true,emit=c.zbndj63Faults(),converter=f.from_only(f.lookup_value{[0]="clear",[1]="short_circuit_alarm",[2]="surge_alarm",[4]="overload_alarm",[8]="leakagecurr_alarm",[16]="temp_dif_fault",[32]="fire_alarm",[64]="high_power_alarm",[128]="self_test_alarm",[256]="ov_cr",[512]="unbalance_alarm",[1024]="ov_vol",[2048]="undervoltage_alarm",[4096]="miss_phase_alarm",[8192]="outage_alarm",[16384]="magnetism_alarm",[32768]="credit_alarm",[65536]="no_balance_alarm"})}),d.dp_on_off(11,{name="switch_prepayment",emit=c.zbndj63SwitchPrepayment(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_on_off(12,{name="clear_energy",emit=c.zbndj63ClearEnergy(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_energy(13,{name="balance_energy",scale=100,read_only=true,emit=c.zbndj63BalanceEnergy()}),d.dp_energy(14,{name="charge_energy",scale=100,emit=c.zbndj63ChargeEnergy()}),d.dp_numeric(15,{name="leakage_current",read_only=true,emit=c.zbndj63LeakageCurrent()}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_threshold(17,{}),d.dp_threshold(18,{}),d.dp_numeric(102,{name="recover_count",emit=c.zbndj63RecoverCount()}),d.dp_temperature(103,{name="temperature",scale=1,read_only=true,emit=c.zbndj63Temperature()}),d.dp_on_off(104,{name="recover_enable",emit=c.zbndj63RecoverEnable(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_numeric(105,{name="countdown",emit=c.zbndj63Countdown()}),d.dp_numeric(107,{name="leakage_delay",emit=c.zbndj63LeakageDelay()}),d.dp_energy(110,{name="reverse_energy",scale=100,read_only=true,emit=c.zbndj63ReverseEnergy()}),d.dp_numeric(119,{name="power_on_delay",emit=c.zbndj63PowerOnDelay()}),d.dp_numeric(124,{name="alarm_over_current_count"}),d.dp_numeric(125,{name="alarm_low_current_count"}),d.dp_numeric(127,{name="status"}),d.dp_numeric(134,{name="relay_power_on_state",emit=c.zbndj63RelayPowerOnState(),converter=f.lookup_from_to{off=0,on=1,restore=2}})}e(ai,h.create_fingerprints("TS0601",{"_TZE204_lb0fsvba"}))local L={profile="din-rail-switch-power-energy-voltage-current-toqcb2",package_group="energy",d.dp_energy(1,{emit=c.energy(),scale=100}),d.dp_phase_variant2(6,{signed_power=true,phase="a",component="l1",emit=j{voltage=true,current=true,power=true}}),d.dp_phase_variant2(7,{signed_power=true,phase="b",component="l2",emit=j{voltage=true,current=true,power=true}}),d.dp_phase_variant2(8,{signed_power=true,phase="c",component="l3",emit=j{voltage=true,current=true,power=true}}),d.dp_on_off(16,{name="switch",emit=c.switch()}),d.dp_enum(102,{name="over_voltage_setting",emit=c.toqcb2OverVoltageSetting(),converter=f.lookup_from_to(n)}),d.dp_enum(103,{name="under_voltage_setting",emit=c.toqcb2UnderVoltageSetting(),converter=f.lookup_from_to(n)}),d.dp_enum(104,{name="over_current_setting",emit=c.toqcb2OverCurrentSetting(),converter=f.lookup_from_to(n)}),d.dp_enum(105,{name="over_power_setting",emit=c.toqcb2OverPowerSetting(),converter=f.lookup_from_to(n)}),d.dp_enum(107,{name="temperature_setting",emit=c.toqcb2TemperatureSetting(),converter=f.lookup_from_to(n)}),d.dp_enum(110,{name="last_event",read_only=true,emit=c.toqcb2LastEvent(),converter=f.from_only(f.lookup_value{[0]="normal",[1]="trip_over_current",[2]="trip_over_power",[3]="trip_over_temperature",[4]="trip_voltage_1",[5]="trip_voltage_2",[6]="alarm_over_current",[7]="alarm_over_power",[8]="alarm_over_temperature",[9]="alarm_voltage_1",[10]="alarm_voltage_2",[11]="remote_on",[12]="remote_off",[13]="manual_on",[14]="manual_off",[15]="value_15",[16]="value_16",[17]="factory_reset"})}),d.dp_on_off(112,{name="clear_fault",emit=c.clearFaultBreaker(),converter=f.lookup_from_to{on=true,off=false}}),d.dp_on_off(113,{name="factory_reset",emit=c.toqcb2FactoryReset(),converter=f.lookup_from_to{off=false,on=true}}),d.dp_numeric(114,{name="current_threshold",emit=c.currentThresholdToqcb2A63()}),d.dp_numeric(115,{name="over_voltage_threshold",emit=c.toqcb2OverVoltageThreshold()}),d.dp_numeric(116,{name="under_voltage_threshold",emit=c.toqcb2UnderVoltageThreshold()}),d.dp_temperature(118,{name="temperature_threshold",scale=10,emit=c.toqcb2TemperatureThreshold()}),d.dp_numeric(119,{name="over_power_threshold",emit=c.toqcb2OverPowerThreshold()}),d.dp_temperature(131,{name="temperature",scale=10,read_only=true,emit=c.temperature()})}e(L,h.create_fingerprints("TS0601",{"_TZE284_q22avxbv","_TZE204_q22avxbv","_TZE204_mrffaamu","_TZE204_tzreobvu","_TZE284_mrffaamu","_TZE284_tzreobvu","_TZE284_9xstqowh","_TZE284_kv1nvirl","_TZE284_lyqazpe6","_TZE204_lyqazpe6"}))e(L,{h.create_fingerprint("Tongou","TOQCB2-80-2P")})return{id="ef00.din_rail.energy",registrations=aD}
