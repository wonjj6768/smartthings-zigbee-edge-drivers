local E,H,o,d,S,K,U=require"protocol.zcl",require"st.capabilities",require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"contracts.helpers.family",require"contracts.helpers.zcl",require"capabilities.events.all"local J,W=S.definition_registry()local F,z,N,k,j,u,t,c,h,f,g,p,G=1,768,8,153,370,"awox_eglo_cct_min","awox_eglo_cct_max","awox_eglo_pending_dim_to_warm","awox_eglo_dim_to_warm_sequence",15,2,10,"concertmirror08464.awoxEglo"





local function v(O)
return math.floor(1000000/O+0.5)
end
local function R(a)
local n,m=a:get_field(u)or k,a:get_field(t)or j

if n>m then return k,j end
return n,m
end
local function x(a,b)
local n,m=R(a)return math.max(n,math.min(m,b))
end
local function A(a)
local n,m=R(a)a:emit_component_event({id="main"},H.colorTemperature.colorTemperatureRange{value={minimum=v(m),maximum=v(n)},unit="K"})
end
local function r(Q,X)
return E.cluster_attribute(z,Q,{endpoint=F,data_type=d.Uint16,read_only=true,read_on_refresh=false,
handler=function(a,b)
if b>0 and b<65535 and a:get_field(X)~=b then
a:set_field(X,b,{persist=true})A(a)end
end
})
end
local function s(a,_,b,e)
if type(b)~="number"or b<=0 then return false end
local O=x(a,math.floor(1000000/b+0.5))return E.send_raw_cluster_command(a,z,10,string.pack("<I2I2BB",O,e.transition_time or 0,0,0),F)
end
local P,V,w={[0]="off",[1]="on",[2]="toggle",[255]="previous"},{off=0,on=1,toggle=2,previous=255},{off=0,on=g}
local function D(a,_,b)
local Z=w[b]if Z==nil then return false end
local y,i=(a:get_field(h)or 0)%255+1,o.read_attribute(a,d.ClusterId(N),d.AttributeId(f))
i.body.zcl_header.seqno=d.Uint8(y)a:set_field(h,y)a:set_field(c,{flag=Z,sequence=y,expires=os.time()+p})a:send(i:to_endpoint(F))return true
end
local function l(e)
local T=e and e.zb_rx
local L=T and T.body and T.body.zcl_body and T.body.zcl_body.attr_records
if type(L)=="table"then
for _,C in ipairs(L)do
if C.attr_id and C.attr_id.value==f then
return C.data_type and C.data_type.value==d.Bitmap8.ID
end
end
end
local Y=e and e.typed_value
return type(Y)=="table"and Y.ID==d.Bitmap8.ID
end
local function B(b,a,e)
if not l(e)then return nil end
if type(b)=="table"then b=b.value end
local q,T=a:get_field(c),e.zb_rx
local I=T and T.body and T.body.zcl_header
if q and os.time()>=q.expires then
a:set_field(c,nil)elseif q and I and I.cmd.value==1 and I.seqno.value==q.sequence then
a:set_field(c,nil)local M=(b&~g)|q.flag
if M~=b then
local i=o.write_attribute(a,d.ClusterId(N),d.AttributeId(f),d.Bitmap8(M))a:send(i:to_endpoint(F))end
end
return(b&g)~=0 and"on"or"off"
end
W({profile="lights-awox-eglo-zmb-tw",component_to_endpoint_map={main=F},auto_on_before_light_command=false,color_temperature_range={minimum=v(j),maximum=v(k)},runtime_start=A,
configure=function(_,a)
E.read_attribute(a,z,16394,F)local i=o.read_attribute(a,d.ClusterId(z),d.AttributeId(16395))i.body.zcl_body.attr_ids[2]=d.AttributeId(16396)a:send(i:to_endpoint(F))
end,
protocol_writers={awox_eglo_identify=K.identify},capability_commands={{capability_id=G.."Identify",command_name="identify",mapping_name="awox_eglo_identify",value=3},{capability_id=G.."Identify",command_name="setIdentifyTime",mapping_name="awox_eglo_identify",argument_name="identifyTime"},{capability_id=G.."StartupCct",command_name="usePreviousColorTemperature",mapping_name="awox_eglo_startup_cct",value="previous"}},zcl_clusters={E.switch{endpoint=F,configure_reporting=false},E.level{endpoint=F,configure_reporting=false},E.color_temperature{endpoint=F,configure_reporting=false,sender=s,
from_device=function(b)
if b>0 and b<65535 then return v(b)end
end
},r(16395,u),r(16396,t),E.cluster_attribute(6,16387,{name="awox_eglo_power_on_behavior",endpoint=F,data_type=d.Enum8,
from_device=function(b)return P[b]end,
to_device=function(b)return V[b]end,
emit=U.awoxEgloPowerOnBehavior(),suppress_optimistic_state=true}),E.cluster_attribute(z,16400,{name="awox_eglo_startup_cct",endpoint=F,data_type=d.Uint16,numeric_range={minimum=k,maximum=j,step=1,unit="mired"},
to_device=function(b,a)
if b=="previous"then return 65535 end
return x(a,b)
end,
from_device=function(b)
if b==65535 or(b>=k and b<=j)then return b end
end,
emit=U.awoxEgloStartupCct(),suppress_optimistic_state=true}),E.cluster_attribute(N,f,{name="awox_eglo_dim_to_warm",endpoint=F,data_type=d.Bitmap8,from_device=B,sender=D,emit=U.awoxEgloDimToWarm(),suppress_optimistic_state=true})}},{S.create_fingerprint("AwoX","EGLO-ZMB-TW")})return{id="zcl.lights.awox_eglo_zmb_tw",registrations=J}
