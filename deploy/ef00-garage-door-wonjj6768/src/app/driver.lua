local aE,B,aC,aI,capabilities,bs,aV,O,S,T,ad,bg,ab,aO,aL=require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local d,C,V,l,u,E,F,ah,Z,J,H,v,t,ag,aK=aI.by_emit_name.power_poll_interval,"_tuya_power_poll_interval_seconds",300,5,3600,5,"s",1282,0,3,0,3,300,19,setmetatable({},{__mode="k"})












local function al()
local aS,r=aC.all(),{}for _,bw in pairs(aS)do
for _,e in pairs(bw)do
for _,bt in ipairs(e.additional_zcl_profiles or{})do
r[bt]=true
end
if e.zcl_clusters then
B.register_attributes_from_mappings(e.zcl_clusters)B.register_cluster_commands_from_mappings(e.zcl_clusters)B.prepare_mappings(e.zcl_clusters)end
end
end
return r
end
local r=al()
local function g(a)
local bu=aK[a]if bu then
return bu
end
local aJ,bC=a:get_manufacturer(),a:get_model()if not aJ or not bC then
return nil
end
local e=aC.find(aJ,bC)if not e then
return nil
end
local b=aE.build_base_preset(e)for bG,s in pairs(e)do
if bG~="fingerprints"and b[bG]==nil then
b[bG]=s
end
end
if b.zcl_clusters then
B.prepare_mappings(b.zcl_clusters)end
aK[a]=b
return b
end
local function aw(_,a)
local b=g(a)if b==nil then
return false
end
return b:apply_announce(a)
end
ad.set_requester(function(a)
local bk=g(a).zcl_clusters
if B.find_mapping(bk,1,32)==nil then
local aZ=B.find_mapping(bk,1,33)if aZ~=nil then
return B.read_mapping(a,aZ,{endpoint=a:get_endpoint(1)})end
end
return B.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and
B.has_cluster(b.zcl_clusters,B.CLUSTER_POWER_CONFIGURATION)
end)
local ae=require"runtime.capability_support".is_callable
local function Y(a,o)
if type(a)~="table"or type(o)~="string"then
return false
end
local aU=a.profile and a.profile.components or nil
local bH=type(aU)=="table"and aU.main or nil
local as=type(bH)=="table"and bH.capabilities or nil
if type(as)~="table"then
return false
end
for _,n in ipairs(as)do
if type(n)=="table"and n.id==o then
return true
end
end
return false
end
local function p(s)
local y=tonumber(s)if y==nil then
return nil
end
y=math.floor(y+0.5)if y<l then
y=l
elseif y>u then
y=u
end
local bd=y%E
if bd~=0 then
y=y-bd
if y<l then
y=l
end
end
return y
end
local function w(a,b)
return type(b)=="table"and b.zcl_clusters==nil
and type(b.datapoints)=="table"and d~=nil
and Y(a,d.capability_id)
end
local function x(a,b)
local bB,ba=p(a:get_field(C)),p(b and b.default_power_poll_interval_seconds)return bB or ba or V
end
local function G(a,b)
if not w(a,b)then
return false
end
local n=capabilities[d.capability_id]local ar=n and n[d.attribute_name]or nil
if not ae(ar)and n and type(n.attributes)=="table"then
ar=n.attributes[d.attribute_name]end
if not ae(ar)then
return false
end
local N=n and n[d.range_attribute_name]or nil
if not ae(N)and n and type(n.attributes)=="table"then
N=n.attributes[d.range_attribute_name]end
if ae(N)then
a:emit_event(N{value={minimum=l,maximum=u,step=E},unit=F})end
a:emit_event(ar{value=x(a,b),unit=F})return true
end
local function R(a,b)
if not w(a,b)then
return false
end
b:start_query_timer(a,x(a,b))G(a,b)return true
end
local function aB(a,e)
if type(e)~="table"or type(e.button_actions)~="table"then
return
end
local aR=e.button_actions
for _,m in ipairs(S.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,m)then
a:emit_component_event({id=m},capabilities.button.supportedButtonValues(aR))a:emit_component_event({id=m},capabilities.button.numberOfButtons{value=1})end
end
end
local function z(_,a,bb)
local b=g(a)if b then
b:apply_message(a,bb)end
end
local function av()
local h,aF={[aE.EF00_CLUSTER]={[aE.GET_DATA]=z,[aE.SET_DATA_RESPONSE]=z,[aE.REPORT_STATUS]=z,[aE.ACTIVE_STATUS_REPORT]=z,[aE.SET_TIME]=z,[aE.CONNECTION_STATUS]=z,[aE.MCU_VERSION_RESPONSE]=z}},B.build_zigbee_cluster_handlers(g)for az,aP in pairs(aF)do
h[az]=h[az]or{}for br,bE in pairs(aP)do
h[az][br]=bE
end
end
return h
end
local aH,an={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.doorControl.ID,"open","door_control",true},{capabilities.doorControl.ID,"close","door_control",false},{capabilities.valve.ID,"open","valve","open"},{capabilities.valve.ID,"close","valve","closed"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"}},{[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"}}
local function aY(a)
return type(a)=="table"and(a.network_type==bs.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)=="string")
end
local function U(k,a)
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
local function aQ(a,f,bl,s)
local b=g(a)if b==nil then
return false
end
local j=false
if b.datapoints then
j=b:send_named_mapping(a,bl,s,{component_id=f.component})or j
end
if b.zcl_clusters then
j=B.send_named_command(a,b.zcl_clusters,bl,s,{component_id=f.component,zcl_clusters=b.zcl_clusters,transition_time=bl=="brightness"and f.args and f.args.rate or nil})or j
end
if not j and b.protocol_writers and b.protocol_writers[bl]then
j=b.protocol_writers[bl](a,s,f)==true
end
return j
end
local function Q(a)
return aC.find(a:get_manufacturer(),a:get_model())
end
local function au(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and B.has_cluster(b.zcl_clusters,B.CLUSTER_ON_OFF)
end
local function aj(a,m)
if type(a)~="table"or type(a.get_endpoint_for_component_id)~="function"then
return 1
end
local X=a:get_endpoint_for_component_id(m or"main")if type(X)=="table"then
X=X[1]end
if type(X)~="number"then
return 1
end
return X
end
local function af(a)
local b=g(a)return b~=nil and b.zcl_clusters~=nil and B.has_cluster(b.zcl_clusters,ah)
end
local function I(a,m,s)
local aq=m or"main"if type(a)~="table"or not a:supports_capability_by_id(capabilities.alarm.ID,aq)then
return
end
a:emit_component_event({id=aq},capabilities.alarm.alarm[s]())
end
local function D(a,f,bI)
local b,s=g(a),bI~="off"if b~=nil and b.alarm_command_modes==true then
s=bI
end
return aQ(a,f,"alarm",s)
end
local function q(a,m,bm,ay,bn,bz)
if not af(a)then
return false
end
local A=O.IASWD.types.SirenConfiguration(0)A:set_warning_mode(bm)A:set_strobe(ay and 1 or 0)A:set_siren_level(bn)local X,f=aj(a,m),O.IASWD.server.commands.StartWarning(a,A,aV.Uint16(bz or 0),aV.Uint8(0),O.IASWD.types.IaswdLevel(ay and v or H))a:send(f:to_endpoint(X))return true
end
local i=T.create{get_preset=g,send=aQ,resolve_definition=Q}
local function W(k,a,b)
if b==nil then
return
end
if type(b.configure)=="function"then
b.configure(k,a)end
b:start_configuration(a,k)if b.zcl_clusters and b.zcl_configure~=false then
B.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)=="table"then
for _,bF in ipairs(b.zcl_initial_writes)do
B.send_named_command(a,b.zcl_clusters,bF.name,bF.value)end
end
end
local function aD(a,b)
if b and b.zcl_clusters then
B.start_runtime(a,b.zcl_clusters)B.emit_power_polling_state(a,b.zcl_clusters)if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(2,function()
B.emit_power_polling_state(a,b.zcl_clusters)
end,"zcl initial power polling state")
end
else
R(a,b)end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)=="function"then
b.runtime_start(a,b)end
end
local function P(a,e,aN)
i.refresh_definitions(a)if aN then
i.diagnose_bindings(a)end
aB(a,e)i.emit_numeric_metadata(a,e)i.emit_enum_metadata(a,e)
end
local function ap(a,m,ai,bD)
if type(ai)~="table"or ai[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~="function"then
return
end
local b=g(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bD or 2,function()
for _,bj in ipairs(ai)do
B.read_named_attribute(a,b.zcl_clusters,bj,{component_id=m})end
end,string.format("zcl delayed read %s",tostring(m or"main")))
end
local function M()end
local function ak()
local h={}for _,bv in ipairs(aH)do
local aT,cmd_name,bA,aa,be=bv[1],bv[2],bv[3],bv[4],bv[5]if h[aT]==nil then
h[aT]={}end
h[aT][cmd_name]=function(_,a,f)
local s=aa
if type(aa)=="function"then
s=aa(f)elseif type(aa)=="string"and f.args and f.args[aa]~=nil then
s=f.args[aa]end
local b=g(a)if be and(b==nil or b.auto_on_before_light_command~=false)then
aQ(a,f,"switch",true)end
local j=aQ(a,f,bA,s)if j then
local bc=an[aT ..":"..cmd_name]if bc~=nil then
ap(a,f.component,bc,2)end
end
end
end
i.register_handlers(h)local K={}for _,aA in pairs(aC.all())do
for _,e in pairs(aA)do
for _,ax in ipairs(e.capability_commands or{})do
local o,command_name=ax.capability_id,ax.command_name

local ao=o ..":"..command_name
if not K[ao]then
K[ao]=true
h[o]=h[o]or{}local bh=h[o][command_name]
h[o][command_name]=function(k,a,f)
local b=g(a)for _,L in ipairs(b and b.capability_commands or{})do
if L.capability_id==o and L.command_name==command_name then
local s=L.value
if L.argument_name~=nil then
s=f.args and f.args[L.argument_name]or nil
end
return aQ(a,f,L.mapping_name,s)end
end
if bh~=nil then return bh(k,a,f)end
end
end
end
end
end
h[capabilities.switch.ID]=h[capabilities.switch.ID]or{}
h[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(k,a,f)
ab.route{driver=k,device=a,command=f,value=true,uses_zcl_on_off=au,send_named=aQ,
begin_power_poll_burst=function(aG)
local b=g(aG)if b~=nil and b.zcl_clusters~=nil and B.begin_power_poll_burst~=nil then
B.begin_power_poll_burst(aG,b.zcl_clusters)end
end,
after_ef00_switch_command=M,default_handler=aO}
end
h[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(k,a,f)
ab.route{driver=k,device=a,command=f,value=false,uses_zcl_on_off=au,send_named=aQ,after_ef00_switch_command=M,default_handler=aL}
end
h[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,f)
local j=q(a,f.component,Z,false,H,0)if not j then
j=D(a,f,"off")end
if j then
I(a,f.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,f)
local j=q(a,f.component,J,false,v,t)if not j then
j=D(a,f,"siren")end
if j then
I(a,f.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,f)
local j=q(a,f.component,Z,true,H,t)if not j then
j=D(a,f,"strobe")end
if j then
I(a,f.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,f)
local j=q(a,f.component,J,true,v,t)if not j then
j=D(a,f,"both")end
if j then
I(a,f.component,"both")end
end
}h[capabilities.energyMeter.ID]=h[capabilities.energyMeter.ID]or{}h[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
bg.handle_reset
h[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(k,a)
local b=g(a)if b==nil then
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
B.read_all_attributes(a,b.zcl_clusters)end
end
}if d~=nil then
h[d.capability_id]=h[d.capability_id]or{}
h[d.capability_id][d.command_name]=function(_,a,f)
local b=g(a)if b==nil then
return
end
local s=f.args and f.args[d.argument_name]or nil
if b.zcl_clusters~=nil then
B.set_power_poll_interval(a,b.zcl_clusters,s)return
end
if not w(a,b)then
return
end
local bi=p(s)if bi==nil then
return
end
a:set_field(C,bi,{persist=true})R(a,b)
end
end
return h
end
local aX={supported_capabilities={},additional_zcl_profiles=r,zigbee_handlers={cluster=av(),global=B.build_zigbee_global_handlers(g),attr=B.build_zigbee_attr_handlers(g),zdo={[ag]=aw}},lifecycle_handlers={
init=function(k,a)
if aY(a)then
U(k,a)return
end
local e=Q(a)local ac=e and e.valid_parent_profiles
if e and e.profile and a.profile.id~=e.profile and
not(type(e.parent_profile_matches)=="function"and e.parent_profile_matches(a))and
(type(ac)~="table"or ac[a.profile.id]~=true)then
a:try_update_metadata{profile=e.profile}end
S.apply(a,e)P(a,e,true)i.emit_driver_message(a,"Custom motion controls initialized.")local b=g(a)aD(a,b)ad.start_daily(a)i.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(k,a)
W(k,a,g(a))
end,
driverSwitched=function(k,a)
local b=g(a)if b==nil then
return
end
W(k,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(k,a,_,bq)
if not bq.old_st_store then
return
end
local e,at=Q(a),a.profile.id~=bq.old_st_store.profile.id
if at then
S.apply(a,e)W(k,a,g(a))end
local b=g(a)if e~=nil and type(e.preferences_changed)=="function"then
e.preferences_changed(a,bq.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bq.old_st_store.preferences)if b.zcl_clusters then
B.emit_power_polling_state(a,b.zcl_clusters)else
G(a,b)end
end
ad.start_daily(a)P(a,e,at)
end
},capability_handlers=ak(),health_check=false}local bf=require"st.zigbee"local k=bf("tuya-universal",aX)local aW=k.zigbee_message_dispatcher
local by=aW.dispatch
function aW:dispatch(k,a,aM,...)
if B.retry_reporting_on_rx then B.retry_reporting_on_rx(a,aM)end
local b=g(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,aM)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,"main")then
local bp={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(aM.lqi.value,bp))if aM.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=aM.rssi.value,unit="dBm"},bp))end
end
return by(self,k,a,aM,...)
end
k:run()
