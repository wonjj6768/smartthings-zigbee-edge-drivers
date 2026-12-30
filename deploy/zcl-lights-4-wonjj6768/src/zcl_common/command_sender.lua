local B,k,m,l="string","function","number","table"
local function ap(j)
local r,A=require"zcl_common.attribute_reader"(j)local as,t,aG,F,U,aw,aP,aF,ao,ax,Z,H=require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"st.zigbee.messages",require"st.zigbee.constants",require"st.zigbee.zcl.clusters",require"st.zigbee.zcl",require"st.zigbee.zcl.frame_ctrl",require"st.zigbee.generic_body",require"log",require"zcl_common.on_off_ack","__default",{}
local function v(
b,h,s,L,f,K,E,z)local R=aP(0)R:set_cluster_specific()if K=="client"then
R:set_direction_client()end
if E~=nil then
R:set_mfg_specific()end
if z then
R:set_disable_default_response()end
local az={cmd=t.ZCLCommandId(s),frame_ctrl=R}if E~=nil then
az.mfg_code=t.Uint16(E)end
return r(b,aG.ZigbeeMessageTx{address_header=aG.AddressHeader(F.HUB.ADDR,F.HUB.ENDPOINT,b:get_short_address(),b:get_endpoint(h),F.HA_PROFILE_ID,h),body=aw.ZclMessageBody{zcl_header=aw.ZclHeader(az),zcl_body=aF.GenericBody(L or"")}},f)
end
local function p(b,h,s,L,f,K)
return v(b,h,s,L,f,K,nil)
end
local function N(b,h,s,E,L,f,K)
return v(b,h,s,L,f,K,E)
end
local function T(b,h,w,value,i,f)
return r(b,as.write_attribute(b,t.ClusterId(h),t.AttributeId(w),i(value)),f)
end
local function I(b,h,w,E,value,i,f)
return r(b,as.write_manufacturer_specific_attribute(b,h,w,E,i,value),f)
end
local function y(b,n,value,f)
return r(b,n:write(b,n(value)),f)
end
local function u(value,aR,aQ)
return math.max(aR,math.min(aQ,math.floor(value)))
end
local function encode_uint16_le(value)
return string.char(value&255)..string.char((value&65280)>>8)
end
local function W(c,i,d)
if type(c)~=m or type(i)~=l then
return c
end
local aW={Uint8={0,255},Uint16={0,65535},Uint24={0,0xFFFFFF},Uint32={0,0xFFFFFFFF},Int8={-128,127},Int16={-32768,32767},Int24={-8388608,8388607},Int32={-0x80000000,0x7FFFFFFF},Enum8={0,255}}local aN=aW[i.NAME]if aN==nil then
return c
end
local aA=math.max(aN[1],math.min(aN[2],math.floor(c+0.5)))if aA~=c then
ao.warn(string.format("ZCL write value clamped for cluster 0x%04X attribute 0x%04X name '%s': %s -> %s",d and d.cluster_id or 0,d and d.attribute_id or 0,tostring(d and d.name or"unknown"),tostring(c),tostring(aA)))end
return aA
end
local function ai(i)
return type(i)==l and i.NAME or nil
end
local function G(i)
local at=ai(i)if type(at)~=B then
return false
end
return at:match"^Uint"~=nil or at:match"^Int"~=nil or at:match"^Enum"~=nil
end
local function M(d)
if type(d)~=l then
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
if type(d.attribute_id)==m and d.attribute_id>=32768 then
return true
end
return false
end
local function au(d,aE)
if d.write_type~=nil then
return d.write_type
end
if d.attribute_def~=nil and d.attribute_def.base_type~=nil then
return d.attribute_def.base_type
end
if type(aE)=="boolean"then
return t.Boolean
end
return nil
end
local function al(b,e,value,a,d)
local c=value
if d.to_device~=nil then
c=d.to_device(value,b,a,e)end
if type(c)==B and type(e)==l then
local x=type(e.converter)==l and e.converter or nil
local aa=x and type(x.to)==k and x.to or nil
if aa~=nil then
local ad=aa(c,b,a,e)if ad~=nil then
c=ad
end
end
end
if c==nil then
return nil
end
if type(c)==m and type(d.scale)==m and d.scale~=0 and d.scale~=1 then
c=c*d.scale
end
return c
end
local function X(b,c,e,a,d)
local i=d and d.write_type or nil
local aD=ai(i)if aD==nil or not tostring(aD):match"^Enum"then
return c
end
if type(c)==m then
return c
end
local ag,x=type(a)==l and a.raw_value or c,type(e)==l and type(e.converter)==l and e.converter or nil

local J=x and type(x.to)==k and x.to or nil
if J~=nil then
local aC=J(ag,b,a,e)if type(aC)==m then
return aC
end
end
local aL=tonumber(c)if type(aL)==m then
return aL
end
ao.warn(string.format("ZCL enum write conversion failed for cluster 0x%04X attribute 0x%04X name '%s': raw=%s encoded=%s",d and d.cluster_id or 0,d and d.attribute_id or 0,tostring(d and d.name or"unknown"),tostring(ag),tostring(c)))return nil
end
local function Y(b,e,a,d,c)
if type(e)~=l then
return c
end
local x=type(e.converter)==l and e.converter or nil
local J=x and type(x.to)==k and x.to or nil
if J==nil then
return c
end
local ag=type(a)==l and a.raw_value or c
local aM=J(ag,b,a,e)if aM~=nil then
return aM
end
return c
end
local function o(b,e,value,a)
local d=j.mapping_meta(e)if d==nil then
return nil
end
local c=value
if d.to_device~=nil then
c=d.to_device(value,b,a,e)end
return c
end
local function aj(c)
if c==nil then
return{}end
if type(c)==l and c[1]~=nil then
return c
end
return{c}
end
local function am(b,e,value,ac)
local d=j.mapping_meta(e)if d==nil or d.tx_command_id==nil or d.cluster_id==nil then
return false
end
local a=A(b,e,ac,value)local c=o(b,e,value,a)if d.to_device~=nil and c==nil then
return false
end
local C
if d.tx_command_direction=="client"then
C=j.get_generated_client_command and
j.get_generated_client_command(d.cluster_id,d.tx_command_id)or nil
else
C=j.get_generated_server_command and
j.get_generated_server_command(d.cluster_id,d.tx_command_id)or nil
end
if C~=nil and type(c)~=B then
return r(b,C(b,table.unpack(aj(c))),a.endpoint)end
if type(c)~=B and c~=nil then
ao.warn(string.format("ZCL generic command fallback requires string payload for cluster 0x%04X command 0x%02X name '%s'",d.cluster_id,d.tx_command_id,tostring(d.name)))return false
end
if d.mfg_code~=nil then
return N(b,d.cluster_id,d.tx_command_id,d.mfg_code,c or"",a.endpoint,d.tx_command_direction)end
return p(b,d.cluster_id,d.tx_command_id,c or"",a.endpoint,d.tx_command_direction)
end
local function ar(b,e,value,ac)
local d=j.mapping_meta(e)if d==nil then
return false
end
local a=A(b,e,ac,value)a.raw_value=value
local c=al(b,e,value,a,d)if c==nil then
return false
end
local i=au(d,c)if i==nil then
ao.warn(string.format("ZCL write requires explicit write_type/data_type for cluster 0x%04X attribute 0x%04X name '%s'",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name)))return false
end
if type(c)~=m then
c=Y(b,e,a,d,c)end
c=X(b,c,e,a,d)if c==nil then
return false
end
if type(c)==m and G(i)then
c=math.floor(c+0.5)end
if type(c)==B and G(i)then
ao.warn(string.format("ZCL write aborted because encoded value is still non-numeric for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(c)))return false
end
c=W(c,i,d)a.encoded_value=c
if d.mfg_code~=nil then
local ok,ab=pcall(I,b,d.cluster_id,d.attribute_id,d.mfg_code,c,i,a.endpoint)if ok then
return ab
end
ao.error(string.format("ZCL manufacturer write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(ab)))return false
end
if not M(d)and d.attribute_def~=nil and type(d.attribute_def.write)==k then
local ok,ab=pcall(y,b,d.attribute_def,c,a.endpoint)if ok then
return ab
end
ao.error(string.format("ZCL generated write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(ab)))return false
end
local ok,ab=pcall(T,b,d.cluster_id,d.attribute_id,c,i,a.endpoint)if ok then
return ab
end
ao.error(string.format("ZCL write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(ab)))return false
end
local function D(b,aX)
if type(b)~=l or
type(b.get_profile_id)~=k or
b:get_profile_id()~=F.ZLL_PROFILE_ID or
type(b.thread)~=l or
type(b.thread.call_with_delay)~=k or
type(b.refresh)~=k then
return
end
b.thread:call_with_delay(2,function()
b:refresh()
end,aX)
end
local function aJ(b,ak,a)
local Q=type(a)==l and a.component_id or nil
local f=type(a)==l and a.endpoint or nil
local O=ak and
U.OnOff.server.commands.On(b)or
U.OnOff.server.commands.Off(b)if type(Q)==B and Q~=""and type(b.send_to_component)==k then
local aH=type(O.to_component)==k and O:to_component(b,Q)or O
ax.remember(b,ak,a,aH)b:send_to_component(Q,O)D(b,ak and"on delayed read"or"off delayed read")return true
end
local aH=f~=nil and type(O.to_endpoint)==k and O:to_endpoint(f)or O
ax.remember(b,ak,a,aH)if r(b,O,f)then
D(b,ak and"on delayed read"or"off delayed read")return true
end
return p(b,j.CLUSTER_ON_OFF,ak and 1 or 0,"",f)
end
local function aO(b,aT,ah,f)
local q=j.get_generated_server_command and
j.get_generated_server_command(j.CLUSTER_LEVEL_CONTROL,4)or nil
if q~=nil then
return r(b,q(b,t.Uint8(u(aT,0,254)),t.Uint16(u(ah or 0,0,65535)),0,0),f)end
local L=string.char(u(aT,0,254))..encode_uint16_le(u(ah or 0,0,65535))return p(b,j.CLUSTER_LEVEL_CONTROL,4,L,f)
end
local function aq(b,S,f)
local q=j.get_generated_server_command and
j.get_generated_server_command(j.CLUSTER_WINDOW_COVERING,5)or nil
if q~=nil then
return r(b,q(b,t.Uint8(u(S,0,100))),f)end
return p(b,j.CLUSTER_WINDOW_COVERING,5,string.char(u(S,0,100)),f)
end
local function ay(b,S,f)
local q=j.get_generated_server_command and
j.get_generated_server_command(j.CLUSTER_WINDOW_COVERING,8)or nil
if q~=nil then
return r(b,q(b,t.Uint8(u(S,0,100))),f)end
return p(b,j.CLUSTER_WINDOW_COVERING,8,string.char(u(S,0,100)),f)
end
local function av(b,aK,f)
local aI={open=0,close=1,stop=2}local s=aI[aK]if s==nil then
ao.warn(string.format("ZCL unknown cover command: %s",tostring(aK)))return false
end
local q=j.get_generated_server_command and
j.get_generated_server_command(j.CLUSTER_WINDOW_COVERING,s)or nil
if q~=nil then
return r(b,q(b),f)end
return p(b,j.CLUSTER_WINDOW_COVERING,s,"",f)
end
function j.send_raw_cluster_command(
b,h,s,L,f,K,E,z)return v(b,h,s,L,f,K,E,z)
end
local function ae(b,V,f)
local n=j.get_generated_attribute and
j.get_generated_attribute(j.CLUSTER_THERMOSTAT,j.ATTR_OCCUPIED_HEATING_SETPOINT)or nil
if n~=nil and type(n.write)==k then
return y(b,n,math.floor(V*100),f)end
return T(b,j.CLUSTER_THERMOSTAT,j.ATTR_OCCUPIED_HEATING_SETPOINT,math.floor(V*100),t.Int16,f)
end
local function an(b,aU,f)
local n=j.get_generated_attribute and
j.get_generated_attribute(j.CLUSTER_THERMOSTAT,j.ATTR_SYSTEM_MODE)or nil
if n~=nil and type(n.write)==k then
return y(b,n,aU,f)end
return T(b,j.CLUSTER_THERMOSTAT,j.ATTR_SYSTEM_MODE,aU,t.Enum8,f)
end
function j.register_sender(h,w,af)
if h==nil or type(af)~=k then
ao.warn(string.format("skip invalid zcl sender registration cluster=%s attribute=%s sender=%s",tostring(h),tostring(w),type(af)))return nil
end
H[h]=H[h]or{}H[h][w or Z]=af
return af
end
function j.get_sender(h,w)
local P=H[h]if P==nil then
return nil
end
return P[w]or P[Z]
end
local function aB(e)
return j.get_sender(e.cluster_id,e.attribute_id)
end
j.register_sender(j.CLUSTER_ON_OFF,j.ATTR_ON_OFF,function(b,e,value,a)
return aJ(b,value==true or value=="on"or value=="open",a)
end)
j.register_sender(j.CLUSTER_LEVEL_CONTROL,j.ATTR_LEVEL_CURRENT_LEVEL,function(b,e,value,a)
local c=o(b,e,value,a)if type(c)~=m then
return false
end
return aO(b,c,a.transition_time,a.endpoint)
end)
j.register_sender(j.CLUSTER_WINDOW_COVERING,nil,function(b,e,value,a)
if type(value)==B then
return av(b,value,a.endpoint)end
local c=o(b,e,value,a)if type(c)==m then
return aq(b,c,a.endpoint)end
return false
end)
j.register_sender(j.CLUSTER_WINDOW_COVERING,j.ATTR_CURRENT_POSITION_TILT_PERCENTAGE,function(b,e,value,a)
local c=o(b,e,value,a)if type(c)==m then
return ay(b,c,a.endpoint)end
return false
end)
j.register_sender(j.CLUSTER_THERMOSTAT,j.ATTR_OCCUPIED_HEATING_SETPOINT,function(b,e,value,a)
local c=o(b,e,value,a)if type(c)~=m then
return false
end
return ae(b,c,a.endpoint)
end)
j.register_sender(j.CLUSTER_THERMOSTAT,j.ATTR_SYSTEM_MODE,function(b,e,value,a)
local c=o(b,e,value,a)if c==nil then
return false
end
return an(b,c,a.endpoint)
end)
function j.send_named_command(b,U,at,value,ac)
local e=j.find_mapping_by_name(U,at,b,ac)if e==nil then
return false
end
local d=j.mapping_meta(e)if d==nil then
return false
end
if d.read_only then
ao.warn(string.format("ZCL send_named_command: mapping '%s' is read-only",tostring(at)))return false
end
local a=j.build_mapping_context(b,e,ac,value)a.raw_value=value
if d.sender~=nil then
return d.sender(b,e,value,a)~=false
end
local af=aB(e)if af~=nil then
return af(b,e,value,a)end
if d.tx_command_id~=nil then
return am(b,e,value,a)end
if d.cluster_id==nil or d.attribute_id==nil then
return false
end
if ar(b,e,value,a)then
return true
end
ao.warn(string.format("ZCL send_named_command: no sender for cluster 0x%04X attribute 0x%04X name '%s'",d.cluster_id,d.attribute_id,tostring(at)))return false
end
end
return ap
