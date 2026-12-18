local d,p,m={},{[0]="led","incandescent","halogen"},{[0]="off","on","previous"}
local function e(a)return math.floor(a+0.5)end
local function f(a,v,u)
return type(a)=="number"and a>=v and a<=u and a%1==0
end
local function j(t,a)
for i=0,2 do if t[i]==a then return i end end
end
function d.state_to(a)
if type(a)=="boolean"then return a end
end
function d.level_to(a)
if f(a,0,254)then return e(10+a*990/254)end
end
function d.percent_to(a)
if f(a,0,100)then return d.level_to(e(a*254/100))end
end
function d.percent_from(q)
if f(q,0,254)then return e(q*100/254)end
end
function d.limit_to(a)
if f(a,1,100)then return a*10 end
end
function d.seconds(a)
if f(a,0,86400)then return a end
end
function d.lamp_to(a)return j(p,a)end
function d.restore_to(a)return j(m,a)end
local function k(b)
if b.datatype==2 and b.length==4 then return b.signed_value end
if b.datatype==4 and b.length==1 then return b.int_value end
if b.datatype==5 and(b.length==1 or b.length==2 or b.length==4)then
if b.length==4 then return b.signed_value end
return b.int_value
end
end
function d.decode(b)
local n=b.dp
if n==1 then
if b.datatype==1 and b.length==1 then
return b.value_bytes:byte(1)==1 and"on"or"off"end
return nil
end
local a=k(b)if a==nil then return nil end
if n==4 then return p[a]end
if n==14 then return m[a]end
if n==6 then return d.seconds(a)end
local l=math.max(10,math.min(1000,a))if n==2 then return e((l-10)*254/990)end
if n==3 or n==5 then return e(l/10)end
end
function d.version(a)
if f(a,1,255)then
return string.format("%d.%d.%d",a>>6,(a>>4)&3,a&15)end
end
function d.duplicate(c,s,r)
if s==nil then return false end
for _,h in ipairs(c)do
if h.tsn==s and h.expires>r then return true end
end
local g
for o=#c,1,-1 do
if c[o].expires<=r then table.remove(c,o)end
end
if #c>4 then
for i,h in ipairs(c)do
if not g or h.expires<c[g].expires then g=i end
end
table.remove(c,g)end
c[#c+1]={tsn=s,expires=r+10}return false
end
return d
