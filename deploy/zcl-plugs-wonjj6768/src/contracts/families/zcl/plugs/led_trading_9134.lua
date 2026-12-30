local j,p,g,n,k=require"contracts.helpers.family",require"protocol.zcl",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.zcl.clusters".OnOff
local e,l=j.definition_registry()local f,b,h={"main","switch2","switch3","switch4","usb"},{},{}for a,c in ipairs(f)do
b[c]=a
h[a]=p.switch{endpoint=a,component=c,data_type=n.Boolean,minimum_interval=0,maximum_interval=65000,read_on_configure=true,suppress_optimistic_state=true}end
l({profile="plugs-led-trading-9134",magic_packet=false,zcl_clusters=h,capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",argument_name="button",mapping_name="led_trading_9134_toggle"}},protocol_writers={
led_trading_9134_toggle=function(d,o,m)
local a=b[m.component or"main"]if o~="powerToggle"or not a or not d:supports_server_cluster(k.ID,a)then
return false
end
local i=k.server.commands.Toggle(d):to_endpoint(a)i.body.zcl_header.frame_ctrl:set_disable_default_response()return d:send(i)~=false
end
},
runtime_start=function(d)
for _,c in ipairs(f)do
d:emit_component_event({id=c},g.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})end
end
},{j.create_fingerprint("Sunricher","HK-LN-SOCKET-EU-5")})p.attach_reporting_capabilities(e,{{1,"rpt-hml",{zr000600001="Switch",zr000600002="SwitchTwo",zr000600003="SwitchThree",zr000600004="SwitchFour",zr000600005="SwitchFive"}}})return{id="zcl.plugs.led_trading_9134",registrations=e}
