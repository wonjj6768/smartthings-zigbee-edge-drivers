local az,aI,o,aG,aa,m,F,E,p,K,d,t=require"contracts.helpers.family",require"contracts.helpers.ef00",require"protocol.tuya",require"protocol.zcl",require"st.capabilities",60672,56,4096,"_zm7lt3_transfers","_zm7lt3_alarm_settings","concertmirror08464.zm7lt3",{command_id=0,transaction=256}



local function q(a,j,id,A,i,an)
if a:supports_capability_by_id(id,j)then
local aw=aa.get_capability_definition(id,1)if aw and aw[A]then
a:emit_component_event({id=j},aw[A]{value=i,unit=an})end
end
end
local function h(dp,id,A,an,ar)
return o.dp_numeric(dp,{read_only=true,
from_device=function(_,_,l)
if l.datatype==o.DP_TYPE_VALUE and l.length==4 then
return l.signed_value/ar
end
end,
handler=function(a,i)
q(a,"main",id,A,i,an)
end
})
end
local function z(dp,index)
local j,s="phase"..index,d .."Phase"..index

return o.dp_raw(dp,{read_only=true,
from_device=function(_,_,l)
local bytes=l.value_bytes
if l.datatype==o.DP_TYPE_RAW and #bytes==18 and bytes:sub(1,2)=="\2\15"then
return bytes
end
end,
handler=function(a,bytes)
local au,V,af,L,ak,ay,ae=string.unpack(">I2I3I3I3I3BB",bytes,3)if ae&1~=0 then V=-V end
if ae&2~=0 then af=-af end
if ae&4~=0 then L=-L end
q(a,j,"voltageMeasurement","voltage",au/10,"V")q(a,j,"currentMeasurement","current",V/1000,"A")q(a,j,"powerMeter","power",af,"W")q(a,j,s.."ReactivePower","reactivePower",L,"var")q(a,j,s.."ApparentPower","apparentPower",ak,"VA")q(a,j,s.."PowerFactor","powerFactor",ay/100)
end
})
end
local function Y(_,_,l)
if(l.datatype~=o.DP_TYPE_BITMAP and l.datatype~=o.DP_TYPE_VALUE)or
l.length<1 or l.length>4 then return end
local Z=l.int_value
if l.length==4 and l.signed_value<0 then return tostring(l.signed_value)end
if Z==0 then return"normal"end
local u={}if Z&1~=0 then u[#u+1]="over_current_alarm"end
if Z&4~=0 then u[#u+1]="over_voltage_alarm"end
if Z&8~=0 then u[#u+1]="under_voltage_alarm"end
local ad=Z&~13
if ad~=0 then u[#u+1]=string.format("unknown_fault_bits_0x%x",ad)end
return table.concat(u,", ")
end
local R={{id=1,capability="OverCurrentThreshold",attribute="overCurrentThreshold",min=1,max=63,unit="A"},{id=3,capability="OverVoltageThreshold",attribute="overVoltageThreshold",min=230,max=300,unit="V"},{id=4,capability="UnderVoltageThreshold",attribute="underVoltageThreshold",min=90,max=190,unit="V"}}
local function S(_,_,l)
local bytes=l.value_bytes
if l.datatype==o.DP_TYPE_RAW and #bytes>0 and #bytes%4==0 then
return bytes
end
end
local function J(a,bytes)
local aj={}for Q=1,#bytes,4 do
local id,_,i=string.unpack(">BBI2",bytes,Q)aj[id]=i
end
for _,spec in ipairs(R)do
local i=aj[spec.id]if i~=nil then
q(a,"main",d ..spec.capability,spec.attribute,i,spec.unit)end
end
end
local O={h(1,d .."ForwardEnergy","forwardEnergy","kWh",100),h(2,d .."ReverseEnergy","reverseEnergy","kWh",100),z(6,1),z(7,2),z(8,3),h(9,"powerMeter","power","W",1),o.dp_bitmap(10,{read_only=true,from_device=Y,
handler=function(a,i)
q(a,"main",d .."AlarmStatus","alarmStatus",i)
end
}),o.dp_raw(17,{read_only=true,field=K,from_device=S,handler=J}),h(47,d .."ReactivePower","reactivePower","var",1),h(48,d .."ApparentPower","apparentPower","VA",1),h(49,d .."AcFrequency","acFrequency","Hz",100),h(51,d .."CombinedEnergy","combinedEnergy","kWh",100),h(53,d .."PowerFactor","powerFactor",nil,100)}local f,v={},{}
local function M(spec)
return function(a,i)
local raw=a:get_field(K)if raw==nil or type(i)~="number"or i%1~=0 or i<spec.min or i>spec.max then return end
local I
for Q=1,#raw,4 do
if raw:byte(Q)==spec.id then
if I then return end
I=Q
end
end
if I then
return{dp=17,datatype=o.DP_TYPE_RAW,value=raw:sub(1,I+1)..string.pack(">I2",i)..raw:sub(I+4),command_id=t.command_id,transaction=t.transaction}end
end
end
for _,spec in ipairs(R)do
f[#f+1]={capability_id=d ..spec.capability,command_name="set"..spec.capability,argument_name=spec.attribute,mapping_name=spec.attribute}v[spec.attribute]=M(spec)end
local function D(suffix,aB,at,i)
f[#f+1]={capability_id=d ..suffix,command_name="press",mapping_name=aB,value=i}v[aB]=at
end
D("ClearEnergy","clearEnergy",o.dp_binary(20,{name="clearEnergy",write_only=true,send_policy=t}),true)D("RefreshMeasurements","refreshMeasurements",o.dp_enum(44,{name="refreshMeasurements",write_only=true,send_policy=t}),1)
local function r(a,c,B,y)
aG.send_raw_cluster_command(a,m,B,y,c,nil,nil,true)
end
local function y(k,ab)
local aA=k.body.zcl_header
local U=aA.frame_ctrl
if U:is_mfg_specific_set()or not U:is_cluster_specific_set()or
U:is_direction_set()~=ab then return end
local av=k.body.zcl_body
return av and av.body_bytes,k.address_header.src_endpoint.value
end
local function G(a,ai,c)
if #ai<=2 then return end
local am=o.parse_datapoints(ai,3)if am==nil then return end
local aD={command_id=2,endpoint=c,datapoints=am}for _,aF in ipairs(am)do
aF.endpoint=c
o.apply_datapoint_mapping(a,aF,O,{frame=aD,endpoint=c})end
end
local function W(k,a)
local bytes,c=y(k,false)if bytes==nil or #bytes~=16 then return end
local ac,w,_,T,_,B=string.unpack("<I2I4I4I2BB",bytes)if T~=61184 or B~=2 or w<2 or w>E then return end
local e=a:get_field(p)or{}a:set_field(p,e,{persist=false})local aE=os.time()for ah,g in pairs(e)do
if aE-g.started>60 then e[ah]=nil end
end
e[c*65536+ac]={length=w,position=0,parts={},started=aE}r(a,c,1,"\0"..bytes)r(a,c,2,string.pack("<I2I4B",ac,0,F))
end
local function N(k,a)
local bytes,c=y(k,true)local e=a:get_field(p)if e==nil or bytes==nil or #bytes<9 then return end
local ac,C,w=string.unpack("<I2I4B",bytes,2)local ah=c*65536+ac
local g=e[ah]if g==nil or C<g.position then return end
local ax=0
for index=9,#bytes-1 do ax=(ax+bytes:byte(index))&255 end
if C~=g.position or w==0 or w+9~=#bytes or
C+w>g.length or ax~=bytes:byte(-1)then
e[ah]=nil
return
end
g.parts[#g.parts+1]=bytes:sub(9,-2)g.position=C+w
if g.position<g.length then
r(a,c,2,string.pack("<I2I4B",ac,g.position,F))return
end
e[ah]=nil
r(a,c,4,string.pack("<BI2I2",0,ac,0))G(a,table.concat(g.parts),c)
end
local function P(k,a)
local bytes,c=y(k,true)local e=a:get_field(p)if e and bytes and #bytes==4 then
e[c*65536+string.unpack("<I2",bytes)]=nil
end
end
local function H(k,a)
local bytes,c=y(k,true)if bytes then G(a,bytes,c)end
end
local function n(T,B,ag)
return aG.cluster_attribute(T,nil,{command_id=B,command_extractor=ag,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false})
end
local X,al=az.definition_registry()al({profile="meters-moes-zm7lt3",magic_packet=false,
configure=function(_,a)
o.send_magic_packet(a)o.send_state_request(a)o.send_mcu_version_request(a,512)
end,
runtime_start=function(a,aC)
aC:start_query_timer(a,60)
end,
auto_time=false,time_start="off",auto_connection_status=true,initial_custom_state_query=false,datapoints=O,named_mappings=v,capability_commands=f,zcl_configure=false,zcl_clusters={n(m,0,W),n(m,3,N),n(m,5,P),n(61184,10,H)}},aI.ts0601_fingerprints{"_TZE284_cf4b5ktf","_TZE28C1000000_cf4b5ktf"})return{id="ef00.din_rail.moes_zm7lt3",registrations=X}
