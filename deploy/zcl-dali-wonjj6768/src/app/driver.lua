local q,ae,ad,h,j,bg,D,bp,N,capabilities,cm,bK,ai,bF,X,aq,aF,ca,aA,bC,bz="main","string","number","function","table",require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"runtime.standard_invalid",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local g,t,s,V,ap,P,au,r,F,T,U,aJ,ay,ab,Y,G,E,aE,am,aI,aT=N.by_emit_name.power_poll_interval,N.by_emit_name.learn_ir_code,N.by_emit_name.ir_code_to_send,"_presetLevel",50,"_tuya_power_poll_interval_seconds",300,5,3600,5,"s",1282,0,3,0,3,300,"statelessSwitchLevelStep","stepLevel",19,setmetatable({},{__mode="k"})















local function aO()
local bH,C=bp.all(),{}
local function cg(d)
for _,cn in ipairs(d.additional_zcl_profiles or{})do
C[cn]=true
end
if d.zcl_clusters then
D.register_attributes_from_mappings(d.zcl_clusters)D.register_cluster_commands_from_mappings(d.zcl_clusters)D.prepare_mappings(d.zcl_clusters)end
for _,bT in ipairs(d.device_variants or{})do cg(bT.definition)end
end
for _,cr in pairs(bH)do
for _,d in pairs(cr)do
cg(d)end
end
return C
end
local C=aO()
local function i(a)
local bh=aT[a]if bh and bh._definition==nil then return bh end
local bx,cw=a:get_manufacturer(),a:get_model()if not bx or not cw then
return nil
end
local d=bp.find(bx,cw,a)if not d then
return nil
end
if bh and bh._definition==d then return bh end
local b=bg.build_base_preset(d)for cz,p in pairs(d)do
if cz~="fingerprints"and b[cz]==nil then
b[cz]=p
end
end
if b.zcl_clusters then
D.prepare_mappings(b.zcl_clusters)end
b._definition=d
aT[a]=b
return b
end
local function be(_,a)
local b=i(a)if b==nil then
return false
end
return b:apply_announce(a)
end
aF.set_requester(function(a)
local cf=i(a).zcl_clusters
if D.find_mapping(cf,1,32)==nil then
local bN=D.find_mapping(cf,1,33)if bN~=nil then
return D.read_mapping(a,bN,{endpoint=a:get_endpoint(1)})end
end
return D.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=i(a)return b~=nil and b.zcl_clusters~=nil and
D.has_cluster(b.zcl_clusters,D.CLUSTER_POWER_CONFIGURATION)
end)
local aG=require"runtime.capability_support".is_callable
local function ax(a,x)
if type(a)~=j or type(x)~=ae then
return false
end
local bJ=a.profile and a.profile.components or nil
local cA=type(bJ)==j and bJ.main or nil
local aZ=type(cA)==j and cA.capabilities or nil
if type(aZ)~=j then
return false
end
for _,v in ipairs(aZ)do
if type(v)==j and v.id==x then
return true
end
end
return false
end
local function A(p)
local u=tonumber(p)if u==nil then
return nil
end
u=math.floor(u+0.5)if u<r then
u=r
elseif u>F then
u=F
end
local bW=u%T
if bW~=0 then
u=u-bW
if u<r then
u=r
end
end
return u
end
local function H(a,b)
return type(b)==j
and b.zcl_clusters==nil
and type(b.datapoints)==j
and g~=nil
and ax(a,g.capability_id)
end
local function K(a,b)
local cv,bS=A(a:get_field(P)),A(b and b.default_power_poll_interval_seconds)return cv or bS or au
end
local function W(a,b)
if not H(a,b)then
return false
end
local v=capabilities[g.capability_id]local aY=v and v[g.attribute_name]or nil
if not aG(aY)and v and type(v.attributes)==j then
aY=v.attributes[g.attribute_name]end
if not aG(aY)then
return false
end
local ag=v and v[g.range_attribute_name]or nil
if not aG(ag)and v and type(v.attributes)==j then
ag=v.attributes[g.range_attribute_name]end
if aG(ag)then
a:emit_event(ag{value={minimum=r,maximum=F,step=T},unit=U})end
a:emit_event(aY{value=K(a,b),unit=U})return true
end
local function al(a,b)
if not H(a,b)then
return false
end
b:start_query_timer(a,K(a,b))W(a,b)return true
end
local function at(f)
return string.format("%s:%s",V,tostring(f or q))
end
local function J(a,f)
f=f or q
local cq=a:get_latest_state(f,capabilities.windowShadePreset.ID,"position")if type(cq)==ad then
return cq
end
local bP=a:get_field(at(f))if type(bP)~=ad then
bP=a:get_field(V)end
if type(bP)==ad then
return bP
end
local bO=a.preferences and a.preferences.presetPosition or nil
if type(bO)==ad then
return bO
end
return ap
end
local function Q(a)
for _,f in ipairs(X.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.windowShadePreset.ID,f)then
a:emit_component_event({id=f},capabilities.windowShadePreset.position(J(a,f)))end
end
end
local function bo(a,d)
if type(d)~=j or type(d.button_actions)~=j then
return
end
local bG=d.button_actions
for _,f in ipairs(X.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,f)then
a:emit_component_event({id=f},capabilities.button.supportedButtonValues(bG))a:emit_component_event({id=f},capabilities.button.numberOfButtons{value=1})end
end
end
local function M(_,a,bU)
local b=i(a)if b then
b:apply_message(a,bU)end
end
local function bc()
local k,bs={[bg.EF00_CLUSTER]={[bg.GET_DATA]=M,[bg.SET_DATA_RESPONSE]=M,[bg.REPORT_STATUS]=M,[bg.ACTIVE_STATUS_REPORT]=M,[bg.SET_TIME]=M,[bg.CONNECTION_STATUS]=M,[bg.MCU_VERSION_RESPONSE]=M}},D.build_zigbee_cluster_handlers(i)for bl,bD in pairs(bs)do
k[bl]=k[bl]or{}for cl,cx in pairs(bD)do
k[bl][cl]=cx
end
end
return k
end
local bv={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.doorControl.ID,"open","door_control",true},{capabilities.doorControl.ID,"close","door_control",false},{capabilities.valve.ID,"open","valve","open"},{capabilities.valve.ID,"close","valve","closed"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.windowShade.ID,"open","cover_state","open"},{capabilities.windowShade.ID,"close","cover_state","close"},{capabilities.windowShade.ID,"pause","cover_state","stop"},{capabilities.windowShadeLevel.ID,"setShadeLevel","cover_position","shadeLevel"},{capabilities.windowShadeTiltLevel.ID,"setShadeTiltLevel","cover_tilt","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"},{capabilities.colorTemperature.ID,"setColorTemperature","color_temperature","temperature",true},{capabilities.colorControl.ID,"setHue","color_hue","hue",true},{capabilities.colorControl.ID,"setSaturation","color_saturation","saturation",true},
{capabilities.colorControl.ID,"setColor","color",function(e)
return e.args and e.args.color or nil
end,true}
}local aR={[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"},[capabilities.colorTemperature.ID ..":"..capabilities.colorTemperature.commands.setColorTemperature.NAME]={"color_temperature"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setHue.NAME]={"color_hue"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setSaturation.NAME]={"color_saturation"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setColor.NAME]={"color_hue","color_saturation"}}
local function w(a)
return type(a)==j and(a.network_type==cm.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)==ae)
end
local function as(l,a,aP)
if type(l)~=j or type(a)~=j or type(l.try_delete_device)~=h then
return
end
if a.thread~=nil and type(a.thread.call_with_delay)==h then
a.thread:call_with_delay(1,function()
if type(aP)==h and aP()then return end
l:try_delete_device(a.id)
end,string.format("delete unexpected child %s",tostring(a.id)))
return
end
if type(aP)==h and aP()then return end
l:try_delete_device(a.id)
end
local y
local function aW(a,e,by,p)
local b=i(a)if b==nil or not y(b,a,by)then
return false
end
local m=false
if b.datapoints then
m=b:send_named_mapping(a,by,p,{component_id=e.component})or m
end
if b.zcl_clusters then
m=D.send_named_command(a,b.zcl_clusters,by,p,{component_id=e.component,zcl_clusters=b.zcl_clusters,transition_time=by=="brightness"and e.args and e.args.rate or nil})or m
end
if not m and b.protocol_writers and b.protocol_writers[by]then
m=b.protocol_writers[by](a,p,e)==true
end
return m
end
local function R(a)
return bp.find(a:get_manufacturer(),a:get_model(),a)
end
local function ar(l,a)
if not w(a)or type(l)~=j or
type(l.get_device_info)~=h then
return nil
end
local bj=l:get_device_info(a.parent_device_id)if bj==nil then
return nil
end
return R(bj),bj
end
local function an(l,a)
local d,bj=ar(l,a)local bE=d~=nil and d.allow_child_devices==true
if bE and type(d.is_expected_child)==h then
bE=d.is_expected_child(bj,a,d)==true
end
if not bE then return false end
aT[a]=d
if type(d.child_runtime_start)==h then
d.child_runtime_start(a,d,bj)end
return true
end
y=function(b,a,by)
if not w(a)then return true end
return type(b)==j and
type(b.child_command_allowed)==h and
b.child_command_allowed(a,by,b)==true
end
local function aD(l,a,d)
if type(d)~=j or type(d.create_child_devices)~=h then
return
end
local co=function()
d.create_child_devices(l,a,d)
end
if a.thread~=nil and type(a.thread.call_with_delay)==h then
a.thread:call_with_delay(1,co,"create dynamic endpoint children")return
end
co()
end
local function bb(a)
local b=i(a)return b~=nil and b.zcl_clusters~=nil and D.has_cluster(b.zcl_clusters,D.CLUSTER_ON_OFF)
end
local function aL(a,f)
if type(a)~=j or type(a.get_endpoint_for_component_id)~=h then
return 1
end
local aw=a:get_endpoint_for_component_id(f or q)if type(aw)==j then
aw=aw[1]end
if type(aw)~=ad then
return 1
end
return aw
end
local function aH(a)
local b=i(a)return b~=nil and b.zcl_clusters~=nil and D.has_cluster(b.zcl_clusters,aJ)
end
local function aa(a,f,p)
local o=f or q
if type(a)~=j or not a:supports_capability_by_id(capabilities.alarm.ID,o)then
return
end
a:emit_component_event({id=o},capabilities.alarm.alarm[p]())
end
local function S(a,e,cB)
local b,p=i(a),cB~="off"if b~=nil and b.alarm_command_modes==true then
p=cB
end
return aW(a,e,"alarm",p)
end
local function B(a,f,ch,bk,ci,cu)
if not aH(a)then
return false
end
local O=ai.IASWD.types.SirenConfiguration(0)O:set_warning_mode(ch)O:set_strobe(bk and 1 or 0)O:set_siren_level(ci)local aw,e=aL(a,f),ai.IASWD.server.commands.StartWarning(a,O,bK.Uint16(cu or 0),bK.Uint8(0),ai.IASWD.types.IaswdLevel(bk and G or Y))a:send(e:to_endpoint(aw))return true
end
local n=aq.create{get_preset=i,send=aW,resolve_definition=R}
local function av(l,a,b)
if b==nil then
return
end
if type(b.configure)==h then
b.configure(l,a)end
b:start_configuration(a,l)if b.zcl_clusters and b.zcl_configure~=false then
D.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)==j then
for _,cy in ipairs(b.zcl_initial_writes)do
D.send_named_command(a,b.zcl_clusters,cy.name,cy.value)end
end
end
local function bq(a,b)
if b and b.zcl_clusters then
D.start_runtime(a,b.zcl_clusters)D.emit_power_polling_state(a,b.zcl_clusters)if D.emit_ir_state~=nil then
D.emit_ir_state(a,b)end
if a.thread~=nil and type(a.thread.call_with_delay)==h then
a.thread:call_with_delay(2,function()
D.emit_power_polling_state(a,b.zcl_clusters)if D.emit_ir_state~=nil then
D.emit_ir_state(a,b)end
end,"zcl initial power polling state")
end
else
al(a,b)end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)==h then
b.runtime_start(a,b)end
end
local function aj(a,d,bA)
n.refresh_definitions(a)if bA then
n.diagnose_bindings(a)end
bo(a,d)n.emit_numeric_metadata(a,d)n.emit_enum_metadata(a,d)
end
local function aV(a,f,aK,bR)
if type(aK)~=j or aK[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~=h then
return
end
local b=i(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bR or 2,function()
for _,ce in ipairs(aK)do
D.read_named_attribute(a,b.zcl_clusters,ce,{component_id=f})end
end,string.format("zcl delayed read %s",tostring(f or q)))
end
local function bd(a,f,p)
local o=f or q
if type(a)~=j or not a:supports_capability_by_id(capabilities.switch.ID,o)then
return
end
local cC=p and capabilities.switch.switch.on()or capabilities.switch.switch.off()a:emit_component_event({id=o},cC)
end
local function Z(a,bR,cD)
if type(a)~=j or a.thread==nil or type(a.thread.call_with_delay)~=h then
return
end
a.thread:call_with_delay(bR,function()
local b=i(a)if b~=nil and b.datapoints~=nil then
b:send_state_request(a)end
end,cD or"ef00 delayed state request")
end
local function z(a,e,p)
local f,b=e and e.component or q,i(a)
if b==nil or b.datapoints==nil then
return
end
local bY=b and b.named_mappings_by_name
if bY==nil and b and b.datapoints then
bY=bg.build_named_map(b.datapoints,"name")end
local cj=bY and bY.switch
if cj==nil or cj.suppress_optimistic_state~=true then
bd(a,f,p)end
if b.post_switch_state_query~=false then
Z(a,1,"ef00 switch state read 1s")Z(a,3,"ef00 switch state read 3s")end
end
local function ah(p)
local u=tonumber(p)if u==nil then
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
local function bm(a,f)
if type(a)~=j or type(a.get_latest_state)~=h then
return 0
end
local aN=a:get_latest_state(f or q,capabilities.switchLevel.ID,"level")return ah(aN)or 0
end
local function aC(a,f)
local o=f or q
if type(a)~=j then
return 0
end
local b=i(a)local aS=N.by_emit_name[
b and b.minimum_brightness_capability or"ef00Ts0601MinimumBrightness"]if type(aS)~=j or not a:supports_capability_by_id(aS.capability_id,o)then
return 0
end
local bB=a:get_latest_state(o,aS.capability_id,aS.attribute_name)local bf=tonumber(bB)if bf==nil or bf<=0 then
return 0
end
return ah(math.ceil(bf*100/aS.default_range.maximum))or 0
end
local function aX(a,f,aN)
local o=f or q
if type(a)~=j or not a:supports_capability_by_id(capabilities.switchLevel.ID,o)then
return
end
a:emit_component_event({id=o},capabilities.switchLevel.level(aN))
end
local function ao(a,e)
local f,L=e and e.component or q,e and e.args and e.args.stepSize or nil

L=tonumber(L)if L==nil then
return
end
L=math.floor(L+0.5)if L<-100 then
L=-100
elseif L>100 then
L=100
end
local I=ah(bm(a,f)+L)if I==nil then
return
end
local bt=aC(a,f)if I<bt then
I=bt
end
if I>0 then
aW(a,e,"switch",true)end
local m=aW(a,e,"brightness",I)if I==0 then
m=aW(a,e,"switch",false)or m
end
if m then
aX(a,f,I)if I==0 then
z(a,e,false)else
z(a,e,true)end
end
end
local function aM()
local k={}for _,cp in ipairs(bv)do
local bI,cmd_name,cd,az,bX=cp[1],cp[2],cp[3],cp[4],cp[5]if k[bI]==nil then
k[bI]={}end
k[bI][cmd_name]=function(_,a,e)
local p=az
if type(az)==h then
p=az(e)elseif type(az)==ae and e.args and e.args[az]~=nil then
p=e.args[az]end
local b=i(a)if not y(b,a,cd)then
return
end
if bX and(b==nil or b.auto_on_before_light_command~=false)then
aW(a,e,"switch",true)end
local m=aW(a,e,cd,p)if m then
local bV=aR[bI ..":"..cmd_name]if bV~=nil then
aV(a,e.component,bV,2)end
end
end
end
n.register_handlers(k)local ac={}
local function ak(d)
for _,bi in ipairs(d.capability_commands or{})do
local x,command_name=bi.capability_id,bi.command_name

local aU=x ..":"..command_name
if not ac[aU]then
ac[aU]=true
k[x]=k[x]or{}local cb=k[x][command_name]
k[x][command_name]=function(l,a,e)
local b=i(a)for _,af in ipairs(b and b.capability_commands or{})do
if af.capability_id==x and af.command_name==command_name then
local p=af.value
if af.argument_name~=nil then
p=e.args and e.args[af.argument_name]or nil
end
return aW(a,e,af.mapping_name,p)end
end
if cb~=nil then return cb(l,a,e)end
end
end
end
for _,bT in ipairs(d.device_variants or{})do ak(bT.definition)end
end
for _,bn in pairs(bp.all())do
for _,d in pairs(bn)do ak(d)end
end
k[capabilities.switch.ID]=k[capabilities.switch.ID]or{}
k[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(l,a,e)
if not y(i(a),a,"switch")then return end
aA.route{driver=l,device=a,command=e,value=true,uses_zcl_on_off=bb,send_named=aW,
begin_power_poll_burst=function(bu)
local b=i(bu)if b~=nil and b.zcl_clusters~=nil and D.begin_power_poll_burst~=nil then
D.begin_power_poll_burst(bu,b.zcl_clusters)end
end,
after_ef00_switch_command=z,default_handler=bC}
end
k[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(l,a,e)
if not y(i(a),a,"switch")then return end
aA.route{driver=l,device=a,command=e,value=false,uses_zcl_on_off=bb,send_named=aW,after_ef00_switch_command=z,default_handler=bz}
end
k[aE]={
[am]=function(_,a,e)
ao(a,e)
end
}k[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,e)
local m=B(a,e.component,ay,false,Y,0)if not m then
m=S(a,e,"off")end
if m then
aa(a,e.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,e)
local m=B(a,e.component,ab,false,G,E)if not m then
m=S(a,e,"siren")end
if m then
aa(a,e.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,e)
local m=B(a,e.component,ay,true,Y,E)if not m then
m=S(a,e,"strobe")end
if m then
aa(a,e.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,e)
local m=B(a,e.component,ab,true,G,E)if not m then
m=S(a,e,"both")end
if m then
aa(a,e.component,"both")end
end
}k[capabilities.windowShadePreset.ID]={
[capabilities.windowShadePreset.commands.setPresetPosition.NAME]=function(_,a,e)
local aN=e.args and e.args.position or nil
if type(aN)~=ad then
return
end
a:set_field(at(e.component),aN,{persist=true})a:emit_component_event({id=e.component},capabilities.windowShadePreset.position(aN))
end,
[capabilities.windowShadePreset.commands.presetPosition.NAME]=function(_,a,e)
local aN=J(a,e.component)aW(a,e,"cover_position",aN)
end
}k[capabilities.energyMeter.ID]=k[capabilities.energyMeter.ID]or{}k[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
ca.handle_reset
k[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(l,a)
local b=i(a)if b==nil then
return
end
if w(a)and type(b.child_refresh)==h then
b.child_refresh(a,b)return
end
if not w(a)and type(b.parent_refresh)==h then
b.parent_refresh(a,b)return
end
if type(b.parent_refresh)==h then
b.parent_refresh(a,b,l)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)==h then
b.zcl_refresh_before_read_all(a,b)end
D.read_all_attributes(a,b.zcl_clusters)end
end
}if g~=nil then
k[g.capability_id]=k[g.capability_id]or{}
k[g.capability_id][g.command_name]=function(_,a,e)
local b=i(a)if b==nil then
return
end
local p=e.args and e.args[g.argument_name]or nil
if b.zcl_clusters~=nil then
D.set_power_poll_interval(a,b.zcl_clusters,p)return
end
if not H(a,b)then
return
end
local cc=A(p)if cc==nil then
return
end
a:set_field(P,cc,{persist=true})al(a,b)
end
end
if t~=nil then
k[t.capability_id]=k[t.capability_id]or{}
k[t.capability_id][t.command_name]=function(_,a,e)
local b=i(a)if b==nil or b.ir_controller~=true then
return
end
local p=e.args and e.args[t.argument_name]or nil
if p=="start"then
D.start_ir_learning(a,b)elseif p=="stop"then
D.stop_ir_learning(a,b)end
end
end
if s~=nil then
k[s.capability_id]=k[s.capability_id]or{}
k[s.capability_id][s.command_name]=function(_,a,e)
local b=i(a)if b==nil or b.ir_controller~=true then
return
end
local bw=e.args or{}local p=bw[s.argument_name]if type(p)~=ae and type(bw.value)==ae then
p=bw.value
end
if type(p)~=ae or p==""then
return
end
D.send_ir_code(a,b,p)
end
end
return k
end
local bM={supported_capabilities={},additional_zcl_profiles=C,zigbee_handlers={cluster=bc(),global=D.build_zigbee_global_handlers(i),attr=D.build_zigbee_attr_handlers(i),zdo={[aI]=be}},lifecycle_handlers={
init=function(l,a)
if w(a)then
if an(l,a)then return end
as(l,a,function()
return an(l,a)
end)
return
end
local d=R(a)local aB=d and d.valid_parent_profiles
if d and d.profile and a.profile.id~=d.profile and
not(type(d.parent_profile_matches)==h and d.parent_profile_matches(a))and
(type(aB)~=j or aB[a.profile.id]~=true)then
a:try_update_metadata{profile=d.profile}end
X.apply(a,d)aj(a,d,true)n.emit_driver_message(a,"Custom motion controls initialized.")local b=i(a)bq(a,b)aF.start_daily(a)Q(a)n.maybe_request_initial_custom_state(a,b)aD(l,a,d)
end,
doConfigure=function(l,a)
if w(a)then
return
end
av(l,a,i(a))
end,
driverSwitched=function(l,a)
if w(a)then
return
end
local b=i(a)if b==nil then
return
end
av(l,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(l,a,_,bw)
if w(a)then
return
end
if not bw.old_st_store then
return
end
local d,ba=R(a),a.profile.id~=bw.old_st_store.profile.id
if ba then
X.apply(a,d)av(l,a,i(a))end
local b=i(a)if d~=nil and type(d.preferences_changed)==h then
d.preferences_changed(a,bw.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bw.old_st_store.preferences)if b.zcl_clusters then
D.emit_power_polling_state(a,b.zcl_clusters)else
W(a,b)end
end
aF.start_daily(a)Q(a)aj(a,d,ba)
end
},capability_handlers=aM(),health_check=false}local bZ=require"st.zigbee"local l=bZ("tuya-universal",bM)local bL=l.zigbee_message_dispatcher
local ct=bL.dispatch
function bL:dispatch(l,a,br,...)
bF.filter(br)if D.retry_reporting_on_rx then D.retry_reporting_on_rx(a,br)end
local b=i(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,br)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,q)then
local ck={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(br.lqi.value,ck))if br.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=br.rssi.value,unit="dBm"},ck))end
end
return ct(self,l,a,br,...)
end
l:run()
