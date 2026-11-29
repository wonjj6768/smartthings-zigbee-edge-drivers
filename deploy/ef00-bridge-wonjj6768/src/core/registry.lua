local n,h=require"generated.package_registry",{}local a
local function c(k)
local o={}if type(k)~="table"then
return o
end
for r,q in pairs(k)do
if r~="fingerprints"then
o[r]=q
end
end
return o
end
local function g()
if a then
return a
end
a={}for _,k in ipairs(n)do
for _,s in ipairs(k.fingerprints)do
local b,f=s.manufacturer,s.model

if f~=nil and b~=nil then
a[b]=a[b]or{}a[b][f]=c(k)end
end
end
return a
end
function h.find(b,f,j)
local p=g()local d=p[b]if d and d[f]then
local i=d[f]if j and type(j.supports_server_cluster)=="function"then
for _,e in ipairs(i.device_variants or{})do
if e.manufacturer==b and e.model==f then
local m=true
for _,l in ipairs(e.server_clusters or{})do
if not j:supports_server_cluster(l,e.endpoint)then m=false end
end
for _,l in ipairs(e.absent_server_clusters or{})do
if j:supports_server_cluster(l,e.endpoint)then m=false end
end
if m then return e.definition end
end
end
end
return i
end
return nil
end
function h.all()
return g()
end
return h
