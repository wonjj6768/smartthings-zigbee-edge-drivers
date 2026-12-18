local m,l,j,k={},{{1,1},{2,1},{4,2},{8,4},{16,2},{32,1},{256,0},{128,1},{64,2}},{[0]=true,[1]=true,[2]=true,[3]=true,[9]=true,[10]=true,[11]=true,[12]=true,[13]=true,[14]=true,[15]=true,[16]=true,[17]=true},{[0]=true,[2]=true,[4]=true}
function m.decode(d)
if type(d)~="string"or #d<2 then return nil end
local h,b=string.unpack("<I2",d)if h&65024~=0 then return nil end
local a={}for _,g in ipairs(l)do
if h&g[1]~=0 then
local e=g[2]if e==0 then
if b>#d then return nil end
e=d:byte(b)+1
end
if b+e-1>#d then return nil end
a[g[1]]=d:sub(b,b+e-1)b=b+e
end
end
if b~=#d+1 then return nil end
if a[1]and a[1]:byte()>1 then return nil end
if a[2]and a[2]:byte()>254 then return nil end
if a[4]then
local i=string.unpack("<I2",a[4])if i<50 or i>1000 then return nil end
end
if a[32]and not j[a[32]:byte()]then return nil end
if a[64]and(a[64]:byte(1)>248 or a[64]:byte(2)>248)then return nil end
if a[256]then
local c=a[256]if #c<5 then return nil end
local f=c:byte(2)>>4
if f<1 or f>9 or c:byte(2)&15~=0 or #c~=5+f*3
or not k[c:byte(3)]or c:byte(4)~=0 or c:byte(5)~=0 then
return nil
end
end
return a
end
return m
