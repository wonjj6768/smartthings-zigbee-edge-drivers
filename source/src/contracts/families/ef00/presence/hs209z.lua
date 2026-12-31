-- HYSYIOT HS209Z from ZHC 26.141.0 tuya.ts:27493-27545.
-- This is a single main-component contract. It intentionally excludes HS208Z-only DPs.

local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local common = require "contracts.helpers.ef00_presence"

local converter = tuya.converter
local device_definitions, register_device_definition = common.isolated_definition_registry(device_helpers.definition_registry)

local hs209z = {
  profile = "safety-presence-hs209z",
  magic_packet = true,
  mcu_version_request_on_configure = false,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  time_start = "off",
  zcl_clusters = {
    zcl.motion({ endpoint = 1, emit = emit.presence(), read_only = true, read_on_configure = false }),
    zcl.battery({
      endpoint = 1,
      read_only = true,
      read_on_configure = true,
      minimum_interval = 3600,
      maximum_interval = 65000,
      reportable_change = 10,
      from_device = function(value, _, context)
        if context.raw_value ~= 255 then return value end
      end,
    }),
  },
  datapoints = {
    tuya.dp_numeric(3, {
      name = "hs208z_battery_state",
      read_only = true,
      receive_datatypes = { 2, 4 },
      emit = emit.hs208zBatteryState(),
      converter = converter.lookup_from_to({ low = 0, middle = 1, high = 2 }),
    }),
    tuya.dp_numeric(12, {
      name = "hs209z_pir_delay",
      emit = emit.hs209zPirDelay(),
    }),
    tuya.dp_numeric(103, {
      name = "hs208z_detection_distance",
      emit = emit.hs208zDetectionDistance(),
    }),
    tuya.dp_numeric(104, {
      name = "hs208z_static_sensitivity",
      emit = emit.hs208zStaticSensitivity(),
    }),
    tuya.dp_binary(107, {
      name = "hs208z_indicator",
      emit = emit.hs208zIndicator(),
      converter = converter.lookup_from_to({ ON = true, OFF = false }),
    }),
    tuya.dp_numeric(123, {
      name = "hs208z_detection_sensitivity",
      emit = emit.hs208zDetectionSensitivity(),
    }),
  },
}

register_device_definition(hs209z, {
  device_helpers.create_fingerprint("_TZD200_bgjlfsuy", "TS0601"),
  device_helpers.create_fingerprint("_TZE200_bgjlfsuy", "TS0601"),
  device_helpers.create_fingerprint("_TZD200_bgjlfsuy", "TS0202"),
  device_helpers.create_fingerprint("_TZE200_bgjlfsuy", "TS0202"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-tgc"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "ef00.presence.hs209z",
  registrations = device_definitions,
}
