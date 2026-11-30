local t,C,N,M,i=require"protocol.zcl",require"st.zigbee.data_types",require"capabilities.events.all",{},"_wz5_"
local function g(a,key,value)
a:set_field(i..key,value,{persist=true})
end
local function h(value)
if type(value)~="number"then return nil end
return math.max(0,math.min(100,value))
end
local function k(a,name)
local value=a:get_field(i..name)if value==nil then value=a:get_latest_state("main","colorControl",name)end
return h(value)
end
local function n(K)
local F={}for key,value in pairs(K)do F[key]=value end
return F
end
function M.create(G)
local c=n(G)c.fingerprints,c.device_variants=nil,nil
c.zcl_clusters={}
local function m(a,name,value,d)
return t.send_named_command(a,G.zcl_clusters,name,value,d)
end
local z,r,D
local function u(a)
if a:get_field(i.."rgb_mode")==nil then t.read_mapping(a,D)end
for _,H in ipairs(c.zcl_clusters)do
local s=H.name=="color_hue"and"hue"or H.name=="color_saturation"and"saturation"if s and k(a,s)==nil then t.read_mapping(a,H)end
end
end
z=function(a,f,value,d)
local name,w=f.name,d.endpoint or 1
if name=="brightness"then
local o=h(value)if o==nil then return false end
local q,I,j=a:get_field(i.."rgb_mode"),k(a,"hue"),k(a,"saturation")if q==nil or(q and(I==nil or j==nil))then
a:set_field(i.."pending_level",{value=o,context=d,mapping=f})u(a)return true
end
if not q then return m(a,name,value,d)end
I=math.floor(I*360/100+0.5)%360
j=math.floor(j*10+0.5)local E=math.floor(o*254/100+0.5)local B=math.floor(E*1000/254+0.5)if o>0 and a:get_latest_state("main","switch","switch")~="on"then
if not m(a,"switch",true,d)then return false end
end
if t.send_raw_cluster_command(a,768,225,string.pack("<I2I2I2",I,j,B),w)==false then return false end
if o==0 then m(a,"switch",false,d)end
a:emit_component_event(d.component or{id=d.component_id or"main"},N.level()(a,o))return true
end
local q=name~="color_temperature"if a:get_field(i.."rgb_mode")~=q then
if t.send_raw_cluster_command(a,768,240,string.char(q and 1 or 0),w)==false then return false end
end
if not m(a,name,value,d)then return false end
g(a,"rgb_mode",q)if name=="color"then
if h(value.hue)then g(a,"hue",h(value.hue))end
if h(value.saturation)then g(a,"saturation",h(value.saturation))end
elseif name=="color_hue"then g(a,"hue",h(value))elseif name=="color_saturation"then g(a,"saturation",h(value))end
r(a)return true
end
r=function(a)
local p,q=a:get_field(i.."pending_level"),a:get_field(i.."rgb_mode")if not p or q==nil or(q and(k(a,"hue")==nil or k(a,"saturation")==nil))then return end
a:set_field(i.."pending_level",nil)z(a,p.mapping,p.value,p.context)
end
for _,f in ipairs(G.zcl_clusters)do
local v,name=n(f),f.name
if name=="brightness"or name=="color"or name=="color_hue"or name=="color_saturation"or name=="color_temperature"then
v.sender=z
end
if name=="color_hue"or name=="color_saturation"then
local y=v.handler
v.handler=function(a,value,d,A)
local J=d.raw_value
if type(J)=="number"and J>=0 and J<=254 then
g(a,name=="color_hue"and"hue"or"saturation",J*100/254)end
if y then y(a,value,d,A)end
r(a)
end
v.read_on_configure=true
end
c.zcl_clusters[#c.zcl_clusters+1]=v
end
local function x()
return t.cluster_attribute(768,61440,{name="wz5_rgb_mode",endpoint=1,data_type=C.Uint8,read_only=true,read_on_configure=true,
from_device=function(value,a)
if value==0 or value==1 then
g(a,"rgb_mode",value==1)r(a)end
return nil
end
})
end
D=x()c.zcl_clusters[#c.zcl_clusters+1]=D
local l=c.runtime_start
c.runtime_start=function(a,...)
if l then l(a,...)end
t.read_mapping(a,D)for _,f in ipairs(c.zcl_clusters)do
if f.name=="color_hue"or f.name=="color_saturation"then t.read_mapping(a,f)end
end
return true
end
return c
end
return M
