-- HYSYIOT HS207Z from ZHC 26.141.0 tuya.ts:27292-27400.
-- The contract is kept separate from HS208Z so radar-only DPs are not exposed.

local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local common = require "contracts.helpers.ef00_presence"

local converter = tuya.converter
local device_definitions, register_device_definition = common.isolated_definition_registry(device_helpers.definition_registry)

local hs207z = {
  profile = "safety-presence-hs207z",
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
    tuya.dp_presence(1, { read_only = true, emit = emit.presence(), converter = converter.true_false0() }),
    tuya.dp_numeric(3, {
      name = "hs208z_battery_state",
      read_only = true,
      receive_datatypes = { 2, 4 },
      emit = emit.hs208zBatteryState(),
      converter = converter.lookup_from_to({ low = 0, middle = 1, high = 2 }),
    }),
    tuya.dp_battery(4, { read_only = true, emit = emit.battery() }),
    tuya.dp_numeric(9, {
      name = "hs208z_pir_sensitivity",
      receive_datatypes = { 2, 4 },
      emit = emit.hs208zPirSensitivity(),
      converter = converter.lookup_from_to({ low = 0, middle = 1, high = 2 }),
    }),
    tuya.dp_illuminance(11, { read_only = true, emit = emit.illuminance() }),
    tuya.dp_numeric(12, { name = "hs208z_pir_delay", emit = emit.hs208zPirDelay() }),
    tuya.dp_numeric(101, { name = "hs208z_light_sensor_time", emit = emit.hs208zLightSensorTime() }),
    tuya.dp_binary(102, {
      name = "vibration",
      read_only = true,
      receive_datatypes = { 1, 2 },
      emit = emit.acceleration(),
      converter = converter.from_only(function(value) return value == true or value == 1 end),
    }),
    tuya.dp_numeric(106, {
      name = "hs208z_temperature_calibration",
      signed = true,
      emit = emit.hs208zTemperatureCalibration(),
      converter = converter.signed_number_pair(10),
    }),
    tuya.dp_binary(107, {
      name = "hs208z_indicator",
      emit = emit.hs208zIndicator(),
      converter = converter.lookup_from_to({ ON = true, OFF = false }),
    }),
    tuya.dp_numeric(108, {
      name = "hs208z_humidity_calibration",
      signed = true,
      emit = emit.hs208zHumidityCalibration(),
      converter = converter.signed_number_pair(1),
    }),
    tuya.dp_enum(109, {
      name = "hs208z_temperature_unit",
      emit = emit.hs208zTemperatureUnit(),
      converter = converter.lookup_from_to({ celsius = 0, fahrenheit = 1 }),
    }),
    tuya.dp_temperature(110, { read_only = true, emit = emit.temperature(), converter = converter.signed_number_pair(10) }),
    tuya.dp_numeric(111, { name = "humidity", read_only = true, emit = emit.humidity() }),
    tuya.dp_numeric(112, { name = "hs208z_vibration_sensitivity", emit = emit.hs208VibrationSensitivity() }),
    tuya.dp_numeric(113, { name = "hs208z_vibration_delay", emit = emit.hs208zVibrationDelay() }),
  },
}

register_device_definition(hs207z, {
  device_helpers.create_fingerprint("_TZD200_8sql5jcj", "TS0601"),
  device_helpers.create_fingerprint("_TZE200_8sql5jcj", "TS0601"),
  device_helpers.create_fingerprint("_TZE204_8sql5jcj", "TS0601"),
  device_helpers.create_fingerprint("_TZD200_8sql5jcj", "TS0202"),
  device_helpers.create_fingerprint("_TZE200_8sql5jcj", "TS0202"),
  device_helpers.create_fingerprint("_TZE204_8sql5jcj", "TS0202"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-trx"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "ef00.presence.hs207z",
  registrations = device_definitions,
}
