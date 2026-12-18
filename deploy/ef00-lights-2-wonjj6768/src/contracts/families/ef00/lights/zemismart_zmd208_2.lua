local p,d,h,m,y=require"contracts.helpers.family",require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.zemismart_zmd208_2_codec",require"log"local l,r=p.definition_registry()local u={[1]=true,[2]=true,[5]=true,[6]=true}
local function s(o,_,q)
return m.encode(q.dp,o)
end
local function v(f,o,q)
return m.encode(q.dp,o)==nil or f:get_endpoint(61184)~=1
end
local function t(_,_,b)
return m.decode(b.dp,b.datatype,b.value_bytes)
end
local c={profile="lights-zemismart-zmd208-2",named_datapoints=true,component_to_endpoint_map={main=1,switch2=1},endpoint_to_component_map={[1]="main"},magic_packet=true,bind_basic_on_configure=false,query_on_configure=false,mcu_version_request_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,respond_to_mcu_version_response=false,auto_time=false,time_start="off",force_time_updates=false,auto_connection_status=false,auto_on_before_light_command=false,message={datapoints=false},datapoints={d.dp_binary(1,{name="switch",component="main",emit=h.switch()}),d.dp_numeric(2,{name="zmd208_brightness_one",component="main",emit=h.zmd208BrightnessOne()}),d.dp_binary(7,{name="switch",component="switch2",emit=h.switch()}),d.dp_numeric(8,{name="zmd208_brightness_two",component="switch2",emit=h.zmd208BrightnessTwo()}),d.dp_raw(106,{name="zmd208_screen_name_one",component="main",emit=h.zmd208ScreenNameOne{allow_empty=true}}),d.dp_raw(107,{name="zmd208_screen_name_two",component="switch2",emit=h.zmd208ScreenNameTwo{allow_empty=true}})},capability_commands={{capability_id="concertmirror08464.zmd208BrightnessOne",command_name="setBrightnessOne",argument_name="brightnessOne",mapping_name="zmd208_brightness_one"},{capability_id="concertmirror08464.zmd208BrightnessTwo",command_name="setBrightnessTwo",argument_name="brightnessTwo",mapping_name="zmd208_brightness_two"},{capability_id="concertmirror08464.zmd208ScreenNameOne",command_name="setScreenNameOne",argument_name="screenNameOne",mapping_name="zmd208_screen_name_one"},{capability_id="concertmirror08464.zmd208ScreenNameTwo",command_name="setScreenNameTwo",argument_name="screenNameTwo",mapping_name="zmd208_screen_name_two"}}}for _,a in ipairs(c.datapoints)do
a.field=nil
a.endpoint=1
a.from_device=t
a.to_device=s
a.skip=v
a.command_id=0
a.transaction=256
a.suppress_optimistic_state=true
end
c.zigbee_message_handler=function(f,e)
local g,j=e.address_header,e.body and e.body.zcl_header
if not g or not j or g.profile.value~=260 or g.cluster.value~=61184
or g.src_endpoint.value~=1 or g.dest_endpoint.value~=1 then return end
local k=f:get_short_address()if type(k)=="string"then k=tonumber(k,16)end
if not k or g.src_addr.value~=k then return end
local x=j.frame_ctrl.value
if(x~=25 and x~=9)or not u[j.cmd.value]then return end
local i=d.parse_datapoint_report(e)if not i or i.endpoint~=1 then
y.info"ZMD-208-2 ignored incomplete EF00 report"return
end
local n={}for _,b in ipairs(i.datapoints)do
if n[b.dp]==nil then n[b.dp]=b end
end
for _,a in ipairs(c.datapoints)do
local b=n[a.dp]if b then
d.apply_datapoint_mapping(f,b,c.datapoints,{frame=i,endpoint=1})end
end
end
r(c,{p.create_fingerprint("_TZE28C1000000_gheewd2t","TS0601")})return{id="ef00.lights.zemismart_zmd208_2",registrations=l}
