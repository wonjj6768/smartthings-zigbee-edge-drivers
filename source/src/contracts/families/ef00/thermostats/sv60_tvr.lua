local capabilities = require "st.capabilities"
local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local ef00 = require "contracts.helpers.ef00"

local registrations, register = family.definition_registry()

local function bounded_numeric(name, minimum, maximum, step, scale, emitter)
  return {
    name = name,
    emit = emitter,
    signed = minimum < 0,
    from_device = function(value)
      local decoded = value / scale
      if emitter == nil or (decoded >= minimum and decoded <= maximum
          and (value - minimum * scale) % (step * scale) == 0) then
        return decoded
      end
    end,
    to_device = function(value)
      if type(value) ~= "number" or not (value >= minimum and value <= maximum) then return nil end
      local scaled = value * scale
      local encoded = math.floor(scaled + 0.5)
      if math.abs(scaled - encoded) > 1e-8 or (encoded - minimum * scale) % (step * scale) ~= 0 then
        return nil
      end
      return encoded
    end,
  }
end

-- ZHC's raw converter treats four-byte bitmaps as signed int32.
local function bitmap_from_device(value)
  if value >= 0x80000000 then return value - 0x100000000 end
  return value
end

-- Match ZHC's byte-to-codepoint decoding for Tuya STRING.
local function diagnostic_text(value)
  return (value:gsub("[\128-\255]", function(byte)
    return utf8.char(byte:byte())
  end))
end

local function divide_by_ten(value)
  return value / 10
end

local function diagnostic(name, datatype, emitter, decode)
  return {
    name = name,
    read_only = true,
    from_device = function(value, _, info)
      if value == nil or info.datatype ~= datatype then return nil end
      if datatype ~= tuya.DP_TYPE_STRING and info.length > 4 then return nil end
      if decode then return decode(value) end
      return value
    end,
    emit = emitter,
  }
end

local setpoint = bounded_numeric("current_heating_setpoint", 5, 35, 0.5, 10)
setpoint.emit = function(device, value)
  return emit.heating_setpoint("C")(device, value)
end

local function reported_range(minimum, maximum, emitter)
  return function(device, value)
    if value >= minimum and value <= maximum then return emitter(device, value) end
  end
end

local function binary_setting(dp, name, enabled, disabled, emitter)
  return tuya.dp_binary(dp, {
    name = name,
    emit = emitter,
    from_device = function(_, _, info)
      if info.datatype ~= tuya.DP_TYPE_BOOL then return nil end
      if info.value_bytes == "\1" then return enabled end
      if info.value_bytes == "\0" then return disabled end
    end,
    to_device = function(value)
      if value == enabled then return true end
      if value == disabled then return false end
    end,
  })
end

register({
  profile = "thermostats-sv60-tvr",
  package_group = "trv-2",
  magic_packet = true,
  query_on_configure = false,
  time_start = "off",
  capability_commands = {
    { capability_id = "concertmirror08464.sv60Mode", command_name = "setMode",
      argument_name = "mode", mapping_name = "mode" },
    { capability_id = "concertmirror08464.sv60ChildLock", command_name = "setChildLock",
      argument_name = "childLock", mapping_name = "child_lock" },
    { capability_id = "concertmirror08464.sv60WindowDetection", command_name = "setWindowDetection",
      argument_name = "windowDetection", mapping_name = "window_check" },
    { capability_id = "concertmirror08464.sv60UpperTemperature", command_name = "setUpperTemperature",
      argument_name = "upperTemperature", mapping_name = "upper_temp" },
    { capability_id = "concertmirror08464.sv60LowerTemperature", command_name = "setLowerTemperature",
      argument_name = "lowerTemperature", mapping_name = "lower_temp" },
    { capability_id = "concertmirror08464.sv60TemperatureCorrection", command_name = "setTemperatureCorrection",
      argument_name = "temperatureCorrection", mapping_name = "temp_correction" },
    { capability_id = "concertmirror08464.sv60Brightness", command_name = "setBrightness",
      argument_name = "brightness", mapping_name = "brightness" },
    { capability_id = "concertmirror08464.sv60ScreenOrientation", command_name = "setScreenOrientation",
      argument_name = "screenOrientation", mapping_name = "screen_orientation" },
    { capability_id = "concertmirror08464.sv60VacationDuration", command_name = "setVacationDuration",
      argument_name = "vacationDuration", mapping_name = "vacation_duration" },
    { capability_id = "concertmirror08464.sv60BoostDuration", command_name = "setBoostDuration",
      argument_name = "boostDuration", mapping_name = "boost_duration" },
    { capability_id = "concertmirror08464.sv60ComfortTemperature", command_name = "setComfortTemperature",
      argument_name = "comfortTemperature", mapping_name = "comfort_set_temp" },
    { capability_id = "concertmirror08464.sv60EcoTemperature", command_name = "setEcoTemperature",
      argument_name = "ecoTemperature", mapping_name = "eco_set_temp" },
    { capability_id = "concertmirror08464.sv60AntifreezeTemperature", command_name = "setAntifreezeTemperature",
      argument_name = "antifreezeTemperature", mapping_name = "antifreeze_set_temp" },
    { capability_id = "concertmirror08464.sv60AntifreezeEnabled", command_name = "setAntifreezeEnabled",
      argument_name = "antifreezeEnabled", mapping_name = "antifreeze_enabled" },
  },
  tuya.dp_enum(2, { name = "mode", emit = emit.sv60Mode(), lookup = {
    Standby = 0, Anti_forst = 1, eco = 2, Comfort = 3, auto = 4, on = 5,
  } }),
  tuya.dp_enum(3, { name = "valve_work_state_raw", read_only = true,
    emit = reported_range(0, 1, emit.sv60ValveWorkCode()) }),
  tuya.dp_current_heating_setpoint(4, setpoint),
  tuya.dp_local_temperature(5, { scale = 10, read_only = true, emit = emit.temperature("C") }),
  tuya.dp_battery(6, { read_only = true, emit = emit.battery() }),
  binary_setting(7, "child_lock", "locked", "unlocked", emit.sv60ChildLock()),
  tuya.dp_numeric(9, bounded_numeric("upper_temp", 20, 35, 0.5, 10, emit.sv60UpperTemperature())),
  tuya.dp_numeric(10, bounded_numeric("lower_temp", 5, 15, 0.5, 10, emit.sv60LowerTemperature())),
  binary_setting(14, "window_check", "on", "off", emit.sv60WindowDetection()),
  tuya.dp_enum(15, { name = "window_state_raw", read_only = true,
    emit = reported_range(0, 1, emit.sv60WindowStateCode()) }),
  tuya.dp_local_temperature_calibration(47, bounded_numeric("temp_correction", -10, 10, 0.1, 10, emit.sv60TemperatureCorrection())),
  tuya.dp_string(109, diagnostic("mfg_model", tuya.DP_TYPE_STRING, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60MfgModel", 1)
    return capability.mfgModel({ value = value })
  end, diagnostic_text)),
  tuya.dp_enum(110, { name = "motor_thrust_raw", read_only = true, emit = emit.sv60MotorThrustCode() }),
  tuya.dp_enum(111, { name = "brightness", emit = emit.sv60Brightness(), lookup = { high = 0, mid = 1, low = 2 } }),
  tuya.dp_numeric(112, diagnostic("app_command_timestamp", tuya.DP_TYPE_VALUE, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60AppTimestampRaw", 1)
    return capability.appTimestampRaw({ value = value })
  end)),
  tuya.dp_enum(113, { name = "screen_orientation", emit = emit.sv60ScreenOrientation(), lookup = { up = 0, down = 1, left = 2, right = 3 } }),
  tuya.dp_numeric(114, { name = "valve_open_degree", scale = 10, read_only = true,
    emit = reported_range(0, 100, emit.sv60ValveOpening()) }),
  tuya.dp_numeric(115, diagnostic("switch_wrap", tuya.DP_TYPE_VALUE, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60SwitchWrap", 1)
    return capability.switchWrap({ value = value })
  end, divide_by_ten)),
  tuya.dp_string(116, diagnostic("motor_data", tuya.DP_TYPE_STRING, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60MotorData", 1)
    return capability.motorData({ value = value })
  end, diagnostic_text)),
  tuya.dp_numeric(117, bounded_numeric("vacation_duration", 0, 364, 1, 1, emit.sv60VacationDuration())),
  tuya.dp_numeric(118, bounded_numeric("boost_duration", 0, 120, 1, 1, emit.sv60BoostDuration())),
  tuya.dp_comfort_temperature(119, bounded_numeric("comfort_set_temp", 5, 35, 0.5, 10, emit.sv60ComfortTemperature())),
  tuya.dp_eco_temperature(120, bounded_numeric("eco_set_temp", 5, 35, 0.5, 10, emit.sv60EcoTemperature())),
  tuya.dp_numeric(121, bounded_numeric("antifreeze_set_temp", 0.5, 35, 0.5, 10, emit.sv60AntifreezeTemperature())),
  binary_setting(122, "antifreeze_enabled", "on", "off", emit.sv60AntifreezeEnabled()),
  tuya.dp_numeric(124, diagnostic("temporary_start_time", tuya.DP_TYPE_VALUE, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60TemporaryStartRaw", 1)
    return capability.temporaryStartRaw({ value = value })
  end)),
  tuya.dp_bitmap(125, diagnostic("support_features", tuya.DP_TYPE_BITMAP, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60SupportFeatureMask", 1)
    return capability.supportFeatureMask({ value = value })
  end, bitmap_from_device)),
  tuya.dp_bitmap(126, diagnostic("app_features", tuya.DP_TYPE_BITMAP, function(_, value)
    local capability = capabilities.get_capability_definition("concertmirror08464.sv60AppFeatureMask", 1)
    return capability.appFeatureMask({ value = value })
  end, bitmap_from_device)),
  tuya.dp_enum(127, { name = "system_mode_raw", read_only = true, emit = emit.sv60SystemModeCode() }),
}, ef00.ts0601_fingerprints({ "_TZE204_wo2axd51" }))

return {
  id = "ef00.thermostats.sv60_tvr",
  registrations = registrations,
}
