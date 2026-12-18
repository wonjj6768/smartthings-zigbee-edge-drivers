local G,M,F,D,x,E=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base"local u,J=G.definition_registry()local S,j=6,{"main","switch2","switch3"}

local function q(b,ep)
return ep~=nil and b:supports_server_cluster(S,ep)
end
local function p(b,a)
if b:get_model()~="TS0003"then return false end
local R,ep=b:get_manufacturer(),a.endpoint
if R~="_TZ3000_3hjasqun"and R~="_TZ3000_qkixdnon"then return false end
if not j[ep]or j[ep]~=a.component then return false end
if a.cluster_id==S and a.attribute_id==20480 then return ep==1 end
if R=="_TZ3000_qkixdnon"then
return ep==1 and a.cluster_id==S and a.attribute_id==32770
end
return a.cluster_id==57345 and a.attribute_id==53264
end
local function H(v,b,i,a)
if a.attribute_id~=0 and not p(b,a)then return end
local rx=i and i.zb_rx
local d,P=rx and rx.address_header,rx and rx.body
local l=P and P.zcl_header
local V,ac=l and l.frame_ctrl and l.frame_ctrl.value,l and l.cmd and l.cmd.value

if not d or(ac~=1 and ac~=10)or(V~=8 and V~=24)or l.mfg_code~=nil or i.mfg_code~=nil
or not d.src_addr or d.src_addr.value~=b:get_short_address()or not d.profile or d.profile.value~=260
or not d.cluster or d.cluster.value~=a.cluster_id
or not d.src_endpoint or d.src_endpoint.value~=a.endpoint
or not q(b,a.endpoint)then return end
local Q=false
for _,r in ipairs(P.zcl_body and P.zcl_body.attr_records or{})do
if r.attr_id and r.attr_id.value==a.attribute_id then
local K=r.status and r.status.value
if Q or(ac==1 and K~=0)or(K~=nil and K~=0)or not r.data_type or r.data_type.value~=(a.attribute_id==0 and 16 or 48)or not r.data or r.data.value~=v then return end
Q=true
end
end
if not Q then return end
if a.attribute_id==0 then
if v==0 or v==false then return false end
if v==1 or v==true then return true end
return
end
if a.attribute_id==20480 then return({[0]="OFF",[1]="ON"})[v]end
return({[0]="off",[1]="on",[2]="previous"})[v]
end
local function ab(b,a,h,i)
if not i or not p(b,a)then return false end
local ep=a.endpoint
if i.component_id~=a.component or i.endpoint~=ep or not q(b,ep)then return false end
local v=a.to_device(h)if v==nil then return false end
local al=E.write_attribute(b,x.ClusterId(a.cluster_id),x.AttributeId(a.attribute_id),x.Enum8(v))if b:send(al:to_endpoint(ep))==false then return false end
M.read_attribute(b,a.cluster_id,a.attribute_id,ep)return true
end
local function z(b,ep,e,ai)
if not q(b,ep)then return false end
if M.send_raw_cluster_command(b,S,e,ai,ep)==false then return false end
M.read_attribute(b,S,0,ep)return true
end
local function X(c)
if type(c)~="number"or c~=c or c<0 or c>6553.4 then return end
return math.floor(c*10+0.5)
end
local function Y(ep,g,t)
return function(b,h,e)
local O=e and e.args
if type(O)~="table"or(e.component or"main")~=g then return false end
for k in pairs(O)do
if k~="offWaitTime"and(t or k~="onTime")then return false end
end
local c,L=t and 0 or O.onTime,O.offWaitTime

if t then
if L==nil or h~=L then return false end
else
if c==nil or h~=c then return false end
if L==nil then L=0 end
end
local I,y=X(c),X(L)if not I or not y then return false end
return z(b,ep,66,string.pack("<BI2I2",0,I,y))
end
end
local function W(aa,ad)
local m,w,B,n,A=M.multi_switch(3,{name="ts0003_observed_switch",read_only=true,index_offset=1,suppress_optimistic_state=true,from_device=H}),{},{},{},{}
local function s(ep,Z,id,U,aj,af)
m[#m+1]=M.cluster_attribute(Z,id,{name=U,endpoint=ep,component=j[ep],emit=aj,data_type=x.Enum8,write_type=x.Enum8,read_on_configure=true,suppress_optimistic_state=true,from_device=H,sender=ab,
to_device=function(h)return af[h]end
})
end
m[#m+1]=M.tuya_magic_packet{endpoint=1}local C={off=0,on=1,previous=2}if ad then
s(1,S,32770,"ts0003_bseed_restore",F.ts0003BseedRestore(),C)else
s(1,57345,53264,"ts0003_gang_l1_restore",F.ts0003GangL1Restore(),C)s(2,57345,53264,"ts0003_gang_l2_restore",F.ts0003GangL2Restore(),C)s(3,57345,53264,"ts0003_gang_l3_restore",F.ts0003GangL3Restore(),C)end
s(1,S,20480,"ts0003_gang_backlight",F.ts0003GangBacklight(),{OFF=0,ON=1})
local function e(id,U,a,T,ag)
w[#w+1]={capability_id=id,command_name=U,mapping_name=a,argument_name=T}B[a]=ag
end
local am={"concertmirror08464.ts0003GangL1TimedOn","concertmirror08464.ts0003GangL2TimedOn","concertmirror08464.ts0003GangL3TimedOn"}for ep,g in ipairs(j)do
n[g],A[ep]=ep,g
local an="ts0003_gang_l"..ep
e(am[ep],"turnOnFor",an.."_timed_on","onTime",Y(ep,g,false))e(am[ep],"waitAfterOff",an.."_off_wait","offWaitTime",Y(ep,g,true))end
B.switch=function(b,h,o)
if type(h)~="boolean"or type(o)~="table"then return false end
local ep=n[o.component or"main"]if ep then z(b,ep,h and 1 or 0,"")end
return true
end
e("statelessPowerToggleButton","setButton","ts0003_gang_toggle","button",function(b,h,o)
return h=="powerToggle"and type(o)=="table"and z(b,n[o.component or"main"],2,"")
end)
return{profile=aa,component_to_endpoint_map=n,endpoint_to_component_map=A,zcl_clusters=m,protocol_writers=B,capability_commands=w,
runtime_start=function(b)
for ep,id in ipairs(A)do
if q(b,ep)then
b:emit_component_event({id=id},D.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end
return true
end
}
end
local N,ah=W("switches-ts0003-three-gang",false),W("switches-ts0003-bseed",true)J(N,{G.create_fingerprint("_TZ3000_3hjasqun","TS0003")})J(ah,{G.create_fingerprint("_TZ3000_qkixdnon","TS0003")})M.attach_reporting_capabilities(u,{{1,"rpt-tfex",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree"}},{2,"rpt-tiv",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree"}}})return{id="zcl.switches.ts0003_three_gang",registrations=u}
