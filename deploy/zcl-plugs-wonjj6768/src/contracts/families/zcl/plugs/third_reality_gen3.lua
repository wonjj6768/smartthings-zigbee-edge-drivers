local j,B,l,a,o,M=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"log"local u,D=l.definition_registry()local d,v=5127,"third_reality_gen3_"

local function q(g,m,b)
local e,s=j.mapping_meta(m,false),b
if e.to_device~=nil then s=e.to_device(b)end
if s==nil then return false end
local w
if e.mfg_code~=nil then
w=o.write_manufacturer_specific_attribute(g,e.cluster_id,e.attribute_id,e.mfg_code,e.data_type,s)else
w=o.write_attribute(g,a.ClusterId(e.cluster_id),a.AttributeId(e.attribute_id),e.data_type(s))end
g:send(w:to_endpoint(1))j.read_mapping(g,m)M.info(string.format("ThirdReality Gen3 %s=%s; awaiting device readback",e.name,tostring(b)))return true
end
local function f(suffix,n,k,i,p,C,t)
local A={}for L,N in pairs(C)do A[N]=L end
return j.cluster_attribute(k,i,{name=v..suffix,endpoint=1,data_type=p,mfg_code=t,emit=B[n](),read_on_configure=true,suppress_optimistic_state=true,sender=q,
from_device=function(b)return A[b]end,
to_device=function(b)return C[b]end
})
end
local function c(suffix,n,k,i,p,I,H)
local function F(b)
return type(b)=="number"and b%1==0 and b>=I and b<=H
end
return j.cluster_attribute(k,i,{name=v..suffix,endpoint=1,data_type=p,mfg_code=d,emit=B[n](),read_on_configure=true,suppress_optimistic_state=true,sender=q,
from_device=function(b)if F(b)then return b end end,
to_device=function(b)if F(b)then return b end end
})
end
local x={j.switch{endpoint=1,data_type=a.Boolean,minimum_interval=0,maximum_interval=65000,reportable_change=1,read_on_configure=true,suppress_optimistic_state=true},j.power{endpoint=1,scale=1,use_reported_unity_scaler=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,physical_reportable_change=5,read_on_configure=true},j.current{endpoint=1,scale=1,use_reported_unity_scaler=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,physical_reportable_change=0.05,read_on_configure=true},j.voltage{endpoint=1,scale=1,use_reported_unity_scaler=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,physical_reportable_change=5,read_on_configure=true},j.energy{endpoint=1,scale=1,use_reported_unity_scaler=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,physical_reportable_change=0.1,read_on_configure=true},j.cluster_attribute(2820,768,{name=v.."ac_frequency",endpoint=1,data_type=a.Uint16,metering_kind="frequency",scale=1,use_reported_unity_scaler=true,read_only=true,read_on_configure=true,minimum_interval=10,maximum_interval=65000,physical_reportable_change=1,emit=B.thirdPlugGen3Frequency()}),j.cluster_attribute(2820,1296,{name=v.."power_factor",endpoint=1,data_type=a.Int8,read_only=true,read_on_configure=true,minimum_interval=10,maximum_interval=65000,reportable_change=10,
from_device=function(b)if b>=-100 and b<=100 then return b end end,
emit=B.thirdPlugGen3PowerFactor()}),f("power_on_behavior","thirdPlugGen3PowerOnBehavior",6,16387,a.Enum8,{off=0,on=1,toggle=2,previous=255}),c("led_brightness","thirdPlugGen3LedBrightness",0,65281,a.Uint8,0,100),f("reset_total_energy","thirdPlugGen3EnergyReset",65283,0,a.Uint8,{Reset=1},d),f("metering_only_mode","thirdPlugGen3MeteringOnlyMode",65283,80,a.Uint8,{off=0,on=1},d),f("overload_protection","thirdPlugGen3OverloadProtection",65283,96,a.Uint8,{off=0,on=1},d),c("countdown_to_turn_off","thirdPlugGen3CountdownOff",65283,1,a.Uint16,0,65535),c("countdown_to_turn_on","thirdPlugGen3CountdownOn",65283,2,a.Uint16,0,65535),c("power_rise_threshold","thirdPlugGen3PowerRiseThreshold",65283,64,a.Uint16,1,3200),c("power_drop_threshold","thirdPlugGen3PowerDropThreshold",65283,65,a.Uint16,1,3200)}for _,m in ipairs(x)do
local e=j.mapping_meta(m,false)local z=e.from_device
m.from_device=function(b,g,h,G)
if h and h.zb_rx then
local E=h.typed_value
local r=type(E)=="table"and E.ID or nil
for _,y in ipairs(h.zb_rx.body.zcl_body.attr_records or{})do
if y.attr_id.value==e.attribute_id then
r=y.data_type and y.data_type.value or r
break
end
end
if r~=e.data_type.ID or h.mfg_code~=e.mfg_code then
return nil
end
end
if z then return z(b,g,h,G)end
return b
end
end
D({profile="plugs-third-reality-gen3",package_group="zcl-plugs",zcl_clusters=x,
configure=function(J,g)
for _,k in ipairs{6,2820,1794}do
j.bind_cluster(g,k,J.environment_info.hub_zigbee_eui,1)end
end
},{l.create_fingerprint("Third Reality, Inc","3RSP02064Z"),l.create_fingerprint("Third Reality, Inc","3RSPU01080Z"),l.create_fingerprint("Third Reality, Inc","3RSPE02065Z"),l.create_fingerprint("Third Reality, Inc","3RSP0186Z"),l.create_fingerprint("Third Reality, Inc","3RSPJ0187Z")})j.attach_reporting_capabilities(u,{{1,"rpt-zvr"}})return{id="zcl.plugs.third_reality_gen3",registrations=u}
