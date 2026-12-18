local c,m,o,k={},{open=0,stop=1,close=2,continue=3},{[0]="opening","stopped","closing"},{[0]="normal","reversed"}
local function g(a)
return type(a)=="number"and a%1==0
end
function c.percent(a)
if g(a)and a>=0 and a<=100 then return a end
end
function c.recall(a)
if c.percent(a)and a>0 then return a end
end
function c.position(a,e)
if not c.percent(a)then return nil end
if e then return 100-a end
return a
end
function c.action(a,e)
local j=m[a]if e and(j==0 or j==2)then return 2-j end
return j
end
function c.direction_to(a)
if a=="normal"then return 0 end
if a=="reversed"then return 1 end
end
function c.limit_to(a)
if a=="up"then return 0 end
if a=="down"then return 1 end
end
local function q(d)
if d.datatype==2 and d.length==4 then return d.signed_value end
if d.datatype==4 and d.length==1 then return d.int_value end
if d.datatype==5 then
if d.length==4 then return d.signed_value end
if d.length==1 or d.length==2 then return d.int_value end
end
end
function c.decode(d,e)
local l=d.dp
if l==5 and d.datatype==3 then
return d.value_bytes=="back"and"reversed"or"normal"end
local a=q(d)if not g(a)then return nil end
if l==1 then return o[e and 2-a or a]end
if l==3 then return c.position(a,e)end
if l==5 then return k[a]end
if l==10 then return a end
if l==13 or l==19 then return c.percent(a)end
end
function c.version(a)
if g(a)and a>0 and a<=255 then
return string.format("%d.%d.%d",a>>6,(a>>4)&3,a&15)end
end
function c.duplicate(b,f,p)
if f==nil then return false end
for _,n in ipairs(b)do
if n.sequence==f and n.expires>p then return true end
end
for i=#b,1,-1 do
if b[i].expires<=p then table.remove(b,i)end
end
if #b>=5 then
local h=1
for i=2,#b do if b[i].expires<b[h].expires then h=i end end
table.remove(b,h)end
b[#b+1]={sequence=f,expires=p+10}return false
end
return c
