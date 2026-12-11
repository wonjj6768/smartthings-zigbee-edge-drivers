local P,k,l,e,aP,v,ag,be,aW,bE,bC,d,E,W,F="[%s] Failed to send %s: %s","number","string","table",require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_support",require"runtime.utf8_text",require"log",require"protocol.tuya",require"protocol.zcl","main","__initialCustomStateQueryRequested","__unknown_profile__",{}local K,U,aw,o=v.numeric,v.enum,v.text,v.driver_message



local ay,bc={{kind="numeric",definitions=K},{kind="enum",definitions=U},{kind="text",definitions=aw}},{{kind="numeric",definitions=K},{kind="enum",definitions=U},{kind="text",definitions=aw}}
local function y(b)
if type(b)~=e then
return"device"end
return b.label or b.id or"device"
end
local function bf(b)
if type(b)~=e then
return W
end
local bm=b.profile
local aL=type(bm)==e and bm.id or nil
if type(aL)==l and aL~=""then
return aL
end
return W
end
local function ap(b)
local bt=bf(b)local bh=F[bt]if bh==nil then
bh={}F[bt]=bh
end
return bh
end
local aV=ag.is_callable
local function ae(m,M)
local G=aP[m]local g=G and G[M]or nil
if not aV(g)and G and type(G.attributes)==e then
g=G.attributes[M]end
return G,g
end
local function r(b,c,m)
return ag.supports(b,m,c)
end
local function R(t,bo,aI)
local a=v.by_range_key[bo]if a==nil and type(aI)==e then
a={range_key=bo,default_range=aI}end
return v.resolve_range(t,a)
end
local function ac(t,a)
local s=R(t,a.range_key,{allowed_values=a.supported_values})return type(s)==e and s.allowed_values or a.supported_values
end
local function bg(h,u,aY)
if type(aY)~=k or aY<=0 then
return h
end
local bx,aH=type(u)==k and u or 0,tostring(aY):match"%.(%d+)"
local aR=aH~=nil and 10 ^ #aH or 1
local bw=math.floor(((h*aR-bx*aR)/(aY*aR))+0.5)local ar=bx+(bw*aY)if aH~=nil then
ar=tonumber(string.format("%."..tostring(#aH).."f",ar))end
return ar
end
local function aC(h,f)
if type(f)~=e or #f==0 then
return h
end
local bp
local aN
for _,af in ipairs(f)do
if type(af)==k then
local bi=math.abs(af-h)if bp==nil or bi<aN then
bp=af
aN=bi
end
end
end
return bp or h
end
local function aa(n,u,A,aY,f)
if type(n)~=k then
return nil,false
end
local h=n
if type(u)==k and h<u then
h=u
end
if type(A)==k and h>A then
h=A
end
h=bg(h,u,aY)h=aC(h,f)if type(u)==k and h<u then
h=u
end
if type(A)==k and h>A then
h=A
end
return h,h~=n
end
local function ai(n,f)
if type(n)~=l or n==""then
return nil
end
if type(f)~=e or f[1]==nil then
return n
end
for _,af in ipairs(f)do
if n==af then
return n
end
end
return nil
end
local function an(a,s)
if type(s)==e and type(s.unit)==l and s.unit~=""then
return s.unit
end
if type(a)==e then
if type(a.event_unit)==l and a.event_unit~=""then
return a.event_unit
end
local S=a.default_range
if type(S)==e and type(S.unit)==l and S.unit~=""then
return S.unit
end
end
return nil
end
local function N(b,c,bs)
c=c or d
if c==d then
b:emit_event(bs)else
b:emit_component_event({id=c},bs)end
end
local function L(ad)
for _,aK in ipairs(ay)do
ad(aK.definitions,aK.kind)end
end
local function H(b,B,c,ad)
c=c or d
for _,a in ipairs(B)do
if r(b,c,a.capability_id)then
ad(a,c)end
end
end
local function ab(a,u,A)
if type(a)~=e then
return u,A
end
if type(a.event_minimum)==k and(type(u)~=k or u<a.event_minimum)then
u=a.event_minimum
end
if type(a.event_maximum)==k and(type(A)~=k or A>a.event_maximum)then
A=a.event_maximum
end
if type(u)==k and type(A)==k and u>A then
u=A
end
return u,A
end
local function aM(b,bv,bB,ad)
if type(ad)~="function"then
return false
end
if b~=nil and b.thread~=nil and type(b.thread.call_with_delay)=="function"then
b.thread:call_with_delay(bv,ad,bB)return true
end
return false
end
local function by(aq)
local aJ,br,ak=assert(aq and aq.get_preset,"custom capability runtime requires get_preset"),assert(aq and aq.send,"custom capability runtime requires send"),assert(aq and aq.resolve_definition,"custom capability runtime requires resolve_definition")
local function J(b,a,ba)
if type(b)~=e or type(a)~=e then
return
end
local bo=string.format("__custom_driver_missing__:%s:%s",a.capability_id or"unknown",ba or"unknown")if b.get_field~=nil and b.set_field~=nil and b:get_field(bo)then
return
end
if b.set_field~=nil then
b:set_field(bo,true,{persist=false})end
aW.error(string.format("[%s] Custom capability driver binding missing (%s): %s.%s",y(b),ba or"unknown",a.capability_id or"unknown",a.attribute_name or"unknown"))
end
local function i(b,a,M,bl)
local G,g=ae(a.capability_id,M)if aV(g)then
return g
end
if bl then
if G==nil then
J(b,a,"capability")else
J(b,a,"attribute")end
end
return nil
end
local function Y(b,t,a,c,aI)
local aO
local q=aJ(b)if q~=nil and type(q.zcl_clusters)==e and type(a.mapping_name)==l and a.mapping_name~=""then
local p=bC.find_mapping_by_name(q.zcl_clusters,a.mapping_name,b,{component_id=c or d})if type(p)==e and type(p.numeric_range)==e then
aO=p.numeric_range
end
end
local s=R(t,a.range_key,aI or aO or a.default_range)if type(s)~=e then
return nil
end
s.minimum,s.maximum=ab(a,s.minimum,s.maximum)return s
end
local function at(b,c,z)
local q=aJ(b)local bj=q
and(q.named_mappings_by_name or q.named_mappings or q.datapoints)local p=bj and bj[z]if p==nil and q and q.datapoints then
p=bE.build_named_map(q.datapoints,"name")[z]end
if p==nil and q and q.zcl_clusters then
p=bC.find_mapping_by_name(q.zcl_clusters,z,b,{component_id=c or d})end
if p==nil and q and q.protocol_writers then
p=q.protocol_writers[z]end
return p
end
local function I(b,c,z)
local p=at(b,c,z)return type(p)==e and p.suppress_optimistic_state==true
end
local function ax(b,c,a)
return not I(b,c,a.mapping_name)and b:get_latest_state(c,a.capability_id,a.attribute_name)==nil
end
local function j(b,bd)
if type(bd)~=l or bd==""then
return
end
if not r(b,d,o.capability_id)then
return
end
local g=i(b,o,o.attribute_name,true)if g==nil then
return
end
local O=o.maximum_length or 512
local w=be.truncate(bd,O)if w==nil then
return
end
aW.info(string.format("[%s] Driver message emit requested: %s",y(b),w))N(b,d,g{value=w})
end
local function ao(b,c,a,h,bA)
if type(a)~=e or type(a.attribute_name)~=l or h==nil then
return
end
local g=i(b,a,a.attribute_name,true)if g==nil then
return
end
local aS=bA~=nil and{value=h,unit=bA}or{value=h}aW.info(string.format("[%s] Custom numeric emit requested: %s=%s",y(b),a.capability_id,tostring(h)))N(b,c,g(aS))
end
local function aA(b,c,a,h)
if type(a)~=e or type(a.attribute_name)~=l or type(h)~=l or h==""then
return
end
local g=i(b,a,a.attribute_name,true)if g==nil then
return
end
aW.info(string.format("[%s] Custom enum emit requested: %s=%s",y(b),a.capability_id,tostring(h)))N(b,c,g{value=h})
end
local function aB(b,c,a,h)
if type(a)~=e or type(a.attribute_name)~=l
or type(h)~=l then
return
end
local g=i(b,a,a.attribute_name,true)if g==nil then
return
end
aW.info(string.format("[%s] Custom text emit requested: %s=%s",y(b),a.capability_id,h))N(b,c,g{value=h})
end
local function aj(b)
if type(b)~=e then
return
end
local T=ap(b)if T.__complete==true then
return
end
local bz,ah={},false
local function bn(m)
if type(m)~=l or m==""or bz[m]then
return
end
if not r(b,d,m)then
return
end
if T[m]==true then
return
end
bz[m]=true
local ok,bF=pcall(aP.get_capability_definition,m,1,true)if not ok then
ah=true
aW.warn(string.format("[%s] Failed to refresh capability definition for %s: %s",y(b),m,tostring(bF)))return
end
T[m]=true
end
L(function(B)
for _,a in ipairs(B)do
bn(a.capability_id)end
end)
bn(o.capability_id)if not ah then
T.__complete=true
end
end
local function aD(b,t)
H(b,K,d,function(a)
local s,az=Y(b,t,a,d),i(b,a,a.range_attribute_name,false)if s~=nil and az~=nil then
local aS={value={minimum=s.minimum,maximum=s.maximum,step=s.step}}if s.unit~=nil then
aS.unit=s.unit
end
N(b,d,az(aS))end
end)
end
local function aQ(b,t)
H(b,U,d,function(a)
local g,f=i(b,a,a.supported_attribute_name,false),ac(t,a)if g~=nil and type(f)==e and f[1]~=nil then
N(b,d,g{value=f})end
end)
end
local function aT(b)
if type(b)~=e then
return
end
local function au(a,c)
c=c or d
if not r(b,c,a.capability_id)then
return
end
local g=i(b,a,a.attribute_name,true)if g==nil then
return
end
aW.info(string.format("[%s] Custom capability ready: %s.%s",y(b),a.capability_id,a.attribute_name))
end
L(function(B)
for _,a in ipairs(B)do
au(a)end
end)
au(o)
end
local function am(b,B)
for _,a in ipairs(B)do
if r(b,d,a.capability_id)and ax(b,d,a)then
return true
end
end
return false
end
local function Z(b)
for _,aK in ipairs(ay)do
if am(b,aK.definitions)then
return true
end
end
return false
end
local function Q(b,q)
if q==nil or q.datapoints==nil then
return false
end
if q.initial_custom_state_query==false then
return false
end
if not Z(b)then
return false
end
if b:get_field(E)then
return false
end
b:set_field(E,true,{persist=false})j(b,"Initial custom state query requested.")
if aM(b,2,"initial custom state query",function()
q:send_state_request(b)j(b,"Initial custom state query sent.")
end)then
return true
end
q:send_state_request(b)j(b,"Initial custom state query sent.")return true
end
local function V(b,c,z,h)
local q=aJ(b)local aZ=q and q.datapoints or nil
if type(aZ)~=e then
return h
end
local al=c or d
for _,p in ipairs(aZ)do
if type(p)==e
and(p.name==z or p.key==z)and(p.component==nil or p.component==al)and type(p.optimistic_value)=="function"then
local ok,bk=pcall(p.optimistic_value,h,b,{component_id=al,mapping=p})if ok and type(bk)==k then
return bk
end
return h
end
end
return h
end
local function C(b,a,ba)
j(b,string.format("%s %s No change applied.",a.label,ba))
end
local function av(x,a)
x[a.capability_id]=x[a.capability_id]or{}
x[a.capability_id][a.command_name]=function(_,b,D)
local c=D.component or d
if not at(b,c,a.mapping_name)then
C(b,a,"is not supported by this device.")return
end
local n,t=D.args and D.args[a.argument_name]or nil,ak(b)
local s=Y(b,t,a,c)local w,ar=aa(n,s and s.minimum or nil,s and s.maximum or nil,s and s.step or nil,s and s.allowed_values or nil)if w==nil then
C(b,a,"value is invalid.")return
end
if ar then
j(b,string.format("%s adjusted from %s to %s.",a.label,tostring(n),tostring(w)))end
local aG,X=pcall(br,b,D,a.mapping_name,w)if not aG then
C(b,a,"command failed.")aW.error(string.format(P,y(b),a.capability_id,tostring(X)))return
end
if not X then
C(b,a,"is not supported by this device.")return
end
if I(b,c,a.mapping_name)then
return
end
local aX=V(b,c,a.mapping_name,w)ao(b,c,a,aX,an(a,s))
end
end
local function aE(x,a)
x[a.capability_id]=x[a.capability_id]or{}
x[a.capability_id][a.command_name]=function(_,b,D)
local t,n=ak(b),D.args and D.args[a.argument_name]or nil
local f=ac(t,a)local w=ai(n,f)if w==nil then
local bb=type(f)==e and table.concat(f,", ")or"none"j(b,string.format("%s value is invalid. Supported values: %s.",a.label,bb))return
end
local aG,X=pcall(br,b,D,a.mapping_name,w)if not aG then
j(b,string.format("%s command failed. No change applied.",a.label))aW.error(string.format(P,y(b),a.capability_id,tostring(X)))return
end
if not X then
j(b,string.format("%s is not supported by this device. No change applied.",a.label))return
end
local c=D.component or d
if I(b,c,a.mapping_name)then
return
end
aA(b,c,a,w)
end
end
local function aF(x,a)
x[a.capability_id]=x[a.capability_id]or{}
x[a.capability_id][a.command_name]=function(_,b,D)
local c,n=D.component or d,D.args and D.args[a.argument_name]or nil

if type(n)~=l then
return
end
local O,as=a.maximum_length,be.length(n)
if as==nil
or(type(O)==k and as>O)then
return
end
if not at(b,c,a.mapping_name)then
return
end
local aG,X=pcall(br,b,D,a.mapping_name,n)if not aG then
aW.error(string.format(P,y(b),a.capability_id,tostring(X)))return
end
if not X then
return
end
if I(b,c,a.mapping_name)then
return
end
aB(b,c,a,n)
end
end
local function aU(x)
for _,aK in ipairs(bc)do
local B,bq=aK.definitions,aK.kind

for _,a in ipairs(B)do
if type(a.command_name)==l and a.command_name~=""and type(a.mapping_name)==l and a.mapping_name~=""then
if bq=="numeric"then
av(x,a)elseif bq=="enum"then
aE(x,a)elseif bq=="text"then
aF(x,a)end
end
end
end
end
return{diagnose_bindings=aT,emit_driver_message=j,emit_enum_metadata=aQ,emit_numeric_metadata=aD,maybe_request_initial_custom_state=Q,refresh_definitions=aj,register_handlers=aU}
end
return{create=by}
