local s,j,g="function","number","table"
local function bj(v)
local ax,al,aa,U=require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_support",require"st.zigbee.constants"local f,r,X,K,Z=al.by_emit_name.power_poll_interval,al.by_emit_name.last_power_response_time,"_zcl_power_poll_interval_seconds","_zcl_last_power_response_at","_zcl_switch_state"

local k=f and f.default_range or{}local q,p,F,Y=k.minimum or 5,k.maximum or 3600,k.step or 5,k.unit or"s"


local af="--"local aB,am,ak,l,R,W,H=3600,{1,3,10,30},{1,3},{},{demand="energy",summation="energy"},setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})

local function aS(e)
if type(e)==g then
e=e.value
end
if type(e)~=j then
return nil
end
return e
end
local function t(c)
return v.normalize_endpoint(c)or 1
end
local function aR(e)
if type(e)==g then
e=e.value
end
if type(e)=="string"and e~=""then
local bw=tonumber(e)if bw~=nil then
e=bw
end
end
if type(e)~=j or e~=e or e==math.huge or e==-math.huge then
return nil
end
return math.floor(e+0.5)
end
local function D(e)
e=aR(e)if e==nil then
return nil
end
if e<q then
e=q
elseif e>p then
e=p
end
e=math.floor((e/F)+0.5)*F
if e<q then
e=q
elseif e>p then
e=p
end
return e
end
local function G(a,o)
if o==nil then
return false
end
return aa.supports(a,o.ID,"main")
end
local function as(a,bi)
return aa.supports(a,bi,"main")
end
local function ai(a,bq)
if bq==nil then
return false
end
if type(a.emit_component_event)==s then
a:emit_component_event({id="main"},bq)return true
end
if type(a.emit_event)==s then
a:emit_event(bq)return true
end
return false
end
local aU=aa.is_callable
local function z(a,aY,ac)
if type(aY)~=g or type(ac)~="string"or ac==""then
return nil,nil
end
if not as(a,aY.capability_id)then
return nil,nil
end
local o=ax[aY.capability_id]local C=o and o[ac]or nil
if not aU(C)and o and type(o.attributes)==g then
C=o.attributes[ac]end
if not aU(C)then
C=nil
end
return o,C
end
local function at(aP)
if type(aP)~=j or aP<=0 then
return af
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",aP)
end
local function Q(a,b)
if type(b)~=g then
return nil
end
local aF
for _,i in ipairs(b)do
if type(i)==g then
local d=v.mapping_meta(i)if d~=nil and d.metering_kind=="power"and not d.write_only then
local aO=v.build_mapping_context(a,i,nil)local bf={mapping=i,meta=d,context=aO}if aO.component_id=="main"then
return bf
end
if aF==nil then
aF=bf
end
end
end
end
return aF
end
local function T(a,b)
local by=Q(a,b)if by==nil then
return nil
end
return D(by.meta.poll_interval)
end
local function O(a,b)
local bl=D(a:get_field(X))if bl~=nil then
return bl
end
return T(a,b)
end
local function J(e)
if e==true or e=="on"then
return"on"end
if e==false or e=="off"then
return"off"end
return nil
end
local function ab(a)
local bz=J(a:get_field(Z))if bz~=nil then
return bz
end
local bv=J(type(a.get_latest_state)==s and
a:get_latest_state("main",ax.switch.ID,"switch")or nil)if bv~=nil then
return bv
end
return nil
end
local function A(a)
return G(a,ax.switch)
end
local function aq(a,b)
if type(b)~=g then
return false
end
local aL,an=0,{}
for _,i in ipairs(b)do
if type(i)==g then
local d=v.mapping_meta(i)if d~=nil and d.metering_kind~=nil and not d.write_only then
local m=v.build_mapping_context(a,i,nil)local bb=string.format("%04X:%04X:%s:%s",d.cluster_id or 0,d.attribute_id or 0,tostring(m.endpoint),tostring(d.mfg_code))if not an[bb]then
an[bb]=true
v.read_mapping(a,i,m)aL=aL+1
end
end
end
end
return aL>0
end
local function P(a,b,be,bt,bs)
if type(b)~=g or a.thread==nil or type(a.thread.call_with_delay)~=s then
return false
end
if type(bt)~=g then
return false
end
local bh,S=false,W[a]
if type(S)~=g then
S={}W[a]=S
end
for _,bp in ipairs(bt)do
if type(bp)==j and bp>0 then
local aE=a.thread:call_with_delay(bp,function()
if ab(a)==be then
aq(a,b)end
end,bs)
if aE~=nil then
S[#S+1]=aE
bh=true
end
end
end
return bh
end
local function aC(a,b,d)
if d==nil then
return nil
end
local n=d.poll_interval
if d.metering_kind=="power"then
n=O(a,b)end
if type(n)~=j or n<=0 then
return n
end
if not A(a)or d.metering_kind==nil then
return n
end
if ab(a)=="off"and d.metering_kind~="voltage"then
return aB
end
return n
end
local function aj(a,b)
local az=O(a,b)local o,C=z(a,f,f and f.attribute_name or nil)if az==nil or C==nil or not G(a,o)then
return false
end
local _,aD=z(a,f,f and f.range_attribute_name or nil)if aD~=nil then
ai(a,aD{value={minimum=q,maximum=p,step=F},unit=Y})end
ai(a,C{value=az,unit=Y})return true
end
local function I(a)
local o,C=z(a,r,r and r.attribute_name or nil)if C==nil or not G(a,o)then
return false
end
ai(a,C{value=at(a:get_field(K))})return true
end
local function bg(bx,B,c)
return string.format("_zcl_metering:%s:%s:%d",tostring(bx),tostring(B),t(c))
end
local function ah(bx,ay,bc,bk,aK,aQ)
local av,E,M=v.get_generated_cluster_id(ay),v.get_generated_attribute_by_name(ay,bc),v.get_generated_attribute_by_name(ay,bk)if av==nil or E==nil or M==nil then
return nil
end
return{kind=bx,cluster_id=av,multiplier_attribute_id=E.ID,divisor_attribute_id=M.ID,multiplier_store_key=aK,divisor_store_key=aQ}
end
local function bd(a,h,B,e,c)
local V=aS(e)if V==nil then
return false
end
a:set_field(bg(h.kind,B,c),V,{persist=true})if t(c)==1 then
if B=="multiplier"and h.multiplier_store_key~=nil then
a:set_field(h.multiplier_store_key,V,{persist=true})elseif B=="divisor"and h.divisor_store_key~=nil then
a:set_field(h.divisor_store_key,V,{persist=true})end
end
return true
end
local function aw(a,h,B,c)
c=t(c)local V=a:get_field(bg(h.kind,B,c))if type(V)==j then
return V
end
if c==1 then
local au=B=="multiplier"and h.multiplier_store_key or h.divisor_store_key
if au~=nil then
V=a:get_field(au)if type(V)==j then
return V
end
end
end
return nil
end
local function ap(a,i,d,h,c)
local aZ=d.physical_reportable_change
if type(aZ)~=j or aZ<=0 then
return nil
end
local E,M=aw(a,h,"multiplier",c),aw(a,h,"divisor",c)if type(E)~=j or E<=0 or type(M)~=j or M<=0 then
return nil
end
local bo=aZ*M/E
if bo~=bo or bo==math.huge or bo==-math.huge then
return nil
end
local aI=math.floor(bo+0.5)if aI<=0 or math.abs(bo-aI)>0.000000001 then
return nil
end
if type(d.data_type)==s then
return d.data_type(aI)end
if type(d.data_type)==g then
local mt=getmetatable(d.data_type)if type(mt)==g and type(mt.__call)==s then
return d.data_type(aI)end
end
return aI
end
local function ar(a,h,c,b)
if type(b)~=g or type(a.send)~=s then
return false
end
local aN,an=false,{}
for _,i in ipairs(b)do
local d=type(i)==g and v.mapping_meta(i)or nil
if d~=nil and d.metering_kind==h.kind and d.physical_reportable_change~=nil then
local aO=v.build_mapping_context(a,i,nil)local aX=t(aO.endpoint)if aX==c and d.cluster_id~=nil and d.attribute_id~=nil then
local bb=string.format("%04X:%04X:%d",d.cluster_id,d.attribute_id,c)if not an[bb]then
an[bb]=true
local ae=ap(a,i,d,h,c)if ae~=nil then
local aM=require"zcl_common.reporting"local bA,ba=aM.configuration(v,a,i,ae)or{cluster=d.cluster_id,attribute=d.attribute_id,minimum_interval=d.minimum_interval or 0,maximum_interval=d.maximum_interval or 300,data_type=d.data_type,reportable_change=ae,mfg_code=d.mfg_code},aM.describe(v,i,a)aM.send_config(a,ba and ba.key,bA,c)aN=true
end
end
end
end
end
return aN
end
local function ad(a,h,B,c,b)
local x=H[a]if x==nil then
x={}H[a]=x
end
x[h.kind]=x[h.kind]or{}local br=x[h.kind][c]or{}x[h.kind][c]=br
br[B]=true
if br.multiplier~=true or br.divisor~=true then
return false
end
x[h.kind][c]={}return ar(a,h,c,b)
end
local function aA(a,h,c)
local x=H[a]if x==nil then
x={}H[a]=x
end
x[h.kind]=x[h.kind]or{}x[h.kind][c]={}
end
local function aV(a,h,ag,c)
if v.read_attribute==nil then
return false
end
return v.read_attribute(a,h.cluster_id,ag,c)
end
local function ao(a)
local S=W[a]if type(S)~=g or a.thread==nil or type(a.thread.cancel_timer)~=s then
W[a]=nil
return
end
for _,aE in ipairs(S)do
if aE~=nil then
a.thread:cancel_timer(aE)end
end
W[a]=nil
end
local function N()
if next(l)~=nil then
return
end
l.energy=ah("energy","SimpleMetering","Multiplier","Divisor",U.SIMPLE_METERING_MULTIPLIER_KEY,U.SIMPLE_METERING_DIVISOR_KEY)l.power=ah("power","ElectricalMeasurement","ACPowerMultiplier","ACPowerDivisor",U.ELECTRICAL_MEASUREMENT_MULTIPLIER_KEY,U.ELECTRICAL_MEASUREMENT_DIVISOR_KEY)l.voltage=ah("voltage","ElectricalMeasurement","ACVoltageMultiplier","ACVoltageDivisor")l.current=ah("current","ElectricalMeasurement","ACCurrentMultiplier","ACCurrentDivisor")l.frequency=ah("frequency","ElectricalMeasurement","ACFrequencyMultiplier","ACFrequencyDivisor")for _,h in pairs(l)do
if h~=nil then
v.register_attribute(h.cluster_id,h.multiplier_attribute_id)v.register_attribute(h.cluster_id,h.divisor_attribute_id)end
end
end
function v.handle_internal_attribute(a,av,ag,u,L)
N()local c=t(type(L)==g and
(L.endpoint or L.src_endpoint)or nil)local b=type(L)==g and L.zcl_clusters or nil
for _,h in pairs(l)do
if h~=nil and av==h.cluster_id then
if ag==h.multiplier_attribute_id then
local aG=bd(a,h,"multiplier",u,c)if aG then
ad(a,h,"multiplier",c,b)end
return aG
end
if ag==h.divisor_attribute_id then
local aG=bd(a,h,"divisor",u,c)if aG then
ad(a,h,"divisor",c,b)end
return aG
end
end
end
return false
end
function v.scale_mapping_value(a,i,u,d,m)
if u==nil or d==nil then
return u
end
local h=d.metering_kind and l[R[d.metering_kind]or d.metering_kind]or nil
if h~=nil and type(u)==j and not d.ignore_reported_scaler then
local c=m and m.endpoint or nil
local w,y=aw(a,h,"multiplier",c),aw(a,h,"divisor",c)if R[d.metering_kind]then
local bu=w and w~=0 and
y and y~=0 and w/y
return u*(bu and bu*(d.metering_kind=="demand"and 1000 or 1)or 1)end
local E,M=w or 1,y or 1

if M==0 then
M=1
end
if E~=M or(d.use_reported_unity_scaler and
w~=nil and y~=nil and y~=0)then
return u*E/M
end
end
if d.scale==nil or d.scale==1 then
return u
end
if type(u)==j and type(d.scale)==j and d.scale~=0 then
return u/d.scale
end
return u
end
function v.read_metering_scalers(a,b)
N()if type(b)~=g then
return false
end
local aN,an,aW=false,{},{}
for _,i in ipairs(b)do
if type(i)==g then
local d=v.mapping_meta(i)local h=d and d.metering_kind and l[R[d.metering_kind]or d.metering_kind]or nil
if h~=nil and not d.ignore_reported_scaler then
local m=v.build_mapping_context(a,i,nil)local c=t(m.endpoint)local bm=string.format("%s:%d",h.kind,c)if not aW[bm]then
aW[bm]=true
aA(a,h,c)end
local aJ=string.format("%04X:%04X:%d",h.cluster_id,h.multiplier_attribute_id,c)if not an[aJ]then
an[aJ]=true
aN=aV(a,h,h.multiplier_attribute_id,c)or aN
end
local aT=string.format("%04X:%04X:%d",h.cluster_id,h.divisor_attribute_id,c)if not an[aT]then
an[aT]=true
aN=aV(a,h,h.divisor_attribute_id,c)or aN
end
end
end
end
return aN
end
function v.emit_power_polling_state(a,b)
if Q(a,b)==nil then
return false
end
local aH=false
aH=aj(a,b)or aH
aH=I(a)or aH
return aH
end
function v.set_power_poll_interval(a,b,e)
if T(a,b)==nil then
return false
end
local az=D(e)if az==nil then
return false
end
a:set_field(X,az,{persist=true})v.start_runtime(a,b)v.emit_power_polling_state(a,b)return true
end
function v.handle_metering_value(a,_,e,d)
if d==nil or d.metering_kind~="power"or type(e)~=j then
return false
end
local aP=os.time()if type(aP)~=j then
return false
end
a:set_field(K,aP,{persist=false})I(a)return true
end
function v.begin_power_poll_burst(a,b)
if not A(a)then
return false
end
a:set_field(Z,"on",{persist=false})if type(b)==g then
v.start_runtime(a,b)P(a,b,"on",am,"zcl on-state confirm poll")end
return true
end
function v.handle_switch_state(a,b,e)
e=J(e)if not A(a)or e==nil then
return false
end
local bn=ab(a)a:set_field(Z,e,{persist=false})if e=="on"and bn~="on"then
return v.begin_power_poll_burst(a,b)end
if e=="off"and bn~="off"then
if type(b)==g then
v.start_runtime(a,b)P(a,b,"off",ak,"zcl off-state confirm poll")end
return true
end
return false
end
function v.start_runtime(a,b)
ao(a)if type(b)~=g or a.thread==nil or type(a.thread.call_on_schedule)~=s then
return false
end
local S,an={},{}for _,i in ipairs(b)do
if type(i)==g then
local d=v.mapping_meta(i)local n=aC(a,b,d)if d~=nil and type(n)==j and n>0 and not d.write_only then
local m=v.build_mapping_context(a,i,nil)local bb=string.format("%04X:%04X:%s:%s",d.cluster_id or 0,d.attribute_id or 0,tostring(m.endpoint),tostring(d.mfg_code))if not an[bb]then
an[bb]=true
local aE=a.thread:call_on_schedule(n,function()
v.read_mapping(a,i,v.build_mapping_context(a,i,nil))
end,string.format("zcl metering poll %s",tostring(d.name or bb)))
if aE~=nil then
S[#S+1]=aE
end
end
end
end
end
W[a]=S
return #S>0
end
function v.stop_runtime(a)
ao(a)
end
N()
end
return bj
