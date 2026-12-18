-- MINI-ZB2GS-L WITHOUT neutral. Independent family, not a neutral alias.
-- No inching/network/turbo/stepper. Listing metadata is not a launch date.
local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.sonoff_duo_draft"
local definitions, register = helpers.definition_registry()
local STARTUP = {off=0,on=1,toggle=2,previous=255}
local TRIGGER = {edge=0,pulse=1,["following(off)"]=2,["following(on)"]=130}
local ENABLED = {disabled=0,enabled=1}
local spec = {
  model="MINI-ZB2GS-L",prefix="sdl",profile="switches-sonoff-mini-zb2gs-l-base",
  minimum_firmware={1,0,5},
  settings={
    {id="concertmirror08464.sdlStartupOne",attribute_name="startup",command="setStartup",argument="startup",mapping="sdl_startup_one",kind="enum",cluster=6,attribute=0x4003,datatype=0x30,endpoint=1,component="main",lookup=STARTUP},
    {id="concertmirror08464.sdlStartupTwo",attribute_name="startup",command="setStartup",argument="startup",mapping="sdl_startup_two",kind="enum",cluster=6,attribute=0x4003,datatype=0x30,endpoint=2,component="switchTwo",lookup=STARTUP},
    {id="concertmirror08464.sdlTriggerOne",attribute_name="trigger",command="setTrigger",argument="trigger",mapping="sdl_trigger_one",kind="enum",cluster=0xfc11,attribute=0x0016,datatype=0x20,endpoint=1,component="main",lookup=TRIGGER},
    {id="concertmirror08464.sdlTriggerTwo",attribute_name="trigger",command="setTrigger",argument="trigger",mapping="sdl_trigger_two",kind="enum",cluster=0xfc11,attribute=0x0016,datatype=0x20,endpoint=2,component="switchTwo",lookup=TRIGGER},
    {id="concertmirror08464.sdlDelayStateOne",attribute_name="delayState",command="setDelayState",argument="delayState",mapping="sdl_delay_state_one",kind="enum",cluster=0xfc11,attribute=0x0014,datatype=0x10,endpoint=1,component="main",lookup=ENABLED},
    {id="concertmirror08464.sdlDelayStateTwo",attribute_name="delayState",command="setDelayState",argument="delayState",mapping="sdl_delay_state_two",kind="enum",cluster=0xfc11,attribute=0x0014,datatype=0x10,endpoint=2,component="switchTwo",lookup=ENABLED},
    {id="concertmirror08464.sdlDelayTimeOne",attribute_name="delayTime",command="setDelayTime",argument="delayTime",mapping="sdl_delay_time_one",kind="number",cluster=0xfc11,attribute=0x0015,datatype=0x21,endpoint=1,component="main",unit="s"},
    {id="concertmirror08464.sdlDelayTimeTwo",attribute_name="delayTime",command="setDelayTime",argument="delayTime",mapping="sdl_delay_time_two",kind="number",cluster=0xfc11,attribute=0x0015,datatype=0x21,endpoint=2,component="switchTwo",unit="s"},
    {id="concertmirror08464.sdlDetachOne",attribute_name="detach",command="setDetach",argument="detach",mapping="sdl_detach_one",kind="detach",cluster=0xfc11,attribute=0x0019,datatype=0x18,endpoint=1,component="main",bit=0,lookup=ENABLED},
    {id="concertmirror08464.sdlDetachTwo",attribute_name="detach",command="setDetach",argument="detach",mapping="sdl_detach_two",kind="detach",cluster=0xfc11,attribute=0x0019,datatype=0x18,endpoint=1,component="switchTwo",bit=1,lookup=ENABLED},
  },
  actions={
    {id="concertmirror08464.sdlActionOne",component="main",mapping="sdl_action_one"},
    {id="concertmirror08464.sdlActionTwo",component="switchTwo",mapping="sdl_action_two"},
  },
}
local entry = runtime.build(spec)
-- Owner/package placement is intentionally absent until parent measurement.
register(entry,{helpers.create_fingerprint("SONOFF","MINI-ZB2GS-L")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-mhu", {zr000600001 = "Switch", zr000600002 = "SwitchTwo"}},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.switches.sonoff_mini_zb2gs_l", registrations = definitions, }
