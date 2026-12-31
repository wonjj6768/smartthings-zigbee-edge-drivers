local g,j,f,e,a,d=require"contracts.helpers.family",require"protocol.zcl",require"st.capabilities",6,1,"statelessPowerToggleButton"
local b,h=g.definition_registry()h({profile="switches-zbeacon-ts0721",magic_packet=false,initial_custom_state_query=false,zcl_clusters={j.switch{endpoint=a,component="main",minimum_interval=0,maximum_interval=65000,read_on_configure=true,suppress_optimistic_state=true}},capability_commands={{capability_id=d,command_name="setButton",argument_name="button",mapping_name="zbeacon_ts0721_toggle"}},protocol_writers={
zbeacon_ts0721_toggle=function(c,k,i)
return k=="powerToggle"and(i.component or"main")=="main"and c:supports_server_cluster(e,a)and j.send_raw_cluster_command(c,e,2,"",a)
end
},
runtime_start=function(c)
if c:supports_server_cluster(e,a)then
c:emit_component_event({id="main"},f.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end
},{g.create_fingerprint("Zbeacon","TS0721")})j.attach_reporting_capabilities(b,{{1,"rpt-tvy"}})return{id="zcl.switches.zbeacon_ts0721",registrations=b}
