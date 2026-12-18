local r,X,ak,g,j,bk,E,aX,R,capabilities,bQ,bP,an,bK,ac,au,aI,ch,aD,bF,bC="main","string","number","function","table",require"protocol.tuya",require"protocol.zcl",require"core.registry",require"runtime.capability_metadata",require"st.capabilities",require"st.device",require"st.zigbee.data_types",require"st.zigbee.generated.zcl_clusters",require"runtime.standard_invalid",require"app.component_mapping",require"app.custom_capability_runtime",require"runtime.battery_refresh",require"runtime.energy_reset",require"app.switch_command_router",require"st.zigbee.defaults.switch_defaults.on",require"st.zigbee.defaults.switch_defaults.off"local h,u,t,aa,at,T,ax,s,G,Y,Z,aM,aB,ai,ad,I,F,aH,ar,aL,af=R.by_emit_name.power_poll_interval,R.by_emit_name.learn_ir_code,R.by_emit_name.ir_code_to_send,"_presetLevel",50,"_tuya_power_poll_interval_seconds",300,5,3600,5,"s",1282,0,3,0,3,300,"statelessSwitchLevelStep","stepLevel",19,setmetatable({},{__mode="k"})















local function aR()
local bM,D=aX.all(),{}
local function co(d)
for _,cu in ipairs(d.additional_zcl_profiles or{})do
D[cu]=true
end
if d.zcl_clusters then
E.register_attributes_from_mappings(d.zcl_clusters)E.register_cluster_commands_from_mappings(d.zcl_clusters)E.prepare_mappings(d.zcl_clusters)end
for _,bZ in ipairs(d.device_variants or{})do co(bZ.definition)end
end
for _,bH in pairs(bM)do
for _,d in pairs(bH)do
co(d)end
end
return D
end
local D=aR()
local function i(a)
local bl=af[a]if bl and bl._definition==nil then return bl end
if a.parent_assigned_child_key~=nil or
(a.network_type~=nil and a.network_type==bQ.NETWORK_TYPE_CHILD)then return nil end
local bA,cE=a:get_manufacturer(),a:get_model()if not bA or not cE then
return nil
end
local d=aX.find(bA,cE,a)if not d then
return nil
end
if bl and bl._definition==d then return bl end
local b=bk.build_base_preset(d)for bT,p in pairs(d)do
if bT~="fingerprints"and b[bT]==nil then
b[bT]=p
end
end
if b.zcl_clusters then
E.prepare_mappings(b.zcl_clusters)end
b._definition=d
af[a]=b
return b
end
local function bi(_,a)
local b=i(a)if b==nil then
return false
end
return b:apply_announce(a)
end
aI.set_requester(function(a)
local cm=i(a).zcl_clusters
if E.find_mapping(cm,1,32)==nil then
local bU=E.find_mapping(cm,1,33)if bU~=nil then
return E.read_mapping(a,bU,{endpoint=a:get_endpoint(1)})end
end
return E.read_attribute(a,1,32,a:get_endpoint(1))
end,function(a)
local b=i(a)return b~=nil and b.zcl_clusters~=nil and
E.has_cluster(b.zcl_clusters,E.CLUSTER_POWER_CONFIGURATION)
end)
local aJ=require"runtime.capability_support".is_callable
local function aA(a,x)
if type(a)~=j or type(x)~=X then
return false
end
local bO=a.profile and a.profile.components or nil
local cH=type(bO)==j and bO.main or nil
local bd=type(cH)==j and cH.capabilities or nil
if type(bd)~=j then
return false
end
for _,w in ipairs(bd)do
if type(w)==j and w.id==x then
return true
end
end
return false
end
local function A(p)
local v=tonumber(p)if v==nil then
return nil
end
v=math.floor(v+0.5)if v<s then
v=s
elseif v>G then
v=G
end
local cc=v%Y
if cc~=0 then
v=v-cc
if v<s then
v=s
end
end
return v
end
local function J(a,b)
return type(b)==j
and b.zcl_clusters==nil
and type(b.datapoints)==j
and h~=nil
and aA(a,h.capability_id)
end
local function O(a,b)
local cD,bY=A(a:get_field(T)),A(b and b.default_power_poll_interval_seconds)return cD or bY or ax
end
local function ab(a,b)
if not J(a,b)then
return false
end
local w=capabilities[h.capability_id]local bc=w and w[h.attribute_name]or nil
if not aJ(bc)and w and type(w.attributes)==j then
bc=w.attributes[h.attribute_name]end
if not aJ(bc)then
return false
end
local al=w and w[h.range_attribute_name]or nil
if not aJ(al)and w and type(w.attributes)==j then
al=w.attributes[h.range_attribute_name]end
if aJ(al)then
a:emit_event(al{value={minimum=s,maximum=G,step=Y},unit=Z})end
a:emit_event(bc{value=O(a,b),unit=Z})return true
end
local function aq(a,b)
if not J(a,b)then
return false
end
b:start_query_timer(a,O(a,b))ab(a,b)return true
end
local function aw(f)
return string.format("%s:%s",aa,tostring(f or r))
end
local function N(a,f)
f=f or r
local cy=a:get_latest_state(f,capabilities.windowShadePreset.ID,"position")if type(cy)==ak then
return cy
end
local bW=a:get_field(aw(f))if type(bW)~=ak then
bW=a:get_field(aa)end
if type(bW)==ak then
return bW
end
local bV=a.preferences and a.preferences.presetPosition or nil
if type(bV)==ak then
return bV
end
return at
end
local function U(a)
for _,f in ipairs(ac.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.windowShadePreset.ID,f)then
a:emit_component_event({id=f},capabilities.windowShadePreset.position(N(a,f)))end
end
end
local function bs(a,d)
if type(d)~=j or type(d.button_actions)~=j then
return
end
local bL=d.button_actions
for _,f in ipairs(ac.sorted_profile_component_ids(a))do
if a:supports_capability_by_id(capabilities.button.ID,f)then
a:emit_component_event({id=f},capabilities.button.supportedButtonValues(bL))a:emit_component_event({id=f},capabilities.button.numberOfButtons{value=1})end
end
end
local function Q(_,a,ca)
local b=i(a)if b then
b:apply_message(a,ca)end
end
local function bg()
local l,bv={[bk.EF00_CLUSTER]={[bk.GET_DATA]=Q,[bk.SET_DATA_RESPONSE]=Q,[bk.REPORT_STATUS]=Q,[bk.ACTIVE_STATUS_REPORT]=Q,[bk.SET_TIME]=Q,[bk.CONNECTION_STATUS]=Q,[bk.MCU_VERSION_RESPONSE]=Q}},E.build_zigbee_cluster_handlers(i)for bp,bI in pairs(bv)do
l[bp]=l[bp]or{}for ct,cF in pairs(bI)do
l[bp][ct]=cF
end
end
return l
end
local by={{capabilities.switch.ID,"on","switch",true},{capabilities.switch.ID,"off","switch",false},{capabilities.audioVolume.ID,"setVolume","volume","volume"},{capabilities.doorControl.ID,"open","door_control",true},{capabilities.doorControl.ID,"close","door_control",false},{capabilities.valve.ID,"open","valve","open"},{capabilities.valve.ID,"close","valve","closed"},{capabilities.switchLevel.ID,"setLevel","brightness","level"},{capabilities.windowShade.ID,"open","cover_state","open"},{capabilities.windowShade.ID,"close","cover_state","close"},{capabilities.windowShade.ID,"pause","cover_state","stop"},{capabilities.windowShadeLevel.ID,"setShadeLevel","cover_position","shadeLevel"},{capabilities.windowShadeTiltLevel.ID,"setShadeTiltLevel","cover_tilt","level"},{capabilities.thermostatHeatingSetpoint.ID,"setHeatingSetpoint","current_heating_setpoint","setpoint"},{capabilities.thermostatCoolingSetpoint.ID,"setCoolingSetpoint","current_cooling_setpoint","setpoint"},{capabilities.thermostatMode.ID,"setThermostatMode","system_mode","mode"},{capabilities.thermostatMode.ID,"auto","system_mode","auto"},{capabilities.thermostatMode.ID,"cool","system_mode","cool"},{capabilities.thermostatMode.ID,"emergencyHeat","system_mode","emergency heat"},{capabilities.thermostatMode.ID,"heat","system_mode","heat"},{capabilities.thermostatMode.ID,"off","system_mode","off"},{capabilities.fanMode.ID,"setFanMode","fan_mode","fanMode"},{capabilities.colorTemperature.ID,"setColorTemperature","color_temperature","temperature",true},{capabilities.colorControl.ID,"setHue","color_hue","hue",true},{capabilities.colorControl.ID,"setSaturation","color_saturation","saturation",true},
{capabilities.colorControl.ID,"setColor","color",function(e)
return e.args and e.args.color or nil
end,true}
}local aU={[capabilities.audioVolume.ID ..":"..capabilities.audioVolume.commands.setVolume.NAME]={"volume"},[capabilities.colorTemperature.ID ..":"..capabilities.colorTemperature.commands.setColorTemperature.NAME]={"color_temperature"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setHue.NAME]={"color_hue"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setSaturation.NAME]={"color_saturation"},[capabilities.colorControl.ID ..":"..capabilities.colorControl.commands.setColor.NAME]={"color_hue","color_saturation"}}
local function o(a)
return type(a)==j and(a.network_type==bQ.NETWORK_TYPE_CHILD or
type(a.parent_assigned_child_key)==X)
end
local function av(k,a,aS)
if type(k)~=j or type(a)~=j or type(k.try_delete_device)~=g then
return
end
if a.thread~=nil and type(a.thread.call_with_delay)==g then
a.thread:call_with_delay(1,function()
if type(aS)==g and aS()then return end
k:try_delete_device(a.id)
end,string.format("delete unexpected child %s",tostring(a.id)))
return
end
if type(aS)==g and aS()then return end
k:try_delete_device(a.id)
end
local y
local function aZ(a,e,bB,p)
local b=i(a)if b==nil or not y(b,a,bB)then
return false
end
local m=false
if b.datapoints then
m=b:send_named_mapping(a,bB,p,{component_id=e.component})or m
end
if b.zcl_clusters then
m=E.send_named_command(a,b.zcl_clusters,bB,p,{component_id=e.component,zcl_clusters=b.zcl_clusters,transition_time=bB=="brightness"and e.args and e.args.rate or nil})or m
end
if not m and b.protocol_writers and b.protocol_writers[bB]then
m=b.protocol_writers[bB](a,p,e)==true
end
return m
end
local function V(a)
return aX.find(a:get_manufacturer(),a:get_model(),a)
end
local function M(k,a)
if not o(a)or type(k)~=j or
type(k.get_device_info)~=g then
return nil
end
local ae=k:get_device_info(a.parent_device_id)if ae==nil or o(ae)or type(ae.get_manufacturer)~=g or
type(ae.get_model)~=g then return nil end
return V(ae),ae
end
local function C(k,a)
local d,ae=M(k,a)local bJ=d~=nil and d.allow_child_devices==true
if bJ and type(d.is_expected_child)==g then
bJ=d.is_expected_child(ae,a,d)==true
end
if not bJ then return false end
af[a]=d
if type(d.child_runtime_start)==g then
d.child_runtime_start(a,d,ae)end
return true
end
local function bn(k,a)
local d=M(k,a)if d and d.manual_child_prefix then return true end
local bT=a.parent_assigned_child_key
if type(bT)~=X then return false end
for _,bH in pairs(aX.all())do
for _,cv in pairs(bH)do
local cn=cv.manual_child_prefix
if cn and bT:sub(1,#cn)==cn then
return true
end
end
end
return false
end
local function bb(k,ae,d)
if not(d and d.manual_child_keys)or
type(ae.get_child_by_parent_assigned_key)~=g then return end
for _,bT in ipairs(d.manual_child_keys)do
local ce=ae:get_child_by_parent_assigned_key(bT)if ce and ce.parent_device_id==ae.id and ce.parent_assigned_child_key==bT then
C(k,ce)end
end
end
y=function(b,a,bB)
if not o(a)then return true end
return type(b)==j and
type(b.child_command_allowed)==g and
b.child_command_allowed(a,bB,b)==true
end
local function aG(k,a,d)
if type(d)~=j or type(d.create_child_devices)~=g then
return
end
local cw=function()
d.create_child_devices(k,a,d)
end
if a.thread~=nil and type(a.thread.call_with_delay)==g then
a.thread:call_with_delay(1,cw,"create dynamic endpoint children")return
end
cw()
end
local function bf(a)
local b=i(a)return b~=nil and b.zcl_clusters~=nil and E.has_cluster(b.zcl_clusters,E.CLUSTER_ON_OFF)
end
local function aO(a,f)
if type(a)~=j or type(a.get_endpoint_for_component_id)~=g then
return 1
end
local az=a:get_endpoint_for_component_id(f or r)if type(az)==j then
az=az[1]end
if type(az)~=ak then
return 1
end
return az
end
local function aK(a)
local b=i(a)return b~=nil and b.zcl_clusters~=nil and E.has_cluster(b.zcl_clusters,aM)
end
local function ah(a,f,p)
local q=f or r
if type(a)~=j or not a:supports_capability_by_id(capabilities.alarm.ID,q)then
return
end
a:emit_component_event({id=q},capabilities.alarm.alarm[p]())
end
local function W(a,e,cI)
local b,p=i(a),cI~="off"if b~=nil and b.alarm_command_modes==true then
p=cI
end
return aZ(a,e,"alarm",p)
end
local function B(a,f,cp,bo,cq,cC)
if not aK(a)then
return false
end
local S=an.IASWD.types.SirenConfiguration(0)S:set_warning_mode(cp)S:set_strobe(bo and 1 or 0)S:set_siren_level(cq)local az,e=aO(a,f),an.IASWD.server.commands.StartWarning(a,S,bP.Uint16(cC or 0),bP.Uint8(0),an.IASWD.types.IaswdLevel(bo and I or ad))a:send(e:to_endpoint(az))return true
end
local n=au.create{get_preset=i,send=aZ,resolve_definition=V}
local function ay(k,a,b)
if b==nil then
return
end
if type(b.configure)==g then
b.configure(k,a)end
b:start_configuration(a,k)if b.zcl_clusters and b.zcl_configure~=false then
E.start_configuration(a,b.zcl_clusters)end
if type(b.zcl_initial_writes)==j then
for _,cG in ipairs(b.zcl_initial_writes)do
E.send_named_command(a,b.zcl_clusters,cG.name,cG.value)end
end
end
local function bt(a,b)
if b and b.zcl_clusters then
E.start_runtime(a,b.zcl_clusters)E.emit_power_polling_state(a,b.zcl_clusters)if E.emit_ir_state~=nil then
E.emit_ir_state(a,b)end
if a.thread~=nil and type(a.thread.call_with_delay)==g then
a.thread:call_with_delay(2,function()
E.emit_power_polling_state(a,b.zcl_clusters)if E.emit_ir_state~=nil then
E.emit_ir_state(a,b)end
end,"zcl initial power polling state")
end
else
aq(a,b)end
if b~=nil and b.configure_options~=nil and
b.configure_options.query_interval_seconds~=nil then
b:start_query_timer(a)end
if b~=nil and type(b.runtime_start)==g then
b.runtime_start(a,b)end
end
local function ao(a,d,bD)
n.refresh_definitions(a)if bD then
n.diagnose_bindings(a)end
bs(a,d)n.emit_numeric_metadata(a,d)n.emit_enum_metadata(a,d)
end
local function aY(a,f,aN,bX)
if type(aN)~=j or aN[1]==nil or a.thread==nil or type(a.thread.call_with_delay)~=g then
return
end
local b=i(a)if b==nil or b.zcl_clusters==nil then
return
end
a.thread:call_with_delay(bX or 2,function()
for _,cl in ipairs(aN)do
E.read_named_attribute(a,b.zcl_clusters,cl,{component_id=f})end
end,string.format("zcl delayed read %s",tostring(f or r)))
end
local function bh(a,f,p)
local q=f or r
if type(a)~=j or not a:supports_capability_by_id(capabilities.switch.ID,q)then
return
end
local cJ=p and capabilities.switch.switch.on()or capabilities.switch.switch.off()a:emit_component_event({id=q},cJ)
end
local function ag(a,bX,cK)
if type(a)~=j or a.thread==nil or type(a.thread.call_with_delay)~=g then
return
end
a.thread:call_with_delay(bX,function()
local b=i(a)if b~=nil and b.datapoints~=nil then
b:send_state_request(a)end
end,cK or"ef00 delayed state request")
end
local function z(a,e,p)
local f,b=e and e.component or r,i(a)
if b==nil or b.datapoints==nil then
return
end
local cf=b and b.named_mappings_by_name
if cf==nil and b and b.datapoints then
cf=bk.build_named_map(b.datapoints,"name")end
local cr=cf and cf.switch
if cr==nil or cr.suppress_optimistic_state~=true then
bh(a,f,p)end
if b.post_switch_state_query~=false then
ag(a,1,"ef00 switch state read 1s")ag(a,3,"ef00 switch state read 3s")end
end
local function am(p)
local v=tonumber(p)if v==nil then
return nil
end
v=math.floor(v+0.5)if v<0 then
return 0
end
if v>100 then
return 100
end
return v
end
local function bq(a,f)
if type(a)~=j or type(a.get_latest_state)~=g then
return 0
end
local aQ=a:get_latest_state(f or r,capabilities.switchLevel.ID,"level")return am(aQ)or 0
end
local function aF(a,f)
local q=f or r
if type(a)~=j then
return 0
end
local b=i(a)local aV=R.by_emit_name[
b and b.minimum_brightness_capability or"ef00Ts0601MinimumBrightness"]if type(aV)~=j or not a:supports_capability_by_id(aV.capability_id,q)then
return 0
end
local bE=a:get_latest_state(q,aV.capability_id,aV.attribute_name)local bj=tonumber(bE)if bj==nil or bj<=0 then
return 0
end
return am(math.ceil(bj*100/aV.default_range.maximum))or 0
end
local function ba(a,f,aQ)
local q=f or r
if type(a)~=j or not a:supports_capability_by_id(capabilities.switchLevel.ID,q)then
return
end
a:emit_component_event({id=q},capabilities.switchLevel.level(aQ))
end
local function as(a,e)
local f,P=e and e.component or r,e and e.args and e.args.stepSize or nil

P=tonumber(P)if P==nil then
return
end
P=math.floor(P+0.5)if P<-100 then
P=-100
elseif P>100 then
P=100
end
local K=am(bq(a,f)+P)if K==nil then
return
end
local bw=aF(a,f)if K<bw then
K=bw
end
if K>0 then
aZ(a,e,"switch",true)end
local m=aZ(a,e,"brightness",K)if K==0 then
m=aZ(a,e,"switch",false)or m
end
if m then
ba(a,f,K)if K==0 then
z(a,e,false)else
z(a,e,true)end
end
end
local function aP()
local l={}for _,cx in ipairs(by)do
local bN,cmd_name,ck,aC,cd=cx[1],cx[2],cx[3],cx[4],cx[5]if l[bN]==nil then
l[bN]={}end
l[bN][cmd_name]=function(_,a,e)
local p=aC
if type(aC)==g then
p=aC(e)elseif type(aC)==X and e.args and e.args[aC]~=nil then
p=e.args[aC]end
local b=i(a)if not y(b,a,ck)then
return
end
if cd and(b==nil or b.auto_on_before_light_command~=false)then
aZ(a,e,"switch",true)end
local m=aZ(a,e,ck,p)if m then
local cb=aU[bN ..":"..cmd_name]if cb~=nil then
aY(a,e.component,cb,2)end
end
end
end
n.register_handlers(l)local aj={}
local function ap(d)
for _,bm in ipairs(d.capability_commands or{})do
local x,command_name=bm.capability_id,bm.command_name

local aW=x ..":"..command_name
if not aj[aW]then
aj[aW]=true
l[x]=l[x]or{}local ci=l[x][command_name]
l[x][command_name]=function(k,a,e)
local b=i(a)for _,L in ipairs(b and b.capability_commands or{})do
if L.capability_id==x and L.command_name==command_name then
local p=L.value
if L.argument_name~=nil then
p=e.args and e.args[L.argument_name]or nil
end
if L.manual_child==true then
local cz=b.protocol_writers and b.protocol_writers[L.mapping_name]if o(a)or type(cz)~=g then return false end
return cz(a,p,e,k)end
return aZ(a,e,L.mapping_name,p)end
end
if ci~=nil then return ci(k,a,e)end
end
end
end
for _,bZ in ipairs(d.device_variants or{})do ap(bZ.definition)end
end
for _,br in pairs(aX.all())do
for _,d in pairs(br)do ap(d)end
end
l[capabilities.switch.ID]=l[capabilities.switch.ID]or{}
l[capabilities.switch.ID][capabilities.switch.commands.on.NAME]=function(k,a,e)
local H=o(a)and af[a]if H and type(H.child_switch_command)==g then
return H.child_switch_command(a,e,true)end
if not y(i(a),a,"switch")then return end
aD.route{driver=k,device=a,command=e,value=true,uses_zcl_on_off=bf,send_named=aZ,
begin_power_poll_burst=function(bx)
local b=i(bx)if b~=nil and b.zcl_clusters~=nil and E.begin_power_poll_burst~=nil then
E.begin_power_poll_burst(bx,b.zcl_clusters)end
end,
after_ef00_switch_command=z,default_handler=bF}
end
l[capabilities.switch.ID][capabilities.switch.commands.off.NAME]=function(k,a,e)
local H=o(a)and af[a]if H and type(H.child_switch_command)==g then
return H.child_switch_command(a,e,false)end
if not y(i(a),a,"switch")then return end
aD.route{driver=k,device=a,command=e,value=false,uses_zcl_on_off=bf,send_named=aZ,after_ef00_switch_command=z,default_handler=bC}
end
l[aH]={
[ar]=function(_,a,e)
as(a,e)
end
}l[capabilities.alarm.ID]={
[capabilities.alarm.commands.off.NAME]=function(_,a,e)
local m=B(a,e.component,aB,false,ad,0)if not m then
m=W(a,e,"off")end
if m then
ah(a,e.component,"off")end
end,
[capabilities.alarm.commands.siren.NAME]=function(_,a,e)
local m=B(a,e.component,ai,false,I,F)if not m then
m=W(a,e,"siren")end
if m then
ah(a,e.component,"siren")end
end,
[capabilities.alarm.commands.strobe.NAME]=function(_,a,e)
local m=B(a,e.component,aB,true,ad,F)if not m then
m=W(a,e,"strobe")end
if m then
ah(a,e.component,"strobe")end
end,
[capabilities.alarm.commands.both.NAME]=function(_,a,e)
local m=B(a,e.component,ai,true,I,F)if not m then
m=W(a,e,"both")end
if m then
ah(a,e.component,"both")end
end
}l[capabilities.windowShadePreset.ID]={
[capabilities.windowShadePreset.commands.setPresetPosition.NAME]=function(_,a,e)
local aQ=e.args and e.args.position or nil
if type(aQ)~=ak then
return
end
a:set_field(aw(e.component),aQ,{persist=true})a:emit_component_event({id=e.component},capabilities.windowShadePreset.position(aQ))
end,
[capabilities.windowShadePreset.commands.presetPosition.NAME]=function(_,a,e)
local aQ=N(a,e.component)aZ(a,e,"cover_position",aQ)
end
}l[capabilities.energyMeter.ID]=l[capabilities.energyMeter.ID]or{}l[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME]=
ch.handle_reset
l[capabilities.refresh.ID]={
[capabilities.refresh.commands.refresh.NAME]=function(k,a)
local b=i(a)if b==nil then
return
end
if o(a)and type(b.child_refresh)==g then
b.child_refresh(a,b)return
end
if not o(a)and type(b.parent_refresh)==g then
b.parent_refresh(a,b)return
end
if type(b.parent_refresh)==g then
b.parent_refresh(a,b,k)return
end
if b.datapoints and b.refresh_state_query~=false then
b:send_state_request(a)end
if b.zcl_clusters then
if type(b.zcl_refresh_before_read_all)==g then
b.zcl_refresh_before_read_all(a,b)end
E.read_all_attributes(a,b.zcl_clusters)end
end
}if h~=nil then
l[h.capability_id]=l[h.capability_id]or{}
l[h.capability_id][h.command_name]=function(_,a,e)
local b=i(a)if b==nil then
return
end
local p=e.args and e.args[h.argument_name]or nil
if b.zcl_clusters~=nil then
E.set_power_poll_interval(a,b.zcl_clusters,p)return
end
if not J(a,b)then
return
end
local cj=A(p)if cj==nil then
return
end
a:set_field(T,cj,{persist=true})aq(a,b)
end
end
if u~=nil then
l[u.capability_id]=l[u.capability_id]or{}
l[u.capability_id][u.command_name]=function(_,a,e)
local b=i(a)if b==nil or b.ir_controller~=true then
return
end
local p=e.args and e.args[u.argument_name]or nil
if p=="start"then
E.start_ir_learning(a,b)elseif p=="stop"then
E.stop_ir_learning(a,b)end
end
end
if t~=nil then
l[t.capability_id]=l[t.capability_id]or{}
l[t.capability_id][t.command_name]=function(_,a,e)
local b=i(a)if b==nil or b.ir_controller~=true then
return
end
local bz=e.args or{}local p=bz[t.argument_name]if type(p)~=X and type(bz.value)==X then
p=bz.value
end
if type(p)~=X or p==""then
return
end
E.send_ir_code(a,b,p)
end
end
return l
end
local bS={supported_capabilities={},additional_zcl_profiles=D,zigbee_handlers={cluster=bg(),global=E.build_zigbee_global_handlers(i),attr=E.build_zigbee_attr_handlers(i),zdo={[aL]=bi}},lifecycle_handlers={
init=function(k,a)
if o(a)then
if C(k,a)then return end
if bn(k,a)then
af[a]=nil
if a.thread and type(a.thread.call_with_delay)==g then
a.thread:call_with_delay(1,function()
C(k,a)
end,"revalidate manual child")
end
return
end
av(k,a,function()
return C(k,a)
end)
return
end
local d=V(a)local aE=d and d.valid_parent_profiles
if d and d.profile and a.profile.id~=d.profile and
not(type(d.parent_profile_matches)==g and d.parent_profile_matches(a))and
(type(aE)~=j or aE[a.profile.id]~=true)then
a:try_update_metadata{profile=d.profile}end
ac.apply(a,d)ao(a,d,true)n.emit_driver_message(a,"Custom motion controls initialized.")local b=i(a)bt(a,b)aI.start_daily(a)U(a)n.maybe_request_initial_custom_state(a,b)bb(k,a,d)aG(k,a,d)
end,
doConfigure=function(k,a)
if o(a)then
return
end
ay(k,a,i(a))
end,
driverSwitched=function(k,a)
if o(a)then
return
end
local b=i(a)if b==nil then
return
end
ay(k,a,b)a:try_update_metadata{provisioning_state="PROVISIONED"}
end,
infoChanged=function(k,a,_,bz)
if o(a)then
return
end
if not bz.old_st_store then
return
end
local d,be=V(a),a.profile.id~=bz.old_st_store.profile.id
if be then
ac.apply(a,d)ay(k,a,i(a))end
local b=i(a)if d~=nil and type(d.preferences_changed)==g then
d.preferences_changed(a,bz.old_st_store.preferences)end
if b then
b:apply_preferences_changed(a,bz.old_st_store.preferences)if b.zcl_clusters then
E.emit_power_polling_state(a,b.zcl_clusters)else
ab(a,b)end
end
aI.start_daily(a)U(a)ao(a,d,be)
end
},capability_handlers=aP(),health_check=false}local cg=require"st.zigbee"local k=cg("tuya-universal",bS)local bR=k.zigbee_message_dispatcher
local cB=bR.dispatch
function bR:dispatch(k,a,bu,...)
bK.filter(bu)if E.retry_reporting_on_rx then E.retry_reporting_on_rx(a,bu)end
local b=i(a)if b and b.zigbee_message_handler then
b.zigbee_message_handler(a,bu)end
if a:supports_capability_by_id(capabilities.signalStrength.ID,r)then
local cs={visibility={displayed=false}}a:emit_event(capabilities.signalStrength.lqi(bu.lqi.value,cs))if bu.rssi.value<=0 then
a:emit_event(capabilities.signalStrength.rssi({value=bu.rssi.value,unit="dBm"},cs))end
end
return cB(self,k,a,bu,...)
end
k:run()
