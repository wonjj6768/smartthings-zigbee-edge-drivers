local x,r,u,f,G=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.zigbee.data_types",require"st.capabilities"local j,D=x.definition_registry()local N,k,A,I=6,64529,1794,u.switch()

local function v(a,B)
local E=a.typed_value
if type(E)=="table"and E.ID~=B.ID then return false end
local s=a.zb_rx
if not s then return true end
local h=s.body.zcl_header
return s.address_header.src_endpoint.value==1 and s.address_header.profile.value==260
and h.frame_ctrl:get_frame_type()==0 and h.frame_ctrl:is_direction_set()and not h.frame_ctrl:is_mfg_specific_set()and(h.cmd.value==10 or h.cmd.value==1)
end
local function J(c,_,a)
if not v(a,f.Boolean)then return end
if c==1 or c==true then return true end
if c==0 or c==false then return false end
end
local function q(b,P)
local o=I(b,P)if P then return o end
return{o,G.currentMeasurement.current{value=0,unit="A"},G.powerMeter.power{value=0,unit="W"}}
end
local function g(e,C,o)
return r.cluster_attribute(k,e,{name=C,metering_kind=C,emit=o,endpoint=1,component="main",data_type=f.Uint32,read_only=true,scale=1000,ignore_reported_scaler=true,read_on_configure=true,read_on_refresh=true,poll_interval=300,
from_device=function(c,b,a)
if not v(a,f.Uint32)or a.raw_value==0xffffffff then return end
if C~="voltage"and b:get_latest_state("main","switch","switch")~="on"then return 0 end
return c
end
})
end
local i
local function z(_,b,a)
if not v(a,f.Uint48)or a.raw_value==0xffffffffffff then return end
local w=i(b,a.zb_rx)local c=w and a.raw_value*w or r.scale_mapping_value(b,nil,a.raw_value,{metering_kind="summation"},a)return math.tointeger(c)or c
end
D({profile="plugs-switch-power-energy-voltage-current",zcl_clusters={r.switch{endpoint=1,component="main",data_type=f.Boolean,read_on_configure=true,minimum_interval=1,maximum_interval=1800,suppress_optimistic_state=true,from_device=J,emit=q},g(28676,"current",u.current()),g(28677,"voltage",u.voltage()),g(28678,"power",u.power()),r.energy{endpoint=1,component="main",read_only=true,data_type=f.Uint48,minimum_interval=5,maximum_interval=3600,reportable_change=257,from_device=z}},
configure=function(H,b)
r.bind_cluster(b,k,H.environment_info.hub_zigbee_eui,1)for _,e in ipairs{28676,28678}do
r.configure_reporting(b,{cluster=k,attribute=e,data_type=f.Uint32,minimum_interval=10,maximum_interval=65000,reportable_change=f.Uint32(e==28676 and 2 or 1)},1)end
end
},{x.create_fingerprint("SONOFF","S60ZBTPF")})
i=function(b,s)
if not s or not s.address_header.cluster or s.address_header.cluster.value~=A then return end
local F=s.body.zcl_body
local l=F and F.attr_records
if not l or #l<2 then return end
local m,d
for _,p in ipairs(l)do
local L=p.attr_id.value
if L==769 or L==770 then
local y,t,n=p.status and p.status.value,p.data_type and p.data_type.value,p.data and p.data.value


if(y==0 or(y==nil and s.body.zcl_header.cmd.value==10))and(t==34 or t==42)and type(n)=="number"then
if L==769 then m=n else d=n end
end
end
end
if m==nil and d==nil then return end
m=m or b:get_field"_zcl_metering:energy:multiplier:1"or b:get_field"_simple_metering_multiplier"d=d or b:get_field"_zcl_metering:energy:divisor:1"or b:get_field"_simple_metering_divisor"return type(m)=="number"and m~=0 and type(d)=="number"and d~=0 and m/d or 1
end
r.attach_reporting_capabilities(j,{{1,"rpt-ssj"}})return{id="zcl.plugs.sonoff_s60zbtpf",registrations=j}
