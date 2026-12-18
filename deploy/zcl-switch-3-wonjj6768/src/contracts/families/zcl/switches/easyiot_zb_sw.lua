local i,X,b,G,F,I=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base"local M,s=i.definition_registry()local U,w,Y,Z,N,T,t,R=6,16387,32784,32785,{off=0,on=1,toggle=2,previous=255},{[0]="off",[1]="on",[2]="toggle",[255]="previous"},{ON=true,OFF=false},{"main","switch2","switch3","switch4"}

local function n(a,j)
return j~=nil and a:supports_server_cluster(U,j)
end
local function ab(u,a,l,c)
local rx=l and l.zb_rx
local g,Q=rx and rx.address_header,rx and rx.body
local m=Q and Q.zcl_header
local ac,ah=m and m.frame_ctrl and m.frame_ctrl.value,m and m.cmd and m.cmd.value

if not g or(ah~=1 and ah~=10)or(ac~=8 and ac~=24)or m.mfg_code~=nil or l.mfg_code~=nil
or not g.src_addr or g.src_addr.value~=a:get_short_address()or not g.profile or g.profile.value~=260
or not g.cluster or g.cluster.value~=U
or not g.src_endpoint or g.src_endpoint.value~=c.endpoint
or not n(a,c.endpoint)then return end
local S=false
for _,r in ipairs(Q.zcl_body and Q.zcl_body.attr_records or{})do
if r.attr_id and r.attr_id.value==c.attribute_id then
local K=r.status and r.status.value
if S or(ah==1 and K~=0)or(K~=nil and K~=0)or not r.data_type or r.data_type.value~=c.data_type.ID
or not r.data or r.data.value~=u then return end
S=true
end
end
if not S then return end
if c.attribute_id==w then return T[u]end
if u~=0 and u~=1 and u~=true and u~=false then return end
local e=u==true or u==1
if c.attribute_id==0 then return e end
return e and"ON"or"OFF"
end
local function ag(a,c,e,l)
local j=c.endpoint
if not n(a,j)or l.component_id~=c.component or l.endpoint~=j then return false end
local u=c.to_device(e)if u==nil then return false end
local tx=I.write_attribute(a,F.ClusterId(U),F.AttributeId(c.attribute_id),c.data_type(u))if a:send(tx:to_endpoint(j))==false then return false end
X.read_attribute(a,U,c.attribute_id,j)return true
end
local function B(a,j,h,al)
if not n(a,j)then return false end
if X.send_raw_cluster_command(a,U,h,al,j)==false then return false end
X.read_attribute(a,U,0,j)return true
end
local function ad(d)
if type(d)~="number"or d~=d or d<0 or d>6553.4 then return end
return math.floor(d*10+0.5)
end
local function ae(j,f,v)
return function(a,e,h)
local P=h and h.args
if type(P)~="table"or(h.component or"main")~=f then return false end
for k in pairs(P)do
if k~="offWaitTime"and(v or k~="onTime")then return false end
end
local d,L=v and 0 or P.onTime,P.offWaitTime

if v then
if L==nil or e~=L then return false end
else
if d==nil or e~=d then return false end
if L==nil then L=0 end
end
local J,A=ad(d),ad(L)if not J or not A then return false end
return B(a,j,66,string.pack("<BI2I2",0,J,A))
end
end
local function E(af,H)
local z,y,D,p,C={},{},{},{},{}
local function h(V,ap,c,aa,ak)
y[#y+1]={capability_id=V,command_name=ap,mapping_name=c,argument_name=aa}D[c]=ak
end
for j,O in ipairs(H)do
local f,ai=R[j],O[1]p[f],C[j]=j,f
local function o(V,suffix,am,W)
local x={name=ai..suffix,endpoint=j,component=f,emit=am,data_type=V==w and F.Enum8 or F.Boolean,read_on_configure=false,read_on_refresh=false,suppress_optimistic_state=true,from_device=ab}if W then
x.sender=ag
x.to_device=function(e)return W[e]end
else
x.read_only=true
end
z[#z+1]=X.cluster_attribute(U,V,x)
end
o(0,"_observed",b.switch())o(w,"_startup",O[3],N)o(Y,"_child_lock",O[4],t)o(Z,"_switch_mode",O[5],t)h(O[2],"turnOnFor",ai.."_timed_on","onTime",ae(j,f,false))h(O[2],"waitAfterOff",ai.."_off_wait","offWaitTime",ae(j,f,true))end
D.switch=function(a,e,q)
if type(e)~="boolean"or type(q)~="table"then return false end
local j=p[q.component or"main"]if j then B(a,j,e and 1 or 0,"")end
return true
end
h("statelessPowerToggleButton","setButton","zbsw_toggle","button",function(a,e,q)
return e=="powerToggle"and type(q)=="table"and B(a,p[q.component or"main"],2,"")
end)
local function aj(a,aq)
for _,V in ipairs(aq)do
for j=1,#H do
if n(a,j)then X.read_attribute(a,U,V,j)end
end
end
return true
end
return{profile=af,component_to_endpoint_map=p,endpoint_to_component_map=C,zcl_clusters=z,protocol_writers=D,capability_commands=y,zcl_configure=false,
configure=function(_,a)return aj(a,{Y,Z})end,
parent_refresh=function(a)return aj(a,{0,w,Y,Z})end,
runtime_start=function(a)
for j,V in ipairs(C)do
if n(a,j)then
a:emit_component_event({id=V},G.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end
return true
end
}
end
local as=E("switches-easyiot-zbsw-1",{{"zbsw1_l1","concertmirror08464.zbsw1L1TimedOn",b.zbsw1L1Startup(),b.zbsw1L1ChildLock(),b.zbsw1L1SwitchMode()}})s(as,{i.create_fingerprint("easyiot","ZB-SW01"),i.create_fingerprint("Lerlink","ZB-SW01")})local at=E("switches-easyiot-zbsw-2",{{"zbsw2_l1","concertmirror08464.zbsw2L1TimedOn",b.zbsw2L1Startup(),b.zbsw2L1ChildLock(),b.zbsw2L1SwitchMode()},{"zbsw2_l2","concertmirror08464.zbsw2L2TimedOn",b.zbsw2L2Startup(),b.zbsw2L2ChildLock(),b.zbsw2L2SwitchMode()}})s(at,{i.create_fingerprint("easyiot","ZB-SW02"),i.create_fingerprint("Lerlink","ZB-SW02")})local au=E("switches-easyiot-zbsw-3",{{"zbsw3_l1","concertmirror08464.zbsw3L1TimedOn",b.zbsw3L1Startup(),b.zbsw3L1ChildLock(),b.zbsw3L1SwitchMode()},{"zbsw3_l2","concertmirror08464.zbsw3L2TimedOn",b.zbsw3L2Startup(),b.zbsw3L2ChildLock(),b.zbsw3L2SwitchMode()},{"zbsw3_l3","concertmirror08464.zbsw3L3TimedOn",b.zbsw3L3Startup(),b.zbsw3L3ChildLock(),b.zbsw3L3SwitchMode()}})s(au,{i.create_fingerprint("easyiot","ZB-SW03"),i.create_fingerprint("Lerlink","ZB-SW03")})local av=E("switches-easyiot-zbsw-4",{{"zbsw4_l1","concertmirror08464.zbsw4L1TimedOn",b.zbsw4L1Startup(),b.zbsw4L1ChildLock(),b.zbsw4L1SwitchMode()},{"zbsw4_l2","concertmirror08464.zbsw4L2TimedOn",b.zbsw4L2Startup(),b.zbsw4L2ChildLock(),b.zbsw4L2SwitchMode()},{"zbsw4_l3","concertmirror08464.zbsw4L3TimedOn",b.zbsw4L3Startup(),b.zbsw4L3ChildLock(),b.zbsw4L3SwitchMode()},{"zbsw4_l4","concertmirror08464.zbsw4L4TimedOn",b.zbsw4L4Startup(),b.zbsw4L4ChildLock(),b.zbsw4L4SwitchMode()}})s(av,{i.create_fingerprint("easyiot","ZB-SW04"),i.create_fingerprint("Lerlink","ZB-SW04")})return{id="zcl.switches.easyiot_zb_sw",registrations=M}
