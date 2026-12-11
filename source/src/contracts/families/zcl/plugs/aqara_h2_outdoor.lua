-- Independent pinned family contract; validation evidence is kept in analysis.
local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.aqara_h2"
local definitions, register = helpers.definition_registry()
local spec = {
  ["model"] = "SP-P06E",
  ["profile"] = "plugs-aqara-h2-outdoor",
  ["settings"] = {
    {
      ["suffix"] = "PowerBehavior",
      ["state"] = "powerBehavior",
      ["mapping"] = "power_behavior",
      ["attribute"] = 1303,
      ["datatype"] = 32,
      ["lookup"] = {
        ["on"] = 0,
        ["previous"] = 1,
        ["off"] = 2,
        ["inverted"] = 3
      },
      ["en"] = "Power after outage",
      ["ko"] = "정전 후 전원 동작",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = true,
      ["id"] = "aqh2OutdoorPowerBehavior",
      ["capability"] = "concertmirror08464.aqh2OutdoorPowerBehavior",
      ["command"] = "setPowerBehavior"
    },
    {
      ["suffix"] = "ChildLock",
      ["state"] = "childLock",
      ["mapping"] = "child_lock",
      ["attribute"] = 645,
      ["datatype"] = 32,
      ["lookup"] = {
        ["LOCK"] = 1,
        ["UNLOCK"] = 0
      },
      ["en"] = "Button lock",
      ["ko"] = "버튼 잠금",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = true,
      ["id"] = "aqh2OutdoorChildLock",
      ["capability"] = "concertmirror08464.aqh2OutdoorChildLock",
      ["command"] = "setChildLock"
    },
    {
      ["suffix"] = "Overload",
      ["state"] = "overload",
      ["mapping"] = "overload",
      ["attribute"] = 523,
      ["datatype"] = 57,
      ["maximum"] = 3840,
      ["minimum"] = 100,
      ["en"] = "Overload limit",
      ["ko"] = "과부하 한도",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["unit"] = "W",
      ["global"] = true,
      ["id"] = "aqh2OutdoorOverload",
      ["capability"] = "concertmirror08464.aqh2OutdoorOverload",
      ["command"] = "setOverload"
    },
    {
      ["suffix"] = "LedIndicator",
      ["state"] = "ledIndicator",
      ["mapping"] = "led_indicator",
      ["attribute"] = 515,
      ["datatype"] = 16,
      ["lookup"] = {
        ["ON"] = 1,
        ["OFF"] = 0
      },
      ["en"] = "LED indicator",
      ["ko"] = "LED 표시등",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = true,
      ["id"] = "aqh2OutdoorLedIndicator",
      ["capability"] = "concertmirror08464.aqh2OutdoorLedIndicator",
      ["command"] = "setLedIndicator"
    },
    {
      ["suffix"] = "FlipIndicator",
      ["state"] = "flipIndicator",
      ["mapping"] = "flip_indicator",
      ["attribute"] = 240,
      ["datatype"] = 32,
      ["lookup"] = {
        ["ON"] = 1,
        ["OFF"] = 0
      },
      ["en"] = "Invert indicator",
      ["ko"] = "표시등 반전",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = true,
      ["id"] = "aqh2OutdoorFlipIndicator",
      ["capability"] = "concertmirror08464.aqh2OutdoorFlipIndicator",
      ["command"] = "setFlipIndicator"
    },
    {
      ["suffix"] = "ChargingProtection",
      ["state"] = "chargingProtection",
      ["mapping"] = "charging_protection",
      ["attribute"] = 514,
      ["datatype"] = 16,
      ["lookup"] = {
        ["ON"] = 1,
        ["OFF"] = 0
      },
      ["en"] = "Charging protection",
      ["ko"] = "충전 보호",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = true,
      ["id"] = "aqh2OutdoorChargingProtection",
      ["capability"] = "concertmirror08464.aqh2OutdoorChargingProtection",
      ["command"] = "setChargingProtection"
    }
  },
  ["outage_capability"] = "concertmirror08464.aqh2OutdoorOutageCount",
  ["energy_capability"] = "concertmirror08464.aqh2OutdoorEnergy",
  ["commands"] = {
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorPowerBehavior",
      ["command_name"] = "setPowerBehavior",
      ["mapping_name"] = "power_behavior",
      ["argument_name"] = "powerBehavior"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorChildLock",
      ["command_name"] = "setChildLock",
      ["mapping_name"] = "child_lock",
      ["argument_name"] = "childLock"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorOverload",
      ["command_name"] = "setOverload",
      ["mapping_name"] = "overload",
      ["argument_name"] = "overload"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorLedIndicator",
      ["command_name"] = "setLedIndicator",
      ["mapping_name"] = "led_indicator",
      ["argument_name"] = "ledIndicator"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorFlipIndicator",
      ["command_name"] = "setFlipIndicator",
      ["mapping_name"] = "flip_indicator",
      ["argument_name"] = "flipIndicator"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorChargingProtection",
      ["command_name"] = "setChargingProtection",
      ["mapping_name"] = "charging_protection",
      ["argument_name"] = "chargingProtection"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2OutdoorIdentify",
      ["command_name"] = "identify",
      ["mapping_name"] = "identify",
      ["argument_name"] = "seconds"
    }
  }
}
register(runtime.build(spec), {{manufacturer="Aqara",model="lumi.plug.aeu006"}})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-lcd"},
})
-- ZCL REPORTING CAPABILITIES END

return {id="zcl.plugs.aqara_h2_outdoor",registrations=definitions,}
