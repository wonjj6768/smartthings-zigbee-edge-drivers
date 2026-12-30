local f,p,a,j=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.data_types"local i,m=a.definition_registry()local e,d={[0]="off",[1]="on",[2]="toggle",[255]="previous"},{off=0,on=1,toggle=2,previous=255}
local function k(h,_,b,c)
if type(b)~="number"or b~=b then return false end
local n=h:get_latest_state(c.component_id or"main","switch","switch")if n=="off"and b>0 and c.transition_time==nil then
return f.send_raw_cluster_command(h,f.CLUSTER_ON_OFF,0,"",c.endpoint)end
local g=math.max(0,math.min(254,math.floor(b*255/100+0.5)))if n=="off"then
g=0
elseif g==0 then
g=1
end
local l=math.max(0,math.min(65535,math.floor(tonumber(c.transition_time)or 0)))local o=string.pack("<BI2BB",g,l,0,0)return f.send_raw_cluster_command(h,f.CLUSTER_LEVEL_CONTROL,0,o,c.endpoint)
end
m({profile="lights-freelux-frx104",zcl_clusters={f.switch{configure_reporting=false},f.level{configure_reporting=false,sender=k},f.cluster_attribute(f.CLUSTER_ON_OFF,16387,{name="freelux_frx104_power_on_behavior",data_type=j.Enum8,suppress_optimistic_state=true,
from_device=function(b)return e[b]end,
to_device=function(b)return d[b]end,
emit=p.freeluxFrx104PowerBehavior()})}},{a.create_fingerprint("Freelux","Smart Dimmer"),a.create_fingerprint("Freelux","Smart Dimmer\x00\x00")})return{id="zcl.lights.freelux_frx104",registrations=i}
