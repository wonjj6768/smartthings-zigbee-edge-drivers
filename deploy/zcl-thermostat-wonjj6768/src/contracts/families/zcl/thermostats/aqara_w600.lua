local J,M,c,q,j,e,aj=require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.aqara_w600",require"contracts.helpers.aqara_w600_codec",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base"local x,U=M.definition_registry()local z,l,X,o,b,R={},{},4447,64704,513,"concertmirror08464."

local function s(cluster,attribute,name,r,g)
g=g or{}g.name,g.data_type,g.endpoint=name,r,g.endpoint or 1
g.read_on_configure,g.read_on_refresh=false,false
if cluster==o then g.mfg_code=X end
local L=g.handler
if L and r then
g.handler=function(a,t,m,i)
local Q=m and m.zb_rx
if Q then
local S,aa=Q.body.zcl_header,false
local G=S.frame_ctrl:is_mfg_specific_set()and S.mfg_code.value or nil
if Q.address_header.src_endpoint.value~=g.endpoint
or Q.address_header.cluster.value~=cluster or G~=g.mfg_code then return end
for _,I in ipairs(Q.body.zcl_body.attr_records or{})do
if I.attr_id.value==attribute then
aa=true
if not I.data_type or I.data_type.value~=r.ID then return end
end
end
if not aa then return end
elseif m and m.typed_value and m.typed_value.ID~=r.ID then return end
return L(a,t,m,i)
end
end
local i=J.cluster_attribute(cluster,attribute,g)z[#z+1]=i
return i
end
local function N(cluster,attribute)
return function(a,d,m)c.observe(a,cluster,attribute,d,m)end
end
local function n(cluster,attribute,name,r,ad)
return s(cluster,attribute,name,r,{write_only=true,suppress_optimistic_state=true,
sender=function(a,_,d)
return c.run(a,name,function()return ad(a,d)end)
end
})
end
local function p(suffix,attribute,i,command)
l[#l+1]={capability_id=R .."aqaraW600"..suffix,command_name=command or("set"..attribute:sub(1,1):upper()..attribute:sub(2)),mapping_name=i,argument_name=attribute,value=attribute==nil and true or nil}
end
local function y(a,d,u)
d=c.scalar(d)if type(d)~="number"or d==-32768 or d<-27315 or d>32767 then return end
local Z=j.temperatureMeasurement.temperature{value=d/100,unit="C"}if u=="internal"then a:emit_component_event({id="internal"},Z)else a:emit_event(Z)end
end
s(b,0,"local_temperature",e.Int16,{read_only=true,reporting_defaults={minimum_interval=0,maximum_interval=3600,reportable_change=10},
handler=function(a,d)y(a,d)end})
s(b,0,"internal_temperature",e.Int16,{read_only=true,endpoint=2,component="internal",
handler=function(a,d)y(a,d,"internal")end})
s(b,18,"observed_heating_setpoint",e.Int16,{read_only=true,reporting_defaults={minimum_interval=0,maximum_interval=3600,reportable_change=10},
handler=function(a,t,m)
local d=c.scalar(t)if q.number(d,500,3000)then
a:emit_event(j.thermostatHeatingSetpoint.heatingSetpoint{value=d/100,unit="C"})c.observe(a,b,18,t,m)end
end})
n(b,nil,"current_heating_setpoint",e.Int16,c.set_setpoint)n(o,nil,"system_mode",e.Uint8,c.set_mode)for _,ag in ipairs{"off","heat","auto"}do
l[#l+1]={capability_id="thermostatMode",command_name=ag,mapping_name="system_mode",value=ag}end
l[#l+1]={capability_id="thermostatMode",command_name="setThermostatMode",mapping_name="system_mode",argument_name="mode"}l[#l+1]={capability_id="thermostatHeatingSetpoint",command_name="setHeatingSetpoint",mapping_name="current_heating_setpoint",argument_name="setpoint"}for _,item in ipairs{{625,"observed_heating_enable",e.Uint8},{637,"observed_schedule",e.Uint8},{785,"observed_preset",e.Uint8},{791,"observed_preset_table",e.OctetString},{640,"observed_sensor_source",e.Uint8},{638,"aqara_w600_external_temperature_problem",e.Uint8},{65522,"observed_external_sensor_request",e.OctetString},{864,"aqara_w600_valve_position",e.SinglePrecisionFloat},{247,"observed_heartbeat",e.OctetString}}do
s(o,item[1],item[2],item[3],{read_only=true,handler=N(o,item[1])})end
s(b,35,"aqara_w600_override_active",e.Enum8,{read_only=true,handler=N(b,35)})s(b,41,"observed_running_state",e.Bitmap16,{read_only=true,
handler=function(a,t)
local d=c.scalar(t)if d==0 or d==1 then
a:emit_event(j.thermostatOperatingState.thermostatOperatingState(d==1 and"heating"or"idle"))end
end})
local function D(suffix,attribute,name,cluster,id,r,ab,ac,A)
local w="aqara_w600_"..name
s(cluster,id,"observed_"..name,r,{read_only=true,handler=function(a,t)
local d=c.scalar(t)local F=ab(d)if F~=nil then c.publish(a,suffix,F)end
end})
n(cluster,nil,w,r,function(a,d)
if A and not q.number(d,A[1],A[2],A[3])then return false end
local K=ac(d)if K==nil then return false end
return c.write(a,cluster,id,r,K,cluster==o and X or nil)
end)
p(suffix,attribute,w)
end
D("TemperatureCalibration","temperatureCalibration","temperature_calibration",b,16,e.Int8,
function(v)if q.number(v,-50,50)then return v/10 end end,
function(v)return math.floor(v*10+0.5)end,{-5,5,0.1})
s(b,36,"observed_hold_duration",e.Uint16,{read_only=true,
handler=function(a,t)
local d=c.scalar(t)if q.number(d,0,65535,1)then c.publish(a,"HoldDuration",d)end
end})
n(b,nil,"aqara_w600_hold_duration",e.Uint16,function(a,d)
if not q.number(d,0,65535,1)then return false end
local tx=aj.write_attribute(a,e.ClusterId(b),e.AttributeId(36),e.Uint16(d))tx.body.zcl_header.cmd=e.ZCLCommandId(3)a:send(tx:to_endpoint(1))J.read_attribute(a,b,36,1)return true
end)
p("HoldDuration","holdDuration","aqara_w600_hold_duration")for _,item in ipairs{{"TemperatureControlAlert","temperatureControlAlert","temperature_control_alert",628,"ON","OFF"},{"DisplayFlip","displayFlip","display_flip",816,"ON","OFF"},{"WindowDetection","windowDetection","window_detection",627,"ON","OFF"},{"ChildLock","childLock","child_lock",631,"LOCK","UNLOCK"}}do
D(item[1],item[2],item[3],o,item[4],e.Uint8,
function(v)if v==1 then return item[5]elseif v==0 then return item[6]end end,
function(v)if v==item[5]then return 1 elseif v==item[6]then return 0 end end)
end
D("AntiFreezeTemperature","antiFreezeTemperature","anti_freeze_temperature",o,633,e.Uint32,
function(v)if q.number(v,500,1500)then return v/100 end end,
function(v)return math.floor(v*100+0.5)end,{5,15,0.5})
local ah={{"Preset","preset","preset",c.set_preset},{"Schedule","schedule","schedule",c.set_schedule},{"SensorSource","sensorSource","sensor_source",c.set_source},{"ExternalTemperature","externalTemperature","external_temperature",c.set_external,e.OctetString}}for _,item in ipairs(ah)do
n(o,nil,"aqara_w600_"..item[3],item[5]or e.Uint8,item[4])p(item[1],item[2],"aqara_w600_"..item[3])end
local suffixes={home="Home",away="Away",sleep="Sleep",vacation="Vacation",wind_down="WindDown"}for _,preset in ipairs(q.presets)do
local i="aqara_w600_preset_"..preset.."_temperature"
n(o,nil,i,e.OctetString,function(a,d)
return c.set_preset_temperature(a,preset,d)
end)
p(suffixes[preset].."Temperature","preset"..suffixes[preset].."Temperature",i)end
for _,day in ipairs(q.days)do
local suffix,i=day:sub(1,1):upper()..day:sub(2),"aqara_w600_weekly_schedule_"..day
n(25,nil,i,e.CharString,function(a,d)return c.set_day(a,day,d)end)
p("WeeklySchedule"..suffix,"weeklySchedule"..suffix,i)end
n(o,nil,"aqara_w600_calibrate",e.Uint8,function(a)return c.write(a,o,624,e.Uint8,1,X,false)end)
p("Calibrate",nil,"aqara_w600_calibrate","calibrate")
n(25,nil,"aqara_w600_save_schedule",e.OctetString,function(a)return c.save(a,false)end)
n(25,nil,"aqara_w600_clear_schedule",e.OctetString,function(a)return c.save(a,true)end)
p("SaveSchedule",nil,"aqara_w600_save_schedule","saveSchedule")p("ClearSchedule",nil,"aqara_w600_clear_schedule","clearSchedule")
n(3,nil,"aqara_w600_identify",e.Uint16,function(a)
return J.send_raw_cluster_command(a,3,0,string.pack("<I2",3),1)
end)
p("Identify",nil,"aqara_w600_identify","identify")s(o,635,"aqara_w600_calibration_status",e.Uint8,{read_only=true,
handler=function(a,t)
local d=({[0]="not_ready","ready","error","in_progress"})[c.scalar(t)]c.publish(a,"CalibrationStatus",d)
end})
for _,name in ipairs{"valve_alarm","window_open"}do
s(o,247,"aqara_w600_"..name,e.OctetString,{read_only=true})end
for _,command in ipairs{1,3,6}do
s(25,nil,"w600_ota_receive_"..command,nil,{read_only=true,command_id=command,
command_extractor=function(Q,a)
c.run(a,"OTA receive",function()c.ota_rx(a,Q)end)
end})
end
local P={{b,0,1},{b,0,2},{b,18,1},{b,16,1},{b,35,1},{b,36,1}}for _,attribute in ipairs{247,625,637,785,791,640,638,864,635,628,816,627,631,633}do P[#P+1]={o,attribute,1,X}end
local function O(a)
for _,item in ipairs(P)do
if item[3]~=2 or a:supports_server_cluster(b,2)then
J.read_attribute(a,item[1],item[2],item[3],item[4])end
end
end
local af={profile="thermostats-aqara-w600",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,zcl_clusters=z,capability_commands=l,thermostat_supported_modes={"off","heat","auto"},heating_setpoint_range={minimum=5,maximum=30,step=0.5,unit="C"},
component_to_endpoint=function(_,u)return u=="internal"and 2 or 1 end,
endpoint_to_component=function(_,T)return T==2 and"internal"or"main"end,
zigbee_message_handler=function(a,Q)
c.run(a,"Time response",function()c.message(a,Q)end)
end,
announce_handler=function(a)c.clear_external(a);return true end,
runtime_start=function(a)
c.start(a)a:emit_event(j.thermostatMode.supportedThermostatModes{"off","heat","auto"})a:emit_event(j.thermostatOperatingState.supportedThermostatOperatingStates{"idle","heating"})a:emit_event(j.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=5,maximum=30,step=0.5},unit="C"})
end,
parent_refresh=O,
configure=function(ae,a)
J.bind_cluster(a,b,ae.environment_info.hub_zigbee_eui,1)for _,attribute in ipairs{0,18}do
J.configure_reporting(a,{cluster=b,attribute=attribute,data_type=e.Int16,minimum_interval=0,maximum_interval=3600,reportable_change=10},1)end
O(a)
end
}U(af,{M.create_fingerprint("Aqara","lumi.airrtc.aeu005")})J.attach_reporting_capabilities(x,{{1,"rpt-lawn"}})return{id="zcl.thermostats.aqara_w600",registrations=x}
