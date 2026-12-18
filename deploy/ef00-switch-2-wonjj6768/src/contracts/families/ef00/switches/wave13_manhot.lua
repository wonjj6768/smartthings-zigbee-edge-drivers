local j,S,u=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family"local i=j.converter
local y,o=u.definition_registry()local WORDS,LOWER_WORDS,P={"One","Two","Three","Four","Five","Six","Seven","Eight"},{"one","two","three","four","five","six","seven","eight"},{red=0,orange=1,green=2,cyan=3,blue=4,purple=5,magenta=6,cold_white=7,warm_yellow=8}
local function k(name)
return assert(S[name],"missing Wave13 custom emitter: "..name)()
end
local function U(index)
return index<=6 and index or index+107
end
local function I(index)
return index<=6 and index+6 or index+109
end
local function x(index)
return index==1 and"main"or("switch"..tostring(index))
end
local function g(d,X)
d.datapoints[#d.datapoints+1]=X
end
local function n(Y,b,e,D)
local d={profile=Y,package_group="screen-switch",magic_packet=true,query_on_configure=false,respond_to_mcu_version_response=true,datapoints={},component_to_endpoint_map={},endpoint_to_component_map={[1]="main"}}for index=1,D do
d.component_to_endpoint_map[x(index)]=1
g(d,j.dp_on_off(U(index),{name="switch",component=x(index),endpoint=1,emit=S.switch()}))end
for index=1,D do
g(d,j.dp_numeric(I(index),{name=e.."_countdown_"..LOWER_WORDS[index],emit=k(b.."Countdown"..WORDS[index])}))end
g(d,j.dp_enum(14,{name=e.."_relay_status",converter=i.lookup_from_to{off=0,on=1,memory=2},emit=k(b.."RelayStatus")}))g(d,j.dp_enum(15,{name=e.."_light_mode",converter=i.lookup_from_to{none=0,relay=1,pos=2},emit=k(b.."LightMode")}))g(d,j.dp_binary(16,{name=e.."_backlight_switch",converter=i.lookup_from_to{ON=true,OFF=false},emit=k(b.."BacklightSwitch")}))g(d,j.dp_numeric(101,{name=e.."_backlight_lightness",emit=k(b.."BacklightLightness")}))g(d,j.dp_enum(102,{name=e.."_on_color",converter=i.lookup_from_to(P),emit=k(b.."OnColor")}))g(d,j.dp_enum(103,{name=e.."_off_color",converter=i.lookup_from_to(P),emit=k(b.."OffColor")}))g(d,j.dp_numeric(104,{name=e.."_displayoff_delay",emit=k(b.."DisplayOffDelay")}))g(d,j.dp_binary(105,{name=e.."_child_lock",converter=i.lookup_from_to{ON=true,OFF=false},emit=k(b.."ChildLock")}))for index=1,D do
g(d,j.dp_string(105+index,{name=e.."_switch_name_"..LOWER_WORDS[index],emit=k(b.."SwitchName"..WORDS[index])}))end
if D>1 then
local q={disable=0}for index=1,D do q["press_switch_"..tostring(index)]=index end
g(d,j.dp_enum(118,{name=e.."_press_on_function",converter=i.lookup_from_to(q),emit=k(b.."PressOnFunction")}))g(d,j.dp_enum(119,{name=e.."_press_off_function",converter=i.lookup_from_to(q),emit=k(b.."PressOffFunction")}))end
return d
end
local s={{n("switches-wave13-manhot-mh03-1","mhOne","mh_one",1),{"_TZE284_ncc7uahd","_TZE28C1000000_ncc7uahd"}},{n("switches-wave13-manhot-mh03-2","mhTwo","mh_two",2),{"_TZE284_dnhhp8ew","_TZE28C1000000_dnhhp8ew"}},{n("switches-wave13-manhot-mh03-3","mhThree","mh_three",3),{"_TZE284_59dz7ioi","_TZE28C1000000_59dz7ioi"}},{n("switches-wave13-manhot-mh03-4","mhFour","mh_four",4),{"_TZE284_esnu2jxv","_TZE28C1000000_esnu2jxv"}},{n("switches-wave13-manhot-mh03-6","mhSix","mh_six",6),{"_TZE284_zykra2yj","_TZE28C1000000_zykra2yj","_TZE284_wkvfb2ld","_TZE28C1000000_wkvfb2ld"}},{n("switches-wave13-manhot-mh03-8","mhEight","mh_eight",8),{"_TZE284_hwv3by9k","_TZE28C1000000_hwv3by9k","_TZE284_4ngwn2pj","_TZE28C1000000_4ngwn2pj"}}}local r,z,Z,w,H,M,N,ad=s[5][1],s[5][2],"concertmirror08464.mhSixAddCard","switches-wave13-manhot-mh03-6-child","mh03-6z:","_mh_six_pending_","_mh_six_query",S.switch()
local function p(a)
if type(a)~="table"or not a.id or a.parent_device_id or
a.parent_assigned_child_key or type(a.get_model)~="function"or
type(a.get_manufacturer)~="function"or a:get_model()~="TS0601"or
type(a.get_child_by_parent_assigned_key)~="function"then return false end
local K=a:get_manufacturer()for _,ae in ipairs(z)do
if K==ae then return true end
end
return false
end
local function l(a,f)
if not p(a)or type(f)~="table"or not f.id or f.id==a.id or
f.parent_device_id~=a.id then return nil end
local E=f.parent_assigned_child_key
local t=type(E)=="string"and E:match"^mh03%-6z:([2-6])$"if not t then return nil end
local V=a:get_child_by_parent_assigned_key(E)if not V or V.id~=f.id then return nil end
local v=f.profile and f.profile.components
if type(v)~="table"or not v.main or
type(f.supports_capability_by_id)~="function"then return nil end
for id in pairs(v)do if id~="main"then return nil end end
if not f:supports_capability_by_id("switch","main")or
not f:supports_capability_by_id("refresh","main")or
f:supports_capability_by_id("switchLevel","main")then return nil end
return tonumber(t)
end
local function A(f)
if type(f.get_parent_device)~="function"then return nil end
local a=f:get_parent_device()local t=l(a,f)if t then return a,t end
end
local function m(a)
if not p(a)or type(a.get_endpoint)~="function"or
type(a.get_field)~="function"or a:get_endpoint(61184)~=1 then return false end
local Q=a:get_field"tuya_cluster_endpoint"return Q==nil or Q==1
end
local function F(a)
if a:get_field(N)then return end
local function W()
a:set_field(N,nil)if m(a)then j.send_state_request(a)end
end
if a.thread and type(a.thread.call_with_delay)=="function"then
a:set_field(N,true,{persist=false})a.thread:call_with_delay(1,W,"MH03-6Z read relays")else
W()end
end
local function L(a,index,h,C)
if type(C)~="table"or type(C.try_create_device)~="function"or
not p(a)or type(h)~="table"or h.component~="main"or
(h.args~=nil and(type(h.args)~="table"or next(h.args)~=nil))or
type(index)~="number"or index<2 or index>6 or index%1~=0 or
type(a.supports_capability_by_id)~="function"or
not a:supports_capability_by_id(Z,"main")or
not a:supports_capability_by_id("switch",x(index))then return false end
local E=H..index
local J=a:get_child_by_parent_assigned_key(E)if J then return l(a,J)==index end
local O=M..index
local ab,T=os.time(),a:get_field(O)if T and ab>=T and ab-T<30 then return false end
a:set_field(O,ab,{persist=false})local ok,R=pcall(C.try_create_device,C,{type="EDGE_CHILD",parent_device_id=a.id,parent_assigned_child_key=E,profile=w,label=(a.label or"MH03-6Z").." "..index})if not ok or R==false then
a:set_field(O,nil)return false
end
return true
end
r.allow_child_devices=true
r.auxiliary_profiles={w}r.manual_child_prefix=H
r.manual_child_keys={}
r.is_expected_child=function(a,f)
return l(a,f)~=nil
end
r.child_runtime_start=function(f,_,a)
local index=l(a,f)if not index then return end
a:set_field(M..index,nil)F(a)
end
r.child_refresh=function(f)
local a=A(f)if m(a)then return j.send_state_request(a)end
return false
end
r.child_switch_command=function(f,h,on)
if type(h)~="table"or h.component~="main"or type(on)~="boolean"or
(h.args~=nil and(type(h.args)~="table"or next(h.args)~=nil))then return false end
local a,index=A(f)if not m(a)then return false end
if not j.send_datapoint(a,index,j.DP_TYPE_BOOL,on)then return false end
F(a)return true
end
r.protocol_writers={mh_six_add_card=L}r.capability_commands={}for index=2,6 do
local E=H..index
r.manual_child_keys[#r.manual_child_keys+1]=E
r.capability_commands[#r.capability_commands+1]={capability_id=Z,command_name="addSwitch"..WORDS[index],mapping_name="mh_six_add_card",value=index,manual_child=true}
r.datapoints[index].handler=function(a,G,B)
if type(B)~="table"or B.dp~=index or B.endpoint~=1 or
B.datatype~=j.DP_TYPE_BOOL or B.length~=1 or type(G)~="boolean"or
B.value~=G or B.value_bytes~=(G and"\1"or"\0")or
not p(a)then return end
local f=a:get_child_by_parent_assigned_key(E)if f and l(a,f)==index then
pcall(f.emit_event,f,ad(f,G))end
end
end
for _,aa in ipairs(s)do
o(aa[1],u.create_fingerprints("TS0601",aa[2]))end
return{id="ef00.switches.wave13.manhot",registrations=y}
