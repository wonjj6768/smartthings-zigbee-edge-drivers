local o,ab,aa,q,j,aZ,B,bg,L,capabilities,ce,bA,af,bv,U,an,aA,bS,aw,bt,bq="main","string","number","function","table",require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"runtime.standard_invalid",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local g,t,s,S,am,N,aq,r,D,Q,R,aE,au,Y,V,E,C,az,ak,aD,bp=L.by_emit_name.power_poll_interval,L.by_emit_name.learn_ir_code,L.by_emit_name.ir_code_to_send,"_presetLevel",50,"_tuya_power_poll_interval_seconds",300,5,3600,5,"s",1282,0,3,0,3,300,"statelessSwitchLevelStep","stepLevel",19,setmetatable({},{__mode="k"})















local function aJ()
local bx,A=bg.all(),{}
local function bY(f)
for _,cf in ipairs(f.additional_zcl_profiles or{})do
A[cf]=true
end
if f.zcl_clusters then
B.register_attributes_from_mappings(f.zcl_clusters)B.register_cluster_commands_from_mappings(f.zcl_clusters)B.prepare_mappings(f.zcl_clusters)end
for _,bK in ipairs(f.device_variants or{})do bY(bK.definition)end
end
for _,ci in pairs(bx)do
for _,f in pairs(ci)do
bY(f)end
end
return A
end
local A=aJ()
local function h(a)
local bR,bo,co=bp[a],a:get_manufacturer(),a:get_model()if not bo or not co then
return nil
end
local f=bg.find(bo,co,a)if not f then
return nil
end
if bR and bR._definition==f then return bR end
local b=aZ.build_base_preset(f)for cr,n in pairs(f)do
if cr~="fingerprints"and b[cr]==nil then
b[cr]=n
end
end
if b.zcl_clusters then
B.prepare_mappings(b.zcl_clusters)end
b._definition=f
bp[a]=b
return b
end
local function aX(_,a)
local b=h(a)if b==nil then
return false
end
return b:apply_announce(a)
end
aA.set_requester(function(a)
local bW=h(a).zcl_clusters
if B.find_mapping(bW,1,32)==nil then
local bE=B.find_mapping(bW,1,33)if bE~=nil then
return B.read_mapping(a,bE,{endpoint=a:get_endpoint(1)})end
end
return B.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=h(a)return b~=nil and b.zcl_clusters~=nil and
B.has_cluster(b.zcl_clusters,B.CLUSTER_POWER_CONFIGURATION)
end)
local aB=require"runtime.capability_support".is_callable
local function at(a,w)
if type(a)~=j or type(w)~=ab then
return false
end
local bz=a.profile and a.profile.components or nil
local cs=type(bz)==j and bz.main or nil
local aS=type(cs)==j and cs.capabilities or nil
if type(aS)~=j then
return false
end
for _,v in ipairs(aS)do
if type(v)==j and v.id==w then
return true
end
end
return false
end
local function y(n)
local u=tonumber(n)if u==nil then
return nil
end
u=math.floor(u+0.5)if u<r then
u=r
elseif u>D then
u=D
end
local bN=u%Q
if bN~=0 then
u=u-bN
if u<r then
u=r
end
end
return u
end
local function F(a,b)
return type(b)==j
and b.zcl_clusters==nil
and type(b.datapoints)==j
and g~=nil
and at(a,g.capability_id)
end
local function I(a,b)
local cn,bJ=y(a:get_field(N)),y(b and b.default_power_poll_interval_seconds)return cn or bJ or aq
end
local function T(a,b)
if not F(a,b)then
return false
end
local v=capabilities[g.capability_id]local aR=v and v[g.attribute_name]or nil
if not aB(aR)and v and type(v.attributes)==j then
aR=v.attributes[g.attribute_name]end
if not aB(aR)then
return false
end
local ad=v and v[g.range_attribute_name]or nil
if not aB(ad)and v and type(v.attributes)==j then
ad=v.attributes[g.range_attribute_name]end
if aB(ad)then
a:emit_event(ad{value={minimum=r,maximum=D,step=Q},unit=R})end
a:emit_event(aR{value=I(a,b),unit=R})return true
end
local function aj(a,b)
if not F(a,b)then
return false
end
b:start_query_timer(a,I(a,b))T(a,b)return true
end
local function ap(e)
return string.format("%s:%s",S,tostring(e or o))
end
local function H(a,e)
e=e or o
local ch=a:get_latest_state(e,capabilities.windowShadePreset.ID,"position")if type(ch)==aa then
return ch
end
local bG=a:get_field(ap(e))if type(bG)~=aa then
bG=a:get_field(S)end
if type(bG)==aa then
return bG
end
local bF=a.preferences and a.preferences.presetPosition or nil
if type(bF)==aa then
return bF
end
return am
end
local function O(a)
for _,e in ipairs(U.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.windowShadePreset.ID,e)then
a:emit_component_event({id=e},capabilities.windowShadePreset.position(H(a,e)))end
end
end
local function bf(a,f)
if type(f)~=j or type(f.button_actions)~=j then
return
end
local bw=f.button_actions
for _,e in ipairs(U.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,e)then
a:emit_component_event({id=e},capabilities.button.supportedButtonValues(bw))a:emit_component_event({id=e},capabilities.button.numberOfButtons{value=1})end
end
end
local function K(_,a,bL)
local b=h(a)if b then
b:apply_message(a,bL)end
end
local function aV()
local i,bj={[aZ.EF00_CLUSTER]={[aZ.GET_DATA]=K,[aZ.SET_DATA_RESPONSE]=K,[aZ.REPORT_STATUS]=K,[aZ.ACTIVE_STATUS_REPORT]=K,[aZ.SET_TIME]=K,[aZ.CONNECTION_STATUS]=K,[aZ.MCU_VERSION_RESPONSE]=K}},B.build_zigbee_cluster_handlers(h)for bc,bu in pairs(bj)do
i[bc]=i[bc]or{}for cd,cp in pairs(bu)do
i[bc][cd]=cp
end
end
return i
end
local bm={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.doorControl.ID,"open","door_control",true},{capabilities.doorControl.ID,"close","door_control",false},{capabilities.valve.ID,"open","valve","open"},{capabilities.valve.ID,"close","valve","closed"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.windowShade.ID,"open","cover_state","open"},{capabilities.windowShade.ID,"close","cover_state","close"},{capabilities.windowShade.ID,"pause","cover_state","stop"},{capabilities.windowShadeLevel.ID,"setShadeLevel","cover_position","shadeLevel"},{capabilities.windowShadeTiltLevel.ID,"setShadeTiltLevel","cover_tilt","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"},{capabilities.colorTemperature.ID,"setColorTemperature","color_temperature","temperature",true},{capabilities.colorControl.ID,"setHue","color_hue","hue",true},{capabilities.colorControl.ID,"setSaturation","color_saturation","saturation",true},
{capabilities.colorControl.ID,"setColor","color",function(d)
return d.args and d.args.color or nil
end,true}
}local aL={[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"},[capabilities.colorTemperature.ID ..":"..capabilities.colorTemperature.commands.setColorTemperature.NAME]={"color_temperature"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setHue.NAME]={"color_hue"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setSaturation.NAME]={"color_saturation"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setColor.NAME]={"color_hue","color_saturation"}}
local function bD(a)
return type(a)==j and(a.network_type==ce.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)==ab)
end
local function ao(p,a)
if type(p)~="table"or type(a)~="table"or type(p.try_delete_device)~="function"then
return
end
if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(1,function()
p:try_delete_device(a.id)
end,string.format("delete unexpected child %s",tostring(a.id)))
return
end
p:try_delete_device(a.id)
end
local function aP(a,d,bX,n)
local b=h(a)if b==nil then
return false
end
local k=false
if b.datapoints then
k=b:send_named_mapping(a,bX,n,{component_id=d.component})or k
end
if b.zcl_clusters then
k=B.send_named_command(a,b.zcl_clusters,bX,n,{component_id=d.component,zcl_clusters=b.zcl_clusters,transition_time=bX=="brightness"and d.args and d.args.rate or nil})or k
end
if not k and b.protocol_writers and b.protocol_writers[bX]then
k=b.protocol_writers[bX](a,n,d)==true
end
return k
end
local function ai(a)
return bg.find(a:get_manufacturer(),a:get_model(),a)
end
local function aU(a)
local b=h(a)return b~=nil and b.zcl_clusters~=nil and B.has_cluster(b.zcl_clusters,B.CLUSTER_ON_OFF)
end
local function aG(a,e)
if type(a)~=j or type(a.get_endpoint_for_component_id)~=q then
return 1
end
local as=a:get_endpoint_for_component_id(e or o)if type(as)==j then
as=as[1]end
if type(as)~=aa then
return 1
end
return as
end
local function aC(a)
local b=h(a)return b~=nil and b.zcl_clusters~=nil and B.has_cluster(b.zcl_clusters,aE)
end
local function X(a,e,n)
local m=e or o
if type(a)~=j or not a:supports_capability_by_id(capabilities.alarm.ID,m)then
return
end
a:emit_component_event({id=m},capabilities.alarm.alarm[n]())
end
local function P(a,d,ct)
local b,n=h(a),ct~="off"if b~=nil and b.alarm_command_modes==true then
n=ct
end
return aP(a,d,"alarm",n)
end
local function z(a,e,bZ,bb,ca,cl)
if not aC(a)then
return false
end
local M=af.IASWD.types.SirenConfiguration(0)M:set_warning_mode(bZ)M:set_strobe(bb and 1 or 0)M:set_siren_level(ca)local as,d=aG(a,e),af.IASWD.server.commands.StartWarning(a,M,bA.Uint16(cl or 0),bA.Uint8(0),af.IASWD.types.IaswdLevel(bb and E or V))a:send(d:to_endpoint(as))return true
end
local l=an.create{get_preset=h,send=aP,resolve_definition=ai}
local function ar(p,a,b)
if b==nil then
return
end
if type(b.configure)==q then
b.configure(p,a)end
b:start_configuration(a,p)if b.zcl_clusters and b.zcl_configure~=false then
B.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)==j then
for _,cq in ipairs(b.zcl_initial_writes)do
B.send_named_command(a,b.zcl_clusters,cq.name,cq.value)end
end
end
local function bh(a,b)
if b and b.zcl_clusters then
B.start_runtime(a,b.zcl_clusters)B.emit_power_polling_state(a,b.zcl_clusters)if B.emit_ir_state~=nil then
B.emit_ir_state(a,b)end
if a.thread~=nil and type(a.thread.call_with_delay)==q then
a.thread:call_with_delay(2,function()
B.emit_power_polling_state(a,b.zcl_clusters)if B.emit_ir_state~=nil then
B.emit_ir_state(a,b)end
end,"zcl initial power polling state")
end
else
aj(a,b)end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)==q then
b.runtime_start(a,b)end
end
local function ag(a,f,br)
l.refresh_definitions(a)if br then
l.diagnose_bindings(a)end
bf(a,f)l.emit_numeric_metadata(a,f)l.emit_enum_metadata(a,f)
end
local function aO(a,e,aF,bI)
if type(aF)~=j or aF[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~=q then
return
end
local b=h(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bI or 2,function()
for _,bV in ipairs(aF)do
B.read_named_attribute(a,b.zcl_clusters,bV,{component_id=e})end
end,string.format("zcl delayed read %s",tostring(e or o)))
end
local function aW(a,e,n)
local m=e or o
if type(a)~=j or not a:supports_capability_by_id(capabilities.switch.ID,m)then
return
end
local cu=n and capabilities.switch.switch.on()or capabilities.switch.switch.off()a:emit_component_event({id=m},cu)
end
local function W(a,bI,cv)
if type(a)~=j or a.thread==nil or type(a.thread.call_with_delay)~=q then
return
end
a.thread:call_with_delay(bI,function()
local b=h(a)if b~=nil and b.datapoints~=nil then
b:send_state_request(a)end
end,cv or"ef00 delayed state request")
end
local function x(a,d,n)
local e,b=d and d.component or o,h(a)
if b==nil or b.datapoints==nil then
return
end
local bP=b and b.named_mappings_by_name
if bP==nil and b and b.datapoints then
bP=aZ.build_named_map(b.datapoints,"name")end
local cb=bP and bP.switch
if cb==nil or cb.suppress_optimistic_state~=true then
aW(a,e,n)end
if b.post_switch_state_query~=false then
W(a,1,"ef00 switch state read 1s")W(a,3,"ef00 switch state read 3s")end
end
local function ae(n)
local u=tonumber(n)if u==nil then
return nil
end
u=math.floor(u+0.5)if u<0 then
return 0
end
if u>100 then
return 100
end
return u
end
local function bd(a,e)
if type(a)~=j or type(a.get_latest_state)~=q then
return 0
end
local aI=a:get_latest_state(e or o,capabilities.switchLevel.ID,"level")return ae(aI)or 0
end
local function ay(a,e)
local m=e or o
if type(a)~=j then
return 0
end
local b=h(a)local aM=L.by_emit_name[
b and b.minimum_brightness_capability or"ef00Ts0601MinimumBrightness"]if type(aM)~=j or not a:supports_capability_by_id(aM.capability_id,m)then
return 0
end
local bs=a:get_latest_state(m,aM.capability_id,aM.attribute_name)local aY=tonumber(bs)if aY==nil or aY<=0 then
return 0
end
return ae(math.ceil(aY*100/aM.default_range.maximum))or 0
end
local function aQ(a,e,aI)
local m=e or o
if type(a)~=j or not a:supports_capability_by_id(capabilities.switchLevel.ID,m)then
return
end
a:emit_component_event({id=m},capabilities.switchLevel.level(aI))
end
local function al(a,d)
local e,J=d and d.component or o,d and d.args and d.args.stepSize or nil

J=tonumber(J)if J==nil then
return
end
J=math.floor(J+0.5)if J<-100 then
J=-100
elseif J>100 then
J=100
end
local G=ae(bd(a,e)+J)if G==nil then
return
end
local bk=ay(a,e)if G<bk then
G=bk
end
if G>0 then
aP(a,d,"switch",true)end
local k=aP(a,d,"brightness",G)if G==0 then
k=aP(a,d,"switch",false)or k
end
if k then
aQ(a,e,G)if G==0 then
x(a,d,false)else
x(a,d,true)end
end
end
local function aH()
local i={}for _,cg in ipairs(bm)do
local by,cmd_name,cm,av,bO=cg[1],cg[2],cg[3],cg[4],cg[5]if i[by]==nil then
i[by]={}end
i[by][cmd_name]=function(_,a,d)
local n=av
if type(av)==q then
n=av(d)elseif type(av)==ab and d.args and d.args[av]~=nil then
n=d.args[av]end
local b=h(a)if bO and(b==nil or b.auto_on_before_light_command~=false)then
aP(a,d,"switch",true)end
local k=aP(a,d,cm,n)if k then
local bM=aL[by ..":"..cmd_name]if bM~=nil then
aO(a,d.component,bM,2)end
end
end
end
l.register_handlers(i)local Z={}
local function ah(f)
for _,ba in ipairs(f.capability_commands or{})do
local w,command_name=ba.capability_id,ba.command_name

local aN=w ..":"..command_name
if not Z[aN]then
Z[aN]=true
i[w]=i[w]or{}local bT=i[w][command_name]
i[w][command_name]=function(p,a,d)
local b=h(a)for _,ac in ipairs(b and b.capability_commands or{})do
if ac.capability_id==w and ac.command_name==command_name then
local n=ac.value
if ac.argument_name~=nil then
n=d.args and d.args[ac.argument_name]or nil
end
return aP(a,d,ac.mapping_name,n)end
end
if bT~=nil then return bT(p,a,d)end
end
end
end
for _,bK in ipairs(f.device_variants or{})do ah(bK.definition)end
end
for _,be in pairs(bg.all())do
for _,f in pairs(be)do ah(f)end
end
i[capabilities.switch.ID]=i[capabilities.switch.ID]or{}
i[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(p,a,d)
aw.route{driver=p,device=a,command=d,value=true,uses_zcl_on_off=aU,send_named=aP,
begin_power_poll_burst=function(bl)
local b=h(bl)if b~=nil and b.zcl_clusters~=nil and B.begin_power_poll_burst~=nil then
B.begin_power_poll_burst(bl,b.zcl_clusters)end
end,
after_ef00_switch_command=x,default_handler=bt}
end
i[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(p,a,d)
aw.route{driver=p,device=a,command=d,value=false,uses_zcl_on_off=aU,send_named=aP,after_ef00_switch_command=x,default_handler=bq}
end
i[az]={
[ak]=function(_,a,d)
al(a,d)
end
}i[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,d)
local k=z(a,d.component,au,false,V,0)if not k then
k=P(a,d,"off")end
if k then
X(a,d.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,d)
local k=z(a,d.component,Y,false,E,C)if not k then
k=P(a,d,"siren")end
if k then
X(a,d.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,d)
local k=z(a,d.component,au,true,V,C)if not k then
k=P(a,d,"strobe")end
if k then
X(a,d.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,d)
local k=z(a,d.component,Y,true,E,C)if not k then
k=P(a,d,"both")end
if k then
X(a,d.component,"both")end
end
}i[capabilities.windowShadePreset.ID]={
[capabilities.windowShadePreset.commands.setPresetPosition.NAME]=function(_,a,d)
local aI=d.args and d.args.position or nil
if type(aI)~=aa then
return
end
a:set_field(ap(d.component),aI,{persist=true})a:emit_component_event({id=d.component},capabilities.windowShadePreset.position(aI))
end,
[capabilities.windowShadePreset.commands.presetPosition.NAME]=function(_,a,d)
local aI=H(a,d.component)aP(a,d,"cover_position",aI)
end
}i[capabilities.energyMeter.ID]=i[capabilities.energyMeter.ID]or{}i[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
bS.handle_reset
i[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(p,a)
local b=h(a)if b==nil then
return
end
if type(b.parent_refresh)==q then
b.parent_refresh(a,b,p)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)==q then
b.zcl_refresh_before_read_all(a,b)end
B.read_all_attributes(a,b.zcl_clusters)end
end
}if g~=nil then
i[g.capability_id]=i[g.capability_id]or{}
i[g.capability_id][g.command_name]=function(_,a,d)
local b=h(a)if b==nil then
return
end
local n=d.args and d.args[g.argument_name]or nil
if b.zcl_clusters~=nil then
B.set_power_poll_interval(a,b.zcl_clusters,n)return
end
if not F(a,b)then
return
end
local bU=y(n)if bU==nil then
return
end
a:set_field(N,bU,{persist=true})aj(a,b)
end
end
if t~=nil then
i[t.capability_id]=i[t.capability_id]or{}
i[t.capability_id][t.command_name]=function(_,a,d)
local b=h(a)if b==nil or b.ir_controller~=true then
return
end
local n=d.args and d.args[t.argument_name]or nil
if n=="start"then
B.start_ir_learning(a,b)elseif n=="stop"then
B.stop_ir_learning(a,b)end
end
end
if s~=nil then
i[s.capability_id]=i[s.capability_id]or{}
i[s.capability_id][s.command_name]=function(_,a,d)
local b=h(a)if b==nil or b.ir_controller~=true then
return
end
local bn=d.args or{}local n=bn[s.argument_name]if type(n)~=ab and type(bn.value)==ab then
n=bn.value
end
if type(n)~=ab or n==""then
return
end
B.send_ir_code(a,b,n)
end
end
return i
end
local bC={supported_capabilities={},additional_zcl_profiles=A,zigbee_handlers={cluster=aV(),global=B.build_zigbee_global_handlers(h),attr=B.build_zigbee_attr_handlers(h),zdo={[aD]=aX}},lifecycle_handlers={
init=function(p,a)
if bD(a)then
ao(p,a)return
end
local f=ai(a)local ax=f and f.valid_parent_profiles
if f and f.profile and a.profile.id~=f.profile and
not(type(f.parent_profile_matches)==q and f.parent_profile_matches(a))and
(type(ax)~=j or ax[a.profile.id]~=true)then
a:try_update_metadata{profile=f.profile}end
U.apply(a,f)ag(a,f,true)l.emit_driver_message(a,"Custom motion controls initialized.")local b=h(a)bh(a,b)aA.start_daily(a)O(a)l.maybe_request_initial_custom_state(a,b)
end,
doConfigure=function(p,a)
ar(p,a,h(a))
end,
driverSwitched=function(p,a)
local b=h(a)if b==nil then
return
end
ar(p,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(p,a,_,bn)
if not bn.old_st_store then
return
end
local f,aT=ai(a),a.profile.id~=bn.old_st_store.profile.id
if aT then
U.apply(a,f)ar(p,a,h(a))end
local b=h(a)if f~=nil and type(f.preferences_changed)==q then
f.preferences_changed(a,bn.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bn.old_st_store.preferences)if b.zcl_clusters then
B.emit_power_polling_state(a,b.zcl_clusters)else
T(a,b)end
end
aA.start_daily(a)O(a)ag(a,f,aT)
end
},capability_handlers=aH(),health_check=false}local bQ=require"st.zigbee"local p=bQ("tuya-universal",bC)local bB=p.zigbee_message_dispatcher
local ck=bB.dispatch
function bB:dispatch(p,a,bi,...)
bv.filter(bi)if B.retry_reporting_on_rx then B.retry_reporting_on_rx(a,bi)end
local b=h(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,bi)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,o)then
local cc={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(bi.lqi.value,cc))if bi.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=bi.rssi.value,unit="dBm"},cc))end
end
return ck(self,p,a,bi,...)
end
p:run()
