local G=require"st.json"
local function j(t,i,blue)
local function m(a)return a>0.04045 and((a+0.055)/1.055)^ 2.4 or a/12.92 end
t,i,blue=m(t),m(i),m(blue)local x,y=t*0.664511+i*0.154324+blue*0.162028,t*0.283881+i*0.668433+blue*0.047685

local E=x+y+t*0.000088+i*0.07231+blue*0.986039
if E==0 then return 0,0 end
return math.floor(x/E*10000+0.5)/10000,math.floor(y/E*10000+0.5)/10000
end
local function o(a)
if type(a)=="string"and a:match"^#?%x%x%x%x%x%x$"then
local B=a:gsub("^#","")return j(tonumber(B:sub(1,2),16)/255,tonumber(B:sub(3,4),16)/255,tonumber(B:sub(5,6),16)/255)end
if type(a)=="string"then
local H,A=pcall(G.decode,a)if not H then return end
a=A
end
if type(a)~="table"then return end
if type(a.x)=="number"and type(a.y)=="number"then return a.x,a.y end
if a.hex then return o(a.hex)end
if type(a.rgb)=="string"then
local t,i,blue=a.rgb:match"^([^,]+),([^,]+),([^,]+)$"a={r=tonumber(t),g=tonumber(i),b=tonumber(blue)}end
if type(a.r)=="number"and type(a.g)=="number"and type(a.b)=="number"then
return j(a.r/255,a.g/255,a.b/255)end
for _,p in ipairs{"hsv","hsb","hsl"}do
if type(a[p])=="string"then
local w,d,F=a[p]:match"^([^,]+),([^,]+),([^,]+)$"a={h=tonumber(w),s=tonumber(d),[p=="hsl"and"l"or"v"]=tonumber(F)}break
end
end
if a.hue==nil and a.h==nil and a.saturation==nil and a.s==nil then return end
local w,d,brightness=tonumber(a.hue or a.h)or 0,tonumber(a.saturation or a.s)or 100,tonumber(a.value or a.v or a.brightness or a.b)or 100

if a.l~=nil then
local f=tonumber(a.l)/100
local e=f+d/100*math.min(f,1-f)d=e==0 and 0 or 200*(1-f/e)brightness=e*100
end
w,d,brightness=(w%360)/60,d/100,brightness/100
local D,q,z=math.floor(w),w%1,brightness*(1-d)
local n,u=brightness*(1-d*q),brightness*(1-d*(1-q))local C=({{brightness,u,z},{n,brightness,z},{z,brightness,u},{z,n,brightness},{u,z,brightness},{brightness,z,n}})[D+1]return j(C[1],C[2],C[3])
end
return{convert=o}
