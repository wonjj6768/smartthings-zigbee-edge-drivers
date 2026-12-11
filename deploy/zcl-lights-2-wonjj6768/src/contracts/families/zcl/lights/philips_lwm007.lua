local j,C,g,H,i,d,l,L=require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.hue_wired_codec",require"contracts.helpers.hue_wired_color",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"log"local o,I=C.definition_registry()local b,B="hue_lwm_","concertmirror08464.hueLwmDeviceMode"
local function u(a,Q,F,e)
if e~=nil then a:emit_component_event({id="main"},i.get_capability_definition(Q,1)[F](e))end
end
local function p(a)return j.read_attribute(a,64515,2,11,4107)end
local function A(a)
if a:get_field(b.."sync_pending")then return end
a:set_field(b.."sync_pending",true)
a.thread:call_with_delay(1,function()
a:set_field(b.."sync_pending",nil)p(a)
end)
end
local function w(a,c)
local K=j.send_raw_cluster_command(a,64515,0,c,11,nil,4107)if K~=false then A(a)else L.warn"LWM007 native command send rejected"end
return K
end
local function m(a)return j.read_attribute(a,0,52,1,4107)end
local function E(a,_,e)
local G=g.mode_to(e)if G==nil then return false end
local k=l.write_attribute(a,d.ClusterId(0),d.AttributeId(52),d.Enum8(G)):to_endpoint(1)k.body.zcl_header.frame_ctrl:set_mfg_specific()k.body.zcl_header.mfg_code=d.Uint16(4107)if a:send(k)==false then L.warn"LWM007 device_mode send rejected";return false end
m(a)return true
end
local function r(a,e)
local f=g.native_from(e)if f==nil then return end
if f.switch~=nil then u(a,"switch","switch",f.switch and"on"or"off")end
u(a,"switchLevel","level",f.level)if f.effect~=nil then
a:set_field(b.."effect",f.effect)a:set_field(b.."requested_effect",nil)u(a,"concertmirror08464.hueLwmEffect","effect",f.effect)end
u(a,"concertmirror08464.hueLwmEffectSpeed","effectSpeed",f.speed)
end
local function z(a,n,e)
if n.name==b.."identify"then
local c=g.identify(e)if c==nil then return false end
return j.send_raw_cluster_command(a,3,0,c,11)elseif n.name==b.."effect"then
local c,q,t=g.effect(e)if c==nil and q==nil then return false end
if c and w(a,c)==false then return false end
if t then a:set_field(b.."requested_effect",t)end
if q then return j.send_raw_cluster_command(a,3,64,q,11)end
return true
elseif n.name==b.."effect_speed"then
local c=g.speed(e)return c~=nil and w(a,c)or false
elseif n.name==b.."effect_color"then
local x,y=H.convert(e)if x==nil or y==nil or x~=x or y~=y then return false end
local J=a:get_field(b.."requested_effect")or a:get_field(b.."effect")local v=g.native_effect(J)local c=string.pack("<I2I2I2",v and 40 or 8,math.floor(math.max(0,math.min(1,x))*65535),math.floor(math.max(0,math.min(1,y))*65535))if v then c=c ..string.char(v)end
return w(a,c)end
return false
end
local function s(a,_,e)
local G=({off=0,on=1,toggle=2,previous=255})[e]if G==nil then return false end
local k=l.write_attribute(a,d.ClusterId(6),d.AttributeId(16387),d.Enum8(G)):to_endpoint(11)if a:send(k)==false then return false end
j.read_attribute(a,6,16387,11)return true
end
local h={profile="lights-philips-lwm007",component_to_endpoint_map={main=11},auto_on_before_light_command=false,initial_custom_state_query=false,capability_commands={{capability_id=B,command_name="setDeviceMode",argument_name="deviceMode",mapping_name=b.."device_mode"},{capability_id="concertmirror08464.hueLwmPowerOnBehavior",command_name="setPowerOnBehavior",argument_name="powerOnBehavior",mapping_name=b.."power_on_behavior"},{capability_id="concertmirror08464.hueLwmEffect",command_name="setEffect",argument_name="effect",mapping_name=b.."effect"},{capability_id="concertmirror08464.hueLwmEffectSpeed",command_name="setEffectSpeed",argument_name="effectSpeed",mapping_name=b.."effect_speed"},{capability_id="concertmirror08464.hueLwmEffectColor",command_name="setEffectColor",argument_name="effectColor",mapping_name=b.."effect_color"},{capability_id="concertmirror08464.hueLwmIdentify",command_name="identify",value=3,mapping_name=b.."identify"},{capability_id="concertmirror08464.hueLwmIdentify",command_name="identifyFor",argument_name="duration",mapping_name=b.."identify"}},zcl_clusters={j.switch{endpoint=11,suppress_optimistic_state=true,minimum_interval=0,maximum_interval=65000,reportable_change=1},j.level{endpoint=11,suppress_optimistic_state=true,to_device=g.level_to,from_device=g.level_from,minimum_interval=5,maximum_interval=65000,reportable_change=1},j.cluster_attribute(0,52,{name=b.."device_mode",endpoint=1,mfg_code=4107,data_type=d.Enum8,suppress_optimistic_state=true,sender=E,
from_device=g.mode_from,emit=function(_,e)return i.get_capability_definition(B,1).deviceMode(e)end}),
j.cluster_attribute(6,16387,{name=b.."power_on_behavior",endpoint=11,data_type=d.Enum8,suppress_optimistic_state=true,sender=s,
from_device=function(e)return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[e]end,
emit=function(_,e)return i.get_capability_definition("concertmirror08464.hueLwmPowerOnBehavior",1).powerOnBehavior(e)end}),
j.cluster_attribute(64515,2,{name=b.."native_state",endpoint=11,mfg_code=4107,read_only=true,data_type=d.OctetString,handler=r})},
configure=function(N,a)
m(a)
end,
parent_refresh=function(a)
m(a)for _,item in ipairs{{6,0},{8,0},{6,16387}}do j.read_attribute(a,item[1],item[2],11)end
p(a)return true
end
}for _,item in ipairs{{"effect",64515},{"effect_speed",64515},{"effect_color",64515},{"identify",3}}do
h.zcl_clusters[#h.zcl_clusters+1]=j.cluster_attribute(item[2],65520+#h.zcl_clusters,{name=b..item[1],endpoint=11,write_only=true,suppress_optimistic_state=true,sender=z})end
I(h,{C.create_fingerprint("Signify Netherlands B.V.","LWM007")})j.attach_reporting_capabilities(o,{{1,"rpt-lgu"}})return{id="zcl.lights.philips_lwm007",registrations=o}
