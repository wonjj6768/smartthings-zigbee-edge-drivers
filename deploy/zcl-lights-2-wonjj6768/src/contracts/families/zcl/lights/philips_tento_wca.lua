local o,I,k,z,i=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.data_types",require"contracts.helpers.hue_wired_codec"local y,C=k.definition_registry()local b,j,q,A,n,m=11,768,"Signify Netherlands B.V.",{"929003823501","929003823901","929003846301"},153,500

local t,s=math.floor(1000000/m+0.5),math.floor(1000000/n+0.5)
local function c(a,E,r)
return type(a)=="number"and a>=E and a<=r
end
local function d(a)
return math.floor(a+0.5)
end
local function u(a)
if c(a,n,m)then
return d(1000000/a)end
end
local function w(a)
if c(a,t,s)then
return d(1000000/a)end
end
local function f(a)
if c(a,0,254)then return d(a*100/254)end
end
local function x(h,_,a,g)
if not c(a,0,100)then return false end
local l=g and g.transition_time or 0
return o.send_raw_cluster_command(h,j,64,string.pack("<I2BI2BB",d(a*65535/100),0,l,0,0),b)
end
local function v(h,_,a,g)
if type(a)~="table"or not c(a.hue,0,100)or
not c(a.saturation,0,100)then return false end
local l=g and g.transition_time or 0
return o.send_raw_cluster_command(h,j,67,string.pack("<I2BI2BB",d(a.hue*65535/100),d(a.saturation*254/100),l,0,0),b)
end
local G={profile="lights-color-temperature-color",component_to_endpoint_map={main=b},auto_on_before_light_command=false,initial_custom_state_query=false,
configure=function(_,h)
for _,B in ipairs{16394,16395,16396}do
o.read_attribute(h,j,B,b)end
end,
zcl_clusters={o.switch{endpoint=b,configure_reporting=false,suppress_optimistic_state=true},o.level{endpoint=b,configure_reporting=false,suppress_optimistic_state=true,from_device=i.level_from,to_device=i.level_to},o.color_temperature{endpoint=b,configure_reporting=false,suppress_optimistic_state=true,from_device=u,to_device=w},o.color_hue{endpoint=b,configure_reporting=false,suppress_optimistic_state=true,from_device=f,sender=x},o.color_saturation{endpoint=b,configure_reporting=false,suppress_optimistic_state=true,from_device=f},o.color{endpoint=b,suppress_optimistic_state=true,sender=v},o.cluster_attribute(j,16384,{name="philips_tento_enhanced_hue",endpoint=b,read_only=true,data_type=z.Uint16,emit=I.color_hue(),
from_device=function(a)
if c(a,0,65535)then return d(a*100/65535)end
end})
}}for _,p in ipairs(o.color_xy{endpoint=b,configure_reporting=false})do
local F,r=p.from_device,p.name=="color_mode"and 2 or 65279

p.from_device=function(a,h,g,D)
local K=type(a)=="table"and a.value or a
if c(K,0,r)then return F(a,h,g,D)end
end
G.zcl_clusters[#G.zcl_clusters+1]=p
end
local e={}for _,H in ipairs(A)do
e[#e+1]=k.create_fingerprint(q,H)end
C(G,e)return{id="zcl.lights.philips_tento_wca",registrations=y}
