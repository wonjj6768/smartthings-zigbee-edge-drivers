local V,az,bx,o,j,aJ,D,aH,aO,capabilities,bC,bb,Q,aW,W,X,ah,bo,af,aT,aR="main","string","number","function","table",require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"runtime.standard_invalid",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local e,E,Z,m,w,G,H,al,ad,L,J,x,v,ak,aQ=aO.by_emit_name.power_poll_interval,"_tuya_power_poll_interval_seconds",300,5,3600,5,"s",1282,0,3,0,3,300,19,setmetatable({},{__mode="k"})












local function ap()
local aY,t=aH.all(),{}
local function bu(d)
for _,bD in ipairs(d.additional_zcl_profiles or{})do
t[bD]=true
end
if d.zcl_clusters then
D.register_attributes_from_mappings(d.zcl_clusters)D.register_cluster_commands_from_mappings(d.zcl_clusters)D.prepare_mappings(d.zcl_clusters)end
for _,bh in ipairs(d.device_variants or{})do bu(bh.definition)end
end
for _,bF in pairs(aY)do
for _,d in pairs(bF)do
bu(d)end
end
return t
end
local t=ap()
local function g(a)
local bn,aP,bL=aQ[a],a:get_manufacturer(),a:get_model()if not aP or not bL then
return nil
end
local d=aH.find(aP,bL,a)if not d then
return nil
end
if bn and bn._definition==d then return bn end
local b=aJ.build_base_preset(d)for bP,u in pairs(d)do
if bP~="fingerprints"and b[bP]==nil then
b[bP]=u
end
end
if b.zcl_clusters then
D.prepare_mappings(b.zcl_clusters)end
b._definition=d
aQ[a]=b
return b
end
local function aB(_,a)
local b=g(a)if b==nil then
return false
end
return b:apply_announce(a)
end
ah.set_requester(function(a)
local bs=g(a).zcl_clusters
if D.find_mapping(bs,1,32)==nil then
local bf=D.find_mapping(bs,1,33)if bf~=nil then
return D.read_mapping(a,bf,{endpoint=a:get_endpoint(1)})end
end
return D.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and
D.has_cluster(b.zcl_clusters,D.CLUSTER_POWER_CONFIGURATION)
end)
local ai=require"runtime.capability_support".is_callable
local function ac(a,q)
if type(a)~=j or type(q)~=az then
return false
end
local ba=a.profile and a.profile.components or nil
local bQ=type(ba)==j and ba.main or nil
local aw=type(bQ)==j and bQ.capabilities or nil
if type(aw)~=j then
return false
end
for _,p in ipairs(aw)do
if type(p)==j and p.id==q then
return true
end
end
return false
end
local function r(u)
local A=tonumber(u)if A==nil then
return nil
end
A=math.floor(A+0.5)if A<m then
A=m
elseif A>w then
A=w
end
local bk=A%G
if bk~=0 then
A=A-bk
if A<m then
A=m
end
end
return A
end
local function y(a,b)
return type(b)==j
and b.zcl_clusters==nil
and type(b.datapoints)==j
and e~=nil
and ac(a,e.capability_id)
end
local function z(a,b)
local bK,bg=r(a:get_field(E)),r(b and b.default_power_poll_interval_seconds)return bK or bg or Z
end
local function I(a,b)
if not y(a,b)then
return false
end
local p=capabilities[e.capability_id]local av=p and p[e.attribute_name]or nil
if not ai(av)and p and type(p.attributes)==j then
av=p.attributes[e.attribute_name]end
if not ai(av)then
return false
end
local P=p and p[e.range_attribute_name]or nil
if not ai(P)and p and type(p.attributes)==j then
P=p.attributes[e.range_attribute_name]end
if ai(P)then
a:emit_event(P{value={minimum=m,maximum=w,step=G},unit=H})end
a:emit_event(av{value=z(a,b),unit=H})return true
end
local function U(a,b)
if not y(a,b)then
return false
end
b:start_query_timer(a,z(a,b))I(a,b)return true
end
local function aG(a,d)
if type(d)~=j or type(d.button_actions)~=j then
return
end
local aX=d.button_actions
for _,n in ipairs(W.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,n)then
a:emit_component_event({id=n},capabilities.button.supportedButtonValues(aX))a:emit_component_event({id=n},capabilities.button.numberOfButtons{value=1})end
end
end
local function B(_,a,bi)
local b=g(a)if b then
b:apply_message(a,bi)end
end
local function aA()
local h,aL={[aJ.EF00_CLUSTER]={[aJ.GET_DATA]=B,[aJ.SET_DATA_RESPONSE]=B,[aJ.REPORT_STATUS]=B,[aJ.ACTIVE_STATUS_REPORT]=B,[aJ.SET_TIME]=B,[aJ.CONNECTION_STATUS]=B,[aJ.MCU_VERSION_RESPONSE]=B}},D.build_zigbee_cluster_handlers(g)for aE,aU in pairs(aL)do
h[aE]=h[aE]or{}for bB,bN in pairs(aU)do
h[aE][bB]=bN
end
end
return h
end
local aN,ar={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.doorControl.ID,"open","door_control",true},{capabilities.doorControl.ID,"close","door_control",false},{capabilities.valve.ID,"open","valve","open"},{capabilities.valve.ID,"close","valve","closed"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"}},{[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"}}
local function be(a)
return type(a)==j and(a.network_type==bC.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)==az)
end
local function Y(l,a)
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
local function aV(a,f,bt,u)
local b=g(a)if b==nil then
return false
end
local k=false
if b.datapoints then
k=b:send_named_mapping(a,bt,u,{component_id=f.component})or k
end
if b.zcl_clusters then
k=D.send_named_command(a,b.zcl_clusters,bt,u,{component_id=f.component,zcl_clusters=b.zcl_clusters,transition_time=bt=="brightness"and f.args and f.args.rate or nil})or k
end
if not k and b.protocol_writers and b.protocol_writers[bt]then
k=b.protocol_writers[bt](a,u,f)==true
end
return k
end
local function T(a)
return aH.find(a:get_manufacturer(),a:get_model(),a)
end
local function ay(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and D.has_cluster(b.zcl_clusters,D.CLUSTER_ON_OFF)
end
local function an(a,n)
if type(a)~=j or type(a.get_endpoint_for_component_id)~=o then
return 1
end
local ab=a:get_endpoint_for_component_id(n or V)if type(ab)==j then
ab=ab[1]end
if type(ab)~=bx then
return 1
end
return ab
end
local function aj(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and D.has_cluster(b.zcl_clusters,al)
end
local function K(a,n,u)
local au=n or V
if type(a)~=j or not a:supports_capability_by_id(capabilities.alarm.ID,au)then
return
end
a:emit_component_event({id=au},capabilities.alarm.alarm[u]())
end
local function F(a,f,bR)
local b,u=g(a),bR~="off"if b~=nil and b.alarm_command_modes==true then
u=bR
end
return aV(a,f,"alarm",u)
end
local function s(a,n,bv,aD,by,bI)
if not aj(a)then
return false
end
local C=Q.IASWD.types.SirenConfiguration(0)C:set_warning_mode(bv)C:set_strobe(aD and 1 or 0)C:set_siren_level(by)local ab,f=an(a,n),Q.IASWD.server.commands.StartWarning(a,C,bb.Uint16(bI or 0),bb.Uint8(0),Q.IASWD.types.IaswdLevel(aD and x or J))a:send(f:to_endpoint(ab))return true
end
local i=X.create{get_preset=g,send=aV,resolve_definition=T}
local function aa(l,a,b)
if b==nil then
return
end
if type(b.configure)==o then
b.configure(l,a)end
b:start_configuration(a,l)if b.zcl_clusters and b.zcl_configure~=false then
D.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)==j then
for _,bO in ipairs(b.zcl_initial_writes)do
D.send_named_command(a,b.zcl_clusters,bO.name,bO.value)end
end
end
local function aI(a,b)
if b and b.zcl_clusters then
D.start_runtime(a,b.zcl_clusters)D.emit_power_polling_state(a,b.zcl_clusters)if a.thread~=nil and type(a.thread.call_with_delay)==o then
a.thread:call_with_delay(2,function()
D.emit_power_polling_state(a,b.zcl_clusters)
end,"zcl initial power polling state")
end
else
U(a,b)end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)==o then
b.runtime_start(a,b)end
end
local function R(a,d,aS)
i.refresh_definitions(a)if aS then
i.diagnose_bindings(a)end
aG(a,d)i.emit_numeric_metadata(a,d)i.emit_enum_metadata(a,d)
end
local function at(a,n,am,bM)
if type(am)~=j or am[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~=o then
return
end
local b=g(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bM or 2,function()
for _,br in ipairs(am)do
D.read_named_attribute(a,b.zcl_clusters,br,{component_id=n})end
end,string.format("zcl delayed read %s",tostring(n or V)))
end
local function O()end
local function ao()
local h={}for _,bE in ipairs(aN)do
local aZ,cmd_name,bJ,ae,bl=bE[1],bE[2],bE[3],bE[4],bE[5]if h[aZ]==nil then
h[aZ]={}end
h[aZ][cmd_name]=function(_,a,f)
local u=ae
if type(ae)==o then
u=ae(f)elseif type(ae)==az and f.args and f.args[ae]~=nil then
u=f.args[ae]end
local b=g(a)if bl and(b==nil or b.auto_on_before_light_command~=false)then
aV(a,f,"switch",true)end
local k=aV(a,f,bJ,u)if k then
local bj=ar[aZ ..":"..cmd_name]if bj~=nil then
at(a,f.component,bj,2)end
end
end
end
i.register_handlers(h)local M={}
local function S(d)
for _,aC in ipairs(d.capability_commands or{})do
local q,command_name=aC.capability_id,aC.command_name

local as=q ..":"..command_name
if not M[as]then
M[as]=true
h[q]=h[q]or{}local bp=h[q][command_name]
h[q][command_name]=function(l,a,f)
local b=g(a)for _,N in ipairs(b and b.capability_commands or{})do
if N.capability_id==q and N.command_name==command_name then
local u=N.value
if N.argument_name~=nil then
u=f.args and f.args[N.argument_name]or nil
end
return aV(a,f,N.mapping_name,u)end
end
if bp~=nil then return bp(l,a,f)end
end
end
end
for _,bh in ipairs(d.device_variants or{})do S(bh.definition)end
end
for _,aF in pairs(aH.all())do
for _,d in pairs(aF)do S(d)end
end
h[capabilities.switch.ID]=h[capabilities.switch.ID]or{}
h[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(l,a,f)
af.route{driver=l,device=a,command=f,value=true,uses_zcl_on_off=ay,send_named=aV,
begin_power_poll_burst=function(aM)
local b=g(aM)if b~=nil and b.zcl_clusters~=nil and D.begin_power_poll_burst~=nil then
D.begin_power_poll_burst(aM,b.zcl_clusters)end
end,
after_ef00_switch_command=O,default_handler=aT}
end
h[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(l,a,f)
af.route{driver=l,device=a,command=f,value=false,uses_zcl_on_off=ay,send_named=aV,after_ef00_switch_command=O,default_handler=aR}
end
h[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,f)
local k=s(a,f.component,ad,false,J,0)if not k then
k=F(a,f,"off")end
if k then
K(a,f.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,f)
local k=s(a,f.component,L,false,x,v)if not k then
k=F(a,f,"siren")end
if k then
K(a,f.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,f)
local k=s(a,f.component,ad,true,J,v)if not k then
k=F(a,f,"strobe")end
if k then
K(a,f.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,f)
local k=s(a,f.component,L,true,x,v)if not k then
k=F(a,f,"both")end
if k then
K(a,f.component,"both")end
end
}h[capabilities.energyMeter.ID]=h[capabilities.energyMeter.ID]or{}h[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
bo.handle_reset
h[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(l,a)
local b=g(a)if b==nil then
return
end
if type(b.parent_refresh)==o then
b.parent_refresh(a,b,l)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)==o then
b.zcl_refresh_before_read_all(a,b)end
D.read_all_attributes(a,b.zcl_clusters)end
end
}if e~=nil then
h[e.capability_id]=h[e.capability_id]or{}
h[e.capability_id][e.command_name]=function(_,a,f)
local b=g(a)if b==nil then
return
end
local u=f.args and f.args[e.argument_name]or nil
if b.zcl_clusters~=nil then
D.set_power_poll_interval(a,b.zcl_clusters,u)return
end
if not y(a,b)then
return
end
local bq=r(u)if bq==nil then
return
end
a:set_field(E,bq,{persist=true})U(a,b)
end
end
return h
end
local bd={supported_capabilities={},additional_zcl_profiles=t,zigbee_handlers={cluster=aA(),global=D.build_zigbee_global_handlers(g),attr=D.build_zigbee_attr_handlers(g),zdo={[ak]=aB}},lifecycle_handlers={
init=function(l,a)
if be(a)then
Y(l,a)return
end
local d=T(a)local ag=d and d.valid_parent_profiles
if d and d.profile and a.profile.id~=d.profile and
not(type(d.parent_profile_matches)==o and d.parent_profile_matches(a))and
(type(ag)~=j or ag[a.profile.id]~=true)then
a:try_update_metadata{profile=d.profile}end
W.apply(a,d)R(a,d,true)i.emit_driver_message(a,"Custom motion controls initialized.")local b=g(a)aI(a,b)ah.start_daily(a)i.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(l,a)
aa(l,a,g(a))
end,
driverSwitched=function(l,a)
local b=g(a)if b==nil then
return
end
aa(l,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(l,a,_,bA)
if not bA.old_st_store then
return
end
local d,ax=T(a),a.profile.id~=bA.old_st_store.profile.id
if ax then
W.apply(a,d)aa(l,a,g(a))end
local b=g(a)if d~=nil and type(d.preferences_changed)==o then
d.preferences_changed(a,bA.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bA.old_st_store.preferences)if b.zcl_clusters then
D.emit_power_polling_state(a,b.zcl_clusters)else
I(a,b)end
end
ah.start_daily(a)R(a,d,ax)
end
},capability_handlers=ao(),health_check=false}local bm=require"st.zigbee"local l=bm("tuya-universal",bd)local bc=l.zigbee_message_dispatcher
local bH=bc.dispatch
function bc:dispatch(l,a,aK,...)
aW.filter(aK)if D.retry_reporting_on_rx then D.retry_reporting_on_rx(a,aK)end
local b=g(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,aK)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,V)then
local bz={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(aK.lqi.value,bz))if aK.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=aK.rssi.value,unit="dBm"},bz))end
end
return bH(self,l,a,aK,...)
end
l:run()
