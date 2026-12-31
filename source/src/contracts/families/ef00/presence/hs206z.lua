-- Bounded candidate from ZHC 26.141.0 tuya.ts:27243-27290.
-- Keep this source isolated until the central package closure is available.

local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local common = require "contracts.helpers.ef00_presence"

local converter = tuya.converter
local device_definitions, register_device_definition = common.isolated_definition_registry(device_helpers.definition_registry)

local function register_presence_definition(definition, fingerprint_list)
  return common.register_presence_definition(
    register_device_definition, definition, fingerprint_list
  )
end

local hs206z = {
  profile = "safety-presence-hs206z",
  package_group = "presence-general-2",
  magic_packet = true,
  mcu_version_request_on_configure = false,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  time_start = "off",
  zcl_clusters = {
    zcl.motion({
      endpoint = 1,
      emit = emit.presence(),
      read_only = true,
      read_on_configure = false,
    }),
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
    -- ZHC DP1 uses trueFalse0 and is also covered by the IAS occupancy path.
    tuya.dp_presence(1, {
      read_only = true,
      emit = emit.presence(),
      converter = converter.true_false0(),
    }),
    -- The existing HS208Z capability resources have the exact same enum domain.
    tuya.dp_numeric(3, {
      name = "hs206z_battery_state",
      read_only = true,
      receive_datatypes = { 2, 4 },
      emit = emit.hs208zBatteryState(),
      converter = converter.lookup_from_to({ low = 0, middle = 1, high = 2 }),
    }),
    tuya.dp_battery(4, {
      read_only = true,
      emit = emit.battery(),
    }),
    tuya.dp_numeric(9, {
      name = "hs208z_pir_sensitivity",
      receive_datatypes = { 2, 4 },
      emit = emit.hs208zPirSensitivity(),
      converter = converter.lookup_from_to({ low = 0, middle = 1, high = 2 }),
    }),
    tuya.dp_numeric(12, {
      name = "hs208z_pir_delay",
      emit = emit.hs208zPirDelay(),
    }),
  },
}

register_presence_definition(hs206z, {
  device_helpers.create_fingerprint("_TZD200_rdbronta", "TS0202"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-tox"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "ef00.presence.hs206z",
  registrations = device_definitions,
}
