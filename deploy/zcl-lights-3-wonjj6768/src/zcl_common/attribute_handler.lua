local g,o,m="table","function","number"
local function y(n)
local x,af,v=require"runtime.battery_refresh",require"zcl_common.on_off_ack",require"runtime.standard_invalid"
function n.is_duplicate_attribute_event(b,k,a)
if type(k)~=g or k.state_change==true or type(b.get_latest_state)~=o then
return false
end
local G,A=type(k.capability)==g and k.capability.ID or nil,type(k.attribute)==g and k.attribute.NAME or nil

if G==nil or A==nil then
return false
end
local V=k.value
if type(V)~=g then
return false
end
local f=V.value
for aj in pairs(V)do
if aj~="value"and aj~="unit"then
return false
end
end
local E=type(f)if E~=m and E~="string"and E~="boolean"then
return false
end
local Y=a.component and a.component.id or"main"return b:get_latest_state(Y,G,A)==f
end
local function ac(f,R)
if f==nil or R==nil or R==1 then
return f
end
if type(f)==m and type(R)==m and R~=0 then
return f/R
end
return f
end
local function M(f,U,j,b,a,i)
if j.from_device~=nil then
return j.from_device(f,b,a,i)end
return U
end
local function T(j)
local F=j and j.attribute_def or nil
local W=F and F.base_type or nil
return type(W)==g and W.NAME or nil
end
local function H(q)
if type(q)~="string"then
return false
end
return q=="Boolean"or
q=="SemiPrecisionFloat"or
q=="SinglePrecisionFloat"or
q=="DoublePrecisionFloat"or
q=="TimeOfDay"or
q=="Date"or
q=="UtcTime"or
q=="IeeeAddress"or
q=="SecurityKey"or
q:match"^Uint%d+$"~=nil or
q:match"^Int%d+$"~=nil or
q:match"^Enum%d+$"~=nil or
q:match"String$"~=nil
end
local function r(c,j,a)
local z=a.typed_value
if z==nil or z==c or type(z)~=g then
return false
end
if j.prefer_typed_value then
return true
end
if not j.custom_from_device then
return false
end
local X=T(j)if X~=nil then
return not H(X)end
return type(c)~=m and type(c)~="boolean"and type(c)~="string"
end
local function S(c,j,b,a,i)
local u=n.scale_mapping_value and
n.scale_mapping_value(b,i,c,j,a)or
ac(c,j.scale)a.scaled_value=u
local N=r(c,j,a)and
a.typed_value or
u
return M(N,u,j,b,a,i)
end
local function O(b,k,a)
if k==nil then
return
end
x.maybe_schedule_after_event(b,k)if n.is_duplicate_attribute_event(b,k,a)then
return
end
if a.component~=nil and type(b.emit_component_event)==o then
b:emit_component_event(a.component,k)return
end
if a.endpoint~=nil and type(b.emit_event_for_endpoint)==o then
b:emit_event_for_endpoint(a.endpoint,k)return
end
b:emit_event(k)
end
local function ad(b,I,a)
if I==nil then
return
end
if type(I)==g and I[1]~=nil then
for _,k in ipairs(I)do
O(b,k,a)end
return
end
O(b,I,a)
end
local function w(p)
if type(p)~=g then
return nil
end
local ah=p.address_header and
p.address_header.src_endpoint and
p.address_header.src_endpoint.value or nil
return n.normalize_endpoint(ah)
end
local function L(p)
if type(p)~=g then
return nil
end
local s=p.body and p.body.zcl_header or nil
local D=s and s.frame_ctrl or nil
if D==nil or type(D.is_mfg_specific_set)~=o or not D:is_mfg_specific_set()then
return nil
end
local t=s.mfg_code and s.mfg_code.value or nil
return type(t)==m and t or nil
end
local function l(f)
if type(f)==g and f.value~=nil then
return f.value
end
return f
end
local function C(b,i,c,d)
if i==nil then
return nil
end
local j=n.mapping_meta(i)if j==nil or j.write_only then
return nil
end
local a=n.build_mapping_context(b,i,d,c)a.raw_value=c
a.typed_value=d and d.typed_value or c
local f
if a.command_result then
f=c
else
f=S(c,j,b,a,i)end
if f==nil then
return nil
end
a.value=f
if n.handle_metering_value~=nil then
n.handle_metering_value(b,i,f,j,a)end
if n.handle_switch_state~=nil and j.cluster_id==n.CLUSTER_ON_OFF and j.attribute_id==n.ATTR_ON_OFF then
n.handle_switch_state(b,a.zcl_clusters or nil,f)end
if j.handler~=nil then
j.handler(b,f,a,i)end
if j.emit~=nil then
ad(b,j.emit(b,f,a,i),a)end
return f
end
function n.apply_attribute(b,ab,h,e,c,d)
local ai=d and d.typed_value
if not(d and d.mfg_code)then
local Z=type(ai)==g and ai.ID
if v.value(h,e,Z,l(c))then return false end
if not Z and((h==1026 and e==0 and c==-32768)or(h==1 and(e==32 or e==33)and c==255))then return false end
end
local B=d or{}local aa=n.find_mappings(ab,h,e,b,B)if aa[1]==nil then
return false
end
local K=false
for _,i in ipairs(aa)do
if C(b,i,c,B)~=nil then
K=true
end
end
if K and B.zb_rx~=nil and h==n.CLUSTER_ON_OFF and e==n.ATTR_ON_OFF then
af.clear(b,B.endpoint or B.src_endpoint)end
if K and h==1 and(e==32 or e==33)then
x.note_report(b)end
return K
end
function n.build_zigbee_attr_handlers(ae)
local function P(h,e)
return function(_,b,f,ag)
local Q=ae(b)if Q and Q.zcl_clusters then
local J,t,c=w(ag),L(ag),l(f)if not t and v.value(h,e,type(f)==g and f.ID,c)then return end
local d={cluster_id=h,attribute_id=e,zb_rx=ag,src_endpoint=J,endpoint=J,mfg_code=t,typed_value=f,zcl_clusters=Q.zcl_clusters}n.handle_internal_attribute(b,h,e,f,d)n.apply_attribute(b,Q.zcl_clusters,h,e,c,d)end
end
end
return n.build_attribute_handlers(P)
end
end
return y
