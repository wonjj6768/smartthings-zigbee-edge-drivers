local e,j,b=require"contracts.helpers.family",require"contracts.helpers.aqara_next_lights",require"st.capabilities"local f,i=e.definition_registry()local h={
PowerBehavior=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fPowerBehavior"].powerBehavior(d and{value=a,unit=d}or a))
end,
StartupMired=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fStartupMired"].startupMired(d and{value=a,unit=d}or a))
end,
DimToWarm=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fDimToWarm"].dimToWarm(d and{value=a,unit=d}or a))
end,
FadeOn=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fFadeOn"].fadeOn(d and{value=a,unit=d}or a))
end,
FadeOff=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fFadeOff"].fadeOff(d and{value=a,unit=d}or a))
end,
MusicSync=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fMusicSync"].musicSync(d and{value=a,unit=d}or a))
end,
MusicEffect=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fMusicEffect"].musicEffect(d and{value=a,unit=d}or a))
end,
Sensitivity=function(c,a,d)
c:emit_component_event({id="main"},b["concertmirror08464.aqt1fSensitivity"].sensitivity(d and{value=a,unit=d}or a))
end
}local g=j.build{family="aqara_t1_floor_6207",profile="lights-aqara-t1-floor-6207",hs=false,floor=true,emitters=h,commands={{capability_id="momentary",command_name="push",mapping_name="identify",value=true},{capability_id="concertmirror08464.aqt1fPowerBehavior",command_name="setPowerBehavior",mapping_name="power_behavior",argument_name="powerBehavior"},{capability_id="concertmirror08464.aqt1fStartupMired",command_name="setStartupMired",mapping_name="startup_mired",argument_name="startupMired"},{capability_id="concertmirror08464.aqt1fStartupMired",command_name="usePrevious",mapping_name="startup_mired",value=65535},{capability_id="concertmirror08464.aqt1fDimToWarm",command_name="setDimToWarm",mapping_name="dim_to_warm",argument_name="dimToWarm"},{capability_id="concertmirror08464.aqt1fLevelMove",command_name="send",mapping_name="level_move",argument_name="amount"},{capability_id="concertmirror08464.aqt1fLevelStep",command_name="send",mapping_name="level_step",argument_name="amount"},{capability_id="concertmirror08464.aqt1fTempMove",command_name="send",mapping_name="temp_move",argument_name="amount"},{capability_id="concertmirror08464.aqt1fTempStep",command_name="send",mapping_name="temp_step",argument_name="amount"},{capability_id="concertmirror08464.aqt1fFadeOn",command_name="setFadeOn",mapping_name="fadeOn",argument_name="fadeOn"},{capability_id="concertmirror08464.aqt1fFadeOff",command_name="setFadeOff",mapping_name="fadeOff",argument_name="fadeOff"},{capability_id="concertmirror08464.aqt1fMusicSync",command_name="setMusicSync",mapping_name="musicSync",argument_name="musicSync"},{capability_id="concertmirror08464.aqt1fMusicEffect",command_name="setMusicEffect",mapping_name="musicEffect",argument_name="musicEffect"},{capability_id="concertmirror08464.aqt1fSensitivity",command_name="setSensitivity",mapping_name="sensitivity",argument_name="sensitivity"},{capability_id="concertmirror08464.aqt1fScene",command_name="recallScene",mapping_name="scene",argument_name="scene"},{capability_id="concertmirror08464.aqt1fCustomScene",command_name="send",mapping_name="custom_scene",argument_name="payload"},{capability_id="concertmirror08464.aqt1fCustomEffect",command_name="send",mapping_name="custom_effect",argument_name="payload"},{capability_id="concertmirror08464.aqt1fSegments",command_name="send",mapping_name="segments",argument_name="payload"}}}g.package_group="aqara-next-lights"i(g,{e.create_fingerprint("Aqara","lumi.models.4447_6207")})return{id="zcl.lights.aqara_t1_floor_6207",registrations=f}
