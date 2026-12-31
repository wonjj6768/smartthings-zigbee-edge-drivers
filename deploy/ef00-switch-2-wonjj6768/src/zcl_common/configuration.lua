local f,p="table","function"
local function B(i)
local F,v,N,z,m,J,o=require"st.zigbee.constants",require"st.zigbee.device_management",require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"zcl_common.reporting",0,{4,0,1,5,7,65534}

function i.attach_reporting_capabilities(L,S)
return m.attach(i,L,S)
end
function i.discard_unsupported_reporting(b)
return m.discard_unsupported(i,b)
end
function i.queue_reporting_defaults(b,Y,X)
return m.queue_defaults(i,b,Y,X)
end
function i.retry_reporting_on_rx(b,rx)
return m.on_rx(i,b,rx)
end
function i.bind_cluster(b,Q,V,l)
b:send(v.build_bind_request(b,Q,V,l))return true
end
function i.configure_reporting(b,r,l,w)
w=w or{}local e={cluster_id=r.cluster,attribute_id=r.attribute,data_type=r.data_type,endpoint=l,mfg_code=r.mfg_code,reporting_defaults={minimum_interval=r.minimum_interval,maximum_interval=r.maximum_interval,reportable_change=r.reportable_change,key=w.key}}if w.auto_endpoint then e.endpoint=nil end
local U,R=m.configuration(i,b,e)if w.defer_on_override and R then return false end
local n=v.attr_config(b,U or r):to_endpoint(l)if w.disable_default_response then n.body.zcl_header.frame_ctrl:set_disable_default_response()end
b:send(n)return true
end
local D=require"runtime.capability_support".is_callable
local function s(k,c)
if c==nil or(type(k)==f and k.is_discrete)then
return nil
end
if type(c)==p then
return c
end
if type(k)==f and type(c)==f and
c.ID==k.ID then
return c
end
if D(k)then
if k.ID==57 then
local W=require"st.buf".Reader
return k.deserialize(W(string.pack("<f",c)))end
return k(c)end
return c
end
local function t(d)
if d.physical_reportable_change~=nil then
return nil
end
local K=d.minimum_interval~=nil or
d.maximum_interval~=nil or
d.reportable_change~=nil
if not K or d.write_only then
return nil
end
if d.cluster_id==nil or d.attribute_id==nil or d.data_type==nil then
return nil
end
return{cluster=d.cluster_id,attribute=d.attribute_id,minimum_interval=d.minimum_interval or 0,maximum_interval=d.maximum_interval or 300,data_type=d.data_type,reportable_change=s(d.data_type,d.reportable_change),mfg_code=d.mfg_code}
end
function i.build_configured_attributes(a)
if type(a)~=f then
return{}end
local g,C={},{}for _,e in ipairs(a)do
if type(e)==f then
local d=i.mapping_meta(e)local u=d and t(d)or nil
if u~=nil then
local I=string.format("%04X:%04X",u.cluster,u.attribute)local q=C[I]if q==nil then
C[I]=#g+1
g[#g+1]=u
elseif g[q].mfg_code==nil and u.mfg_code~=nil then
g[q]=u
end
end
end
end
return g
end
function i.read_configured_attributes(b,a)
if type(a)~=f then
return false
end
local O,C=false,{}
for _,e in ipairs(a)do
if type(e)==f then
local d=i.mapping_meta(e)if d~=nil and d.read_on_configure and not d.write_only and d.name~="tuya_magic_packet"then
local j=i.build_mapping_context(b,e,nil)local I=string.format("%04X:%04X:%s:%s",d.cluster_id,d.attribute_id,tostring(j.endpoint),tostring(d.mfg_code))if not C[I]then
C[I]=true
i.read_mapping(b,e,j)O=true
end
end
end
end
return O
end
local function x(b,a)
if type(a)~=f then
return false
end
local O,C=false,{}
for _,e in ipairs(a)do
local d=type(e)==f and i.mapping_meta(e)or nil
if d~=nil and d.name=="tuya_magic_packet"then
local j=i.build_mapping_context(b,e,nil)local l=j and j.endpoint or nil
local I=tostring(l or"main")if not C[I]then
C[I]=true
local n=N.read_attribute(b,z.ClusterId(J),z.AttributeId(o[1]))n.body.zcl_body.attr_ids={}for _,M in ipairs(o)do
n.body.zcl_body.attr_ids[#n.body.zcl_body.attr_ids+1]=z.AttributeId(M)end
if l~=nil then n=n:to_endpoint(l)end
b:send(n)O=true
end
end
end
return O
end
function i.start_configuration(b,a)
if type(a)~=f then
return false
end
local h
for _,e in ipairs(a)do
if type(e)==f then
local d=i.mapping_meta(e)if d~=nil and d.cluster_id==i.CLUSTER_IAS_ZONE then
h=d.ias_configure_method or F.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE
break
end
end
end
if h~=nil and type(b.set_ias_zone_config_method)==p then
b:set_ias_zone_config_method(h)end
local A,g=m.groups(i,b,a),i.build_configured_attributes(a)if #g>0 and type(b.add_configured_attribute)==p then
for _,u in ipairs(g)do
if A[string.format("%04x:%04x",u.cluster,u.attribute)]then
b:remove_configured_attribute(u.cluster,u.attribute)else
b:add_configured_attribute(u)end
end
end
local H,G,E,y=x(b,a),i.read_metering_scalers and i.read_metering_scalers(b,a)or false,#g>0 or h~=nil,false


if E and type(b.configure)==p then
b:configure()y=true
end
m.send(i,b,a,A,true)local T,P=i.read_configured_attributes(b,a),i.start_runtime and i.start_runtime(b,a)or false
return y or H or G or T or P
end
end
return B
