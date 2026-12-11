local k,q,l,h,s,i=require"contracts.helpers.third_reality_dual_codec",require"protocol.zcl",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"log",{}
function i.sender(g,a,c)
local b=q.mapping_meta(a,false)local m=b.to_device and b.to_device(c)or nil
if m==nil then
s.warn(string.format("Third Reality Dual %s EP%d rejected %s",b.name,b.endpoint,tostring(c)))return false
end
local n
if b.mfg_code~=nil then
n=h.write_manufacturer_specific_attribute(g,b.cluster_id,b.attribute_id,b.mfg_code,b.data_type,m)else
n=h.write_attribute(g,l.ClusterId(b.cluster_id),l.AttributeId(b.attribute_id),b.data_type(m))end
g:send(n:to_endpoint(b.endpoint))q.read_mapping(g,a)s.info(string.format("Third Reality Dual %s EP%d=%s; awaiting device readback",b.name,b.endpoint,tostring(c)))return true
end
function i.setting(d)
local a=q.cluster_attribute(d.cluster,d.attribute,{name=d.name,endpoint=d.endpoint,component=d.component,data_type=d.datatype,mfg_code=d.manufacturer,emit=d.emit,read_on_configure=true,suppress_optimistic_state=true,sender=i.sender})if d.lookup then
a.from_device=function(c)return k.enum_from_raw(c,d.lookup)end
a.to_device=function(c)return k.enum_to_raw(c,d.lookup)end
else
a.from_device=function(c)
return k.integer(c,d.state_minimum or d.minimum,d.state_maximum or d.maximum)
end
a.to_device=function(c)return k.integer(c,d.minimum,d.maximum)end
end
return a
end
function i.guard_mapping(a)
local b=q.mapping_meta(a,false)local o=b.from_device
a.from_device=function(c,g,e,r)
if e and e.zb_rx then
local f=type(e.typed_value)=="table"and e.typed_value.ID or nil
local p
for _,j in ipairs(e.zb_rx.body.zcl_body.attr_records or{})do
if j.attr_id.value==b.attribute_id then
f=j.data_type and j.data_type.value or f
p=j.status and j.status.value
break
end
end
if not k.accept_rx(b.data_type.ID,b.mfg_code,f,e.mfg_code,p)then return nil end
if e.endpoint~=nil and e.endpoint~=b.endpoint then return nil end
end
if o then return o(c,g,e,r)end
return c
end
return a
end
return i
