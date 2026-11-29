local t,k,p=require"protocol.zcl",require"st.zigbee.data_types",{}
function p.apply(e,family)
local h
local g,m="__"..family.."_battery_version","__"..family.."_battery_raw"
local function n(b,a)
if family=="thirdreality_3rms"then return type(b)=="number"and b<24 end
if type(b)~="string"then return false end
local f,l,patch=b:match"^(%d+)%.(%d+)%.(%d+)$"f,l,patch=tonumber(f),tonumber(l),tonumber(patch)if f==nil then return false end
if a:get_model()=="TREDANSEN block-out cellul blind"then
return f<24 or f==24 and(l<4 or l==4 and patch<13)end
return f<2 or f==2 and l<4
end
local function o(j,a)
if type(j)~="number"or j<0 or j>200 then return nil end
return math.min(100,j/(n(a:get_field(g),a)and 1 or 2))
end
for _,c in ipairs(e.zcl_clusters)do
if c.cluster_id==1 and c.attribute_id==33 then
h=c.emit
c.scale=1
c.from_device=function(j,a)
if type(j)~="number"or j<0 or j>200 then return nil end
a:set_field(m,j,{persist=true})return o(j,a)
end
end
end
local d={name=family.."_battery_version",read_only=true,read_on_configure=true,data_type=family=="thirdreality_3rms"and k.Uint8 or k.CharString,
from_device=function(b,a)
if family=="thirdreality_3rms"and type(b)~="number"then return nil end
if family~="thirdreality_3rms"and(type(b)~="string"or not b:match"^%d+%.%d+%.%d+$")then return nil end
a:set_field(g,b,{persist=true})return o(a:get_field(m),a)
end
}
d.emit=function(a,s,r,c)return h(a,s,r,c)end
e.zcl_clusters[#e.zcl_clusters+1]=t.cluster_attribute(0,family=="thirdreality_3rms"and 1 or 16384,d)
end
return p
