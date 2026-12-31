local q,at,m,V=require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"contracts.helpers.family"local Q,Y,a=V.create_fingerprint,require"st.zigbee.device_management",require"st.zigbee.data_types"
local f,i=V.definition_registry()local W,I,aa,O,j,D,G,N,n,C,ab,l,z,M=32,1026,1027,1029,1030,1280,64529,4742,0,2,0,32,33,34













local function L(capability_id)
return assert(at[capability_id],"missing SONOFF emitter: "..capability_id)()
end
local function g(aI,r)
r:send(Y.build_bind_request(r,W,aI.environment_info.hub_zigbee_eui,1))
end
local function F(d)
d=d or{}return q.battery{endpoint=1,minimum_interval=d.minimum_interval or 3600,maximum_interval=d.maximum_interval or 65000,reportable_change=d.reportable_change==nil and 10 or d.reportable_change,read_only=true}
end
local function R(d)
d=d or{}return q.battery_voltage{endpoint=1,minimum_interval=d.minimum_interval or 3600,maximum_interval=d.maximum_interval or 65000,reportable_change=d.reportable_change==nil and 10 or d.reportable_change,read_only=true}
end
local function o(d)
d=d or{}return q.temperature{endpoint=1,minimum_interval=d.minimum_interval or 10,maximum_interval=d.maximum_interval or 3600,reportable_change=d.reportable_change==nil and 100 or d.reportable_change,read_only=true,handler=d.handler}
end
local function J(d)
d=d or{}return q.humidity{endpoint=1,minimum_interval=d.minimum_interval or 10,maximum_interval=d.maximum_interval or 3600,reportable_change=d.reportable_change==nil and 100 or d.reportable_change,read_only=true,handler=d.handler}
end
local function c(au,capability_id,ah,af,aA,az,aN)
return q.cluster_attribute(G,ah,{name=au,endpoint=1,emit=L(capability_id),data_type=af,write_type=af,scale=100,
to_device=function(b)
return type(b)=="number"and b+1e-9 or b
end,
numeric_range={minimum=aA,maximum=az,step=0.1,unit=aN},read_on_configure=true})
end
local function y(au,capability_id)
local an,aq={[0]="celsius",[1]="fahrenheit"},{celsius=0,fahrenheit=1}return q.cluster_attribute(G,7,{name=au,endpoint=1,emit=L(capability_id),data_type=a.Uint16,write_type=a.Uint16,
from_device=function(b)return an[b]end,
to_device=function(b)return aq[b]end,
read_on_configure=true})
end
local aE={profile="sonoff-snzb02p-temp-humidity",zcl_clusters={o(),J(),F(),c("sonoff_snzb02p_temperature_calibration","sonoffSnzb02pTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02p_humidity_calibration","sonoffSnzb02pHumidityCal",8196,a.Int16,-50,50,"%")},configure=g}i(aE,{Q("eWeLink","SNZB-02P"),Q("SONOFF","SNZB-02P")})local aC={profile="sonoff-snzb02d-temp-humidity-display",zcl_clusters={o(),J(),F(),c("sonoff_snzb02d_comfort_temperature_min","sonoffSnzb02dComfortTempMin",4,a.Int16,-10,60,"C"),c("sonoff_snzb02d_comfort_temperature_max","sonoffSnzb02dComfortTempMax",3,a.Int16,-10,60,"C"),c("sonoff_snzb02d_comfort_humidity_min","sonoffSnzb02dComfortHumidityMin",5,a.Uint16,5,95,"%"),c("sonoff_snzb02d_comfort_humidity_max","sonoffSnzb02dComfortHumidityMax",6,a.Uint16,5,95,"%"),y("sonoff_snzb02d_temperature_units","sonoffSnzb02dTemperatureUnits"),c("sonoff_snzb02d_temperature_calibration","sonoffSnzb02dTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02d_humidity_calibration","sonoffSnzb02dHumidityCal",8196,a.Int16,-50,50,"%")},configure=g}i(aC,{Q("SONOFF","SNZB-02D")})local av={profile="sonoff-snzb02ld-temperature-display",
runtime_start=function(r)
r:emit_event(m.temperatureMeasurement.temperatureRange({value={minimum=-40,maximum=115,step=0.1},unit="C"},{visibility={displayed=false}}))
end,
zcl_clusters={o{minimum_interval=5,maximum_interval=3600,reportable_change=20},F(),y("sonoff_snzb02ld_temperature_units","sonoffSnzb02ldTemperatureUnits"),c("sonoff_snzb02ld_temperature_calibration","sonoffSnzb02ldTemperatureCal",8195,a.Int16,-50,50,"C")},configure=g}i(av,{Q("SONOFF","SNZB-02LD")})local aw={profile="sonoff-snzb02wd-temp-humidity-display",zcl_clusters={o{minimum_interval=5,maximum_interval=3600,reportable_change=20},J{minimum_interval=5,maximum_interval=3600,reportable_change=100},F(),R(),y("sonoff_snzb02wd_temperature_units","sonoffSnzb02wdTemperatureUnits"),c("sonoff_snzb02wd_temperature_calibration","sonoffSnzb02wdTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02wd_humidity_calibration","sonoffSnzb02wdHumidityCal",8196,a.Int16,-50,50,"%")},configure=g}i(aw,{Q("SONOFF","SNZB-02WD")})local ak={profile="sonoff-ewelink-7014-temp-humidity",zcl_clusters={o(),J(),F()}}i(ak,{Q("eWeLink","CK-TLSR8656-SS5-02(7014)")})local aF={profile="sonoff-snzb03p-occupancy",zcl_clusters={q.occupancy{endpoint=1,minimum_interval=0,maximum_interval=3600,reportable_change=0,read_on_configure=true,read_only=true},q.cluster_attribute(j,l,{name="sonoff_snzb03p_motion_timeout",endpoint=1,emit=L"sonoffSnzb03pMotionTimeout",data_type=a.Uint16,write_type=a.Uint16,numeric_range={minimum=5,maximum=60,step=1,unit="s"},read_on_configure=true}),q.cluster_attribute(G,8193,{name="sonoff_snzb03p_illumination",endpoint=1,emit=L"sonoffSnzb03pIllumination",data_type=a.Uint8,mfg_code=N,
from_device=function(b)return({[0]="dim",[1]="bright"})[b]end,
read_only=true,read_on_configure=false,read_on_refresh=false}),F{maximum_interval=7200,reportable_change=2},R{maximum_interval=7200,reportable_change=100}}}i(aF,{Q("eWeLink","SNZB-03P"),Q("SONOFF","SNZB-03P")})local aK={profile="sonoff-mg35rz-occupancy",zcl_clusters={q.cluster_attribute(j,ab,{name="occupancy",endpoint=1,emit=at.occupancy(),data_type=a.Bitmap8,
from_device=function(b)
b=type(b)=="table"and b.value or b
if type(b)~="number"then return nil end
return b%2==1
end,
read_only=true,read_on_configure=false}),q.cluster_attribute(j,l,{name="sonoff_mg35rz_occupied_delay",endpoint=1,emit=L"sonoffMg35rzOccupiedDelay",data_type=a.Uint16,write_type=a.Uint16,numeric_range={minimum=60,maximum=65535,step=1,unit="s"},read_on_configure=true}),q.cluster_attribute(j,z,{name="sonoff_mg35rz_unoccupied_delay",endpoint=1,emit=L"sonoffMg35rzUnoccupiedDelay",data_type=a.Uint16,write_type=a.Uint16,numeric_range={minimum=0,maximum=65535,step=1,unit="s"},read_on_configure=true}),q.cluster_attribute(j,M,{name="sonoff_mg35rz_sensitivity",endpoint=1,emit=L"sonoffMg35rzSensitivity",data_type=a.Uint8,write_type=a.Uint8,
from_device=function(b)return({[1]="low",[2]="medium",[3]="high"})[b]end,
to_device=function(b)return({low=1,medium=2,high=3})[b]end,
read_on_configure=true})}}i(aK,{Q("eWeLink","CK-BL702-MWS-01(7016)"),Q("SONOFF","MG1_5RZ")})
local function X(aM)
return function(r,b)
r:set_field(aM,b,{persist=false})
end
end
local function ay(b,aH)
local al=10 ^ aH
local am=b*al
if am>=0 then
return math.floor(am+0.5)/al
end
return math.ceil(am-0.5)/al
end
local function p(Z,ac,capability_id)
local ar=L(capability_id)
return function(r)
local k,x=r:get_field(Z),r:get_field(ac)if type(k)~="number"or type(x)~="number"then
return nil
end
local ag=0.61078*math.exp((17.27*k)/(k+237.3))local aG=(x/100)*ag
local aj={ar(r,ay(ag-aG,2))}if x>0 then
local ax=(17.27*k)/(k+237.7)+math.log(x/100)local ap=ay((237.7*ax)/(17.27-ax),1)aj[#aj+1]=m.dewPoint.dewpoint{value=ap,unit="C"}end
return aj
end
end
local u,B="__sonoff_snzb02m_temperature","__sonoff_snzb02m_humidity"local w=p(u,B,"sonoffSnzb02mVpd")local aD={profile="sonoff-snzb02m-environment",zcl_clusters={o{minimum_interval=5,reportable_change=20,handler=X(u)},J{minimum_interval=5,reportable_change=100,handler=X(B)},F(),q.cluster_attribute(aa,4,{name="pressure",endpoint=1,
emit=function(_,b)
return m.atmosphericPressureMeasurement.atmosphericPressure{value=b,unit="hPa"}
end,
data_type=a.Int32,scale=100,minimum_interval=5,maximum_interval=3600,reportable_change=50,read_only=true,read_on_configure=true}),c("sonoff_snzb02m_temperature_calibration","sonoffSnzb02mTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02m_humidity_calibration","sonoffSnzb02mHumidityCal",8196,a.Int16,-50,50,"%"),c("sonoff_snzb02m_pressure_calibration","sonoffSnzb02mPressureCal",8199,a.Int16,-200,200,"hPa"),q.cluster_attribute(I,n,{name="sonoff_snzb02m_vpd",endpoint=1,emit=w,data_type=a.Int16,scale=100,read_only=true,read_on_configure=false}),q.cluster_attribute(O,n,{name="sonoff_snzb02m_calculated_humidity_trigger",endpoint=1,emit=w,data_type=a.Uint16,scale=100,read_only=true,read_on_configure=false})},configure=g}i(aD,{Q("SONOFF","SNZB-02M")})local t,A="__sonoff_snzb02b_temperature","__sonoff_snzb02b_humidity"local v=p(t,A,"sonoffSnzb02bVpd")local aB={profile="sonoff-snzb02b-environment",zcl_clusters={o{minimum_interval=5,reportable_change=20,handler=X(t)},J{minimum_interval=5,reportable_change=100,handler=X(A)},F(),c("sonoff_snzb02b_temperature_calibration","sonoffSnzb02bTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02b_humidity_calibration","sonoffSnzb02bHumidityCal",8196,a.Int16,-50,50,"%"),q.cluster_attribute(I,n,{name="sonoff_snzb02b_vpd",endpoint=1,emit=v,data_type=a.Int16,scale=100,read_only=true,read_on_configure=false}),q.cluster_attribute(O,n,{name="sonoff_snzb02b_calculated_humidity_trigger",endpoint=1,emit=v,data_type=a.Uint16,scale=100,read_only=true,read_on_configure=false})},configure=g}i(aB,{Q("SONOFF","SNZB-02B")})
local function s(ao)
local as=ao and ao.body and ao.body.zcl_body or nil
local K=as and(as.zone_status or as.zonestatus)or nil
local b=type(K)=="table"and K.value or K
return{raw_value=b,typed_value=K}
end
local aO={profile="sonoff-ws01-rain",zcl_clusters={q.cluster_attribute(D,C,{name="rain",endpoint=1,
emit=function(_,b)
return b=="possiblePrecipitation"and m.precipitationSensor.precipitationIntensity.possiblePrecipitation()or m.precipitationSensor.precipitationIntensity.none()
end,
data_type=a.Bitmap16,
from_device=function(b)
b=type(b)=="table"and b.value or b
if type(b)~="number"then return nil end
return b%2==1 and"possiblePrecipitation"or"none"
end,
command_id=0,command_extractor=s,read_only=true,read_on_configure=false})}}i(aO,{Q("eWeLink","WS01")})
local function T(r,aL)
return q.read_configured_attributes(r,aL.zcl_clusters)
end
local function S(E,ai)
return q.battery{endpoint=1,minimum_interval=3600,maximum_interval=E,reportable_change=ai,read_only=true,
from_device=function(b)
if type(b)=="number"and b>=0 and b<127.5 then return b end
end
}
end
local function U(E,ai)
return q.battery_voltage{endpoint=1,minimum_interval=3600,maximum_interval=E,reportable_change=ai,read_only=true,
from_device=function(b)
if type(b)=="number"and b>=0 and b<25.5 then return b end
end
}
end
local ad={profile="sonoff-snzb02-classic-temp-humidity",magic_packet=false,zcl_clusters={q.temperature{endpoint=1,minimum_interval=30,maximum_interval=3600,reportable_change=20,read_on_configure=false,read_only=true,
from_device=function(b)
if type(b)=="number"and b>-33 and b<100 then return b end
end
},q.humidity{endpoint=1,minimum_interval=30,maximum_interval=3600,reportable_change=100,read_on_configure=false,read_only=true,
from_device=function(b)
if type(b)=="number"and b>=0 and b<=100 then return b end
end
},S(65000,0),U(65000,0)},parent_refresh=T}i(ad,{Q("SONOFF","SNZB-02"),Q("SONOFF","TH01"),Q("SONOFF","CK-TLSR8656-SS5-01(7014)"),Q("eWeLink","TH01")})
local function P(aP)
return function(b)
b=type(b)=="table"and b.value or b
if type(b)~="number"or b<0 or b>65535 or b%1~=0 then return nil end
return math.floor(b/(2 ^ aP))%2==1
end
end
local ae={profile="sonoff-snzb04-classic-contact",magic_packet=false,zcl_clusters={q.cluster_attribute(D,C,{name="contact",endpoint=1,emit=at.contact(),data_type=a.Bitmap16,from_device=P(0),command_id=0,command_extractor=s,ias_configure_method=0,read_only=true,read_on_configure=false}),q.cluster_attribute(D,C,{name="battery_low",endpoint=1,
emit=function(_,b)
return b and m.batteryLevel.battery.critical()or m.batteryLevel.battery.normal()
end,
data_type=a.Bitmap16,from_device=P(3),command_id=0,command_extractor=s,ias_configure_method=0,read_only=true,read_on_configure=false}),S(7200,2),U(7200,100)},parent_refresh=T}i(ae,{Q("eWeLink","DS01"),Q("SONOFF","SNZB-04"),Q("SONOFF","DS01"),Q("SONOFF","CK-TLSR8656-SS5-01(7003)"),Q("zbeacon","DS01"),Q("Zbeacon","DS01")})q.attach_reporting_capabilities(f,{{1,"rpt-slf"},{2,"rpt-spr"},{3,"rpt-sxo"},{4,"rpt-swu"},{5,"rpt-lrf"},{6,"rpt-smq"},{8,"rpt-son"},{9,"rpt-scz"},{11,"rpt-sxh"},{12,"rpt-svu"}})f[#f-1].device_variants={{manufacturer="eWeLink",model="TH01",endpoint=1,server_clusters={1280,1},absent_server_clusters={1026,1029},definition=f[#f]}}local H={}for aJ,b in pairs(f[#f-1])do
if aJ~="fingerprints"and aJ~="device_variants"then
H[aJ]=b
end
end
f[#f].device_variants={{manufacturer="eWeLink",model="DS01",endpoint=1,server_clusters={1026,1029,1},absent_server_clusters={1280},definition=H}}return{id="zcl.sensors.sonoff",registrations=f}
