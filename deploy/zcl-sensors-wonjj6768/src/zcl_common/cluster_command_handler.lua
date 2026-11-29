local ae,F,o,h="number","string","function","table"
local function O(u)
local L,ao,S,ad,au,R,aT,aR,aK,as,aS,Z,H,bb,aE=require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_binding",require"runtime.battery_refresh",require"protocol.zcl.runtime.handlers.command_dispatch",require"st.zigbee.generated.zcl_clusters",require"st.zigbee.generated.types.ZclStatus",require"st.zigbee.data_types",require"st.zigbee.messages",require"st.zigbee.zcl",require"st.zigbee.zcl.frame_ctrl",require"st.zigbee.zcl.global_commands.default_response",require"st.zigbee.constants",require"log",require"zcl_common.on_off_ack"local ag=ao.by_emit_name.remote_action
u.schedule_battery_refresh_after_button=ad.schedule_after_button
local C,ah,x,B="__zcl_last_remote_action",5,{},{}
local r
local function t(b)
if type(b)~=h then
return nil
end
local N=b.address_header and
b.address_header.src_endpoint and
b.address_header.src_endpoint.value or nil
return u.normalize_endpoint(N)
end
local function Q(b)
if type(b)~=h then
return nil
end
local G=b.address_header and b.address_header.dest_addr or nil
return G and G.value or nil
end
local function aw(b)
if type(b)~=h then
return nil
end
local p=b.body and b.body.zcl_header or nil
local m=p and p.frame_ctrl or nil
if m==nil or type(m.is_mfg_specific_set)~=o or not m:is_mfg_specific_set()then
return nil
end
local ab=p.mfg_code and p.mfg_code.value or nil
return type(ab)==ae and ab or nil
end
local function ac(d)
local aX=type(d)==h and type(d.get_model)==o and d:get_model()or nil
return aX=="TS0041"or aX=="TS0041A"
end
local function an(b)
return b and b.body and b.body.zcl_header and b.body.zcl_header.seqno and b.body.zcl_header.seqno.value or nil
end
local function D(b)
return b and b.body and b.body.zcl_header and b.body.zcl_header.cmd and b.body.zcl_header.cmd.value or nil
end
local function W(d,g,e,aF)
if type(e)~=F or e==""then
return false
end
local aC,aU=table.concat({tostring(g or"main"),tostring(e),tostring(aF or"nil")},"|"),type(d)==h and d:get_field(C)or nil
if aU==aC then
return false
end
d:set_field(C,aC,{persist=false})return true
end
local function P(d,i,g,e,aF)
if not W(d,g,e,aF)then
return false,false
end
local aV=ag
return S.emit_state(d,g,aV,e,{state_change=true}),true
end
local function aj(aH)
if type(aH)==h and aH.value~=nil then
return aH.value
end
return aH
end
local function n(b,...)
local w=b and b.body and b.body.zcl_body or nil
if type(w)~=h then
return nil
end
for _,ba in ipairs{...}do
local ar=w[ba]local aP=aj(ar)if aP~=nil then
return aP
end
end
return nil
end
local function M(d,i,b,e,g)
if type(i)~=h or i.advanced_remote~=true or type(e)~=F then
return false
end
local aA=g or"main"P(d,i,aA,e,an(b))r(d,b,D(b)or 0)return true
end
local function f(d,i,b)
if type(i)~=h or i.advanced_remote~=true then
return false
end
local c,a=b and b.address_header and b.address_header.cluster and b.address_header.cluster.value or nil,D(b)
if type(c)~=ae or type(a)~=ae then
return false
end
local e
if c==u.CLUSTER_ON_OFF then
e=({[0]="off",[1]="on",[2]="toggle"})[a]elseif c==u.CLUSTER_LEVEL_CONTROL then
if a==0 or a==4 then
e="brightness_move_to_level"elseif a==1 or a==5 then
local k=n(b,"move_mode","movemode","mode")if k==0 or k=="up"then
e="brightness_move_up"elseif k==1 or k=="down"then
e="brightness_move_down"end
elseif a==2 or a==6 then
local v=n(b,"step_mode","stepmode","mode")if v==0 or v=="up"then
e="brightness_step_up"elseif v==1 or v=="down"then
e="brightness_step_down"end
elseif a==3 or a==7 then
e="brightness_stop"end
elseif c==u.CLUSTER_COLOR_CONTROL then
if a==6 then
e="move_to_hue_and_saturation"elseif a==7 then
e="color_move"elseif a==1 then
local k=n(b,"move_mode","movemode","mode")if k==0 or k=="stop"then
e="hue_stop"elseif k==1 or k=="up"then
e="hue_move"elseif k==3 or k=="down"then
e="hue_down"end
elseif a==71 then
e="hue_stop"elseif a==10 then
e="color_temperature_move"elseif a==75 then
local k=n(b,"move_mode","movemode","mode")if k==0 or k=="stop"then
e="color_temperature_stop"elseif k==3 or k=="down"then
e="color_temperature_move_down"elseif k==1 or k=="up"then
e="color_temperature_move_up"end
elseif a==76 then
local v=n(b,"step_mode","stepmode","mode")if v==3 or v=="down"then
e="color_temperature_step_down"elseif v==1 or v=="up"then
e="color_temperature_step_up"end
end
elseif c==ah then
local E=n(b,"sceneid","scene_id")if a==0 then
e=E~=nil and("add_"..tostring(E))or"add"elseif a==2 then
e=E~=nil and("remove_"..tostring(E))or"remove"elseif a==3 then
e="remove_all"elseif a==4 then
e=E~=nil and("store_"..tostring(E))or"store"elseif a==5 then
e=E~=nil and("recall_"..tostring(E))or"recall"end
end
if type(e)~=F then
return false
end
local g="main"return M(d,i,b,e,g)
end
local function Y(ak,c,a)
if c==nil or a==nil then
return false
end
ak[c]=ak[c]or{}if ak[c][a]then
return false
end
ak[c][a]=true
return true
end
function r(d,b,a)
if type(d)~=h or type(b)~=h then
return false
end
local p=b.body and b.body.zcl_header or nil
local m=p and p.frame_ctrl or nil
if m~=nil and type(m.is_disable_default_response_set)==o and m:is_disable_default_response_set()then
return false
end
local G=Q(b)if G~=nil and G>=65528 then
return false
end
local c,aL,j,aJ=b.address_header and b.address_header.cluster and b.address_header.cluster.value or nil,b.address_header and b.address_header.src_addr and b.address_header.src_addr.value or nil,b.address_header and b.address_header.src_endpoint and b.address_header.src_endpoint.value or nil,b.address_header and b.address_header.dest_endpoint and b.address_header.dest_endpoint.value or H.HUB.ENDPOINT



if c==nil or aL==nil or j==nil then
return false
end
local z=aS(16)if m~=nil and type(m.get_direction)==o and m:get_direction()==0 then
z:set_direction()end
if m~=nil and type(m.is_mfg_specific_set)==o and m:is_mfg_specific_set()then
z:set_mfg_specific()end
local aD={cmd=aR.ZCLCommandId(Z.DEFAULT_RESPONSE_ID),frame_ctrl=z,seqno=p and p.seqno or nil}if p and p.mfg_code~=nil then
aD.mfg_code=p.mfg_code
end
local aZ=Z.DefaultResponse(a,aT.SUCCESS)d:send(aK.ZigbeeMessageTx{address_header=aK.AddressHeader(H.HUB.ADDR,aJ,aL,j,H.HA_PROFILE_ID,c),body=as.ZclMessageBody{zcl_header=as.ZclHeader(aD),zcl_body=aZ}})return true
end
u.send_default_response=r
local function V(l)
if type(l)==h and(l.raw_value~=nil or
l.typed_value~=nil or
l.attribute_id~=nil)then
return l
end
local K=type(l)==h and l.value or l
return{raw_value=K,typed_value=l}
end
local function I(d,s,c,a,b)
local j,ab,J,at,aW=t(b),aw(b),{},false,u.build_mapping_index(s)
if aW==nil then
return at
end
local am=aW.by_cluster_attribute[c]if am==nil then
return at
end
local aQ={}for _,ar in pairs(am)do
for _,y in ipairs(u.collect_matching_entries(ar,d,{zb_rx=b,endpoint=j,src_endpoint=j,command_id=a,mfg_code=ab}))do
if not aQ[y]then
aQ[y]=true
local aa=u.mapping_meta(y)if aa~=nil and aa.command_id==a and aa.command_extractor~=nil then
local l=V(aa.command_extractor(b,d,y))local A=l.attribute_id or y.attribute_id
if A~=nil and J[A]==nil then
J[A]=l
end
end
end
end
end
for aI,l in pairs(J)do
if u.apply_attribute(d,s,c,aI,l.raw_value,{zb_rx=b,endpoint=j,src_endpoint=j,command_id=a,mfg_code=ab,typed_value=l.typed_value})then
at=true
end
end
return at
end
function u.register_cluster_command_handler(c,a,X)
if c==nil or a==nil or type(X)~=o then
bb.warn(string.format("skip invalid zcl cluster command handler registration cluster=%s command=%s handler=%s",tostring(c),tostring(a),type(X)))return nil
end
x[c]=x[c]or{}x[c][a]=X
return X
end
function u.register_cluster_commands_from_mappings(s)
if type(s)~=h then
return s
end
for _,y in ipairs(s)do
if type(y)==h then
local aa=u.mapping_meta(y)if aa~=nil and aa.cluster_id~=nil and aa.command_id~=nil and aa.command_extractor~=nil then
Y(B,aa.cluster_id,aa.command_id)end
end
end
return s
end
function u.build_zigbee_cluster_handlers(T)
local q={}for c,aM in pairs(B)do
q[c]=q[c]or{}for a,_ in pairs(aM)do
q[c][a]=function(_,d,b)
local i=T(d)if i==nil or i.zcl_clusters==nil then
return
end
return I(d,i.zcl_clusters,c,a,b)
end
end
end
for c,av in pairs(x)do
q[c]=q[c]or{}for a,X in pairs(av)do
q[c][a]=function(_,d,b)
local i=T(d)if i==nil or i.zcl_clusters==nil then
return
end
local ai
if B[c]~=nil and B[c][a]then
ai=function()
return I(d,i.zcl_clusters,c,a,b)
end
end
return au.dispatch(function()
return X(d,i,b)
end,ai)
end
end
end
return q
end
function u.build_zigbee_global_handlers(T)
return require"zcl_common.reporting".global_handlers(u,{[u.CLUSTER_ON_OFF]={
[11]=function(_,d,b)
local aD=b.body.zcl_header
local aG=aD.frame_ctrl
if aG:is_cluster_specific_set()or aG:is_mfg_specific_set()or aG:get_direction()~=1 then return end
local N=t(b)local J,az=aE.get(d,N),b.body.zcl_body
if J==nil or J.command~=az.cmd.value
or J.profile~=b.address_header.profile.value then return end
local i=T(d)local ax=i and i.zcl_clusters
local aN,aO={zb_rx=b,endpoint=N,src_endpoint=N,zcl_clusters=ax,command_result=true},false
for _,y in ipairs(u.find_mappings(ax,u.CLUSTER_ON_OFF,u.ATTR_ON_OFF,d,aN))do
if y==J.mapping then aO=true;break end
end
aE.clear(d,N)if not aO or az.status.value~=aT.SUCCESS then return end
u.apply_attribute(d,ax,u.CLUSTER_ON_OFF,u.ATTR_ON_OFF,az.cmd.value==1,aN)
end
}})
end
u.register_cluster_command_handler(u.CLUSTER_IAS_ZONE,1,function(d,i,b)
local s=i and i.zcl_clusters or nil
if not u.has_cluster(s,u.CLUSTER_IAS_ZONE)then
return false
end
local j=t(b)if j==nil then
return false
end
if type(i.ias_zone_enroll_response)==o then
return i.ias_zone_enroll_response(d,b)~=false
end
local al=R.IASZone.server.commands.ZoneEnrollResponse(d,R.IASZone.types.EnrollResponseCode(0),0)d:send(al:to_endpoint(j))return true
end)
local function U(d,i,b)
local w=b and b.body and b.body.zcl_body or nil
local K
local j,aF,a=t(b),an(b),D(b)or 253
if type(w)==h then
if w.value~=nil then
K=w.value.value or w.value
elseif type(w.body_bytes)==F and #w.body_bytes>=1 then
K=string.byte(w.body_bytes,1)end
end
if type(i)==h and i.advanced_remote==true then
local aB=a==252 and{[0]="rotate_right",[1]="rotate_left"}or{[0]="single",[1]="double",[2]="hold"}local base_action=aB[K]if base_action~=nil then
local g,aq,e="main",j,base_action

e=aq~=nil and(tostring(aq).."_"..base_action)or base_action
P(d,i,g,e,aF)end
r(d,b,a)return true
end
local ap=({[0]=L.button.button.pushed{state_change=true},[1]=L.button.button.double{state_change=true},[2]=L.button.button.held{state_change=true}})[K]if ap==nil then
return false
end
local g="main"if not ac(d)and j~=nil and type(d.get_component_id_for_endpoint)==o then
local ay=d:get_component_id_for_endpoint(j)if type(ay)==F and ay~=""then
g=ay
end
end
if type(d.supports_capability_by_id)==o and not d:supports_capability_by_id(L.button.ID,g)then
g="main"end
d:emit_component_event({id=g},ap)ad.schedule_after_button(d)r(d,b,a)return true
end
for _,a in ipairs{253,252}do
u.register_cluster_command_handler(u.CLUSTER_ON_OFF,a,U)end
for _,a in ipairs{0,1,2,3,64}do
u.register_cluster_command_handler(u.CLUSTER_ON_OFF,a,f)end
for _,a in ipairs{0,1,2,3,4,5,6,7}do
u.register_cluster_command_handler(u.CLUSTER_LEVEL_CONTROL,a,f)end
for _,a in ipairs{0,1,2,3,5,6,7,10,67,68,71,75,76}do
u.register_cluster_command_handler(u.CLUSTER_COLOR_CONTROL,a,f)end
for _,a in ipairs{0,2,3,4,5}do
u.register_cluster_command_handler(ah,a,f)end
end
return O
