local i,j,u,n,q,B,J,y,h,k="table","string",require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_support",require"runtime.utf8_text",require"log",{},"main",{}
local function D(c)
if type(c)~=i then
return"device"end
return c.label or c.id or"device"
end
local w=q.is_callable
local function g(c,d,b)
return q.supports(c,d,b or h)
end
local function F(c,b,H)
b=b or h
if b==h then
c:emit_event(H)else
c:emit_component_event({id=b},H)end
end
local function s(e)
if type(e)==i then
return e
end
if type(e)~=j or e==""then
return nil
end
return n.by_emit_name[e]or n.by_capability_id[e]
end
local function r(d)
if type(d)~=j or d==""then
return false
end
if k[d]==true then
return true
end
local L,K=pcall(u.get_capability_definition,d,1,true)if not L then
J.warn(string.format("Failed to refresh capability definition for %s: %s",d,tostring(K)))return false
end
k[d]=true
return true
end
local function v(a,t)
if type(a)~=i then
return nil,nil
end
r(a.capability_id)local f=u[a.capability_id]local l=f and f[t]or nil
if not w(l)and f and type(f.attributes)==i then
l=f.attributes[t]end
return f,l
end
local function o(c,a,G)
if type(c)~=i or type(a)~=i then
return
end
local I=string.format("__custom_binding_missing__:%s:%s",a.capability_id or"unknown",G or"unknown")if type(c.get_field)=="function"and c:get_field(I)then
return
end
if type(c.set_field)=="function"then
c:set_field(I,true,{persist=false})end
J.warn(string.format("[%s] Custom capability binding missing (%s): %s.%s",D(c),G or"unknown",a.capability_id or"unknown",a.attribute_name or"unknown"))
end
local function C(a,m,p)
p=p or{}if a.kind=="numeric"then
local E,A={value=m},p.unit
if type(A)~=j or A==""then
A=a.event_unit or(a.default_range and a.default_range.unit or nil)end
if type(A)==j and A~=""then
E.unit=A
end
return E
end
return{value=m}
end
function y.supports(c,e,b)
local a=s(e)return a~=nil and g(c,a.capability_id,b)
end
function y.emit_state(c,b,e,m,p)
local a=s(e)if a==nil or m==nil then
return false
end
b=b or h
if not g(c,a.capability_id,b)then
return false
end
if a.kind=="enum"and(type(m)~=j or m=="")then
return false
end
if a.kind=="text"then
local x=B.length(m)if x==nil then
return false
end
if type(a.maximum_length)=="number"then
m=B.truncate(m,a.maximum_length)if m==nil then
return false
end
end
end
local f,l=v(a,a.attribute_name)if not w(l)then
if f==nil then
o(c,a,"capability")else
o(c,a,"attribute")end
return false
end
local z=p and{state_change=p.state_change}or nil
F(c,b,l(C(a,m,p),z))return true
end
return y
