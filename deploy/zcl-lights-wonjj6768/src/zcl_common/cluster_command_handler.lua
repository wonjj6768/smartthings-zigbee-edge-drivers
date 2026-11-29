local F,k,n,e="number","string","function","table"
local function ax(s)
local C,E,K,aq,bf,aa,bK,bH,bt,bb,bI,aH,ai,bT,bo=require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_binding",require"runtime.battery_refresh",require"protocol.zcl.runtime.handlers.command_dispatch",require"st.zigbee.generated.zcl_clusters",require"st.zigbee.generated.types.ZclStatus",require"st.zigbee.data_types",require"st.zigbee.messages",require"st.zigbee.zcl",require"st.zigbee.zcl.frame_ctrl",require"st.zigbee.zcl.global_commands.default_response",require"st.zigbee.constants",require"log",require"zcl_common.on_off_ack"local bJ,aO,am=aa.IASACE,E.by_emit_name.remote_action,E.by_emit_name.security_remote_action


s.schedule_battery_refresh_after_button=aq.schedule_after_button
local Z,aP,be,T,X="__zcl_last_remote_action",5,{[0]="disarm",[1]="arm_day_zones",[2]="arm_night_zones",[3]="arm_all_zones",[4]="exit_delay"},{},{}
local o
local function m(b)
if type(b)~=e then
return nil
end
local aw=b.address_header and
b.address_header.src_endpoint and
b.address_header.src_endpoint.value or nil
return s.normalize_endpoint(aw)
end
local function I(b)
if type(b)~=e then
return nil
end
local B=b.address_header and b.address_header.dest_addr or nil
return B and B.value or nil
end
local function bh(b)
if type(b)~=e then
return nil
end
local x=b.body and b.body.zcl_header or nil
local u=x and x.frame_ctrl or nil
if u==nil or type(u.is_mfg_specific_set)~=n or not u:is_mfg_specific_set()then
return nil
end
local ay=x.mfg_code and x.mfg_code.value or nil
return type(ay)==F and ay or nil
end
local function aK(d)
local bP=type(d)==e and type(d.get_model)==n and d:get_model()or nil
return bP=="TS0041"or bP=="TS0041A"
end
local function aC(b)
return b and b.body and b.body.zcl_header and b.body.zcl_header.seqno and b.body.zcl_header.seqno.value or nil
end
local function H(b)
return b and b.body and b.body.zcl_header and b.body.zcl_header.cmd and b.body.zcl_header.cmd.value or nil
end
local function S(d,br,f)
return type(d)==e and
type(d.supports_capability_by_id)==n and
d:supports_capability_by_id(br,f or"main")
end
local function w(d,g,aZ)
local f=aZ or"main"if g~=nil and type(d)==e and type(d.get_component_id_for_endpoint)==n then
local ah=d:get_component_id_for_endpoint(g)if type(ah)==k and ah~=""then
f=ah
end
end
return f
end
local function aL(d,c,scene_index,g)
local V=type(c)==e and c.scene_component_map or nil
local f=type(V)==e and(V[scene_index]or V[g])or nil
if type(f)~=k or f==""then
f=w(d,g,scene_index==1 and"main"or("button"..tostring(scene_index)))end
return f
end
local function D(d,f,bw)
local aA=C.button and C.button.button and C.button.button[bw]or nil
if aA==nil then
return false
end
local r=f or"main"if not S(d,C.button.ID,r)then
r="main"end
if not S(d,C.button.ID,r)then
return false
end
d:emit_component_event({id=r},aA{state_change=true})aq.schedule_after_button(d)return true
end
local function Y(d,f,i,az)
if type(i)~=k or i==""then
return false
end
local bl,bM=table.concat({tostring(f or"main"),tostring(i),tostring(az or"nil")},"|"),type(d)==e and d:get_field(Z)or nil
if bM==bl then
return false
end
d:set_field(Z,bl,{persist=false})return true
end
local function G(d,c,f,i,az)
if not Y(d,f,i,az)then
return false,false
end
local O=aO
if type(c)==e and type(c.remote_action_emit_name)==k then
O=E.by_emit_name[c.remote_action_emit_name]or O
end
return K.emit_state(d,f,O,i,{state_change=true}),true
end
local function aB(d,c,i,az)
if not Y(d,"main",i,az)then
return false
end
local O=am
if type(c)==e and type(c.security_remote_action_emit_name)==k then
O=E.by_emit_name[c.security_remote_action_emit_name]or O
end
return K.emit_state(d,"main",O,i)
end
local function aS(aU)
if type(aU)==e and aU.value~=nil then
return aU.value
end
return aU
end
local function j(b,...)
local P=b and b.body and b.body.zcl_body or nil
if type(P)~=e then
return nil
end
for _,bS in ipairs{...}do
local ak=P[bS]local bC=aS(ak)if bC~=nil then
return bC
end
end
return nil
end
local function at(d,c,f,b,h,a)
local bm=type(c)==e and c.standard_action_metadata_emit_names or nil
if type(bm)~=e then
return false
end
local bc=false
local function ad(bN,aU)
local bq=bm[bN]local O=type(bq)==k and E.by_emit_name[bq]or nil
if O~=nil and type(aU)==F then
bc=K.emit_state(d,f,O,aU,{state_change=true})or bc
end
end
local B=I(b)if type(B)==F and B>=1 and B<=65527 then
ad("action_group",B)end
if h~=s.CLUSTER_LEVEL_CONTROL then
return bc
end
if a==0 or a==4 then
ad("action_level",j(b,"level"))local N=j(b,"transition_time","transtime")if type(N)==F then
ad("action_transition_time",N/10)end
elseif a==1 or a==5 then
ad("action_rate",j(b,"rate"))elseif a==2 or a==6 then
local bR=j(b,"step_size","stepsize")ad("action_step_size",bR)local N=j(b,"transition_time","transtime")if type(N)==F then
ad("action_transition_time",N/10)end
end
return bc
end
local function Q(d,c,b,i,f)
if type(c)~=e or c.advanced_remote~=true or type(i)~=k then
return false
end
local r=f or"main"local p=type(c.standard_action_button_events)==e and
c.standard_action_button_events[i]or nil
local av,an=G(d,c,r,i,aC(b))if an and type(p)==k then
D(d,r,p)end
if av then
if type(c.remote_action_handler)==n then
c.remote_action_handler(d,r,i,b)end
local h=b and b.address_header and b.address_header.cluster and b.address_header.cluster.value or nil
at(d,c,r,b,h,H(b))end
o(d,b,H(b)or 0)return true
end
local function R(d,c,b,i)
if type(c)~=e or c.security_remote~=true or type(i)~=k then
return false
end
D(d,"main","pushed")aB(d,c,i,aC(b))o(d,b,H(b)or 0)return true
end
local function ba(d,c,b)
if type(c)~=e or c.security_remote~=true then
return false
end
local bL,bF=j(b,"armmode","arm_mode"),type(c.arm_mode_action_map)==e and c.arm_mode_action_map or be
local i=bF[bL]if type(i)~=k then
return false
end
return R(d,c,b,i)
end
local function aN(d,c,b)
if type(c)~=e or c.advanced_remote~=true or type(c.ias_zone_action_map)~=e then
return false
end
local by=j(b,"zonestatus","zone_status")local i=c.ias_zone_action_map[by]if type(i)~=k then
return false
end
return Q(d,c,b,i,"main")
end
local function aI(d,c,b)
if type(c)~=e or c.security_remote~=true then
return false
end
return R(d,c,b,"emergency")
end
local function ae(d,c,b)
local g,aX,au=m(b),I(b),type(c)==e and c.group_component_map or nil
local as=type(au)==e and au[aX]or nil
if type(as)==k and as~=""then
return as
end
if type(c)==e and c.knob_remote==true then
return"main"end
return w(d,g,"main")
end
local function l(d,c,b)
if type(c)~=e or c.advanced_remote~=true then
return false
end
local h,a=b and b.address_header and b.address_header.cluster and b.address_header.cluster.value or nil,H(b)
if type(h)~=F or type(a)~=F then
return false
end
local i
local ab
local resolver_handled=false
if type(c.standard_command_action_resolver)==n then
i,ab,resolver_handled=c.standard_command_action_resolver(b,h,a,m(b),d)if resolver_handled==true and type(i)~=k then
return false
end
end
if resolver_handled~=true and h==s.CLUSTER_ON_OFF then
i=({[0]="off",[1]="on",[2]="toggle"})[a]elseif resolver_handled~=true and h==s.CLUSTER_LEVEL_CONTROL then
if a==0 or a==4 then
i="brightness_move_to_level"elseif a==1 or a==5 then
local q=j(b,"move_mode","movemode","mode")if q==0 or q=="up"then
i="brightness_move_up"elseif q==1 or q=="down"then
i="brightness_move_down"end
elseif a==2 or a==6 then
local M=j(b,"step_mode","stepmode","mode")if M==0 or M=="up"then
i="brightness_step_up"elseif M==1 or M=="down"then
i="brightness_step_down"end
elseif a==3 or a==7 then
i="brightness_stop"end
elseif resolver_handled~=true and h==s.CLUSTER_COLOR_CONTROL then
if a==6 then
i="move_to_hue_and_saturation"elseif a==7 then
i="color_move"elseif a==1 then
local q=j(b,"move_mode","movemode","mode")if q==0 or q=="stop"then
i="hue_stop"elseif q==1 or q=="up"then
i="hue_move"elseif q==3 or q=="down"then
i="hue_down"end
elseif a==71 then
i="hue_stop"elseif a==10 then
i="color_temperature_move"elseif a==75 then
local q=j(b,"move_mode","movemode","mode")if q==0 or q=="stop"then
i="color_temperature_stop"elseif q==3 or q=="down"then
i="color_temperature_move_down"elseif q==1 or q=="up"then
i="color_temperature_move_up"end
elseif a==76 then
local M=j(b,"step_mode","stepmode","mode")if M==3 or M=="down"then
i="color_temperature_step_down"elseif M==1 or M=="up"then
i="color_temperature_step_up"end
end
elseif resolver_handled~=true and h==aP then
local ac=j(b,"sceneid","scene_id")if a==0 then
i=ac~=nil and("add_"..tostring(ac))or"add"elseif a==2 then
i=ac~=nil and("remove_"..tostring(ac))or"remove"elseif a==3 then
i="remove_all"elseif a==4 then
i=ac~=nil and("store_"..tostring(ac))or"store"elseif a==5 then
i=ac~=nil and("recall_"..tostring(ac))or"recall"end
end
if type(i)~=k then
return false
end
local f=type(ab)==k and ab or
ae(d,c,b)local g=m(b)if c.standard_action_endpoint_suffix==true and g~=nil then
i=i.."_"..tostring(g)end
return Q(d,c,b,i,f)
end
local function aG(aT,h,a)
if h==nil or a==nil then
return false
end
aT[h]=aT[h]or{}if aT[h][a]then
return false
end
aT[h][a]=true
return true
end
function o(d,b,a)
if type(d)~=e or type(b)~=e then
return false
end
local x=b.body and b.body.zcl_header or nil
local u=x and x.frame_ctrl or nil
if u~=nil and type(u.is_disable_default_response_set)==n and u:is_disable_default_response_set()then
return false
end
local B=I(b)if B~=nil and B>=65528 then
return false
end
local h,bv,g,bs=b.address_header and b.address_header.cluster and b.address_header.cluster.value or nil,b.address_header and b.address_header.src_addr and b.address_header.src_addr.value or nil,b.address_header and b.address_header.src_endpoint and b.address_header.src_endpoint.value or nil,b.address_header and b.address_header.dest_endpoint and b.address_header.dest_endpoint.value or ai.HUB.ENDPOINT



if h==nil or bv==nil or g==nil then
return false
end
local U=bI(16)if u~=nil and type(u.get_direction)==n and u:get_direction()==0 then
U:set_direction()end
if u~=nil and type(u.is_mfg_specific_set)==n and u:is_mfg_specific_set()then
U:set_mfg_specific()end
local bn={cmd=bH.ZCLCommandId(aH.DEFAULT_RESPONSE_ID),frame_ctrl=U,seqno=x and x.seqno or nil}if x and x.mfg_code~=nil then
bn.mfg_code=x.mfg_code
end
local bQ=aH.DefaultResponse(a,bK.SUCCESS)d:send(bt.ZigbeeMessageTx{address_header=bt.AddressHeader(ai.HUB.ADDR,bs,bv,g,ai.HA_PROFILE_ID,h),body=bb.ZclMessageBody{zcl_header=bb.ZclHeader(bn),zcl_body=bQ}})return true
end
s.send_default_response=o
local function aE(t)
if type(t)==e and(t.raw_value~=nil or
t.typed_value~=nil or
t.attribute_id~=nil)then
return t
end
local z=type(t)==e and t.value or t
return{raw_value=z,typed_value=t}
end
local function aj(d,v,h,a,b)
local g,ay,al,aQ=m(b),bh(b),{},false
for _,J in ipairs(v)do
if J.cluster_id==h and J.attribute_id==nil then
for _,ak in ipairs(s.collect_matching_entries(J,d,{zb_rx=b,endpoint=g,src_endpoint=g,command_id=a,mfg_code=ay}))do
local ag=s.mapping_meta(ak)if ag.command_id==a and ag.command_extractor~=nil then
ag.command_extractor(b,d,ak)aQ=true
end
end
end
end
local bO=s.build_mapping_index(v)if bO==nil then
return aQ
end
local aW=bO.by_cluster_attribute[h]if aW==nil then
return aQ
end
local bE={}for _,ak in pairs(aW)do
for _,J in ipairs(s.collect_matching_entries(ak,d,{zb_rx=b,endpoint=g,src_endpoint=g,command_id=a,mfg_code=ay}))do
if not bE[J]then
bE[J]=true
local ag=s.mapping_meta(J)if ag~=nil and ag.command_id==a and ag.command_extractor~=nil then
local t=aE(ag.command_extractor(b,d,J))local W=t.attribute_id or J.attribute_id
if W~=nil and al[W]==nil then
al[W]=t
end
end
end
end
end
for ap,t in pairs(al)do
if s.apply_attribute(d,v,h,ap,t.raw_value,{zb_rx=b,endpoint=g,src_endpoint=g,command_id=a,mfg_code=ay,typed_value=t.typed_value})then
aQ=true
end
end
return aQ
end
function s.register_cluster_command_handler(h,a,aF)
if h==nil or a==nil or type(aF)~=n then
bT.warn(string.format("skip invalid zcl cluster command handler registration cluster=%s command=%s handler=%s",tostring(h),tostring(a),type(aF)))return nil
end
T[h]=T[h]or{}T[h][a]=aF
return aF
end
function s.register_cluster_commands_from_mappings(v)
if type(v)~=e then
return v
end
for _,J in ipairs(v)do
if type(J)==e then
local ag=s.mapping_meta(J)if ag~=nil and ag.cluster_id~=nil and ag.command_id~=nil and ag.command_extractor~=nil then
aG(X,ag.cluster_id,ag.command_id)end
end
end
return v
end
function s.build_zigbee_cluster_handlers(ar)
local y={}for h,bx in pairs(X)do
y[h]=y[h]or{}for a,_ in pairs(bx)do
y[h][a]=function(_,d,b)
local c=ar(d)if c==nil or c.zcl_clusters==nil then
return
end
return aj(d,c.zcl_clusters,h,a,b)
end
end
end
for h,bg in pairs(T)do
y[h]=y[h]or{}for a,aF in pairs(bg)do
y[h][a]=function(_,d,b)
local c=ar(d)if c==nil or c.zcl_clusters==nil then
return
end
local aR
if X[h]~=nil and X[h][a]then
aR=function()
return aj(d,c.zcl_clusters,h,a,b)
end
end
return bf.dispatch(function()
return aF(d,c,b)
end,aR)
end
end
end
return y
end
function s.build_zigbee_global_handlers(ar)
return require"zcl_common.reporting".global_handlers(s,{[s.CLUSTER_ON_OFF]={
[11]=function(_,d,b)
local bn=b.body.zcl_header
local bp=bn.frame_ctrl
if bp:is_cluster_specific_set()or bp:is_mfg_specific_set()or bp:get_direction()~=1 then return end
local aw=m(b)local al,bj=bo.get(d,aw),b.body.zcl_body
if al==nil or al.command~=bj.cmd.value
or al.profile~=b.address_header.profile.value then return end
local c=ar(d)local bi=c and c.zcl_clusters
local bA,bB={zb_rx=b,endpoint=aw,src_endpoint=aw,zcl_clusters=bi,command_result=true},false
for _,J in ipairs(s.find_mappings(bi,s.CLUSTER_ON_OFF,s.ATTR_ON_OFF,d,bA))do
if J==al.mapping then bB=true;break end
end
bo.clear(d,aw)if not bB or bj.status.value~=bK.SUCCESS then return end
s.apply_attribute(d,bi,s.CLUSTER_ON_OFF,s.ATTR_ON_OFF,bj.cmd.value==1,bA)
end
},[0]={
[2]=function(_,d,b)
local c=ar(d)if type(c)~=e or c.accept_basic_write_attributes~=true then
return
end
local bD=b and b.body and b.body.zcl_body and b.body.zcl_body.attr_records or nil
if type(bD)~=e then
return
end
local g=m(b)for _,bu in ipairs(bD)do
local ap,bG=bu.attr_id and bu.attr_id.value or nil,bu.data

local z=type(bG)==e and bG.value or bG
if type(ap)==F then
s.apply_attribute(d,c.zcl_clusters,0,ap,z,{zb_rx=b,endpoint=g,src_endpoint=g,typed_value=bG})end
end
end
}})
end
s.register_cluster_command_handler(s.CLUSTER_IAS_ZONE,1,function(d,c,b)
local v=c and c.zcl_clusters or nil
if not s.has_cluster(v,s.CLUSTER_IAS_ZONE)then
return false
end
local g=m(b)if g==nil then
return false
end
if type(c.ias_zone_enroll_response)==n then
return c.ias_zone_enroll_response(d,b)~=false
end
local aV=aa.IASZone.server.commands.ZoneEnrollResponse(d,aa.IASZone.types.EnrollResponseCode(0),0)d:send(aV:to_endpoint(g))return true
end)
local function aD(d,c,b)
local P=b and b.body and b.body.zcl_body or nil
local z
local g,az,a=m(b),aC(b),H(b)or 253
if type(P)==e then
if P.value~=nil then
z=P.value.value or P.value
elseif type(P.body_bytes)==k and #P.body_bytes>=1 then
z=string.byte(P.body_bytes,c.tuya_action_value_offset or 1)end
end
if type(c)==e and c.scene_switch==true then
local aM=type(c.scene_action_map)==e and(c.scene_action_map[g]or c.scene_action_map[z])or g or z
if aM~=nil then
local ao=type(c.scene_action_name_map)==e and c.scene_action_name_map or nil
local i=type(ao)==e and(ao[g]or ao[aM])or nil
if type(i)~=k or i==""then
i="scene_"..tostring(aM)end
local f=aL(d,c,aM,g)D(d,f,"pushed")G(d,c,f,i,az)end
o(d,b,a)return true
end
if type(c)==e and c.advanced_remote==true then
local af=type(c.tuya_action_map)==e and c.tuya_action_map[z]or nil
if type(af)~=k and type(c.tuya_action_name)==k then
af=c.tuya_action_name
end
if type(af)==k then
local aJ=type(c.tuya_action_components)==e and c.tuya_action_components[z]or nil
local f,p=type(aJ)==k and aJ or w(d,g,"main"),type(c.tuya_action_button_events)==e and c.tuya_action_button_events[z]or nil
if type(p)==k then
D(d,f,p)end
G(d,c,f,af,az)o(d,b,a)return true
end
local bk=a==252 and{[0]="rotate_right",[1]="rotate_left"}or{[0]="single",[1]="double",[2]="hold"}local base_action=bk[z]if base_action~=nil then
local f=w(d,g,"main")if c.knob_remote==true then
local av,an=G(d,c,"main",base_action,az)if av then
if type(c.remote_action_handler)==n then
c.remote_action_handler(d,"main",base_action,b)end
end
if an and(base_action=="single"or base_action=="double"or base_action=="hold")then
local p=({single="pushed",double="double",hold="held"})[base_action]if p~=nil then
D(d,f,p)end
end
else
local aY,i=type(c.button_count)==F and g or g,base_action

if c.unprefixed_remote_actions~=true then
i=aY~=nil and(tostring(aY).."_"..base_action)or base_action
end
local p=({single="pushed",double="double",hold="held"})[base_action]if p~=nil then
D(d,f,p)end
G(d,c,f,i,az)end
end
o(d,b,a)return true
end
local p=({[0]=C.button.button.pushed{state_change=true},[1]=C.button.button.double{state_change=true},[2]=C.button.button.held{state_change=true}})[z]if p==nil then
return false
end
local f="main"if not aK(d)and g~=nil and type(d.get_component_id_for_endpoint)==n then
local ah=d:get_component_id_for_endpoint(g)if type(ah)==k and ah~=""then
f=ah
end
end
if type(d.supports_capability_by_id)==n and not d:supports_capability_by_id(C.button.ID,f)then
f="main"end
d:emit_component_event({id=f},p)aq.schedule_after_button(d)o(d,b,a)return true
end
for _,a in ipairs{253,252}do
s.register_cluster_command_handler(s.CLUSTER_ON_OFF,a,aD)end
for _,a in ipairs{0,1,2,3,64}do
s.register_cluster_command_handler(s.CLUSTER_ON_OFF,a,l)end
for _,a in ipairs{0,1,2,3,4,5,6,7}do
s.register_cluster_command_handler(s.CLUSTER_LEVEL_CONTROL,a,l)end
for _,a in ipairs{0,1,2}do
s.register_cluster_command_handler(s.CLUSTER_WINDOW_COVERING,a,l)end
for _,a in ipairs{0,1,2,3,5,6,7,10,67,68,71,75,76}do
s.register_cluster_command_handler(s.CLUSTER_COLOR_CONTROL,a,l)end
for _,a in ipairs{0,2,3,4,5}do
s.register_cluster_command_handler(aP,a,l)end
s.register_cluster_command_handler(bJ.ID,0,ba)for _,a in ipairs{2,4}do
s.register_cluster_command_handler(bJ.ID,a,aI)end
s.register_cluster_command_handler(s.CLUSTER_IAS_ZONE,0,aN)for _,a in ipairs{0,2,3,4,5}do
s.register_cluster_command_handler(60672,a,function(d,c,b)
if type(c)~=e or c.ir_controller~=true or s.handle_ir_transmit_command==nil then
return false
end
return s.handle_ir_transmit_command(d,c,b)
end)
end
end
return ax
