local g={}
local function h(a,d,f)
return(a*f*2+d)//(2*d)
end
function g.encode(e,a)
if e==1 or e==7 then
if type(a)=="boolean"then return a end
elseif e==2 or e==8 then
if type(a)=="number"and a>=0 and a<=254 and a%1==0 then
return h(a,254,1000)end
elseif e==106 or e==107 then
if type(a)=="string"and #a>=1 and #a<=12 and not a:find"[^ -~]"then
return a .."\0"end
end
return nil
end
function g.decode(e,c,b)
if type(b)~="string"then return nil end
if e==1 or e==7 then
if c==1 and(b=="\0"or b=="\1")then return b=="\1"end
elseif e==2 or e==8 then
if c==2 and #b==4 then
local k=string.unpack(">I4",b)if k<=1000 then return h(k,1000,254)end
end
elseif e==106 or e==107 then
if c==0 then
local i=b:find("\0",1,true)local j=i and b:sub(1,i-1)or b
return(j:gsub("[\128-\255]",function(l)return utf8.char(l:byte())end))
end
end
return nil
end
return g
