local a,l={},string.pack
local function b(v,F,C)
return type(v)=="number"and v>=F and v<=C and v%1==0
end
a.integer=b
local function j(c,B)
if c==nil then return 0 end
if type(c)~="number"or not(c>=0 and c<=B/10)then return end
local t=math.floor(c*10+0.5)if math.abs(t-c*10)<=1e-8 then return t end
end
function a.transition(c)
if c~=nil then return j(c,65535)end
end
function a.timed(G,E)
if G==nil then return end
local t,w=j(G,65534),j(E,65534)if t and w then return l("<BI2I2",0,t,w)end
end
function a.percent(n)
if b(n,0,100)then return math.min(254,math.floor(n*255/100+0.5))end
end
function a.level_from(f)
if b(f,0,254)then return math.floor(f*100/254+0.5)end
end
function a.level(f,c,r)
local g=j(c,65535)if not g or not b(f,0,254)then return end
if f==1 or(f==0 and r)then f=2 end
return l("<BI2BB",f,g,0,0)
end
function a.level_move(rate,z)
if not b(rate,-255,255)then return end
if rate==0 then return 3,"\0\0"end
return z and 5 or 1,l("BBBB",rate>0 and 0 or 1,math.abs(rate),0,0)
end
function a.level_step(m,c)
local g=j(c,65535)if g and b(m,-255,255)then
return l("<BBI2BB",m>0 and 0 or 1,math.abs(m),g,0,0)end
end
function a.kelvin(f)
if b(f,153,454)then return math.floor(1000000/f+0.5)end
end
function a.mired(s)
if b(s,2203,6536)then return math.floor(1000000/s+0.5)end
end
function a.mired_percent(n)
if b(n,0,100)then return 153+math.floor(n*301/100+0.5)end
end
function a.cct(f,c)
local g=j(c,65535)if g and b(f,153,454)then return l("<I2I2BB",f,g,0,0)end
end
function a.cct_step(m,c)
local g=j(c,65535)if g and b(m,-65535,65535)then
return l("<BI2I2I2I2BB",m>0 and 1 or 3,math.abs(m),g,0,600,0,0)end
end
function a.cct_move(rate,i,h)
if i==nil then i=0 end
if h==nil then h=600 end
if not b(rate,-65535,65535)or not b(i,0,65535)or not b(h,0,65535)or i>=h then return end
local D=rate==0 and 0 or(rate>0 and 1 or 3)return l("<BI2I2I2BB",D,rate==0 and 1 or math.abs(rate),i,h,0,0)
end
function a.legacy_move(k,rate)
if rate==nil then rate=55 end
if not b(rate,1,65535)then return end
if k=="up"then return a.cct_move(rate,153,370)end
if k=="down"then return a.cct_move(-rate,153,370)end
if k=="stop"then return a.cct_move(0,153,370)end
end
local p={coolest=153,cool=250,neutral=370,warm=454,warmest=454}
function a.preset(v)return p[v]end
function a.startup_mired(v)
if v==65535 or b(v,153,454)then return v end
end
local u={[0]="off",[1]="on",[2]="toggle",[255]="previous"}
function a.power_from(f)return u[f]end
function a.power_to(v)
for f,A in pairs(u)do if v==A then return f end end
end
local q={blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255}
function a.effect(y)
if q[y]then return string.char(q[y],0)end
end
function a.identify(o)
if b(o,1,30)then return l("<I2",o)end
end
return a
