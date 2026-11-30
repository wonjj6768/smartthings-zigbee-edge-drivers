local g,o,O,am,l,u,i,an="LUMI","lumi_basic","__lumi_motion_timer","__lumi_detection_interval","number","table",require"protocol.zcl",require"contracts.helpers.family"local fp,e,z,E,bz=an.create_fingerprint,require"st.capabilities",require"capabilities.events.all",require"st.zigbee.data_types",require"st.buf".Reader

local X,q=an.definition_registry()local n,t=0,65281

local function k(R)
local J=((R-2850)*100)/150
if J<0 then
return 0
elseif J>100 then
return 100
end
return math.floor(J+0.5)
end
local function h(aQ,aX)
if type(aQ)~=u then
return nil
end
if aQ[aX]~=nil then return aQ[aX]end
return aQ[tostring(aX)]
end
local function ax(j)
if type(j)~="string"then return j end
local r,at={},1
while at+1<=#j do
local aX,bl=j:byte(at,at+1)local aZ=E.get_data_type_by_id(bl)if not aZ then break end
local br=bz(j:sub(at+2))local ok,b=pcall(aZ.deserialize,br)if not ok then break end
if bl==57 or bl==58 then
r[aX]=string.unpack(bl==57 and"<f"or"<d",b:_serialize())else
r[aX]=b.value
end
if r[aX]==nil then r[aX]=b end
at=at+2+br:tell()end
return r
end
local function ac(b)
if type(b)==l and b>-65 and b<65 then return b end
end
local function p(_,b)
local F=b
if type(F)==u and F.value~=nil then
F=F.value
end
if type(F)==u and F[65281]~=nil then
F=F[65281]elseif type(F)==u and F["65281"]~=nil then
F=F["65281"]end
F=ax(F)if type(F)~=u then
return nil
end
local c,R,B,bb,bd={},h(F,1),h(F,100),h(F,101),h(F,102)if type(R)==l then
c[#c+1]=e.battery.battery(k(R))c[#c+1]=e.voltageMeasurement.voltage{value=R/1000,unit="V"}end
if type(B)==l then
local aT=B/100
if aT>-65 and aT<65 then
c[#c+1]=e.temperatureMeasurement.temperature{value=aT,unit="C"}end
end
if type(bb)==l then
local J=bb/100
if J>=0 and J<=100 then
c[#c+1]=e.relativeHumidityMeasurement.humidity(J)end
end
if type(bd)==l then
c[#c+1]=e.atmosphericPressureMeasurement.atmosphericPressure{value=bd/1000,unit="kPa"}end
return c[1]~=nil and c or nil
end
local ah={profile="sensors-temp-humidity-battery-voltage",reporting_capability_exclusions={["*"]="Z2M WSDCGQ01LM uses Lumi Basic reports/check-in; standard reporting control support is unconfirmed."},zcl_clusters={i.cluster_attribute(n,t,{name=o,emit=p,read_only=true}),i.temperature{from_device=ac},i.humidity(),i.battery()}}local al={profile="sensors-temp-humidity-pressure-battery-voltage",reporting_capability_exclusions={["*"]="Z2M WSDCGQ11LM uses Lumi Basic/measurement reports; standard reporting control support is unconfirmed."},zcl_clusters={i.cluster_attribute(n,t,{name=o,emit=p,read_only=true}),i.temperature{from_device=ac},i.humidity(),i.pressure(),i.cluster_attribute(1027,20,{read_only=true,read_on_configure=true,configure_reporting=false,
from_device=function(b,a)
a:set_field("pressure_scale",b~=-128 and b or nil)
end
}),i.cluster_attribute(1027,16,{read_only=true,configure_reporting=false,
from_device=function(b,a)
local bw=a:get_field"pressure_scale"if bw and b~=-32768 then return b/(10 ^ bw)/1000 end
end,
emit=z.atmospheric_pressure()}),i.battery(),i.battery_voltage()}}local bh={profile="sensors-illuminance-battery-voltage-lumi-pending",zcl_clusters={i.illuminance(),i.battery(),i.battery_voltage()}}
local function d(b)
return type(b)==u and b.value or b
end
local function aa(a,V)
local ae=a:get_field(O)if ae then a.thread:cancel_timer(ae)end
a:set_field(O,nil)if V>0 then
a:set_field(O,a.thread:call_with_delay(V,function()
a:set_field(O,nil)a:emit_event(e.motionSensor.motion.inactive())
end,"Aqara motion reset"))
end
end
local function aO(M,Q)
return function(a,au)
au=d(au)local x,D=a:get_field(am)or M,tonumber(a.preferences.occupancyTimeout)
local V=Q and(D or 90)or((D and D>=x)and D or x+2)aa(a,V)local bA=Q and au or(au>130536 and 0 or au-65536)return{e.motionSensor.motion.active(),e.illuminanceMeasurement.illuminance(math.max(0,bA))}
end
end
local function C(ak,H,p1,A)
return function(a,b)
local j=ax(d(b))if type(j)~=u then return end
local c,W={},d(j[1]or j["1"])if type(W)==l then
c[#c+1]=e.battery.battery(k(W))c[#c+1]=e.voltageMeasurement.voltage{value=W/1000,unit="V"}end
local B=d(j[3]or j["3"])if ak and type(B)==l then c[#c+1]=ak(a,B)end
local ag=d(j[5]or j["5"])if A and type(ag)==l then c[#c+1]=A(a,ag-1)end
local x=d(j[105]or j["105"])if p1 and type(x)==l then
a:set_field(am,x)c[#c+1]=H(a,x)end
if p1 then
local K=({[1]="low",[2]="medium",[3]="high"})[d(j[106]or j["106"])]if K then c[#c+1]=z.aqP1Sensitivity()(a,K)end
local indicator=d(j[107]or j["107"])if indicator~=nil then c[#c+1]=z.aqP1Indicator()(a,indicator==1 and"on"or"off")end
end
return #c>0 and c or nil
end
end
local function aj(a,b)
local j=ax(d(b))if type(j)~=u then return end
local c,B=p(a,{[1]=d(h(j,1)),[100]=d(h(j,100)),[101]=d(h(j,101))})or{},d(h(j,3))if type(B)==l then
c[#c+1]=z.t1HtDeviceTemperature"C"(a,B)end
local bk=d(h(j,5))if type(bk)==l then
c[#c+1]=z.t1HtPowerOutageCount()(a,bk-1)end
return #c>0 and c or nil
end
local bg={profile="sensors-aqara-t1-ht",magic_packet=false,
parent_refresh=function(a)
for _,m in ipairs{{1026,0},{1029,0},{1027,0},{1,33},{1,32}}do
i.read_attribute(a,m[1],m[2],1)end
end,
zcl_clusters={i.cluster_attribute(0,65281,{name="t1_ht_basic_heartbeat",endpoint=1,read_only=true,read_on_configure=false,emit=aj}),i.cluster_attribute(64704,247,{name="t1_ht_heartbeat",endpoint=1,read_only=true,read_on_configure=false,emit=aj}),i.temperature{endpoint=1,minimum_interval=10,maximum_interval=3600,reportable_change=100},i.humidity{endpoint=1,minimum_interval=10,maximum_interval=3600,reportable_change=100},i.pressure{endpoint=1,scale=1,minimum_interval=10,maximum_interval=3600,reportable_change=5,
emit=function(_,b)
return e.atmosphericPressureMeasurement.atmosphericPressure{value=b,unit="hPa"}
end},
i.battery{endpoint=1,minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(b,_,P)return P.raw_value<255 and b or nil end},
i.battery_voltage{endpoint=1,minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(b,_,P)return P.raw_value<255 and b or nil end,
emit=function(_,b)
return{e.voltageMeasurement.voltage{value=b,unit="V"},e.battery.battery(k(b*1000))}
end}
}}
local function ar(a,b)
if d(b)~=1 then return end
aa(a,tonumber(a.preferences.occupancyTimeout)or 90)return e.motionSensor.motion.active()
end
local function T(A)
return i.cluster_attribute(0,65282,{name="lumi_struct_battery",read_only=true,read_on_configure=false,
emit=function(a,b)
local U,c=b.elements,{}local W=U and U[2]and d(U[2].data)if type(W)==l then
c[#c+1]=e.battery.battery(k(W))c[#c+1]=e.voltageMeasurement.voltage{value=W/1000,unit="V"}end
local ag=U and U[5]and d(U[5].data)if A and type(ag)==l then c[#c+1]=A(a,ag-1)end
return #c>0 and c or nil
end
})
end
local bB={profile="safety-lumi-motion",zcl_clusters={i.cluster_attribute(1030,0,{name="lumi_occupancy",read_only=true,read_on_configure=false,emit=ar}),i.cluster_attribute(n,t,{name=o,read_only=true,read_on_configure=false,emit=C(nil,nil,nil,z.miMotionRestarts())}),T(z.miMotionRestarts())}}
local function y(bx,ak,H,aY,M,p1,A)
local Q=H==nil
local v={profile=bx,zcl_clusters={i.cluster_attribute(Q and 1024 or 64704,Q and 0 or 274,{name="lumi_motion_light",read_only=true,read_on_configure=false,emit=aO(M,Q)}),i.cluster_attribute(Q and 0 or 64704,Q and 65281 or 247,{name="lumi_motion_diagnostics",read_only=true,read_on_configure=false,emit=C(ak,H,p1,A)})}}if Q then
v.zcl_clusters[#v.zcl_clusters+1]=T(A)v.zcl_clusters[#v.zcl_clusters+1]=i.cluster_attribute(1030,0,{name="lumi_occupancy",read_only=true,read_on_configure=false,emit=ar})else
local aH=i.battery{read_on_configure=false,read_only=true}aH.minimum_interval,aH.maximum_interval,aH.reportable_change=nil,nil,nil
v.zcl_clusters[#v.zcl_clusters+1]=aH
v.zcl_clusters[#v.zcl_clusters+1]=i.cluster_attribute(64704,258,{name=aY,mfg_code=4447,read_only=true,read_on_configure=true,emit=H,from_device=d,
handler=function(a,b)a:set_field(am,b,{persist=true})end
})v.zcl_clusters[#v.zcl_clusters+1]=i.cluster_attribute(1,32,{name="lumi_battery_voltage",read_only=true,read_on_configure=true,
emit=function(_,b)
local au=d(b)if au==255 then return end
return{e.battery.battery(k(au*100)),e.voltageMeasurement.voltage{value=au/10,unit="V"}}
end
})end
return v
end
local bm,bp,bo,s=y("safety-aqara-motion-m11",z.aqM11DeviceTemp"C",nil,nil,nil,nil,z.aqM11Restarts()),y("safety-aqara-motion-t1",z.aqT1DeviceTemp"C",z.aqT1Interval"s","aq_t_one_interval",60,nil,z.aqT1Restarts()),y("safety-aqara-motion-e1",z.aqE1DeviceTemp"C",z.aqE1Interval"s","aq_e_one_interval",60,nil,z.aqE1Restarts()),y("safety-aqara-motion-p1",z.aqP1DeviceTemp"C",z.aqP1Interval"s","aq_p_one_interval",30,true)s.zcl_clusters[#s.zcl_clusters+1]=i.cluster_attribute(64704,268,{name="aq_p_one_sensitivity",data_type=E.Uint8,write_type=E.Uint8,mfg_code=4447,read_on_configure=true,emit=z.aqP1Sensitivity(),
from_device=function(b)return({[1]="low",[2]="medium",[3]="high"})[d(b)]end,
to_device=function(b)return({low=1,medium=2,high=3})[b]end
})s.zcl_clusters[#s.zcl_clusters+1]=i.cluster_attribute(64704,338,{name="aq_p_one_indicator",data_type=E.Uint8,write_type=E.Uint8,mfg_code=4447,read_on_configure=true,emit=z.aqP1Indicator(),
from_device=function(b)return d(b)==1 and"on"or"off"end,
to_device=function(b)return({on=1,off=0})[b]end
})
local function S()
return i.switch("contact",{emit=z.contact(),read_only=true})
end
local aK,f={profile="safety-contact-battery-voltage",zcl_clusters={S(),i.cluster_attribute(n,t,{name=o,emit=p,read_only=true})}},{profile="safety-contact-tamper-battery-voltage",zcl_clusters={S(),i.tamper(),i.cluster_attribute(n,t,{name=o,emit=p,read_only=true}),i.battery(),i.battery_voltage()}}do
local aB,az,Z,Y,aU,ao,bi,aW,aN=require"st.zigbee.cluster_base",{persist=true},{persist=false},"aqara_p1:",z.aqP1IntervalV2"s",z.aqContactP1Distance(),z.aqP1NoOccupancySince"s",{[1]="10mm",[2]="20mm",[3]="30mm"},{["10mm"]=1,["20mm"]=2,["30mm"]=3}
local function ap(b)
return type(b)==l and b==b and b>-math.huge and b<math.huge
end
local function aG(b)
return ap(b)and b%1==0 and b>=2 and b<=255
end
local function j(b)
local r=ax(d(b))return type(r)==u and r or{}
end
local function ai(a,b,P)
local aR=P and P.typed_value
if type(aR)==u and(aR.ID==57 or aR.ID==58)then
b=string.unpack(aR.ID==57 and"<f"or"<d",aR:_serialize())end
if type(b)==u then b=b.value end
if type(b)=="boolean"then b=b and 1 or 0 end
if not ap(b)then return end
a:set_field(am,b,az)return aU(a,b)
end
local function af(a,m,w)
local av=aB.read_manufacturer_specific_attribute(a,64704,m,4447):to_endpoint(1)if w then av.body.zcl_header.frame_ctrl:set_disable_default_response()end
return a:send(av)~=false
end
local function bf(a,aI,b)
local m=aI.attribute_id
if m==258 then
if not aG(b)then return false end
elseif aI.to_device then
b=aI.to_device(b)if b==nil then return false end
else
if type(b)~="string"then return false end
b=aN[b:lower()]if b==nil then return false end
end
local av,w=aB.write_manufacturer_specific_attribute(a,64704,m,4447,E.Uint8,b):to_endpoint(1),aI.name~="aq_contact_p_one_distance"if w then av.body.zcl_header.frame_ctrl:set_disable_default_response()end
if not pcall(a.send,a,av)then return false end
pcall(af,a,m,w)return true
end
s.zcl_clusters[4]=i.cluster_attribute(64704,258,{name="aq_p_one_interval",endpoint=1,mfg_code=4447,write_type=E.Uint8,sender=bf,suppress_optimistic_state=true,read_on_configure=false,emit=ai})for _,ab in ipairs{6,7}do
s.zcl_clusters[ab].read_on_configure=false
s.zcl_clusters[ab].sender=bf
s.zcl_clusters[ab].suppress_optimistic_state=true
end
s.configure=function(_,a)
for _,m in ipairs{258,268,338}do af(a,m,true)end
end
s.parent_refresh=function(a)
i.read_attribute(a,1,32,1)for _,m in ipairs{258,268,338}do af(a,m,true)end
end
local aJ=C(z.aqP1DeviceTemp"C",nil,false)
s.zcl_clusters[2].emit=function(a,au)
local r=j(au)local c,x=aJ(a,r)or{},ai(a,h(r,105))if x then c[#c+1]=x end
local K=({[1]="low",[2]="medium",[3]="high"})[d(h(r,106))]if K then c[#c+1]=z.aqP1Sensitivity()(a,K)end
local indicator=d(h(r,107))if indicator~=nil then c[#c+1]=z.aqP1Indicator()(a,indicator==1 and"on"or"off")end
return #c>0 and c or nil
end
local function aM(a)
local be=a.preferences.aqP1NoOccupancySeconds
if be==nil or type(be)=="string"and be:match"^%s*$"then
a:set_field(Y.."since_thresholds",{},az)return{}end
if type(be)~="string"then return a:get_field(Y.."since_thresholds")or{}end
local aS={}for bG in(be..","):gmatch"(.-),"do
local b=tonumber(bG)if not ap(b)or b<0 then return a:get_field(Y.."since_thresholds")or{}end
aS[#aS+1]=b
end
a:set_field(Y.."since_thresholds",aS,az)return aS
end
local function aP(by)
local ad=by*1000
if ad<1 or ad>2147483647 then return 0.001 end
return math.floor(ad)/1000
end
s.zcl_clusters[1].emit=function(a,au)
local ae=a:get_field(O)if ae then
a.thread:cancel_timer(ae)a:set_field(O,nil,Z)end
local aF=a:get_field(Y.."since_timers")or{}for _,bF in ipairs(aF)do a.thread:cancel_timer(bF)end
aF={}a:set_field(Y.."since_timers",aF,Z)for _,b in ipairs(aM(a))do
aF[#aF+1]=a.thread:call_with_delay(aP(b),function()
local bv=bi(a,b)bv.state_change=true
a:emit_event(bv)
end,"Aqara P1 no occupancy since")
end
local x=a:get_field(am)if x==nil then x=30 end
local D=tonumber(a.preferences.occupancyTimeout)local V=D~=nil and D>=x and D or x+2
if V~=0 then
a:set_field(O,a.thread:call_with_delay(aP(V),function()
a:set_field(O,nil,Z)a:emit_event(e.motionSensor.motion.inactive())
end,"Aqara P1 motion reset"),Z)
end
local bq=d(au)local bA=bq>130536 and 0 or bq-65536
return{e.motionSensor.motion.active(),e.illuminanceMeasurement.illuminance(math.max(0,bA))}
end
local function aC(a,ay)
if not ap(ay)then return end
local as,maximum=a.preferences.aqContactP1BatteryMinMv,a.preferences.aqContactP1BatteryMaxMv
if not ap(as)or not ap(maximum)or as>=maximum then as,maximum=2850,3000 end
local J=math.floor(math.max(0,math.min(100,(ay-as)*100/(maximum-as)))+0.5)return{e.battery.battery(J),e.voltageMeasurement.voltage{value=ay/1000,unit="V"}}
end
local function N(a,b)
local r=j(b)local c,ba=aC(a,d(h(r,1)))or{},aW[d(h(r,159))]if ba then c[#c+1]=ao(a,ba)end
local bt=d(h(r,320))if bt==0 then c[#c+1]=e.tamperAlert.tamper.clear()elseif bt==1 then c[#c+1]=e.tamperAlert.tamper.detected()end
return #c>0 and c or nil
end
f.profile="safety-aqara-contact-p1"f.button_actions={"pushed"}f.reporting_capability_exclusions={["*"]="Z2M MCCGQ13LM uses native reports and check-in; configurable reporting support is unconfirmed."}f.zcl_clusters[#f.zcl_clusters+1]=i.contact()f.zcl_clusters[5].scale=nil
f.zcl_clusters[5].from_device=function(_,_,P)return P.raw_value end
f.zcl_clusters[5].emit=function(a,b)
b=d(b)if b==255 then return end
return aC(a,b*100)
end
f.zcl_clusters[#f.zcl_clusters+1]=i.cluster_attribute(64704,247,{name="aq_contact_p_one_heartbeat",endpoint=1,read_only=true,read_on_configure=false,emit=N})for _,m in ipairs{1,159,65281,320}do
f.zcl_clusters[#f.zcl_clusters+1]=i.cluster_attribute(64704,m,{name=string.format("aq_contact_p_one_native_%04x",m),endpoint=1,read_only=true,read_on_configure=false,read_on_refresh=false,
emit=function(a,b)
if m==65281 then return N(a,b)end
return N(a,{[m]=d(b)})
end
})end
f.zcl_clusters[#f.zcl_clusters+1]=i.cluster_attribute(64704,268,{name="aq_contact_p_one_distance",endpoint=1,mfg_code=4447,write_type=E.Uint8,sender=bf,suppress_optimistic_state=true,read_on_configure=false,
from_device=function(b)return aW[d(b)]end,emit=ao
})
f.zigbee_message_handler=function(a,rx)
local aq,bj=rx.body and rx.body.zcl_header,rx.address_header
if not aq or bj.src_endpoint.value~=1 or bj.cluster.value~=0 or
aq.cmd.value~=10 or aq.frame_ctrl:is_cluster_specific_set()or
not aq.frame_ctrl:is_direction_set()then return end
local aL=aq.seqno and aq.seqno.value
if aL~=nil then
local bC,I=math.floor(require"cosock.socket".gettime()*1000),a:get_field(Y.."action_transactions")or{}for _,bu in ipairs(I)do
if bu.sequence==aL and bu.expires>bC then return end
end
for ab=#I,1,-1 do if I[ab].expires<=bC then table.remove(I,ab)end end
if #I>4 then
local bc=1
for ab=2,#I do if I[ab].expires<I[bc].expires then bc=ab end end
table.remove(I,bc)end
I[#I+1]={sequence=aL,expires=bC+10000}a:set_field(Y.."action_transactions",I,Z)end
for _,bs in ipairs(rx.body.zcl_body.attr_records or{})do
if bs.attr_id.value==5 and bs.data.value=="lumi.magnet.ac01"then
a:emit_event(e.button.button.pushed{state_change=true})break
end
end
end
end
local aA,aE,L,G={profile="safety-contact-battery-low-battery-voltage",zcl_clusters={i.contact(),i.battery_low(),i.battery(),i.battery_voltage()}},{profile="safety-contact-battery-voltage",zcl_clusters={i.contact(),i.battery(),i.battery_voltage()}},{profile="safety-water-leak-battery-low-battery-voltage",zcl_clusters={i.water(),i.battery_low(),i.cluster_attribute(n,t,{name=o,emit=p,read_only=true}),i.battery(),i.battery_voltage()}},{profile="safety-water-leak-tamper-battery-low-battery-voltage",zcl_clusters={i.water(),i.tamper(),i.battery_low(),i.cluster_attribute(n,t,{name=o,emit=p,read_only=true}),i.battery(),i.battery_voltage()}}q(ah,{fp(g,"lumi.sens"),fp(g,"lumi.sensor_ht")})q(al,{fp(g,"lumi.weather")})q(bg,{fp(g,"lumi.sensor_ht.agl02")})q(bh,{fp(g,"lumi.sen_ill.agl01"),fp(g,"lumi.sen_ill.mgl01")})q(bB,{fp(g,"lumi.sensor_motion")})q(s,{fp(g,"lumi.motion.ac02")})q(bo,{fp(g,"lumi.motion.acn001")})q(bp,{fp(g,"lumi.motion.agl02")})q(bm,{fp(g,"lumi.sensor_motion.aq2")})q(f,{fp(g,"lumi.magnet.ac01")})q(aA,{fp(g,"lumi.magnet.acn001")})q(aE,{fp(g,"lumi.magnet.agl02")})q(aK,{fp(g,"lumi.sensor_magnet"),fp(g,"lumi.sensor_magnet.aq2")})q(L,{fp(g,"lumi.flood.acn001"),fp(g,"lumi.sensor_wleak.aq1")})q(G,{fp(g,"lumi.flood.agl02")})i.attach_reporting_capabilities(X,{{1,"sensors-temp-humidity-battery-voltage",{zr00010021auto=false,zr04020000auto=false,zr04050000auto=false}},{2,"sensors-temp-humidity-pressure-battery-voltage",{zr00010020auto=false,zr00010021auto=false,zr04020000auto=false,zr04030000auto=false,zr04050000auto=false}},{3,"rpt-lno"},{4,"rpt-lvz"},{10,"safety-aqara-contact-p1",{zr00010020auto=false,zr00010021auto=false,zr00060000auto=false,zr05000002auto=false}},{11,"rpt-tku"},{12,"rpt-tvc"},{13,"rpt-lhf"},{14,"rpt-lbp"},{15,"rpt-ljh"}})return{id="zcl.sensors.aqara_lumi",registrations=X}
