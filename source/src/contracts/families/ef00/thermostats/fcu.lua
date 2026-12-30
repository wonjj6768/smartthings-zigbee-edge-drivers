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
local BAC003_POWER_FIELD = "bac003_power_state"
local BAC003_MODE_FIELD = "bac003_system_mode_device"
local bac003_state_from_device = power_mode_from_device(BAC003_POWER_FIELD, BAC003_MODE_FIELD, "cool")
local bac003_mode_from_device = enum_mode_from_device(
  BAC003_POWER_FIELD,
  BAC003_MODE_FIELD,
  { [0] = "cool", [1] = "heat", [2] = "fanonly" }
)
local bac003_system_mode_write = power_mode_write(1, 2, { cool = 0, heat = 1, fanonly = 2 })
local bac003_setpoint = tuya.dp_current_heating_setpoint(16, {
  scale = 1,
  emit = emit.heating_setpoint("C"),
})
local bac003_fan_mode = tuya.dp_fan_mode(28, {
  converter = converter.lookup_from_to({
    low = 0,
    medium = 1,
    high = 2,
    auto = 3,
  }),
  emit = emit.fan_mode(),
})

local thermostat_bac003 = {
  profile = "thermostats-fcu-thermostat-bac003",
  force_time_updates = true,
  named_mapping = {
    named_mappings = {
      system_mode = bac003_system_mode_write,
      current_heating_setpoint = bac003_setpoint,
      fan_mode = bac003_fan_mode,
    },
  },
  tuya.dp_binary(1, {
    name = "state",
    from_device = bac003_state_from_device,
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_system_mode(2, {
    from_device = bac003_mode_from_device,
    emit = emit.thermostat_mode(),
    read_only = true,
  }),
  -- Z2M BAC-002-ALZB (tuya.ts:7071) reports DP4 as manual when true, DP19 and
  -- DP26 raw and DP27 through localTemperatureCalibration (-9..9 raw).
  tuya.dp_binary(4, {
    name = "preset",
    emit = emit.bac003Preset(),
    converter = converter.lookup_from_to({ auto = false, manual = true }),
  }),
  bac003_setpoint,
  tuya.dp_numeric(19, { name = "max_temperature", emit = emit.bac003MaxTemperature() }),
  tuya.dp_local_temperature(24, {
    scale = 10,
    emit = emit.temperature("C"),
  }),
  tuya.dp_deadzone_temperature(26, { scale = 1, emit = emit.bac003DeadzoneTemperature() }),
  tuya.dp_numeric(27, {
    name = "local_temperature_calibration",
    converter = converter.from_to(
      function(value) return value > 4000 and value - 4096 or value end,
      function(value) return value < 0 and 4096 + value or value end
    ),
    emit = emit.bac003TempCalibration(),
  }),
  bac003_fan_mode,
  tuya.dp_child_lock(40, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = emit.bac003ChildLock() }),
}
register_device_definition(thermostat_bac003, ef00_helpers.ts0601_fingerprints( {
  "_TZE200_dzuqwsyg",
  "_TZE204_dzuqwsyg",
}))
register_device_definition(thermostat_bac003, {
  device_helpers.create_fingerprint("Tuya", "BAC-003"),
})
local l2_fan_mode = tuya.dp_fan_mode(49, {
  converter = converter.lookup_from_to({
    auto = 0,
    high = 1,
    medium = 2,
    low = 3,
  }),
  emit = emit.fan_mode(),
})
local thermostat_l2_t_f_mf = {
  profile = "thermostats-fcu-thermostat-l2-t-f-mf",
   named_mapping = {
    named_mappings = {
      system_mode = power_mode_write (1, 2, {
      cool = 0,
      heat = 1,
      fanonly = 2 }),
    },
  },
  tuya.dp_binary(1, {
    name = "state",
    from_device = power_mode_from_device("l2_power", "l2_mode", "fanonly"),
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_system_mode(2, {
    read_only = true,
    from_device = enum_mode_from_device("l2_power", "l2_mode", {
      [0] = "cool", [1] = "heat", [2] = "fanonly" ,
    }),
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_local_temperature(16, { scale = 10, emit = emit.temperature("C") }),
  tuya.dp_min_temperature_limit(18, { scale = 10, emit = emit.l2tfMinTemperatureLimit() }),
  tuya.dp_max_temperature_limit(34, { scale = 10, emit = emit.l2tfMaxTemperatureLimit() }),
  tuya.dp_child_lock(39, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = emit.l2tfChildLock() }),
  l2_fan_mode,
  tuya.dp_current_heating_setpoint(50, {  emit = emit.heating_setpoint("C"), scale = 10 }),
  tuya.dp_numeric(101, { name = "display_brightness", emit = emit.screenBrightnessL2TFMfLevel9() }),
  tuya.dp_local_temperature_calibration(102, { scale = 1, emit = emit.l2tfLocalTempCalibration() }),
  tuya.dp_deadzone_temperature(104, { scale = 10, emit = emit.l2tfDeadzoneTemperature() }),
  tuya.dp_eco_temperature(107, {
    name = "eco_temperature_heating",
     scale = 1, emit = emit.l2tfEcoTemperatureHeating(),
  }),
  tuya.dp_eco_temperature(109, {
    name = "eco_temperature_cooling" ,
    scale = 1 ,
    emit = emit.l2tfEcoTemperatureCooling(),
  }),
}
register_device_definition(thermostat_l2_t_f_mf, ef00_helpers.ts0601_fingerprints( {
  "_TZE284_4vbj3fxh",
}))
local ac_fan_mode = converter.lookup_from_to({
  low = 0,
  medium = 1,
  high = 2,
  auto = 3,
})
local ac_system_mode = converter.lookup_from_to({
  cool = 0,
  dryair = 1,
  fanonly = 2,
})
local thermostat_aetz01_ac = {
  profile = "thermostats-fcu-thermostat-aetz01-ac",
  tuya.dp_on_off(1, { name = "switch", emit = emit.switch() }),
  tuya.dp_current_heating_setpoint(2, {  emit = emit.heating_setpoint("C"), scale = 1 }),
  tuya.dp_local_temperature(3, {  emit = emit.temperature("C"), scale = 1 }),
  tuya.dp_system_mode(4, {  emit = emit.thermostat_mode(), converter = ac_system_mode }),
  tuya.dp_fan_mode(5, { converter = ac_fan_mode, emit = emit.fan_mode() }),
  tuya.dp_binary(25, {  converter = tuya.converter.lookup_from_to({["off"] = false, ["on"] = true}), name = "sleep", emit = emit.snfdSleep() }),
  tuya.dp_binary(30, {  converter = tuya.converter.lookup_from_to({["off"] = false, ["on"] = true}), name = "swing_mode", emit = emit.snfdSwingMode() }),
  tuya.dp_binary(102, {  converter = tuya.converter.lookup_from_to({["off"] = false, ["on"] = true}), name = "turbo", emit = emit.snfdTurbo() }),
  tuya.dp_binary(103, {  converter = tuya.converter.lookup_from_to({["off"] = false, ["on"] = true}), name = "quiet", emit = emit.snfdQuiet() }),
  -- Z2M reads DP116 and DP117 raw (tuya.ts:25252), not scaled.
  tuya.dp_power(116, { name = "power", scale = 1, emit = emit.power() }),
  tuya.dp_energy(117, { name = "energy", scale = 1, emit = emit.energy() }),
}
register_device_definition(thermostat_aetz01_ac, ef00_helpers.ts0601_fingerprints( {
  "_TZE200_snfdqllf",
}))
-- Z2M splits the ACMELEC VRV panels into three models with the same DP layout
-- except for DP24: AE-940K (_TZE200_wem3gxyx, tuya.ts:22718) and AE-669K
-- (_TZE204_mul9abs3, tuya.ts:22816) do not report a local temperature, while
-- AE-720K (_TZE284_mul9abs3, tuya.ts:22788) reports DP24 either raw or scaled by
-- ten depending on the firmware.  DP1 is a plain ON/OFF switch and the operating
-- mode lives on DP2, not DP1.
local acmelec_system_mode = converter.lookup_from_to({
  cool = 0,
  heat = 1,
  fanonly = 2,
  dryair = 3,
})
local acmelec_fan_mode = converter.lookup_from_to({
  low = 0,
  medium = 1,
  high = 2,
  auto = 3,
})
local function acmelec_definition(profile, child_lock_emit, extra)
  local definition = {
    profile = profile,
    tuya.dp_on_off(1, { name = "switch", emit = emit.switch() }),
    tuya.dp_system_mode(2, { converter = acmelec_system_mode, emit = emit.thermostat_mode() }),
    tuya.dp_current_heating_setpoint(16, { scale = 1, emit = emit.heating_setpoint("C") }),
    tuya.dp_fan_mode(28, { converter = acmelec_fan_mode, emit = emit.fan_mode() }),
    tuya.dp_child_lock(40, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = child_lock_emit }),
  }
  for _, mapping in ipairs(extra or {}) do
    definition[#definition + 1] = mapping
  end
  return definition
end
local thermostat_acmelec_ae940k = acmelec_definition(
  "thermostats-fcu-thermostat-ae940k",
  emit.ae940kChildLock()
)
register_device_definition(thermostat_acmelec_ae940k, ef00_helpers.ts0601_fingerprints( {
  "_TZE200_wem3gxyx",
}))
local thermostat_acmelec_ae669k = acmelec_definition(
  "thermostats-fcu-thermostat-ae669k",
  emit.ae669kChildLock()
)
register_device_definition(thermostat_acmelec_ae669k, ef00_helpers.ts0601_fingerprints( {
  "_TZE204_mul9abs3",
}))
local thermostat_acmelec_ae720k = acmelec_definition(
  "thermostats-fcu-thermostat-ae720k",
  emit.ae720kChildLock(),
  {
    tuya.dp_local_temperature(24, {
      read_only = true,
      emit = emit.temperature("C"),
      converter = converter.from_only(function(value)
        local numeric = tonumber(value)
        if numeric == nil then
          return nil
        end
        return numeric > 60 and numeric / 10 or numeric
      end),
    }),
  }
)
register_device_definition(thermostat_acmelec_ae720k, ef00_helpers.ts0601_fingerprints( {
  "_TZE284_mul9abs3",
}))
local XZ_AKT101_POWER_FIELD = "xz_akt101_power_state"
local XZ_AKT101_MODE_FIELD = "xz_akt101_system_mode_device"
local xz_akt101_state_from_device = power_mode_from_device(XZ_AKT101_POWER_FIELD, XZ_AKT101_MODE_FIELD, "cool")
local xz_akt101_mode_from_device = enum_mode_from_device(
  XZ_AKT101_POWER_FIELD,
  XZ_AKT101_MODE_FIELD,
  { [0] = "cool", [1] = "heat", [2] = "fanonly" }
)
local xz_akt101_system_mode_write = power_mode_write(
  1,
  2,
  { cool = 0, heat = 1, fanonly = 2, fan_only = 2 }
)
local xz_akt101_setpoint = tuya.dp_current_heating_setpoint(16, {
  scale = 10,
  emit = emit.heating_setpoint("C"),
})
local xz_akt101_fan_mode = tuya.dp_fan_mode(28, {
  converter = converter.lookup_from_to({
    low = 0,
    medium = 1,
    high = 2,
    auto = 3,
  }),
  emit = emit.fan_mode(),
})
local thermostat_xz_akt101 = {
  profile = "thermostats-fcu-thermostat-xz-akt101",
  named_mapping = {
    named_mappings = {
      system_mode = xz_akt101_system_mode_write,
      current_heating_setpoint = xz_akt101_setpoint,
      fan_mode = xz_akt101_fan_mode,
    },
  },
  tuya.dp_binary(1, {
    name = "air_switch",
    from_device = xz_akt101_state_from_device,
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_system_mode(2, {
    from_device = xz_akt101_mode_from_device,
    emit = emit.thermostat_mode(),
    read_only = true,
  }),
  xz_akt101_setpoint,
  tuya.dp_local_temperature(24, {
    scale = 10,
    emit = emit.temperature("C"),
  }),
  xz_akt101_fan_mode,
  tuya.dp_child_lock(40, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = emit.xzakt101ChildLock() }),
  -- Z2M XZ-AKT101 (tuya.ts:23187) reads DP101 as boost hours divided by ten.
  tuya.dp_numeric(101, {
    name = "boost_time",
    converter = converter.divide_by_pair(10),
    emit = emit.xzakt101BoostTime(),
  }),
}
register_device_definition(thermostat_xz_akt101, ef00_helpers.ts0601_fingerprints( {
  "_TZE200_1drr8tab",
}))

local TYBAC_POWER_FIELD = "tybac_power_state"
local TYBAC_MODE_FIELD = "tybac_system_mode_device"
local tybac_fan_mode = tuya.dp_fan_mode(28, {
  converter = converter.lookup_from_to({
    low = 0,
    medium = 1,
    high = 2,
    auto = 3,
  }),
  emit = emit.fan_mode(),
})
local tybac_setpoint = tuya.dp_current_heating_setpoint(16, {
  scale = 10,
  emit = emit.heating_setpoint("C"),
})
local thermostat_tybac006 = {
  profile = "thermostats-fcu-thermostat-tybac006",
  force_time_updates = true,
  named_mapping = {
    named_mappings = {
      system_mode = power_mode_write(1, 2, {
        cool = 0,
        heat = 1,
        fanonly = 2,
        fan_only = 2,
      }),
      current_heating_setpoint = tybac_setpoint,
      fan_mode = tybac_fan_mode,
    },
  },
  tuya.dp_binary(1, {
    name = "state",
    from_device = power_mode_from_device(TYBAC_POWER_FIELD, TYBAC_MODE_FIELD, "cool"),
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_system_mode(2, {
    from_device = enum_mode_from_device(TYBAC_POWER_FIELD, TYBAC_MODE_FIELD, {
      [0] = "cool",
      [1] = "heat",
      [2] = "fanonly",
    }),
    emit = emit.thermostat_mode(),
    read_only = true,
  }),
  tuya.dp_eco_mode(4, {  converter = tuya.converter.lookup_from_to({["off"] = false, ["on"] = true}), emit = emit.tybacEcoMode() }),
  tybac_setpoint,
  tuya.dp_max_temperature_limit(19, { name = "max_temperature", scale = 10 }),
  tuya.dp_local_temperature(24, { scale = 10, emit = emit.temperature("C") }),
  tuya.dp_min_temperature_limit(26, { name = "min_temperature", scale = 10 }),
  -- Z2M TYBAC-006 (tuya.ts:18808) reads DP27 through localTemperatureCalibration
  -- and DP103 raw.
  tuya. dp_numeric (27, {  name  =  "local_temperature_calibration",
    converter = converter.from_to(
      function(value) return value > 4000 and value - 4096 or value end,
      function(value) return value < 0 and 4096 + value or value end
    ) , emit = emit.tybacTempCalibration()  , }),
  tybac_fan_mode,
  tuya.dp_binary(36, {
    name = "valve",
    read_only = true,
    emit = emit.tybacValve(),
    converter = converter.lookup_from_to({ open = false, close = true }),
  }),
  tuya.dp_child_lock(40, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = emit.tybacChildLock() }),
  tuya.dp_binary(101, {
    name = "manual_mode",
    converter = converter.lookup_from_to({ on = true, off = false }),
    emit = emit.manualModeTybac006(),
  }),
  tuya.dp_deadzone_temperature(103, { scale = 1, emit = emit.tybacDeadzoneTemperature() }),
  tuya.dp_min_temperature_limit(104, { name = "min_temperature_limit", scale = 10, emit = emit.minTempLimitTybacCToThirty() }),
  tuya.dp_max_temperature_limit(105, { name = "max_temperature_limit", scale = 10, emit = emit.maxTempLimitTybacCToThirty() }),
}
register_device_definition(thermostat_tybac006, ef00_helpers.ts0601_fingerprints( {
  "_TZE204_mpbki2zm",
  "_TZE204_qujphad5",
}))
local HHST_POWER_FIELD = "hhst_power_state"
local HHST_MODE_FIELD = "hhst_system_mode_device"
local hhst_fan_mode = tuya.dp_fan_mode(28, {
  converter = converter.lookup_from_to({
    auto = 0,
    high = 1,
    medium = 2,
    low = 3,
    off = 4,
  }),
  emit = emit.fan_mode(),
})
local hhst_setpoint = tuya.dp_current_heating_setpoint(16, {
  scale = 10,
  emit = emit.heating_setpoint("C"),
})
local thermostat_hhst001 = {
  profile = "thermostats-fcu-thermostat-hhst001",
  named_mapping = {
    named_mappings = {
      system_mode = power_mode_write(1, 2, {
        cool = 0,
        heat = 1,
        fanonly = 2,
        fan_only = 2,
      }),
      current_heating_setpoint = hhst_setpoint,
      fan_mode = hhst_fan_mode,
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
  hhst_setpoint,
  tuya.dp_max_temperature_limit(19, {
    name = "max_temperature",
    scale = 10,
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
    scale = 10,
    emit = emit.hhstMinTemperature(),
  }),
  hhst_fan_mode,
  tuya.dp_child_lock(40, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = emit.hhstChildLock() }),
  tuya.dp_temperature_unit(46, {
    name = "temperature_scale",
    emit = emit.hhstTemperatureScale(),
  }),
  tuya.dp_binary(101, {
     datatype = tuya.DP_TYPE_ENUM, name = "manual_mode",
    converter = converter.lookup_from_to({ auto = 0, manual = 1, temporary = 2 }),
    emit = emit.manualModeHhstAutoManualTemp(),
  }),
  -- Z2M reads DP102 with divideBy10 (tuya.ts:21883) and DP104 raw.
  tuya.dp_local_temperature_calibration(102, { scale = 10, emit = emit.hhstTempCalibration() }),
  tuya.dp_deadzone_temperature(104, { scale = 1, emit = emit.hhstDeadzoneTemperature() }),
  tuya.dp_humidity(113, {  scale = 1, emit = emit.humidity() }),
}
register_device_definition(thermostat_hhst001, ef00_helpers.ts0601_fingerprints( {
  "_TZE204_q12rv9gj",
  "_TZE284_zgisddrg",
  "_TZE284_ksqviprv",
}))
local XIXLAZKG_POWER_FIELD = "xixlazkg_power_state"
local XIXLAZKG_MODE_FIELD = "xixlazkg_system_mode_device"
local xixlazkg_setpoint = tuya.dp_current_heating_setpoint(16, {
  scale = 1,
  emit = emit.heating_setpoint("C"),
})
local xixlazkg_fan_mode = tuya.dp_fan_mode(28, {
  converter = converter.lookup_from_to({
    low = 0,
    medium = 1,
    high = 2,
    auto = 3,
  }),
  emit = emit.fan_mode(),
})
local thermostat_xixlazkg = {
  profile = "thermostats-fcu-thermostat-xixlazkg",
  named_mapping = {
    named_mappings = {
      system_mode = power_mode_write(1, 2, {
        fanonly = 0,
        fan_only = 0,
        cool = 1,
        dryair = 2,
        heat = 3,
        auto = 4,
        ["emergency heat"] = 5,
      }),
      current_heating_setpoint = xixlazkg_setpoint,
      fan_mode = xixlazkg_fan_mode,
    },
  },
  tuya.dp_binary(1, {
    name = "preset",
    from_device = power_mode_from_device(XIXLAZKG_POWER_FIELD, XIXLAZKG_MODE_FIELD, "cool"),
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_system_mode(2, {
    from_device = enum_mode_from_device(XIXLAZKG_POWER_FIELD, XIXLAZKG_MODE_FIELD, {
      [0] = "fanonly",
      [1] = "cool",
      [2] = "dryair",
      [3] = "heat",
      [4] = "auto",
      [5] = "emergency heat",
    }),
    emit = emit.thermostat_mode(),
    read_only = true,
  }),
  xixlazkg_setpoint,
  tuya.dp_local_temperature(24, {
    scale = 10,
    emit = emit.temperature("C"),
  }),
  xixlazkg_fan_mode,
  tuya.dp_binary(35, {
    name = "battery_low",
    read_only = true,
    emit = emit.xixlBatteryLow(),
    -- Z2M uses trueFalse0 here (tuya.ts:6943): raw 0 means the battery is low.
    converter = converter.from_only(function(value)
      return (value == false or value == 0) and "low" or "normal"
    end),
  }),
  tuya.dp_child_lock(40, {  converter = tuya.converter.lookup_from_to({["unlock"] = false, ["lock"] = true}), emit = emit.xixlChildLock() }),
  tuya. dp_numeric (44, {  name  =  "local_temperature_calibration",
    converter = converter.from_to(
      function(value) return value > 4000 and value - 4096 or value end,
      function(value) return value < 0 and 4096 + value or value end
    ) , emit = emit.xixlTempCalibration()  , }),
  tuya.dp_numeric(45, { name = "error", read_only = true, emit = emit.xixlError() }),
}
register_device_definition(thermostat_xixlazkg, ef00_helpers.ts0601_fingerprints( {
  "_TZE200_xixlazkg",
}))

return {
  id = "ef00.thermostats.fcu",
  registrations = device_definitions,
}
