local Q,i,A,c=require"contracts.helpers.family",require"contracts.helpers.sygonix_sy6872860",require"protocol.tuya",require"st.capabilities"local C,M=Q.definition_registry()local g="sy6872860:"local q,u,S=g.."invert",g.."confirmed_native_favorite",{[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
local function j(a,Y)
a:emit_component_event({id="main"},Y)
end
local function d(a)
a:set_field(u,nil,{persist=false})
end
local function w(a)return a:get_field(q)=="on"end
local function r(a)
j(a,c["concertmirror08464.sy6872860InvertCover"].invertCover(a:get_field(q)))
end
local function o(a)return a:get_endpoint(61184)end
local function O(a)
if not o(a)then return false end
return A.send_state_request(a,3)
end
local function m(a)
d(a)return O(a)
end
local function Z(a)
if a:get_field(q)==nil then a:set_field(q,"off",{persist=true})end
r(a)m(a)
end
local function n(b)
return not b or not b.component or b.component=="main"
end
local function z(a,J,K,ab)
if ab==nil or not o(a)then return false end
return A.send_datapoint(a,J,K,ab,0,false,256)~=nil
end
local l={}
function l.cover_state(a,e,b)
if not n(b)then return false end
return z(a,1,4,i.action(e,w(a)))
end
function l.cover_position(a,e,b)
if not n(b)then return false end
return z(a,2,2,i.position(e,w(a)))
end
function l.sy_motor_direction(a,e,b)
if not n(b)then return false end
d(a)return z(a,5,4,i.direction_to(e))
end
function l.sy_cover_limit(a,e,b)
if not n(b)then return false end
d(a)return z(a,16,4,i.limit_to(e))
end
function l.sy_favorite_position(a,e,b)
if not n(b)then return false end
d(a)return z(a,19,2,i.percent(e))
end
function l.sy_goto_favorite(a,e,b)
if e~="recall"or not n(b)then return false end
return z(a,2,2,i.recall(a:get_field(u)))
end
function l.sy_invert_cover(a,e,b)
if not n(b)or(e~="on"and e~="off")then return false end
a:set_field(q,e,{persist=true})r(a)return true
end
local L={{capability_id="concertmirror08464.sy6872860Direction",command_name="setMotorDirection",argument_name="motorDirection",mapping_name="sy_motor_direction"},{capability_id="concertmirror08464.sy6872860CoverLimit",command_name="saveUpperLimit",value="up",mapping_name="sy_cover_limit"},{capability_id="concertmirror08464.sy6872860CoverLimit",command_name="saveLowerLimit",value="down",mapping_name="sy_cover_limit"},{capability_id="concertmirror08464.sy6872860Favorite",command_name="setFavoritePosition",argument_name="favoritePosition",mapping_name="sy_favorite_position"},{capability_id="concertmirror08464.sy6872860GoToFavorite",command_name="recall",value="recall",mapping_name="sy_goto_favorite"},{capability_id="concertmirror08464.sy6872860InvertCover",command_name="setInvertCover",argument_name="invertCover",mapping_name="sy_invert_cover"}}
local function y(a,V,ep,N)
local I=A.parse_datapoint_report(V)if not I or #I.datapoints==0 then return end
local aa=g.."tsn:"..ep
local P=a:get_field(aa)or{}if i.duplicate(P,N,os.time())then return end
a:set_field(aa,P,{persist=false})local f,p,T={},false,w(a)
for _,U in ipairs(I.datapoints)do
local J,e=U.dp,i.decode(U,T)
if J==19 then
a:set_field(u,i.recall(e),{persist=false})end
if J~=3 or not p then f[J]=e end
if J==3 then p=true end
end
if f[1]then j(a,c["concertmirror08464.sy6872860MotorState"].motorState(f[1]))end
if f[3]then
j(a,c.windowShadeLevel.shadeLevel{value=f[3],unit="%"})j(a,c.windowShade.windowShade(f[3]==0 and"closed"or"open"))end
if f[5]then j(a,c["concertmirror08464.sy6872860Direction"].motorDirection(f[5]))end
if f[10]then j(a,c["concertmirror08464.sy6872860TravelTime"].travelTime{value=f[10],unit="ms"})end
if f[13]then j(a,c.battery.battery{value=f[13],unit="%"})end
if f[19]then j(a,c["concertmirror08464.sy6872860Favorite"].favoritePosition{value=f[19],unit="%"})end
end
local function F(a)
local k=a:get_field(g.."native")or(a.data and a.data.firmwareFullVersion)if type(k)=="string"and k~=""then return k end
end
local function E(a)
local k=F(a)if not k then
local app,mcu=i.version(a:get_field(g.."app")),i.version(a:get_field(g.."mcu"))if not app or not mcu then return end
k="Zigbee module: "..app..", MCU module: "..mcu
end
if k~=a:get_field(g.."firmware")then a:set_field(g.."firmware",k,{persist=true})end
end
local function W(a,t)
for _,B in ipairs(t.attr_records or{})do
if(not B.status or B.status.value==0)and B.attr_id and B.data_type and B.data then
local J,K,v=B.attr_id.value,B.data_type.value,B.data.value
if J==1 and K==32 and i.version(v)then a:set_field(g.."app",v,{persist=false})elseif J==16384 and K==66 and type(v)=="string"and #v>0 then a:set_field(g.."native",v,{persist=true})end
end
end
E(a)
end
local function R(a,V)
local s,t=V.address_header,V.body
local h=t and t.zcl_header
if not s or not h or not t.zcl_body or s.profile.value~=260 then return end
local D=h.frame_ctrl
if not D:is_direction_set()or D:is_mfg_specific_set()then return end
local ep,G,b=s.src_endpoint.value,s.cluster.value,h.cmd.value
if G==0 and ep==a:get_endpoint(0)and D:get_frame_type()==0 and(b==1 or b==10)then
W(a,t.zcl_body)return
end
if G~=61184 or ep~=o(a)or D:get_frame_type()~=1 then return end
if S[b]then
y(a,V,ep,h.seqno and h.seqno.value)return
end
local x=t.zcl_body.body_bytes
if type(x)~="string"then return end
if b==37 and #x==2 then
A.send_connection_status(a)elseif b==17 and #x==3 and not F(a)and i.version(x:byte(3))then
a:set_field(g.."mcu",x:byte(3),{persist=false})E(a)end
end
local H={profile="covers-sygonix-sy6872860",package_group="covers",datapoints={},protocol_writers=l,capability_commands=L,zigbee_message_handler=R,runtime_start=Z,runtime_stop=d,parent_refresh=m,announce_handler=d,query_on_announce=true,announce_delay=0,magic_packet=false,query_on_configure=false,mcu_version_request_on_configure=false,bind_basic_on_configure=false,auto_time=false,time_start="off",auto_connection_status=false,force_time_updates=false,respond_to_mcu_version_response=false,refresh_state_query=false,initial_custom_state_query=false,post_switch_state_query=false,
configure=function(_,a)
A.send_magic_packet(a)if o(a)==1 then O(a)end
if o(a)and not F(a)then A.send_raw(a,16,"\x02\x00")end
end
}M(H,{{manufacturer="_TZE284_hva0ao7p",model="TS0601"}})return{id="ef00.covers.sygonix_sy6872860",registrations=C}
