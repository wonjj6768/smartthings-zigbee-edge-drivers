local j,B,n,ax,C,aN,aK,M,aq=require"contracts.helpers.aqara_next_lights_codec",require"protocol.zcl",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.capabilities",require"st.json",require"log",{},4447
local av={switch={switch=C.switch.switch},switchLevel={level=C.switchLevel.level},colorControl={hue=C.colorControl.hue,saturation=C.colorControl.saturation},colorTemperature={colorTemperature=C.colorTemperature.colorTemperature,colorTemperatureRange=C.colorTemperature.colorTemperatureRange}}
local function ap(v)
if type(v)=="table"and v.value~=nil then return v.value end
return v
end
local function k(b,cluster,u,H,m)
return B.send_raw_cluster_command(b,cluster,u,H,1,nil,m,true)
end
local function Z(b,cluster,attribute,N,g,m)
local tx
if m then
tx=ax.write_manufacturer_specific_attribute(b,cluster,attribute,m,N,g)else tx=ax.write_attribute(b,n.ClusterId(cluster),n.AttributeId(attribute),N(g))end
b:send(tx:to_endpoint(1))B.read_attribute(b,cluster,attribute,1,m)return true
end
function M.build(o)
local L,al,aj,ai={},assert(o.commands),{},o.family.."_runtime"
local function t(b)
local s=b:get_field(ai)if not s then s={};b:set_field(ai,s,{persist=false})end
return s
end
local function e(d,key)
local s=t(d)local G=s[key]if G and G.timer then d.thread:cancel_timer(G.timer)end
s[key]=nil
return G
end
local function l(b)
local s=t(b)if s.restore_pending then
b.thread:cancel_timer(s.restore_pending.timer)s.restore_pending=nil
end
end
local function z(b,id,attribute,g,au)
if g~=nil then
b:emit_component_event({id="main"},av[id][attribute](au and{value=g,unit=au}or g))end
end
local function V(b,suffix,attribute,g,au)
if g~=nil then o.emitters[suffix](b,g,au)end
end
local function aM(cluster,attribute,name,N,E)
E=E or{}E.name,E.endpoint,E.data_type=name,1,N
E.read_on_configure,E.read_on_refresh,E.configure_reporting=false,false,false
L[#L+1]=B.cluster_attribute(cluster,attribute,E)return L[#L]
end
local function D(cluster,attribute,N,aD,m,af)
aM(cluster,attribute,"observed_"..cluster.."_"..attribute,N,{read_only=true,mfg_code=m,
handler=function(b,P,w)
local rx=w and w.zb_rx
if not rx then return end
local ag=rx.body.zcl_header
local mf=ag.frame_ctrl:is_mfg_specific_set()and ag.mfg_code.value or nil
if ag.frame_ctrl:get_frame_type()~=0 or not ag.frame_ctrl:is_direction_set()or(ag.cmd.value~=1 and ag.cmd.value~=10)or rx.address_header.profile.value~=260
or rx.address_header.src_endpoint.value~=1 or rx.address_header.cluster.value~=cluster
or mf~=m then return end
for _,X in ipairs(rx.body.zcl_body.attr_records or{})do
if X.attr_id.value==attribute and(not X.status or X.status.value==0)and X.data_type and X.data_type.value==N.ID then
return aD(b,ap(P),w)end
end
end
})aj[#aj+1]={cluster,attribute,m,af}
end
local function q(name,cluster,aH)
aM(cluster,nil,name,nil,{write_only=true,suppress_optimistic_state=true,
sender=function(b,_,g,w)
local ok,ao=pcall(aH,b,g,w)if not ok then aK.warn(o.family.." "..name ..": "..tostring(ao));return false end
if ao==false then aK.warn(o.family.." "..name .." rejected")end
return ao~=false
end})
end
local function u(suffix,attribute,name,aO,g)
local wanted=aO or"set"..attribute:sub(1,1):upper()..attribute:sub(2)for _,aC in ipairs(al)do
if aC.mapping_name==name and aC.command_name==wanted
and aC.argument_name==attribute and aC.value==g then return end
end
error("Missing literal command declaration: "..suffix.."/"..wanted)
end
D(6,0,n.Boolean,function(d,v)
if v==true or v==1 then z(d,"switch","switch","on")elseif v==false or v==0 then z(d,"switch","switch","off")end
end)
q("switch",6,function(d,v)
if type(v)~="boolean"then return false end
e(d,"level_read_pending")l(d)k(d,6,v and 1 or 0,"")B.read_attribute(d,6,0,1)return true
end)
D(8,0,n.Uint8,function(d,v)
local ad=j.level_from_wire(v)if ad then
local G=t(d).restore_pending
if G and v~=254 and v~=G.level then l(d)end
t(d).level=v;z(d,"switchLevel","level",ad,"%")end
end)
q("brightness",8,function(d,v,w)
local ad=j.level_to_wire(v)if ad==nil then return false end
local as=w and w.transition_time or 0
if not j.number(as,0,6553,1)then return false end
e(d,"level_read_pending")l(d)k(d,8,4,string.pack("<BI2BB",ad,as*10,0,0))B.read_attribute(d,8,0,1);B.read_attribute(d,6,0,1)if as>0 then
local p={}t(d).level_read_pending=p
p.timer=d.thread:call_with_delay(as+0.1,function()
if t(d).level_read_pending==p then
t(d).level_read_pending=nil
B.read_attribute(d,8,0,1);B.read_attribute(d,6,0,1)end
end)
end
return true
end)
D(768,7,n.Uint16,function(d,v)
z(d,"colorTemperature","colorTemperature",j.mired_to_kelvin(v),"K")
end)
D(768,8,n.Enum8,function(d,v)
if v~=0 and v~=1 and v~=2 then return end
local s=t(d)s.color_mode=v
if v==1 and s.x and s.y then
local ar,J=j.xy_to_hsv(s.x,s.y)z(d,"colorControl","hue",ar);z(d,"colorControl","saturation",J)elseif v==0 and o.hs then
z(d,"colorControl","hue",s.hue);z(d,"colorControl","saturation",s.saturation)end
end)
q("color_temperature",768,function(d,v)
local aA=j.kelvin_to_mired(v)if not aA then return false end
e(d,"color_pending")l(d)k(d,768,10,string.pack("<I2I2BB",aA,0,0,0))B.read_attribute(d,768,7,1);B.read_attribute(d,768,8,1)return true
end)
local function S(d,g)
local x,y=j.color_xy(g,true)if not x or x>65279 or y>65279 then return false end
e(d,"color_pending")l(d)k(d,768,7,string.pack("<I2I2I2BB",x,y,0,0,0))B.read_attribute(d,768,3,1);B.read_attribute(d,768,4,1)B.read_attribute(d,768,8,1)return true
end
local function G(d,key,g)
e(d,key)local p={value=g}t(d)[key]=p
p.timer=d.thread:call_with_delay(10,function()
if t(d)[key]==p then
t(d)[key]=nil
aK.warn(o.family.." "..key.." timed out; no write")end
end)
return p
end
local function K(d,cluster,attribute)
local tx,Y=ax.read_attribute(d,n.ClusterId(cluster),n.AttributeId(attribute)):to_endpoint(1),o.family.."_txsequence"local ac=((d:get_field(Y)or 0)+1)%256
d:set_field(Y,ac,{persist=true})tx.body.zcl_header.seqno=n.Uint8(ac)d:send(tx)return ac
end
local function T(d,attribute,g)
if not j.number(g,0,100)then return false end
l(d)if o.hs then
local R,H=attribute=="hue"and 0 or 3,attribute=="hue"and string.pack("<BBI2BB",math.floor(g*254/100+0.5),0,0,0,0)or string.pack("<BI2BB",math.floor(g*254/100+0.5),0,0,0)
k(d,768,R,H)B.read_attribute(d,768,attribute=="hue"and 0 or 1,1)B.read_attribute(d,768,8,1)else
local p=G(d,"color_pending",{attribute=attribute,value=g})p.xseq,p.yseq=K(d,768,3),K(d,768,4)end
return true
end
for _,an in ipairs{{3,"x"},{4,"y"}}do
local id,key=an[1],an[2]
D(768,id,n.Uint16,function(d,v,w)
if not j.number(v,0,65279,1)then return end
local s,rx=t(d),w.zb_rx
s[key]=v
if s.color_mode==1 and s.x and s.y then
local ar,J=j.xy_to_hsv(s.x,s.y)z(d,"colorControl","hue",ar)z(d,"colorControl","saturation",J)end
local p=s.color_pending
if p and rx.body.zcl_header.cmd.value==1
and ap(p[key.."seq"])==rx.body.zcl_header.seqno.value then
p[key]=v
if p.x and p.y then
e(d,"color_pending")local ar,J=j.xy_to_hsv(p.x,p.y)if ar then
local c={hue=ar,saturation=J}c[p.value.attribute]=p.value.value
S(d,c)end
end
end
end)
end
if o.hs then
for _,an in ipairs{{0,"hue"},{1,"saturation"}}do
local id,ak=an[1],an[2]
D(768,id,n.Uint8,function(d,v)
if j.number(v,0,254,1)then
local s=t(d)s[ak]=v*100/254
if s.color_mode==0 then z(d,"colorControl",ak,s[ak])end
end
end)
end
end
q("color_hue",768,function(d,v)return T(d,"hue",v)end)
q("color_saturation",768,function(d,v)return T(d,"saturation",v)end)
q("color",768,function(d,v)
if type(v)~="table"then return false end
if v.hex then return S(d,v.hex)end
if not j.number(v.hue,0,100)or not j.number(v.saturation,0,100)then return false end
if not o.hs then return S(d,v)end
l(d)k(d,768,6,string.pack("<BBI2BB",math.floor(v.hue*254/100+0.5),math.floor(v.saturation*254/100+0.5),0,0,0))B.read_attribute(d,768,0,1);B.read_attribute(d,768,1,1)B.read_attribute(d,768,8,1)return true
end)
local ay={[0]="off",[1]="on",[2]="toggle",[255]="previous"}
D(6,16387,n.Enum8,function(d,v)V(d,"PowerBehavior","powerBehavior",ay[v])end)
q("power_behavior",6,function(d,v)
local P=({off=0,on=1,toggle=2,previous=255})[v]if P==nil then return false end
return Z(d,6,16387,n.Enum8,P)
end)
u("PowerBehavior","powerBehavior","power_behavior")
D(768,16400,n.Uint16,function(d,v)V(d,"StartupMired","startupMired",j.startup(v))end)
q("startup_mired",768,function(d,v)
if not j.startup(v)then return false end
return Z(d,768,16400,n.Uint16,v)
end)
u("StartupMired","startupMired","startup_mired")u("StartupMired",nil,"startup_mired","usePrevious",65535)
D(8,15,n.Bitmap8,function(d,v,w)
if not j.number(v,0,255,1)then return end
V(d,"DimToWarm","dimToWarm",v&2~=0 and"on"or"off")local p,h=t(d).dim_pending,w.zb_rx.body.zcl_header

if p and h.cmd.value==1 and ap(p.sequence)==h.seqno.value then
e(d,"dim_pending")Z(d,8,15,n.Bitmap8,j.option(v,2,p.value))end
end)
q("dim_to_warm",8,function(d,v)
if v~="on"and v~="off"then return false end
local p=G(d,"dim_pending",v)p.sequence=K(d,8,15)return true
end)
u("DimToWarm","dimToWarm","dim_to_warm")local ah={{"LevelMove","level_move",8,0},{"LevelStep","level_step",8,0},{"TempMove","temp_move",768,7},{"TempStep","temp_step",768,7}}if o.hs then
for _,A in ipairs{{"HueMove","hue_move",768,0},{"HueStep","hue_step",768,0},{"SatMove","sat_move",768,1},{"SatStep","sat_step",768,1}}do ah[#ah+1]=A end
end
for _,A in ipairs(ah)do
local suffix,name,cluster,attribute=table.unpack(A)
q(name,cluster,function(d,v)
local c,aI,H=j.motion(name,v)if not c then return false end
if cluster==768 then e(d,"color_pending")end
if cluster==8 then e(d,"level_read_pending")end
l(d)k(d,c,aI,H)if name:match"_step$"or v==0 then
d.thread:call_with_delay(cluster==8 and 0.5 or 0.1,function()
B.read_attribute(d,cluster,attribute,1)B.read_attribute(d,cluster==8 and 6 or 768,cluster==8 and 0 or 8,1)
end)
end
return true
end)
u(suffix,"amount",name,"send")end
q("identify",3,function(d)return k(d,3,0,string.pack("<I2",3))end)
if o.hs then
q("generic_effect",3,function(d,v)
local cluster,R,H=j.generic_effect(v)if not cluster then return false end
local aw=k(d,cluster,R,H)if aw==false then return false end
if v=="stop_colorloop"then
d.thread:call_with_delay(0.1,function()
B.read_attribute(d,768,0,1);B.read_attribute(d,768,8,1)
end)
end
return true
end)
u("Effect","effect","generic_effect","runEffect")end
if o.floor then
for _,A in ipairs{{18,"FadeOn","fadeOn"},{19,"FadeOff","fadeOff"}}do
local id,suffix,attribute=A[1],A[2],A[3]
D(8,id,n.Uint16,function(d,v)
if j.number(v,0,100,1)then V(d,suffix,attribute,v/10,"s")end
end,nil,true)
q(attribute,8,function(d,v)
local P=j.fade(v)if P==nil then return false end
return Z(d,8,id,n.Uint16,P)
end)
u(suffix,attribute,attribute)end
for _,A in ipairs{{19,"MusicSync","musicSync",n.Boolean},{21,"MusicEffect","musicEffect",n.Enum8},{22,"Sensitivity","sensitivity",n.Uint8}}do
local id,suffix,attribute,N=table.unpack(A)
D(64527,id,N,function(d,v)
local g=v
if id==19 then
g=(v==1 or v==true)and"on"or(v==0 or v==false)and"off"or nil
if g then t(d).music=g end
elseif id==21 then g=({"stretch","pulse","dash","flash"})[v]elseif not j.number(v,0,100,1)then g=nil end
V(d,suffix,attribute,g,id==22 and"%"or nil)
end,aq,true)
q(attribute,64527,function(d,v)
local P
if id==19 then P=({on=true,off=false})[v]elseif id==21 then P=({stretch=1,pulse=2,dash=3,flash=4})[v]elseif j.number(v,0,100,1)then P=v end
if P==nil then return false end
return Z(d,64527,id,N,P,aq)
end)
u(suffix,attribute,attribute)end
local function ae(d,aI,H,aF)
e(d,"color_pending")local s=t(d)if s.music=="on"then Z(d,64527,19,n.Boolean,false,aq)end
local W=s.level
e(d,"restore_pending")k(d,64527,aI,H,aq)if aF and W and W>=1 then
local p={level=W}s.restore_pending=p
p.timer=d.thread:call_with_delay(0.3,function()
if t(d).restore_pending==p then
t(d).restore_pending=nil
k(d,8,0,string.pack("<BI2BB",p.level,0,0,0))B.read_attribute(d,8,0,1)end
end)
end
B.read_attribute(d,6,0,1);B.read_attribute(d,64527,19,1,aq)return true
end
q("scene",64527,function(d,v)
if not j.number(v,0,255,1)then return false end
return ae(d,0,string.char(v),false)
end)
u("Scene","scene","scene","recallScene")for _,A in ipairs{{"CustomScene","custom_scene"},{"CustomEffect","custom_effect"},{"Segments","segments"}}do
local suffix,name=A[1],A[2]
q(name,64527,function(d,v)
if type(v)~="string"then return false end
local Q=aN.decode(v)local data
if name=="segments"then data=j.segments(Q)elseif name=="custom_scene"then
if Q[1]then Q={colors=Q}end
data=j.static_scene(Q.mode or"stretch",Q.colors)else data=j.effect_scene(Q.effect,Q.speed,Q.colors)end
if name=="segments"then
e(d,"color_pending")l(d)return k(d,64527,10,string.pack("<I2",#data)..data,aq)end
return ae(d,10,string.pack("<I2",#data)..data,true)
end)
u(suffix,"payload",name,"send")end
end
local function aE(b)
for _,A in ipairs(aj)do B.read_attribute(b,A[1],A[2],1,A[3])end
end
local function aB(b)
local s=b:get_field(ai)if s then
for _,key in ipairs{"dim_pending","color_pending","restore_pending","level_read_pending"}do e(b,key)end
end
b:set_field(ai,{},{persist=false})
end
local aJ={profile=o.profile,magic_packet=false,initial_custom_state_query=false,query_on_announce=false,auto_on_before_light_command=false,component_to_endpoint_map={main=1},zcl_clusters=L,capability_commands=al,color_temperature_range={minimum=2000,maximum=9009},
runtime_start=function(b)
aB(b)z(b,"colorTemperature","colorTemperatureRange",{minimum=2000,maximum=9009},"K")
end,
parent_refresh=aE,
configure=function(_,b)
for _,ak in ipairs{16394,16395,16396}do B.read_attribute(b,768,ak,1)end
for _,A in ipairs(aj)do
if A[4]then B.read_attribute(b,A[1],A[2],1,A[3])end
end
end,
announce_handler=function(b)aB(b);return true end
}return aJ
end
return M
