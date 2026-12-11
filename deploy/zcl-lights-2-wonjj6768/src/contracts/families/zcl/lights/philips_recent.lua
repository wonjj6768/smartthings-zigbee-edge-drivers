local o,E,m,af,n,aM,ac,aC=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.capabilities",require"st.zigbee.data_types",require"st.json",require"st.utils.safe_xy_to_hsv",require"log"local ao,aw=m.definition_registry()local d,p,U,D,e,P,K=11,768,64515,4107,"philips_essential_",{candle=1,fireplace=2,colorloop=3,sunrise=9,sparkle=10,opal=11,glisten=12,sunset=13,underwater=14,cosmos=15,sunbeam=16,enchant=17},{[0]="none"}
for name,Y in pairs(P)do K[Y]=name end
local function w(c,q,az,a)
if a~=nil then c:emit_component_event(q.component or{id="main"},az(c,a))end
end
local function R(c)
return o.read_attribute(c,U,2,d,D)
end
local function S(c)
c.thread:call_with_delay(1,function()R(c)end)
end
local function V(c,H)
return o.send_raw_cluster_command(c,U,0,H,d,nil,D)
end
local function ab(c,a,q)
if type(a)~="string"or #a<2 then return end
local ay,t=string.unpack("<I2",a)if ay&65024~=0 then return end
local j={}for _,ae in ipairs{{1,1},{2,1},{4,2},{8,4},{16,2},{32,1},{256,0},{128,1},{64,2}}do
if ay&ae[1]~=0 then
local as=ae[2]if ae[1]==256 then
if t>#a then return end
as=a:byte(t)+1
end
if t+as-1>#a then return end
j[ae[1]]=a:sub(t,t+as-1)t=t+as
end
end
if j[1]then w(c,q,E.switch(),j[1]:byte()~=0)end
if j[2]and j[2]:byte()<=254 then
w(c,q,E.level(),math.floor(j[2]:byte()*100/254+0.5))end
if j[4]then
local aq=string.unpack("<I2",j[4])if aq>=153 and aq<=447 then
w(c,q,E.color_temperature(),math.floor(1000000/aq+0.5))end
end
if j[8]then
local x,y=string.unpack("<I2I2",j[8])local ad,i=ac(x,y)w(c,q,E.color_hue(),ad)w(c,q,E.color_saturation(),i)end
if j[32]then
local ai=K[j[32]:byte()]if ai then
c:set_field(e.."effect",ai)c:set_field(e.."requested_effect",nil)w(c,q,E.hueEssentialEffect(),ai)end
end
if j[128]then w(c,q,E.hueEssentialEffectSpeed(),j[128]:byte()/255)end
end
local function N(al,I,blue)
local function Z(a)return a>0.04045 and((a+0.055)/1.055)^ 2.4 or a/12.92 end
al,I,blue=Z(al),Z(I),Z(blue)local x,y=al*0.664511+I*0.154324+blue*0.162028,al*0.283881+I*0.668433+blue*0.047685

local aH=x+y+al*0.000088+I*0.07231+blue*0.986039
if aH==0 then return 0,0 end
return math.floor(x/aH*10000+0.5)/10000,math.floor(y/aH*10000+0.5)/10000
end
local function ah(a)
if type(a)=="string"and a:match"^#?%x%x%x%x%x%x$"then
local aB=a:gsub("^#","")return N(tonumber(aB:sub(1,2),16)/255,tonumber(aB:sub(3,4),16)/255,tonumber(aB:sub(5,6),16)/255)end
if type(a)=="string"then
local ok,j=pcall(aM.decode,a)if not ok then return end
a=j
end
if type(a)~="table"then return end
if type(a.x)=="number"and type(a.y)=="number"then return a.x,a.y end
if a.hex then return ah(a.hex)end
if type(a.rgb)=="string"then
local al,I,blue=a.rgb:match"^([^,]+),([^,]+),([^,]+)$"a={r=tonumber(al),g=tonumber(I),b=tonumber(blue)}end
if type(a.r)=="number"and type(a.g)=="number"and type(a.b)=="number"then
return N(a.r/255,a.g/255,a.b/255)end
for _,aj in ipairs{"hsv","hsb","hsl"}do
if type(a[aj])=="string"then
local ad,i,aL=a[aj]:match"^([^,]+),([^,]+),([^,]+)$"a={h=tonumber(ad),s=tonumber(i),[aj=="hsl"and"l"or"v"]=tonumber(aL)}break
end
end
if a.hue==nil and a.h==nil and a.saturation==nil and a.s==nil then return end
local ad,i,brightness=tonumber(a.hue or a.h)or 0,tonumber(a.saturation or a.s)or 100,tonumber(a.value or a.v or a.brightness or a.b)or 100

if a.l~=nil then
local G=tonumber(a.l)/100
local z=G+i/100*math.min(G,1-G)i=z==0 and 0 or 200*(1-G/z)brightness=z*100
end
ad,i,brightness=(ad%360)/60,i/100,brightness/100
local aG,ak,ap=math.floor(ad),ad%1,brightness*(1-i)
local aa,am=brightness*(1-i*ak),brightness*(1-i*(1-ak))local aF=({{brightness,am,ap},{aa,brightness,ap},{ap,brightness,am},{ap,aa,brightness},{am,ap,brightness},{brightness,ap,aa}})[aG+1]return N(aF[1],aF[2],aF[3])
end
local function an(c,C,a)
if C.name==e.."identify"then
return o.send_raw_cluster_command(c,3,0,string.pack("<I2",3),d)elseif C.name==e.."effect"then
local J=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[a]local O,requested
if a=="none"or a=="stop_hue_effect"or a=="finish_effect"or a=="stop_effect"then
O,requested=V(c,string.char(32,0,0)),"none"if J then o.send_raw_cluster_command(c,3,64,string.char(J,0),d)end
elseif P[a]then
O,requested=V(c,string.char(33,0,1,P[a])),a
if O~=false then S(c)end
elseif J then
return o.send_raw_cluster_command(c,3,64,string.char(J,0),d)else return false end
if O~=false then c:set_field(e.."requested_effect",requested)end
return O
elseif C.name==e.."effect_speed"then
if type(a)~="number"or a<0 or a>1 then return false end
return V(c,string.char(128,0,math.floor(a*255)))elseif C.name==e.."effect_color"then
local x,y=ah(a)if x==nil or y==nil then return false end
local aA=c:get_field(e.."requested_effect")or c:get_field(e.."effect")local Y=P[aA]local H=string.pack("<I2I2I2",Y and 40 or 8,math.floor(math.max(0,math.min(1,x))*65535),math.floor(math.max(0,math.min(1,y))*65535))if Y then H=H ..string.char(Y)end
local O=V(c,H)if Y and O~=false then S(c)end
return O
end
return false
end
local function ax(c,_,a)
return o.send_raw_cluster_command(c,p,64,string.pack("<I2BI2BB",math.floor(a*65535/100+0.5),0,0,0,0),d)
end
local function ar(c,_,a)
return o.send_raw_cluster_command(c,p,67,string.pack("<I2BI2BB",math.floor(a.hue*65535/100+0.5),math.floor(a.saturation*254/100+0.5),0,0,0),d)
end
local function M(c,a)
a=type(a)=="table"and a.value or a
c:set_field(e.."level_options",a)return a&2~=0 and"on"or"off"
end
local function u(c,F,a)
F=(F&253)|(a=="on"and 2 or 0)local ag=require"st.zigbee.cluster_base"c:send(ag.write_attribute(c,n.ClusterId(8),n.AttributeId(15),n.Bitmap8(F)):to_endpoint(d))o.read_attribute(c,8,15,d)return true
end
local function B(c,k)
c:set_field(e.."dim_pending",nil)if k.timer~=nil then c.thread:cancel_timer(k.timer)end
end
local function T(c,rx)
local k=c:get_field(e.."dim_pending")if k==nil or rx.address_header.src_endpoint.value~=d or
rx.address_header.cluster.value~=8 then return end
local L,av=rx.body.zcl_header,rx.body.zcl_body
if L.frame_ctrl:is_cluster_specific_set()or L.frame_ctrl:is_mfg_specific_set()or
not L.frame_ctrl:is_direction_set()then return end
if L.cmd.value==11 and av.cmd.value==0 and av.status.value~=0 then
B(c,k)aC.warn"Hue Essential Level options read failed; dim-to-warm was not written"elseif L.cmd.value==1 then
for _,W in ipairs(av.attr_records or{})do
if W.attr_id.value==15 then
B(c,k)if W.status.value==0 and W.data.ID==24 then
u(c,W.data.value,k.value)else
aC.warn"Hue Essential Level options read failed; dim-to-warm was not written"end
return
end
end
end
end
local function Q(c,_,a)
if a~="on"and a~="off"then return false end
local k=c:get_field(e.."dim_pending")if k~=nil then
k.value=a
return true
end
local F=c:get_field(e.."level_options")if F~=nil then return u(c,F,a)end
k={value=a}c:set_field(e.."dim_pending",k)
k.timer=c.thread:call_with_delay(10,function()
if c:get_field(e.."dim_pending")==k then
c:set_field(e.."dim_pending",nil)aC.warn"Hue Essential Level options read timed out; dim-to-warm was not written"end
end)
o.read_attribute(c,8,15,d)return true
end
local A={profile="lights-philips-recent-essential",component_to_endpoint_map={main=d},auto_on_before_light_command=false,initial_custom_state_query=false,zigbee_message_handler=T,color_temperature_range={minimum=2237,maximum=6536},capability_commands={{capability_id="concertmirror08464.hueEssentialEffect",command_name="setEffect",mapping_name=e.."effect",argument_name="effect"},{capability_id="concertmirror08464.hueEssentialEffectSpeed",command_name="setEffectSpeed",mapping_name=e.."effect_speed",argument_name="effectSpeed"},{capability_id="concertmirror08464.hueEssentialEffectColor",command_name="setEffectColor",mapping_name=e.."effect_color",argument_name="effectColor"},{capability_id="concertmirror08464.hueEssentialPowerOnBehavior",command_name="setPowerOnBehavior",mapping_name=e.."power_on_behavior",argument_name="powerOnBehavior"},{capability_id="concertmirror08464.hueEssentialStartupCct",command_name="setStartupColorTemperature",mapping_name=e.."startup_color_temperature",argument_name="startupColorTemperature"},{capability_id="concertmirror08464.hueEssentialStartupCct",command_name="usePreviousStartupColorTemperature",mapping_name=e.."startup_color_temperature",value="previous"},{capability_id="concertmirror08464.hueEssentialDimToWarm",command_name="setDimToWarm",mapping_name=e.."dim_to_warm",argument_name="dimToWarm"},{capability_id="concertmirror08464.hueEssentialIdentify",command_name="identify",mapping_name=e.."identify",value="identify"}},zcl_clusters={o.switch{endpoint=d,configure_reporting=false},o.level{endpoint=d,configure_reporting=false,
to_device=function(a)local F=math.floor(a*254/100+0.5);return F==1 and 2 or F end},
o.color_temperature{endpoint=d,configure_reporting=false,
to_device=function(a)return math.max(153,math.min(447,math.floor(1000000/a+0.5)))end},
o.color_saturation{endpoint=d,configure_reporting=false},o.color_hue{endpoint=d,configure_reporting=false,sender=ax},o.color{endpoint=d,sender=ar},o.cluster_attribute(p,16384,{name=e.."enhanced_hue",endpoint=d,read_only=true,data_type=n.Uint16,emit=E.color_hue(),
from_device=function(a)return math.floor(a*100/65535+0.5)end}),
o.cluster_attribute(U,2,{name=e.."native_state",endpoint=d,read_only=true,data_type=n.OctetString,mfg_code=D,handler=ab}),o.cluster_attribute(6,16387,{name=e.."power_on_behavior",endpoint=d,data_type=n.Enum8,emit=E.hueEssentialPowerOnBehavior(),converter={
from=function(a)return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[a]end,
to=function(a)return({off=0,on=1,toggle=2,previous=255})[a]end
}}),o.cluster_attribute(p,16400,{name=e.."startup_color_temperature",endpoint=d,data_type=n.Uint16,emit=E.hueEssentialStartupCct(),
from_device=function(a)
if a==65535 then return"previous"elseif a>=153 and a<=447 then return tostring(a)end
end,
to_device=function(a)
if a=="previous"then return 65535 end
local F=tonumber(a)if F and F>=153 and F<=447 and F%1==0 then return F end
end}),
o.cluster_attribute(8,15,{name=e.."dim_to_warm",endpoint=d,data_type=n.Bitmap8,emit=E.hueEssentialDimToWarm(),sender=Q,
from_device=function(a,c)return M(c,a)end,
suppress_optimistic_state=true})},
configure=function(_,c)
for _,at in ipairs{16394,16395,16396}do o.read_attribute(c,p,at,d)end
o.read_attribute(c,8,15,d)
end,
runtime_start=function(c)
c:emit_component_event({id="main"},af.colorTemperature.colorTemperatureRange{value={minimum=2237,maximum=6536},unit="K"})return true
end,
parent_refresh=function(c)
for _,aE in ipairs{{6,0},{8,0},{6,16387},{p,0},{p,1},{p,3},{p,4},{p,7},{p,8},{p,16384},{p,16400},{8,15}}do
o.read_attribute(c,aE[1],aE[2],d)end
R(c)return true
end
}for _,C in ipairs(o.color_xy{endpoint=d})do
A.zcl_clusters[#A.zcl_clusters+1]=C
end
for aJ,name in ipairs{"effect","effect_speed","effect_color","identify"}do
A.zcl_clusters[#A.zcl_clusters+1]=o.cluster_attribute(U,65535-aJ,{name=e..name,endpoint=d,write_only=true,suppress_optimistic_state=true,sender=an})end
aw(A,{m.create_fingerprint("Signify Netherlands B.V.","LCA016"),m.create_fingerprint("Signify Netherlands B.V.","LCA017"),m.create_fingerprint("Signify Netherlands B.V.","LCG008"),m.create_fingerprint("Signify Netherlands B.V.","929004294901"),m.create_fingerprint("Signify Netherlands B.V.","929004294903")})return{id="zcl.lights.philips_recent",registrations=ao}
