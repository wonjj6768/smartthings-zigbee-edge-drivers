local n,X,f,an,u,E,r,P,ag,Y=require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.hue_lcx049_codec",require"contracts.helpers.hue_lcx049_scenes",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.json",require"log"local T,ah=X.definition_registry()local e,z="lcx049_",11
local function k(a,ak,b)
if b~=nil then a:emit_component_event({id="main"},ak(a,b))end
end
local function o(a)return n.read_attribute(a,64515,2,z,4107)end
local function U(a)
if a:get_field(e.."sync")then return end
a:set_field(e.."sync",a.thread:call_with_delay(1,function()
a:set_field(e.."sync",nil)o(a)
end,"LCX049 state readback"))
end
local function V(a,s,A,l,j)
if l==nil then return false end
local ar=n.send_raw_cluster_command(a,s,A,l,z,nil,j)if ar==false then
Y.warn(string.format("LCX049 TX rejected cluster=%04x command=%02x",s,A))return false
end
Y.info(string.format("LCX049 TX cluster=%04x command=%02x bytes=%d",s,A,#l))U(a)return true
end
local function w(a,l)return V(a,64515,0,l,4107)end
local function ac(a,s,attr,G,b,j)
if b==nil then return false end
local L=P.write_attribute(a,r.ClusterId(s),r.AttributeId(attr),G(b)):to_endpoint(z)if j then
L.body.zcl_header.frame_ctrl:set_mfg_specific()L.body.zcl_header.mfg_code=r.Uint16(j)end
if a:send(L)==false then
Y.warn(string.format("LCX049 write rejected cluster=%04x attribute=%04x",s,attr))return false
end
n.read_attribute(a,s,attr,z,j)return true
end
local function Z(b)
if type(b)~="string"or b:match"^#?%x%x%x%x%x%x$"then return b end
local ok,t=pcall(ag.decode,b)if ok then return t end
end
local function g(h,attr,G,j)
if not h or h.endpoint~=z or h.mfg_code~=j then return false end
local rx=h.zb_rx
if not rx then return false end
if rx.address_header.profile.value~=260 then return false end
local am=rx.body.zcl_header
local A=am.cmd.value
if A~=10 and A~=1 then return false end
for _,R in ipairs(rx.body.zcl_body.attr_records or{})do
if R.attr_id.value==attr then
return R.data_type and R.data_type.value==G
end
end
return false
end
local function K(a,C,h)
if not g(h,2,65,4107)then return end
local b=f.native_from(C)if not b then Y.warn"LCX049 malformed native state ignored";return end
if b.switch~=nil then
k(a,u.switch(),b.switch)end
k(a,u.level(),b.level)k(a,u.color_temperature(),b.temperature)if b.x~=nil then
local as,aa=f.xy_hs(b.x,b.y)k(a,u.color_hue(),as)k(a,u.color_saturation(),aa)end
if b.effect~=nil then
a:set_field(e.."effect",b.effect)k(a,u.hueCurtainEffect(),b.effect)end
k(a,u.hueCurtainEffectSpeed(),b.speed)if b.colors then
a:set_field(e.."gradient",b.colors)a:set_field(e.."gradient_raw",b.gradient_raw)a:set_field(e.."style",b.style)k(a,u.hueCurtainGradient(),ag.encode(b.colors))k(a,u.hueCurtainGradientStyle(),b.style)a:emit_component_event({id="main"},E.get_capability_definition("concertmirror08464.hueCurtainGradient",1).gradientXy(ag.encode(b.xy)))end
end
local function I(a,C,h)
if not g(h,15,24,nil)or not f.number(C,0,255,1)then return end
a:set_field(e.."level_options",C)k(a,u.hueCurtainDimToWarm(),C&2~=0 and"on"or"off")
end
local function N(a,_,b)
local C=a:get_field(e.."level_options")if C==nil then
n.read_attribute(a,8,15,z)Y.warn"LCX049 dim-to-warm requires observed Level Options before read-modify-write"return false
end
if b~="on"and b~="off"then return false end
return ac(a,8,15,r.Bitmap8,(C&253)|(b=="on"and 2 or 0))
end
local function W(a,_,b)
return ac(a,6,16387,r.Enum8,({off=0,on=1,toggle=2,previous=255})[b])
end
local function O(a,_,b)
return ac(a,768,16400,r.Uint16,f.startup_from(b))
end
local function ab(h)
local seconds=h and h.transition_time or 0
if not f.number(seconds,0,6553.5)then return end
return math.floor(seconds*10+0.5)
end
local function p(a,i,b,h)
local J=ab(h)if J==nil then return false end
if i.name=="switch"then
if b~=true and b~=false and b~="on"and b~="off"then return false end
if not V(a,6,(b==true or b=="on")and 1 or 0,"")then return false end
n.read_attribute(a,6,0,z)return true
elseif i.name=="brightness"then
local C=f.level_to(b)if C==nil then return false end
if not V(a,8,4,string.pack("<BI2BB",C,J,0,0))then return false end
n.read_attribute(a,8,0,z)return true
elseif i.name=="color_temperature"then
local C=f.mired_to(b)if C==nil then return false end
return V(a,768,10,string.pack("<I2I2BB",C,J,0,0))elseif i.name=="color_hue"then
if not f.number(b,0,100)then return false end
return V(a,768,64,string.pack("<I2BI2BB",math.floor(b*65535/100+0.5),0,J,0,0))elseif i.name=="color_saturation"then
if not f.number(b,0,100)then return false end
return V(a,768,3,string.pack("<BI2BB",math.floor(b*254/100+0.5),J,0,0))elseif i.name=="color"then
if type(b)~="table"or not f.number(b.hue,0,100)or not f.number(b.saturation,0,100)then return false end
return V(a,768,67,string.pack("<I2BI2BB",math.floor(b.hue*65535/100+0.5),math.floor(b.saturation*254/100+0.5),J,0,0))end
return false
end
local function S(a,i,b)
local B=i.name
if B==e.."effect"then
local l,H=f.effect(b)if l==nil and H==nil then return false end
if l and not w(a,l)then return false end
if H then return V(a,3,64,H)end
return true
elseif B==e.."effect_speed"then return w(a,f.speed(b))elseif B==e.."effect_color"then
return w(a,f.effect_color(Z(b),a:get_field(e.."effect")))elseif B==e.."gradient_scale"then return w(a,f.params(b,0))elseif B==e.."gradient_offset"then return w(a,f.params(1,b))elseif B==e.."gradient_scene"then
local ap=an.get(b)if not ap then return false end
return w(a,(ap:gsub("%x%x",function(aq)return string.char(tonumber(aq,16))end)))
elseif B==e.."gradient"or B==e.."gradient_style"then
local ae,aj,seconds
if B==e.."gradient"then
local t=Z(b)if type(t)~="table"then return false end
ae,seconds=t.colors or t,t.transition
aj=t.style or a:get_field(e.."style")or"linear"else
local Q=a:get_field(e.."gradient_raw")if Q==nil then
o(a)Y.warn"LCX049 gradient style requires observed gradient colors"return false
end
return w(a,f.gradient_style(Q,b))end
return w(a,f.gradient(ae,aj,seconds))elseif B==e.."color_xy"then
local x,y=f.color_xy(Z(b))if not x then return false end
return V(a,768,7,string.pack("<I2I2I2BB",math.floor(x*65535),math.floor(y*65535),0,0,0))elseif B==e.."identify"then
if not f.number(b,1,30,1)then return false end
return V(a,3,0,string.pack("<I2",b))end
return false
end
local q={profile="lights-philips-lcx049",component_to_endpoint_map={main=z},auto_on_before_light_command=false,initial_custom_state_query=false,color_temperature_range={minimum=2000,maximum=6536},capability_commands={{capability_id="concertmirror08464.hueCurtainPowerOn",command_name="setPowerOn",argument_name="powerOn",mapping_name=e.."power_on"},{capability_id="concertmirror08464.hueCurtainStartupMired",command_name="setStartupMired",argument_name="startupMired",mapping_name=e.."startup_mired"},{capability_id="concertmirror08464.hueCurtainStartupMired",command_name="usePrevious",value=65535,mapping_name=e.."startup_mired"},{capability_id="concertmirror08464.hueCurtainDimToWarm",command_name="setDimToWarm",argument_name="dimToWarm",mapping_name=e.."dim_to_warm"},{capability_id="concertmirror08464.hueCurtainEffect",command_name="setEffect",argument_name="effect",mapping_name=e.."effect"},{capability_id="concertmirror08464.hueCurtainEffectSpeed",command_name="setEffectSpeed",argument_name="effectSpeed",mapping_name=e.."effect_speed"},{capability_id="concertmirror08464.hueCurtainEffectColor",command_name="setEffectColor",argument_name="effectColor",mapping_name=e.."effect_color"},{capability_id="concertmirror08464.hueCurtainGradient",command_name="setGradient",argument_name="gradient",mapping_name=e.."gradient"},{capability_id="concertmirror08464.hueCurtainGradientStyle",command_name="setGradientStyle",argument_name="gradientStyle",mapping_name=e.."gradient_style"},{capability_id="concertmirror08464.hueCurtainGradientScene",command_name="setGradientScene",argument_name="gradientScene",mapping_name=e.."gradient_scene"},{capability_id="concertmirror08464.hueCurtainGradientScale",command_name="setGradientScale",argument_name="gradientScale",mapping_name=e.."gradient_scale"},{capability_id="concertmirror08464.hueCurtainGradientOffset",command_name="setGradientOffset",argument_name="gradientOffset",mapping_name=e.."gradient_offset"},{capability_id="concertmirror08464.hueCurtainColorXy",command_name="setColorXy",argument_name="colorXy",mapping_name=e.."color_xy"},{capability_id="concertmirror08464.hueCurtainIdentify",command_name="identify",value=3,mapping_name=e.."identify"},{capability_id="concertmirror08464.hueCurtainIdentify",command_name="identifyFor",argument_name="duration",mapping_name=e.."identify"}},zcl_clusters={n.switch{endpoint=z,configure_reporting=false,suppress_optimistic_state=true,sender=p,
from_device=function(v,_,c)
if g(c,0,16,nil)and(v==true or v==false or v==0 or v==1)then
return v==true or v==1
end
end},
n.level{endpoint=z,configure_reporting=false,suppress_optimistic_state=true,sender=p,to_device=f.level_to,
from_device=function(v,_,c)if g(c,0,32,nil)then return f.level_from(v)end end},
n.color_temperature{endpoint=z,configure_reporting=false,suppress_optimistic_state=true,sender=p,to_device=f.mired_to,
from_device=function(v,_,c)if g(c,7,33,nil)then return f.mired_from(v)end end},
n.color_hue{endpoint=z,configure_reporting=false,suppress_optimistic_state=true,sender=p,
from_device=function(v,_,c)
if g(c,0,32,nil)and f.number(v,0,254,1)then return v*100/254 end
end},
n.color_saturation{endpoint=z,configure_reporting=false,suppress_optimistic_state=true,
sender=p,from_device=function(v,_,c)
if g(c,1,32,nil)and f.number(v,0,254,1)then return v*100/254 end
end},
n.color{endpoint=z,suppress_optimistic_state=true,sender=p},n.cluster_attribute(768,16384,{name=e.."enhanced_hue",endpoint=z,read_only=true,data_type=r.Uint16,emit=u.color_hue(),
from_device=function(v,_,c)
if g(c,16384,33,nil)and f.number(v,0,65535,1)then return v*100/65535 end
end}),
n.cluster_attribute(64515,2,{name=e.."native_state",endpoint=z,mfg_code=4107,read_only=true,data_type=r.OctetString,handler=K}),n.cluster_attribute(6,16387,{name=e.."power_on",endpoint=z,data_type=r.Enum8,suppress_optimistic_state=true,sender=W,
from_device=function(v,_,c)
if g(c,16387,48,nil)then
return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[v]end
end,
emit=u.hueCurtainPowerOn()}),n.cluster_attribute(768,16400,{name=e.."startup_mired",endpoint=z,data_type=r.Uint16,suppress_optimistic_state=true,sender=O,
from_device=function(v,_,c)
if g(c,16400,33,nil)then return f.startup_from(v)end
end,emit=u.hueCurtainStartupMired()}),
n.cluster_attribute(8,15,{name=e.."dim_to_warm",endpoint=z,data_type=r.Bitmap8,suppress_optimistic_state=true,sender=N,handler=I})},
configure=function(_,a)
for _,attr in ipairs{16394,16395,16396}do n.read_attribute(a,768,attr,z)end
n.read_attribute(a,8,15,z)o(a)
end,
runtime_start=function(a)
a:emit_component_event({id="main"},E.colorTemperature.colorTemperatureRange{value={minimum=2000,maximum=6536},unit="K"})o(a)return true
end,
parent_refresh=function(a)
for _,row in ipairs{{6,0},{8,0},{8,15},{6,16387},{768,0},{768,1},{768,3},{768,4},{768,7},{768,8},{768,16384},{768,16400}}do
n.read_attribute(a,row[1],row[2],z)end
o(a)return true
end
}for _,i in ipairs(n.color_xy{endpoint=z,configure_reporting=false})do
local al,attr=i.from_device,i.attribute_id
i.from_device=function(v,d,c,m)
if g(c,attr,attr==8 and 48 or 33,nil)then return al(v,d,c,m)end
end
q.zcl_clusters[#q.zcl_clusters+1]=i
end
for _,row in ipairs{{"effect",64515},{"effect_speed",64515},{"effect_color",64515},{"gradient",64515},{"gradient_style",64515},{"gradient_scene",64515},{"gradient_scale",64515},{"gradient_offset",64515},{"color_xy",768},{"identify",3}}do
q.zcl_clusters[#q.zcl_clusters+1]=n.cluster_attribute(row[2],nil,{name=e..row[1],endpoint=z,write_only=true,suppress_optimistic_state=true,sender=S})end
ah(q,{X.create_fingerprint("Signify Netherlands B.V.","LCX049")})return{id="zcl.lights.philips_lcx049",registrations=T}
