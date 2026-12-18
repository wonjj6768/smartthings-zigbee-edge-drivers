local C={}C.effects={candle=1,fireplace=2,colorloop=3,sunrise=9,sparkle=10,opal=11,glisten=12,sunset=13,underwater=14,cosmos=15,sunbeam=16,enchant=17}C.effect_names={[0]="none"}for an,S in pairs(C.effects)do C.effect_names[S]=an end
C.styles={linear=0,scattered=2,mirrored=4}C.style_names={[0]="linear",[2]="scattered",[4]="mirrored"}
function C.number(v,lo,hi,af)
return type(v)=="number"and v==v and v>=lo and v<=hi
and(not af or math.abs(v/af-math.floor(v/af+0.5))<1e-7)
end
local function m(v)return math.floor(v+0.5)end
local function z(v,lo,hi)return math.max(lo,math.min(hi,v))end
function C.level_to(v)
if not C.number(v,0,100)then return end
local V=m(v*254/100)return V==1 and 2 or V
end
function C.level_from(v)
if C.number(v,0,254,1)then return m(v*100/254)end
end
function C.mired_from(v)
if C.number(v,153,500,1)then return m(1000000/v)end
end
function C.mired_to(v)
if C.number(v,2000,6536)then return z(m(1000000/v),153,500)end
end
function C.startup_from(v)
if v==65535 or C.number(v,153,500,1)then return v end
end
function C.rgb_xy(r,g,b,Y)
if not C.number(r,0,255)or not C.number(g,0,255)or not C.number(b,0,255)then return end
r,g,b=r/255,g/255,b/255
if Y then
local function K(v)return v>0.04045 and((v+0.055)/1.055)^ 2.4 or v/12.92 end
r,g,b=K(r),K(g),K(b)end
local x,y=r*0.664511+g*0.154324+b*0.162028,r*0.283881+g*0.668433+b*0.047685

local aa=x+y+r*0.000088+g*0.07231+b*0.986039
if aa==0 then return 0,0 end
return x/aa,y/aa
end
function C.hex_xy(v,Y)
if type(v)~="string"or not v:match"^#?%x%x%x%x%x%x$"then return end
local ah=v:gsub("^#","")return C.rgb_xy(tonumber(ah:sub(1,2),16),tonumber(ah:sub(3,4),16),tonumber(ah:sub(5,6),16),Y)
end
function C.hs_rgb(h,s,v)
if not C.number(h,0,360)or not C.number(s,0,100)or not C.number(v,0,100)then return end
h,s,v=(h%360)/60,s/100,v/100
local ak,f=math.floor(h),h%1
local a,b,c=v*(1-s),v*(1-s*f),v*(1-s*(1-f))local aj=({{v,c,a},{b,v,a},{a,v,c},{a,b,v},{c,a,v},{v,a,b}})[ak+1]return aj[1]*255,aj[2]*255,aj[3]*255
end
function C.color_xy(v)
if type(v)=="string"then
local x,y=C.hex_xy(v,true)if x then return m(x*10000)/10000,m(y*10000)/10000 end
return
end
if type(v)~="table"then return end
if C.number(v.x,0,1)and C.number(v.y,0,1)then return v.x,v.y end
if v.hex then return C.color_xy(v.hex)end
local r,g,b=v.r,v.g,v.b
if type(v.rgb)=="string"then
r,g,b=v.rgb:match"^([^,]+),([^,]+),([^,]+)$"r,g,b=tonumber(r),tonumber(g),tonumber(b)end
local h,s,brightness=v.hue or v.h,v.saturation or v.s,v.value or v.v or v.brightness
for _,T in ipairs{"hsv","hsb","hsl"}do
if type(v[T])=="string"then
local third
h,s,third=v[T]:match"^([^,]+),([^,]+),([^,]+)$"h,s,third=tonumber(h),tonumber(s),tonumber(third)if T=="hsl"then
if not C.number(s,0,100)or not C.number(third,0,100)then return end
local q=third/100
local V=q+s/100*math.min(q,1-q)s,brightness=V==0 and 0 or 200*(1-q/V),V*100
else brightness=third end
break
end
end
if h~=nil or s~=nil then r,g,b=C.hs_rgb(h or 0,s or 100,brightness or 100)end
if r==nil then return end
local x,y=C.rgb_xy(r,g,b,true)if x then return m(x*10000)/10000,m(y*10000)/10000 end
end
function C.xy_rgb(x,y)
if not C.number(x,0,1)or not C.number(y,0,1)then return end
if y==0 then return 0,0,0 end
local X,Z=x/y,(1-x-y)/y
local r,g,b=X*1.656492-0.354851-Z*0.255038,-X*0.707196+1.655397+Z*0.036152,X*0.051713-0.121364+Z*1.011530
local L=math.max(1,r,g,b)return z(r/L,0,1),z(g/L,0,1),z(b/L,0,1)
end
function C.xy_hs(x,y)
local r,g,b=C.xy_rgb(x,y)if not r then return end
local hi,lo=math.max(r,g,b),math.min(r,g,b)local F,h=hi-lo,0
if F>0 then
if hi==r then h=((g-b)/F)%6
elseif hi==g then h=(b-r)/F+2 else h=(r-g)/F+4 end
end
return h*100/6,hi==0 and 0 or F/hi*100
end
function C.xy_hex(x,y)
local r,g,b=C.xy_rgb(x,y)if not r then return end
return string.format("#%02x%02x%02x",m(r*255),m(g*255),m(b*255))
end
function C.effect(v)
local u=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[v]if v=="none"or v=="stop_hue_effect"or v=="finish_effect"or v=="stop_effect"then
return string.char(32,0,0),u and string.char(u,0)elseif C.effects[v]then return string.char(33,0,1,C.effects[v])elseif u then return nil,string.char(u,0)end
end
function C.speed(v)
if C.number(v,0,1)then return string.char(128,0,math.floor(v*255))end
end
function C.params(Q,H)
if C.number(Q,0,31,0.125)and C.number(H,0,31,0.125)then
return string.char(64,0,m(Q*8),m(H*8))end
end
function C.effect_color(v,G)
local x,y=C.color_xy(v)if x==nil or y==nil then return end
local S=C.effects[G]return string.pack("<I2I2I2",S and 40 or 8,math.floor(x*65535),math.floor(y*65535))..(S and string.char(S)or"")
end
function C.gradient(o,t,transition)
if type(o)~="table"or #o<1 or #o>9 or C.styles[t]==nil then return end
local p=0
for k in pairs(o)do
if type(k)~="number"or k%1~=0 or k<1 or k>#o then return end
p=p+1
end
if p~=#o then return end
if transition~=nil and not C.number(transition,0,6553.5)then return end
local M={}for i=#o,1,-1 do
local x,y=C.hex_xy(o[i],false)if x==nil then return end
x,y=m(z(x/0.7347,0,1)*4095),m(z(y/0.8264,0,1)*4095)M[#M+1]=string.char(x&255,((y&15)<<4)|(x>>8),y>>4)end
return string.pack("<I2I2BBBB",336,transition==nil and 4 or m(transition*10),4+#o*3,#o<<4,C.styles[t],0).."\0"..table.concat(M)..string.char(#o<<3,0)
end
function C.gradient_style(observed,t)
if type(observed)~="string"or C.style_names[C.styles[t]]==nil then return end
return string.pack("<I2",256)..observed:sub(1,2)..string.char(C.styles[t])..observed:sub(4)
end
function C.native_from(v)
if type(v)~="string"or #v<2 then return end
local ag,pos=string.unpack("<I2",v)if ag&65024~=0 then return end
local j={}for _,P in ipairs{{1,1},{2,1},{4,2},{8,4},{16,2},{32,1},{256,0},{128,1},{64,2}}do
if ag&P[1]~=0 then
local A=P[2]if P[1]==256 then
if pos>#v then return end
A=v:byte(pos)+1
end
if pos+A-1>#v then return end
j[P[1]],pos=v:sub(pos,pos+A-1),pos+A
end
end
if pos~=#v+1 then return end
local d={}if j[1]and j[1]:byte()<=1 then d.switch=j[1]:byte()==1 end
if j[2]then d.level=C.level_from(j[2]:byte())end
if j[4]then d.temperature=C.mired_from(string.unpack("<I2",j[4]))end
if j[8]then
local x,y=string.unpack("<I2I2",j[8])if x~=65535 and y~=65535 then d.x,d.y=x/65535,y/65535 end
end
if j[16]then d.transition=string.unpack("<I2",j[16])/10 end
if j[32]then d.effect=C.effect_names[j[32]:byte()]end
if j[128]then d.speed=j[128]:byte()/255 end
if j[64]then
local Q,H=j[64]:byte(1,2)d.scale,d.offset=Q/8,H/8
end
if j[256]then
local f=j[256]if #f<5 then return end
local A,E,t=f:byte(1,3)local p=E>>4
if p<1 or p>9 or E&15~=0 or A~=4+3*p
or #f~=A+1 or C.style_names[t]==nil or f:byte(4)~=0 or f:byte(5)~=0 then return end
d.colors,d.xy,d.style,d.gradient_raw={},{},C.style_names[t],f
for i=0,p-1 do
local a,b,c=f:byte(6+i*3,8+i*3)local x,y=((b&15)*256+a)/4095*0.7347,(c*16+(b>>4))/4095*0.8264
d.colors[#d.colors+1],d.xy[#d.xy+1]=C.xy_hex(x,y),{x=x,y=y}end
end
return d
end
return C
