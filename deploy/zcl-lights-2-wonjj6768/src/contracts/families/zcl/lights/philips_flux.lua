local w,E,i,W,o,aQ,at,aM,aL=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.capabilities",require"st.zigbee.data_types",require"st.json",require"st.utils.safe_xy_to_hsv",require"contracts.helpers.hue_flux_rx",require"log"local Y,G=i.definition_registry()local ab,aU={candle=1,fireplace=2,colorloop=3,sunrise=9,sparkle=10,opal=11,glisten=12,sunset=13,underwater=14,cosmos=15,sunbeam=16,enchant=17},{linear=0,scattered=2,mirrored=4}
local function k(e)return e:get_endpoint(768)end
local function aj(e)return e:get_endpoint(64515)end
local function aq(e)return e:get_endpoint(8)end
local aT={blossom="50010400135000000039d553d2955ba5287a9f697e25fb802800",crocus="50010400135000000050389322f97f2b597343764cc664282800",precious="5001040013500000007fa8838bb9789a786d7577499a773f2800",narcissa="500104001350000000b0498a5c0a888fea89eb0b7ee15c742800",beginnings="500104001350000000b3474def153e2ad42e98232c7483292800",first_light="500104001350000000b28b7900e959d3f648a614389723362800",horizon="500104001350000000488b7d6cbb750c6642f1133cc4033c2800",valley_dawn="500104001350000000c1aa7de03a7a8ce861c7c4410d94412800",sunflare="500104001350000000d0aa7d787a7daf197590154d6c14472800",emerald_flutter="5001040013500000006a933977e34bb0d35e916468f246792800",memento="500104001350000000f87318a3e31962331ec3532cceea892800",resplendent="500104001350000000278b6d257a58efe84204273a35f5252800",scarlet_dream="500104001350000000b02c654e4c5b45ab51fb0950d6c84d2800",lovebirds="50010400135000000053ab84ea1a7e35fb7c098c73994c772800",smitten="500104001350000000fe7b70a74b6aa42b65811b60550a592800",glitz_and_glam="500104001350000000cc193cb9b845bad9521d1c77bf6c712800",promise="500104001350000000258b606eca6b28d6382db445df26812800",ruby_romance="5001040013500000000edb63cbcb6bac0c670b2d58204e572800",city_of_love="50010400135000000055830e5cf31b6aa339d2ec70908b802800",honolulu="500104001350000000dbfd59866c6378ec6c45cc765c0a822800",savanna_sunset="50010400135000000005ae65c38c6c6b4b7573ca820fc9832800",golden_pond="5001040013500000007e4a88cc4a8605db8728ec7b666c792800",runy_glow="50010400135000000095bb53ac2a56eb99591e095c54985e2800",tropical_twilight="500104001350000000408523a0b636e777524c0a71a76c6e2800",miami="50010400135000000022ec61e6d94902d83766c3305a43182800",cancun="500104001350000000a7eb54673d55944e6265fd6e26bb842800",rio="500104001350000000a26526088c51a74b58ea6b7137ba892800",chinatown="500104001350000000b33e5b408e59d90d5b4c6c6360ac792800",ibiza="500104001350000000014d6d708c73827b7b6c7a8887f98a2800",osaka="500104001350000000d649510b5c4deb7c5d8b6d6d2b9b802800",tokyo="500104001350000000d1c311665331d3451fd59c4e394c7b2800",motown="50010400135000000055730e5db3156623306c533d7a235c2800",fairfax="50010400135000000072d34a3664477d7a61581d5fc08e5b2800",galaxy="500104001350000000a6cb638b2a4f8cfa549bb9549ff73a2800",starlight="5001040013500000008d897134a9653ec854d2963ed1d4282800",["blood moon"]="500104001350000000202a6987c8599ee647ec632779c3142800",artic_aurora="50010400135000000082548922057511046571c32d5b93192800",moonlight="50010400135000000055730e5e9320c1832e96243ebec7652800",nebula="50010400135000000026c852e106460d653ee745342964142800",sundown="500104001350000000f37c68157c6d8efa755ac5512e24332800",blue_lagoon="50010400135000000088c3623975699ea672a0c8831ada6d2800",palm_beach="5001040013500000005ec4679ba56077f85a80ea64639c6a2800",lake_placid="5001040013500000002eab69239a692d996552c54c39743a2800",mountain_breeze="500104001350000000df843d2355419195465a98674ca97b2800",lake_mist="500104001350000000e3286f39b96859f86266e54ded943f2800",ocean_dawn="5001040013500000005cf9779da97105b96b07485e32564a2800",frosty_dawn="5001040013500000006d6883bca87e3029758ec9722d6a722800",sunday_morning="5001040013500000002c586dc6f87345997c63f983f777892800",emerald_isle="500104001350000000e535628dc57ed2667d8b687d1e2a812800",spring_blossom="500104001350000000a8b75fd0c75826b851a7094d305b652800",midsummer_sun="500104001350000000002984799984dd29848eba836c0b7f2800",autumn_gold="500104001350000000435a7817aa7ba3f979a8a981f3c9852800",spring_lake="5001040013500000004a976d3347736e677561b77a4b07812800",winter_mountain="5001040013500000002c555c68c55d7c555ef165606136622800",midwinter="500104001350000000bda5532c554dbd254cd5a4428d94392800",amber_bloom="500104001350000000739d67f2bc7372ec78a0ab78be8a6f2800",lily="5001040013500000009cfc76c5ab793d4a6a1a9b586b9c522800",painted_sky="500104001350000000d1c424c3d63783384c3f7a6a83bd6d2800",winter_beauty="500104001350000000e2335ea7b4942467952db986a7ab7b2800",orange_fields="500104001350000000409c69694c79eafa88498a8fb867aa2800",forest_adventure="50010400135000000023999bbd76b363d4b674d3415fb3222800",blue_planet="50010400135000000037a7a3a403b489737b2b746e6873362800",soho="500104001350000000c52c4e220b6eed8a53d404192b04782800",vapor_wave="500104001350000000e1c32401251acb183ac31b8051ea842800",magneto="50010400135000000077b3286d9340b9e3662d99943c9b852800",tyrell="500104001350000000ef4419a898370ea84698353574434e2800",disturbia="50010400135000000084f371a4845e6998388c3b4f57ce582800",hal="50010400135000000075f351a6244cf6dc5d480c658cda862800",golden_star="5001040013500000007a4a8702eb8372ac7892cd61d51e5c2800",under_the_tree="5001040013500000001de498b9a3cc0c9b8563bb6cc1ae5d2800",silent_night="5001040013500000009e296a245a6f660a75086b70953b6e2800",rosy_sparkle="500104001350000000810967c63a6cb2aa5ea7094eddd73c2800",festive_fun="5001040013500000005a9318de53123e9414fdcc67839d612800",colour_burst="500104001350000000f2731ff0c6266a6c64246e57d4f98f2800",crystalline="5001040013500000006ea96a92a85e58074e18543d9cf3332800"}
local function O(au,L,blue,S)
if S then
local function ao(d)return d>0.04045 and((d+0.055)/1.055)^ 2.4 or d/12.92 end
au,L,blue=ao(au),ao(L),ao(blue)end
local x,y=au*0.664511+L*0.154324+blue*0.162028,au*0.283881+L*0.668433+blue*0.047685

local aY=x+y+au*0.000088+L*0.07231+blue*0.986039
if aY==0 then return 0,0 end
return x/aY,y/aY
end
local function P(d,S)
if type(d)=="string"and d:match"^#?%x%x%x%x%x%x$"then
local aE=d:gsub("^#","")return O(tonumber(aE:sub(1,2),16)/255,tonumber(aE:sub(3,4),16)/255,tonumber(aE:sub(5,6),16)/255,S)end
if type(d)=="string"then d=aQ.decode(d)end
if type(d)~="table"then return nil end
if d.x~=nil and d.y~=nil then return tonumber(d.x),tonumber(d.y),true end
if d.hex~=nil then return P(d.hex,S)end
if d.rgb~=nil then
local r,g,b=d.rgb:match"^([^,]+),([^,]+),([^,]+)$"return O(tonumber(r)/255,tonumber(g)/255,tonumber(b)/255,S)end
if d.r~=nil and d.g~=nil and d.b~=nil then return O(d.r/255,d.g/255,d.b/255,S)end
for _,ax in ipairs{"hsv","hsb","hsl"}do
if d[ax]~=nil then
local h,s,bc=d[ax]:match"^([^,]+),([^,]+),([^,]+)$"d={h=tonumber(h),s=tonumber(s),[ax=="hsl"and"l"or"v"]=tonumber(bc)}break
end
end
if d.hue==nil and d.h==nil and d.saturation==nil and d.s==nil then return nil end
local aF,saturation=tonumber(d.hue or d.h)or 0,tonumber(d.saturation or d.s)or 100
if d.l~=nil then
local N=tonumber(d.l)/100
local j=N+saturation/100*math.min(N,1-N)saturation=j==0 and 0 or 200*(1-N/j)d.v=j*100
end
aF,saturation=(aF%360)/60,saturation/100
local j=tonumber(d.brightness or d.v or d.b or d.value)or 100
j=j/100
local aX,ay=math.floor(aF),aF%1
local aG,ap,aB=j*(1-saturation),j*(1-saturation*ay),j*(1-saturation*(1-ay))local aW=({{j,aB,aG},{ap,j,aG},{aG,j,aB},{aG,ap,j},{aB,aG,j},{j,aG,ap}})[aX+1]return O(aW[1],aW[2],aW[3],S)
end
local function aO(x,y)
if y==0 then return"#000000"end
local X,Z=x/y,(1-x-y)/y
local au,L,blue=X*1.656492-0.354851-Z*0.255038,-X*0.707196+1.655397+Z*0.036152,X*0.051713-0.121364+Z*1.01153
local as=math.max(au,L,blue,1)return string.format("#%02x%02x%02x",math.floor(math.max(0,au/as)*255+0.5),math.floor(math.max(0,L/as)*255+0.5),math.floor(math.max(0,blue/as)*255+0.5))
end
local function u(e,f,aS,d)
e:emit_component_event(f.component or{id=f.component_id or"main"},aS(e,d))
end
local function D(e,I)
w.read_attribute(e,64515,2,I,4107)
end
local function T(e,d,f)
if f.typed_value==nil or f.typed_value.ID~=o.OctetString.ID then return end
local p=aM.decode(d)if p==nil then
aL.info"Hue Flux ignored incomplete or out-of-contract native state"return
end
if p[1]then u(e,f,E.switch(),p[1]:byte()==1)end
if p[2]then u(e,f,E.level(),math.floor(p[2]:byte()*100/254+0.5))end
if p[4]then
u(e,f,E.color_temperature(),math.floor(1000000/string.unpack("<I2",p[4])+0.5))end
if p[8]then
local x,y=string.unpack("<I2I2",p[8])local aF,saturation=at(x,y)u(e,f,E.color_hue(),aF);u(e,f,E.color_saturation(),saturation)end
if p[32]then
local K=p[32]:byte()local effect=K==0 and"none"or nil
for name,bd in pairs(ab)do if bd==K then effect=name end end
if effect~=nil then
e:set_field("philips_flux_observed_effect",effect,{persist=true})e:set_field("philips_flux_requested_effect",nil)u(e,f,E.hueFluxEffect(),effect)end
end
if p[256]then
local az=p[256]local _,ba,V=az:byte(1,3)local m={}for M=0,(ba>>4)-1 do
local a,b,c=az:byte(6+M*3,8+M*3)m[#m+1]=aO(((b&15)*256+a)/4095*0.7347,(c*16+(b>>4))/4095*0.8264)end
e:set_field("philips_flux_observed_gradient",m,{persist=true})u(e,f,E.hueFluxGradient(),aQ.encode(m))local am=V==2 and"scattered"or V==4 and"mirrored"or"linear"e:set_field("philips_flux_observed_style",am,{persist=true})u(e,f,E.hueFluxGradientStyle(),am)end
if p[128]then
local K=p[128]:byte()u(e,f,E.hueFluxEffectSpeed(),K/255)end
if p[64]then
local av,ak=p[64]:byte(1,2)if av<=248 then u(e,f,E.hueFluxGradientScale(),av/8)end
if ak<=248 then u(e,f,E.hueFluxGradientOffset(),ak/8)end
end
end
local function ag(m,V,transition)
if type(m)~="table"or #m<1 or #m>9 then return nil end
local q={}for M=#m,1,-1 do
if type(m[M])~="string"or not m[M]:match"^#?%x%x%x%x%x%x$"then return nil end
local x,y=P(m[M],false)x,y=math.floor(x*4095/0.7347+0.5),math.floor(y*4095/0.8264+0.5)q[#q+1]=string.char(x&255,((y&15)<<4)|(x>>8),y>>4)end
if transition~=nil and tonumber(transition)==nil then return nil end
local be=transition==nil and 4 or math.max(0,math.min(65535,math.floor(tonumber(transition)*10+0.5)))return string.pack("<I2I2BBBB",336,be,4+#m*3,#m<<4,aU[V]or 0,0).."\0"..table.concat(q)..string.char(#m<<3,0)
end
local function aC(e,ar,d,f)
local name,I=ar.name,e:get_endpoint(64515)
local function J(q)return w.send_raw_cluster_command(e,64515,0,q,I,nil,4107)end
if name=="philips_flux_identify"then return w.send_raw_cluster_command(e,3,0,string.pack("<I2",3),e:get_endpoint(3))end
if name=="philips_flux_effect"then
local U,effect=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[d],d
local Q
if d=="none"or d=="stop_hue_effect"or d=="finish_effect"or d=="stop_effect"then
Q,effect=J(string.char(32,0,0)),"none"if U~=nil then w.send_raw_cluster_command(e,3,64,string.char(U,0),e:get_endpoint(3))end
elseif ab[d]~=nil then
Q=J(string.char(33,0,1,ab[d]))
e.thread:call_with_delay(1,function()D(e,I)end)
elseif U~=nil then
local aD=w.send_raw_cluster_command(e,3,64,string.char(U,0),e:get_endpoint(3))Q=aD
else return false end
if Q~=false and Q~=nil then e:set_field("philips_flux_requested_effect",effect)end
return Q
end
if name=="philips_flux_effect_speed"then
if type(d)~="number"or d<0 or d>1 or d~=d then return false end
return J(string.char(128,0,math.floor(d*255)))end
if name=="philips_flux_gradient_scale"or name=="philips_flux_gradient_offset"then
if type(d)~="number"or d<0 or d>31 or d*8%1~=0 then return false end
local av,ak=name=="philips_flux_gradient_scale"and d or 1,name=="philips_flux_gradient_offset"and d or 0
return J(string.char(64,0,math.floor(av*8+0.5),math.floor(ak*8+0.5)))end
if name=="philips_flux_effect_color"then
local x,y,aI=P(d,true)if x==nil or y==nil then return false end
if not aI then x,y=math.floor(x*10000+0.5)/10000,math.floor(y*10000+0.5)/10000 end
local ai=ab[e:get_field"philips_flux_requested_effect"or e:get_field"philips_flux_observed_effect"]local q=string.pack("<I2I2I2",ai~=nil and 40 or 8,math.floor(math.max(0,math.min(1,x))*65535),math.floor(math.max(0,math.min(1,y))*65535))if ai~=nil then q=q ..string.char(ai)end
local Q=J(q)
if ai~=nil then e.thread:call_with_delay(1,function()D(e,I)end)end
return Q
end
if name=="philips_flux_gradient_scene"then
local aE=aT[d]if aE==nil then return false end
return J((aE:gsub("%x%x",function(bf)return string.char(tonumber(bf,16))end)))
end
local m,transition,V=nil,nil,e:get_field"philips_flux_observed_style"or"linear"if name=="philips_flux_gradient_style"then
V=d
local aA=e:get_field"philips_flux_observed_gradient"if type(aA)=="table"then
m={}for _,aZ in ipairs(aA)do m[#m+1]=aZ end
end
aL.info("Hue Flux gradient style observed color count: "..(type(m)=="table"and tostring(#m)or"unavailable"))elseif name=="philips_flux_gradient"then
local ac=aQ.decode(d)if type(ac)~="table"then return false end
m,transition=ac.colors or ac,ac.transition
else return false end
local q=ag(m,V,transition)if q==nil then return false end
local Q=J(q)return Q
end
local function aR(e,_,d,f)
return w.send_raw_cluster_command(e,768,64,string.pack("<I2BI2BB",math.floor(d*65535/100+0.5),0,0,0,0),f.endpoint)
end
local function aJ(e,_,d,f)
return w.send_raw_cluster_command(e,768,67,string.pack("<I2BI2BB",math.floor(d.hue*65535/100+0.5),math.floor(d.saturation*254/100+0.5),0,0,0),f.endpoint)
end
local function ad(f)
local B=f.zb_rx
local an=B and B.body and B.body.zcl_body
for _,z in ipairs(an and an.attr_records or{})do
if z.attr_id.value==15 and z.data==f.typed_value then
return z.data_type and z.data_type.value
end
end
end
local function al(e,d,f)
if f.typed_value==nil or f.typed_value.ID~=o.Bitmap8.ID then return end
if ad(f)~=o.Bitmap8.ID then return end
if type(d)~="number"or d<0 or d>255 or d%1~=0 then return end
e:set_field("philips_flux_level_options",d)local bb=d&2~=0 and"on"or"off"e:emit_component_event(f.component or{id="main"},W["concertmirror08464.hueFluxDimToWarm"].dimToWarm(bb))
end
local function H(e,n)
e:set_field("philips_flux_dim_pending",nil)if n.timer then e.thread:cancel_timer(n.timer)end
end
local function ah(e,B)
local n=e:get_field"philips_flux_dim_pending"if n==nil or B.address_header.src_endpoint.value~=n.endpoint or
B.address_header.cluster.value~=8 or B.address_header.profile.value~=260 then return end
local aa,an=B.body.zcl_header,B.body.zcl_body
if aa.frame_ctrl:is_cluster_specific_set()or aa.frame_ctrl:is_mfg_specific_set()or
not aa.frame_ctrl:is_direction_set()then return end
if aa.cmd.value==11 and an.cmd.value==0 and an.status.value~=0 then
H(e,n)aL.info"Hue Flux Level Options read rejected; dim-to-warm was not written"elseif aa.cmd.value==1 then
for _,z in ipairs(an.attr_records or{})do
if z.attr_id.value==15 then
H(e,n)if z.status.value~=0 or z.data_type==nil or z.data_type.value~=24
or z.data==nil or z.data.ID~=24 then
aL.info"Hue Flux Level Options read invalid; dim-to-warm was not written"return
end
local K,aw=(z.data.value&253)|(n.value=="on"and 2 or 0),require"st.zigbee.cluster_base"e:send(aw.write_attribute(e,o.ClusterId(8),o.AttributeId(15),o.Bitmap8(K)):to_endpoint(n.endpoint))w.read_attribute(e,8,15,n.endpoint)return
end
end
end
end
local function ae(e,_,d)
if d~="on"and d~="off"then return false end
local n=e:get_field"philips_flux_dim_pending"if n then n.value=d;return true end
n={value=d,endpoint=e:get_endpoint(8)}e:set_field("philips_flux_dim_pending",n)
n.timer=e.thread:call_with_delay(10,function()
if e:get_field"philips_flux_dim_pending"==n then
e:set_field("philips_flux_dim_pending",nil)aL.info"Hue Flux Level Options read timed out; dim-to-warm was not written"end
end)
return w.read_attribute(e,8,15,n.endpoint)
end
local A={profile="lights-philips-flux",auto_on_before_light_command=false,initial_custom_state_query=false,zigbee_message_handler=ah,color_temperature_range={minimum=1000,maximum=20000},capability_commands={{capability_id="concertmirror08464.hueFluxDimToWarm",command_name="setDimToWarm",argument_name="dimToWarm",mapping_name="philips_flux_dim_to_warm"},{capability_id="concertmirror08464.hueFluxStartupColorTemperature",command_name="usePreviousStartupColorTemperature",mapping_name="philips_flux_startup_color_temperature",value="previous"}},zcl_clusters={w.switch{endpoint=k,configure_reporting=false,suppress_optimistic_state=true},w.level{endpoint=k,configure_reporting=false,suppress_optimistic_state=true,
to_device=function(d)local K=math.floor(d*254/100+0.5);return K==1 and 2 or K end},
w.color_temperature{endpoint=k,configure_reporting=false,suppress_optimistic_state=true,
to_device=function(d)return math.max(50,math.min(1000,math.floor(1000000/d+0.5)))end},
w.color_saturation{endpoint=k,configure_reporting=false,suppress_optimistic_state=true},w.color_hue{endpoint=k,configure_reporting=false,suppress_optimistic_state=true,sender=aR},w.color{endpoint=k,suppress_optimistic_state=true,sender=aJ},w.cluster_attribute(768,16384,{name="philips_flux_enhanced_hue",endpoint=k,read_only=true,data_type=o.Uint16,emit=E.color_hue(),
from_device=function(d)return math.floor(d*100/65535+0.5)end}),
w.cluster_attribute(64515,2,{name="philips_flux_native_state",endpoint=aj,read_only=true,data_type=o.OctetString,mfg_code=4107,handler=T}),w.cluster_attribute(6,16387,{name="philips_flux_power_on_behavior",endpoint=k,data_type=o.Enum8,suppress_optimistic_state=true,emit=E.hueFluxPowerOnBehavior(),converter={
from=function(d)return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[d]end,
to=function(d)return({off=0,on=1,toggle=2,previous=255})[d]end
}}),w.cluster_attribute(768,16400,{name="philips_flux_startup_color_temperature",endpoint=k,suppress_optimistic_state=true,data_type=o.Uint16,emit=E.hueFluxStartupColorTemperature(),
from_device=function(d)if d==65535 then return"previous"elseif d>=50 and d<=1000 then return tostring(d)end end,
to_device=function(d)
if d=="previous"then return 65535 end
local K=tonumber(d)if K~=nil and K>=50 and K<=1000 and K%1==0 then return K end
end}),
w.cluster_attribute(8,15,{name="philips_flux_dim_to_warm",endpoint=aq,data_type=o.Bitmap8,configure_reporting=false,suppress_optimistic_state=true,sender=ae,handler=al})},
configure=function(_,e)
for _,aK in ipairs{16394,16395,16396}do w.read_attribute(e,768,aK)end
w.read_attribute(e,8,15)
end,
runtime_start=function(e)
e:emit_component_event({id="main"},W.colorTemperature.colorTemperatureRange{value={minimum=1000,maximum=20000},unit="K"})return true
end,
parent_refresh=function(e)
w.read_attribute(e,8,15)for _,item in ipairs{{6,0},{8,0},{6,16387},{768,0},{768,1},{768,3},{768,4},{768,7},{768,8},{768,16384},{768,16400}}do
w.read_attribute(e,item[1],item[2])end
D(e)return true
end
}for _,ar in ipairs(w.color_xy{endpoint=k,configure_reporting=false})do
A.zcl_clusters[#A.zcl_clusters+1]=ar
end
for M,item in ipairs{{"effect","hueFluxEffect"},{"effect_speed","hueFluxEffectSpeed"},{"effect_color","hueFluxEffectColor"},{"gradient","hueFluxGradient"},{"gradient_scene","hueFluxGradientScene"},{"gradient_style","hueFluxGradientStyle"},{"gradient_scale","hueFluxGradientScale"},{"gradient_offset","hueFluxGradientOffset"},{"identify","hueFluxIdentify"}}do
A.zcl_clusters[#A.zcl_clusters+1]=w.cluster_attribute(64515,65535-M,{name="philips_flux_"..item[1],write_only=true,suppress_optimistic_state=true,sender=aC,emit=E[item[2]]()})end
G(A,{i.create_fingerprint("Signify Netherlands B.V.","929004610603"),i.create_fingerprint("Signify Netherlands B.V.","LCX024"),i.create_fingerprint("Signify Netherlands B.V.","LCX029"),i.create_fingerprint("Signify Netherlands B.V.","929004610401"),i.create_fingerprint("Signify Netherlands B.V.","929004610601"),i.create_fingerprint("Signify Netherlands B.V.","LCX025"),i.create_fingerprint("Signify Netherlands B.V.","929004611102"),i.create_fingerprint("Signify Netherlands B.V.","929004608003"),i.create_fingerprint("Signify Netherlands B.V.","929004276702"),i.create_fingerprint("Signify Netherlands B.V.","929004610602"),i.create_fingerprint("Signify Netherlands B.V.","LCX028")})return{id="zcl.lights.philips_flux",registrations=Y}
