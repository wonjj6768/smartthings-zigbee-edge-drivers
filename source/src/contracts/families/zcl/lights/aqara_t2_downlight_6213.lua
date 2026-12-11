-- Aqara Phase2 source; package registration is merged by the parent integrator.
local device_helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.aqara_next_lights"
local capabilities = require "st.capabilities"
local definitions, register = device_helpers.definition_registry()
local emitters = {
  PowerBehavior=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt2dPowerBehavior"].powerBehavior(
      unit and {value=value,unit=unit} or value))
  end,
  StartupMired=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt2dStartupMired"].startupMired(
      unit and {value=value,unit=unit} or value))
  end,
  DimToWarm=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt2dDimToWarm"].dimToWarm(
      unit and {value=value,unit=unit} or value))
  end,
}
local family = runtime.build({
  family="aqara_t2_downlight_6213",profile="lights-aqara-t2-downlight-6213",hs=true,
  floor=false,emitters=emitters,commands={
    {capability_id="momentary",command_name="push",mapping_name="identify",value=true},
    {capability_id="concertmirror08464.aqt2dPowerBehavior",command_name="setPowerBehavior",mapping_name="power_behavior",argument_name="powerBehavior"},
    {capability_id="concertmirror08464.aqt2dStartupMired",command_name="setStartupMired",mapping_name="startup_mired",argument_name="startupMired"},
    {capability_id="concertmirror08464.aqt2dStartupMired",command_name="usePrevious",mapping_name="startup_mired",value=65535},
    {capability_id="concertmirror08464.aqt2dDimToWarm",command_name="setDimToWarm",mapping_name="dim_to_warm",argument_name="dimToWarm"},
    {capability_id="concertmirror08464.aqt2dLevelMove",command_name="send",mapping_name="level_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dLevelStep",command_name="send",mapping_name="level_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dTempMove",command_name="send",mapping_name="temp_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dTempStep",command_name="send",mapping_name="temp_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dHueMove",command_name="send",mapping_name="hue_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dHueStep",command_name="send",mapping_name="hue_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dSatMove",command_name="send",mapping_name="sat_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dSatStep",command_name="send",mapping_name="sat_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt2dEffect",command_name="runEffect",mapping_name="generic_effect",argument_name="effect"},
  },
})
family.package_group = "aqara-next-lights"
register(family,{device_helpers.create_fingerprint("Aqara","lumi.models.4447_6213")})
return {id="zcl.lights.aqara_t2_downlight_6213",registrations=definitions,}
