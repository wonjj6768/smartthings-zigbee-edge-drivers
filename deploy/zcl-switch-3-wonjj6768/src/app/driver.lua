local I,aB,ba,m,r,aq,v,ao,av,capabilities,bg,aI,E,aE,J,K,S,aT,Q,aA,ay="main","string","number","function","table",require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"runtime.standard_invalid",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local i,V,O,A,y,q,p,U,ax=av.by_emit_name.power_poll_interval,1282,0,3,0,3,300,19,setmetatable({},{__mode="k"})








local function Z()
local aG,o=ao.all(),{}
local function aY(d)
for _,bh in ipairs(d.additional_zcl_profiles or{})do
o[bh]=true
end
if d.zcl_clusters then
v.register_attributes_from_mappings(d.zcl_clusters)v.register_cluster_commands_from_mappings(d.zcl_clusters)v.prepare_mappings(d.zcl_clusters)end
for _,aN in ipairs(d.device_variants or{})do aY(aN.definition)end
end
for _,bj in pairs(aG)do
for _,d in pairs(bj)do
aY(d)end
end
return o
end
local o=Z()
local function f(a)
local aS,aw,bo=ax[a],a:get_manufacturer(),a:get_model()if not aw or not bo then
return nil
end
local d=ao.find(aw,bo,a)if not d then
return nil
end
if aS and aS._definition==d then return aS end
local b=aq.build_base_preset(d)for bs,s in pairs(d)do
if bs~="fingerprints"and b[bs]==nil then
b[bs]=s
end
end
if b.zcl_clusters then
v.prepare_mappings(b.zcl_clusters)end
b._definition=d
ax[a]=b
return b
end
local function ai(_,a)
local b=f(a)if b==nil then
return false
end
return b:apply_announce(a)
end
S.set_requester(function(a)
local aW=f(a).zcl_clusters
if v.find_mapping(aW,1,32)==nil then
local aM=v.find_mapping(aW,1,33)if aM~=nil then
return v.read_mapping(a,aM,{endpoint=a:get_endpoint(1)})end
end
return v.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=f(a)return b~=nil and b.zcl_clusters~=nil and
v.has_cluster(b.zcl_clusters,v.CLUSTER_POWER_CONFIGURATION)
end)
local function an(a,d)
if type(d)~=r or type(d.button_actions)~=r then
return
end
local aF=d.button_actions
for _,l in ipairs(J.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,l)then
a:emit_component_event({id=l},capabilities.button.supportedButtonValues(aF))a:emit_component_event({id=l},capabilities.button.numberOfButtons{value=1})end
end
end
local function t(_,a,aO)
local b=f(a)if b then
b:apply_message(a,aO)end
end
local function ah()
local g,as={[aq.EF00_CLUSTER]={[aq.GET_DATA]=t,[aq.SET_DATA_RESPONSE]=t,[aq.REPORT_STATUS]=t,[aq.ACTIVE_STATUS_REPORT]=t,[aq.SET_TIME]=t,[aq.CONNECTION_STATUS]=t,[aq.MCU_VERSION_RESPONSE]=t}},v.build_zigbee_cluster_handlers(f)for al,aC in pairs(as)do
g[al]=g[al]or{}for bf,bq in pairs(aC)do
g[al][bf]=bq
end
end
return g
end
local au,ab={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"}},{[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"}}
local function aL(a)
return type(a)==r and(a.network_type==bg.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)==aB)
end
local function L(k,a)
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
local function aD(a,e,aX,s)
local b=f(a)if b==nil then
return false
end
local j=false
if b.datapoints then
j=b:send_named_mapping(a,aX,s,{component_id=e.component})or j
end
if b.zcl_clusters then
j=v.send_named_command(a,b.zcl_clusters,aX,s,{component_id=e.component,zcl_clusters=b.zcl_clusters,transition_time=aX=="brightness"and e.args and e.args.rate or nil})or j
end
if not j and b.protocol_writers and b.protocol_writers[aX]then
j=b.protocol_writers[aX](a,s,e)==true
end
return j
end
local function H(a)
return ao.find(a:get_manufacturer(),a:get_model(),a)
end
local function ag(a)
local b=f(a)return b~=nil and b.zcl_clusters~=nil and v.has_cluster(b.zcl_clusters,v.CLUSTER_ON_OFF)
end
local function X(a,l)
if type(a)~=r or type(a.get_endpoint_for_component_id)~=m then
return 1
end
local N=a:get_endpoint_for_component_id(l or I)if type(N)==r then
N=N[1]end
if type(N)~=ba then
return 1
end
return N
end
local function T(a)
local b=f(a)return b~=nil and b.zcl_clusters~=nil and v.has_cluster(b.zcl_clusters,V)
end
local function z(a,l,s)
local ae=l or I
if type(a)~=r or not a:supports_capability_by_id(capabilities.alarm.ID,ae)then
return
end
a:emit_component_event({id=ae},capabilities.alarm.alarm[s]())
end
local function x(a,e,bt)
local b,s=f(a),bt~="off"if b~=nil and b.alarm_command_modes==true then
s=bt
end
return aD(a,e,"alarm",s)
end
local function n(a,l,aZ,ak,bc,bm)
if not T(a)then
return false
end
local u=E.IASWD.types.SirenConfiguration(0)u:set_warning_mode(aZ)u:set_strobe(ak and 1 or 0)u:set_siren_level(bc)local N,e=X(a,l),E.IASWD.server.commands.StartWarning(a,u,aI.Uint16(bm or 0),aI.Uint8(0),E.IASWD.types.IaswdLevel(ak and q or y))a:send(e:to_endpoint(N))return true
end
local h=K.create{get_preset=f,send=aD,resolve_definition=H}
local function M(k,a,b)
if b==nil then
return
end
if type(b.configure)==m then
b.configure(k,a)end
b:start_configuration(a,k)if b.zcl_clusters and b.zcl_configure~=false then
v.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)==r then
for _,br in ipairs(b.zcl_initial_writes)do
v.send_named_command(a,b.zcl_clusters,br.name,br.value)end
end
end
local function ap(a,b)
if b and b.zcl_clusters then
v.start_runtime(a,b.zcl_clusters)v.emit_power_polling_state(a,b.zcl_clusters)if a.thread~=nil and type(a.thread.call_with_delay)==m then
a.thread:call_with_delay(2,function()
v.emit_power_polling_state(a,b.zcl_clusters)
end,"zcl initial power polling state")
end
end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)==m then
b.runtime_start(a,b)end
end
local function F(a,d,az)
h.refresh_definitions(a)if az then
h.diagnose_bindings(a)end
an(a,d)h.emit_numeric_metadata(a,d)h.emit_enum_metadata(a,d)
end
local function ad(a,l,W,bp)
if type(W)~=r or W[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~=m then
return
end
local b=f(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bp or 2,function()
for _,aV in ipairs(W)do
v.read_named_attribute(a,b.zcl_clusters,aV,{component_id=l})end
end,string.format("zcl delayed read %s",tostring(l or I)))
end
local function D()end
local function Y()
local g={}for _,bi in ipairs(au)do
local aH,cmd_name,bn,P,aQ=bi[1],bi[2],bi[3],bi[4],bi[5]if g[aH]==nil then
g[aH]={}end
g[aH][cmd_name]=function(_,a,e)
local s=P
if type(P)==m then
s=P(e)elseif type(P)==aB and e.args and e.args[P]~=nil then
s=e.args[P]end
local b=f(a)if aQ and(b==nil or b.auto_on_before_light_command~=false)then
aD(a,e,"switch",true)end
local j=aD(a,e,bn,s)if j then
local aP=ab[aH ..":"..cmd_name]if aP~=nil then
ad(a,e.component,aP,2)end
end
end
end
h.register_handlers(g)local B={}
local function G(d)
for _,aj in ipairs(d.capability_commands or{})do
local w,command_name=aj.capability_id,aj.command_name

local ac=w ..":"..command_name
if not B[ac]then
B[ac]=true
g[w]=g[w]or{}local aU=g[w][command_name]
g[w][command_name]=function(k,a,e)
local b=f(a)for _,C in ipairs(b and b.capability_commands or{})do
if C.capability_id==w and C.command_name==command_name then
local s=C.value
if C.argument_name~=nil then
s=e.args and e.args[C.argument_name]or nil
end
return aD(a,e,C.mapping_name,s)end
end
if aU~=nil then return aU(k,a,e)end
end
end
end
for _,aN in ipairs(d.device_variants or{})do G(aN.definition)end
end
for _,am in pairs(ao.all())do
for _,d in pairs(am)do G(d)end
end
g[capabilities.switch.ID]=g[capabilities.switch.ID]or{}
g[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(k,a,e)
Q.route{driver=k,device=a,command=e,value=true,uses_zcl_on_off=ag,send_named=aD,
begin_power_poll_burst=function(at)
local b=f(at)if b~=nil and b.zcl_clusters~=nil and v.begin_power_poll_burst~=nil then
v.begin_power_poll_burst(at,b.zcl_clusters)end
end,
after_ef00_switch_command=D,default_handler=aA}
end
g[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(k,a,e)
Q.route{driver=k,device=a,command=e,value=false,uses_zcl_on_off=ag,send_named=aD,after_ef00_switch_command=D,default_handler=ay}
end
g[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,e)
local j=n(a,e.component,O,false,y,0)if not j then
j=x(a,e,"off")end
if j then
z(a,e.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,e)
local j=n(a,e.component,A,false,q,p)if not j then
j=x(a,e,"siren")end
if j then
z(a,e.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,e)
local j=n(a,e.component,O,true,y,p)if not j then
j=x(a,e,"strobe")end
if j then
z(a,e.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,e)
local j=n(a,e.component,A,true,q,p)if not j then
j=x(a,e,"both")end
if j then
z(a,e.component,"both")end
end
}g[capabilities.energyMeter.ID]=g[capabilities.energyMeter.ID]or{}g[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
aT.handle_reset
g[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(k,a)
local b=f(a)if b==nil then
return
end
if type(b.parent_refresh)==m then
b.parent_refresh(a,b,k)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)==m then
b.zcl_refresh_before_read_all(a,b)end
v.read_all_attributes(a,b.zcl_clusters)end
end
}if i~=nil then
g[i.capability_id]=g[i.capability_id]or{}
g[i.capability_id][i.command_name]=function(_,a,e)
local b=f(a)if b==nil then
return
end
local s=e.args and e.args[i.argument_name]or nil
if b.zcl_clusters~=nil then
v.set_power_poll_interval(a,b.zcl_clusters,s)return
end
end
end
return g
end
local aK={supported_capabilities={},additional_zcl_profiles=o,zigbee_handlers={cluster=ah(),global=v.build_zigbee_global_handlers(f),attr=v.build_zigbee_attr_handlers(f),zdo={[U]=ai}},lifecycle_handlers={
init=function(k,a)
if aL(a)then
L(k,a)return
end
local d=H(a)local R=d and d.valid_parent_profiles
if d and d.profile and a.profile.id~=d.profile and
not(type(d.parent_profile_matches)==m and d.parent_profile_matches(a))and
(type(R)~=r or R[a.profile.id]~=true)then
a:try_update_metadata{profile=d.profile}end
J.apply(a,d)F(a,d,true)h.emit_driver_message(a,"Custom motion controls initialized.")local b=f(a)ap(a,b)S.start_daily(a)h.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(k,a)
M(k,a,f(a))
end,
driverSwitched=function(k,a)
local b=f(a)if b==nil then
return
end
M(k,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(k,a,_,be)
if not be.old_st_store then
return
end
local d,af=H(a),a.profile.id~=be.old_st_store.profile.id
if af then
J.apply(a,d)M(k,a,f(a))end
local b=f(a)if d~=nil and type(d.preferences_changed)==m then
d.preferences_changed(a,be.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,be.old_st_store.preferences)if b.zcl_clusters then
v.emit_power_polling_state(a,b.zcl_clusters)end
end
S.start_daily(a)F(a,d,af)
end
},capability_handlers=Y(),health_check=false}local aR=require"st.zigbee"local k=aR("tuya-universal",aK)local aJ=k.zigbee_message_dispatcher
local bl=aJ.dispatch
function aJ:dispatch(k,a,ar,...)
aE.filter(ar)if v.retry_reporting_on_rx then v.retry_reporting_on_rx(a,ar)end
local b=f(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,ar)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,I)then
local bd={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(ar.lqi.value,bd))if ar.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=ar.rssi.value,unit="dBm"},bd))end
end
return bl(self,k,a,ar,...)
end
k:run()
