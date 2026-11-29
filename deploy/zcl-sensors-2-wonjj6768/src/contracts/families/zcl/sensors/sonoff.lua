local q,as,m,U=require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"contracts.helpers.family"local T,X,a=U.create_fingerprint,require"st.zigbee.device_management",require"st.zigbee.data_types"
local f,i=U.definition_registry()local V,H,Z,N,j,D,G,M,n,C,aa,l,z,L=32,1026,1027,1029,1030,1280,64529,4742,0,2,0,32,33,34













local function K(capability_id)
return assert(as[capability_id],"missing SONOFF emitter: "..capability_id)()
end
local function g(aH,r)
r:send(X.build_bind_request(r,V,aH.environment_info.hub_zigbee_eui,1))
end
local function F(d)
d=d or{}return q.battery{endpoint=1,minimum_interval=d.minimum_interval or 3600,maximum_interval=d.maximum_interval or 65000,reportable_change=d.reportable_change==nil and 10 or d.reportable_change,read_only=true}
end
local function P(d)
d=d or{}return q.battery_voltage{endpoint=1,minimum_interval=d.minimum_interval or 3600,maximum_interval=d.maximum_interval or 65000,reportable_change=d.reportable_change==nil and 10 or d.reportable_change,read_only=true}
end
local function o(d)
d=d or{}return q.temperature{endpoint=1,minimum_interval=d.minimum_interval or 10,maximum_interval=d.maximum_interval or 3600,reportable_change=d.reportable_change==nil and 100 or d.reportable_change,read_only=true,handler=d.handler}
end
local function I(d)
d=d or{}return q.humidity{endpoint=1,minimum_interval=d.minimum_interval or 10,maximum_interval=d.maximum_interval or 3600,reportable_change=d.reportable_change==nil and 100 or d.reportable_change,read_only=true,handler=d.handler}
end
local function c(at,capability_id,ag,ae,az,ay,aL)
return q.cluster_attribute(G,ag,{name=at,endpoint=1,emit=K(capability_id),data_type=ae,write_type=ae,scale=100,
to_device=function(b)
return type(b)=="number"and b+1e-9 or b
end,
numeric_range={minimum=az,maximum=ay,step=0.1,unit=aL},read_on_configure=true})
end
local function y(at,capability_id)
local am,ap={[0]="celsius",[1]="fahrenheit"},{celsius=0,fahrenheit=1}return q.cluster_attribute(G,7,{name=at,endpoint=1,emit=K(capability_id),data_type=a.Uint16,write_type=a.Uint16,
from_device=function(b)return am[b]end,
to_device=function(b)return ap[b]end,
read_on_configure=true})
end
local aD={profile="sonoff-snzb02p-temp-humidity",zcl_clusters={o(),I(),F(),c("sonoff_snzb02p_temperature_calibration","sonoffSnzb02pTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02p_humidity_calibration","sonoffSnzb02pHumidityCal",8196,a.Int16,-50,50,"%")},configure=g}i(aD,{T("eWeLink","SNZB-02P"),T("SONOFF","SNZB-02P")})local aB={profile="sonoff-snzb02d-temp-humidity-display",zcl_clusters={o(),I(),F(),c("sonoff_snzb02d_comfort_temperature_min","sonoffSnzb02dComfortTempMin",4,a.Int16,-10,60,"C"),c("sonoff_snzb02d_comfort_temperature_max","sonoffSnzb02dComfortTempMax",3,a.Int16,-10,60,"C"),c("sonoff_snzb02d_comfort_humidity_min","sonoffSnzb02dComfortHumidityMin",5,a.Uint16,5,95,"%"),c("sonoff_snzb02d_comfort_humidity_max","sonoffSnzb02dComfortHumidityMax",6,a.Uint16,5,95,"%"),y("sonoff_snzb02d_temperature_units","sonoffSnzb02dTemperatureUnits"),c("sonoff_snzb02d_temperature_calibration","sonoffSnzb02dTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02d_humidity_calibration","sonoffSnzb02dHumidityCal",8196,a.Int16,-50,50,"%")},configure=g}i(aB,{T("SONOFF","SNZB-02D")})local au={profile="sonoff-snzb02ld-temperature-display",
runtime_start=function(r)
r:emit_event(m.temperatureMeasurement.temperatureRange({value={minimum=-40,maximum=115,step=0.1},unit="C"},{visibility={displayed=false}}))
end,
zcl_clusters={o{minimum_interval=5,maximum_interval=3600,reportable_change=20},F(),y("sonoff_snzb02ld_temperature_units","sonoffSnzb02ldTemperatureUnits"),c("sonoff_snzb02ld_temperature_calibration","sonoffSnzb02ldTemperatureCal",8195,a.Int16,-50,50,"C")},configure=g}i(au,{T("SONOFF","SNZB-02LD")})local av={profile="sonoff-snzb02wd-temp-humidity-display",zcl_clusters={o{minimum_interval=5,maximum_interval=3600,reportable_change=20},I{minimum_interval=5,maximum_interval=3600,reportable_change=100},F(),P(),y("sonoff_snzb02wd_temperature_units","sonoffSnzb02wdTemperatureUnits"),c("sonoff_snzb02wd_temperature_calibration","sonoffSnzb02wdTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02wd_humidity_calibration","sonoffSnzb02wdHumidityCal",8196,a.Int16,-50,50,"%")},configure=g}i(av,{T("SONOFF","SNZB-02WD")})local aj={profile="sonoff-ewelink-7014-temp-humidity",zcl_clusters={o(),I(),F()}}i(aj,{T("eWeLink","CK-TLSR8656-SS5-02(7014)")})local aE={profile="sonoff-snzb03p-occupancy",zcl_clusters={q.occupancy{endpoint=1,minimum_interval=0,maximum_interval=3600,reportable_change=0,read_on_configure=true,read_only=true},q.cluster_attribute(j,l,{name="sonoff_snzb03p_motion_timeout",endpoint=1,emit=K"sonoffSnzb03pMotionTimeout",data_type=a.Uint16,write_type=a.Uint16,numeric_range={minimum=5,maximum=60,step=1,unit="s"},read_on_configure=true}),q.cluster_attribute(G,8193,{name="sonoff_snzb03p_illumination",endpoint=1,emit=K"sonoffSnzb03pIllumination",data_type=a.Uint8,mfg_code=M,
from_device=function(b)return({[0]="dim",[1]="bright"})[b]end,
read_only=true,read_on_configure=false,read_on_refresh=false}),F{maximum_interval=7200,reportable_change=2},P{maximum_interval=7200,reportable_change=100}}}i(aE,{T("eWeLink","SNZB-03P"),T("SONOFF","SNZB-03P")})local aI={profile="sonoff-mg35rz-occupancy",zcl_clusters={q.cluster_attribute(j,aa,{name="occupancy",endpoint=1,emit=as.occupancy(),data_type=a.Bitmap8,
from_device=function(b)
b=type(b)=="table"and b.value or b
if type(b)~="number"then return nil end
return b%2==1
end,
read_only=true,read_on_configure=false}),q.cluster_attribute(j,l,{name="sonoff_mg35rz_occupied_delay",endpoint=1,emit=K"sonoffMg35rzOccupiedDelay",data_type=a.Uint16,write_type=a.Uint16,numeric_range={minimum=60,maximum=65535,step=1,unit="s"},read_on_configure=true}),q.cluster_attribute(j,z,{name="sonoff_mg35rz_unoccupied_delay",endpoint=1,emit=K"sonoffMg35rzUnoccupiedDelay",data_type=a.Uint16,write_type=a.Uint16,numeric_range={minimum=0,maximum=65535,step=1,unit="s"},read_on_configure=true}),q.cluster_attribute(j,L,{name="sonoff_mg35rz_sensitivity",endpoint=1,emit=K"sonoffMg35rzSensitivity",data_type=a.Uint8,write_type=a.Uint8,
from_device=function(b)return({[1]="low",[2]="medium",[3]="high"})[b]end,
to_device=function(b)return({low=1,medium=2,high=3})[b]end,
read_on_configure=true})}}i(aI,{T("eWeLink","CK-BL702-MWS-01(7016)"),T("SONOFF","MG1_5RZ")})
local function W(aK)
return function(r,b)
r:set_field(aK,b,{persist=false})
end
end
local function ax(b,aG)
local ak=10 ^ aG
local al=b*ak
if al>=0 then
return math.floor(al+0.5)/ak
end
return math.ceil(al-0.5)/ak
end
local function p(Y,ab,capability_id)
local aq=K(capability_id)
return function(r)
local k,x=r:get_field(Y),r:get_field(ab)if type(k)~="number"or type(x)~="number"then
return nil
end
local af=0.61078*math.exp((17.27*k)/(k+237.3))local aF=(x/100)*af
local ai={aq(r,ax(af-aF,2))}if x>0 then
local aw=(17.27*k)/(k+237.7)+math.log(x/100)local ao=ax((237.7*aw)/(17.27-aw),1)ai[#ai+1]=m.dewPoint.dewpoint{value=ao,unit="C"}end
return ai
end
end
local u,B="__sonoff_snzb02m_temperature","__sonoff_snzb02m_humidity"local w=p(u,B,"sonoffSnzb02mVpd")local aC={profile="sonoff-snzb02m-environment",zcl_clusters={o{minimum_interval=5,reportable_change=20,handler=W(u)},I{minimum_interval=5,reportable_change=100,handler=W(B)},F(),q.cluster_attribute(Z,4,{name="pressure",endpoint=1,
emit=function(_,b)
return m.atmosphericPressureMeasurement.atmosphericPressure{value=b,unit="hPa"}
end,
data_type=a.Int32,scale=100,minimum_interval=5,maximum_interval=3600,reportable_change=50,read_only=true,read_on_configure=true}),c("sonoff_snzb02m_temperature_calibration","sonoffSnzb02mTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02m_humidity_calibration","sonoffSnzb02mHumidityCal",8196,a.Int16,-50,50,"%"),c("sonoff_snzb02m_pressure_calibration","sonoffSnzb02mPressureCal",8199,a.Int16,-200,200,"hPa"),q.cluster_attribute(H,n,{name="sonoff_snzb02m_vpd",endpoint=1,emit=w,data_type=a.Int16,scale=100,read_only=true,read_on_configure=false}),q.cluster_attribute(N,n,{name="sonoff_snzb02m_calculated_humidity_trigger",endpoint=1,emit=w,data_type=a.Uint16,scale=100,read_only=true,read_on_configure=false})},configure=g}i(aC,{T("SONOFF","SNZB-02M")})local t,A="__sonoff_snzb02b_temperature","__sonoff_snzb02b_humidity"local v=p(t,A,"sonoffSnzb02bVpd")local aA={profile="sonoff-snzb02b-environment",zcl_clusters={o{minimum_interval=5,reportable_change=20,handler=W(t)},I{minimum_interval=5,reportable_change=100,handler=W(A)},F(),c("sonoff_snzb02b_temperature_calibration","sonoffSnzb02bTemperatureCal",8195,a.Int16,-50,50,"C"),c("sonoff_snzb02b_humidity_calibration","sonoffSnzb02bHumidityCal",8196,a.Int16,-50,50,"%"),q.cluster_attribute(H,n,{name="sonoff_snzb02b_vpd",endpoint=1,emit=v,data_type=a.Int16,scale=100,read_only=true,read_on_configure=false}),q.cluster_attribute(N,n,{name="sonoff_snzb02b_calculated_humidity_trigger",endpoint=1,emit=v,data_type=a.Uint16,scale=100,read_only=true,read_on_configure=false})},configure=g}i(aA,{T("SONOFF","SNZB-02B")})
local function s(an)
local ar=an and an.body and an.body.zcl_body or nil
local J=ar and(ar.zone_status or ar.zonestatus)or nil
local b=type(J)=="table"and J.value or J
return{raw_value=b,typed_value=J}
end
local aM={profile="sonoff-ws01-rain",zcl_clusters={q.cluster_attribute(D,C,{name="rain",endpoint=1,
emit=function(_,b)
return b=="possiblePrecipitation"and m.precipitationSensor.precipitationIntensity.possiblePrecipitation()or m.precipitationSensor.precipitationIntensity.none()
end,
data_type=a.Bitmap16,
from_device=function(b)
b=type(b)=="table"and b.value or b
if type(b)~="number"then return nil end
return b%2==1 and"possiblePrecipitation"or"none"
end,
command_id=0,command_extractor=s,read_only=true,read_on_configure=false})}}i(aM,{T("eWeLink","WS01")})
local function R(r,aJ)
return q.read_configured_attributes(r,aJ.zcl_clusters)
end
local function Q(E,ah)
return q.battery{endpoint=1,minimum_interval=3600,maximum_interval=E,reportable_change=ah,read_only=true,
from_device=function(b)
if type(b)=="number"and b>=0 and b<127.5 then return b end
end
}
end
local function S(E,ah)
return q.battery_voltage{endpoint=1,minimum_interval=3600,maximum_interval=E,reportable_change=ah,read_only=true,
from_device=function(b)
if type(b)=="number"and b>=0 and b<25.5 then return b end
end
}
end
local ac={profile="sonoff-snzb02-classic-temp-humidity",magic_packet=false,zcl_clusters={q.temperature{endpoint=1,minimum_interval=30,maximum_interval=3600,reportable_change=20,read_on_configure=false,read_only=true,
from_device=function(b)
if type(b)=="number"and b>-33 and b<100 then return b end
end
},q.humidity{endpoint=1,minimum_interval=30,maximum_interval=3600,reportable_change=100,read_on_configure=false,read_only=true,
from_device=function(b)
if type(b)=="number"and b>=0 and b<=100 then return b end
end
},Q(65000,0),S(65000,0)},parent_refresh=R}i(ac,{T("SONOFF","SNZB-02"),T("SONOFF","TH01"),T("SONOFF","CK-TLSR8656-SS5-01(7014)"),T("eWeLink","TH01")})
local function O(aN)
return function(b)
b=type(b)=="table"and b.value or b
if type(b)~="number"or b<0 or b>65535 or b%1~=0 then return nil end
return math.floor(b/(2 ^ aN))%2==1
end
end
local ad={profile="sonoff-snzb04-classic-contact",magic_packet=false,zcl_clusters={q.cluster_attribute(D,C,{name="contact",endpoint=1,emit=as.contact(),data_type=a.Bitmap16,from_device=O(0),command_id=0,command_extractor=s,ias_configure_method=0,read_only=true,read_on_configure=false}),q.cluster_attribute(D,C,{name="battery_low",endpoint=1,
emit=function(_,b)
return b and m.batteryLevel.battery.critical()or m.batteryLevel.battery.normal()
end,
data_type=a.Bitmap16,from_device=O(3),command_id=0,command_extractor=s,ias_configure_method=0,read_only=true,read_on_configure=false}),Q(7200,2),S(7200,100)},parent_refresh=R}i(ad,{T("eWeLink","DS01"),T("SONOFF","SNZB-04"),T("SONOFF","DS01"),T("SONOFF","CK-TLSR8656-SS5-01(7003)")})f[#f-1].device_variants={{manufacturer="eWeLink",model="TH01",endpoint=1,server_clusters={1280,1},absent_server_clusters={1026,1029},definition=f[#f]}}q.attach_reporting_capabilities(f,{{1,"rpt-slf"},{2,"rpt-spr"},{3,"rpt-sxo"},{4,"rpt-swu"},{5,"rpt-lrf"},{6,"rpt-smq"},{8,"rpt-son"},{9,"rpt-scz"},{11,"rpt-sxh"},{12,"rpt-svu"}})return{id="zcl.sensors.sonoff",registrations=f}
