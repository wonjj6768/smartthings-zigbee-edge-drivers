local a,c="table",{}
function c.is_callable(n)
if type(n)=="function"then
return true
end
if type(n)~=a then
return false
end
local m=getmetatable(n)return type(m)==a and type(m.__call)=="function"
end
local function h(e)
if type(e)~=a then
return nil
end
local i=e.profile
if type(i)~=a and type(e.st_store)==a then
i=e.st_store.profile
end
return type(i)==a and i.components or nil
end
local function f(g,b)
local j=type(g)==a and g.capabilities or nil
if type(j)~=a then
return false
end
if j[b]~=nil then
return true
end
for _,k in pairs(j)do
if type(k)==a and k.id==b then
return true
end
end
return false
end
function c.supports(e,b,d)
if type(e)~=a or type(b)~="string"or b==""then
return false
end
d=d or"main"if type(e.supports_capability_by_id)=="function"then
return e:supports_capability_by_id(b,d)end
local l=h(e)local g=type(l)==a and l[d]or nil
return f(g,b)
end
return c
