local z,I,e,u=require"protocol.tuya",require"contracts.helpers.family",require"runtime.capability_binding",require"st.capabilities"local s,A=I.definition_registry()local j={[24]={component="relay1"},[25]={component="relay2"},[26]={component="relay3"},[130]={component="scene11",first=true},[131]={component="scene12",first=true},[132]={component="scene13",first=true},[133]={component="scene14",first=true},[134]={component="scene21",first=true},[135]={component="scene22",first=true},[136]={component="scene23",first=true},[137]={component="scene24",first=true},[138]={component="scene31",first=true},[139]={component="scene32",first=true},[140]={component="scene33",first=true},[141]={component="scene34",first=true}}local G={[5]={component="main",values={"scene_1"},
emit=function(c,d)
return e.emit_state(c,"main","concertmirror08464.t3eMuaDp5Action",d,{state_change=true})
end},
[6]={component="main",values={"scene_2"},
emit=function(c,d)
return e.emit_state(c,"main","concertmirror08464.t3eMuaDp6Action",d,{state_change=true})
end},
[7]={component="main",values={"scene_3"},
emit=function(c,d)
return e.emit_state(c,"main","concertmirror08464.t3eMuaDp7Action",d,{state_change=true})
end},
[8]={component="main",values={"scene_4"},
emit=function(c,d)
return e.emit_state(c,"main","concertmirror08464.t3eMuaDp8Action",d,{state_change=true})
end},
[9]={component="main",values={"scene_5"},
emit=function(c,d)
return e.emit_state(c,"main","concertmirror08464.t3eMuaDp9Action",d,{state_change=true})
end},
[10]={component="main",values={"scene_6"},
emit=function(c,d)
return e.emit_state(c,"main","concertmirror08464.t3eMuaDp10Action",d,{state_change=true})
end},
[104]={component="coverActions",values={"smart_curtain_open"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp104Action",d,{state_change=true})
end},
[105]={component="coverActions",values={"smart_curtain_stop"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp105Action",d,{state_change=true})
end},
[106]={component="coverActions",values={"smart_curtain_close"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp106Action",d,{state_change=true})
end},
[107]={component="coverActions",values={"roller_shutter_down"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp107Action",d,{state_change=true})
end},
[108]={component="coverActions",values={"roller_shutter_stop"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp108Action",d,{state_change=true})
end},
[109]={component="coverActions",values={"roller_shutter_up"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp109Action",d,{state_change=true})
end},
[110]={component="coverActions",values={"blinds_open"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp110Action",d,{state_change=true})
end},
[111]={component="coverActions",values={"blinds_stop"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp111Action",d,{state_change=true})
end},
[112]={component="coverActions",values={"blinds_close"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp112Action",d,{state_change=true})
end},
[115]={component="coverActions",values={"screen_down"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp115Action",d,{state_change=true})
end},
[116]={component="coverActions",values={"screen_stop"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp116Action",d,{state_change=true})
end},
[117]={component="coverActions",values={"screen_up"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp117Action",d,{state_change=true})
end},
[118]={component="coverActions",values={"gauze_curtain_open"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp118Action",d,{state_change=true})
end},
[119]={component="coverActions",values={"gauze_curtain_stop"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp119Action",d,{state_change=true})
end},
[120]={component="coverActions",values={"gauze_curtain_close"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp120Action",d,{state_change=true})
end},
[121]={component="coverActions",values={"smart_window_open"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp121Action",d,{state_change=true})
end},
[122]={component="coverActions",values={"smart_window_stop"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp122Action",d,{state_change=true})
end},
[123]={component="coverActions",values={"smart_window_close"},
emit=function(c,d)
return e.emit_state(c,"coverActions","concertmirror08464.t3eMuaDp123Action",d,{state_change=true})
end},
[124]={component="climateActions",values={"air_conditioner_on"},
emit=function(c,d)
return e.emit_state(c,"climateActions","concertmirror08464.t3eMuaDp124Action",d,{state_change=true})
end},
[125]={component="climateActions",values={"air_conditioner_off"},
emit=function(c,d)
return e.emit_state(c,"climateActions","concertmirror08464.t3eMuaDp125Action",d,{state_change=true})
end},
[126]={component="climateActions",values={"air_conditioner_cooling"},
emit=function(c,d)
return e.emit_state(c,"climateActions","concertmirror08464.t3eMuaDp126Action",d,{state_change=true})
end},
[127]={component="climateActions",values={"air_conditioner_heating"},
emit=function(c,d)
return e.emit_state(c,"climateActions","concertmirror08464.t3eMuaDp127Action",d,{state_change=true})
end},
[130]={component="scene11",values={"scene_switch_1_1_on","scene_switch_1_1_off"},
emit=function(c,d)
return e.emit_state(c,"scene11","concertmirror08464.t3eMuaDp130Action",d,{state_change=true})
end},
[131]={component="scene12",values={"scene_switch_1_2_on","scene_switch_1_2_off"},
emit=function(c,d)
return e.emit_state(c,"scene12","concertmirror08464.t3eMuaDp131Action",d,{state_change=true})
end},
[132]={component="scene13",values={"scene_switch_1_3_on","scene_switch_1_3_off"},
emit=function(c,d)
return e.emit_state(c,"scene13","concertmirror08464.t3eMuaDp132Action",d,{state_change=true})
end},
[133]={component="scene14",values={"scene_switch_1_4_on","scene_switch_1_4_off"},
emit=function(c,d)
return e.emit_state(c,"scene14","concertmirror08464.t3eMuaDp133Action",d,{state_change=true})
end},
[134]={component="scene21",values={"scene_switch_2_1_on","scene_switch_2_1_off"},
emit=function(c,d)
return e.emit_state(c,"scene21","concertmirror08464.t3eMuaDp134Action",d,{state_change=true})
end},
[135]={component="scene22",values={"scene_switch_2_2_on","scene_switch_2_2_off"},
emit=function(c,d)
return e.emit_state(c,"scene22","concertmirror08464.t3eMuaDp135Action",d,{state_change=true})
end},
[136]={component="scene23",values={"scene_switch_2_3_on","scene_switch_2_3_off"},
emit=function(c,d)
return e.emit_state(c,"scene23","concertmirror08464.t3eMuaDp136Action",d,{state_change=true})
end},
[137]={component="scene24",values={"scene_switch_2_4_on","scene_switch_2_4_off"},
emit=function(c,d)
return e.emit_state(c,"scene24","concertmirror08464.t3eMuaDp137Action",d,{state_change=true})
end},
[138]={component="scene31",values={"scene_switch_3_1_on","scene_switch_3_1_off"},
emit=function(c,d)
return e.emit_state(c,"scene31","concertmirror08464.t3eMuaDp138Action",d,{state_change=true})
end},
[139]={component="scene32",values={"scene_switch_3_2_on","scene_switch_3_2_off"},
emit=function(c,d)
return e.emit_state(c,"scene32","concertmirror08464.t3eMuaDp139Action",d,{state_change=true})
end},
[140]={component="scene33",values={"scene_switch_3_3_on","scene_switch_3_3_off"},
emit=function(c,d)
return e.emit_state(c,"scene33","concertmirror08464.t3eMuaDp140Action",d,{state_change=true})
end},
[141]={component="scene34",values={"scene_switch_3_4_on","scene_switch_3_4_off"},
emit=function(c,d)
return e.emit_state(c,"scene34","concertmirror08464.t3eMuaDp141Action",d,{state_change=true})
end}
}local r,p,B={[2]=true,[4]=true,[5]=true},{[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},"t3e_mua_rx_sequences"
local function n(c,o)
if o==nil then return false end
local J,g=os.time(),c:get_field(B)or{}for _,C in ipairs(g)do
if C.sequence==o and C.expires>J then return true end
end
for E=#g,1,-1 do
if g[E].expires<=J then table.remove(g,E)end
end
if #g>4 then table.remove(g,1)end
g[#g+1]={sequence=o,expires=J+10}c:set_field(B,g,{persist=false})return false
end
local function q(h)
if h.datatype~=1 or h.length~=1 then return nil end
return h.value_bytes:byte(1)==1
end
local function x(c,L)
local m,l=L.address_header,L.body and L.body.zcl_header
if not m or not l or m.cluster.value~=61184 or
m.src_endpoint.value~=1 or m.profile.value~=260 or
not l.frame_ctrl:is_cluster_specific_set()or
not l.frame_ctrl:is_direction_set()then return end
local H=l.cmd.value
if not p[H]then return end
local D=z.parse_datapoint_report(L)if not D or n(c,l.seqno.value)then return end
local w,f,action_value={},nil,nil
for _,h in ipairs(D.datapoints)do
local F,k=j[h.dp],G[h.dp]if F then
local d=q(h)if d~=nil and(not F.first or w[h.dp]==nil)then
w[h.dp]=d
end
if k and f==nil and d~=nil then
f,action_value=k,k.values[d and 1 or 2]end
elseif k and f==nil and r[h.datatype]and
type(h.value)=="number"and h.value==0 then
f,action_value=k,k.values[1]end
end
for M,d in pairs(w)do
c:emit_component_event({id=j[M].component},u.switch.switch(d and"on"or"off"))end
if f then f.emit(c,action_value)end
end
local function y(d)
if type(d)=="boolean"then return d end
return nil
end
local i={profile="switches-t3e-mua6ucdj",package_group="switch-panel",datapoints={},magic_packet=false,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,post_switch_state_query=false,auto_time=false,auto_connection_status=true,time_start="off",force_time_updates=false,
component_to_endpoint=function()return 1 end,
endpoint_to_component=function()return"main"end,
zigbee_message_handler=x,
configure=function(_,c)
z.send_magic_packet(c)local v=c.data and c.data.firmwareFullVersion
if not v or v==""then
z.send_raw(c,16,"\x02\0")end
end
}for M,K in pairs(j)do
i.datapoints[#i.datapoints+1]=z.dp_binary(M,{name="switch",component=K.component,endpoint=1,write_only=true,to_device=y,suppress_optimistic_state=true,command_id=0,transaction=256,match_transaction=false})end
table.sort(i.datapoints,function(a,b)return a.dp<b.dp end)
A(i,{{manufacturer="_TZE200_mua6ucdj",model="TS0601"}})return{id="ef00.switch.panel.t3e_mua6ucdj",registrations=s}
