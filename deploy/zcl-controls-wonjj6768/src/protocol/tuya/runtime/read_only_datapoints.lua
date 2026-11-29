local g,u="function",require"runtime.battery_refresh"
local function r(y,P)
function y.build_named_map(T,R)
local U={}for _,a in ipairs(T or{})do
local V=a[R or"name"]if V~=nil then U[V]=a end
end
return U
end
local D,L,J={[y.GET_DATA]=true,[y.SET_DATA_RESPONSE]=true,[y.REPORT_STATUS]=true,[y.ACTIVE_STATUS_REPORT]=true},1,2

local function F(c)
if type(c)=="string"then
return c
end
if type(c)~="table"then
return nil
end
return c.body and c.body.zcl_body and c.body.zcl_body.body_bytes or nil
end
local function q(c)
if type(c)~="table"then
return nil
end
return c.body and c.body.zcl_header and
c.body.zcl_header.cmd and c.body.zcl_header.cmd.value or nil
end
local function t(c)
if type(c)~="table"then
return nil
end
local o=c.address_header and c.address_header.src_endpoint and
c.address_header.src_endpoint.value or nil
return type(o)=="number"and o or nil
end
local function x(s)
if type(s)~="string"or #s<1 then
return nil
end
local m=0
for W=1,#s do
m=m*256+string.byte(s,W)end
return m
end
local function I(s)
local z=x(s)if z==nil then
return nil
end
local O=2 ^(#s*8)if z>=O/2 then
return z-O
end
return z
end
local function N(i,e)
if i==L then
local m=string.byte(e,1)if m==0 then return false end
if m==1 then return true end
return nil
end
if i==J then
if #e==4 then return I(e)end
return x(e)end
if P and i==4 and #e==1 then
return string.byte(e,1)end
return nil
end
local function H(f,l)
if #f<l+3 then
return nil
end
local S,C=string.byte(f,l+2)*256+string.byte(f,l+3),l+4
local w=C+S
if w-1>#f then
return nil
end
local i,e=string.byte(f,l+1),string.sub(f,C,w-1)return{dp=string.byte(f,l),datatype=i,length=S,value_bytes=e,value=N(i,e),int_value=x(e),signed_value=I(e),next_index=w}
end
function y.parse_read_only_datapoint_report(c)
local f=F(c)if type(f)~="string"or #f<2 then
return nil
end
local k,l={command_id=q(c),endpoint=t(c),status=string.byte(f,1),transaction=string.byte(f,2),payload=f,datapoints={}},3
while l<=#f do
local b=H(f,l)if b==nil then
return nil
end
b.endpoint=k.endpoint
k.datapoints[#k.datapoints+1]=b
l=b.next_index
end
return k
end
local function M(v,Z)
for _,a in ipairs(v or{})do
if a.dp==Z and a.write_only~=true then
return a
end
end
return nil
end
local function G(d,a,k,b)
local o,h=b.endpoint or k.endpoint,a.component

if h==nil and o~=nil and type(d.get_component_id_for_endpoint)==g then
h=d:get_component_id_for_endpoint(o)end
return{mapping=a,value=b.value,dp=b.dp,frame=k,endpoint=o,component_id=h,component=h and d.profile and d.profile.components and
d.profile.components[h]or nil}
end
local function E(d,p,j)
if not p then
return
end
u.maybe_schedule_after_event(d,p)if j.component~=nil and type(d.emit_component_event)==g then
d:emit_component_event(j.component,p)elseif j.endpoint~=nil and type(d.emit_event_for_endpoint)==g then
d:emit_event_for_endpoint(j.endpoint,p)else
d:emit_event(p)end
end
local function K(d,a,k,b)
local n=a.datatype==b.datatype
for _,i in ipairs(a.receive_datatypes or{})do
n=n or i==b.datatype
end
if not n or b.value==nil then
return
end
local j,A=G(d,a,k,b),type(a.converter)=="table"and a.converter or nil
local B=type(a.from_device)==g and a.from_device or
(A and type(A.from)==g and A.from or nil)local m=b.value
if B~=nil then
m=B(m,d,b,j)end
if type(a.field)=="string"and a.field~=""then
d:set_field(a.field,m,{persist=a.persist==true})end
if m==nil then
return
end
if a.name=="battery"or a.name=="battery_voltage"then
u.note_report(d)end
if type(a.emit)==g then
local p=a.emit(d,m,b,j)if type(p)=="table"and p[1]~=nil then
for _,X in ipairs(p)do
E(d,X,j)end
else
E(d,p,j)end
end
end
function y.apply_read_only_datapoints(d,c,v)
local Q=q(c)if D[Q]~=true then
return false
end
local k=y.parse_read_only_datapoint_report(c)if k==nil then
return false
end
for _,b in ipairs(k.datapoints)do
local a=M(v,b.dp)if a~=nil then
K(d,a,k,b)end
end
return true
end
return y
end
return r
