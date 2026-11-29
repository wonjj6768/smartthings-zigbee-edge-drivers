local u,aI,H,m,r,aw,x,au,aB,capabilities,bo,aO,K,aK,C,P,Y,bd,W,aH,aF="main","string","number","function","table",require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"runtime.standard_invalid",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local j,B,O,ab,U,F,D,q,p,aa,aD=aB.by_emit_name.power_poll_interval,"_presetLevel",50,1282,0,3,0,3,300,19,setmetatable({},{__mode="k"})









local function af()
local aM,o=au.all(),{}
local function bi(d)
for _,bp in ipairs(d.additional_zcl_profiles or{})do
o[bp]=true
end
if d.zcl_clusters then
x.register_attributes_from_mappings(d.zcl_clusters)x.register_cluster_commands_from_mappings(d.zcl_clusters)x.prepare_mappings(d.zcl_clusters)end
for _,aW in ipairs(d.device_variants or{})do bi(aW.definition)end
end
for _,bs in pairs(aM)do
for _,d in pairs(bs)do
bi(d)end
end
return o
end
local o=af()
local function g(a)
local bc,aC,bx=aD[a],a:get_manufacturer(),a:get_model()if not aC or not bx then
return nil
end
local d=au.find(aC,bx,a)if not d then
return nil
end
if bc and bc._definition==d then return bc end
local b=aw.build_base_preset(d)for bB,s in pairs(d)do
if bB~="fingerprints"and b[bB]==nil then
b[bB]=s
end
end
if b.zcl_clusters then
x.prepare_mappings(b.zcl_clusters)end
b._definition=d
aD[a]=b
return b
end
local function ao(_,a)
local b=g(a)if b==nil then
return false
end
return b:apply_announce(a)
end
Y.set_requester(function(a)
local bg=g(a).zcl_clusters
if x.find_mapping(bg,1,32)==nil then
local aT=x.find_mapping(bg,1,33)if aT~=nil then
return x.read_mapping(a,aT,{endpoint=a:get_endpoint(1)})end
end
return x.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and
x.has_cluster(b.zcl_clusters,x.CLUSTER_POWER_CONFIGURATION)
end)
local function R(f)
return string.format("%s:%s",B,tostring(f or u))
end
local function t(a,f)
f=f or u
local br=a:get_latest_state(f,capabilities.windowShadePreset.ID,"position")if type(br)==H then
return br
end
local aV=a:get_field(R(f))if type(aV)~=H then
aV=a:get_field(B)end
if type(aV)==H then
return aV
end
local aU=a.preferences and a.preferences.presetPosition or nil
if type(aU)==H then
return aU
end
return O
end
local function z(a)
for _,f in ipairs(C.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.windowShadePreset.ID,f)then
a:emit_component_event({id=f},capabilities.windowShadePreset.position(t(a,f)))end
end
end
local function at(a,d)
if type(d)~=r or type(d.button_actions)~=r then
return
end
local aL=d.button_actions
for _,f in ipairs(C.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,f)then
a:emit_component_event({id=f},capabilities.button.supportedButtonValues(aL))a:emit_component_event({id=f},capabilities.button.numberOfButtons{value=1})end
end
end
local function v(_,a,aX)
local b=g(a)if b then
b:apply_message(a,aX)end
end
local function an()
local h,ay={[aw.EF00_CLUSTER]={[aw.GET_DATA]=v,[aw.SET_DATA_RESPONSE]=v,[aw.REPORT_STATUS]=v,[aw.ACTIVE_STATUS_REPORT]=v,[aw.SET_TIME]=v,[aw.CONNECTION_STATUS]=v,[aw.MCU_VERSION_RESPONSE]=v}},x.build_zigbee_cluster_handlers(g)for ar,aJ in pairs(ay)do
h[ar]=h[ar]or{}for bn,bz in pairs(aJ)do
h[ar][bn]=bz
end
end
return h
end
local aA,ah={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.windowShade.ID,"open","cover_state","open"},{capabilities.windowShade.ID,"close","cover_state","close"},{capabilities.windowShade.ID,"pause","cover_state","stop"},{capabilities.windowShadeLevel.ID,"setShadeLevel","cover_position","shadeLevel"},{capabilities.windowShadeTiltLevel.ID,"setShadeTiltLevel","cover_tilt","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"}},{[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"}}
local function aR(a)
return type(a)==r and(a.network_type==bo.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)==aI)
end
local function Q(l,a)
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
local function aE(a,e,bh,s)
local b=g(a)if b==nil then
return false
end
local k=false
if b.datapoints then
k=b:send_named_mapping(a,bh,s,{component_id=e.component})or k
end
if b.zcl_clusters then
k=x.send_named_command(a,b.zcl_clusters,bh,s,{component_id=e.component,zcl_clusters=b.zcl_clusters,transition_time=bh=="brightness"and e.args and e.args.rate or nil})or k
end
if not k and b.protocol_writers and b.protocol_writers[bh]then
k=b.protocol_writers[bh](a,s,e)==true
end
return k
end
local function N(a)
return au.find(a:get_manufacturer(),a:get_model(),a)
end
local function am(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and x.has_cluster(b.zcl_clusters,x.CLUSTER_ON_OFF)
end
local function ad(a,f)
if type(a)~=r or type(a.get_endpoint_for_component_id)~=m then
return 1
end
local T=a:get_endpoint_for_component_id(f or u)if type(T)==r then
T=T[1]end
if type(T)~=H then
return 1
end
return T
end
local function Z(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and x.has_cluster(b.zcl_clusters,ab)
end
local function E(a,f,s)
local ak=f or u
if type(a)~=r or not a:supports_capability_by_id(capabilities.alarm.ID,ak)then
return
end
a:emit_component_event({id=ak},capabilities.alarm.alarm[s]())
end
local function A(a,e,bC)
local b,s=g(a),bC~="off"if b~=nil and b.alarm_command_modes==true then
s=bC
end
return aE(a,e,"alarm",s)
end
local function n(a,f,bj,aq,bk,bv)
if not Z(a)then
return false
end
local w=K.IASWD.types.SirenConfiguration(0)w:set_warning_mode(bj)w:set_strobe(aq and 1 or 0)w:set_siren_level(bk)local T,e=ad(a,f),K.IASWD.server.commands.StartWarning(a,w,aO.Uint16(bv or 0),aO.Uint8(0),K.IASWD.types.IaswdLevel(aq and q or D))a:send(e:to_endpoint(T))return true
end
local i=P.create{get_preset=g,send=aE,resolve_definition=N}
local function S(l,a,b)
if b==nil then
return
end
if type(b.configure)==m then
b.configure(l,a)end
b:start_configuration(a,l)if b.zcl_clusters and b.zcl_configure~=false then
x.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)==r then
for _,bA in ipairs(b.zcl_initial_writes)do
x.send_named_command(a,b.zcl_clusters,bA.name,bA.value)end
end
end
local function av(a,b)
if b and b.zcl_clusters then
x.start_runtime(a,b.zcl_clusters)x.emit_power_polling_state(a,b.zcl_clusters)if a.thread~=nil and type(a.thread.call_with_delay)==m then
a.thread:call_with_delay(2,function()
x.emit_power_polling_state(a,b.zcl_clusters)
end,"zcl initial power polling state")
end
end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)==m then
b.runtime_start(a,b)end
end
local function L(a,d,aG)
i.refresh_definitions(a)if aG then
i.diagnose_bindings(a)end
at(a,d)i.emit_numeric_metadata(a,d)i.emit_enum_metadata(a,d)
end
local function aj(a,f,ac,by)
if type(ac)~=r or ac[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~=m then
return
end
local b=g(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(by or 2,function()
for _,bf in ipairs(ac)do
x.read_named_attribute(a,b.zcl_clusters,bf,{component_id=f})end
end,string.format("zcl delayed read %s",tostring(f or u)))
end
local function J()end
local function ae()
local h={}for _,bq in ipairs(aA)do
local aN,cmd_name,bw,V,aZ=bq[1],bq[2],bq[3],bq[4],bq[5]if h[aN]==nil then
h[aN]={}end
h[aN][cmd_name]=function(_,a,e)
local s=V
if type(V)==m then
s=V(e)elseif type(V)==aI and e.args and e.args[V]~=nil then
s=e.args[V]end
local b=g(a)if aZ and(b==nil or b.auto_on_before_light_command~=false)then
aE(a,e,"switch",true)end
local k=aE(a,e,bw,s)if k then
local aY=ah[aN ..":"..cmd_name]if aY~=nil then
aj(a,e.component,aY,2)end
end
end
end
i.register_handlers(h)local G={}
local function M(d)
for _,ap in ipairs(d.capability_commands or{})do
local y,command_name=ap.capability_id,ap.command_name

local ai=y ..":"..command_name
if not G[ai]then
G[ai]=true
h[y]=h[y]or{}local be=h[y][command_name]
h[y][command_name]=function(l,a,e)
local b=g(a)for _,I in ipairs(b and b.capability_commands or{})do
if I.capability_id==y and I.command_name==command_name then
local s=I.value
if I.argument_name~=nil then
s=e.args and e.args[I.argument_name]or nil
end
return aE(a,e,I.mapping_name,s)end
end
if be~=nil then return be(l,a,e)end
end
end
end
for _,aW in ipairs(d.device_variants or{})do M(aW.definition)end
end
for _,as in pairs(au.all())do
for _,d in pairs(as)do M(d)end
end
h[capabilities.switch.ID]=h[capabilities.switch.ID]or{}
h[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(l,a,e)
W.route{driver=l,device=a,command=e,value=true,uses_zcl_on_off=am,send_named=aE,
begin_power_poll_burst=function(az)
local b=g(az)if b~=nil and b.zcl_clusters~=nil and x.begin_power_poll_burst~=nil then
x.begin_power_poll_burst(az,b.zcl_clusters)end
end,
after_ef00_switch_command=J,default_handler=aH}
end
h[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(l,a,e)
W.route{driver=l,device=a,command=e,value=false,uses_zcl_on_off=am,send_named=aE,after_ef00_switch_command=J,default_handler=aF}
end
h[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,e)
local k=n(a,e.component,U,false,D,0)if not k then
k=A(a,e,"off")end
if k then
E(a,e.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,e)
local k=n(a,e.component,F,false,q,p)if not k then
k=A(a,e,"siren")end
if k then
E(a,e.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,e)
local k=n(a,e.component,U,true,D,p)if not k then
k=A(a,e,"strobe")end
if k then
E(a,e.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,e)
local k=n(a,e.component,F,true,q,p)if not k then
k=A(a,e,"both")end
if k then
E(a,e.component,"both")end
end
}h[capabilities.windowShadePreset.ID]={
[capabilities.windowShadePreset.commands.setPresetPosition.NAME]=function(_,a,e)
local aS=e.args and e.args.position or nil
if type(aS)~=H then
return
end
a:set_field(R(e.component),aS,{persist=true})a:emit_component_event({id=e.component},capabilities.windowShadePreset.position(aS))
end,
[capabilities.windowShadePreset.commands.presetPosition.NAME]=function(_,a,e)
local aS=t(a,e.component)aE(a,e,"cover_position",aS)
end
}h[capabilities.energyMeter.ID]=h[capabilities.energyMeter.ID]or{}h[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
bd.handle_reset
h[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(l,a)
local b=g(a)if b==nil then
return
end
if type(b.parent_refresh)==m then
b.parent_refresh(a,b,l)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)==m then
b.zcl_refresh_before_read_all(a,b)end
x.read_all_attributes(a,b.zcl_clusters)end
end
}if j~=nil then
h[j.capability_id]=h[j.capability_id]or{}
h[j.capability_id][j.command_name]=function(_,a,e)
local b=g(a)if b==nil then
return
end
local s=e.args and e.args[j.argument_name]or nil
if b.zcl_clusters~=nil then
x.set_power_poll_interval(a,b.zcl_clusters,s)return
end
end
end
return h
end
local aQ={supported_capabilities={},additional_zcl_profiles=o,zigbee_handlers={cluster=an(),global=x.build_zigbee_global_handlers(g),attr=x.build_zigbee_attr_handlers(g),zdo={[aa]=ao}},lifecycle_handlers={
init=function(l,a)
if aR(a)then
Q(l,a)return
end
local d=N(a)local X=d and d.valid_parent_profiles
if d and d.profile and a.profile.id~=d.profile and
not(type(d.parent_profile_matches)==m and d.parent_profile_matches(a))and
(type(X)~=r or X[a.profile.id]~=true)then
a:try_update_metadata{profile=d.profile}end
C.apply(a,d)L(a,d,true)i.emit_driver_message(a,"Custom motion controls initialized.")local b=g(a)av(a,b)Y.start_daily(a)z(a)i.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(l,a)
S(l,a,g(a))
end,
driverSwitched=function(l,a)
local b=g(a)if b==nil then
return
end
S(l,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(l,a,_,bm)
if not bm.old_st_store then
return
end
local d,al=N(a),a.profile.id~=bm.old_st_store.profile.id
if al then
C.apply(a,d)S(l,a,g(a))end
local b=g(a)if d~=nil and type(d.preferences_changed)==m then
d.preferences_changed(a,bm.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bm.old_st_store.preferences)if b.zcl_clusters then
x.emit_power_polling_state(a,b.zcl_clusters)end
end
Y.start_daily(a)z(a)L(a,d,al)
end
},capability_handlers=ae(),health_check=false}local bb=require"st.zigbee"local l=bb("tuya-universal",aQ)local aP=l.zigbee_message_dispatcher
local bu=aP.dispatch
function aP:dispatch(l,a,ax,...)
aK.filter(ax)if x.retry_reporting_on_rx then x.retry_reporting_on_rx(a,ax)end
local b=g(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,ax)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,u)then
local bl={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(ax.lqi.value,bl))if ax.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=ax.rssi.value,unit="dBm"},bl))end
end
return bu(self,l,a,ax,...)
end
l:run()
