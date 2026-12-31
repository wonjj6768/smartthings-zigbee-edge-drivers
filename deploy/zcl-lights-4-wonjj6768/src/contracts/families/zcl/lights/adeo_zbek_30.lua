local t,o,d,w,H,f=require"st.capabilities",require"st.zigbee.cluster_base",require"st.zigbee.data_types",require"capabilities.events.all",require"contracts.helpers.family",require"protocol.zcl"local A,L=H.definition_registry()local j,C,g,q,p,Q,s,N,K,D=1,8,768,153,370,"concertmirror08464.adeoZbek30","adeo_zbek_30_level_options",{blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255},{off=0,on=1,toggle=2,previous=255},{[0]="off",[1]="on",[2]="toggle",[255]="previous"}


local function i(a)
return math.floor(a+0.5)
end
local function e(a,Y,X)
return type(a)=="number"and a>=Y and a<=X
end
local function z(a)
return math.max(q,math.min(p,a))
end
local function r(c)
return math.max(0,math.min(65535,i(c.transition_time or 0)))
end
local function M(b,_,a,c)
if not e(a,0,100)then return false end
return f.send_raw_cluster_command(b,g,64,string.pack("<I2BI2BB",i(a*65535/100),0,r(c),0,0),j)
end
local function F(b,_,a,c)
if type(a)~="table"or not e(a.hue,0,100)or not e(a.saturation,0,100)then return false end
return f.send_raw_cluster_command(b,g,67,string.pack("<I2BI2BB",i(a.hue*65535/100),i(a.saturation*254/100),r(c),0,0),j)
end
local function P(b,_,a,c)
if type(a)~="string"or #a>256 then return false end
local x,y=a:match"^%s*(%d*%.?%d+)%s*,%s*(%d*%.?%d+)%s*$"x,y=tonumber(x),tonumber(y)if not e(x,0,1)or not e(y,0,1)then return false end
return f.send_raw_cluster_command(b,g,7,string.pack("<I2I2I2BB",i(x*65535),i(y*65535),r(c),0,0),j)
end
local function B(b,_,a)
local G=N[a]if G~=nil then
return f.send_raw_cluster_command(b,3,64,string.char(G,0),j)end
if a=="colorloop"then
return f.send_raw_cluster_command(b,g,1,string.char(1,17,0,0),j)end
if a~="stop_colorloop"then return false end
local R=f.send_raw_cluster_command(b,g,1,string.char(0,1,0,0),j)if R~=false then
b.thread:call_with_delay(0.1,function()
local l=o.read_attribute(b,d.ClusterId(g),d.AttributeId(0))l.body.zcl_body.attr_ids[2]=d.AttributeId(8)b:send(l:to_endpoint(j))
end)
end
return R
end
local function v(h,b)
h=type(h)=="table"and h.value or h
b:set_field(s,h)return h&2~=0 and"on"or"off"
end
local function u(b,_,a)
if a~="on"and a~="off"then return false end
local h=((b:get_field(s)or 0)&1)|(a=="on"and 2 or 0)local l=o.write_attribute(b,d.ClusterId(C),d.AttributeId(15),d.Bitmap8(h))b:send(l:to_endpoint(j))f.read_attribute(b,C,15,j)return true
end
local function n(suffix,U,k,I,a)
return{capability_id=Q..suffix,command_name=U,mapping_name=k,argument_name=I,value=a}
end
local m={minimum=i(1000000/p),maximum=i(1000000/q)}local J={profile="lights-adeo-zbek-30",component_to_endpoint_map={main=j},auto_on_before_light_command=false,color_temperature_range=m,
configure=function(_,b)
f.read_attribute(b,g,16394,j)local l=o.read_attribute(b,d.ClusterId(g),d.AttributeId(16395))l.body.zcl_body.attr_ids[2]=d.AttributeId(16396)b:send(l:to_endpoint(j))
end,
runtime_start=function(b)
b:emit_component_event({id="main"},t.colorTemperature.colorTemperatureRange{value=m,unit="K"})b:emit_component_event({id="main"},t.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})
end,
capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",mapping_name="adeo_toggle",argument_name="button"},n("PowerOnBehavior","setPowerOnBehavior","adeo_power_on","powerOnBehavior"),n("StartupCct","setStartupColorTemperature","adeo_startup_cct","startupColorTemperature"),n("StartupCct","usePreviousColorTemperature","adeo_startup_cct",nil,"previous"),n("DimToWarm","setDimToWarm","adeo_dim_to_warm","dimToWarm"),n("ColorXy","setColorXy","adeo_color_xy","colorXy"),n("Effect","triggerEffect","adeo_effect","effect")},zcl_clusters={f.switch{endpoint=j,configure_reporting=false},
f.level{endpoint=j,configure_reporting=false,to_device=function(a)
local h=i(a*254/100)return h==1 and 2 or h
end},
f.color_temperature{endpoint=j,configure_reporting=false,to_device=function(a)
if type(a)~="number"or a<=0 then return nil end
return z(i(1000000/a))
end},
f.color_hue("adeo_current_hue",{endpoint=j,configure_reporting=false,read_only=true}),f.color_saturation{endpoint=j,configure_reporting=false},f.color{endpoint=j,sender=F},f.cluster_attribute(g,16384,{name="color_hue",endpoint=j,sender=M,data_type=d.Uint16,
emit=w.color_hue(),from_device=function(h)return i(h*100/65535)end
}),f.cluster_attribute(6,16387,{name="adeo_power_on",endpoint=j,data_type=d.Enum8,suppress_optimistic_state=true,emit=w.adeoZbek30PowerOnBehavior(),
to_device=function(a)return K[a]end,
from_device=function(h)return D[h]end
}),f.cluster_attribute(g,16400,{name="adeo_startup_cct",endpoint=j,data_type=d.Uint16,suppress_optimistic_state=true,emit=w.adeoZbek30StartupCct(),
to_device=function(a)
if a=="previous"then return 65535 end
if e(a,q,p)and a%1==0 then return a end
end,
from_device=function(h)
if h==65535 or e(h,q,p)then return h end
end
}),f.cluster_attribute(C,15,{name="adeo_dim_to_warm",endpoint=j,data_type=d.Bitmap8,suppress_optimistic_state=true,emit=w.adeoZbek30DimToWarm(),from_device=v,sender=u}),{name="adeo_toggle",cluster_id=6,endpoint=j,write_only=true,
sender=function(b,_,a)
if a~="powerToggle"then return false end
return f.send_raw_cluster_command(b,6,2,"",j)
end},
{name="adeo_color_xy",cluster_id=g,endpoint=j,write_only=true,sender=P},{name="adeo_effect",cluster_id=3,endpoint=j,write_only=true,sender=B}}}local E=w.adeoZbek30ColorXy()for _,k in ipairs(f.color_xy{endpoint=j})do
local O=k.from_device
if k.name=="color_x"or k.name=="color_y"then
k.from_device=function(a,b,c,S)
O(a,b,c,S)local x,y=b:get_field"_zcl_color_xy_1_color_x",b:get_field"_zcl_color_xy_1_color_y"if x~=nil and y~=nil then
b:emit_component_event({id="main"},E(b,string.format("%.4f,%.4f",x/65535,y/65535)))end
end
end
J.zcl_clusters[#J.zcl_clusters+1]=k
end
L(J,{H.create_fingerprint("Adeo","ZBEK-30")})return{id="zcl.lights.adeo_zbek_30",registrations=A}
