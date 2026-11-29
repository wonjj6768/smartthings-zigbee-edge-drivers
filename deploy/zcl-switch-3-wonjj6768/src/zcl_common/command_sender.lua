local function ai(k)
local s,t=require"zcl_common.attribute_reader"(k)local ak,o,ay,z,O,ao,aF,ax,al,aq,T,B=require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"st.zigbee.messages",require"st.zigbee.constants",require"st.zigbee.zcl.clusters",require"st.zigbee.zcl",require"st.zigbee.zcl.frame_ctrl",require"st.zigbee.generic_body",require"log",require"zcl_common.on_off_ack","__default",{}
local function l(
b,g,w,F,f,E,x,r)local M=aF(0)M:set_cluster_specific()if E=="client"then
M:set_direction_client()end
if x~=nil then
M:set_mfg_specific()end
if r then
M:set_disable_default_response()end
local ar={cmd=o.ZCLCommandId(w),frame_ctrl=M}if x~=nil then
ar.mfg_code=o.Uint16(x)end
return s(b,ay.ZigbeeMessageTx{address_header=ay.AddressHeader(z.HUB.ADDR,z.HUB.ENDPOINT,b:get_short_address(),b:get_endpoint(g),z.HA_PROFILE_ID,g),body=ao.ZclMessageBody{zcl_header=ao.ZclHeader(ar),zcl_body=ax.GenericBody(F or"")}},f)
end
local function y(b,g,w,F,f,E)
return l(b,g,w,F,f,E,nil)
end
local function H(b,g,w,x,F,f,E)
return l(b,g,w,F,f,E,x)
end
local function N(b,g,m,value,h,f)
return s(b,ak.write_attribute(b,o.ClusterId(g),o.AttributeId(m),h(value)),f)
end
local function C(b,g,m,x,value,h,f)
return s(b,ak.write_manufacturer_specific_attribute(b,g,m,x,h,value),f)
end
local function q(b,j,value,f)
return s(b,j:write(b,j(value)),f)
end
local function I(value,aH,aG)
return math.max(aH,math.min(aG,math.floor(value)))
end
local function encode_uint16_le(value)
return string.char(value&255)..string.char((value&65280)>>8)
end
local function Q(c,h,d)
if type(c)~="number"or type(h)~="table"then
return c
end
local aM={Uint8={0,255},Uint16={0,65535},Uint24={0,0xFFFFFF},Uint32={0,0xFFFFFFFF},Int8={-128,127},Int16={-32768,32767},Int24={-8388608,8388607},Int32={-0x80000000,0x7FFFFFFF},Enum8={0,255}}local aD=aM[h.NAME]if aD==nil then
return c
end
local as=math.max(aD[1],math.min(aD[2],math.floor(c+0.5)))if as~=c then
al.warn(string.format("ZCL write value clamped for cluster 0x%04X attribute 0x%04X name '%s': %s -> %s",d and d.cluster_id or 0,d and d.attribute_id or 0,tostring(d and d.name or"unknown"),tostring(c),tostring(as)))end
return as
end
local function ac(h)
return type(h)=="table"and h.NAME or nil
end
local function A(h)
local am=ac(h)if type(am)~="string"then
return false
end
return am:match"^Uint"~=nil or am:match"^Int"~=nil or am:match"^Enum"~=nil
end
local function G(d)
if type(d)~="table"then
return false
end
if d.prefer_plain_attribute_write==true then
return true
end
if d.attribute_def~=nil and d.attribute_def.cluster~=nil then
return true
end
if d.mfg_code~=nil then
return true
end
if type(d.attribute_id)=="number"and d.attribute_id>=32768 then
return true
end
return false
end
local function an(d,aw)
if d.write_type~=nil then
return d.write_type
end
if d.attribute_def~=nil and d.attribute_def.base_type~=nil then
return d.attribute_def.base_type
end
if type(aw)=="boolean"then
return o.Boolean
end
return nil
end
local function af(b,e,value,a,d)
local c=value
if d.to_device~=nil then
c=d.to_device(value,b,a,e)end
if type(c)=="string"and type(e)=="table"then
local n=type(e.converter)=="table"and e.converter or nil
local U=n and type(n.to)=="function"and n.to or nil
if U~=nil then
local X=U(c,b,a,e)if X~=nil then
c=X
end
end
end
if c==nil then
return nil
end
if type(c)=="number"and type(d.scale)=="number"and d.scale~=0 and d.scale~=1 then
c=c*d.scale
end
return c
end
local function R(b,c,e,a,d)
local h=d and d.write_type or nil
local av=ac(h)if av==nil or not tostring(av):match"^Enum"then
return c
end
if type(c)=="number"then
return c
end
local aa,n=type(a)=="table"and a.raw_value or c,type(e)=="table"and type(e.converter)=="table"and e.converter or nil

local D=n and type(n.to)=="function"and n.to or nil
if D~=nil then
local au=D(aa,b,a,e)if type(au)=="number"then
return au
end
end
local aB=tonumber(c)if type(aB)=="number"then
return aB
end
al.warn(string.format("ZCL enum write conversion failed for cluster 0x%04X attribute 0x%04X name '%s': raw=%s encoded=%s",d and d.cluster_id or 0,d and d.attribute_id or 0,tostring(d and d.name or"unknown"),tostring(aa),tostring(c)))return nil
end
local function S(b,e,a,d,c)
if type(e)~="table"then
return c
end
local n=type(e.converter)=="table"and e.converter or nil
local D=n and type(n.to)=="function"and n.to or nil
if D==nil then
return c
end
local aa=type(a)=="table"and a.raw_value or c
local aC=D(aa,b,a,e)if aC~=nil then
return aC
end
return c
end
local function p(b,e,value,a)
local d=k.mapping_meta(e)if d==nil then
return nil
end
local c=value
if d.to_device~=nil then
c=d.to_device(value,b,a,e)end
return c
end
local function ad(c)
if c==nil then
return{}end
if type(c)=="table"and c[1]~=nil then
return c
end
return{c}
end
local function ag(b,e,value,W)
local d=k.mapping_meta(e)if d==nil or d.tx_command_id==nil or d.cluster_id==nil then
return false
end
local a=t(b,e,W,value)local c=p(b,e,value,a)if d.to_device~=nil and c==nil then
return false
end
local u
if d.tx_command_direction=="client"then
u=k.get_generated_client_command and
k.get_generated_client_command(d.cluster_id,d.tx_command_id)or nil
else
u=k.get_generated_server_command and
k.get_generated_server_command(d.cluster_id,d.tx_command_id)or nil
end
if u~=nil and type(c)~="string"then
return s(b,u(b,table.unpack(ad(c))),a.endpoint)end
if type(c)~="string"and c~=nil then
al.warn(string.format("ZCL generic command fallback requires string payload for cluster 0x%04X command 0x%02X name '%s'",d.cluster_id,d.tx_command_id,tostring(d.name)))return false
end
if d.mfg_code~=nil then
return H(b,d.cluster_id,d.tx_command_id,d.mfg_code,c or"",a.endpoint,d.tx_command_direction)end
return y(b,d.cluster_id,d.tx_command_id,c or"",a.endpoint,d.tx_command_direction)
end
local function aj(b,e,value,W)
local d=k.mapping_meta(e)if d==nil then
return false
end
local a=t(b,e,W,value)a.raw_value=value
local c=af(b,e,value,a,d)if c==nil then
return false
end
local h=an(d,c)if h==nil then
al.warn(string.format("ZCL write requires explicit write_type/data_type for cluster 0x%04X attribute 0x%04X name '%s'",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name)))return false
end
if type(c)~="number"then
c=S(b,e,a,d,c)end
c=R(b,c,e,a,d)if c==nil then
return false
end
if type(c)=="number"and A(h)then
c=math.floor(c+0.5)end
if type(c)=="string"and A(h)then
al.warn(string.format("ZCL write aborted because encoded value is still non-numeric for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(c)))return false
end
c=Q(c,h,d)a.encoded_value=c
if d.mfg_code~=nil then
local ok,V=pcall(C,b,d.cluster_id,d.attribute_id,d.mfg_code,c,h,a.endpoint)if ok then
return V
end
al.error(string.format("ZCL manufacturer write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(V)))return false
end
if not G(d)and d.attribute_def~=nil and type(d.attribute_def.write)=="function"then
local ok,V=pcall(q,b,d.attribute_def,c,a.endpoint)if ok then
return V
end
al.error(string.format("ZCL generated write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(V)))return false
end
local ok,V=pcall(N,b,d.cluster_id,d.attribute_id,c,h,a.endpoint)if ok then
return V
end
al.error(string.format("ZCL write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(V)))return false
end
local function v(b,aN)
if type(b)~="table"or
type(b.get_profile_id)~="function"or
b:get_profile_id()~=z.ZLL_PROFILE_ID or
type(b.thread)~="table"or
type(b.thread.call_with_delay)~="function"or
type(b.refresh)~="function"then
return
end
b.thread:call_with_delay(2,function()
b:refresh()
end,aN)
end
local function aA(b,ae,a)
local L=type(a)=="table"and a.component_id or nil
local f=type(a)=="table"and a.endpoint or nil
local J=ae and
O.OnOff.server.commands.On(b)or
O.OnOff.server.commands.Off(b)if type(L)=="string"and L~=""and type(b.send_to_component)=="function"then
local az=type(J.to_component)=="function"and J:to_component(b,L)or J
aq.remember(b,ae,a,az)b:send_to_component(L,J)v(b,ae and"on delayed read"or"off delayed read")return true
end
local az=f~=nil and type(J.to_endpoint)=="function"and J:to_endpoint(f)or J
aq.remember(b,ae,a,az)if s(b,J,f)then
v(b,ae and"on delayed read"or"off delayed read")return true
end
return y(b,k.CLUSTER_ON_OFF,ae and 1 or 0,"",f)
end
local function aE(b,aJ,ab,f)
local ap=k.get_generated_server_command and
k.get_generated_server_command(k.CLUSTER_LEVEL_CONTROL,4)or nil
if ap~=nil then
return s(b,ap(b,o.Uint8(I(aJ,0,254)),o.Uint16(I(ab or 0,0,65535)),0,0),f)end
local F=string.char(I(aJ,0,254))..encode_uint16_le(I(ab or 0,0,65535))return y(b,k.CLUSTER_LEVEL_CONTROL,4,F,f)
end
function k.send_raw_cluster_command(
b,g,w,F,f,E,x,r)return l(b,g,w,F,f,E,x,r)
end
local function Y(b,P,f)
local j=k.get_generated_attribute and
k.get_generated_attribute(k.CLUSTER_THERMOSTAT,k.ATTR_OCCUPIED_HEATING_SETPOINT)or nil
if j~=nil and type(j.write)=="function"then
return q(b,j,math.floor(P*100),f)end
return N(b,k.CLUSTER_THERMOSTAT,k.ATTR_OCCUPIED_HEATING_SETPOINT,math.floor(P*100),o.Int16,f)
end
local function ah(b,aK,f)
local j=k.get_generated_attribute and
k.get_generated_attribute(k.CLUSTER_THERMOSTAT,k.ATTR_SYSTEM_MODE)or nil
if j~=nil and type(j.write)=="function"then
return q(b,j,aK,f)end
return N(b,k.CLUSTER_THERMOSTAT,k.ATTR_SYSTEM_MODE,aK,o.Enum8,f)
end
function k.register_sender(g,m,Z)
if g==nil or type(Z)~="function"then
al.warn(string.format("skip invalid zcl sender registration cluster=%s attribute=%s sender=%s",tostring(g),tostring(m),type(Z)))return nil
end
B[g]=B[g]or{}B[g][m or T]=Z
return Z
end
function k.get_sender(g,m)
local K=B[g]if K==nil then
return nil
end
return K[m]or K[T]
end
local function at(e)
return k.get_sender(e.cluster_id,e.attribute_id)
end
k.register_sender(k.CLUSTER_ON_OFF,k.ATTR_ON_OFF,function(b,e,value,a)
return aA(b,value==true or value=="on"or value=="open",a)
end)
k.register_sender(k.CLUSTER_LEVEL_CONTROL,k.ATTR_LEVEL_CURRENT_LEVEL,function(b,e,value,a)
local c=p(b,e,value,a)if type(c)~="number"then
return false
end
return aE(b,c,a.transition_time,a.endpoint)
end)
k.register_sender(k.CLUSTER_THERMOSTAT,k.ATTR_OCCUPIED_HEATING_SETPOINT,function(b,e,value,a)
local c=p(b,e,value,a)if type(c)~="number"then
return false
end
return Y(b,c,a.endpoint)
end)
k.register_sender(k.CLUSTER_THERMOSTAT,k.ATTR_SYSTEM_MODE,function(b,e,value,a)
local c=p(b,e,value,a)if c==nil then
return false
end
return ah(b,c,a.endpoint)
end)
function k.send_named_command(b,O,am,value,W)
local e=k.find_mapping_by_name(O,am,b,W)if e==nil then
return false
end
local d=k.mapping_meta(e)if d==nil then
return false
end
if d.read_only then
al.warn(string.format("ZCL send_named_command: mapping '%s' is read-only",tostring(am)))return false
end
local a=k.build_mapping_context(b,e,W,value)a.raw_value=value
if d.sender~=nil then
return d.sender(b,e,value,a)~=false
end
local Z=at(e)if Z~=nil then
return Z(b,e,value,a)end
if d.tx_command_id~=nil then
return ag(b,e,value,a)end
if d.cluster_id==nil or d.attribute_id==nil then
return false
end
if aj(b,e,value,a)then
return true
end
al.warn(string.format("ZCL send_named_command: no sender for cluster 0x%04X attribute 0x%04X name '%s'",d.cluster_id,d.attribute_id,tostring(am)))return false
end
end
return ai
