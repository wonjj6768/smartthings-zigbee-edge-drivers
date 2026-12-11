local M,t={},{x_min=true,x_max=true,y_min=true,y_max=true}
local function p(d)
return type(d)=="number"and d==d and d>-math.huge and d<math.huge
end
local function u(d)
if type(d)~="table"then return false end
local n=#d
for k in pairs(d)do
if type(k)~="number"or k%1~=0 or k<1 or k>n then return false end
end
for i=1,n do if d[i]==nil then return false end end
return true
end
function M.validate_rectangles(e)
if not u(e)then return nil,{code="rectangles_array"}end
local l={}for i,c in ipairs(e)do
if type(c)~="table"then return nil,{code="rectangle",index=i}end
for r in pairs(c)do
if not t[r]then return nil,{code="rectangle_key",index=i}end
end
for r in pairs(t)do
if not p(c[r])then return nil,{code="rectangle_finite",index=i,key=r}end
end
if c.x_min>=c.x_max or c.y_min>=c.y_max then
return nil,{code="rectangle_order",index=i}end
l[i]={x_min=c.x_min,x_max=c.x_max,y_min=c.y_min,y_max=c.y_max}end
return l
end
function M.new(q)
if type(q)~="string"or q==""then return nil,{code="peer"}end
return{peer=q,rectangles={},revision=0}
end
function M.set_rectangles(b,e)
local l,w=M.validate_rectangles(e)if not l then return nil,w end
b.rectangles,b.revision,b.last_zones=l,b.revision+1,nil
return l
end
function M.evaluate(b,a)
if type(a)~="table"or a.kind~="targets"or a.endpoint~=1
or a.cluster~=64524 or a.peer~=b.peer then return nil,{code="target_route"}end
local o,m={},b.last_zones==nil
for i,c in ipairs(b.rectangles)do
local f=0
for _,j in ipairs(a.targets)do
if j.x>=c.x_min and j.x<c.x_max
and j.y>=c.y_min and j.y<c.y_max then f=f+1 end
end
o[i]={occupancy=f>0,count=f}if not b.last_zones or not b.last_zones[i]or b.last_zones[i].count~=f then m=true end
end
b.last_zones=o
return{zones=o,changed=m,partial=a.partial,revision=b.revision}
end
function M.publish_targets(b,a,h)
if type(a)~="table"or a.kind~="targets"or a.endpoint~=1
or a.cluster~=64524 or a.peer~=b.peer then return nil,{code="target_route"}end
if not p(h)then return nil,{code="clock"}end
local f,g=#a.targets,b.last_targets
if g and g.count==f and h>=g.time and h-g.time<1000 then
return false
end
b.last_targets={count=f,time=h}return true
end
return M
