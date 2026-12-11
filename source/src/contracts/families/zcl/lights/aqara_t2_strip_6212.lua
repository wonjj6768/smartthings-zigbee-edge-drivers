-- Aqara Phase2 source; package registration is merged by the parent integrator.
local device_helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.aqara_next_lights"
local capabilities = require "st.capabilities"
local definitions, register = device_helpers.definition_registry()
local emitters = {
  PowerBehavior=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt2sPowerBehavior"].powerBehavior(
      unit and {value=value,unit=unit} or value))
  end,
  StartupMired=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt2sStartupMired"].startupMired(
      unit and {value=value,unit=unit} or value))
  end,
  DimToWarm=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt2sDimToWarm"].dimToWarm(
      unit and {value=value,unit=unit} or value))
  end,
}
local family = runtime.build({
  family="aqara_t2_strip_6212",profile="lights-aqara-t2-strip-6212",hs=true,
  floor=false,emitters=emitters,commands={
    {capability_id="momentary",command_name="push",mapping_name="identify",value=true},
    {capability_id="concertmirror08464.aqt2sPowerBehavior",command_name="setPowerBehavior",mapping_name="power_behavior",argument_name="powerBehavior"},
    {capability_id="concertmirror08464.aqt2sStartupMired",command_name="setStartupMired",mapping_name="startup_mired",argument_name="startupMired"},
    {capability_id="concertmirror08464.aqt2sStartupMired",command_name="usePrevious",mapping_name="startup_mired",value=65535},
    {capability_id="concertmirror08464.aqt2sDimToWarm",command_name="setDimToWarm",mapping_name="dim_to_warm",argument_name="dimToWarm"},
    {capability_id="concertmirror08464.aqt2sLevelMove",command_name="send",mapping_name="level_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sLevelStep",command_name="send",mapping_name="level_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sTempMove",command_name="send",mapping_name="temp_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sTempStep",command_name="send",mapping_name="temp_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sHueMove",command_name="send",mapping_name="hue_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sHueStep",command_name="send",mapping_name="hue_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sSatMove",command_name="send",mapping_name="sat_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sSatStep",command_name="send",mapping_name="sat_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2sEffect",command_name="runEffect",mapping_name="generic_effect",argument_name="effect"},
  },
})
family.package_group = "aqara-next-lights"
register(family,{device_helpers.create_fingerprint("Aqara","lumi.models.4447_6212")})
return {id="zcl.lights.aqara_t2_strip_6212",registrations=definitions,}
