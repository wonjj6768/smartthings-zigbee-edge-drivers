local ar,u,ap,av,capabilities,be,aH,G,z,K,T,aT,R,aC,az=require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local j,y,J,W,P,C,A,p,o,V,ax=av.by_emit_name.power_poll_interval,"_presetLevel",50,1282,0,3,0,3,300,19,setmetatable({},{__mode="k"})









local function aa()
local aF,n=ap.all(),{}for _,bj in pairs(aF)do
for _,e in pairs(bj)do
for _,bf in ipairs(e.additional_zcl_profiles or{})do
n[bf]=true
end
if e.zcl_clusters then
u.register_attributes_from_mappings(e.zcl_clusters)u.register_cluster_commands_from_mappings(e.zcl_clusters)u.prepare_mappings(e.zcl_clusters)end
end
end
return n
end
local n=aa()
local function g(a)
local bg=ax[a]if bg then
return bg
end
local aw,bo=a:get_manufacturer(),a:get_model()if not aw or not bo then
return nil
end
local e=ap.find(aw,bo)if not e then
return nil
end
local b=ar.build_base_preset(e)for bs,q in pairs(e)do
if bs~="fingerprints"and b[bs]==nil then
b[bs]=q
end
end
if b.zcl_clusters then
u.prepare_mappings(b.zcl_clusters)end
ax[a]=b
return b
end
local function aj(_,a)
local b=g(a)if b==nil then
return false
end
return b:apply_announce(a)
end
T.set_requester(function(a)
local aW=g(a).zcl_clusters
if u.find_mapping(aW,1,32)==nil then
local aM=u.find_mapping(aW,1,33)if aM~=nil then
return u.read_mapping(a,aM,{endpoint=a:get_endpoint(1)})end
end
return u.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and
u.has_cluster(b.zcl_clusters,u.CLUSTER_POWER_CONFIGURATION)
end)
local function M(f)
return string.format("%s:%s",y,tostring(f or"main"))
end
local function r(a,f)
f=f or"main"local bi=a:get_latest_state(f,capabilities.windowShadePreset.ID,"position")if type(bi)=="number"then
return bi
end
local aO=a:get_field(M(f))if type(aO)~="number"then
aO=a:get_field(y)end
if type(aO)=="number"then
return aO
end
local aN=a.preferences and a.preferences.presetPosition or nil
if type(aN)=="number"then
return aN
end
return J
end
local function w(a)
for _,f in ipairs(z.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.windowShadePreset.ID,f)then
a:emit_component_event({id=f},capabilities.windowShadePreset.position(r(a,f)))end
end
end
local function ao(a,e)
if type(e)~="table"or type(e.button_actions)~="table"then
return
end
local aE=e.button_actions
for _,f in ipairs(z.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,f)then
a:emit_component_event({id=f},capabilities.button.supportedButtonValues(aE))a:emit_component_event({id=f},capabilities.button.numberOfButtons{value=1})end
end
end
local function s(_,a,aP)
local b=g(a)if b then
b:apply_message(a,aP)end
end
local function ai()
local h,as={[ar.EF00_CLUSTER]={[ar.GET_DATA]=s,[ar.SET_DATA_RESPONSE]=s,[ar.REPORT_STATUS]=s,[ar.ACTIVE_STATUS_REPORT]=s,[ar.SET_TIME]=s,[ar.CONNECTION_STATUS]=s,[ar.MCU_VERSION_RESPONSE]=s}},u.build_zigbee_cluster_handlers(g)for am,aD in pairs(as)do
h[am]=h[am]or{}for bd,bq in pairs(aD)do
h[am][bd]=bq
end
end
return h
end
local au,ac={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.windowShade.ID,"open","cover_state","open"},{capabilities.windowShade.ID,"close","cover_state","close"},{capabilities.windowShade.ID,"pause","cover_state","stop"},{capabilities.windowShadeLevel.ID,"setShadeLevel","cover_position","shadeLevel"},{capabilities.windowShadeTiltLevel.ID,"setShadeTiltLevel","cover_tilt","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"}},{[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"}}
local function aK(a)
return type(a)=="table"and(a.network_type==be.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)=="string")
end
local function L(l,a)
if type(l)~="table"or type(a)~="table"or type(l.try_delete_device)~="function"then
return
end
if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(1,function()
l:try_delete_device(a.id)
end,string.format("delete unexpected child %s",tostring(a.id)))
return
end
l:try_delete_device(a.id)
end
local function ay(a,d,aX,q)
local b=g(a)if b==nil then
return false
end
local k=false
if b.datapoints then
k=b:send_named_mapping(a,aX,q,{component_id=d.component})or k
end
if b.zcl_clusters then
k=u.send_named_command(a,b.zcl_clusters,aX,q,{component_id=d.component,zcl_clusters=b.zcl_clusters,transition_time=aX=="brightness"and d.args and d.args.rate or nil})or k
end
if not k and b.protocol_writers and b.protocol_writers[aX]then
k=b.protocol_writers[aX](a,q,d)==true
end
return k
end
local function I(a)
return ap.find(a:get_manufacturer(),a:get_model())
end
local function ah(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and u.has_cluster(b.zcl_clusters,u.CLUSTER_ON_OFF)
end
local function Y(a,f)
if type(a)~="table"or type(a.get_endpoint_for_component_id)~="function"then
return 1
end
local O=a:get_endpoint_for_component_id(f or"main")if type(O)=="table"then
O=O[1]end
if type(O)~="number"then
return 1
end
return O
end
local function U(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and u.has_cluster(b.zcl_clusters,W)
end
local function B(a,f,q)
local af=f or"main"if type(a)~="table"or not a:supports_capability_by_id(capabilities.alarm.ID,af)then
return
end
a:emit_component_event({id=af},capabilities.alarm.alarm[q]())
end
local function x(a,d,bt)
local b,q=g(a),bt~="off"if b~=nil and b.alarm_command_modes==true then
q=bt
end
return ay(a,d,"alarm",q)
end
local function m(a,f,aY,al,ba,bm)
if not U(a)then
return false
end
local t=G.IASWD.types.SirenConfiguration(0)t:set_warning_mode(aY)t:set_strobe(al and 1 or 0)t:set_siren_level(ba)local O,d=Y(a,f),G.IASWD.server.commands.StartWarning(a,t,aH.Uint16(bm or 0),aH.Uint8(0),G.IASWD.types.IaswdLevel(al and p or A))a:send(d:to_endpoint(O))return true
end
local i=K.create{get_preset=g,send=ay,resolve_definition=I}
local function N(l,a,b)
if b==nil then
return
end
if type(b.configure)=="function"then
b.configure(l,a)end
b:start_configuration(a,l)if b.zcl_clusters and b.zcl_configure~=false then
u.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)=="table"then
for _,br in ipairs(b.zcl_initial_writes)do
u.send_named_command(a,b.zcl_clusters,br.name,br.value)end
end
end
local function aq(a,b)
if b and b.zcl_clusters then
u.start_runtime(a,b.zcl_clusters)u.emit_power_polling_state(a,b.zcl_clusters)if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(2,function()
u.emit_power_polling_state(a,b.zcl_clusters)
end,"zcl initial power polling state")
end
end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)=="function"then
b.runtime_start(a,b)end
end
local function H(a,e,aB)
i.refresh_definitions(a)if aB then
i.diagnose_bindings(a)end
ao(a,e)i.emit_numeric_metadata(a,e)i.emit_enum_metadata(a,e)
end
local function ae(a,f,X,bp)
if type(X)~="table"or X[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~="function"then
return
end
local b=g(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bp or 2,function()
for _,aV in ipairs(X)do
u.read_named_attribute(a,b.zcl_clusters,aV,{component_id=f})end
end,string.format("zcl delayed read %s",tostring(f or"main")))
end
local function F()end
local function Z()
local h={}for _,bh in ipairs(au)do
local aG,cmd_name,bn,Q,aR=bh[1],bh[2],bh[3],bh[4],bh[5]if h[aG]==nil then
h[aG]={}end
h[aG][cmd_name]=function(_,a,d)
local q=Q
if type(Q)=="function"then
q=Q(d)elseif type(Q)=="string"and d.args and d.args[Q]~=nil then
q=d.args[Q]end
local b=g(a)if aR and(b==nil or b.auto_on_before_light_command~=false)then
ay(a,d,"switch",true)end
local k=ay(a,d,bn,q)if k then
local aQ=ac[aG ..":"..cmd_name]if aQ~=nil then
ae(a,d.component,aQ,2)end
end
end
end
i.register_handlers(h)local D={}for _,an in pairs(ap.all())do
for _,e in pairs(an)do
for _,ak in ipairs(e.capability_commands or{})do
local v,command_name=ak.capability_id,ak.command_name

local ad=v ..":"..command_name
if not D[ad]then
D[ad]=true
h[v]=h[v]or{}local aU=h[v][command_name]
h[v][command_name]=function(l,a,d)
local b=g(a)for _,E in ipairs(b and b.capability_commands or{})do
if E.capability_id==v and E.command_name==command_name then
local q=E.value
if E.argument_name~=nil then
q=d.args and d.args[E.argument_name]or nil
end
return ay(a,d,E.mapping_name,q)end
end
if aU~=nil then return aU(l,a,d)end
end
end
end
end
end
h[capabilities.switch.ID]=h[capabilities.switch.ID]or{}
h[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(l,a,d)
R.route{driver=l,device=a,command=d,value=true,uses_zcl_on_off=ah,send_named=ay,
begin_power_poll_burst=function(at)
local b=g(at)if b~=nil and b.zcl_clusters~=nil and u.begin_power_poll_burst~=nil then
u.begin_power_poll_burst(at,b.zcl_clusters)end
end,
after_ef00_switch_command=F,default_handler=aC}
end
h[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(l,a,d)
R.route{driver=l,device=a,command=d,value=false,uses_zcl_on_off=ah,send_named=ay,after_ef00_switch_command=F,default_handler=az}
end
h[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,d)
local k=m(a,d.component,P,false,A,0)if not k then
k=x(a,d,"off")end
if k then
B(a,d.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,d)
local k=m(a,d.component,C,false,p,o)if not k then
k=x(a,d,"siren")end
if k then
B(a,d.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,d)
local k=m(a,d.component,P,true,A,o)if not k then
k=x(a,d,"strobe")end
if k then
B(a,d.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,d)
local k=m(a,d.component,C,true,p,o)if not k then
k=x(a,d,"both")end
if k then
B(a,d.component,"both")end
end
}h[capabilities.windowShadePreset.ID]={
[capabilities.windowShadePreset.commands.setPresetPosition.NAME]=function(_,a,d)
local aL=d.args and d.args.position or nil
if type(aL)~="number"then
return
end
a:set_field(M(d.component),aL,{persist=true})a:emit_component_event({id=d.component},capabilities.windowShadePreset.position(aL))
end,
[capabilities.windowShadePreset.commands.presetPosition.NAME]=function(_,a,d)
local aL=r(a,d.component)ay(a,d,"cover_position",aL)
end
}h[capabilities.energyMeter.ID]=h[capabilities.energyMeter.ID]or{}h[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
aT.handle_reset
h[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(l,a)
local b=g(a)if b==nil then
return
end
if type(b.parent_refresh)=="function"then
b.parent_refresh(a,b,l)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)=="function"then
b.zcl_refresh_before_read_all(a,b)end
u.read_all_attributes(a,b.zcl_clusters)end
end
}if j~=nil then
h[j.capability_id]=h[j.capability_id]or{}
h[j.capability_id][j.command_name]=function(_,a,d)
local b=g(a)if b==nil then
return
end
local q=d.args and d.args[j.argument_name]or nil
if b.zcl_clusters~=nil then
u.set_power_poll_interval(a,b.zcl_clusters,q)return
end
end
end
return h
end
local aJ={supported_capabilities={},additional_zcl_profiles=n,zigbee_handlers={cluster=ai(),global=u.build_zigbee_global_handlers(g),attr=u.build_zigbee_attr_handlers(g),zdo={[V]=aj}},lifecycle_handlers={
init=function(l,a)
if aK(a)then
L(l,a)return
end
local e=I(a)local S=e and e.valid_parent_profiles
if e and e.profile and a.profile.id~=e.profile and
not(type(e.parent_profile_matches)=="function"and e.parent_profile_matches(a))and
(type(S)~="table"or S[a.profile.id]~=true)then
a:try_update_metadata{profile=e.profile}end
z.apply(a,e)H(a,e,true)i.emit_driver_message(a,"Custom motion controls initialized.")local b=g(a)aq(a,b)T.start_daily(a)w(a)i.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(l,a)
N(l,a,g(a))
end,
driverSwitched=function(l,a)
local b=g(a)if b==nil then
return
end
N(l,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(l,a,_,bc)
if not bc.old_st_store then
return
end
local e,ag=I(a),a.profile.id~=bc.old_st_store.profile.id
if ag then
z.apply(a,e)N(l,a,g(a))end
local b=g(a)if e~=nil and type(e.preferences_changed)=="function"then
e.preferences_changed(a,bc.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bc.old_st_store.preferences)if b.zcl_clusters then
u.emit_power_polling_state(a,b.zcl_clusters)end
end
T.start_daily(a)w(a)H(a,e,ag)
end
},capability_handlers=Z(),health_check=false}local aS=require"st.zigbee"local l=aS("tuya-universal",aJ)local aI=l.zigbee_message_dispatcher
local bl=aI.dispatch
function aI:dispatch(l,a,aA,...)
if u.retry_reporting_on_rx then u.retry_reporting_on_rx(a,aA)end
local b=g(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,aA)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,"main")then
local bb={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(aA.lqi.value,bb))if aA.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=aA.rssi.value,unit="dBm"},bb))end
end
return bl(self,l,a,aA,...)
end
l:run()
