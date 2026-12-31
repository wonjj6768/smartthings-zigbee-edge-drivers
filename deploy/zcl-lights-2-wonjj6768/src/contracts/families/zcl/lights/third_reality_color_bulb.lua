local n,o,j,z,f,g=require"st.capabilities",require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"capabilities.events.all",require"contracts.helpers.family",require"protocol.zcl"local q,p=f.definition_registry()local k,c,i,h,G,A,v=1,768,142,454,"concertmirror08464.trColorBulb",{off=0,on=1,toggle=2,previous=255},{[0]="off",[1]="on",[2]="toggle",[255]="previous"}


local function m(a)
return math.floor(a+0.5)
end
local function F(b,_,a)
if type(a)~="string"then return false end
local x,y=a:match"^%s*(%d*%.?%d+)%s*,%s*(%d*%.?%d+)%s*$"x,y=tonumber(x),tonumber(y)if x==nil or y==nil or x>1 or y>1 then return false end
return g.send_raw_cluster_command(b,c,7,string.pack("<I2I2I2BB",m(x*65535),m(y*65535),0,0,0),k)
end
local function r(b,_,a)
if a=="colorloop"then
return g.send_raw_cluster_command(b,c,1,"\x01\x11\x00\x00",k)end
if a~="stop_colorloop"then return false end
local H=g.send_raw_cluster_command(b,c,1,"\x00\x01\x00\x00",k)if H~=false then
b.thread:call_with_delay(0.1,function()
local s=o.read_attribute(b,j.ClusterId(c),j.AttributeId(0))s.body.zcl_body.attr_ids[2]=j.AttributeId(8)b:send(s:to_endpoint(k))
end)
end
return H
end
local function l(suffix,J,e,w)
return{capability_id=G..suffix,command_name=J,mapping_name=e,argument_name=w}
end
local d={minimum=m(1000000/h),maximum=m(1000000/i)}local t={profile="lights-third-reality-color-bulb",component_to_endpoint_map={main=k},auto_on_before_light_command=false,color_temperature_range=d,
runtime_start=function(b)
b:emit_component_event({id="main"},n.colorTemperature.colorTemperatureRange{value=d,unit="K"})
end,
capability_commands={l("ColorXy","setColorXy","tr_color_bulb_xy","colorXy"),l("PowerOnBehavior","setPowerOnBehavior","tr_color_bulb_power_on","powerOnBehavior"),l("StartupCct","setStartupColorTemperature","tr_color_bulb_startup_cct","startupColorTemperature"),l("Effect","triggerEffect","tr_color_bulb_effect","effect")},zcl_clusters={g.switch{endpoint=k,configure_reporting=false},g.level{endpoint=k,configure_reporting=false},
g.color_temperature{endpoint=k,configure_reporting=false,to_device=function(a)
if type(a)~="number"or a<=0 then return nil end
return math.max(i,math.min(h,m(1000000/a)))
end},
g.color_hue{endpoint=k,configure_reporting=false},g.color_saturation{endpoint=k,configure_reporting=false},g.color{endpoint=k},g.cluster_attribute(c,16394,{endpoint=k,read_only=true,read_on_configure=true,data_type=j.Bitmap16}),g.cluster_attribute(c,16395,{endpoint=k,read_only=true,read_on_configure=true,data_type=j.Uint16}),g.cluster_attribute(c,16396,{endpoint=k,read_only=true,read_on_configure=true,data_type=j.Uint16}),g.cluster_attribute(6,16387,{name="tr_color_bulb_power_on",endpoint=k,data_type=j.Enum8,suppress_optimistic_state=true,emit=z.trColorBulbPowerOnBehavior(),
to_device=function(a)return A[a]end,
from_device=function(a)return v[a]end
}),g.cluster_attribute(c,16400,{name="tr_color_bulb_startup_cct",endpoint=k,data_type=j.Uint16,suppress_optimistic_state=true,emit=z.trColorBulbStartupCct(),
to_device=function(a)
if type(a)=="number"and a%1==0 and a>=i and a<=h then return a end
end,
from_device=function(a)
if a>=i and a<=h then return a end
end
}),{name="tr_color_bulb_xy",cluster_id=c,endpoint=k,write_only=true,sender=F},{name="tr_color_bulb_effect",cluster_id=c,endpoint=k,write_only=true,sender=r}}}local B=z.trColorBulbColorXy()for _,e in ipairs(g.color_xy{endpoint=k})do
if e.name~="color_mode"then
local E=e.from_device
e.from_device=function(a,b,C,D)
if a==65535 then return end
E(a,b,C,D)local x,y=b:get_field"_zcl_color_xy_1_color_x",b:get_field"_zcl_color_xy_1_color_y"if x~=nil and y~=nil then
local u=string.format("%.4f,%.4f",x/65535,y/65535)b:emit_component_event({id="main"},B(b,u))end
end
end
t.zcl_clusters[#t.zcl_clusters+1]=e
end
p(t,{f.create_fingerprint("Thirdreality","3RCB01057Z")})p(t,{f.create_fingerprint("Third Reality, Inc","3RCB01057Z"),f.create_fingerprint("Third Reality, Inc","3RCB02070Z"),f.create_fingerprint("Third Reality, Inc","3RCB1095Z"),f.create_fingerprint("Third Reality, Inc","3RCB1097Z"),f.create_fingerprint("Third Reality, Inc","3RCB1106Z")})return{id="zcl.lights.third_reality_color_bulb",registrations=q}
