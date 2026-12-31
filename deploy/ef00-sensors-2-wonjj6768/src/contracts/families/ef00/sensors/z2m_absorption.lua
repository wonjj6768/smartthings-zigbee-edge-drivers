local b,c,d,j,x=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00",require"st.capabilities"local e=b.converter
local q,a=d.definition_registry()
local function m(z,u)
local w={}for D,k in pairs(z)do
w[D]=k
end
if w.query_on_configure==nil then
w.query_on_configure=true
end
a(w,u)
end
local g=e.lookup_from_to{lower_alarm=0,upper_alarm=1,cancel=2}local f={profile="sensors-temp-humidity-battery-alarm-onenuo-th05z",datapoints={b.dp_temperature(1,{emit=c.temperature"C",read_only=true,signed=true,converter=e.signed_number_pair(10)}),b.dp_humidity(2,{emit=c.humidity(),scale=1,read_only=true}),b.dp_battery(4,{emit=c.battery(),read_only=true}),b.dp_enum(9,{name="temperature_unit",emit=c.th05zTemperatureUnit(),converter=e.lookup_from_to{celsius=0,fahrenheit=1}}),b.dp_numeric(10,{name="max_temperature_alarm",emit=c.th05zMaxTempAlarm(),signed=true,converter=e.signed_number_pair(10)}),b.dp_numeric(11,{name="min_temperature_alarm",emit=c.th05zMinTempAlarm(),signed=true,converter=e.signed_number_pair(10)}),b.dp_numeric(12,{name="max_humidity_alarm",emit=c.th05zMaxHumidityAlarm()}),b.dp_numeric(13,{name="min_humidity_alarm",emit=c.th05zMinHumidityAlarm()}),b.dp_enum(14,{name="temperature_alarm",emit=c.th05zTemperatureAlarm(),read_only=true,converter=g}),b.dp_enum(15,{name="humidity_alarm",emit=c.th05zHumidityAlarm(),read_only=true,converter=g}),b.dp_numeric(17,{name="temperature_report_interval",emit=c.th05zTempReportPeriod()}),b.dp_numeric(19,{name="temperature_sensitivity",emit=c.th05zTempSensitivity(),converter=e.divide_by_pair(10)}),b.dp_numeric(20,{name="humidity_sensitivity",emit=c.th05zHumiditySensitivity()}),b.dp_temperature_calibration(23,{emit=c.th05zTempCalibration()}),b.dp_humidity_calibration(24,{emit=c.th05zHumidityCalibration()})},query_on_configure=true,query_on_announce=false,respond_to_mcu_version_response=true,time_start="1970"}a(f,j.ts0601_fingerprints{"_TZE2841000000_qf5mzewi"})local h={profile="sensors-aq-co2-temp-humidity",query_on_configure=true,query_on_announce=true,b.dp_co2(2,{emit=c.co2(),read_only=true}),b.dp_temperature(18,{name="temperature",scale=10,read_only=true,emit=c.temperature"C"}),b.dp_humidity(19,{emit=c.humidity(),scale=1,read_only=true})}m(h,j.ts0601_fingerprints{"_TZE204_pkpfn9hc"})local l={profile=f.profile,query_on_configure=true,query_on_announce=true,time_start="1970",datapoints=f.datapoints}a(l,j.ts0601_fingerprints{"_TZE284_qf5mzewi"})local n={profile="sensors-lincukoo-szt04-long-core",query_on_configure=false,time_start="1970",force_time_updates=true,datapoints={b.dp_temperature(1,{read_only=true,scale=10,emit=c.temperature"C"}),b.dp_humidity(2,{read_only=true,scale=1,emit=c.humidity()}),b.dp_battery(4,{read_only=true,emit=c.battery()})}}a(n,j.ts0601_fingerprints{"_TZE2841000000_rs62zxk8","_TZE2841000000_4dosadbh","_TZE2841000000_mpzuabwk"})local r={profile="sensors-hobeian-zg227-core",query_on_configure=false,query_on_announce=false,time_start="off",datapoints={b.dp_temperature(1,{read_only=true,signed=true,converter=e.signed_number_pair(10),emit=c.temperature"C"}),b.dp_humidity(2,{read_only=true,scale=1,emit=c.humidity()}),b.dp_battery(4,{read_only=true,emit=c.battery()})}}a(r,{d.create_fingerprint("HOBEIAN","ZG-227Z"),d.create_fingerprint("HOBEIAN","ZG-227ZL")})local p=c.motion()local o={profile="safety-motion-blitzwolf-bwis3-core",magic_packet=false,query_on_configure=false,datapoints={b.dp_enum(3,{name="motion",read_only=true,receive_datatypes={0,1,2,3,5},
from_device=function(_,_,E,B)
local A=B.frame
if(A.command_id==1 or A.command_id==2)and A.datapoints[1]==E then
return true
end
end,
emit=function(i,k)
local y=i:get_field"__bwis3_core_timer"if y then i.thread:cancel_timer(y)end
i:set_field("__bwis3_core_timer",i.thread:call_with_delay(90,function()
i:set_field("__bwis3_core_timer",nil)i:emit_event(p(i,false))
end,"Motion reset"))
return p(i,k)
end
})}}a(o,{d.create_fingerprint("_TYST11_i5j6ifxj","5j6ifxj"),d.create_fingerprint("_TYST11_i5j6ifxj","5j6ifxj\0")})local t={profile="sensors-dak2k10o-air-core",magic_packet=true,query_on_configure=false,datapoints={b.dp_co2(2,{emit=c.co2(),read_only=true}),b.dp_temperature(18,{emit=c.temperature"C",scale=10,read_only=true}),b.dp_humidity(19,{emit=c.humidity(),scale=10,read_only=true}),b.dp_voc(21,{emit=c.voc"ppb",read_only=true}),b.dp_formaldehyde(22,{emit=c.formaldehyde"mg/m^3",scale=1000,read_only=true})}}a(t,{d.create_fingerprint("_TZE204_dak2k10o","TS0601")})local s={"noise","no_noise","noise_2min","noise_5min","no_noise_2min","no_noise_5min","no_noise_10min","noise_normal","noise_normal_2min","noise_normal_5min"}local C={profile="sensors-tuya-zyn1",magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=true,query_on_announce=false,time_start="off",datapoints={b.dp_numeric(1,{name="zy_n1_noise_level",read_only=true,emit=c.zyN1NoiseLevel(),
from_device=function(k,_,v)
return v and v.int_value or k
end
}),b.dp_enum(8,{name="zy_n1_noise_status",read_only=true,emit=c.zyN1NoiseStatus(),converter=e.lookup_from_to{no_noise=0,noise_normal=1,noise=2}}),b.dp_enum(13,{name="zy_n1_report_mode",emit=c.zyN1ReportMode(),converter=e.lookup_from_to{collect_noise_floor=0,realtime=1,threshold=2}}),b.dp_numeric(16,{name="zy_n1_noise_lower_limit",emit=c.zyN1NoiseLowerLimit()}),b.dp_numeric(18,{name="zy_n1_collect_time",emit=c.zyN1CollectTime()}),b.dp_numeric(20,{name="zy_n1_noise_upper_limit",emit=c.zyN1NoiseUpperLimit()}),b.dp_numeric(22,{name="zy_n1_noise_hold_time",emit=c.zyN1NoiseHoldTime()}),b.dp_binary(23,{name="zy_n1_indicator",emit=c.zyN1Indicator(),converter=e.lookup_from_to{ON=true,OFF=false}}),b.dp_enum(101,{name="zy_n1_noise_state",read_only=true,
emit=function(i,k)
return{x.soundSensor.sound((k==0 or k==2 or k==3)and"detected"or"not detected"),c.zyN1NoiseState()(i,s[k+1])}
end
}),b.dp_enum(102,{name="zy_n1_report_threshold",emit=c.zyN1ReportThreshold(),converter=e.lookup_from_to{["1_db"]=0,["3_db"]=1,["5_db"]=2,["10_db"]=3,["20_db"]=4,no_report=5}}),b.dp_numeric(103,{name="zy_n1_noise_delay",emit=c.zyN1NoiseDelay()})}}a(C,{d.create_fingerprint("_TZE204_r6kfl9ta","TS0601")})return{id="ef00.sensors.z2m_absorption",registrations=q}
