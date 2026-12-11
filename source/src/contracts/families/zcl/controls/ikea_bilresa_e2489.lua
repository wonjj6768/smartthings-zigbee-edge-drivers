-- Independent pinned family contract; validation evidence is kept in analysis.
local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"
local runtime = require "contracts.helpers.ikea_bilresa_runtime"
local definitions,register = family.definition_registry()
local contract = {model="09B9",button_values={"pushed","double","held"},builders={
    battery_percent=runtime.event("concertmirror08464.ikeaBilresaButtonsBatteryPercent", "batteryPercent"),
    action=runtime.event("concertmirror08464.ikeaBilresaButtonsAction", "action"),
    group=runtime.event("concertmirror08464.ikeaBilresaButtonsGroup", "group"),
    level=runtime.event("concertmirror08464.ikeaBilresaButtonsLevel", "level"),
    transition=runtime.event("concertmirror08464.ikeaBilresaButtonsTransition", "transition"),
    rate=runtime.event("concertmirror08464.ikeaBilresaButtonsRate", "rate"),
    step=runtime.event("concertmirror08464.ikeaBilresaButtonsStep", "step"),
}}
local definition={
    profile="buttons-ikea-bilresa-e2489",magic_packet=false,initial_custom_state_query=false,
    query_on_announce=false,zcl_clusters=runtime.mappings("ikea_bilresa_e2489"),
    component_to_endpoint=function() return 1 end,
    endpoint_to_component=function(_,ep) if ep==1 then return "main" end end,
    runtime_start=function(device) runtime.start(device,contract) end,
    zigbee_message_handler=function(device,rx) return runtime.message(device,contract,rx) end,
    configure=runtime.configure,parent_refresh=runtime.refresh,
    capability_commands={
        {capability_id="concertmirror08464.ikeaBilresaButtonsIdentify",command_name="identify",
            mapping_name="ikea_bilresa_e2489_identify",value=3},
        {capability_id="concertmirror08464.ikeaBilresaButtonsIdentify",command_name="setIdentifyTime",
            mapping_name="ikea_bilresa_e2489_identify",argument_name="identifyTime"},
    },
}
register(definition,{family.create_fingerprint("IKEA of Sweden","09B9")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-ziq"},
})
-- ZCL REPORTING CAPABILITIES END

return {id="zcl.controls.ikea_bilresa_e2489",registrations=definitions,}
