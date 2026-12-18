-- MINI-ZB2GS WITH neutral. Complete isolated candidate, not in Source/catalog.
-- Product announcement/release unknown; official listing publication2025 only.
local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.sonoff_duo_draft"
local pending_items = require "contracts.helpers.sonoff_duo_pending_items"
local definitions, register = helpers.definition_registry()
local STARTUP = {off=0,on=1,toggle=2,previous=255}
local TRIGGER = {edge=0,pulse=1,["following(off)"]=2,["following(on)"]=130}
local ENABLED = {disabled=0,enabled=1}
local spec = {
  model="MINI-ZB2GS",prefix="sdn",profile="switches-sonoff-mini-zb2gs-base",
  minimum_firmware={1,1,2},
  -- Generic binary configuration in the pin probes both supporting FC11 EPs.
  -- EP1 remains authoritative for the unqualified LED/radio states.
  configure_extra_reads={{0xfc11,0x0001,2},{0xfc11,0x0012,2}},
  settings={
    {id="concertmirror08464.sdnStartupOne",attribute_name="startup",command="setStartup",argument="startup",mapping="sdn_startup_one",kind="enum",cluster=6,attribute=0x4003,datatype=0x30,endpoint=1,component="main",lookup=STARTUP},
    {id="concertmirror08464.sdnStartupTwo",attribute_name="startup",command="setStartup",argument="startup",mapping="sdn_startup_two",kind="enum",cluster=6,attribute=0x4003,datatype=0x30,endpoint=2,component="switchTwo",lookup=STARTUP},
    {id="concertmirror08464.sdnTriggerOne",attribute_name="trigger",command="setTrigger",argument="trigger",mapping="sdn_trigger_one",kind="enum",cluster=0xfc11,attribute=0x0016,datatype=0x20,endpoint=1,component="main",lookup=TRIGGER},
    {id="concertmirror08464.sdnTriggerTwo",attribute_name="trigger",command="setTrigger",argument="trigger",mapping="sdn_trigger_two",kind="enum",cluster=0xfc11,attribute=0x0016,datatype=0x20,endpoint=2,component="switchTwo",lookup=TRIGGER},
    {id="concertmirror08464.sdnDelayStateOne",attribute_name="delayState",command="setDelayState",argument="delayState",mapping="sdn_delay_state_one",kind="enum",cluster=0xfc11,attribute=0x0014,datatype=0x10,endpoint=1,component="main",lookup=ENABLED},
    {id="concertmirror08464.sdnDelayStateTwo",attribute_name="delayState",command="setDelayState",argument="delayState",mapping="sdn_delay_state_two",kind="enum",cluster=0xfc11,attribute=0x0014,datatype=0x10,endpoint=2,component="switchTwo",lookup=ENABLED},
    {id="concertmirror08464.sdnDelayTimeOne",attribute_name="delayTime",command="setDelayTime",argument="delayTime",mapping="sdn_delay_time_one",kind="number",cluster=0xfc11,attribute=0x0015,datatype=0x21,endpoint=1,component="main",unit="s"},
    {id="concertmirror08464.sdnDelayTimeTwo",attribute_name="delayTime",command="setDelayTime",argument="delayTime",mapping="sdn_delay_time_two",kind="number",cluster=0xfc11,attribute=0x0015,datatype=0x21,endpoint=2,component="switchTwo",unit="s"},
    {id="concertmirror08464.sdnDetachOne",attribute_name="detach",command="setDetach",argument="detach",mapping="sdn_detach_one",kind="detach",cluster=0xfc11,attribute=0x0019,datatype=0x18,endpoint=1,component="main",bit=0,lookup=ENABLED},
    {id="concertmirror08464.sdnDetachTwo",attribute_name="detach",command="setDetach",argument="detach",mapping="sdn_detach_two",kind="detach",cluster=0xfc11,attribute=0x0019,datatype=0x18,endpoint=1,component="switchTwo",bit=1,lookup=ENABLED},
    {id="concertmirror08464.sdnNetworkLed",attribute_name="networkLed",command="setNetworkLed",argument="networkLed",mapping="sdn_network_led",kind="enum",cluster=0xfc11,attribute=0x0001,datatype=0x10,endpoint=1,component="main",lookup=ENABLED},
    {id="concertmirror08464.sdnTurbo",attribute_name="turbo",command="setTurbo",argument="turbo",mapping="sdn_turbo",kind="enum",cluster=0xfc11,attribute=0x0012,datatype=0x29,endpoint=1,component="main",lookup={disabled=9,enabled=20}},
  },
  actions={
    {id="concertmirror08464.sdnActionOne",component="main",mapping="sdn_action_one"},
    {id="concertmirror08464.sdnActionTwo",component="switchTwo",mapping="sdn_action_two"},
  },
  inching={
    {id="concertmirror08464.sdnInchingOne",component="main",endpoint=1,command="setInching",argument="configuration",mapping="sdn_inching_one"},
    {id="concertmirror08464.sdnInchingTwo",component="switchTwo",endpoint=2,command="setInching",argument="configuration",mapping="sdn_inching_two"},
  },
  stepper_mapping="sdn_stepper_report",
  sequences={
    {id="concertmirror08464.sdnSequenceOne",component="main",sequence=1,command="setSequence",argument="configuration",mapping="sdn_sequence_one"},
    {id="concertmirror08464.sdnSequenceTwo",component="main",sequence=2,command="setSequence",argument="configuration",mapping="sdn_sequence_two"},
    {id="concertmirror08464.sdnSequenceThree",component="main",sequence=3,command="setSequence",argument="configuration",mapping="sdn_sequence_three"},
    {id="concertmirror08464.sdnSequenceFour",component="main",sequence=4,command="setSequence",argument="configuration",mapping="sdn_sequence_four"},
  },
}
spec.pending_groups = pending_items.neutral_groups()
local entry = runtime.build(spec)
-- No package_group is asserted here; proposed-placement.json is parent-owned.
register(entry,{helpers.create_fingerprint("SONOFF","MINI-ZB2GS")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-mom", {zr000600001 = "Switch", zr000600002 = "SwitchTwo"}},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.switches.sonoff_mini_zb2gs", registrations = definitions, }
