local ba,A,bi,K,capabilities,cc,bC,ad,U,ak,az,bR,au,bv,br=require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local g,q,p,S,aj,M,ao,o,C,Q,R,aD,as,Y,V,D,B,ay,ag,aC,aN=K.by_emit_name.power_poll_interval,K.by_emit_name.learn_ir_code,K.by_emit_name.ir_code_to_send,"_presetLevel",50,"_tuya_power_poll_interval_seconds",300,5,3600,5,"s",1282,0,3,0,3,300,"statelessSwitchLevelStep","stepLevel",19,setmetatable({},{__mode="k"})















local function aI()
local bz,z=bi.all(),{}for _,ci in pairs(bz)do
for _,e in pairs(ci)do
for _,cd in ipairs(e.additional_zcl_profiles or{})do
z[cd]=true
end
if e.zcl_clusters then
A.register_attributes_from_mappings(e.zcl_clusters)A.register_cluster_commands_from_mappings(e.zcl_clusters)A.prepare_mappings(e.zcl_clusters)end
end
end
return z
end
local z=aI()
local function h(a)
local ce=aN[a]if ce then
return ce
end
local bp,cn=a:get_manufacturer(),a:get_model()if not bp or not cn then
return nil
end
local e=bi.find(bp,cn)if not e then
return nil
end
local b=ba.build_base_preset(e)for cq,n in pairs(e)do
if cq~="fingerprints"and b[cq]==nil then
b[cq]=n
end
end
if b.zcl_clusters then
A.prepare_mappings(b.zcl_clusters)end
aN[a]=b
return b
end
local function aY(_,a)
local b=h(a)if b==nil then
return false
end
return b:apply_announce(a)
end
az.set_requester(function(a)
local bW=h(a).zcl_clusters
if A.find_mapping(bW,1,32)==nil then
local bF=A.find_mapping(bW,1,33)if bF~=nil then
return A.read_mapping(a,bF,{endpoint=a:get_endpoint(1)})end
end
return A.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=h(a)return b~=nil and b.zcl_clusters~=nil and
A.has_cluster(b.zcl_clusters,A.CLUSTER_POWER_CONFIGURATION)
end)
local aA=require"runtime.capability_support".is_callable
local function ar(a,u)
if type(a)~="table"or type(u)~="string"then
return false
end
local bB=a.profile and a.profile.components or nil
local cr=type(bB)=="table"and bB.main or nil
local aT=type(cr)=="table"and cr.capabilities or nil
if type(aT)~="table"then
return false
end
for _,s in ipairs(aT)do
if type(s)=="table"and s.id==u then
return true
end
end
return false
end
local function x(n)
local r=tonumber(n)if r==nil then
return nil
end
r=math.floor(r+0.5)if r<o then
r=o
elseif r>C then
r=C
end
local bN=r%Q
if bN~=0 then
r=r-bN
if r<o then
r=o
end
end
return r
end
local function E(a,b)
return type(b)=="table"and b.zcl_clusters==nil
and type(b.datapoints)=="table"and g~=nil
and ar(a,g.capability_id)
end
local function H(a,b)
local cm,bJ=x(a:get_field(M)),x(b and b.default_power_poll_interval_seconds)return cm or bJ or ao
end
local function T(a,b)
if not E(a,b)then
return false
end
local s=capabilities[g.capability_id]local aS=s and s[g.attribute_name]or nil
if not aA(aS)and s and type(s.attributes)=="table"then
aS=s.attributes[g.attribute_name]end
if not aA(aS)then
return false
end
local ab=s and s[g.range_attribute_name]or nil
if not aA(ab)and s and type(s.attributes)=="table"then
ab=s.attributes[g.range_attribute_name]end
if aA(ab)then
a:emit_event(ab{value={minimum=o,maximum=C,step=Q},unit=R})end
a:emit_event(aS{value=H(a,b),unit=R})return true
end
local function af(a,b)
if not E(a,b)then
return false
end
b:start_query_timer(a,H(a,b))T(a,b)return true
end
local function an(f)
return string.format("%s:%s",S,tostring(f or"main"))
end
local function G(a,f)
f=f or"main"local ch=a:get_latest_state(f,capabilities.windowShadePreset.ID,"position")if type(ch)=="number"then
return ch
end
local bH=a:get_field(an(f))if type(bH)~="number"then
bH=a:get_field(S)end
if type(bH)=="number"then
return bH
end
local bG=a.preferences and a.preferences.presetPosition or nil
if type(bG)=="number"then
return bG
end
return aj
end
local function N(a)
for _,f in ipairs(U.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.windowShadePreset.ID,f)then
a:emit_component_event({id=f},capabilities.windowShadePreset.position(G(a,f)))end
end
end
local function bh(a,e)
if type(e)~="table"or type(e.button_actions)~="table"then
return
end
local by=e.button_actions
for _,f in ipairs(U.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,f)then
a:emit_component_event({id=f},capabilities.button.supportedButtonValues(by))a:emit_component_event({id=f},capabilities.button.numberOfButtons{value=1})end
end
end
local function J(_,a,bK)
local b=h(a)if b then
b:apply_message(a,bK)end
end
local function aW()
local i,bk={[ba.EF00_CLUSTER]={[ba.GET_DATA]=J,[ba.SET_DATA_RESPONSE]=J,[ba.REPORT_STATUS]=J,[ba.ACTIVE_STATUS_REPORT]=J,[ba.SET_TIME]=J,[ba.CONNECTION_STATUS]=J,[ba.MCU_VERSION_RESPONSE]=J}},A.build_zigbee_cluster_handlers(h)for be,bw in pairs(bk)do
i[be]=i[be]or{}for cb,co in pairs(bw)do
i[be][cb]=co
end
end
return i
end
local bn={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.doorControl.ID,"open","door_control",true},{capabilities.doorControl.ID,"close","door_control",false},{capabilities.valve.ID,"open","valve","open"},{capabilities.valve.ID,"close","valve","closed"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.windowShade.ID,"open","cover_state","open"},{capabilities.windowShade.ID,"close","cover_state","close"},{capabilities.windowShade.ID,"pause","cover_state","stop"},{capabilities.windowShadeLevel.ID,"setShadeLevel","cover_position","shadeLevel"},{capabilities.windowShadeTiltLevel.ID,"setShadeTiltLevel","cover_tilt","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"},{capabilities.colorTemperature.ID,"setColorTemperature","color_temperature","temperature",true},{capabilities.colorControl.ID,"setHue","color_hue","hue",true},{capabilities.colorControl.ID,"setSaturation","color_saturation","saturation",true},
{capabilities.colorControl.ID,"setColor","color",function(d)
return d.args and d.args.color or nil
end,true}
}local aL={[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"},[capabilities.colorTemperature.ID ..":"..capabilities.colorTemperature.commands.setColorTemperature.NAME]={"color_temperature"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setHue.NAME]={"color_hue"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setSaturation.NAME]={"color_saturation"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setColor.NAME]={"color_hue","color_saturation"}}
local function t(a)
return type(a)=="table"and(a.network_type==cc.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)=="string")
end
local function am(j,a,aJ)
if type(j)~="table"or type(a)~="table"or type(j.try_delete_device)~="function"then
return
end
if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(1,function()
if type(aJ)=="function"and aJ()then return end
j:try_delete_device(a.id)
end,string.format("delete unexpected child %s",tostring(a.id)))
return
end
if type(aJ)=="function"and aJ()then return end
j:try_delete_device(a.id)
end
local v
local function aQ(a,d,bq,n)
local b=h(a)if b==nil or not v(b,a,bq)then
return false
end
local k=false
if b.datapoints then
k=b:send_named_mapping(a,bq,n,{component_id=d.component})or k
end
if b.zcl_clusters then
k=A.send_named_command(a,b.zcl_clusters,bq,n,{component_id=d.component,zcl_clusters=b.zcl_clusters,transition_time=bq=="brightness"and d.args and d.args.rate or nil})or k
end
if not k and b.protocol_writers and b.protocol_writers[bq]then
k=b.protocol_writers[bq](a,n,d)==true
end
return k
end
local function O(a)
return bi.find(a:get_manufacturer(),a:get_model())
end
local function al(j,a)
if not t(a)or type(j)~="table"or
type(j.get_device_info)~="function"then
return nil
end
local bc=j:get_device_info(a.parent_device_id)if bc==nil then
return nil
end
return O(bc),bc
end
local function ah(j,a)
local e,bc=al(j,a)local bx=e~=nil and e.allow_child_devices==true
if bx and type(e.is_expected_child)=="function"then
bx=e.is_expected_child(bc,a,e)==true
end
if not bx then return false end
aN[a]=e
if type(e.child_runtime_start)=="function"then
e.child_runtime_start(a,e,bc)end
return true
end
v=function(b,a,bq)
if not t(a)then return true end
return type(b)=="table"and
type(b.child_command_allowed)=="function"and
b.child_command_allowed(a,bq,b)==true
end
local function ax(j,a,e)
if type(e)~="table"or type(e.create_child_devices)~="function"then
return
end
local cf=function()
e.create_child_devices(j,a,e)
end
if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(1,cf,"create dynamic endpoint children")return
end
cf()
end
local function aV(a)
local b=h(a)return b~=nil and b.zcl_clusters~=nil and A.has_cluster(b.zcl_clusters,A.CLUSTER_ON_OFF)
end
local function aF(a,f)
if type(a)~="table"or type(a.get_endpoint_for_component_id)~="function"then
return 1
end
local aq=a:get_endpoint_for_component_id(f or"main")if type(aq)=="table"then
aq=aq[1]end
if type(aq)~="number"then
return 1
end
return aq
end
local function aB(a)
local b=h(a)return b~=nil and b.zcl_clusters~=nil and A.has_cluster(b.zcl_clusters,aD)
end
local function X(a,f,n)
local m=f or"main"if type(a)~="table"or not a:supports_capability_by_id(capabilities.alarm.ID,m)then
return
end
a:emit_component_event({id=m},capabilities.alarm.alarm[n]())
end
local function P(a,d,cs)
local b,n=h(a),cs~="off"if b~=nil and b.alarm_command_modes==true then
n=cs
end
return aQ(a,d,"alarm",n)
end
local function y(a,f,bX,bd,bY,cl)
if not aB(a)then
return false
end
local L=ad.IASWD.types.SirenConfiguration(0)L:set_warning_mode(bX)L:set_strobe(bd and 1 or 0)L:set_siren_level(bY)local aq,d=aF(a,f),ad.IASWD.server.commands.StartWarning(a,L,bC.Uint16(cl or 0),bC.Uint8(0),ad.IASWD.types.IaswdLevel(bd and D or V))a:send(d:to_endpoint(aq))return true
end
local l=ak.create{get_preset=h,send=aQ,resolve_definition=O}
local function ap(j,a,b)
if b==nil then
return
end
if type(b.configure)=="function"then
b.configure(j,a)end
b:start_configuration(a,j)if b.zcl_clusters and b.zcl_configure~=false then
A.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)=="table"then
for _,cp in ipairs(b.zcl_initial_writes)do
A.send_named_command(a,b.zcl_clusters,cp.name,cp.value)end
end
end
local function bj(a,b)
if b and b.zcl_clusters then
A.start_runtime(a,b.zcl_clusters)A.emit_power_polling_state(a,b.zcl_clusters)if A.emit_ir_state~=nil then
A.emit_ir_state(a,b)end
if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
a.thread:call_with_delay(2,function()
A.emit_power_polling_state(a,b.zcl_clusters)if A.emit_ir_state~=nil then
A.emit_ir_state(a,b)end
end,"zcl initial power polling state")
end
else
af(a,b)end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)=="function"then
b.runtime_start(a,b)end
end
local function ae(a,e,bt)
l.refresh_definitions(a)if bt then
l.diagnose_bindings(a)end
bh(a,e)l.emit_numeric_metadata(a,e)l.emit_enum_metadata(a,e)
end
local function aP(a,f,aE,bI)
if type(aE)~="table"or aE[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~="function"then
return
end
local b=h(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bI or 2,function()
for _,bV in ipairs(aE)do
A.read_named_attribute(a,b.zcl_clusters,bV,{component_id=f})end
end,string.format("zcl delayed read %s",tostring(f or"main")))
end
local function aX(a,f,n)
local m=f or"main"if type(a)~="table"or not a:supports_capability_by_id(capabilities.switch.ID,m)then
return
end
local ct=n and capabilities.switch.switch.on()or capabilities.switch.switch.off()a:emit_component_event({id=m},ct)
end
local function W(a,bI,cu)
if type(a)~="table"or a.thread==nil or type(a.thread.call_with_delay)~="function"then
return
end
a.thread:call_with_delay(bI,function()
local b=h(a)if b~=nil and b.datapoints~=nil then
b:send_state_request(a)end
end,cu or"ef00 delayed state request")
end
local function w(a,d,n)
local f,b=d and d.component or"main",h(a)if b==nil or b.datapoints==nil then
return
end
local bP=b and b.named_mappings_by_name
if bP==nil and b and b.datapoints then
bP=ba.build_named_map(b.datapoints,"name")end
local bZ=bP and bP.switch
if bZ==nil or bZ.suppress_optimistic_state~=true then
aX(a,f,n)end
if b.post_switch_state_query~=false then
W(a,1,"ef00 switch state read 1s")W(a,3,"ef00 switch state read 3s")end
end
local function ac(n)
local r=tonumber(n)if r==nil then
return nil
end
r=math.floor(r+0.5)if r<0 then
return 0
end
if r>100 then
return 100
end
return r
end
local function bf(a,f)
if type(a)~="table"or type(a.get_latest_state)~="function"then
return 0
end
local aH=a:get_latest_state(f or"main",capabilities.switchLevel.ID,"level")return ac(aH)or 0
end
local function aw(a,f)
local m=f or"main"if type(a)~="table"then
return 0
end
local b=h(a)local aM=K.by_emit_name[
b and b.minimum_brightness_capability or"ef00Ts0601MinimumBrightness"]if type(aM)~="table"or not a:supports_capability_by_id(aM.capability_id,m)then
return 0
end
local bu=a:get_latest_state(m,aM.capability_id,aM.attribute_name)local aZ=tonumber(bu)if aZ==nil or aZ<=0 then
return 0
end
return ac(math.ceil(aZ*100/aM.default_range.maximum))or 0
end
local function aR(a,f,aH)
local m=f or"main"if type(a)~="table"or not a:supports_capability_by_id(capabilities.switchLevel.ID,m)then
return
end
a:emit_component_event({id=m},capabilities.switchLevel.level(aH))
end
local function ai(a,d)
local f,I=d and d.component or"main",d and d.args and d.args.stepSize or nil
I=tonumber(I)if I==nil then
return
end
I=math.floor(I+0.5)if I<-100 then
I=-100
elseif I>100 then
I=100
end
local F=ac(bf(a,f)+I)if F==nil then
return
end
local bl=aw(a,f)if F<bl then
F=bl
end
if F>0 then
aQ(a,d,"switch",true)end
local k=aQ(a,d,"brightness",F)if F==0 then
k=aQ(a,d,"switch",false)or k
end
if k then
aR(a,f,F)if F==0 then
w(a,d,false)else
w(a,d,true)end
end
end
local function aG()
local i={}for _,cg in ipairs(bn)do
local bA,cmd_name,bU,at,bO=cg[1],cg[2],cg[3],cg[4],cg[5]if i[bA]==nil then
i[bA]={}end
i[bA][cmd_name]=function(_,a,d)
local n=at
if type(at)=="function"then
n=at(d)elseif type(at)=="string"and d.args and d.args[at]~=nil then
n=d.args[at]end
local b=h(a)if not v(b,a,bU)then
return
end
if bO and(b==nil or b.auto_on_before_light_command~=false)then
aQ(a,d,"switch",true)end
local k=aQ(a,d,bU,n)if k then
local bM=aL[bA ..":"..cmd_name]if bM~=nil then
aP(a,d.component,bM,2)end
end
end
end
l.register_handlers(i)local Z={}for _,bg in pairs(bi.all())do
for _,e in pairs(bg)do
for _,bb in ipairs(e.capability_commands or{})do
local u,command_name=bb.capability_id,bb.command_name

local aO=u ..":"..command_name
if not Z[aO]then
Z[aO]=true
i[u]=i[u]or{}local bS=i[u][command_name]
i[u][command_name]=function(j,a,d)
local b=h(a)for _,aa in ipairs(b and b.capability_commands or{})do
if aa.capability_id==u and aa.command_name==command_name then
local n=aa.value
if aa.argument_name~=nil then
n=d.args and d.args[aa.argument_name]or nil
end
return aQ(a,d,aa.mapping_name,n)end
end
if bS~=nil then return bS(j,a,d)end
end
end
end
end
end
i[capabilities.switch.ID]=i[capabilities.switch.ID]or{}
i[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(j,a,d)
if not v(h(a),a,"switch")then return end
au.route{driver=j,device=a,command=d,value=true,uses_zcl_on_off=aV,send_named=aQ,
begin_power_poll_burst=function(bm)
local b=h(bm)if b~=nil and b.zcl_clusters~=nil and A.begin_power_poll_burst~=nil then
A.begin_power_poll_burst(bm,b.zcl_clusters)end
end,
after_ef00_switch_command=w,default_handler=bv}
end
i[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(j,a,d)
if not v(h(a),a,"switch")then return end
au.route{driver=j,device=a,command=d,value=false,uses_zcl_on_off=aV,send_named=aQ,after_ef00_switch_command=w,default_handler=br}
end
i[ay]={
[ag]=function(_,a,d)
ai(a,d)
end
}i[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,d)
local k=y(a,d.component,as,false,V,0)if not k then
k=P(a,d,"off")end
if k then
X(a,d.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,d)
local k=y(a,d.component,Y,false,D,B)if not k then
k=P(a,d,"siren")end
if k then
X(a,d.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,d)
local k=y(a,d.component,as,true,V,B)if not k then
k=P(a,d,"strobe")end
if k then
X(a,d.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,d)
local k=y(a,d.component,Y,true,D,B)if not k then
k=P(a,d,"both")end
if k then
X(a,d.component,"both")end
end
}i[capabilities.windowShadePreset.ID]={
[capabilities.windowShadePreset.commands.setPresetPosition.NAME]=function(_,a,d)
local aH=d.args and d.args.position or nil
if type(aH)~="number"then
return
end
a:set_field(an(d.component),aH,{persist=true})a:emit_component_event({id=d.component},capabilities.windowShadePreset.position(aH))
end,
[capabilities.windowShadePreset.commands.presetPosition.NAME]=function(_,a,d)
local aH=G(a,d.component)aQ(a,d,"cover_position",aH)
end
}i[capabilities.energyMeter.ID]=i[capabilities.energyMeter.ID]or{}i[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
bR.handle_reset
i[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(j,a)
local b=h(a)if b==nil then
return
end
if t(a)and type(b.child_refresh)=="function"then
b.child_refresh(a,b)return
end
if not t(a)and type(b.parent_refresh)=="function"then
b.parent_refresh(a,b)return
end
if type(b.parent_refresh)=="function"then
b.parent_refresh(a,b,j)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)=="function"then
b.zcl_refresh_before_read_all(a,b)end
A.read_all_attributes(a,b.zcl_clusters)end
end
}if g~=nil then
i[g.capability_id]=i[g.capability_id]or{}
i[g.capability_id][g.command_name]=function(_,a,d)
local b=h(a)if b==nil then
return
end
local n=d.args and d.args[g.argument_name]or nil
if b.zcl_clusters~=nil then
A.set_power_poll_interval(a,b.zcl_clusters,n)return
end
if not E(a,b)then
return
end
local bT=x(n)if bT==nil then
return
end
a:set_field(M,bT,{persist=true})af(a,b)
end
end
if q~=nil then
i[q.capability_id]=i[q.capability_id]or{}
i[q.capability_id][q.command_name]=function(_,a,d)
local b=h(a)if b==nil or b.ir_controller~=true then
return
end
local n=d.args and d.args[q.argument_name]or nil
if n=="start"then
A.start_ir_learning(a,b)elseif n=="stop"then
A.stop_ir_learning(a,b)end
end
end
if p~=nil then
i[p.capability_id]=i[p.capability_id]or{}
i[p.capability_id][p.command_name]=function(_,a,d)
local b=h(a)if b==nil or b.ir_controller~=true then
return
end
local bo=d.args or{}local n=bo[p.argument_name]if type(n)~="string"and type(bo.value)=="string"then
n=bo.value
end
if type(n)~="string"or n==""then
return
end
A.send_ir_code(a,b,n)
end
end
return i
end
local bE={supported_capabilities={},additional_zcl_profiles=z,zigbee_handlers={cluster=aW(),global=A.build_zigbee_global_handlers(h),attr=A.build_zigbee_attr_handlers(h),zdo={[aC]=aY}},lifecycle_handlers={
init=function(j,a)
if t(a)then
if ah(j,a)then return end
am(j,a,function()
return ah(j,a)
end)
return
end
local e=O(a)local av=e and e.valid_parent_profiles
if e and e.profile and a.profile.id~=e.profile and
not(type(e.parent_profile_matches)=="function"and e.parent_profile_matches(a))and
(type(av)~="table"or av[a.profile.id]~=true)then
a:try_update_metadata{profile=e.profile}end
U.apply(a,e)ae(a,e,true)l.emit_driver_message(a,"Custom motion controls initialized.")local b=h(a)bj(a,b)az.start_daily(a)N(a)l.maybe_request_initial_custom_state(a,b)ax(j,a,e)
end,
doConfigure=function(j,a)
if t(a)then
return
end
ap(j,a,h(a))
end,
driverSwitched=function(j,a)
if t(a)then
return
end
local b=h(a)if b==nil then
return
end
ap(j,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(j,a,_,bo)
if t(a)then
return
end
if not bo.old_st_store then
return
end
local e,aU=O(a),a.profile.id~=bo.old_st_store.profile.id
if aU then
U.apply(a,e)ap(j,a,h(a))end
local b=h(a)if e~=nil and type(e.preferences_changed)=="function"then
e.preferences_changed(a,bo.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bo.old_st_store.preferences)if b.zcl_clusters then
A.emit_power_polling_state(a,b.zcl_clusters)else
T(a,b)end
end
az.start_daily(a)N(a)ae(a,e,aU)
end
},capability_handlers=aG(),health_check=false}local bQ=require"st.zigbee"local j=bQ("tuya-universal",bE)local bD=j.zigbee_message_dispatcher
local ck=bD.dispatch
function bD:dispatch(j,a,bs,...)
if A.retry_reporting_on_rx then A.retry_reporting_on_rx(a,bs)end
local b=h(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,bs)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,"main")then
local ca={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(bs.lqi.value,ca))if bs.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=bs.rssi.value,unit="dBm"},ca))end
end
return ck(self,j,a,bs,...)
end
j:run()
