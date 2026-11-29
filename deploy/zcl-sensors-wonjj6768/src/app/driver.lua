local am,t,ak,aq,capabilities,aW,aC,C,F,G,O,aL,M,aw,at=require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local i,R,K,y,w,p,o,Q,as=aq.by_emit_name.power_poll_interval,1282,0,3,0,3,300,19,setmetatable({},{__mode="k"})








local function V()
local aA,n=ak.all(),{}for _,ba in pairs(aA)do
for _,d in pairs(ba)do
for _,aX in ipairs(d.additional_zcl_profiles or{})do
n[aX]=true
end
if d.zcl_clusters then
t.register_attributes_from_mappings(d.zcl_clusters)t.register_cluster_commands_from_mappings(d.zcl_clusters)t.prepare_mappings(d.zcl_clusters)end
end
end
return n
end
local n=V()
local function f(a)
local aY=as[a]if aY then
return aY
end
local ar,bf=a:get_manufacturer(),a:get_model()if not ar or not bf then
return nil
end
local d=ak.find(ar,bf)if not d then
return nil
end
local b=am.build_base_preset(d)for bj,q in pairs(d)do
if bj~="fingerprints"and b[bj]==nil then
b[bj]=q
end
end
if b.zcl_clusters then
t.prepare_mappings(b.zcl_clusters)end
as[a]=b
return b
end
local function ae(_,a)
local b=f(a)if b==nil then
return false
end
return b:apply_announce(a)
end
O.set_requester(function(a)
local aO=f(a).zcl_clusters
if t.find_mapping(aO,1,32)==nil then
local aG=t.find_mapping(aO,1,33)if aG~=nil then
return t.read_mapping(a,aG,{endpoint=a:get_endpoint(1)})end
end
return t.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=f(a)return b~=nil and b.zcl_clusters~=nil and
t.has_cluster(b.zcl_clusters,t.CLUSTER_POWER_CONFIGURATION)
end)
local function aj(a,d)
if type(d)~="table"or type(d.button_actions)~="table"then
return
end
local az=d.button_actions
for _,l in ipairs(F.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,l)then
a:emit_component_event({id=l},capabilities.button.supportedButtonValues(az))a:emit_component_event({id=l},capabilities.button.numberOfButtons{value=1})end
end
end
local function r(_,a,aH)
local b=f(a)if b then
b:apply_message(a,aH)end
end
local function ad()
local g,an={[am.EF00_CLUSTER]={[am.GET_DATA]=r,[am.SET_DATA_RESPONSE]=r,[am.REPORT_STATUS]=r,[am.ACTIVE_STATUS_REPORT]=r,[am.SET_TIME]=r,[am.CONNECTION_STATUS]=r,[am.MCU_VERSION_RESPONSE]=r}},t.build_zigbee_cluster_handlers(f)for ah,ax in pairs(an)do
g[ah]=g[ah]or{}for aV,bh in pairs(ax)do
g[ah][aV]=bh
end
end
return g
end
local ap,X={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"}},{[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"}}
local function aF(a)
return type(a)=="table"and(a.network_type==aW.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)=="string")
end
local function H(k,a)
if type(k)~="table"or type(a)~="table"or type(k.try_delete_device)~="function"then
return
end
if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(1,function()
k:try_delete_device(a.id)
end,string.format("delete unexpected child %s",tostring(a.id)))
return
end
k:try_delete_device(a.id)
end
local function ay(a,e,aP,q)
local b=f(a)if b==nil then
return false
end
local j=false
if b.datapoints then
j=b:send_named_mapping(a,aP,q,{component_id=e.component})or j
end
if b.zcl_clusters then
j=t.send_named_command(a,b.zcl_clusters,aP,q,{component_id=e.component,zcl_clusters=b.zcl_clusters,transition_time=aP=="brightness"and e.args and e.args.rate or nil})or j
end
if not j and b.protocol_writers and b.protocol_writers[aP]then
j=b.protocol_writers[aP](a,q,e)==true
end
return j
end
local function E(a)
return ak.find(a:get_manufacturer(),a:get_model())
end
local function ac(a)
local b=f(a)return b~=nil and b.zcl_clusters~=nil and t.has_cluster(b.zcl_clusters,t.CLUSTER_ON_OFF)
end
local function T(a,l)
if type(a)~="table"or type(a.get_endpoint_for_component_id)~="function"then
return 1
end
local J=a:get_endpoint_for_component_id(l or"main")if type(J)=="table"then
J=J[1]end
if type(J)~="number"then
return 1
end
return J
end
local function P(a)
local b=f(a)return b~=nil and b.zcl_clusters~=nil and t.has_cluster(b.zcl_clusters,R)
end
local function x(a,l,q)
local aa=l or"main"if type(a)~="table"or not a:supports_capability_by_id(capabilities.alarm.ID,aa)then
return
end
a:emit_component_event({id=aa},capabilities.alarm.alarm[q]())
end
local function v(a,e,bk)
local b,q=f(a),bk~="off"if b~=nil and b.alarm_command_modes==true then
q=bk
end
return ay(a,e,"alarm",q)
end
local function m(a,l,aQ,ag,aR,bd)
if not P(a)then
return false
end
local s=C.IASWD.types.SirenConfiguration(0)s:set_warning_mode(aQ)s:set_strobe(ag and 1 or 0)s:set_siren_level(aR)local J,e=T(a,l),C.IASWD.server.commands.StartWarning(a,s,aC.Uint16(bd or 0),aC.Uint8(0),C.IASWD.types.IaswdLevel(ag and p or w))a:send(e:to_endpoint(J))return true
end
local h=G.create{get_preset=f,send=ay,resolve_definition=E}
local function I(k,a,b)
if b==nil then
return
end
if type(b.configure)=="function"then
b.configure(k,a)end
b:start_configuration(a,k)if b.zcl_clusters and b.zcl_configure~=false then
t.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)=="table"then
for _,bi in ipairs(b.zcl_initial_writes)do
t.send_named_command(a,b.zcl_clusters,bi.name,bi.value)end
end
end
local function al(a,b)
if b and b.zcl_clusters then
t.start_runtime(a,b.zcl_clusters)t.emit_power_polling_state(a,b.zcl_clusters)if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(2,function()
t.emit_power_polling_state(a,b.zcl_clusters)
end,"zcl initial power polling state")
end
end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)=="function"then
b.runtime_start(a,b)end
end
local function D(a,d,av)
h.refresh_definitions(a)if av then
h.diagnose_bindings(a)end
aj(a,d)h.emit_numeric_metadata(a,d)h.emit_enum_metadata(a,d)
end
local function Z(a,l,S,bg)
if type(S)~="table"or S[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~="function"then
return
end
local b=f(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bg or 2,function()
for _,aN in ipairs(S)do
t.read_named_attribute(a,b.zcl_clusters,aN,{component_id=l})end
end,string.format("zcl delayed read %s",tostring(l or"main")))
end
local function B()end
local function U()
local g={}for _,aZ in ipairs(ap)do
local aB,cmd_name,be,L,aJ=aZ[1],aZ[2],aZ[3],aZ[4],aZ[5]if g[aB]==nil then
g[aB]={}end
g[aB][cmd_name]=function(_,a,e)
local q=L
if type(L)=="function"then
q=L(e)elseif type(L)=="string"and e.args and e.args[L]~=nil then
q=e.args[L]end
local b=f(a)if aJ and(b==nil or b.auto_on_before_light_command~=false)then
ay(a,e,"switch",true)end
local j=ay(a,e,be,q)if j then
local aI=X[aB ..":"..cmd_name]if aI~=nil then
Z(a,e.component,aI,2)end
end
end
end
h.register_handlers(g)local z={}for _,ai in pairs(ak.all())do
for _,d in pairs(ai)do
for _,af in ipairs(d.capability_commands or{})do
local u,command_name=af.capability_id,af.command_name

local Y=u ..":"..command_name
if not z[Y]then
z[Y]=true
g[u]=g[u]or{}local aM=g[u][command_name]
g[u][command_name]=function(k,a,e)
local b=f(a)for _,A in ipairs(b and b.capability_commands or{})do
if A.capability_id==u and A.command_name==command_name then
local q=A.value
if A.argument_name~=nil then
q=e.args and e.args[A.argument_name]or nil
end
return ay(a,e,A.mapping_name,q)end
end
if aM~=nil then return aM(k,a,e)end
end
end
end
end
end
g[capabilities.switch.ID]=g[capabilities.switch.ID]or{}
g[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(k,a,e)
M.route{driver=k,device=a,command=e,value=true,uses_zcl_on_off=ac,send_named=ay,
begin_power_poll_burst=function(ao)
local b=f(ao)if b~=nil and b.zcl_clusters~=nil and t.begin_power_poll_burst~=nil then
t.begin_power_poll_burst(ao,b.zcl_clusters)end
end,
after_ef00_switch_command=B,default_handler=aw}
end
g[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(k,a,e)
M.route{driver=k,device=a,command=e,value=false,uses_zcl_on_off=ac,send_named=ay,after_ef00_switch_command=B,default_handler=at}
end
g[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,e)
local j=m(a,e.component,K,false,w,0)if not j then
j=v(a,e,"off")end
if j then
x(a,e.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,e)
local j=m(a,e.component,y,false,p,o)if not j then
j=v(a,e,"siren")end
if j then
x(a,e.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,e)
local j=m(a,e.component,K,true,w,o)if not j then
j=v(a,e,"strobe")end
if j then
x(a,e.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,e)
local j=m(a,e.component,y,true,p,o)if not j then
j=v(a,e,"both")end
if j then
x(a,e.component,"both")end
end
}g[capabilities.energyMeter.ID]=g[capabilities.energyMeter.ID]or{}g[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
aL.handle_reset
g[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(k,a)
local b=f(a)if b==nil then
return
end
if type(b.parent_refresh)=="function"then
b.parent_refresh(a,b,k)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)=="function"then
b.zcl_refresh_before_read_all(a,b)end
t.read_all_attributes(a,b.zcl_clusters)end
end
}if i~=nil then
g[i.capability_id]=g[i.capability_id]or{}
g[i.capability_id][i.command_name]=function(_,a,e)
local b=f(a)if b==nil then
return
end
local q=e.args and e.args[i.argument_name]or nil
if b.zcl_clusters~=nil then
t.set_power_poll_interval(a,b.zcl_clusters,q)return
end
end
end
return g
end
local aE={supported_capabilities={},additional_zcl_profiles=n,zigbee_handlers={cluster=ad(),global=t.build_zigbee_global_handlers(f),attr=t.build_zigbee_attr_handlers(f),zdo={[Q]=ae}},lifecycle_handlers={
init=function(k,a)
if aF(a)then
H(k,a)return
end
local d=E(a)local N=d and d.valid_parent_profiles
if d and d.profile and a.profile.id~=d.profile and
not(type(d.parent_profile_matches)=="function"and d.parent_profile_matches(a))and
(type(N)~="table"or N[a.profile.id]~=true)then
a:try_update_metadata{profile=d.profile}end
F.apply(a,d)D(a,d,true)h.emit_driver_message(a,"Custom motion controls initialized.")local b=f(a)al(a,b)O.start_daily(a)h.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(k,a)
I(k,a,f(a))
end,
driverSwitched=function(k,a)
local b=f(a)if b==nil then
return
end
I(k,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(k,a,_,aU)
if not aU.old_st_store then
return
end
local d,ab=E(a),a.profile.id~=aU.old_st_store.profile.id
if ab then
F.apply(a,d)I(k,a,f(a))end
local b=f(a)if d~=nil and type(d.preferences_changed)=="function"then
d.preferences_changed(a,aU.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,aU.old_st_store.preferences)if b.zcl_clusters then
t.emit_power_polling_state(a,b.zcl_clusters)end
end
O.start_daily(a)D(a,d,ab)
end
},capability_handlers=U(),health_check=false}local aK=require"st.zigbee"local k=aK("tuya-universal",aE)local aD=k.zigbee_message_dispatcher
local bc=aD.dispatch
function aD:dispatch(k,a,au,...)
if t.retry_reporting_on_rx then t.retry_reporting_on_rx(a,au)end
local b=f(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,au)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,"main")then
local aS={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(au.lqi.value,aS))if au.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=au.rssi.value,unit="dBm"},aS))end
end
return bc(self,k,a,au,...)
end
k:run()
