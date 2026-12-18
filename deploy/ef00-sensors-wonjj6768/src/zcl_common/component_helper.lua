local h="number"
local function l(x)
local function s(y)
local u={}if type(y)~="table"then
return u
end
for D,B in pairs(y)do
u[D]=B
end
return u
end
local function n(a)
if type(a)==h and a%1==0 and a>0 then
local f={}for c=1,a do
f[#f+1]=c
end
return f
end
if type(a)=="table"then
local f={}for _,c in ipairs(a)do
if type(c)==h and c%1==0 and c>0 then
f[#f+1]=c
end
end
return f
end
return{1}
end
function x.build_component_by_endpoint(p,e)
return function(_,_,j)
local c=j and(j.endpoint or j.src_endpoint)or nil
if type(p)~="table"or c==nil then
return e
end
local o=p[c]if type(o)=="string"and o~=""then
return o
end
return e
end
end
function x.build_component_suffix(w,d)
d=d or{}local q,m,t,e,v=type(w)=="string"and w~=""and w or"switch",type(d.main_endpoint)==h and d.main_endpoint or 1,type(d.main_component)=="string"and d.main_component~=""and d.main_component or"main",d.default_component,type(d.index_offset)==h and d.index_offset or 1


return function(_,_,j)
local c=j and(j.endpoint or j.src_endpoint)or nil
if type(c)~=h then
return e
end
if c==m then
return t
end
local z=c-m+v
if z<1 then
return e
end
return q..tostring(z)
end
end
local function k(A,a,d)
local f,b=n(a),s(d)local g=b.component
if g==nil then
g=x.build_component_suffix(b.component_prefix or"switch",b)end
b.component_prefix=nil
b.main_component=nil
b.main_endpoint=nil
b.default_component=nil
b.index_offset=nil
b.component=nil
local r={}for _,c in ipairs(f)do
local i=s(b)i.endpoint=c
i.component=g
r[#r+1]=A(i)end
return r
end
function x.multi_switch(a,d)
return k(x.switch,a,d)
end
function x.multi_level(a,d)
return k(x.level,a,d)
end
end
return l
