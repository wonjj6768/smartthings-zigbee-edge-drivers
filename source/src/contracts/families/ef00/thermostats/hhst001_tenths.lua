local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local ef00_helpers = require "contracts.helpers.ef00"
local thermostat_common = require "contracts.helpers.ef00_thermostats"

local converter = tuya.converter
local device_definitions, register_device_definition = device_helpers.definition_registry()
local power_mode_from_device = thermostat_common.power_mode_from_device
local enum_mode_from_device = thermostat_common.enum_mode_from_device
local power_mode_write = thermostat_common.power_mode_write

local HHST_POWER_FIELD = "hhst001_tenths_power_state"
local HHST_MODE_FIELD = "hhst001_tenths_system_mode_device"

local function hhst_temperature_limit_converter(minimum, maximum)
  return converter.from_to(
    function(value)
      if value >= minimum and value <= maximum then return value end
      return value / 10
    end,
    function(value) return value * 10 end
  )
end

local function definition(profile, deadzone_scale)
  local fan_mode = tuya.dp_fan_mode(28, {
    converter = converter.lookup_from_to({
      auto = 0,
      high = 1,
      medium = 2,
      low = 3,
      off = 4,
    }),
    emit = emit.fan_mode(),
  })
  local setpoint = tuya.dp_current_heating_setpoint(16, {
    scale = 10,
    emit = emit.heating_setpoint("C"),
  })

  return {
    profile = profile,
    named_mapping = {
      named_mappings = {
        system_mode = power_mode_write(1, 2, {
          cool = 0,
          heat = 1,
          fanonly = 2,
          fan_only = 2,
        }),
        current_heating_setpoint = setpoint,
        fan_mode = fan_mode,
      },
    },
    tuya.dp_binary(1, {
      name = "state",
      from_device = power_mode_from_device(HHST_POWER_FIELD, HHST_MODE_FIELD, "cool"),
      emit = emit.thermostat_mode(),
    }),
    tuya.dp_system_mode(2, {
      from_device = enum_mode_from_device(HHST_POWER_FIELD, HHST_MODE_FIELD, {
        [0] = "cool",
        [1] = "heat",
        [2] = "fanonly",
      }),
      emit = emit.thermostat_mode(),
      read_only = true,
    }),
    setpoint,
    tuya.dp_max_temperature_limit(19, {
      name = "max_temperature",
      converter = hhst_temperature_limit_converter(35, 45),
      emit = emit.hhstMaxTemperature(),
    }),
    tuya.dp_temperature(21, {
      name = "local_temperature_f",
      scale = 1,
      read_only = true,
      emit = emit.hhstLocalTemperatureF(),
    }),
    tuya.dp_local_temperature(24, { scale = 10, emit = emit.temperature("C") }),
    tuya.dp_min_temperature_limit(26, {
      name = "min_temperature",
      converter = hhst_temperature_limit_converter(5, 15),
      emit = emit.hhstMinTemperature(),
    }),
    fan_mode,
    tuya.dp_child_lock(40, {
      converter = tuya.converter.lookup_from_to({ ["unlock"] = false, ["lock"] = true }),
      emit = emit.hhstChildLock(),
    }),
    tuya.dp_temperature_unit(46, {
      name = "temperature_scale",
      emit = emit.hhstTemperatureScale(),
    }),
    tuya.dp_binary(101, {
      datatype = tuya.DP_TYPE_ENUM,
      name = "manual_mode",
      converter = converter.lookup_from_to({ auto = 0, manual = 1, temporary = 2 }),
      emit = emit.manualModeHhstAutoManualTemp(),
    }),
    tuya.dp_local_temperature_calibration(102, {
      scale = 10,
      emit = emit.hhstTempCalibration(),
    }),
    -- HHST001 scale-10 exacts use tenths on DP104. The three existing exacts
    -- remain in fcu.lua with their independently verified raw DP104 contract.
    tuya.dp_deadzone_temperature(104, {
      scale = deadzone_scale,
      emit = emit.hhstDeadzoneTemperature(),
    }),
    tuya.dp_humidity(113, { scale = 1, emit = emit.humidity() }),
  }
end

register_device_definition(
  definition("thermostats-fcu-thermostat-hhst001-tenths", 10),
  ef00_helpers.ts0601_fingerprints({
    "_TZE284_6l44ypoc",
    "_TZE284_qvmmpbye",
  })
)

return {
  id = "ef00.thermostats.hhst001_tenths",
  registrations = device_definitions,
}
