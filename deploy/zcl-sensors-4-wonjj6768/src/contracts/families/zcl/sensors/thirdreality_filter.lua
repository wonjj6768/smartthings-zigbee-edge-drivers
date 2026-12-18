local q,G,S,v,E,R=require"protocol.zcl",require"contracts.helpers.family",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.constants",require"log"local n,M=G.definition_registry()local O,P,i={battery="concertmirror08464.trfBatteryPercent",dirty="concertmirror08464.trfDirtyLevel",pressure="concertmirror08464.trfPressure"},"sensors-thirdreality-filter","sensors-thirdreality-filter-no-pressure"
local function g(c)
return type(c)=="table"and c.value or c
end
local function B(c)
c=g(c)return type(c)=="string"and tonumber(c,16)or c
end
local function f(b,m)
local u={}for _,d in pairs(b.zigbee_endpoints or{})do
if b:supports_server_cluster(m,d.id)then u[#u+1]=d.id end
end
table.sort(u)return u
end
local function l(b)
return #f(b,1027)>0
end
local function x(c,b,C,j)
local I=C and C.zb_rx
if not I or not I.address_header or not I.body or not I.body.zcl_header then return nil end
local m,k,r,a,h=j.cluster_id,j.attribute_id,j.data_type.ID,I.address_header,I.body.zcl_header

local d,J,z=g(a.src_endpoint),B(a.src_addr),B(b:get_short_address())if not d or J==nil or z==nil or J~=z or g(a.profile)~=260 or
g(a.cluster)~=m or g(a.dest_endpoint)~=E.HUB.ENDPOINT or
not b:supports_server_cluster(m,d)or h.frame_ctrl:is_mfg_specific_set()or
h.frame_ctrl:get_frame_type()~=0 or not h.frame_ctrl:is_direction_set()then return nil end
local w=g(h.cmd)if w~=1 and w~=10 then return nil end
local t
for _,s in ipairs(I.body.zcl_body and I.body.zcl_body.attr_records or{})do
if g(s.attr_id)==k then
if t or(w==1 and g(s.status)~=0)then return nil end
if g(s.data_type)~=r or s.data==nil then return nil end
t=s.data
end
end
if not t then return nil end
if r==57 then
if t.exponent==128 then return nil end
if t.exponent==-127 then
return(t.sign_bit==1 and-1 or 1)*t.mantissa*2^(-126)end
end
return g(c)
end
local function y(b,X,k,c,U)
if type(c)~="number"or c~=c or c==math.huge or c==-math.huge then return end
if not b:supports_capability_by_id(X,"main")then return end
local D=S.get_capability_definition(X,1)b:emit_component_event({id="main"},D[k]{value=c,unit=U})
end
local function j(T,m,k,r,Q,H)
return q.cluster_attribute(m,k,{name=T,component="main",data_type=r,read_only=true,read_on_configure=false,read_on_refresh=false,reporting_defaults=H,suppress_optimistic_state=true,from_device=x,handler=Q})
end
local K={
j("trf_battery_percent",1,33,v.Uint8,function(b,c)
if type(c)=="number"and c>=0 and c<255 and c%1==0 then
y(b,O.battery,"batteryPercent",c/2,"%")end
end,{minimum_interval=3600,maximum_interval=65000,reportable_change=10,
supported=function(b)return #f(b,1)>0 end}),
j("trf_dirty_level",12,85,v.SinglePrecisionFloat,function(b,c)
y(b,O.dirty,"dirtyLevel",c,"%")
end),
j("trf_pressure",1027,0,v.Int16,function(b,c)
if type(c)=="number"and c>=-32767 and c<=32767 and c%1==0 then
y(b,O.pressure,"pressure",c,"hPa")end
end,{minimum_interval=10,maximum_interval=3600,reportable_change=5,all_endpoints=true,supported=l})
}
local function L(b)
local e=f(b,1)[1]if e then
q.read_attribute(b,1,33,e)q.read_attribute(b,1,32,e)end
for _,d in ipairs(f(b,12))do q.read_attribute(b,12,85,d)end
for _,d in ipairs(f(b,1027))do q.read_attribute(b,1027,0,d)end
end
local function p(b)
return b:supports_capability_by_id(O.battery,"main")and
b:supports_capability_by_id(O.dirty,"main")and
b:supports_capability_by_id("refresh","main")and
b:supports_capability_by_id("signalStrength","main")
end
local function o(b)
local A=l(b)if p(b)and b:supports_capability_by_id(O.pressure,"main")==A then
return true
end
local selected=A and n[1].profile or i
R.info("3RAP0149BZ descriptor profile request "..selected)b:try_update_metadata{profile=selected}return false
end
M({profile=P,magic_packet=false,initial_custom_state_query=false,query_on_announce=false,auxiliary_profiles={i},parent_profile_matches=p,component_to_endpoint_map={main=1},zcl_clusters=K,parent_refresh=L,runtime_start=o,
configure=function(F,b)
R.info"3RAP0149BZ configure actual supported getter/reporting clusters"if not o(b)then return end
local e=f(b,1)[1]if e then
local d=e
q.bind_cluster(b,1,F.environment_info.hub_zigbee_eui,d)q.configure_reporting(b,{cluster=1,attribute=33,data_type=v.Uint8,minimum_interval=3600,maximum_interval=65000,reportable_change=10},d,{auto_endpoint=true})q.read_attribute(b,1,33,d)end
for _,d in ipairs(f(b,1027))do
q.bind_cluster(b,1027,F.environment_info.hub_zigbee_eui,d)q.configure_reporting(b,{cluster=1027,attribute=0,data_type=v.Int16,minimum_interval=10,maximum_interval=3600,reportable_change=5},d,{auto_endpoint=true})q.read_attribute(b,1027,0,d)end
for _,d in ipairs(f(b,12))do q.read_attribute(b,12,85,d)end
end
},{G.create_fingerprint("Third Reality, Inc","3RAP0149BZ")})q.attach_reporting_capabilities(n,{{1,"rpt-zsv"}})return{id="zcl.sensors.thirdreality_filter",registrations=n}
