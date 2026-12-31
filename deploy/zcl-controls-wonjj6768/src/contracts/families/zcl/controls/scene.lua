local h,d,K,B,ah,k,aj=require"protocol.zcl",require"contracts.helpers.family",require"capabilities.events.all",require"st.capabilities",require"runtime.capability_support".is_callable,require"st.zigbee.device_management",require"st.zigbee.data_types"
local z,b=d.definition_registry()local r,L,c,i,G=65283,16389,"__candeo_previous_rotation_event","__candeo_previous_direction",K.remote_action()


local function l(ab)
if type(ab)~="number"then
return ab
end
local Z=math.floor((((ab-2.0)/1.0)*100)+0.5)if Z<0 then
return 0
end
if Z>100 then
return 100
end
return Z
end
local aa={profile="buttons-button-4-battery-voltage-remote-action",button_actions={"pushed"},advanced_remote=true,button_count=4,tuya_action_value_offset=3,tuya_action_map={[1]="scene_1",[2]="scene_2",[3]="scene_3",[4]="scene_4"},tuya_action_components={[1]="main",[2]="button2",[3]="button3",[4]="button4"},tuya_action_button_events={[1]="pushed",[2]="pushed",[3]="pushed",[4]="pushed"},zcl_clusters={h.tuya_magic_packet(),h.battery(),h.cluster_attribute(h.CLUSTER_POWER_CONFIGURATION,h.ATTR_BATTERY_VOLTAGE,{name="battery",endpoint=1,emit=K.battery(),scale=10,from_device=l,read_on_configure=true}),h.cluster_attribute(h.CLUSTER_POWER_CONFIGURATION,h.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=K.voltage(),scale=10})},
configure=function(t,a)
for _,ai in ipairs{h.CLUSTER_ON_OFF,h.CLUSTER_LEVEL_CONTROL}do
a:send(k.build_bind_request(a,ai,t.environment_info.hub_zigbee_eui,1))end
end
}
local function j(x,...)
local af=x and x.body and x.body.zcl_body or nil
if type(af)~="table"then
return nil
end
for _,ap in ipairs{...}do
local m=af[ap]if type(m)=="table"and m.value~=nil then
return m.value
end
if m~=nil then
return m
end
end
return nil
end
local function u(a,o,ak)
if ak==nil then
return
end
if o=="main"then
a:emit_event(ak)else
a:emit_component_event({id=o},ak)end
end
local function D(A)
return({[1]="main",[2]="button2",[4]="button3",[8]="button4",[16]="button5"})[A]
end
local function Q(A)
return({[1]="button_1",[2]="button_2",[4]="button_3",[8]="button_4",[16]="centre_button"})[A]
end
local function I(ae)
return({[1]="click",[2]="double_click",[3]="hold",[4]="release"})[ae]
end
local function M(action)
return({click="pushed",double_click="double",hold="held"})[action]
end
local function e(g,action)
g[#g+1]={action=action,component="main"}
end
local function y(n,a)
if type(n)~="table"then
return nil
end
local g={}if n.field1==1 then
local ac,U,action_name=D(n.field3),Q(n.field3),I(n.field4)if ac~=nil and U~=nil and action_name~=nil then
g[1]={action=U .."_"..action_name,component=ac,button_event=M(action_name)}end
elseif n.field1==3 then
local H=({[1]="started_",[2]="stopped_",[3]="continued_"})[n.field3]if H=="stopped_"then
local previous_direction=a:get_field(i)if type(previous_direction)=="string"then
e(g,"stopped_"..previous_direction)end
a:set_field(c,"stopped_",{persist=false})elseif H~=nil then
local direction=({[1]="rotating_right",[2]="rotating_left"})[n.field2]if direction~=nil then
local w,V=a:get_field(c),type(n.field4)=="number"and math.max(1,n.field4)or 1
if w=="stopped_"then
e(g,"started_"..direction)a:set_field(c,"started_",{persist=false})for _=2,V do
e(g,"continued_"..direction)a:set_field(c,"continued_",{persist=false})end
elseif w=="started_"or w=="continued_"then
for _=1,V do
e(g,"continued_"..direction)end
a:set_field(c,"continued_",{persist=false})end
a:set_field(i,direction,{persist=false})end
end
end
return g[1]~=nil and g or nil
end
local function N(a,g)
if type(g)~="table"then
return
end
for _,al in ipairs(g)do
local o,ag=al.component or"main",G(a,al.action)u(a,o,ag)local E=al.button_event and B.button and B.button.button[al.button_event]or nil
if ah(E)then
u(a,o,E{state_change=true})h.schedule_battery_refresh_after_button(a)end
end
end
local function F()
return h.cluster_attribute(r,1,{name="candeo_rotary_action",command_id=1,
command_extractor=function(x)
local af=x.body and x.body.zcl_body
local S=af and af.body_bytes
if type(S)=="string"then
if #S~=4 then return nil end
return{field1=S:byte(1),field2=S:byte(2),field3=S:byte(3),field4=S:byte(4)}end
return{field1=j(x,"field1"),field2=j(x,"field2"),field3=j(x,"field3"),field4=j(x,"field4")}
end,
from_device=y,handler=N})
end
local J={profile="buttons-button-5-battery-remote-action",button_actions={"pushed","double","held"},button_count=5,zcl_clusters={h.battery(),F()},
configure=function(t,a)
a:send(k.build_bind_request(a,r,t.environment_info.hub_zigbee_eui,1))
end
}local am={profile="controllers-dimming-remote-action",advanced_remote=true,accept_basic_write_attributes=true,button_count=1,unprefixed_remote_actions=true,zcl_clusters={h.cluster_attribute(0,L,{name="remote_action",emit=K.remote_action(),
from_device=function(m)
if type(m)=="number"and m>=1 and m<=10 then
return"scene_"..tostring(m)end
end
})}}local X={profile="controllers-zone-8-battery-voltage-remote-action",advanced_remote=true,button_count=8,unprefixed_remote_actions=true,tuya_action_name="switch_scene",group_component_map={[101]="main",[102]="button2",[103]="button3",[104]="button4",[105]="button5",[106]="button6",[107]="button7",[108]="button8"},zcl_clusters={h.tuya_magic_packet(),h.battery(),h.cluster_attribute(h.CLUSTER_POWER_CONFIGURATION,h.ATTR_BATTERY_VOLTAGE,{name="battery",endpoint=1,emit=K.battery(),scale=10,from_device=l}),h.cluster_attribute(h.CLUSTER_POWER_CONFIGURATION,h.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=K.voltage(),scale=10})},
configure=function(t)
for an=101,108 do
t:add_hub_to_zigbee_group(an)end
end
}
local function C(a)
a:emit_event(B.button.button.pushed{state_change=true})h.schedule_battery_refresh_after_button(a)
end
local function f(W,action)
return h.cluster_attribute(64640,61440+W-240,{name="heiman_scene_"..action,command_id=W,
command_extractor=function()
return action
end,
emit=K.remote_action(),handler=C,mfg_code=4619})
end
local O={profile="buttons-heiman-scene-battery-remote-action",button_actions={"pushed"},advanced_remote=true,button_count=1,unprefixed_remote_actions=true,zcl_clusters={h.battery(),f(240,"cinema"),f(241,"at_home"),f(242,"sleep"),f(243,"go_out"),f(244,"repast")},
configure=function(t,a)
a:send(k.build_bind_request(a,64640,t.environment_info.hub_zigbee_eui,1))
end
}
local function v(m,_,Y)
if type(m)~="number"or m<1 or m>6 then
return nil
end
local q=Y and(Y.endpoint or Y.src_endpoint)or 1
return"scene_"..tostring(m).."_"..tostring(q)
end
local function s(q)
return h.cluster_attribute(0,16389,{name="sunricher_zg2858a_scene",endpoint=q,emit=K.remote_action(),data_type=aj.Uint8,read_only=true,read_on_configure=false,read_on_refresh=false,from_device=v})
end
local p={profile="controllers-dimming-battery-voltage-remote-action",advanced_remote=true,unprefixed_remote_actions=true,accept_basic_write_attributes=true,button_count=1,zcl_clusters={h.battery{endpoint=1,minimum_interval=3600,maximum_interval=65000,reportable_change=10},h.cluster_attribute(h.CLUSTER_POWER_CONFIGURATION,h.ATTR_BATTERY_VOLTAGE,{name="battery_voltage",endpoint=1,emit=K.voltage(),scale=10,minimum_interval=3600,maximum_interval=65000,reportable_change=10})},
configure=function(t,a)
for q=1,3 do
a:send(k.build_bind_request(a,0,t.environment_info.hub_zigbee_eui,q))end
end
}for q=1,3 do
p.zcl_clusters[#p.zcl_clusters+1]=
s(q)end
b(aa,d.create_fingerprints("TS1002",{"_TZ3000_etufnltx"}))b(J,{d.create_fingerprint("Candeo","C-ZB-SR5BR")})b(am,{d.create_fingerprint("MLI","Remote Control")})b(X,d.create_fingerprints("TS1002",{"_TZ3000_xwh1e22x","_TZ3000_zwszqdpy"}))b(O,{d.create_fingerprint("HEIMAN","SceneSwitch-EM-3.0"),d.create_fingerprint("HEIMAN","SceneSwitch-EF-3.0")})b(p,{d.create_fingerprint("Sunricher","ZG2858A")})h.attach_reporting_capabilities(z,{{1,"rpt-tyu"},{2,"rpt-cyz"},{4,"rpt-tsz"},{5,"rpt-tfs"},{6,"rpt-zmr"}})return{id="zcl.controls.scene",registrations=z}
