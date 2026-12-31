local s,i,B,m,d,f=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.zcl.clusters"local e,u=s.definition_registry()local c,g=1,f.OnOff

local o,k,j=g.attributes.StartUpOnOff,{off=0,on=1,toggle=2,previous=255},{[0]="off",[1]="on",[2]="toggle",[255]="previous"}

local function l(a,x,h)
local A=k[h]if A==nil then return false end
if a:send(o:write(a,A):to_endpoint(c))==false then return false end
i.read_mapping(a,x)return true
end
local function n(h,_,p)
local v=p.typed_value
if p.mfg_code==nil and(v==nil or v.ID==d.Enum8.ID)then
return j[h]end
end
local function b(t,y)
return{endpoint=c,component="main",data_type=t,scale=1,use_reported_unity_scaler=true,read_only=true,read_on_configure=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,physical_reportable_change=y}
end
u({profile="plugs-innr-osp240",magic_packet=false,capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",argument_name="button",mapping_name="innr_osp240_toggle"}},protocol_writers={
innr_osp240_toggle=function(a,h,w)
if h~="powerToggle"or(w.component or"main")~="main"or not a:supports_server_cluster(g.ID,c)then return false end
local q=g.server.commands.Toggle(a):to_endpoint(c)q.body.zcl_header.frame_ctrl:set_disable_default_response()return a:send(q)~=false
end
},
runtime_start=function(a)
a:emit_component_event({id="main"},m.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})
end,
zcl_clusters={i.switch{endpoint=c,component="main",data_type=d.Boolean,read_on_configure=true,minimum_interval=0,maximum_interval=65000,suppress_optimistic_state=true},i.cluster_attribute(g.ID,o.ID,{name="innr_osp240_power_on_behavior",endpoint=c,component="main",data_type=d.Enum8,read_on_configure=true,read_on_refresh=true,configure_reporting=false,suppress_optimistic_state=true,sender=l,from_device=n,emit=B.innrOsp240PowerOnBehavior()}),i.power(b(d.Int16,5)),i.voltage(b(d.Uint16,5)),i.current(b(d.Uint16,0.05)),i.energy(b(d.Uint48,0.1))},
configure=function(z,a)
for _,r in ipairs{f.ElectricalMeasurement.ID,f.SimpleMetering.ID}do
i.bind_cluster(a,r,z.environment_info.hub_zigbee_eui,c)end
end
},{s.create_fingerprint("innr","OSP 240")})i.attach_reporting_capabilities(e,{{1,"rpt-oov"}})return{id="zcl.plugs.innr_osp240",registrations=e}
