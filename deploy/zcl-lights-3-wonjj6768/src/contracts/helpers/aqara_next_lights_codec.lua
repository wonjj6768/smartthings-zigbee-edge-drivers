local M,ai={},math.floor
local function d(v)return ai(v+0.5)end
function M.number(v,B,high,N)
return type(v)=="number"and v==v and v>=B and v<=high
and(not N or math.abs(v/N-d(v/N))<0.000001)
end
function M.level_to_wire(v)
if M.number(v,0,100,1)then return d(v*254/100)end
end
function M.level_from_wire(v)
if M.number(v,0,254,1)then return d(v*100/254)end
end
function M.kelvin_to_mired(v)
if M.number(v,2000,9009,1)then return math.max(111,math.min(500,d(1000000/v)))end
end
function M.mired_to_kelvin(v)
if M.number(v,111,500,1)then return d(1000000/v)end
end
function M.startup(v)
if v==65535 or M.number(v,111,500,1)then return v end
end
function M.fade(v)
if M.number(v,0,10,0.5)then return d(v*10)end
end
function M.option(at,ao,H)
if not M.number(at,0,255,1)or(H~="on"and H~="off")then return end
return(at&(255~ao))|(H=="on"and ao or 0)
end
function M.hsv_to_rgb(h,s)
if not M.number(h,0,100)or not M.number(s,0,100)then return end
local ac=(h%100)*6/100
local i,f,B=ai(ac),ac%1,1-s/100
local ae,up=1-s/100*f,1-s/100*(1-f)local ap=({{1,up,B},{ae,1,B},{B,1,up},{B,ae,1},{up,B,1},{1,B,ae}})[i+1]return ap[1]*255,ap[2]*255,ap[3]*255
end
function M.rgb_to_xy(r,g,b)
if not M.number(r,0,255)or not M.number(g,0,255)or not M.number(b,0,255)then return end
local function F(v)
v=v/255
return v>0.04045 and((v+0.055)/1.055)^ 2.4 or v/12.92
end
r,g,b=F(r),F(g),F(b)local x,y,z=r*0.4124564+g*0.3575761+b*0.1804375,r*0.2126729+g*0.7151522+b*0.072175,r*0.0193339+g*0.119192+b*0.9503041


if x+y+z==0 then return end
return x/(x+y+z),y/(x+y+z)
end
local function k(r,g,b,F)
if not M.number(r,0,255)or not M.number(g,0,255)or not M.number(b,0,255)then return end
local function u(v)
v=v/255
if not F then return v end
return v>0.04045 and((v+0.055)/1.055)^ 2.4 or v/12.92
end
r,g,b=u(r),u(g),u(b)local X,Y,Z=r*0.664511+g*0.154324+b*0.162028,r*0.283881+g*0.668433+b*0.047685,r*0.000088+g*0.07231+b*0.986039


if X+Y+Z==0 then return end
return d(X/(X+Y+Z)*10000)/10000,d(Y/(X+Y+Z)*10000)/10000
end
function M.xy_to_hsv(x,y)
if not M.number(x,0,65279,1)or not M.number(y,1,65279,1)then return end
x,y=d(x/65535*10000)/10000,d(y/65535*10000)/10000
if y==0 then return end
local X,Z=x/y,(1-x-y)/y
local r,g,b=math.max(0,1.656492*X-0.354851-0.255038*Z),math.max(0,-0.707196*X+1.655397+0.036152*Z),math.max(0,0.051713*X-0.121364+1.01153*Z)local high,B=math.max(r,g,b),math.min(r,g,b)local E,h=high-B,0
if E~=0 then
if high==r then h=((g-b)/E)%6
elseif high==g then h=(b-r)/E+2
else h=(r-g)/E+4 end
end
return(d(h*60)%360)/3.6,high==0 and 0 or d(E*100/high)
end
function M.color_xy(a,n)
local x,y
if type(a)=="string"then
local aj=a:match"^#?(%x%x%x%x%x%x)$"if not aj then return end
local q=n and k or M.rgb_to_xy
x,y=q(tonumber(aj:sub(1,2),16),tonumber(aj:sub(3,4),16),tonumber(aj:sub(5,6),16),true)elseif type(a)=="table"then
if a.x~=nil then
if not M.number(a.x,0,1)or not M.number(a.y,0,1)then return end
x,y=a.x,a.y
elseif a.r~=nil then
local q=n and k or M.rgb_to_xy
x,y=q(a.r,a.g,a.b,true)elseif a.hue~=nil then
local h=a.hue
if not n then
if not M.number(h,0,360)then return end
h=h/3.6
end
local r,g,b=M.hsv_to_rgb(h,a.saturation==nil and 100 or a.saturation)if r then
local q=n and k or M.rgb_to_xy
x,y=q(r,g,b,false)end
elseif a.hex~=nil then return M.color_xy(a.hex,n)end
end
if not x then return end
return d(x*65535),d(y*65535)
end
local function uint(ar,v,am)
assert(M.number(v,0,0xffffffff,1),"CBOR unsigned integer")local w=ar<<5
if am then return string.char(w|26)..string.pack(">I4",v)end
if v<24 then return string.char(w|v)elseif v<256 then return string.char(w|24,v)elseif v<65536 then return string.char(w|25)..string.pack(">I2",v)else return string.char(w|26)..string.pack(">I4",v)end
end
M.cbor_uint=uint
M.effects={breathing=1,twinkle=2,rainbow_fade=3,color_fade=5,segment_fade=6,wave=7,running_wave=8,hard_switch=9,marquee=10,marquee_2=11,marquee_fast=12,marquee_reverse=13,alternating_dim=15,color_wipe=16,comet=17,comet_reverse=18,fill=19}
local function Q(a,W)
local x,y=M.color_xy(a)assert(x,"scene color must be a nonblack RGB/HS/XY color")return(W and"\xa2\x09\x01"or"\xa1").."\x04"..uint(0,(x<<16)|y,true)
end
local function A(af,ax,e,W)
assert(type(e)=="table"and #e>=1 and #e<=23,"colors must have 1..23 entries")local t={af,string.char(ax,128+#e)}for _,a in ipairs(e)do t[#t+1]=Q(a,W)end
local J=table.concat(t)assert(#J<=70,"scene exceeds 70 unfragmented bytes")return J
end
function M.static_scene(L,e)
assert(L=="repeat"or L=="stretch"or L=="gradient","invalid scene mode")local C=L=="repeat"local af="\x01\x00"..(C and"\xa4\x00\x03\x01\x01"or
"\xa5\x00\x03\x01\x02\x0e"..(L=="gradient"and"\xf5"or"\xf4"))assert(type(e)=="table","scene colors required")return A(af .."\x0f"..uint(0,#e),16,e,C)
end
function M.effect_scene(K,G,e)
local id=type(K)=="string"and M.effects[K]or K
assert(M.number(id,1,19,1)and id~=4 and id~=14,"effect has no evidenced ID")G=G==nil and 50 or G
assert(M.number(G,1,100,1),"speed must be 1..100")assert(type(e)=="table","effect colors required")return A("\x01\x00\xa5\x00\x01\x07"..uint(0,id).."\x08"..uint(0,G).."\x13"..uint(0,#e),20,e,false)
end
function M.segments(U)
assert(type(U)=="table"and #U>0,"segment list required")local aa={}for _,T in ipairs(U)do
assert(type(T)=="table"and M.number(T.segment,1,18,1),"segment must be 1..18")local c=T.color
assert(type(c)=="table"and M.number(c.r,0,255)and M.number(c.g,0,255)and M.number(c.b,0,255),"segment RGB must be 0..255")local x,y=M.rgb_to_xy(c.r,c.g,c.b)aa[T.segment]=x and(d(x*65535)<<16|d(y*65535))or nil
end
local D={}for aq=18,1,-1 do
local V=D[#D]if V and V.xy==aa[aq]then V.count=V.count+1
else D[#D+1]={xy=aa[aq],count=1}end
end
local t={"\x01\x00\xa4\x00\x03\x01\x04\x0f",uint(0,#D),"\x10",uint(4,#D)}for _,al in ipairs(D)do
t[#t+1]=al.xy and"\xa2\x04"..uint(0,al.xy).."\x09"..uint(0,al.count)or"\xa1\x09"..uint(0,al.count)end
local J=table.concat(t)assert(#J<=70,"segment scene requires unverified fragmentation; use fewer runs")return J
end
function M.generic_effect(value)
local id=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[value]if id then return 3,64,string.char(id,0)end
if value=="colorloop"then return 768,1,string.char(1,17,0,0)end
if value=="stop_colorloop"then return 768,1,string.char(0,1,0,0)end
end
function M.motion(kind,value)
local N,S=kind:match"_step$"~=nil,kind:match"^temp_"~=nil

local ak=S and 65535 or N and 255 or 254
if not M.number(value,-ak,ak,1)then return end
local p=math.abs(value)if kind=="level_move"then
if value==0 then return 8,3,"\x00\x00"end
return 8,1,string.char(value>0 and 0 or 1,p,0,0)elseif kind=="level_step"then
return 8,2,string.pack("<BBI2BB",value>0 and 0 or 1,p,0,0,0)elseif kind=="temp_move"then
return 768,75,string.pack("<BI2I2I2BB",value==0 and 0 or value>0 and 1 or 3,value==0 and 1 or p,0,600,0,0)elseif kind=="temp_step"then
return 768,76,string.pack("<BI2I2I2I2BB",value>0 and 1 or 3,p,0,0,600,0,0)elseif kind=="hue_move"or kind=="sat_move"then
return 768,kind=="hue_move"and 1 or 4,string.char(value==0 and 0 or value>0 and 1 or 3,value==0 and 1 or p,0,0)elseif kind=="hue_step"or kind=="sat_step"then
return 768,kind=="hue_step"and 2 or 5,string.char(value>0 and 1 or 3,p,0,0,0)end
end
return M
