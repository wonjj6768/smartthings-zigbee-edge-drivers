local f,g,j,v,p=require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.zcl.clusters",require"contracts.helpers.family",require"protocol.zcl"local i,y=v.definition_registry()local s,k=1,j.OnOff

local m,e,h,B,o,z=k.attributes.StartUpOnOff,"concertmirror08464.shadaDimmerPowerOnBehavior","concertmirror08464.shadaDimmerEffect",{off=0,on=1,toggle=2,previous=255},{[0]="off",[1]="on",[2]="toggle",[255]="previous"},{blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255}

local function r(c,A,a)
local w=B[a]if w==nil then return false end
if c:send(m:write(c,w):to_endpoint(s))==false then return false end
p.read_mapping(c,A)return true
end
local function d(b,n,x)
local C=b.zb_rx
if not C or b.mfg_code~=nil or C.address_header.profile.value~=260 then return false end
for _,l in ipairs(C.body.zcl_body.attr_records or{})do
if l.attr_id.value==n and l.data==b.typed_value
and l.data_type and l.data_type.value==x.ID then
return true
end
end
return false
end
local function q(a,_,b)
if d(b,0,g.Boolean)then return a end
end
local function u(a,_,b)
if d(b,m.ID,g.Enum8)then
return o[a]end
end
local function t(a,_,b)
if d(b,0,g.Uint8)and a<=254 then
return math.floor(a*100/254+0.5)end
end
y({profile="lights-shada-0190015",component_to_endpoint_map={main=s},magic_packet=false,auto_on_before_light_command=false,
runtime_start=function(c)
c:emit_event(f.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})
end,
capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",argument_name="button",mapping_name="shada_dimmer_toggle"},{capability_id=e,command_name="setPowerOnBehavior",argument_name="powerOnBehavior",mapping_name="shada_dimmer_power_on_behavior"},{capability_id=h,command_name="triggerEffect",argument_name="effect",mapping_name="shada_dimmer_effect"}},zcl_clusters={p.switch{endpoint=s,data_type=g.Boolean,from_device=q,minimum_interval=0,maximum_interval=65000,suppress_optimistic_state=true},p.level{endpoint=s,data_type=g.Uint8,from_device=t,minimum_interval=5,maximum_interval=65000,reportable_change=1,suppress_optimistic_state=true},p.cluster_attribute(k.ID,m.ID,{name="shada_dimmer_power_on_behavior",endpoint=s,data_type=g.Enum8,read_on_refresh=true,suppress_optimistic_state=true,sender=r,from_device=u,
emit=function(_,a)
return f.get_capability_definition(e,1).powerOnBehavior(a)
end
}),{name="shada_dimmer_toggle",cluster_id=k.ID,endpoint=s,write_only=true,
sender=function(c,_,a)
if a~="powerToggle"then return false end
return p.send_raw_cluster_command(c,k.ID,2,"",s)
end},
{name="shada_dimmer_effect",cluster_id=j.Identify.ID,endpoint=s,write_only=true,
sender=function(c,_,a)
local w=z[a]if w==nil then return false end
return p.send_raw_cluster_command(c,j.Identify.ID,64,string.char(w,0),s)
end}
}},{v.create_fingerprint("LED's LIGHT","0190015")})p.attach_reporting_capabilities(i,{{1,"rpt-zra"}})return{id="zcl.lights.shada_0190015",registrations=i}
