local E,j,n,k="string","function","number","table"
local function am(m)
local v,w=require"zcl_common.attribute_reader"(m)local ao,r,aC,C,S,as,aJ,aB,ap,au,X,F=require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"st.zigbee.messages",require"st.zigbee.constants",require"st.zigbee.zcl.clusters",require"st.zigbee.zcl",require"st.zigbee.zcl.frame_ctrl",require"st.zigbee.generic_body",require"log",require"zcl_common.on_off_ack","__default",{}
local function o(
b,g,z,J,f,I,A,u)local Q=aJ(0)Q:set_cluster_specific()if I=="client"then
Q:set_direction_client()end
if A~=nil then
Q:set_mfg_specific()end
if u then
Q:set_disable_default_response()end
local av={cmd=r.ZCLCommandId(z),frame_ctrl=Q}if A~=nil then
av.mfg_code=r.Uint16(A)end
return v(b,aC.ZigbeeMessageTx{address_header=aC.AddressHeader(C.HUB.ADDR,C.HUB.ENDPOINT,b:get_short_address(),b:get_endpoint(g),C.HA_PROFILE_ID,g),body=as.ZclMessageBody{zcl_header=as.ZclHeader(av),zcl_body=aB.GenericBody(J or"")}},f)
end
local function B(b,g,z,J,f,I)
return o(b,g,z,J,f,I,nil)
end
local function L(b,g,z,A,J,f,I)
return o(b,g,z,J,f,I,A)
end
local function R(b,g,p,value,h,f)
return v(b,ao.write_attribute(b,r.ClusterId(g),r.AttributeId(p),h(value)),f)
end
local function G(b,g,p,A,value,h,f)
return v(b,ao.write_manufacturer_specific_attribute(b,g,p,A,h,value),f)
end
local function t(b,l,value,f)
return v(b,l:write(b,l(value)),f)
end
local function M(value,aL,aK)
return math.max(aL,math.min(aK,math.floor(value)))
end
local function encode_uint16_le(value)
return string.char(value&255)..string.char((value&65280)>>8)
end
local function U(c,h,d)
if type(c)~=n or type(h)~=k then
return c
end
local aQ={Uint8={0,255},Uint16={0,65535},Uint24={0,0xFFFFFF},Uint32={0,0xFFFFFFFF},Int8={-128,127},Int16={-32768,32767},Int24={-8388608,8388607},Int32={-0x80000000,0x7FFFFFFF},Enum8={0,255}}local aH=aQ[h.NAME]if aH==nil then
return c
end
local aw=math.max(aH[1],math.min(aH[2],math.floor(c+0.5)))if aw~=c then
ap.warn(string.format("ZCL write value clamped for cluster 0x%04X attribute 0x%04X name '%s': %s -> %s",d and d.cluster_id or 0,d and d.attribute_id or 0,tostring(d and d.name or"unknown"),tostring(c),tostring(aw)))end
return aw
end
local function ag(h)
return type(h)==k and h.NAME or nil
end
local function D(h)
local aq=ag(h)if type(aq)~=E then
return false
end
return aq:match"^Uint"~=nil or aq:match"^Int"~=nil or aq:match"^Enum"~=nil
end
local function K(d)
if type(d)~=k then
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
if type(d.attribute_id)==n and d.attribute_id>=32768 then
return true
end
return false
end
local function ar(d,aA)
if d.write_type~=nil then
return d.write_type
end
if d.attribute_def~=nil and d.attribute_def.base_type~=nil then
return d.attribute_def.base_type
end
if type(aA)=="boolean"then
return r.Boolean
end
return nil
end
local function aj(b,e,value,a,d)
local c=value
if d.to_device~=nil then
c=d.to_device(value,b,a,e)end
if type(c)==E and type(e)==k then
local q=type(e.converter)==k and e.converter or nil
local Y=q and type(q.to)==j and q.to or nil
if Y~=nil then
local ab=Y(c,b,a,e)if ab~=nil then
c=ab
end
end
end
if c==nil then
return nil
end
if type(c)==n and type(d.scale)==n and d.scale~=0 and d.scale~=1 then
c=c*d.scale
end
return c
end
local function V(b,c,e,a,d)
local h=d and d.write_type or nil
local az=ag(h)if az==nil or not tostring(az):match"^Enum"then
return c
end
if type(c)==n then
return c
end
local ae,q=type(a)==k and a.raw_value or c,type(e)==k and type(e.converter)==k and e.converter or nil

local H=q and type(q.to)==j and q.to or nil
if H~=nil then
local ay=H(ae,b,a,e)if type(ay)==n then
return ay
end
end
local aF=tonumber(c)if type(aF)==n then
return aF
end
ap.warn(string.format("ZCL enum write conversion failed for cluster 0x%04X attribute 0x%04X name '%s': raw=%s encoded=%s",d and d.cluster_id or 0,d and d.attribute_id or 0,tostring(d and d.name or"unknown"),tostring(ae),tostring(c)))return nil
end
local function W(b,e,a,d,c)
if type(e)~=k then
return c
end
local q=type(e.converter)==k and e.converter or nil
local H=q and type(q.to)==j and q.to or nil
if H==nil then
return c
end
local ae=type(a)==k and a.raw_value or c
local aG=H(ae,b,a,e)if aG~=nil then
return aG
end
return c
end
local function s(b,e,value,a)
local d=m.mapping_meta(e)if d==nil then
return nil
end
local c=value
if d.to_device~=nil then
c=d.to_device(value,b,a,e)end
return c
end
local function ah(c)
if c==nil then
return{}end
if type(c)==k and c[1]~=nil then
return c
end
return{c}
end
local function ak(b,e,value,aa)
local d=m.mapping_meta(e)if d==nil or d.tx_command_id==nil or d.cluster_id==nil then
return false
end
local a=w(b,e,aa,value)local c=s(b,e,value,a)if d.to_device~=nil and c==nil then
return false
end
local x
if d.tx_command_direction=="client"then
x=m.get_generated_client_command and
m.get_generated_client_command(d.cluster_id,d.tx_command_id)or nil
else
x=m.get_generated_server_command and
m.get_generated_server_command(d.cluster_id,d.tx_command_id)or nil
end
if x~=nil and type(c)~=E then
return v(b,x(b,table.unpack(ah(c))),a.endpoint)end
if type(c)~=E and c~=nil then
ap.warn(string.format("ZCL generic command fallback requires string payload for cluster 0x%04X command 0x%02X name '%s'",d.cluster_id,d.tx_command_id,tostring(d.name)))return false
end
if d.mfg_code~=nil then
return L(b,d.cluster_id,d.tx_command_id,d.mfg_code,c or"",a.endpoint,d.tx_command_direction)end
return B(b,d.cluster_id,d.tx_command_id,c or"",a.endpoint,d.tx_command_direction)
end
local function an(b,e,value,aa)
local d=m.mapping_meta(e)if d==nil then
return false
end
local a=w(b,e,aa,value)a.raw_value=value
local c=aj(b,e,value,a,d)if c==nil then
return false
end
local h=ar(d,c)if h==nil then
ap.warn(string.format("ZCL write requires explicit write_type/data_type for cluster 0x%04X attribute 0x%04X name '%s'",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name)))return false
end
if type(c)~=n then
c=W(b,e,a,d,c)end
c=V(b,c,e,a,d)if c==nil then
return false
end
if type(c)==n and D(h)then
c=math.floor(c+0.5)end
if type(c)==E and D(h)then
ap.warn(string.format("ZCL write aborted because encoded value is still non-numeric for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(c)))return false
end
c=U(c,h,d)a.encoded_value=c
if d.mfg_code~=nil then
local ok,Z=pcall(G,b,d.cluster_id,d.attribute_id,d.mfg_code,c,h,a.endpoint)if ok then
return Z
end
ap.error(string.format("ZCL manufacturer write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(Z)))return false
end
if not K(d)and d.attribute_def~=nil and type(d.attribute_def.write)==j then
local ok,Z=pcall(t,b,d.attribute_def,c,a.endpoint)if ok then
return Z
end
ap.error(string.format("ZCL generated write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(Z)))return false
end
local ok,Z=pcall(R,b,d.cluster_id,d.attribute_id,c,h,a.endpoint)if ok then
return Z
end
ap.error(string.format("ZCL write failed for cluster 0x%04X attribute 0x%04X name '%s': %s",d.cluster_id or 0,d.attribute_id or 0,tostring(d.name),tostring(Z)))return false
end
local function y(b,aR)
if type(b)~=k or
type(b.get_profile_id)~=j or
b:get_profile_id()~=C.ZLL_PROFILE_ID or
type(b.thread)~=k or
type(b.thread.call_with_delay)~=j or
type(b.refresh)~=j then
return
end
b.thread:call_with_delay(2,function()
b:refresh()
end,aR)
end
local function aE(b,ai,a)
local P=type(a)==k and a.component_id or nil
local f=type(a)==k and a.endpoint or nil
local N=ai and
S.OnOff.server.commands.On(b)or
S.OnOff.server.commands.Off(b)if type(P)==E and P~=""and type(b.send_to_component)==j then
local aD=type(N.to_component)==j and N:to_component(b,P)or N
au.remember(b,ai,a,aD)b:send_to_component(P,N)y(b,ai and"on delayed read"or"off delayed read")return true
end
local aD=f~=nil and type(N.to_endpoint)==j and N:to_endpoint(f)or N
au.remember(b,ai,a,aD)if v(b,N,f)then
y(b,ai and"on delayed read"or"off delayed read")return true
end
return B(b,m.CLUSTER_ON_OFF,ai and 1 or 0,"",f)
end
local function aI(b,aN,af,f)
local at=m.get_generated_server_command and
m.get_generated_server_command(m.CLUSTER_LEVEL_CONTROL,4)or nil
if at~=nil then
return v(b,at(b,r.Uint8(M(aN,0,254)),r.Uint16(M(af or 0,0,65535)),0,0),f)end
local J=string.char(M(aN,0,254))..encode_uint16_le(M(af or 0,0,65535))return B(b,m.CLUSTER_LEVEL_CONTROL,4,J,f)
end
function m.send_raw_cluster_command(
b,g,z,J,f,I,A,u)return o(b,g,z,J,f,I,A,u)
end
local function ac(b,T,f)
local l=m.get_generated_attribute and
m.get_generated_attribute(m.CLUSTER_THERMOSTAT,m.ATTR_OCCUPIED_HEATING_SETPOINT)or nil
if l~=nil and type(l.write)==j then
return t(b,l,math.floor(T*100),f)end
return R(b,m.CLUSTER_THERMOSTAT,m.ATTR_OCCUPIED_HEATING_SETPOINT,math.floor(T*100),r.Int16,f)
end
local function al(b,aO,f)
local l=m.get_generated_attribute and
m.get_generated_attribute(m.CLUSTER_THERMOSTAT,m.ATTR_SYSTEM_MODE)or nil
if l~=nil and type(l.write)==j then
return t(b,l,aO,f)end
return R(b,m.CLUSTER_THERMOSTAT,m.ATTR_SYSTEM_MODE,aO,r.Enum8,f)
end
function m.register_sender(g,p,ad)
if g==nil or type(ad)~=j then
ap.warn(string.format("skip invalid zcl sender registration cluster=%s attribute=%s sender=%s",tostring(g),tostring(p),type(ad)))return nil
end
F[g]=F[g]or{}F[g][p or X]=ad
return ad
end
function m.get_sender(g,p)
local O=F[g]if O==nil then
return nil
end
return O[p]or O[X]
end
local function ax(e)
return m.get_sender(e.cluster_id,e.attribute_id)
end
m.register_sender(m.CLUSTER_ON_OFF,m.ATTR_ON_OFF,function(b,e,value,a)
return aE(b,value==true or value=="on"or value=="open",a)
end)
m.register_sender(m.CLUSTER_LEVEL_CONTROL,m.ATTR_LEVEL_CURRENT_LEVEL,function(b,e,value,a)
local c=s(b,e,value,a)if type(c)~=n then
return false
end
return aI(b,c,a.transition_time,a.endpoint)
end)
m.register_sender(m.CLUSTER_THERMOSTAT,m.ATTR_OCCUPIED_HEATING_SETPOINT,function(b,e,value,a)
local c=s(b,e,value,a)if type(c)~=n then
return false
end
return ac(b,c,a.endpoint)
end)
m.register_sender(m.CLUSTER_THERMOSTAT,m.ATTR_SYSTEM_MODE,function(b,e,value,a)
local c=s(b,e,value,a)if c==nil then
return false
end
return al(b,c,a.endpoint)
end)
function m.send_named_command(b,S,aq,value,aa)
local e=m.find_mapping_by_name(S,aq,b,aa)if e==nil then
return false
end
local d=m.mapping_meta(e)if d==nil then
return false
end
if d.read_only then
ap.warn(string.format("ZCL send_named_command: mapping '%s' is read-only",tostring(aq)))return false
end
local a=m.build_mapping_context(b,e,aa,value)a.raw_value=value
if d.sender~=nil then
return d.sender(b,e,value,a)~=false
end
local ad=ax(e)if ad~=nil then
return ad(b,e,value,a)end
if d.tx_command_id~=nil then
return ak(b,e,value,a)end
if d.cluster_id==nil or d.attribute_id==nil then
return false
end
if an(b,e,value,a)then
return true
end
ap.warn(string.format("ZCL send_named_command: no sender for cluster 0x%04X attribute 0x%04X name '%s'",d.cluster_id,d.attribute_id,tostring(aq)))return false
end
end
return am
