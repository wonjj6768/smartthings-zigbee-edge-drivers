local aL,s,ac,ba,aS,bA,by,d,B,S,C=require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_support",require"runtime.utf8_text",require"log",require"protocol.tuya",require"protocol.zcl","main","__initialCustomStateQueryRequested","__unknown_profile__",{}local H,Q,as,l=s.numeric,s.enum,s.text,s.driver_message



local au,aY={{kind="numeric",definitions=H},{kind="enum",definitions=Q},{kind="text",definitions=as}},{{kind="numeric",definitions=H},{kind="enum",definitions=Q},{kind="text",definitions=as}}
local function v(b)
if type(b)~="table"then
return"device"end
return b.label or b.id or"device"
end
local function bb(b)
if type(b)~="table"then
return S
end
local bi=b.profile
local aH=type(bi)=="table"and bi.id or nil
if type(aH)=="string"and aH~=""then
return aH
end
return S
end
local function al(b)
local bp=bb(b)local bd=C[bp]if bd==nil then
bd={}C[bp]=bd
end
return bd
end
local aR=ac.is_callable
local function aa(j,J)
local D=aL[j]local f=D and D[J]or nil
if not aR(f)and D and type(D.attributes)=="table"then
f=D.attributes[J]end
return D,f
end
local function o(b,c,j)
return ac.supports(b,j,c)
end
local function N(q,bk,aE)
local a=s.by_range_key[bk]if a==nil and type(aE)=="table"then
a={range_key=bk,default_range=aE}end
return s.resolve_range(q,a)
end
local function Y(q,a)
local p=N(q,a.range_key,{allowed_values=a.supported_values})return type(p)=="table"and p.allowed_values or a.supported_values
end
local function bc(g,r,aU)
if type(aU)~="number"or aU<=0 then
return g
end
local bt,aD=type(r)=="number"and r or 0,tostring(aU):match"%.(%d+)"
local aN=aD~=nil and 10 ^ #aD or 1
local bs=math.floor(((g*aN-bt*aN)/(aU*aN))+0.5)local an=bt+(bs*aU)if aD~=nil then
an=tonumber(string.format("%."..tostring(#aD).."f",an))end
return an
end
local function ay(g,e)
if type(e)~="table"or #e==0 then
return g
end
local bl
local aJ
for _,ab in ipairs(e)do
if type(ab)=="number"then
local be=math.abs(ab-g)if bl==nil or be<aJ then
bl=ab
aJ=be
end
end
end
return bl or g
end
local function W(k,r,x,aU,e)
if type(k)~="number"then
return nil,false
end
local g=k
if type(r)=="number"and g<r then
g=r
end
if type(x)=="number"and g>x then
g=x
end
g=bc(g,r,aU)g=ay(g,e)if type(r)=="number"and g<r then
g=r
end
if type(x)=="number"and g>x then
g=x
end
return g,g~=k
end
local function ae(k,e)
if type(k)~="string"or k==""then
return nil
end
if type(e)~="table"or e[1]==nil then
return k
end
for _,ab in ipairs(e)do
if k==ab then
return k
end
end
return nil
end
local function aj(a,p)
if type(p)=="table"and type(p.unit)=="string"and p.unit~=""then
return p.unit
end
if type(a)=="table"then
if type(a.event_unit)=="string"and a.event_unit~=""then
return a.event_unit
end
local O=a.default_range
if type(O)=="table"and type(O.unit)=="string"and O.unit~=""then
return O.unit
end
end
return nil
end
local function K(b,c,bo)
c=c or d
if c==d then
b:emit_event(bo)else
b:emit_component_event({id=c},bo)end
end
local function I(Z)
for _,aG in ipairs(au)do
Z(aG.definitions,aG.kind)end
end
local function E(b,y,c,Z)
c=c or d
for _,a in ipairs(y)do
if o(b,c,a.capability_id)then
Z(a,c)end
end
end
local function X(a,r,x)
if type(a)~="table"then
return r,x
end
if type(a.event_minimum)=="number"and(type(r)~="number"or r<a.event_minimum)then
r=a.event_minimum
end
if type(a.event_maximum)=="number"and(type(x)~="number"or x>a.event_maximum)then
x=a.event_maximum
end
if type(r)=="number"and type(x)=="number"and r>x then
r=x
end
return r,x
end
local function aI(b,br,bx,Z)
if type(Z)~="function"then
return false
end
if b~=nil and b.thread~=nil and type(b.thread.call_with_delay)=="function"then
b.thread:call_with_delay(br,Z,bx)return true
end
return false
end
local function bu(am)
local aF,bn,ag=assert(am and am.get_preset,"custom capability runtime requires get_preset"),assert(am and am.send,"custom capability runtime requires send"),assert(am and am.resolve_definition,"custom capability runtime requires resolve_definition")
local function G(b,a,aW)
if type(b)~="table"or type(a)~="table"then
return
end
local bk=string.format("__custom_driver_missing__:%s:%s",a.capability_id or"unknown",aW or"unknown")if b.get_field~=nil and b.set_field~=nil and b:get_field(bk)then
return
end
if b.set_field~=nil then
b:set_field(bk,true,{persist=false})end
aS.error(string.format("[%s] Custom capability driver binding missing (%s): %s.%s",v(b),aW or"unknown",a.capability_id or"unknown",a.attribute_name or"unknown"))
end
local function h(b,a,J,bh)
local D,f=aa(a.capability_id,J)if aR(f)then
return f
end
if bh then
if D==nil then
G(b,a,"capability")else
G(b,a,"attribute")end
end
return nil
end
local function U(b,q,a,c,aE)
local aK
local n=aF(b)if n~=nil and type(n.zcl_clusters)=="table"and type(a.mapping_name)=="string"and a.mapping_name~=""then
local m=by.find_mapping_by_name(n.zcl_clusters,a.mapping_name,b,{component_id=c or d})if type(m)=="table"and type(m.numeric_range)=="table"then
aK=m.numeric_range
end
end
local p=N(q,a.range_key,aE or aK or a.default_range)if type(p)~="table"then
return nil
end
p.minimum,p.maximum=X(a,p.minimum,p.maximum)return p
end
local function ap(b,c,w)
local n=aF(b)local bf=n
and(n.named_mappings_by_name or n.named_mappings or n.datapoints)local m=bf and bf[w]if m==nil and n and n.datapoints then
m=bA.build_named_map(n.datapoints,"name")[w]end
if m==nil and n and n.zcl_clusters then
m=by.find_mapping_by_name(n.zcl_clusters,w,b,{component_id=c or d})end
if m==nil and n and n.protocol_writers then
m=n.protocol_writers[w]end
return m
end
local function F(b,c,w)
local m=ap(b,c,w)return type(m)=="table"and m.suppress_optimistic_state==true
end
local function at(b,c,a)
return not F(b,c,a.mapping_name)and b:get_latest_state(c,a.capability_id,a.attribute_name)==nil
end
local function i(b,aZ)
if type(aZ)~="string"or aZ==""then
return
end
if not o(b,d,l.capability_id)then
return
end
local f=h(b,l,l.attribute_name,true)if f==nil then
return
end
local L=l.maximum_length or 512
local t=ba.truncate(aZ,L)if t==nil then
return
end
aS.info(string.format("[%s] Driver message emit requested: %s",v(b),t))K(b,d,f{value=t})
end
local function ak(b,c,a,g,bw)
if type(a)~="table"or type(a.attribute_name)~="string"or g==nil then
return
end
local f=h(b,a,a.attribute_name,true)if f==nil then
return
end
local aO=bw~=nil and{value=g,unit=bw}or{value=g}aS.info(string.format("[%s] Custom numeric emit requested: %s=%s",v(b),a.capability_id,tostring(g)))K(b,c,f(aO))
end
local function aw(b,c,a,g)
if type(a)~="table"or type(a.attribute_name)~="string"or type(g)~="string"or g==""then
return
end
local f=h(b,a,a.attribute_name,true)if f==nil then
return
end
aS.info(string.format("[%s] Custom enum emit requested: %s=%s",v(b),a.capability_id,tostring(g)))K(b,c,f{value=g})
end
local function ax(b,c,a,g)
if type(a)~="table"or type(a.attribute_name)~="string"or type(g)~="string"then
return
end
local f=h(b,a,a.attribute_name,true)if f==nil then
return
end
aS.info(string.format("[%s] Custom text emit requested: %s=%s",v(b),a.capability_id,g))K(b,c,f{value=g})
end
local function af(b)
if type(b)~="table"then
return
end
local P=al(b)if P.__complete==true then
return
end
local bv,ad={},false
local function bj(j)
if type(j)~="string"or j==""or bv[j]then
return
end
if not o(b,d,j)then
return
end
if P[j]==true then
return
end
bv[j]=true
local ok,bB=pcall(aL.get_capability_definition,j,1,true)if not ok then
ad=true
aS.warn(string.format("[%s] Failed to refresh capability definition for %s: %s",v(b),j,tostring(bB)))return
end
P[j]=true
end
I(function(y)
for _,a in ipairs(y)do
bj(a.capability_id)end
end)
bj(l.capability_id)if not ad then
P.__complete=true
end
end
local function az(b,q)
E(b,H,d,function(a)
local p,av=U(b,q,a,d),h(b,a,a.range_attribute_name,false)if p~=nil and av~=nil then
local aO={value={minimum=p.minimum,maximum=p.maximum,step=p.step}}if p.unit~=nil then
aO.unit=p.unit
end
K(b,d,av(aO))end
end)
end
local function aM(b,q)
E(b,Q,d,function(a)
local f,e=h(b,a,a.supported_attribute_name,false),Y(q,a)if f~=nil and type(e)=="table"and e[1]~=nil then
K(b,d,f{value=e})end
end)
end
local function aP(b)
if type(b)~="table"then
return
end
local function aq(a,c)
c=c or d
if not o(b,c,a.capability_id)then
return
end
local f=h(b,a,a.attribute_name,true)if f==nil then
return
end
aS.info(string.format("[%s] Custom capability ready: %s.%s",v(b),a.capability_id,a.attribute_name))
end
I(function(y)
for _,a in ipairs(y)do
aq(a)end
end)
aq(l)
end
local function ai(b,y)
for _,a in ipairs(y)do
if o(b,d,a.capability_id)and at(b,d,a)then
return true
end
end
return false
end
local function V(b)
for _,aG in ipairs(au)do
if ai(b,aG.definitions)then
return true
end
end
return false
end
local function M(b,n)
if n==nil or n.datapoints==nil then
return false
end
if n.initial_custom_state_query==false then
return false
end
if not V(b)then
return false
end
if b:get_field(B)then
return false
end
b:set_field(B,true,{persist=false})i(b,"Initial custom state query requested.")
if aI(b,2,"initial custom state query",function()
n:send_state_request(b)i(b,"Initial custom state query sent.")
end)then
return true
end
n:send_state_request(b)i(b,"Initial custom state query sent.")return true
end
local function R(b,c,w,g)
local n=aF(b)local aV=n and n.datapoints or nil
if type(aV)~="table"then
return g
end
local ah=c or d
for _,m in ipairs(aV)do
if type(m)=="table"and(m.name==w or m.key==w)and(m.component==nil or m.component==ah)and type(m.optimistic_value)=="function"then
local ok,bg=pcall(m.optimistic_value,g,b,{component_id=ah,mapping=m})if ok and type(bg)=="number"then
return bg
end
return g
end
end
return g
end
local function z(b,a,aW)
i(b,string.format("%s %s No change applied.",a.label,aW))
end
local function ar(u,a)
u[a.capability_id]=u[a.capability_id]or{}
u[a.capability_id][a.command_name]=function(_,b,A)
local c=A.component or d
if not ap(b,c,a.mapping_name)then
z(b,a,"is not supported by this device.")return
end
local k,q=A.args and A.args[a.argument_name]or nil,ag(b)
local p=U(b,q,a,c)local t,an=W(k,p and p.minimum or nil,p and p.maximum or nil,p and p.step or nil,p and p.allowed_values or nil)if t==nil then
z(b,a,"value is invalid.")return
end
if an then
i(b,string.format("%s adjusted from %s to %s.",a.label,tostring(k),tostring(t)))end
local aC,T=pcall(bn,b,A,a.mapping_name,t)if not aC then
z(b,a,"command failed.")aS.error(string.format("[%s] Failed to send %s: %s",v(b),a.capability_id,tostring(T)))return
end
if not T then
z(b,a,"is not supported by this device.")return
end
if F(b,c,a.mapping_name)then
return
end
local aT=R(b,c,a.mapping_name,t)ak(b,c,a,aT,aj(a,p))
end
end
local function aA(u,a)
u[a.capability_id]=u[a.capability_id]or{}
u[a.capability_id][a.command_name]=function(_,b,A)
local q,k=ag(b),A.args and A.args[a.argument_name]or nil
local e=Y(q,a)local t=ae(k,e)if t==nil then
local aX=type(e)=="table"and table.concat(e,", ")or"none"i(b,string.format("%s value is invalid. Supported values: %s.",a.label,aX))return
end
local aC,T=pcall(bn,b,A,a.mapping_name,t)if not aC then
i(b,string.format("%s command failed. No change applied.",a.label))aS.error(string.format("[%s] Failed to send %s: %s",v(b),a.capability_id,tostring(T)))return
end
if not T then
i(b,string.format("%s is not supported by this device. No change applied.",a.label))return
end
local c=A.component or d
if F(b,c,a.mapping_name)then
return
end
aw(b,c,a,t)
end
end
local function aB(u,a)
u[a.capability_id]=u[a.capability_id]or{}
u[a.capability_id][a.command_name]=function(_,b,A)
local c,k=A.component or d,A.args and A.args[a.argument_name]or nil

if type(k)~="string"then
return
end
local L,ao=a.maximum_length,ba.length(k)
if ao==nil
or(type(L)=="number"and ao>L)then
return
end
if not ap(b,c,a.mapping_name)then
return
end
local aC,T=pcall(bn,b,A,a.mapping_name,k)if not aC then
aS.error(string.format("[%s] Failed to send %s: %s",v(b),a.capability_id,tostring(T)))return
end
if not T then
return
end
if F(b,c,a.mapping_name)then
return
end
ax(b,c,a,k)
end
end
local function aQ(u)
for _,aG in ipairs(aY)do
local y,bm=aG.definitions,aG.kind

for _,a in ipairs(y)do
if type(a.command_name)=="string"and a.command_name~=""and type(a.mapping_name)=="string"and a.mapping_name~=""then
if bm=="numeric"then
ar(u,a)elseif bm=="enum"then
aA(u,a)elseif bm=="text"then
aB(u,a)end
end
end
end
end
return{diagnose_bindings=aP,emit_driver_message=i,emit_enum_metadata=aM,emit_numeric_metadata=az,maybe_request_initial_custom_state=M,refresh_definitions=af,register_handlers=aQ}
end
return{create=bu}
