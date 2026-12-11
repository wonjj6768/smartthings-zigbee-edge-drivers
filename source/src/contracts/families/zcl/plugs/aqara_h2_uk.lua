-- Independent pinned family contract; validation evidence is kept in analysis.
local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.aqara_h2"
local definitions, register = helpers.definition_registry()
local spec = {
  ["model"] = "WP-P09D",
  ["profile"] = "plugs-aqara-h2-uk",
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
      ["id"] = "aqh2UkPowerBehavior",
      ["capability"] = "concertmirror08464.aqh2UkPowerBehavior",
      ["command"] = "setPowerBehavior"
    },
    {
      ["suffix"] = "MultiClickOne",
      ["state"] = "multiClickOne",
      ["mapping"] = "multi_click_one",
      ["attribute"] = 646,
      ["datatype"] = 32,
      ["lookup"] = {
        ["enabled"] = 2,
        ["disabled"] = 1
      },
      ["en"] = "Multi click One",
      ["ko"] = "다중 클릭 1",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = false,
      ["id"] = "aqh2UkMultiClickOne",
      ["capability"] = "concertmirror08464.aqh2UkMultiClickOne",
      ["command"] = "setMultiClickOne"
    },
    {
      ["suffix"] = "ChildLockOne",
      ["state"] = "childLockOne",
      ["mapping"] = "child_lock_one",
      ["attribute"] = 645,
      ["datatype"] = 32,
      ["lookup"] = {
        ["LOCK"] = 1,
        ["UNLOCK"] = 0
      },
      ["en"] = "Button lock One",
      ["ko"] = "버튼 잠금 1",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = false,
      ["id"] = "aqh2UkChildLockOne",
      ["capability"] = "concertmirror08464.aqh2UkChildLockOne",
      ["command"] = "setChildLockOne"
    },
    {
      ["suffix"] = "MultiClickTwo",
      ["state"] = "multiClickTwo",
      ["mapping"] = "multi_click_two",
      ["attribute"] = 646,
      ["datatype"] = 32,
      ["lookup"] = {
        ["enabled"] = 2,
        ["disabled"] = 1
      },
      ["en"] = "Multi click Two",
      ["ko"] = "다중 클릭 2",
      ["endpoint"] = 2,
      ["component"] = "socketTwo",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = false,
      ["id"] = "aqh2UkMultiClickTwo",
      ["capability"] = "concertmirror08464.aqh2UkMultiClickTwo",
      ["command"] = "setMultiClickTwo"
    },
    {
      ["suffix"] = "ChildLockTwo",
      ["state"] = "childLockTwo",
      ["mapping"] = "child_lock_two",
      ["attribute"] = 645,
      ["datatype"] = 32,
      ["lookup"] = {
        ["LOCK"] = 1,
        ["UNLOCK"] = 0
      },
      ["en"] = "Button lock Two",
      ["ko"] = "버튼 잠금 2",
      ["endpoint"] = 2,
      ["component"] = "socketTwo",
      ["readable"] = true,
      ["access"] = "ALL",
      ["global"] = false,
      ["id"] = "aqh2UkChildLockTwo",
      ["capability"] = "concertmirror08464.aqh2UkChildLockTwo",
      ["command"] = "setChildLockTwo"
    },
    {
      ["suffix"] = "Overload",
      ["state"] = "overload",
      ["mapping"] = "overload",
      ["attribute"] = 523,
      ["datatype"] = 57,
      ["maximum"] = 3250,
      ["minimum"] = 100,
      ["en"] = "Overload limit",
      ["ko"] = "과부하 한도",
      ["endpoint"] = 1,
      ["component"] = "main",
      ["readable"] = false,
      ["access"] = "STATE_SET",
      ["unit"] = "W",
      ["global"] = true,
      ["id"] = "aqh2UkOverload",
      ["capability"] = "concertmirror08464.aqh2UkOverload",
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
      ["id"] = "aqh2UkLedIndicator",
      ["capability"] = "concertmirror08464.aqh2UkLedIndicator",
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
      ["id"] = "aqh2UkFlipIndicator",
      ["capability"] = "concertmirror08464.aqh2UkFlipIndicator",
      ["command"] = "setFlipIndicator"
    }
  },
  ["outage_capability"] = "concertmirror08464.aqh2UkOutageCount",
  ["energy_capability"] = "concertmirror08464.aqh2UkEnergy",
  ["commands"] = {
    {
      ["capability_id"] = "concertmirror08464.aqh2UkPowerBehavior",
      ["command_name"] = "setPowerBehavior",
      ["mapping_name"] = "power_behavior",
      ["argument_name"] = "powerBehavior"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkMultiClickOne",
      ["command_name"] = "setMultiClickOne",
      ["mapping_name"] = "multi_click_one",
      ["argument_name"] = "multiClickOne"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkChildLockOne",
      ["command_name"] = "setChildLockOne",
      ["mapping_name"] = "child_lock_one",
      ["argument_name"] = "childLockOne"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkMultiClickTwo",
      ["command_name"] = "setMultiClickTwo",
      ["mapping_name"] = "multi_click_two",
      ["argument_name"] = "multiClickTwo"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkChildLockTwo",
      ["command_name"] = "setChildLockTwo",
      ["mapping_name"] = "child_lock_two",
      ["argument_name"] = "childLockTwo"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkOverload",
      ["command_name"] = "setOverload",
      ["mapping_name"] = "overload",
      ["argument_name"] = "overload"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkLedIndicator",
      ["command_name"] = "setLedIndicator",
      ["mapping_name"] = "led_indicator",
      ["argument_name"] = "ledIndicator"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkFlipIndicator",
      ["command_name"] = "setFlipIndicator",
      ["mapping_name"] = "flip_indicator",
      ["argument_name"] = "flipIndicator"
    },
    {
      ["capability_id"] = "concertmirror08464.aqh2UkIdentify",
      ["command_name"] = "identify",
      ["mapping_name"] = "identify",
      ["argument_name"] = "seconds"
    }
  }
}
register(runtime.build(spec), {{manufacturer="Aqara",model="lumi.plug.aeu002"}})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-lis", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree"}},
})
-- ZCL REPORTING CAPABILITIES END

return {id="zcl.plugs.aqara_h2_uk",registrations=definitions,}
