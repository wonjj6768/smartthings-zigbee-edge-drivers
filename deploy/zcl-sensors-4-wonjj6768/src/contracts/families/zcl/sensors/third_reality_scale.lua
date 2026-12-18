local E,D,h,t,R=require"protocol.zcl",require"contracts.helpers.family",require"st.capabilities",require"st.zigbee.data_types",require"log"local q,H=D.definition_registry()local f=65292
local function w(a)
return a:get_manufacturer()=="Third Reality, Inc"and a:get_model()=="3RKS030Z"
end
local function u(b,L,K)
return type(b)=="number"and b%1==0 and b>=L and b<=K
end
local function n(a,e,J,C,v)
if not w(a)or type(e)~="table"or e.mfg_code~=nil then return false end
local g=e.zb_rx
local i,j=g and g.address_header,g and g.body and g.body.zcl_header

if not i or not j or i.profile.value~=260 or i.cluster.value~=J or
i.src_endpoint.value~=1 or j.frame_ctrl:get_frame_type()~=0 or
not j.frame_ctrl:is_direction_set()or j.frame_ctrl:is_mfg_specific_set()or
(j.cmd.value~=1 and j.cmd.value~=10)then return false end
local l=a:get_short_address()if type(l)=="string"then l=tonumber(l,16)end
if i.src_addr.value~=l then return false end
local N,B=g.body.zcl_body,e.typed_value

if type(B)~="table"or B.ID~=v.ID or not N then return false end
for _,k in ipairs(N.attr_records or{})do
if k.attr_id.value==C and rawequal(k.data,B)then
return(not k.status or k.status.value==0)and
k.data_type~=nil and k.data_type.value==v.ID
end
end
return false
end
local function p(b,a,e)
if n(a,e,f,1,t.Int16)and
u(b,-32768,32767)then return b end
end
local function m(b,a,e)
if n(a,e,1,33,t.Uint8)and u(b,0,200)then
return b/2
end
end
local function z(a,I)
local o=I/28.3495
local O,y=math.floor(o/16),tonumber(string.format("%.2f",math.fmod(o,16)))if y==0 then y=0 end
local Q,G,F=tostring(O).."lb "..string.format("%.15g",y).."oz",h.get_capability_definition("concertmirror08464.thirdScaleGrams",1),h.get_capability_definition("concertmirror08464.thirdScaleImperial",1)return{G.weight{value=I,unit="g"},F.poundOunce(Q)}
end
local function x(a,b)
local A=h.get_capability_definition("concertmirror08464.thirdScaleBattery",1)return A.batteryPercent{value=b,unit="%"}
end
local function d(a,b,c,r,s)
if not w(a)or not c or(c.component~=nil and c.component~="main")then
return false
end
if s and not u(b,0,255)then return false end
local M=s and string.char(b)or""local P=E.send_raw_cluster_command(a,f,r,M,1)==true
if P then
R.info(string.format("3RKS030Z command0x%02X sent; no device state inferred",r))end
return P
end
H({profile="sensors-third-reality-scale",package_group="zcl-sensors-4",initial_custom_state_query=false,zcl_clusters={E.cluster_attribute(f,1,{name="third_scale_weight",endpoint=1,data_type=t.Int16,read_only=true,read_on_configure=false,read_on_refresh=false,minimum_interval=0,maximum_interval=3600,reportable_change=1,from_device=p,emit=z}),E.cluster_attribute(1,33,{name="third_scale_battery",endpoint=1,data_type=t.Uint8,read_only=true,read_on_configure=true,read_on_refresh=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,from_device=m,emit=x}),E.cluster_attribute(1,32,{name="third_scale_battery_voltage_get",endpoint=1,data_type=t.Uint8,read_only=true,read_on_configure=false,read_on_refresh=true,
from_device=function()return nil end
})},capability_commands={{capability_id="concertmirror08464.thirdScaleTare",command_name="reset",mapping_name="third_scale_reset"},{capability_id="concertmirror08464.thirdScaleStartReports",command_name="start",mapping_name="third_scale_start_reports"},{capability_id="concertmirror08464.thirdScaleStopReports",command_name="stop",mapping_name="third_scale_stop_reports"},{capability_id="concertmirror08464.thirdScaleSetWeight",command_name="setWeight",argument_name="weight",mapping_name="third_scale_set_weight"},{capability_id="concertmirror08464.thirdScaleConvert",command_name="convert",mapping_name="third_scale_convert"}},protocol_writers={
third_scale_reset=function(a,b,c)return d(a,b,c,0,false)end,
third_scale_start_reports=function(a,b,c)return d(a,b,c,1,false)end,
third_scale_stop_reports=function(a,b,c)return d(a,b,c,2,false)end,
third_scale_set_weight=function(a,b,c)return d(a,b,c,3,true)end,
third_scale_convert=function(a,b,c)return d(a,b,c,4,false)end
}},{D.create_fingerprint("Third Reality, Inc","3RKS030Z")})E.attach_reporting_capabilities(q,{{1,"rpt-zeh"}})return{id="zcl.sensors.third_reality_scale",registrations=q}
