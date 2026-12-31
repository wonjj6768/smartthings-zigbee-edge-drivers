local m,i,w,j,t,u,l=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.capabilities",require"st.zigbee.zcl.clusters".OnOff,require"st.zigbee.data_types",require"st.zigbee.device_management"
local e,n=m.definition_registry()local c,f,q,h=2,"statelessPowerToggleButton","switches-aurora-au-a1zbr16a",{metering_kind="demand"}

local function a(r)
return{endpoint=c,scale=1,use_reported_unity_scaler=true,minimum_interval=10,maximum_interval=65000,physical_reportable_change=r,read_on_configure=true,poll_interval=0}
end
local d,g=a(0.005),w.power()d.name="aurora_metering_demand"d.data_type=u.Int24
d.read_only=true
d.emit=g
d.metering_kind="energy"
d.from_device=function(_,b,k)
return i.scale_mapping_value(b,nil,k.raw_value,h,k)
end
n({profile=q,component_to_endpoint_map={main=c},protocol_writers={
aurora_toggle=function(b,v,p)
if v~="powerToggle"or(p.component or"main")~="main"or not b:supports_server_cluster(6,c)then return false end
b:send(t.server.commands.Toggle(b):to_endpoint(c))return true
end
},capability_commands={{capability_id=f,command_name="setButton",argument_name="button",mapping_name="aurora_toggle"}},
runtime_start=function(b)
if b:supports_server_cluster(6,c)then
b:emit_component_event({id="main"},j.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end,
zcl_clusters={i.switch{endpoint=c,minimum_interval=0,maximum_interval=65000,read_on_configure=true,suppress_optimistic_state=true},i.power(a(5)),i.current(a(0.05)),i.voltage(a(5)),i.energy(a(0.1)),i.cluster_attribute(1794,1024,d)},
configure=function(s,b)
for _,o in ipairs{6,2820,1794}do
b:send(l.build_bind_request(b,o,s.environment_info.hub_zigbee_eui,c))end
end
},{m.create_fingerprint("Aurora","Smart16ARelay51AU")})i.attach_reporting_capabilities(e,{{1,"rpt-sez",{zr070204002="Power",zr0b04050b2="PowerTwo"}}})return{id="zcl.switches.aurora_au_a1zbr16a",registrations=e}
