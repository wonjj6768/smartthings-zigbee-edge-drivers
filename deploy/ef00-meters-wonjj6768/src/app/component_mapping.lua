local j,h,s,w="main","table","function",{}
local function g(c)
if type(c)==h then
c=c[1]end
if type(c)~="number"or c%1~=0 or c<1 then
return nil
end
return c
end
local function n(f)
if f and type(f.get_endpoint)==s then
return g(f:get_endpoint())or 1
end
return 1
end
local function k(f)
local x,J={},{}if f and f.profile and type(f.profile.components)==h then
for b,_ in pairs(f.profile.components)do
if type(b)=="string"and b~=""and not J[b]then
J[b]=true
x[#x+1]=b
end
end
end
table.sort(x,function(L,K)
if L==j then
return K~=j
end
if K==j then
return false
end
return L<K
end)
return x
end
local function v(f)
local z,J={},{}if f and type(f.zigbee_endpoints)==h then
for O,H in pairs(f.zigbee_endpoints)do
local c=g(O)if c==nil and type(H)==h then
c=g(H.id)end
if c~=nil and not J[c]then
J[c]=true
z[#z+1]=c
end
end
end
if #z==0 then
z[1]=n(f)end
table.sort(z)return z
end
local function e(a,d,c,b)
c=g(c)if c==nil or type(b)~="string"or b==""then
return false
end
a[c]=b
d[b]=c
return true
end
local function B(f,q,a,d)
if type(q)~=s then
return
end
for _,b in ipairs(k(f))do
local c=g(q(f,b))if c~=nil then
e(a,d,c,b)end
end
end
local function D(f,t,a,d)
if type(t)~=s then
return
end
for _,c in ipairs(v(f))do
local b=t(f,c)if type(b)=="string"and b~=""then
e(a,d,c,b)end
end
end
local function F(f,i,E,G)
local A,l,m,a,d=type(i)==h and i.component_map or nil,type(i)==h and i.component_to_endpoint_map or nil,type(i)==h and i.endpoint_to_component_map or nil,{},{}


if type(A)==h then
for c,b in pairs(A)do
e(a,d,c,b)end
end
if type(l)==h then
for b,c in pairs(l)do
e(a,d,c,b)end
end
if type(m)==h then
for c,b in pairs(m)do
e(a,d,c,b)end
end
if type(i)==h and type(i.zcl_clusters)==h then
for _,I in ipairs(i.zcl_clusters)do
if type(I)==h then
e(a,d,I.endpoint,I.component)end
end
end
B(f,E,a,d)D(f,G,a,d)if type(l)==h then
for b,c in pairs(l)do
c=g(c)if c~=nil then d[b]=c end
end
end
local r={}for _,b in ipairs(k(f))do
if d[b]==nil then
local c
if b==j then
local y=n(f)c=a[y]==nil and y or nil
else
c=g(tonumber(b:match"(%d+)$"))if c~=nil and a[c]~=nil then
c=nil
end
end
if c~=nil then
e(a,d,c,b)else
r[#r+1]=b
end
end
end
local u={}for _,c in ipairs(v(f))do
if a[c]==nil then
u[#u+1]=c
end
end
for M,b in ipairs(r)do
local c=u[M]if c==nil then
break
end
e(a,d,c,b)end
local y=n(f)if d.main==nil and a[y]==nil then
e(a,d,y,j)elseif a[y]==nil then
a[y]=j
end
return a,d
end
function w.sorted_profile_component_ids(f)
return k(f)
end
function w.apply(f,i)
local o,p=type(i)==h and i.component_to_endpoint or nil,type(i)==h and i.endpoint_to_component or nil

local q,t=type(o)==s and o or nil,type(p)==s and p or nil

local a,d=F(f,i,q,t)if q~=nil then
f:set_component_to_endpoint_fn(function(C,b)
local c=g(q(C,b))if c~=nil then
return c
end
c=d[b]or n(f)return c
end)
else
f:set_component_to_endpoint_fn(function(_,b)
local c=d[b]or n(f)return c
end)
end
if t~=nil then
f:set_endpoint_to_component_fn(function(C,c)
local b=t(C,c)if type(b)=="string"and b~=""then
return b
end
return a[c]or j
end)
else
f:set_endpoint_to_component_fn(function(_,c)
return a[c]or j
end)
end
end
return w
