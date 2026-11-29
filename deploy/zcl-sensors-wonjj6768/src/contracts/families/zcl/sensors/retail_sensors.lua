local f,g,y,e,ac,b,aa,O,k,w,a,F,I,Y="eWeLink","HEIMAN","Schneider Electric","Third Reality, Inc","third_ws_application_version",require"protocol.zcl",require"contracts.helpers.versioned_battery",require"contracts.helpers.family",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.device_management",require"st.zigbee.cluster_base",require"contracts.helpers.zcl_sensor_definitions"local j=O.create_fingerprint
local A,c=O.definition_registry()
local function h(aj)
return function(ae,i)
for _,ah in ipairs(aj)do
for _,S in ipairs(ah.clusters)do
i:send(F.build_bind_request(i,S,ae.environment_info.hub_zigbee_eui,ah.endpoint))end
end
end
end
local function n(q)
q.minimum_interval=nil
q.maximum_interval=nil
q.reportable_change=nil
q.read_on_configure=false
return q
end
local P,l={profile="safety-motion-battery-low-battery-voltage-ewelink-pending",zcl_clusters={n(b.motion()),n(b.battery_low()),b.battery{minimum_interval=3600,maximum_interval=7200},b.battery_voltage{minimum_interval=3600,maximum_interval=7200,reportable_change=100}}},{profile="safety-motion-battery-low-battery-voltage-3rms-pending",zcl_clusters={b.motion(),b.battery_low(),b.battery(),b.battery_voltage()}}aa.apply(l,"thirdreality_3rms")local t={profile="safety-motion-battery-low-battery-voltage-3rsmr-pending",zcl_clusters={b.motion(),b.battery_low(),b.battery(),b.battery_voltage()}}local s={profile="safety-motion-battery-3rps-pending",zcl_clusters={b.motion(),b.battery(),b.cluster_attribute(65281,96,{name="rps_sensitivity",endpoint=1,mfg_code=5127,data_type=a.Uint8,write_type=a.Uint8,read_on_configure=true,emit=k.rpsSensitivity()}),b.cluster_attribute(65281,3,{name="rps_calibration",endpoint=1,mfg_code=5127,data_type=a.Uint8,write_type=a.Uint8,read_on_configure=true,emit=k.rpsCalibration(),
from_device=function(d)return d==1 and"Press"or nil end,
to_device=function(d)return d=="Press"and 1 or nil end
})}}local p,r={profile="safety-motion-tamper-battery-battery-low",zcl_clusters={b.motion(),b.tamper(),b.battery_low(),b.battery()}},{profile="safety-motion-illuminance",zcl_clusters={b.occupancy{emit=k.motion()},b.illuminance()}}local u={profile="safety-motion-illuminance-battery-candeo-pending",datapoints={{dp=9,datatype=4,name="candeo_motion_sensitivity",emit=k.candeoMotionSensitivity(),
from_device=function(d)return({[0]="low","medium","high"})[d]end,
to_device=function(d)return({low=0,medium=1,high=2})[d]end},
{dp=10,datatype=4,name="candeo_motion_keep_time",emit=k.candeoMotionKeepTime(),
from_device=function(d)return({[0]="10","30","60","120"})[d]end,
to_device=function(d)return({["10"]=0,["30"]=1,["60"]=2,["120"]=3})[d]end},
{dp=102,datatype=2,name="candeo_light_interval",emit=k.candeoLightInterval"min"}},zcl_clusters={b.tuya_magic_packet(),b.motion(),b.illuminance{configure_reporting=false,
converter={from=function(ad)
local X=10 ^((ad-1)/10000)if X<=2200 then X=-7.969192+0.0151988*X
elseif X<=2500 then X=-1069.189434+0.4950663*X
else X=78029.21628-61.73575*X+0.01223567*X*X end
return math.floor(math.max(1,X)+0.5)
end}
},b.battery()}}local N,C,Q,L,G,H,Z,v={profile="safety-contact-battery",zcl_clusters={b.contact(),b.battery()}},{profile="safety-contact-battery-low-battery",zcl_clusters={b.contact(),b.battery_low(),b.battery()}},{profile="safety-contact-tamper-battery-low-battery",zcl_clusters={b.contact_alarm_1_or_2(),b.tamper(),b.battery_low(),b.battery()}},{profile="safety-contact-battery-low-battery-voltage",zcl_clusters={b.contact(),b.battery_low(),b.battery(),b.battery_voltage()}},{profile="safety-contact-battery-low-battery-voltage",zcl_clusters={b.contact(),b.battery_low(),b.battery(),b.battery_voltage()}},{profile="safety-contact-battery-low-battery",zcl_clusters={b.contact(),b.battery_low(),b.battery()}},{profile="safety-water-leak-battery",zcl_clusters={b.water(),b.battery()}},Y.water_battery_low_battery_sensor
local function K(i,q,d)
local ad=d
if q.attribute_id==16 then ad=({ON=1,OFF=0})[d]end
if type(ad)~="number"or ad%1~=0 or ad<0 or ad>255 then return false end
i:send(I.write_manufacturer_specific_attribute(i,65281,q.attribute_id,4659,a.Uint8,ad):to_endpoint(1))i:send(I.read_manufacturer_specific_attribute(i,65281,q.attribute_id,4659):to_endpoint(1))return true
end
local o=b.water{endpoint=1,read_only=true,read_on_refresh=false,ias_configure_method=0}o.minimum_interval,o.maximum_interval,o.reportable_change=nil,nil,nil
o.read_on_configure=false
local E={profile="safety-water-leak-battery-low-battery-3rws18bz-pending",magic_packet=false,zcl_clusters={b.switch{endpoint=1,minimum_interval=0,maximum_interval=65000,suppress_optimistic_state=true},o,b.battery_low{endpoint=1,configure_reporting=false,read_only=true,read_on_configure=false,
read_on_refresh=false,ias_configure_method=0,emit=function(_,d)
return d and w.batteryLevel.battery.critical()or w.batteryLevel.battery.normal()
end},
b.battery{endpoint=1,read_only=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(d,i,m)
if m.raw_value==255 then return nil end
local ai=i:get_field(ac)return ai and ai<=23 and m.raw_value or d
end},
b.cluster_attribute(0,1,{name=ac,endpoint=1,data_type=a.Uint8,
read_only=true,read_on_configure=true,emit=function(i,d)
i:set_field(ac,d,{persist=true})
end}),
b.cluster_attribute(65281,16,{name="third_ws_buzzer",endpoint=1,data_type=a.Uint8,write_type=a.Uint8,mfg_code=4659,read_on_configure=true,suppress_optimistic_state=true,emit=k.thirdWsBuzzer(),sender=K,
from_device=function(d)return d==1 and"ON"or"OFF"end}),
b.cluster_attribute(65281,17,{name="third_ws_buzzer_minutes",endpoint=1,data_type=a.Uint8,write_type=a.Uint8,mfg_code=4659,read_on_configure=true,suppress_optimistic_state=true,numeric_range={minimum=0,maximum=255},emit=k.thirdWsBuzzerMinutes(),sender=K})}}local T,z,B,D,x,U,W={profile="sensors-temp-humidity-battery",zcl_clusters={b.temperature(),b.humidity(),b.battery()}},{profile="sensors-temp-humidity-battery-voltage",zcl_clusters={b.temperature(),b.humidity(),b.battery(),b.battery_voltage()}},{profile="sensors-temp-humidity-battery-voltage",zcl_clusters={b.temperature{endpoint=38},b.humidity{endpoint=38},b.battery{endpoint=38},b.battery_voltage{endpoint=38}},configure=h{{endpoint=38,clusters={1026,1029,1}}}},{profile="sensors-temp-humidity-battery-3rths-pending",zcl_clusters={b.temperature(),b.humidity(),b.battery()}},{profile="sensors-temp-humidity-battery-3rths0324-pending",advanced_remote=true,zcl_clusters={b.temperature(),b.humidity(),b.battery(),b.cluster_attribute(65281,49,{name="third_rths0324_celsius_calibration",emit=k.thirdRths0324CelsiusCal(),data_type=a.Int16,scale=100,mfg_code=5127,minimum_interval=0,maximum_interval=3600,reportable_change=100}),b.cluster_attribute(65281,50,{name="third_rths0324_humidity_calibration",emit=k.thirdRths0324HumidityCal(),data_type=a.Int16,scale=100,mfg_code=5127,minimum_interval=0,maximum_interval=3600,reportable_change=100}),b.cluster_attribute(65281,51,{name="third_rths0324_fahrenheit_calibration",emit=k.thirdRths0324FahrenheitCal(),data_type=a.Int16,scale=100,mfg_code=5127,minimum_interval=0,maximum_interval=3600,reportable_change=100})}},{profile="sensors-temp-humidity-battery",zcl_clusters={b.temperature{endpoint=1},b.humidity{endpoint=2},b.battery{endpoint=2}},configure=h{{endpoint=1,clusters={1026}},{endpoint=2,clusters={1029,1}}}},{profile="sensors-temp-humidity-battery",zcl_clusters={b.temperature{endpoint=1},b.humidity{endpoint=2},b.battery{endpoint=1}},configure=h{{endpoint=1,clusters={1026,1}},{endpoint=2,clusters={1029}}}}local J={profile="sensors-temp-humidity-battery-zg9032b",zcl_clusters={b.temperature{endpoint=1},b.humidity{endpoint=2},b.battery{endpoint=1},b.cluster_attribute(1026,4096,{name="zg9032b_temperature_compensation",endpoint=1,emit=k.zg9032bTemperatureCompensation(),data_type=a.Int8,write_type=a.Int8,mfg_code=4644,numeric_range={minimum=-5,maximum=5,step=1,unit="C"},read_on_configure=true}),b.cluster_attribute(1026,4097,{name="zg9032b_temperature_display_unit",endpoint=1,emit=k.zg9032bTemperatureDisplayUnit(),data_type=a.Enum8,write_type=a.Enum8,mfg_code=4644,
from_device=function(d)
return({[0]="celsius",[1]="fahrenheit"})[d]
end,
to_device=function(d)
return({celsius=0,fahrenheit=1})[d]
end,
read_on_configure=true}),b.cluster_attribute(1029,4096,{name="zg9032b_humidity_compensation",endpoint=2,emit=k.zg9032bHumidityCompensation(),data_type=a.Int8,write_type=a.Int8,mfg_code=4644,numeric_range={minimum=-5,maximum=5,step=1,unit="%"},read_on_configure=true})},configure=h{{endpoint=1,clusters={1026,1}},{endpoint=2,clusters={1029}}}}local M={profile="safety-smoke-temp-tamper-battery-low-battery-voltage-schneider-pending",magic_packet=false,zcl_clusters={b.smoke{minimum_interval=0,maximum_interval=65000,reportable_change=0,read_on_configure=true},b.temperature{minimum_interval=10,maximum_interval=3600,reportable_change=100},b.tamper{minimum_interval=0,maximum_interval=65000,reportable_change=0,read_on_configure=false},b.battery_low{minimum_interval=0,maximum_interval=65000,reportable_change=0,read_on_configure=false,
emit=function(_,d)
return d and w.batteryLevel.battery.critical()or w.batteryLevel.battery.normal()
end},
b.battery{minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(d,_,m)if m.raw_value~=255 then return d end end},
b.battery_voltage{minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(d,_,m)if m.raw_value~=255 then return d end end}
}}local V={profile="sensors-heiman-hs2aq-air-quality",zcl_clusters={b.temperature(),b.humidity(),b.battery(),b.cluster_attribute(1066,0,{name="pm25",emit=k.pm25(),data_type=a.Uint16,minimum_interval=0,maximum_interval=3600,reportable_change=1}),b.cluster_attribute(1067,0,{name="formaldehyde",emit=k.formaldehyde(),data_type=a.Uint16,scale=1000,minimum_interval=0,maximum_interval=3600,reportable_change=1}),b.cluster_attribute(64641,61442,{name="heiman_battery_state",emit=k.heimanHs2aqBatteryState(),data_type=a.Uint8,mfg_code=4619,
from_device=function(d)
return({[0]="not_charging",[1]="charging",[2]="charged"})[d]
end,
minimum_interval=0,maximum_interval=3600,reportable_change=1}),b.cluster_attribute(64641,61443,{name="heiman_pm10",emit=k.heimanHs2aqPm10(),data_type=a.Uint16,mfg_code=4619,minimum_interval=0,maximum_interval=3600,reportable_change=1}),b.cluster_attribute(64641,61444,{name="voc",emit=k.voc(),data_type=a.Uint16,mfg_code=4619,minimum_interval=0,maximum_interval=3600,reportable_change=1}),b.cluster_attribute(64641,61445,{name="heiman_aqi",emit=k.heimanHs2aqAqi(),data_type=a.Uint16,mfg_code=4619,minimum_interval=0,maximum_interval=3600,reportable_change=1})},
configure=function(ae,i)
for _,S in ipairs{1,10,1026,1029,1066,1067,64641}do
i:send(F.build_bind_request(i,S,ae.environment_info.hub_zigbee_eui,1))end
local ao=os.time()local ab,af=os.date("*t",ao),os.date("!*t",ao)af.isdst=ab.isdst
local al=os.difftime(os.time(ab),os.time(af))local tx
for _,ak in ipairs{{1,a.Bitmap8(3)},{0,a.UtcTime(ao-946684800)},{2,a.Int32(al)}}do
local am=I.write_attribute(i,a.ClusterId(10),a.AttributeId(ak[1]),ak[2])if tx then tx.body.zcl_body.attr_records[#tx.body.zcl_body.attr_records+1]=am.body.zcl_body.attr_records[1]else tx=am end
end
i:send(tx:to_endpoint(1))
end
}local ag={profile="safety-contact-temp-battery",zcl_clusters={b.cluster_attribute(15,85,{name="contact",emit=k.contact(),data_type=a.Boolean,read_only=true,read_on_configure=true,read_on_refresh=true,
from_device=function(d)
return d==false or d==0
end
}),b.temperature{scale=10},b.cluster_attribute(b.CLUSTER_POWER_CONFIGURATION,b.ATTR_BATTERY_PERCENTAGE_REMAINING,{name="battery",emit=k.battery(),data_type=a.Uint8,scale=1,minimum_interval=300,maximum_interval=21600,reportable_change=1})}}local R={profile="safety-contact-battery",zcl_clusters={n(b.contact{endpoint=1,read_only=true,read_on_refresh=false,
from_device=function(_,_,m)
if m.command_id~=0 then return nil end
return((m.raw_value)&(1))~=0
end
}),b.cluster_attribute(b.CLUSTER_POWER_CONFIGURATION,b.ATTR_BATTERY_PERCENTAGE_REMAINING,{name="battery",emit=k.battery(),data_type=a.Uint8,scale=2,
from_device=function(d,_,m)
if m.raw_value==255 then return nil end
return d
end,
minimum_interval=300,maximum_interval=21600,reportable_change=1})}}c(p,{j("LDS","ZHA-PirSensor")})c(r,{j("Leedarson","ZHA-PIRSensor")})c(P,{j(f,"CK-TLSR8656-SS5-01(7002)"),j(f,"MS01"),j(f,"MSO1"),j(f,"SNZB-03"),j("SONOFF","CK-TLSR8656-SS5-01(7002)"),j("SONOFF","MS01"),j("SONOFF","MSO1"),j("SONOFF","SNZB-03")})c(u,{j("Candeo","C-ZB-SEMO")})c(N,{j("Candeo","C-ZB-SEDC")})c(N,{j("Sunricher","HK-SENSOR-CT-A")})c(C,{j("Sunricher","HK-SENSOR-CT-MINI")})c(Q,{j("Shyugj","DoorSensor-ZB3.0")})c(L,{j(f,"CK-TLSR8656-SS5-01(7003)"),j(f,"SNZB-04")})c(Z,{j("Candeo","C-ZB-SEWA")})c(E,{j(e,"3RWS18BZ"),j("THIRDREALITY","3RWS18BZ")})c(Z,{j(e,"3RWS0218Z")})c(v,{j(f,"CK-TLSR8656-SS5-01(7019)"),j(f,"SNZB-05")})c(T,{j("Candeo","C-ZB-SETE")})c(B,{j("Frient","HMSZB-120")})c(D,{j(e,"3RTHS24BZ"),j(e,"3RTHS0224Z")})c(x,{j(e,"3RTHS0324Z")})c(U,{j(g,"HT-EM"),j(g,"TH-EM"),j(g,"TH-T_V14")})c(W,{j(g,"HT-N"),j(g,"HT-EF-3.0"),j(g,"HS3HT-EFA-3.0")})c(J,{j("Sunricher","ZG9032B")})c(z,{j(f,"CK-TLSR8656-SS5-01(7014)"),j("Zbeacon","TH01")})c(V,{j(g,"HS2AQ-EM"),j(g,"HS2AQ-EM-3.0")})c(ag,{j("TERNCY","TERNCY-DC01")})c(R,{j("Sunricher","TERNCY-DC01")})c(M,{j(y,"755WSA"),j(y,"W599501"),j(y,"W599001")})c(l,{j(e,"3RMS16BZ")})c(t,{j(e,"3RSMR01067Z")})c(s,{j(e,"3RPS01083Z")})c(G,{j(e,"3RDS17BZ")})c(H,{j(e,"3RDTS01056Z")})b.attach_reporting_capabilities(A,{{1,"rpt-txk"},{2,"rpt-zcl"},{3,"rpt-cep"},{4,"rpt-cgl"},{5,"rpt-cvm"},{6,"rpt-cvm"},{7,"rpt-hqa"},{8,"rpt-rab"},{9,"rpt-tku"},{10,"rpt-cxv"},{11,"rpt-zjd"},{12,"rpt-cxv"},{13,"rpt-tml"},{14,"rpt-tgdf"},{15,"rpt-sgy"},{16,"rpt-tgdf"},{17,"rpt-zkk"},{18,"rpt-tgdf"},{19,"rpt-tgdf"},{20,"rpt-zzw"},{21,"rpt-sgy"},{22,"rpt-hlk"},{23,"rpt-trc"},{24,"rpt-tcg"},{25,"rpt-zxh"},{26,"rpt-tctq"},{27,"rpt-tctq"},{28,"rpt-zjr"},{29,"rpt-tku"},{30,"rpt-hqa"}})return{id="zcl.sensors.retail_sensors",registrations=A}
