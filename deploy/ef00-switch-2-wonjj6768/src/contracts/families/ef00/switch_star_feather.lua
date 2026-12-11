local q,j,aa,P,Z=require"protocol.tuya",require"contracts.helpers.family",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.zcl.clusters".Basic
local m=q.converter
local C,d=j.definition_registry()local O,v,f,V,B={"One","Two","Three","Four"},"moes_sf_native_firmware","moes_sf_firmware_probe",{persist=true},{persist=false}
local function o(c)
local z=c:get_field(v)return type(z)=="string"and z~=""
end
local function n(c,i)
if c:get_field(f)~=i then return end
c:set_field(f,nil,B)if i.timer then c.thread:cancel_timer(i.timer)end
if not o(c)then
return q.send_raw(c,16,"\x02\x00")end
end
local function w(_,c)
local F=c:get_field(f)if F then
c:set_field(f,nil,B)if F.timer then c.thread:cancel_timer(F.timer)end
end
q.send_magic_packet(c)if o(c)then return end
local i={}c:set_field(f,i,B)
i.timer=c.thread:call_with_delay(10,function()
if c:get_field(f)==i then
i.timer=nil
n(c,i)end
end,"MOES Star Feather firmware probe")
c:send(Z.attributes.SWBuildID:read(c):to_endpoint(1))
end
local function y(c,rx)
local G,I=rx.address_header,rx.body
local D=I and I.zcl_header
if not G or not D or G.src_endpoint.value~=1 or G.cluster.value~=0 then return end
if D.frame_ctrl:is_mfg_specific_set()or D.frame_ctrl:is_cluster_specific_set()or not D.frame_ctrl:is_direction_set()then return end
local R,Y=D.cmd.value,I.zcl_body
if(R~=1 and R~=10)or type(Y.attr_records)~="table"then return end
local A=false
for _,t in ipairs(Y.attr_records)do
if t.attr_id.value==16384 then
A=true
local X,ac,z=not t.status or t.status.value==0,t.data_type and t.data_type.value,t.data and t.data.value


if X and ac==66 and type(z)=="string"then
c:set_field(v,z,V)end
end
end
local i=c:get_field(f)if i and A then n(c,i)end
end
local r,s,u,x=m.lookup_from_to{off=0,on=1,previous=2},m.lookup_from_to{off=0,relay=1,invert=2},m.lookup_from_to{["Gear 0"]=0,["Gear 1"]=1,["Gear 2"]=2,["Gear 3"]=3},m.from_only(m.constant"pushed")
local function E(_,z)
if z=="pushed"then
return P.button.button.pushed{state_change=true}end
end
local function H(p)
if p==1 then return"main"end
return"switch"..tostring(p)
end
local function k(family_word,item,gang_word)
local U="sfl_"..family_word:lower().."_"..item
if gang_word~=nil then
U=U .."_"..gang_word:lower()end
return U
end
local function h(family_word,item,gang_word)
local J="sfl"..family_word ..item..(gang_word or"")return aa[J]()
end
local function e(family_word,S,W)
local a={profile=W,package_group="switch-panel",button_actions={"pushed"},configure=w,zigbee_message_handler=y,magic_packet=false,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,post_switch_state_query=false,component_to_endpoint_map={main=1,backlight=1,induction=1},endpoint_to_component_map={[1]="main"},time_start="1970",datapoints={}}for p=1,S do
local gang_word,l=O[p],H(p)a.component_to_endpoint_map[l]=1
local Q,T="switch_"..tostring(p),"scene_"..tostring(p)a.datapoints[#a.datapoints+1]=q.dp_enum(p,{endpoint=1,name="scene_action_"..tostring(p),component=l,read_only=true,converter=x,emit=E})a.datapoints[#a.datapoints+1]=q.dp_enum(17+p,{endpoint=1,name=k(family_word,"mode",gang_word),component=l,converter=m.lookup_from_to{[Q]=0,[T]=1},emit=h(family_word,"Mode",gang_word)})a.datapoints[#a.datapoints+1]=q.dp_on_off(23+p,{endpoint=1,name="switch",component=l})a.datapoints[#a.datapoints+1]=q.dp_countdown(29+p,{endpoint=1,name=k(family_word,"countdown",gang_word),component=l,emit=h(family_word,"Countdown",gang_word)})a.datapoints[#a.datapoints+1]=q.dp_countdown(104+p,{endpoint=1,name=k(family_word,"momentary",gang_word),component=l,emit=h(family_word,"Momentary",gang_word)})end
a.datapoints[#a.datapoints+1]=q.dp_on_off(36,{endpoint=1,name="switch",component="backlight"})a.datapoints[#a.datapoints+1]=q.dp_enum(37,{endpoint=1,name=k(family_word,"indicator_status"),converter=s,emit=h(family_word,"IndicatorStatus")})a.datapoints[#a.datapoints+1]=q.dp_enum(38,{endpoint=1,name=k(family_word,"power_on_behavior"),converter=r,emit=h(family_word,"PowerOnBehavior")})a.datapoints[#a.datapoints+1]=q.dp_on_off(103,{endpoint=1,name="switch",component="induction"})a.datapoints[#a.datapoints+1]=q.dp_enum(104,{endpoint=1,name=k(family_word,"vibration_mode"),converter=u,emit=h(family_word,"VibrationMode")})return a
end
local K=e("One",1,"switches-moes-sfl02-z1")d(K,j.create_fingerprints("TS0601",{"_TZE200_stvgmdjz","_TZE284_stvgmdjz","_TZE200_ydkqbmpt","_TZE200_z3u99qxt"}))local L=e("Two",2,"switches-moes-sfl02-z2")d(L,j.create_fingerprints("TS0601",{"_TZE200_uenof8jd","_TZE200_tzyy0rtq","_TZE200_hktk6hze","_TZE284_uenof8jd"}))local M=e("Three",3,"switches-moes-sfl02-z3")d(M,j.create_fingerprints("TS0601",{"_TZE200_rd8cdssd","_TZE200_wv9ukqca","_TZE200_zo0cfekv"}))local N=e("Four",4,"switches-moes-sfl02-z4")d(N,j.create_fingerprints("TS0601",{"_TZE200_dq8bu0pt","_TZE200_hmabvy81","_TZE200_9dhenr94"}))return{id="ef00.switch.star_feather",registrations=C}
