local I,f,u,h="string","function","number","table"
local function am(R)
local T,ak,ah,W,X="__zcl_mapping_bucket",setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"}),require"runtime.capability_support".is_callable
local function n(i)
if type(i)~=u or i%1~=0 then
return nil
end
return i
end
local function r(d,b)
if type(b)~=h then
return nil
end
local e=b.component_id or b.component
if type(e)==I and e~=""then
return e
end
local i=n(b.endpoint or b.src_endpoint)if i~=nil and type(d.get_component_id_for_endpoint)==f then
local K=d:get_component_id_for_endpoint(i)if type(K)==I and K~=""then
return K
end
end
return nil
end
local function o(d,b)
if type(b)~=h then
return nil
end
local i=n(b.endpoint or b.src_endpoint)if i~=nil then
return i
end
local e=b.component_id or b.component
if type(e)==I and e~=""and type(d.get_endpoint_for_component_id)==f then
local K=d:get_endpoint_for_component_id(e)if type(K)==h then
K=K[1]end
return n(K)end
return nil
end
local function B(a,ao)
local ae=ak[a]if ae~=nil then
return ae
end
local E,U=type(a.converter)==h and a.converter or nil,type(a.from_device)==f and a.from_device or nil

local Q=E and type(E.from)==f and E.from or nil
local af=a.prefer_typed_value==true or
(E and E.prefer_typed_value==true)or
false
local F=X(a.data_type)and a.data_type or nil
local P=X(a.write_type)and a.write_type or F
local q
if a.cluster_id~=nil and a.attribute_id~=nil and R.get_generated_attribute~=nil then
q=R.get_generated_attribute(a.cluster_id,a.attribute_id)end
if q==nil and a.cluster_id~=nil and a.attribute_id~=nil and R.build_dynamic_attribute~=nil then
local V=F or P
if V~=nil then
q=R.build_dynamic_attribute(a.cluster_id,a.attribute_id,V,a.read_only~=true,a.attribute_name,a.complex_type==true)end
end
local al={from_device=U or Q,custom_from_device=U~=nil,converter_from_device=Q~=nil,prefer_typed_value=af,prefer_plain_attribute_write=a.prefer_plain_attribute_write==true,to_device=type(a.to_device)==f and a.to_device or
(E and type(E.to)==f and E.to or nil),emit=type(a.emit)==f and a.emit or nil,handler=type(a.handler)==f and a.handler or nil,sender=type(a.sender)==f and a.sender or nil,command_id=type(a.command_id)==u and a.command_id or nil,command_extractor=type(a.command_extractor)==f and a.command_extractor or nil,tx_command_id=type(a.tx_command_id)==u and a.tx_command_id or nil,tx_command_direction=a.tx_command_direction=="client"and"client"or"server",endpoint=(type(a.endpoint)==u or type(a.endpoint)==f)and a.endpoint or nil,component=(type(a.component)==I or type(a.component)==f)and a.component or nil,read_only=a.read_only==true,write_only=a.write_only==true,minimum_interval=a.minimum_interval,maximum_interval=a.maximum_interval,reportable_change=a.reportable_change,reporting_defaults=a.reporting_defaults,physical_reportable_change=type(a.physical_reportable_change)==u and
a.physical_reportable_change or nil,read_on_configure=a.read_on_configure==true,read_on_refresh=a.read_on_refresh,poll_interval=type(a.poll_interval)==u and a.poll_interval or nil,ias_configure_method=a.ias_configure_method,mfg_code=type(a.mfg_code)==u and a.mfg_code or nil,profile_id=type(a.profile_id)==u and a.profile_id or nil,metering_kind=type(a.metering_kind)==I and a.metering_kind or nil,scale=type(a.scale)==u and a.scale or nil,ignore_reported_scaler=a.ignore_reported_scaler==true,use_reported_unity_scaler=a.use_reported_unity_scaler==true,attribute_def=q,data_type=F or
(q and q.base_type or nil),write_type=P or
(q and q.base_type or nil),name=a.name,cluster_id=a.cluster_id,attribute_id=a.attribute_id}if ao~=false then ak[a]=al end
return al
end
local function z(d,a,b)
local al=B(a)local i=al.endpoint
if type(i)==f then
i=i(d,a,b)end
return n(i)
end
local function s(d,a,b)
local al=B(a)local e=al.component
if type(e)==f then
e=e(d,a,b)end
if type(e)==I and e~=""then
return e
end
return nil
end
local function ab(d,a,b,as)
local g={mapping=a,value=as}if type(b)==h then
for ap,at in pairs(b)do
g[ap]=at
end
end
if g.cluster_id==nil and type(a)==h then
g.cluster_id=a.cluster_id
end
if g.attribute_id==nil and type(a)==h then
g.attribute_id=a.attribute_id
end
local i=z(d,a,g)if i==nil then
i=o(d,g)end
local e,aj=s(d,a,g),d.profile and d.profile.components
if e==nil or(aj and aj[e]==nil)then
if i~=nil and type(d.get_component_id_for_endpoint)==f then
e=d:get_component_id_for_endpoint(i)else
e=r(d,g)end
end
g.endpoint=i
g.component_id=e
g.component=e and d.profile and d.profile.components and d.profile.components[e]or nil
return g
end
local function A(a,d,b)
if type(a)~=h or d==nil then
return 0
end
local p,x,L,w,k,ai=z(d,a,b),s(d,a,b),B(a).mfg_code,o(d,b),r(d,b),type(b)==h and b.mfg_code or nil

if w==nil and k~=nil then
w=o(d,{component_id=k})end
if k==nil and w~=nil and type(d.get_component_id_for_endpoint)==f then
k=d:get_component_id_for_endpoint(w)end
local ag=type(b)==h and
n(b.endpoint or b.src_endpoint)or nil
if p~=nil and w~=p then
if ag~=nil then return-1 end
local O=x
if O==nil and type(d.get_component_id_for_endpoint)==f then
O=d:get_component_id_for_endpoint(p)end
if k==nil or O~=k then return-1 end
end
local S=p~=nil and type(b)==h and b.zb_rx~=nil
if x~=nil and k~=x and not S then
return-1
end
local Y=type(b)==h and(b.mfg_code~=nil or
b.zb_rx~=nil or
b.command_id~=nil)if Y and L~=nil and ai~=L then
return-1
end
local C=0
if p~=nil then
C=C+4
if p==w then C=C+1 end
end
if x~=nil then
C=C+2
end
if Y and L~=nil then
C=C+8
end
return C
end
local function M(m)
return type(m)==h and m[T]==true
end
local function Z(v,ap,a)
local ac=v[ap]if ac==nil then
v[ap]=a
return
end
if M(ac)then
ac[#ac+1]=a
return
end
v[ap]={[T]=true,ac,a}
end
local function G(m,d,b)
if m==nil then
return nil
end
if not M(m)then
if d==nil or A(m,d,b)>=0 then
return m
end
return nil
end
if d==nil then
return m[1]end
local N
local t=-1
for _,a in ipairs(m)do
local C=A(a,d,b)if C>t then
N=a
t=C
end
end
return N
end
local function J(m,d,b)
if m==nil then
return{}end
if not M(m)then
if d==nil or A(m,d,b)>=0 then
return{m}end
return{}end
local N={}local t
for _,a in ipairs(m)do
local C=d==nil and 0 or A(a,d,b)if C>=0 then
if t==nil or C>t then
N={a}t=C
elseif C==t then
N[#N+1]=a
end
end
end
return N
end
local function l(c)
if c==nil then
return nil
end
local ae=ah[c]if ae~=nil then
return ae
end
local y,an,aa,ad={},{},{},{}for _,a in ipairs(c)do
if type(a)==h then
local j,D=a.cluster_id,a.attribute_id

if j~=nil and D~=nil then
y[j]=y[j]or{}Z(y[j],D,a)if not ad[j]then
ad[j]=true
aa[#aa+1]=j
end
end
if a.name~=nil then
Z(an,a.name,a)end
end
end
local v={by_cluster_attribute=y,by_name=an,cluster_ids=aa}ah[c]=v
return v
end
R.normalize_endpoint=n
function R.mapping_meta(a,ao)
if type(a)~=h then
return nil
end
return B(a,ao)
end
R.resolve_context_component_id=r
R.resolve_context_endpoint=o
R.resolve_mapping_endpoint=z
R.resolve_mapping_component_id=s
R.build_mapping_context=ab
R.select_mapping_entry=G
R.collect_matching_entries=J
R.build_mapping_index=l
function R.prepare_mappings(c)
if type(c)~=h then
return c
end
if not W[c]then
W[c]=true
l(c)end
return c
end
function R.find_mapping(c,j,D,d,b)
local v=l(c)if v==nil then
return nil
end
local H=v.by_cluster_attribute[j]if H==nil then
return nil
end
return G(H[D],d,b)
end
function R.find_mappings(c,j,D,d,b)
local v=l(c)if v==nil then
return{}end
local H=v.by_cluster_attribute[j]if H==nil then
return{}end
return J(H[D],d,b)
end
function R.find_mapping_by_name(c,ar,d,b)
if c==nil or ar==nil then
return nil
end
local v=l(c)if v==nil then
return nil
end
return G(v.by_name[ar],d,b)
end
function R.has_cluster(c,j)
if c==nil then
return false
end
local v=l(c)return v~=nil and v.by_cluster_attribute[j]~=nil
end
function R.get_cluster_ids(c)
if c==nil then
return{}end
local v=l(c)if v==nil then
return{}end
local aq={}for _,j in ipairs(v.cluster_ids)do
aq[#aq+1]=j
end
return aq
end
end
return am
