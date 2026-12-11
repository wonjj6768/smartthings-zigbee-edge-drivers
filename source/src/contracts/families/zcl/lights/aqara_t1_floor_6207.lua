-- Aqara Phase2 source; package registration is merged by the parent integrator.
local device_helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.aqara_next_lights"
local capabilities = require "st.capabilities"
local definitions, register = device_helpers.definition_registry()
local emitters = {
  PowerBehavior=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fPowerBehavior"].powerBehavior(
      unit and {value=value,unit=unit} or value))
  end,
  StartupMired=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fStartupMired"].startupMired(
      unit and {value=value,unit=unit} or value))
  end,
  DimToWarm=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fDimToWarm"].dimToWarm(
      unit and {value=value,unit=unit} or value))
  end,
  FadeOn=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fFadeOn"].fadeOn(
      unit and {value=value,unit=unit} or value))
  end,
  FadeOff=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fFadeOff"].fadeOff(
      unit and {value=value,unit=unit} or value))
  end,
  MusicSync=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fMusicSync"].musicSync(
      unit and {value=value,unit=unit} or value))
  end,
  MusicEffect=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fMusicEffect"].musicEffect(
      unit and {value=value,unit=unit} or value))
  end,
  Sensitivity=function(device,value,unit)
    device:emit_component_event({id="main"},capabilities["concertmirror08464.aqt1fSensitivity"].sensitivity(
      unit and {value=value,unit=unit} or value))
  end,
}
local family = runtime.build({
  family="aqara_t1_floor_6207",profile="lights-aqara-t1-floor-6207",hs=false,
  floor=true,emitters=emitters,commands={
    {capability_id="momentary",command_name="push",mapping_name="identify",value=true},
    {capability_id="concertmirror08464.aqt1fPowerBehavior",command_name="setPowerBehavior",mapping_name="power_behavior",argument_name="powerBehavior"},
    {capability_id="concertmirror08464.aqt1fStartupMired",command_name="setStartupMired",mapping_name="startup_mired",argument_name="startupMired"},
    {capability_id="concertmirror08464.aqt1fStartupMired",command_name="usePrevious",mapping_name="startup_mired",value=65535},
    {capability_id="concertmirror08464.aqt1fDimToWarm",command_name="setDimToWarm",mapping_name="dim_to_warm",argument_name="dimToWarm"},
    {capability_id="concertmirror08464.aqt1fLevelMove",command_name="send",mapping_name="level_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt1fLevelStep",command_name="send",mapping_name="level_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt1fTempMove",command_name="send",mapping_name="temp_move",argument_name="amount"},
    {capability_id="concertmirror08464.aqt1fTempStep",command_name="send",mapping_name="temp_step",argument_name="amount"},
    {capability_id="concertmirror08464.aqt1fFadeOn",command_name="setFadeOn",mapping_name="fadeOn",argument_name="fadeOn"},
    {capability_id="concertmirror08464.aqt1fFadeOff",command_name="setFadeOff",mapping_name="fadeOff",argument_name="fadeOff"},
    {capability_id="concertmirror08464.aqt1fMusicSync",command_name="setMusicSync",mapping_name="musicSync",argument_name="musicSync"},
    {capability_id="concertmirror08464.aqt1fMusicEffect",command_name="setMusicEffect",mapping_name="musicEffect",argument_name="musicEffect"},
    {capability_id="concertmirror08464.aqt1fSensitivity",command_name="setSensitivity",mapping_name="sensitivity",argument_name="sensitivity"},
    {capability_id="concertmirror08464.aqt1fScene",command_name="recallScene",mapping_name="scene",argument_name="scene"},
    {capability_id="concertmirror08464.aqt1fCustomScene",command_name="send",mapping_name="custom_scene",argument_name="payload"},
    {capability_id="concertmirror08464.aqt1fCustomEffect",command_name="send",mapping_name="custom_effect",argument_name="payload"},
    {capability_id="concertmirror08464.aqt1fSegments",command_name="send",mapping_name="segments",argument_name="payload"},
  },
})
family.package_group = "aqara-next-lights"
register(family,{device_helpers.create_fingerprint("Aqara","lumi.models.4447_6207")})
return {id="zcl.lights.aqara_t1_floor_6207",registrations=definitions,}
