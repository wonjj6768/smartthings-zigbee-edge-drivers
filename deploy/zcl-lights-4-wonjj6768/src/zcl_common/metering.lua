local n,j,e="function","number","table"
local function bp(w)
local az,an,ac,W=require"st.capabilities",require"runtime.capability_metadata",require"runtime.capability_support",require"st.zigbee.constants"local g,u,Z,N,ab=an.by_emit_name.power_poll_interval,an.by_emit_name.last_power_response_time,"_zcl_power_poll_interval_seconds","_zcl_last_power_response_at","_zcl_switch_state"

local l=g and g.default_range or{}local t,s,H,aa=l.minimum or 5,l.maximum or 3600,l.step or 5,l.unit or"s"


local ah="--"local aD,ap,am,o,T,Y,J=3600,{1,3,10,30},{1,3},{},{demand="energy",summation="energy"},setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})

local function aV(f)
if type(f)==e then
f=f.value
end
if type(f)~=j then
return nil
end
return f
end
local function v(c)
return w.normalize_endpoint(c)or 1
end
local function aU(f)
if type(f)==e then
f=f.value
end
if type(f)=="string"and f~=""then
local bE=tonumber(f)if bE~=nil then
f=bE
end
end
if type(f)~=j or f~=f or f==math.huge or f==-math.huge then
return nil
end
return math.floor(f+0.5)
end
local function F(f)
f=aU(f)if f==nil then
return nil
end
if f<t then
f=t
elseif f>s then
f=s
end
f=math.floor((f/H)+0.5)*H
if f<t then
f=t
elseif f>s then
f=s
end
return f
end
local function I(a,r)
if r==nil then
return false
end
return ac.supports(a,r.ID,"main")
end
local function av(a,bo)
return ac.supports(a,bo,"main")
end
local function ak(a,by)
if by==nil then
return false
end
if type(a.emit_component_event)==n then
a:emit_component_event({id="main"},by)return true
end
if type(a.emit_event)==n then
a:emit_event(by)return true
end
return false
end
local aX=ac.is_callable
local function A(a,bb,ae)
if type(bb)~=e or type(ae)~="string"or ae==""then
return nil,nil
end
if not av(a,bb.capability_id)then
return nil,nil
end
local r=az[bb.capability_id]local D=r and r[ae]or nil
if not aX(D)and r and type(r.attributes)==e then
D=r.attributes[ae]end
if not aX(D)then
D=nil
end
return r,D
end
local function aw(aS)
if type(aS)~=j or aS<=0 then
return ah
end
return os.date("!%Y-%m-%d %H:%M:%S UTC",aS)
end
local function S(a,b)
if type(b)~=e then
return nil
end
local aH
for _,i in ipairs(b)do
if type(i)==e then
local d=w.mapping_meta(i)if d~=nil and d.metering_kind=="power"and not d.write_only then
local aR=w.build_mapping_context(a,i,nil)local bl={mapping=i,meta=d,context=aR}if aR.component_id=="main"then
return bl
end
if aH==nil then
aH=bl
end
end
end
end
return aH
end
local function V(a,b)
local bG=S(a,b)if bG==nil then
return nil
end
return F(bG.meta.poll_interval)
end
local function Q(a,b)
local br=F(a:get_field(Z))if br~=nil then
return br
end
return V(a,b)
end
local function M(f)
if f==true or f=="on"then
return"on"end
if f==false or f=="off"then
return"off"end
return nil
end
local function ad(a)
local bH=M(a:get_field(ab))if bH~=nil then
return bH
end
local bD=M(type(a.get_latest_state)==n and
a:get_latest_state("main",az.switch.ID,"switch")or nil)if bD~=nil then
return bD
end
return nil
end
local function B(a)
return I(a,az.switch)
end
local function at(a,b)
if type(b)~=e then
return false
end
local aN,aq=0,{}
for _,i in ipairs(b)do
if type(i)==e then
local d=w.mapping_meta(i)if d~=nil and d.metering_kind~=nil and not d.write_only then
local p=w.build_mapping_context(a,i,nil)local bg=string.format("%04X:%04X:%s:%s",d.cluster_id or 0,d.attribute_id or 0,tostring(p.endpoint),tostring(d.mfg_code))if not aq[bg]then
aq[bg]=true
w.read_mapping(a,i,p)aN=aN+1
end
end
end
end
return aN>0
end
local function R(a,b,bk,bB,bA)
if type(b)~=e or a.thread==nil or type(a.thread.call_with_delay)~=n then
return false
end
if type(bB)~=e then
return false
end
local bn,U=false,Y[a]
if type(U)~=e then
U={}Y[a]=U
end
for _,bx in ipairs(bB)do
if type(bx)==j and bx>0 then
local aG=a.thread:call_with_delay(bx,function()
if ad(a)==bk then
at(a,b)end
end,bA)
if aG~=nil then
U[#U+1]=aG
bn=true
end
end
end
return bn
end
local function aE(a,b,d)
if d==nil then
return nil
end
local q=d.poll_interval
if d.metering_kind=="power"then
q=Q(a,b)end
if type(q)~=j or q<=0 then
return q
end
if not B(a)or d.metering_kind==nil then
return q
end
if ad(a)=="off"and d.metering_kind~="voltage"then
return aD
end
return q
end
local function al(a,b)
local aB=Q(a,b)local r,D=A(a,g,g and g.attribute_name or nil)if aB==nil or D==nil or not I(a,r)then
return false
end
local _,aF=A(a,g,g and g.range_attribute_name or nil)if aF~=nil then
ak(a,aF{value={minimum=t,maximum=s,step=H},unit=aa})end
ak(a,D{value=aB,unit=aa})return true
end
local function L(a)
local r,D=A(a,u,u and u.attribute_name or nil)if D==nil or not I(a,r)then
return false
end
ak(a,D{value=aw(a:get_field(N))})return true
end
local function bm(bF,C,c)
return string.format("_zcl_metering:%s:%s:%d",tostring(bF),tostring(C),v(c))
end
local function aj(bF,aA,bh,bq,aM,aT)
local K,G,O=w.get_generated_cluster_id(aA),w.get_generated_attribute_by_name(aA,bh),w.get_generated_attribute_by_name(aA,bq)if K==nil or G==nil or O==nil then
return nil
end
return{kind=bF,cluster_id=K,multiplier_attribute_id=G.ID,divisor_attribute_id=O.ID,multiplier_store_key=aM,divisor_store_key=aT}
end
local function bi(a,h,C,f,c)
local X=aV(f)if X==nil then
return false
end
a:set_field(bm(h.kind,C,c),X,{persist=true})if v(c)==1 then
if C=="multiplier"and h.multiplier_store_key~=nil then
a:set_field(h.multiplier_store_key,X,{persist=true})elseif C=="divisor"and h.divisor_store_key~=nil then
a:set_field(h.divisor_store_key,X,{persist=true})end
end
return true
end
local function ay(a,h,C,c)
c=v(c)local X=a:get_field(bm(h.kind,C,c))if type(X)==j then
return X
end
if c==1 then
local ax=C=="multiplier"and h.multiplier_store_key or h.divisor_store_key
if ax~=nil then
X=a:get_field(ax)if type(X)==j then
return X
end
end
end
return nil
end
local function as(a,i,d,h,c)
local bc=d.physical_reportable_change
if type(bc)~=j or bc<=0 then
return nil
end
local G,O=ay(a,h,"multiplier",c),ay(a,h,"divisor",c)if type(G)~=j or G<=0 or type(O)~=j or O<=0 then
return nil
end
local bv=bc*O/G
if bv~=bv or bv==math.huge or bv==-math.huge then
return nil
end
local aK=math.floor(bv+0.5)if aK<=0 or math.abs(bv-aK)>0.000000001 then
return nil
end
if type(d.data_type)==n then
return d.data_type(aK)end
if type(d.data_type)==e then
local mt=getmetatable(d.data_type)if type(mt)==e and type(mt.__call)==n then
return d.data_type(aK)end
end
return aK
end
local function au(a,h,c,b)
if type(b)~=e or type(a.send)~=n then
return false
end
local aQ,aq=false,{}
for _,i in ipairs(b)do
local d=type(i)==e and w.mapping_meta(i)or nil
if d~=nil and d.metering_kind==h.kind and d.physical_reportable_change~=nil then
local aR=w.build_mapping_context(a,i,nil)local ba=v(aR.endpoint)if ba==c and d.cluster_id~=nil and d.attribute_id~=nil then
local bg=string.format("%04X:%04X:%d",d.cluster_id,d.attribute_id,c)if not aq[bg]then
aq[bg]=true
local ag=as(a,i,d,h,c)if ag~=nil then
local aP=require"zcl_common.reporting"local bJ,bd=aP.configuration(w,a,i,ag)or{cluster=d.cluster_id,attribute=d.attribute_id,minimum_interval=d.minimum_interval or 0,maximum_interval=d.maximum_interval or 300,data_type=d.data_type,reportable_change=ag,mfg_code=d.mfg_code},aP.describe(w,i,a)aP.send_config(a,bd and bd.key,bJ,c)aQ=true
end
end
end
end
end
return aQ
end
local function af(a,h,C,c,b)
local y=J[a]if y==nil then
y={}J[a]=y
end
y[h.kind]=y[h.kind]or{}local bz=y[h.kind][c]or{}y[h.kind][c]=bz
bz[C]=true
if bz.multiplier~=true or bz.divisor~=true then
return false
end
y[h.kind][c]={}return au(a,h,c,b)
end
local function aC(a,h,c)
local y=J[a]if y==nil then
y={}J[a]=y
end
y[h.kind]=y[h.kind]or{}y[h.kind][c]={}
end
local function aY(a,h,E,c)
if w.read_attribute==nil then
return false
end
return w.read_attribute(a,h.cluster_id,E,c)
end
local function ar(a)
local U=Y[a]if type(U)~=e or a.thread==nil or type(a.thread.cancel_timer)~=n then
Y[a]=nil
return
end
for _,aG in ipairs(U)do
if aG~=nil then
a.thread:cancel_timer(aG)end
end
Y[a]=nil
end
local function P()
if next(o)~=nil then
return
end
o.energy=aj("energy","SimpleMetering","Multiplier","Divisor",W.SIMPLE_METERING_MULTIPLIER_KEY,W.SIMPLE_METERING_DIVISOR_KEY)o.power=aj("power","ElectricalMeasurement","ACPowerMultiplier","ACPowerDivisor",W.ELECTRICAL_MEASUREMENT_MULTIPLIER_KEY,W.ELECTRICAL_MEASUREMENT_DIVISOR_KEY)o.voltage=aj("voltage","ElectricalMeasurement","ACVoltageMultiplier","ACVoltageDivisor")o.current=aj("current","ElectricalMeasurement","ACCurrentMultiplier","ACCurrentDivisor")o.frequency=aj("frequency","ElectricalMeasurement","ACFrequencyMultiplier","ACFrequencyDivisor")for _,h in pairs(o)do
if h~=nil then
w.register_attribute(h.cluster_id,h.multiplier_attribute_id)w.register_attribute(h.cluster_id,h.divisor_attribute_id)end
end
end
local function ao(K,E,m,k)
local ai=type(m)==e and m.ID or nil
if type(k)==e then
if k.mfg_code~=nil then return false end
if k.zb_rx~=nil then
local bw=k.zb_rx.body
local bf=bw and bw.zcl_header
local be=bf and bf.frame_ctrl
if be==nil or type(be.is_mfg_specific_set)~=n or be:is_mfg_specific_set()or type(be.get_frame_type)~=n or be:get_frame_type()~=0 then return false end
local bj=bf.cmd and bf.cmd.value
if bj~=1 and bj~=10 then return false end
ai=nil
for _,aO in ipairs(bw.zcl_body and bw.zcl_body.attr_records or{})do
if aO.attr_id.value==E then
local bu=aO.status and aO.status.value
if(bj==1 and bu~=0)or(bu~=nil and bu~=0)then return false end
ai=aO.data_type and aO.data_type.value
break
end
end
if ai==nil then return false end
end
end
if ai==nil then return true end
if K==1794 then return ai==34 or ai==42 end
return ai==33
end
function w.handle_internal_attribute(a,K,E,m,k)
P()local c=v(type(k)==e and
(k.endpoint or k.src_endpoint)or nil)local b=type(k)==e and k.zcl_clusters or nil
for _,h in pairs(o)do
if h~=nil and K==h.cluster_id then
if E==h.multiplier_attribute_id then
if not ao(K,E,m,k)then return false end
local aI=bi(a,h,"multiplier",m,c)if aI then
af(a,h,"multiplier",c,b)end
return aI
end
if E==h.divisor_attribute_id then
if not ao(K,E,m,k)then return false end
local aI=bi(a,h,"divisor",m,c)if aI then
af(a,h,"divisor",c,b)end
return aI
end
end
end
return false
end
function w.scale_mapping_value(a,i,m,d,p)
if m==nil or d==nil then
return m
end
local h=d.metering_kind and o[T[d.metering_kind]or d.metering_kind]or nil
if h~=nil and type(m)==j and not d.ignore_reported_scaler then
local c=p and p.endpoint or nil
local x,z=ay(a,h,"multiplier",c),ay(a,h,"divisor",c)if T[d.metering_kind]then
local bC=x and x~=0 and
z and z~=0 and x/z
return m*(bC and bC*(d.metering_kind=="demand"and 1000 or 1)or 1)end
local G,O=x or 1,z or 1

if O==0 then
O=1
end
if G~=O or(d.use_reported_unity_scaler and
x~=nil and z~=nil and z~=0)then
return m*G/O
end
end
if d.scale==nil or d.scale==1 then
return m
end
if type(m)==j and type(d.scale)==j and d.scale~=0 then
return m/d.scale
end
return m
end
function w.read_metering_scalers(a,b)
P()if type(b)~=e then
return false
end
local aQ,aq,aZ=false,{},{}
for _,i in ipairs(b)do
if type(i)==e then
local d=w.mapping_meta(i)local h=d and d.metering_kind and o[T[d.metering_kind]or d.metering_kind]or nil
if h~=nil and not d.ignore_reported_scaler then
local p=w.build_mapping_context(a,i,nil)local c=v(p.endpoint)local bs=string.format("%s:%d",h.kind,c)if not aZ[bs]then
aZ[bs]=true
aC(a,h,c)end
local aL=string.format("%04X:%04X:%d",h.cluster_id,h.multiplier_attribute_id,c)if not aq[aL]then
aq[aL]=true
aQ=aY(a,h,h.multiplier_attribute_id,c)or aQ
end
local aW=string.format("%04X:%04X:%d",h.cluster_id,h.divisor_attribute_id,c)if not aq[aW]then
aq[aW]=true
aQ=aY(a,h,h.divisor_attribute_id,c)or aQ
end
end
end
end
return aQ
end
function w.emit_power_polling_state(a,b)
if S(a,b)==nil then
return false
end
local aJ=false
aJ=al(a,b)or aJ
aJ=L(a)or aJ
return aJ
end
function w.set_power_poll_interval(a,b,f)
if V(a,b)==nil then
return false
end
local aB=F(f)if aB==nil then
return false
end
a:set_field(Z,aB,{persist=true})w.start_runtime(a,b)w.emit_power_polling_state(a,b)return true
end
function w.handle_metering_value(a,_,f,d)
if d==nil or d.metering_kind~="power"or type(f)~=j then
return false
end
local aS=os.time()if type(aS)~=j then
return false
end
a:set_field(N,aS,{persist=false})L(a)return true
end
function w.begin_power_poll_burst(a,b)
if not B(a)then
return false
end
a:set_field(ab,"on",{persist=false})if type(b)==e then
w.start_runtime(a,b)R(a,b,"on",ap,"zcl on-state confirm poll")end
return true
end
function w.handle_switch_state(a,b,f)
f=M(f)if not B(a)or f==nil then
return false
end
local bt=ad(a)a:set_field(ab,f,{persist=false})if f=="on"and bt~="on"then
return w.begin_power_poll_burst(a,b)end
if f=="off"and bt~="off"then
if type(b)==e then
w.start_runtime(a,b)R(a,b,"off",am,"zcl off-state confirm poll")end
return true
end
return false
end
function w.start_runtime(a,b)
ar(a)if type(b)~=e or a.thread==nil or type(a.thread.call_on_schedule)~=n then
return false
end
local U,aq={},{}for _,i in ipairs(b)do
if type(i)==e then
local d=w.mapping_meta(i)local q=aE(a,b,d)if d~=nil and type(q)==j and q>0 and not d.write_only then
local p=w.build_mapping_context(a,i,nil)local bg=string.format("%04X:%04X:%s:%s",d.cluster_id or 0,d.attribute_id or 0,tostring(p.endpoint),tostring(d.mfg_code))if not aq[bg]then
aq[bg]=true
local aG=a.thread:call_on_schedule(q,function()
w.read_mapping(a,i,w.build_mapping_context(a,i,nil))
end,string.format("zcl metering poll %s",tostring(d.name or bg)))
if aG~=nil then
U[#U+1]=aG
end
end
end
end
end
Y[a]=U
return #U>0
end
function w.stop_runtime(a)
ar(a)
end
P()
end
return bp
