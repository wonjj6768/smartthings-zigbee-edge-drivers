local TYPE_STRING = "string"
local TYPE_NUMBER = "number"
local TYPE_TABLE = "table"

local capabilities = require "st.capabilities"
local custom_capabilities = require "runtime.capability_metadata"
local battery_refresh = require "runtime.battery_refresh"
local energy_reset = require "runtime.energy_reset"
local utf8_text = require "runtime.utf8_text"
local log = require "log"

local emit = {}
local last_power_response_time_definition = custom_capabilities.by_emit_name.last_power_response_time
local LAST_POWER_RESPONSE_AT_FIELD = "_tuya_last_power_response_at"
local LAST_POWER_RESPONSE_WAITING_TEXT = "waiting"

local is_callable = require("runtime.capability_support").is_callable

local function resolve_capability_attribute(capability_id, attribute_name)
  local capability = capabilities[capability_id]
  local attribute = capability and capability[attribute_name] or nil

  if not is_callable(attribute) and capability and type(capability.attributes) == TYPE_TABLE then
    attribute = capability.attributes[attribute_name]
  end

  return capability, attribute
end

local function resolve_numeric_value_limit(attribute, key)
  if type(attribute) ~= TYPE_TABLE or type(attribute.schema) ~= TYPE_TABLE then
    return nil
  end

  local schema = attribute.schema
  if type(schema.properties) ~= TYPE_TABLE or type(schema.properties.value) ~= TYPE_TABLE then
    return nil
  end

  local value_schema = schema.properties.value
  local limit_key = key or "maximum"
  if type(value_schema[limit_key]) == TYPE_NUMBER then
    return value_schema[limit_key]
  end

  return nil
end

local function supports_capability(device, capability_id)
  if type(device) ~= TYPE_TABLE or type(capability_id) ~= TYPE_STRING then
    return false
  end

  local components = device.profile and device.profile.components or nil
  local main = type(components) == TYPE_TABLE and components.main or nil
  local capability_list = type(main) == TYPE_TABLE and main.capabilities or nil
  if type(capability_list) ~= TYPE_TABLE then
    return false
  end

  for _, capability in ipairs(capability_list) do
    if type(capability) == TYPE_TABLE and capability.id == capability_id then
      return true
    end
  end

  return false
end

local function format_power_response_time(epoch)
  if type(epoch) ~= TYPE_NUMBER or epoch <= 0 then
    return LAST_POWER_RESPONSE_WAITING_TEXT
  end

  return os.date("!%Y-%m-%d %H:%M:%S UTC", epoch)
end

local function last_power_response_event(device)
  local definition = last_power_response_time_definition
  if type(definition) ~= TYPE_TABLE or not supports_capability(device, definition.capability_id) then
    return nil
  end

  local _, attribute = resolve_capability_attribute(definition.capability_id, definition.attribute_name)
  if not is_callable(attribute) then
    return nil
  end

  local epoch = os.time()
  if type(epoch) == TYPE_NUMBER then
    device:set_field(LAST_POWER_RESPONSE_AT_FIELD, epoch, { persist = false })
  end

  return attribute({
    value = format_power_response_time(device:get_field(LAST_POWER_RESPONSE_AT_FIELD)),
  })
end

local function log_missing_custom_binding(device, definition, reason)
  if type(device) ~= TYPE_TABLE or type(definition) ~= TYPE_TABLE then
    return
  end

  local key = string.format("__custom_emit_missing__:%s:%s", definition.capability_id or "unknown", reason or "unknown")
  if device.get_field ~= nil and device.set_field ~= nil and device:get_field(key) then
    return
  end

  if device.set_field ~= nil then
    device:set_field(key, true, { persist = false })
  end

  log.error(string.format(
    "[%s] Custom capability emit binding missing (%s): %s.%s",
    device.label or device.id or "device",
    reason or "unknown",
    definition.capability_id or "unknown",
    definition.attribute_name or "unknown"
  ))
end

function emit.all(...)
  local emitters = { ... }
  return function(device, value, dp_info, mapping_context)
    local events = {}

    for _, emitter in ipairs(emitters) do
      if type(emitter) == "function" then
        local event = emitter(device, value, dp_info, mapping_context)
        if type(event) == TYPE_TABLE and event[1] ~= nil then
          for _, item in ipairs(event) do
            events[#events + 1] = item
          end
        elseif event ~= nil then
          events[#events + 1] = event
        end
      end
    end

    if #events > 0 then
      return events
    end
  end
end


function emit.switch()
  return function(_, value)
    if value then
      return capabilities.switch.switch.on()
    else
      return capabilities.switch.switch.off()
    end
  end
end

function emit.contact()
  return function(_, value)
    if value then
      return capabilities.contactSensor.contact.open()
    else
      return capabilities.contactSensor.contact.closed()
    end
  end
end

function emit.motion()
  return function(_, value)
    if value then
      return capabilities.motionSensor.motion.active()
    else
      return capabilities.motionSensor.motion.inactive()
    end
  end
end

function emit.water()
  return function(_, value)
    if value then
      return capabilities.waterSensor.water.wet()
    else
      return capabilities.waterSensor.water.dry()
    end
  end
end

function emit.smoke()
  return function(_, value)
    if value then
      return capabilities.smokeDetector.smoke.detected()
    else
      return capabilities.smokeDetector.smoke.clear()
    end
  end
end

function emit.carbon_monoxide()
  return function(_, value)
    if value then
      return capabilities.carbonMonoxideDetector.carbonMonoxide.detected()
    else
      return capabilities.carbonMonoxideDetector.carbonMonoxide.clear()
    end
  end
end

function emit.tamper()
  return function(_, value)
    if value then
      return capabilities.tamperAlert.tamper.detected()
    else
      return capabilities.tamperAlert.tamper.clear()
    end
  end
end

function emit.presence()
  return function(_, value)
    if value then
      return capabilities.presenceSensor.presence.present()
    else
      return capabilities.presenceSensor.presence.not_present()
    end
  end
end

function emit.gas()
  return function(_, value)
    if value then
      return capabilities.gasDetector.gas.detected()
    else
      return capabilities.gasDetector.gas.clear()
    end
  end
end

function emit.hardware_fault()
  return function(_, value)
    if value then
      return capabilities.hardwareFault.hardwareFault.detected()
    end
    return capabilities.hardwareFault.hardwareFault.clear()
  end
end

function emit.valve()
  return function(_, value)
    if value ~= nil then
      return capabilities.valve.valve(value)
    end
  end
end

function emit.occupancy()
  return function(_, value)
    if value then
      return capabilities.occupancySensor.occupancy.occupied()
    else
      return capabilities.occupancySensor.occupancy.unoccupied()
    end
  end
end

function emit.acceleration()
  return function(_, value)
    if value then
      return capabilities.accelerationSensor.acceleration.active()
    else
      return capabilities.accelerationSensor.acceleration.inactive()
    end
  end
end

function emit.alarm()
  return function(_, value)
    if value == "strobe" then
      return capabilities.alarm.alarm.strobe()
    elseif value == "both" then
      return capabilities.alarm.alarm.both()
    elseif value == "off" then
      return capabilities.alarm.alarm.off()
    elseif value == "siren" or value then
      return capabilities.alarm.alarm.siren()
    else
      return capabilities.alarm.alarm.off()
    end
  end
end


function emit.temperature(unit)
  unit = unit or "C"
  return function(_, value)
    if value ~= nil then
      return capabilities.temperatureMeasurement.temperature({ value = value, unit = unit })
    end
  end
end

function emit.humidity()
  return function(_, value)
    if type(value) == TYPE_NUMBER and value >= 0 and value <= 100 then
      return capabilities.relativeHumidityMeasurement.humidity({ value = value })
    end
  end
end

function emit.battery()
  return function(device, value)
    if value ~= nil then
      battery_refresh.note_report(device)
      local clamped = value < 0 and 0 or (value > 100 and 100 or value)
      local rounded = math.floor(clamped + 0.5)
      return capabilities.battery.battery(rounded)
    end
  end
end

function emit.illuminance()
  return function(_, value)
    if value ~= nil then
      return capabilities.illuminanceMeasurement.illuminance({ value = value })
    end
  end
end

function emit.carbon_monoxide_level()
  return function(_, value)
    if value ~= nil then
      return capabilities.carbonMonoxideMeasurement.carbonMonoxideLevel({ value = value, unit = "ppm" })
    end
  end
end

function emit.atmospheric_pressure()
  return function(_, value)
    if value ~= nil then
      return capabilities.atmosphericPressureMeasurement.atmosphericPressure({ value = value, unit = "kPa" })
    end
  end
end

function emit.co2()
  return function(_, value)
    if value ~= nil then
      return capabilities.carbonDioxideMeasurement.carbonDioxide({ value = value, unit = "ppm" })
    end
  end
end

function emit.voc(unit)
  unit = unit or "ppb"
  return function(_, value)
    if value ~= nil then
      return capabilities.tvocMeasurement.tvocLevel({ value = value, unit = unit })
    end
  end
end

function emit.formaldehyde(unit)
  unit = unit or "mg/m^3"
  return function(_, value)
    if value ~= nil then
      return capabilities.formaldehydeMeasurement.formaldehydeLevel({ value = value, unit = unit })
    end
  end
end

function emit.pm25()
  return function(_, value)
    if value ~= nil then
      return capabilities.fineDustSensor.fineDustLevel({ value = value })
    end
  end
end

local function explicit_component_id(context)
  if type(context) ~= TYPE_TABLE then
    return nil
  end

  if type(context.component_id) == TYPE_STRING and context.component_id ~= "" then
    return context.component_id
  end

  if type(context.component) == TYPE_TABLE
    and type(context.component.id) == TYPE_STRING
    and context.component.id ~= "" then
    return context.component.id
  end

  return nil
end

local function mapped_component_id(context)
  if type(context) == TYPE_TABLE and type(context.component) == TYPE_STRING and context.component ~= "" then
    return context.component
  end

  return nil
end

function emit.power()
  return function(device, value, first_context, second_context)
    if value ~= nil then
      local power_event = capabilities.powerMeter.power({ value = value, unit = "W" })
      local response_event = last_power_response_event(device)
      if response_event ~= nil then
        local component_id = explicit_component_id(second_context)
          or explicit_component_id(first_context)
          or mapped_component_id(second_context)
          or mapped_component_id(first_context)
        if component_id ~= nil and component_id ~= "main" then
          device:emit_event(response_event)
          return power_event
        end
        return { power_event, response_event }
      end

      return power_event
    end
  end
end

function emit.energy()
  return function(device, value, first_context, second_context)
    if value ~= nil then
      local component_id = explicit_component_id(second_context)
        or explicit_component_id(first_context)
        or mapped_component_id(second_context)
        or mapped_component_id(first_context)

      return capabilities.energyMeter.energy({
        value = energy_reset.apply_report(device, value, component_id),
        unit = "kWh",
      })
    end
  end
end

function emit.voltage()
  return function(_, value)
    if value ~= nil then
      return capabilities.voltageMeasurement.voltage({ value = value, unit = "V" })
    end
  end
end

function emit.current()
  return function(_, value)
    if value ~= nil then
      return capabilities.currentMeasurement.current({ value = value, unit = "A" })
    end
  end
end

function emit.audio_volume()
  return function(_, value)
    if value ~= nil then
      local clamped = value < 0 and 0 or (value > 100 and 100 or value)
      return capabilities.audioVolume.volume(math.floor(clamped + 0.5))
    end
  end
end

function emit.level()
  return function(_, value)
    if value ~= nil then
      local clamped = value < 0 and 0 or (value > 100 and 100 or value)
      return capabilities.switchLevel.level(math.floor(clamped + 0.5))
    end
  end
end

function emit.shade_level()
  return function(_, value)
    if value ~= nil then
      return capabilities.windowShadeLevel.shadeLevel(value)
    end
  end
end

function emit.shade_tilt_level()
  return function(_, value)
    if value ~= nil then
      return capabilities.windowShadeTiltLevel.shadeTiltLevel(value)
    end
  end
end

function emit.shade_preset_position()
  return function(_, value)
    if value ~= nil then
      return capabilities.windowShadePreset.position(value)
    end
  end
end

function emit.heating_setpoint(unit)
  unit = unit or "C"
  return function(_, value)
    if value ~= nil then
      return capabilities.thermostatHeatingSetpoint.heatingSetpoint({ value = value, unit = unit })
    end
  end
end

function emit.cooling_setpoint(unit)
  unit = unit or "C"
  return function(_, value)
    if value ~= nil then
      return capabilities.thermostatCoolingSetpoint.coolingSetpoint({ value = value, unit = unit })
    end
  end
end


function emit.soil_moisture()
  return function(_, value)
    if value ~= nil then
      local clamped = value < 0 and 0 or (value > 100 and 100 or value)
      return capabilities["concertmirror08464.soilMoisture"].soilMoisture({ value = clamped, unit = "%" })
    end
  end
end

function emit.probe_temperature(unit)
  unit = unit or "C"
  return function(_, value)
    if value ~= nil then
      return capabilities["connectamber53538.probeTemperature"].temperature({ value = value, unit = unit })
    end
  end
end

function emit.soil_ec()
  return function(_, value)
    if value ~= nil then
      return capabilities["concertmirror08464.soilEc"].soilEc({ value = value, unit = "uS/cm" })
    end
  end
end

local function emit_numeric_custom(definition)
  return function(device, value)
    if value == nil then
      return
    end

    local clamped = value
    local minimum = definition.event_minimum or (definition.default_range and definition.default_range.minimum or nil)
    local maximum = definition.event_maximum or (definition.default_range and definition.default_range.maximum or nil)
    local _, attribute_fn = resolve_capability_attribute(definition.capability_id, definition.attribute_name)
    local schema_minimum = resolve_numeric_value_limit(attribute_fn, "minimum")
    local schema_maximum = resolve_numeric_value_limit(attribute_fn)
    if type(schema_minimum) == TYPE_NUMBER then
      if type(minimum) ~= TYPE_NUMBER or schema_minimum > minimum then
        minimum = schema_minimum
      end
    end
    if type(schema_maximum) == TYPE_NUMBER then
      if type(maximum) ~= TYPE_NUMBER or schema_maximum < maximum then
        maximum = schema_maximum
      end
    end

    if type(minimum) == TYPE_NUMBER and clamped < minimum then
      clamped = minimum
    end
    if type(maximum) == TYPE_NUMBER and clamped > maximum then
      clamped = maximum
    end

    local capability = capabilities[definition.capability_id]
    if not is_callable(attribute_fn) and capability and type(capability.attributes) == TYPE_TABLE then
      attribute_fn = capability.attributes[definition.attribute_name]
    end
    if not is_callable(attribute_fn) then
      if capability == nil then
        log_missing_custom_binding(device, definition, "capability")
      else
        log_missing_custom_binding(device, definition, "attribute")
      end
      return
    end

    local unit = definition.event_unit or (definition.default_range and definition.default_range.unit or nil)
    if unit ~= nil then
      return attribute_fn({ value = clamped, unit = unit })
    end

    return attribute_fn({ value = clamped })
  end
end

local function emit_enum_custom(definition)
  return function(device, value)
    if type(value) == "boolean" and type(definition.supported_values) == TYPE_TABLE then
      local has_on = false
      local has_off = false
      local has_normal = false
      local has_low = false
      local supported_count = 0
      for _, supported in ipairs(definition.supported_values) do
        supported_count = supported_count + 1
        if supported == "on" then
          has_on = true
        elseif supported == "off" then
          has_off = true
        elseif supported == "normal" then
          has_normal = true
        elseif supported == "low" then
          has_low = true
        end
      end
      if has_on and has_off then
        value = value and "on" or "off"
      elseif supported_count == 2 and has_normal and has_low then
        value = value and "low" or "normal"
      end
    end

    if type(value) ~= TYPE_STRING or value == "" then
      return
    end

    local capability, attribute_fn = resolve_capability_attribute(definition.capability_id, definition.attribute_name)
    if not is_callable(attribute_fn) then
      if capability == nil then
        log_missing_custom_binding(device, definition, "capability")
      else
        log_missing_custom_binding(device, definition, "attribute")
      end
      return
    end

    return attribute_fn({ value = value })
  end
end

local function emit_text_custom(definition, options)
  return function(device, value)
    if type(value) ~= TYPE_STRING or (value == "" and not (options and options.allow_empty)) then
      return
    end

    local capability, attribute_fn = resolve_capability_attribute(definition.capability_id, definition.attribute_name)
    if not is_callable(attribute_fn) then
      if capability == nil then
        log_missing_custom_binding(device, definition, "capability")
      else
        log_missing_custom_binding(device, definition, "attribute")
      end
      return
    end

    local maximum_length = definition.maximum_length or utf8_text.length(value)
    local message = utf8_text.truncate(value, maximum_length)
    if message == nil then
      return
    end
    return attribute_fn({ value = message })
  end
end

for _, definition in ipairs(custom_capabilities.numeric) do
  emit[definition.emit_name] = function()
    return emit_numeric_custom(definition)
  end
end

for _, definition in ipairs(custom_capabilities.enum) do
  emit[definition.emit_name] = function()
    return emit_enum_custom(definition)
  end
end

for _, definition in ipairs(custom_capabilities.text) do
  emit[definition.emit_name] = function(options)
    return emit_text_custom(definition, options)
  end
end

function emit.driver_message()
  return function(device, value)
    if type(value) == TYPE_STRING and value ~= "" then
      local definition = custom_capabilities.driver_message
      local capability, attribute_fn = resolve_capability_attribute(definition.capability_id, definition.attribute_name)
      if not is_callable(attribute_fn) then
        if capability == nil then
          log_missing_custom_binding(device, definition, "capability")
        else
          log_missing_custom_binding(device, definition, "attribute")
        end
        return
      end

      local maximum_length = definition.maximum_length or 512
      local message = utf8_text.truncate(value, maximum_length)
      if message == nil then
        return
      end
      return attribute_fn({ value = message })
    end
  end
end


function emit.thermostat_mode()
  return function(_, value)
    if value ~= nil then
      return capabilities.thermostatMode.thermostatMode(value)
    end
  end
end

function emit.thermostat_operating_state()
  return function(_, value)
    if value ~= nil then
      return capabilities.thermostatOperatingState.thermostatOperatingState(value)
    end
  end
end

function emit.fan_mode()
  return function(_, value)
    if value ~= nil then
      return capabilities.fanMode.fanMode(value)
    end
  end
end

function emit.color_temperature()
  return function(_, value)
    if value ~= nil then
      local clamped = value < 1 and 1 or (value > 30000 and 30000 or value)
      return capabilities.colorTemperature.colorTemperature(clamped)
    end
  end
end

function emit.color_hue()
  return function(_, value)
    if value ~= nil then
      local clamped = value < 0 and 0 or (value > 100 and 100 or value)
      return capabilities.colorControl.hue(clamped)
    end
  end
end

function emit.color_saturation()
  return function(_, value)
    if value ~= nil then
      local clamped = value < 0 and 0 or (value > 100 and 100 or value)
      return capabilities.colorControl.saturation(clamped)
    end
  end
end

function emit.shade_state()
  return function(_, value)
    if value ~= nil then
      return capabilities.windowShade.windowShade(value)
    end
  end
end


function emit.value(capability_attr, unit)
  return function(_, value)
    if value ~= nil then
      if unit then
        return capability_attr({ value = value, unit = unit })
      else
        return capability_attr(value)
      end
    end
  end
end

function emit.binary(capability_attr, true_val, false_val)
  return function(_, value)
    if value then
      return capability_attr(true_val)
    else
      return capability_attr(false_val)
    end
  end
end

return emit
