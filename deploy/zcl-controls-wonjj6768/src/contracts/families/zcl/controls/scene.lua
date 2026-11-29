local k,f,R,w,ac,n=require"protocol.zcl",require"contracts.helpers.family",require"capabilities.events.all",require"st.capabilities",require"runtime.capability_support".is_callable,require"st.zigbee.device_management"
local u,c=f.definition_registry()local o,G,a,h,C=65283,16389,"__candeo_previous_rotation_event","__candeo_previous_direction",R.remote_action()


local function j(W)
if type(W)~="number"then
return W
end
local U=math.floor((((W-2.0)/1.0)*100)+0.5)if U<0 then
return 0
end
if U>100 then
return 100
end
return U
end
local V={profile="buttons-button-4-battery-voltage-remote-action",button_actions={"pushed"},advanced_remote=true,button_count=4,tuya_action_value_offset=3,tuya_action_map={[1]="scene_1",[2]="scene_2",[3]="scene_3",[4]="scene_4"},tuya_action_components={[1]="main",[2]="button2",[3]="button3",[4]="button4"},tuya_action_button_events={[1]="pushed",[2]="pushed",[3]="pushed",[4]="pushed"},zcl_clusters={k.tuya_magic_packet(),k.battery(),k.cluster_attribute(k.CLUSTER_POWER_CONFIGURATION,k.ATTR_BATTERY_VOLTAGE,{name="battery",endpoint=1,emit=R.battery(),scale=10,from_device=j,read_on_configure=true}),k.cluster_attribute(k.CLUSTER_POWER_CONFIGURATION,k.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=R.voltage(),scale=10})},
configure=function(x,b)
for _,ad in ipairs{k.CLUSTER_ON_OFF,k.CLUSTER_LEVEL_CONTROL}do
b:send(n.build_bind_request(b,ad,x.environment_info.hub_zigbee_eui,1))end
end
}
local function i(s,...)
local aa=s and s.body and s.body.zcl_body or nil
if type(aa)~="table"then
return nil
end
for _,ai in ipairs{...}do
local r=aa[ai]if type(r)=="table"and r.value~=nil then
return r.value
end
if r~=nil then
return r
end
end
return nil
end
local function p(b,m,ae)
if ae==nil then
return
end
if m=="main"then
b:emit_event(ae)else
b:emit_component_event({id=m},ae)end
end
local function z(v)
return({[1]="main",[2]="button2",[4]="button3",[8]="button4",[16]="button5"})[v]
end
local function L(v)
return({[1]="button_1",[2]="button_2",[4]="button_3",[8]="button_4",[16]="centre_button"})[v]
end
local function E(Z)
return({[1]="click",[2]="double_click",[3]="hold",[4]="release"})[Z]
end
local function H(action)
return({click="pushed",double_click="double",hold="held"})[action]
end
local function d(g,action)
g[#g+1]={action=action,component="main"}
end
local function t(l,b)
if type(l)~="table"then
return nil
end
local g={}if l.field1==1 then
local X,P,action_name=z(l.field3),L(l.field3),E(l.field4)if X~=nil and P~=nil and action_name~=nil then
g[1]={action=P .."_"..action_name,component=X,button_event=H(action_name)}end
elseif l.field1==3 then
local D=({[1]="started_",[2]="stopped_",[3]="continued_"})[l.field3]if D=="stopped_"then
local previous_direction=b:get_field(h)if type(previous_direction)=="string"then
d(g,"stopped_"..previous_direction)end
b:set_field(a,"stopped_",{persist=false})elseif D~=nil then
local direction=({[1]="rotating_right",[2]="rotating_left"})[l.field2]if direction~=nil then
local q,Q=b:get_field(a),type(l.field4)=="number"and math.max(1,l.field4)or 1
if q=="stopped_"then
d(g,"started_"..direction)b:set_field(a,"started_",{persist=false})for _=2,Q do
d(g,"continued_"..direction)b:set_field(a,"continued_",{persist=false})end
elseif q=="started_"or q=="continued_"then
for _=1,Q do
d(g,"continued_"..direction)end
b:set_field(a,"continued_",{persist=false})end
b:set_field(h,direction,{persist=false})end
end
end
return g[1]~=nil and g or nil
end
local function I(b,g)
if type(g)~="table"then
return
end
for _,af in ipairs(g)do
local m,ab=af.component or"main",C(b,af.action)p(b,m,ab)local A=af.button_event and w.button and w.button.button[af.button_event]or nil
if ac(A)then
p(b,m,A{state_change=true})k.schedule_battery_refresh_after_button(b)end
end
end
local function B()
return k.cluster_attribute(o,1,{name="candeo_rotary_action",command_id=1,
command_extractor=function(s)
local aa=s.body and s.body.zcl_body
local N=aa and aa.body_bytes
if type(N)=="string"then
if #N~=4 then return nil end
return{field1=N:byte(1),field2=N:byte(2),field3=N:byte(3),field4=N:byte(4)}end
return{field1=i(s,"field1"),field2=i(s,"field2"),field3=i(s,"field3"),field4=i(s,"field4")}
end,
from_device=t,handler=I})
end
local F={profile="buttons-button-5-battery-remote-action",button_actions={"pushed","double","held"},button_count=5,zcl_clusters={k.battery(),B()},
configure=function(x,b)
b:send(n.build_bind_request(b,o,x.environment_info.hub_zigbee_eui,1))
end
}local ag={profile="controllers-dimming-remote-action",advanced_remote=true,accept_basic_write_attributes=true,button_count=1,unprefixed_remote_actions=true,zcl_clusters={k.cluster_attribute(0,G,{name="remote_action",emit=R.remote_action(),
from_device=function(r)
if type(r)=="number"and r>=1 and r<=10 then
return"scene_"..tostring(r)end
end
})}}local T={profile="controllers-zone-8-battery-voltage-remote-action",advanced_remote=true,button_count=8,unprefixed_remote_actions=true,tuya_action_name="switch_scene",group_component_map={[101]="main",[102]="button2",[103]="button3",[104]="button4",[105]="button5",[106]="button6",[107]="button7",[108]="button8"},zcl_clusters={k.tuya_magic_packet(),k.battery(),k.cluster_attribute(k.CLUSTER_POWER_CONFIGURATION,k.ATTR_BATTERY_VOLTAGE,{name="battery",endpoint=1,emit=R.battery(),scale=10,from_device=j}),k.cluster_attribute(k.CLUSTER_POWER_CONFIGURATION,k.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=R.voltage(),scale=10})},
configure=function(x)
for ah=101,108 do
x:add_hub_to_zigbee_group(ah)end
end
}
local function y(b)
b:emit_event(w.button.button.pushed{state_change=true})k.schedule_battery_refresh_after_button(b)
end
local function e(S,action)
return k.cluster_attribute(64640,61440+S-240,{name="heiman_scene_"..action,command_id=S,
command_extractor=function()
return action
end,
emit=R.remote_action(),handler=y,mfg_code=4619})
end
local J={profile="buttons-heiman-scene-battery-remote-action",button_actions={"pushed"},advanced_remote=true,button_count=1,unprefixed_remote_actions=true,zcl_clusters={k.battery(),e(240,"cinema"),e(241,"at_home"),e(242,"sleep"),e(243,"go_out"),e(244,"repast")},
configure=function(x,b)
b:send(n.build_bind_request(b,64640,x.environment_info.hub_zigbee_eui,1))
end
}c(V,f.create_fingerprints("TS1002",{"_TZ3000_etufnltx"}))c(F,{f.create_fingerprint("Candeo","C-ZB-SR5BR")})c(ag,{f.create_fingerprint("MLI","Remote Control")})c(T,f.create_fingerprints("TS1002",{"_TZ3000_xwh1e22x","_TZ3000_zwszqdpy"}))c(J,{f.create_fingerprint("HEIMAN","SceneSwitch-EM-3.0"),f.create_fingerprint("HEIMAN","SceneSwitch-EF-3.0")})k.attach_reporting_capabilities(u,{{1,"rpt-tyu"},{2,"rpt-cyz"},{4,"rpt-tsz"},{5,"rpt-tfs"}})return{id="zcl.controls.scene",registrations=u}
