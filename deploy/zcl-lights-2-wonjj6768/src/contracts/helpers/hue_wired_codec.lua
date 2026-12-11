local b={}b.modes={"single_rocker","single_push_button","dual_rocker","dual_push_button"}b.effects={"blink","breathe","okay","channel_change","candle","sunset","sunrise","sparkle","opal","glisten","underwater","cosmos","sunbeam","enchant","none","finish_effect","stop_effect","stop_hue_effect"}b.native_effects={candle=1,sunrise=9,sparkle=10,opal=11,glisten=12,sunset=13,underwater=14,cosmos=15,sunbeam=16,enchant=17}local h={[0]="none"}for B,a in pairs(b.native_effects)do h[a]=B end
function b.native_effect(a)
return b.native_effects[a]
end
function b.mode_from(o,_,l)
if l and l.zb_rx then
local t=false
for _,n in ipairs(l.zb_rx.body.zcl_body.attr_records or{})do
if n.attr_id.value==52 then
if not n.data_type or n.data_type.value~=48 then return end
t=true
break
end
end
if not t then return end
end
if type(o)=="number"and o%1==0 then return b.modes[o+1]end
end
function b.mode_to(a)
for z,A in ipairs(b.modes)do if A==a then return z-1 end end
end
function b.notification(x,y)
local r,action=({[1]="left",[2]="right"})[x],({[0]="press","hold","press_release","hold_release"})[y]if r and action then return r .."_"..action,r,({[1]="held",[2]="pushed"})[y]end
end
function b.notification_payload(payload)
if type(payload)~="string"or #payload~=8 then return end
return b.notification(payload:byte(1),payload:byte(5))
end
function b.level_to(a)
if type(a)~="number"or a~=a or a<0 or a>100 then return end
local o=math.floor(a*254/100+0.5)return o==1 and 2 or o
end
function b.level_from(a)
if type(a)=="number"and a>=0 and a<=254 and a%1==0 then
return math.floor(a*100/254+0.5)end
end
function b.effect(a)
local g=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[a]if a=="none"or a=="stop_hue_effect"or a=="finish_effect"or a=="stop_effect"then
return string.char(32,0,0),g and string.char(g,0),"none"elseif b.native_effects[a]then
return string.char(33,0,1,b.native_effects[a]),nil,a
elseif g then return nil,string.char(g,0)end
end
function b.speed(a)
if type(a)~="number"or a~=a or a<0 or a>1 then return end
return string.char(128,0,math.floor(a*255))
end
function b.identify(a)
if type(a)=="number"and a%1==0 and a>=1 and a<=30 then
return string.pack("<I2",a)end
end
function b.native_from(a)
if type(a)~="string"or #a<2 then return end
local s,c=string.unpack("<I2",a)if s&65024~=0 then return end
local d={}for _,m in ipairs{{1,1},{2,1},{4,2},{8,4},{16,2},{32,1},{256,0},{128,1},{64,2}}do
if s&m[1]~=0 then
local p=m[2]if m[1]==256 then
if c>#a then return end
p=a:byte(c)+1
end
if c+p-1>#a then return end
d[m[1]]=a:sub(c,c+p-1)c=c+p
end
end
if c~=#a+1 then return end
local i={}if d[1]and d[1]:byte()<=1 then i.switch=d[1]:byte()==1 end
if d[2]then i.level=b.level_from(d[2]:byte())end
if d[32]then i.effect=h[d[32]:byte()]end
if d[128]then i.speed=d[128]:byte()/255 end
return i
end
function b.frame(u,payload,q,e,j,k)
local v=(j and 1 or 0)|(e and 4 or 0)|(k and 16 or 0)return string.char(v)..(e and string.pack("<I2",e)or"")..
string.char(q,u)..payload
end
return b
