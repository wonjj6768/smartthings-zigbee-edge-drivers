local MAIN_COMPONENT = "main"
local TYPE_STRING = "string"
local TYPE_NUMBER = "number"
local TYPE_FUNCTION = "function"
local TYPE_TABLE = "table"

local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local registry = require "core.registry"
local custom_capabilities = require "runtime.capability_metadata"
local capabilities = require "st.capabilities"
local device_lib = require "st.device"
local data_types = require "st.zigbee.data_types"
local generated_clusters = require "st.zigbee.generated.zcl_clusters"
local standard_invalid = require "runtime.standard_invalid"
local component_mapping = require "app.component_mapping"
local custom_capability_runtime_factory = require "app.custom_capability_runtime"
local battery_refresh = require "runtime.battery_refresh"
local energy_reset = require "runtime.energy_reset"
local switch_command_router = require "app.switch_command_router"
local switch_default_on = require "st.zigbee.defaults.switch_defaults.on"
local switch_default_off = require "st.zigbee.defaults.switch_defaults.off"

local power_poll_interval_metadata = custom_capabilities.by_emit_name.power_poll_interval
-- BUILD_FEATURE ir_commands BEGIN
-- CONTRACT_SECTION ir_metadata
local learn_ir_code_metadata = custom_capabilities.by_emit_name.learn_ir_code
local ir_code_to_send_metadata = custom_capabilities.by_emit_name.ir_code_to_send

-- BUILD_FEATURE ir_commands END
-- BUILD_FEATURE window_shade_commands BEGIN
-- CONTRACT_SECTION shade_constants
local WINDOW_SHADE_PRESET_LEVEL_KEY = "_presetLevel"
local DEFAULT_WINDOW_SHADE_PRESET_LEVEL = 50
-- BUILD_FEATURE window_shade_commands END
-- BUILD_FEATURE ef00_power_polling BEGIN
-- CONTRACT_SECTION poll_constants
local EF00_POWER_POLL_INTERVAL_FIELD = "_tuya_power_poll_interval_seconds"
local EF00_DEFAULT_POWER_POLL_INTERVAL = 300
local EF00_POWER_POLL_INTERVAL_MIN = 5
local EF00_POWER_POLL_INTERVAL_MAX = 3600
local EF00_POWER_POLL_INTERVAL_STEP = 5
local EF00_POWER_POLL_INTERVAL_UNIT = "s"
-- BUILD_FEATURE ef00_power_polling END
local IAS_WARNING_DEVICE_CLUSTER = 0x0502
local IAS_WARNING_MODE_STOP = 0x00
local IAS_WARNING_MODE_EMERGENCY = 0x03
local IAS_WARNING_LEVEL_LOW = 0x00
local IAS_WARNING_LEVEL_VERY_HIGH = 0x03
local DEFAULT_IAS_WARNING_DURATION = 300
-- BUILD_FEATURE stateless_level_steps BEGIN
-- CONTRACT_SECTION step_constants
local STATELESS_SWITCH_LEVEL_STEP_ID = "statelessSwitchLevelStep"
local STATELESS_SWITCH_LEVEL_STEP_COMMAND = "stepLevel"
-- BUILD_FEATURE stateless_level_steps END
-- Zigbee Device_annce ZDO cluster. The SDK parses unknown ZDO bodies as a
-- GenericBody, but still dispatches them by cluster ID, so the payload is not
-- needed for this opt-in Tuya state query.
local DEVICE_ANNOUNCE_CLUSTER_ID = 0x0013


local preset_cache = setmetatable({}, { __mode = "k" })

local function register_all_zcl_mappings()
  local all_definitions = registry.all()
  local additional_zcl_profiles = {}
  local function register(definition)
      -- Only families loaded by this package opt in to additional RX profiles.
      for _, profile_id in ipairs(definition.additional_zcl_profiles or {}) do
        additional_zcl_profiles[profile_id] = true
      end
      if definition.zcl_clusters then
        zcl.register_attributes_from_mappings(definition.zcl_clusters)
        zcl.register_cluster_commands_from_mappings(definition.zcl_clusters)
        zcl.prepare_mappings(definition.zcl_clusters)
      end
      for _, variant in ipairs(definition.device_variants or {}) do register(variant.definition) end
  end
  for _, by_model in pairs(all_definitions) do
    for _, definition in pairs(by_model) do
      register(definition)
    end
  end
  return additional_zcl_profiles
end

local additional_zcl_profiles = register_all_zcl_mappings()

local function get_preset(device)
  local cached = preset_cache[device]
  -- BUILD_FEATURE dynamic_endpoint_children BEGIN
  -- Verified children cache their parent's contract without a Zigbee identity.
  if cached and cached._definition == nil then return cached end
  -- Never use the Zigbee identity on an unverified or quarantined card.
  if device.parent_assigned_child_key ~= nil or
      (device.network_type ~= nil and device.network_type == device_lib.NETWORK_TYPE_CHILD) then return nil end
  -- BUILD_FEATURE dynamic_endpoint_children END

  local manufacturer = device:get_manufacturer()
  local model = device:get_model()
  if not manufacturer or not model then
    return nil
  end

  local definition = registry.find(manufacturer, model, device)
  if not definition then
    return nil
  end
  if cached and cached._definition == definition then return cached end

  local preset = tuya.build_base_preset(definition)
  for key, value in pairs(definition) do
    if key ~= "fingerprints" and preset[key] == nil then
      preset[key] = value
    end
  end
  if preset.zcl_clusters then
    zcl.prepare_mappings(preset.zcl_clusters)
  end
  preset._definition = definition
  preset_cache[device] = preset
  return preset
end

local function handle_device_announce(_, device)
  local preset = get_preset(device)
  if preset == nil then
    return false
  end

  return preset:apply_announce(device)
end

battery_refresh.set_requester(function(device)
  local mappings = get_preset(device).zcl_clusters
  if zcl.find_mapping(mappings, 0x0001, 0x0020) == nil then
    local percentage = zcl.find_mapping(mappings, 0x0001, 0x0021)
    if percentage ~= nil then
      return zcl.read_mapping(device, percentage, {endpoint = device:get_endpoint(0x0001)})
    end
  end
  return zcl.read_attribute(device, 0x0001, 0x0020, device:get_endpoint(0x0001))
end, function(device)
  local preset = get_preset(device)
  return preset ~= nil and preset.zcl_clusters ~= nil and
    zcl.has_cluster(preset.zcl_clusters, zcl.CLUSTER_POWER_CONFIGURATION)
end)

-- BUILD_FEATURE ef00_power_polling BEGIN
-- CONTRACT_SECTION poll_helpers
local is_callable = require("runtime.capability_support").is_callable

local function profile_supports_main_capability(device, capability_id)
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

local function clamp_ef00_power_poll_interval(value)
  local numeric = tonumber(value)
  if numeric == nil then
    return nil
  end

  numeric = math.floor(numeric + 0.5)
  if numeric < EF00_POWER_POLL_INTERVAL_MIN then
    numeric = EF00_POWER_POLL_INTERVAL_MIN
  elseif numeric > EF00_POWER_POLL_INTERVAL_MAX then
    numeric = EF00_POWER_POLL_INTERVAL_MAX
  end

  local remainder = numeric % EF00_POWER_POLL_INTERVAL_STEP
  if remainder ~= 0 then
    numeric = numeric - remainder
    if numeric < EF00_POWER_POLL_INTERVAL_MIN then
      numeric = EF00_POWER_POLL_INTERVAL_MIN
    end
  end

  return numeric
end

local function supports_ef00_power_polling(device, preset)
  return type(preset) == TYPE_TABLE
    and preset.zcl_clusters == nil
    and type(preset.datapoints) == TYPE_TABLE
    and power_poll_interval_metadata ~= nil
    and profile_supports_main_capability(device, power_poll_interval_metadata.capability_id)
end

local function resolved_ef00_power_poll_interval(device, preset)
  local override = clamp_ef00_power_poll_interval(device:get_field(EF00_POWER_POLL_INTERVAL_FIELD))
  local family_default = clamp_ef00_power_poll_interval(preset and preset.default_power_poll_interval_seconds)
  return override or family_default or EF00_DEFAULT_POWER_POLL_INTERVAL
end

local function emit_ef00_power_polling_state(device, preset)
  if not supports_ef00_power_polling(device, preset) then
    return false
  end

  local capability = capabilities[power_poll_interval_metadata.capability_id]
  local attribute = capability and capability[power_poll_interval_metadata.attribute_name] or nil
  if not is_callable(attribute) and capability and type(capability.attributes) == TYPE_TABLE then
    attribute = capability.attributes[power_poll_interval_metadata.attribute_name]
  end
  if not is_callable(attribute) then
    return false
  end

  local range_attribute = capability and capability[power_poll_interval_metadata.range_attribute_name] or nil
  if not is_callable(range_attribute) and capability and type(capability.attributes) == TYPE_TABLE then
    range_attribute = capability.attributes[power_poll_interval_metadata.range_attribute_name]
  end
  if is_callable(range_attribute) then
    device:emit_event(range_attribute({
      value = {
        minimum = EF00_POWER_POLL_INTERVAL_MIN,
        maximum = EF00_POWER_POLL_INTERVAL_MAX,
        step = EF00_POWER_POLL_INTERVAL_STEP,
      },
      unit = EF00_POWER_POLL_INTERVAL_UNIT,
    }))
  end

  device:emit_event(attribute({
    value = resolved_ef00_power_poll_interval(device, preset),
    unit = EF00_POWER_POLL_INTERVAL_UNIT,
  }))

  return true
end

local function start_ef00_power_polling(device, preset)
  if not supports_ef00_power_polling(device, preset) then
    return false
  end

  preset:start_query_timer(device, resolved_ef00_power_poll_interval(device, preset))
  emit_ef00_power_polling_state(device, preset)
  return true
end

-- BUILD_FEATURE ef00_power_polling END
-- BUILD_FEATURE window_shade_commands BEGIN
-- CONTRACT_SECTION shade_helpers
local function shade_preset_field_key(component_id)
  return string.format("%s:%s", WINDOW_SHADE_PRESET_LEVEL_KEY, tostring(component_id or MAIN_COMPONENT))
end

local function resolve_window_shade_preset_level(device, component_id)
  component_id = component_id or MAIN_COMPONENT

  local latest = device:get_latest_state(component_id, capabilities.windowShadePreset.ID, "position")
  if type(latest) == TYPE_NUMBER then
    return latest
  end

  local stored = device:get_field(shade_preset_field_key(component_id))
  if type(stored) ~= TYPE_NUMBER then
    stored = device:get_field(WINDOW_SHADE_PRESET_LEVEL_KEY)
  end
  if type(stored) == TYPE_NUMBER then
    return stored
  end

  local preference = device.preferences and device.preferences.presetPosition or nil
  if type(preference) == TYPE_NUMBER then
    return preference
  end

  return DEFAULT_WINDOW_SHADE_PRESET_LEVEL
end

local function emit_window_shade_preset_state(device)
  for _, component_id in ipairs(component_mapping.sorted_profile_component_ids(device)) do
    if device:supports_capability_by_id(capabilities.windowShadePreset.ID, component_id) then
      device:emit_component_event(
        { id = component_id },
        capabilities.windowShadePreset.position(resolve_window_shade_preset_level(device, component_id))
      )
    end
  end
end

-- BUILD_FEATURE window_shade_commands END
local function emit_button_metadata(device, definition)
  if type(definition) ~= TYPE_TABLE or type(definition.button_actions) ~= TYPE_TABLE then
    return
  end

  local supported_values = definition.button_actions

  for _, component_id in ipairs(component_mapping.sorted_profile_component_ids(device)) do
    if device:supports_capability_by_id(capabilities.button.ID, component_id) then
      device:emit_component_event({ id = component_id }, capabilities.button.supportedButtonValues(supported_values))
      device:emit_component_event({ id = component_id }, capabilities.button.numberOfButtons({ value = 1 }))
    end
  end
end


local function ef00_handler(_, device, zigbee_message)
  local preset = get_preset(device)
  if preset then
    preset:apply_message(device, zigbee_message)
  end
end

local function build_cluster_handlers()
  local handlers = {
    [tuya.EF00_CLUSTER] = {
      [tuya.GET_DATA] = ef00_handler,
      [tuya.SET_DATA_RESPONSE] = ef00_handler,
      [tuya.REPORT_STATUS] = ef00_handler,
      [tuya.ACTIVE_STATUS_REPORT] = ef00_handler,
      [tuya.SET_TIME] = ef00_handler,
      [tuya.CONNECTION_STATUS] = ef00_handler,
      [tuya.MCU_VERSION_RESPONSE] = ef00_handler,
    },
  }

  local zcl_cluster_handlers = zcl.build_zigbee_cluster_handlers(get_preset)
  for cluster_id, command_handlers in pairs(zcl_cluster_handlers) do
    handlers[cluster_id] = handlers[cluster_id] or {}
    for command_id, handler in pairs(command_handlers) do
      handlers[cluster_id][command_id] = handler
    end
  end

  return handlers
end

-- { capability_id, command_name, mapping_name, value, turn_on_first? }
-- value가 문자열이면 command.args[value]에서 추출, 그 외는 고정값

local command_definitions = {
  { capabilities.switch.ID,                    "on",                 "switch",                   true },
  { capabilities.switch.ID,                    "off",                "switch",                   false },
  { capabilities.audioVolume.ID,               "setVolume",          "volume",                   "volume" },
-- BUILD_FEATURE door_valve_commands BEGIN
-- CONTRACT_SECTION door_valve_command_rows
  { capabilities.doorControl.ID,               "open",               "door_control",             true },
  { capabilities.doorControl.ID,               "close",              "door_control",             false },
  { capabilities.valve.ID,                     "open",               "valve",                    "open" },
  { capabilities.valve.ID,                     "close",              "valve",                    "closed" },
-- BUILD_FEATURE door_valve_commands END
  { capabilities.switchLevel.ID,               "setLevel",           "brightness",               "level" },
-- BUILD_FEATURE window_shade_commands BEGIN
-- CONTRACT_SECTION shade_command_rows
  { capabilities.windowShade.ID,               "open",               "cover_state",              "open" },
  { capabilities.windowShade.ID,               "close",              "cover_state",              "close" },
  { capabilities.windowShade.ID,               "pause",              "cover_state",              "stop" },
  { capabilities.windowShadeLevel.ID,          "setShadeLevel",      "cover_position",           "shadeLevel" },
  { capabilities.windowShadeTiltLevel.ID,      "setShadeTiltLevel",  "cover_tilt",               "level" },
-- BUILD_FEATURE window_shade_commands END
  { capabilities.thermostatHeatingSetpoint.ID,  "setHeatingSetpoint", "current_heating_setpoint", "setpoint" },
  { capabilities.thermostatCoolingSetpoint.ID,  "setCoolingSetpoint", "current_cooling_setpoint", "setpoint" },
  { capabilities.thermostatMode.ID,            "setThermostatMode",  "system_mode",              "mode" },
  { capabilities.thermostatMode.ID,            "auto",               "system_mode",              "auto" },
  { capabilities.thermostatMode.ID,            "cool",               "system_mode",              "cool" },
  { capabilities.thermostatMode.ID,            "emergencyHeat",      "system_mode",              "emergency heat" },
  { capabilities.thermostatMode.ID,            "heat",               "system_mode",              "heat" },
  { capabilities.thermostatMode.ID,            "off",                "system_mode",              "off" },
  { capabilities.fanMode.ID,                   "setFanMode",         "fan_mode",                 "fanMode" },
-- BUILD_FEATURE color_commands BEGIN
-- CONTRACT_SECTION color_command_rows
  { capabilities.colorTemperature.ID,          "setColorTemperature", "color_temperature",        "temperature", true },
  { capabilities.colorControl.ID,              "setHue",             "color_hue",                "hue", true },
  { capabilities.colorControl.ID,              "setSaturation",      "color_saturation",         "saturation", true },
  { capabilities.colorControl.ID,              "setColor",           "color",                    function(command)
    return command.args and command.args.color or nil
  end, true },
-- BUILD_FEATURE color_commands END
}

local delayed_read_definitions = {
  [capabilities.audioVolume.ID .. ":" .. capabilities.audioVolume.commands.setVolume.NAME] = {
    "volume",
  },
-- BUILD_FEATURE color_commands BEGIN
-- CONTRACT_SECTION color_follow_up_rows
  [capabilities.colorTemperature.ID .. ":" .. capabilities.colorTemperature.commands.setColorTemperature.NAME] = {
    "color_temperature",
  },
  [capabilities.colorControl.ID .. ":" .. capabilities.colorControl.commands.setHue.NAME] = {
    "color_hue",
  },
  [capabilities.colorControl.ID .. ":" .. capabilities.colorControl.commands.setSaturation.NAME] = {
    "color_saturation",
  },
  [capabilities.colorControl.ID .. ":" .. capabilities.colorControl.commands.setColor.NAME] = {
    "color_hue",
    "color_saturation",
  },
-- BUILD_FEATURE color_commands END
}

local function is_child_device(device)
  return type(device) == TYPE_TABLE and (
    device.network_type == device_lib.NETWORK_TYPE_CHILD or
    type(device.parent_assigned_child_key) == TYPE_STRING
  )
end

-- BUILD_FEATURE dynamic_endpoint_children BEGIN
local function schedule_unexpected_child_cleanup(driver, device, revalidate)
  if type(driver) ~= TYPE_TABLE or type(device) ~= TYPE_TABLE or type(driver.try_delete_device) ~= TYPE_FUNCTION then
    return
  end

  if device.thread ~= nil and type(device.thread.call_with_delay) == TYPE_FUNCTION then
    device.thread:call_with_delay(1, function()
      if type(revalidate) == TYPE_FUNCTION and revalidate() then return end
      driver:try_delete_device(device.id)
    end, string.format("delete unexpected child %s", tostring(device.id)))
    return
  end

  if type(revalidate) == TYPE_FUNCTION and revalidate() then return end
  driver:try_delete_device(device.id)
end
-- BUILD_FEATURE dynamic_endpoint_children FALLBACK
--| local function schedule_unexpected_child_cleanup(driver, device)
--|   if type(driver) ~= "table" or type(device) ~= "table" or type(driver.try_delete_device) ~= "function" then
--|     return
--|   end
--|
--|   if device.thread ~= nil and type(device.thread.call_with_delay) == "function" then
--|     device.thread:call_with_delay(1, function()
--|       driver:try_delete_device(device.id)
--|     end, string.format("delete unexpected child %s", tostring(device.id)))
--|     return
--|   end
--|
--|   driver:try_delete_device(device.id)
--| end
-- BUILD_FEATURE dynamic_endpoint_children END

-- BUILD_FEATURE dynamic_endpoint_children BEGIN
local child_mapping_allowed
-- BUILD_FEATURE dynamic_endpoint_children END

local function send(device, command, name, value)
  local preset = get_preset(device)
  -- BUILD_FEATURE dynamic_endpoint_children BEGIN
  if preset == nil or not child_mapping_allowed(preset, device, name) then
  -- BUILD_FEATURE dynamic_endpoint_children FALLBACK
  --| if preset == nil then
  -- BUILD_FEATURE dynamic_endpoint_children END
    return false
  end

  local handled = false

  if preset.datapoints then
    handled = preset:send_named_mapping(device, name, value, {
      component_id = command.component,
    }) or handled
  end

  if preset.zcl_clusters then
    handled = zcl.send_named_command(device, preset.zcl_clusters, name, value, {
      component_id = command.component,
      zcl_clusters = preset.zcl_clusters,
      transition_time = name == "brightness" and command.args and command.args.rate or nil,
    }) or handled
  end

  if not handled and preset.protocol_writers and preset.protocol_writers[name] then
    handled = preset.protocol_writers[name](device, value, command) == true
  end

  return handled
end

local function resolve_definition(device)
  return registry.find(device:get_manufacturer(), device:get_model(), device)
end

-- BUILD_FEATURE dynamic_endpoint_children BEGIN
local function resolve_expected_child_definition(driver, device)
  if not is_child_device(device) or type(driver) ~= TYPE_TABLE or
      type(driver.get_device_info) ~= TYPE_FUNCTION then
    return nil
  end

  local parent = driver:get_device_info(device.parent_device_id)
  if parent == nil or is_child_device(parent) or type(parent.get_manufacturer) ~= TYPE_FUNCTION or
      type(parent.get_model) ~= TYPE_FUNCTION then return nil end

  return resolve_definition(parent), parent
end

local function activate_expected_child(driver, device)
  local definition, parent = resolve_expected_child_definition(driver, device)
  local expected = definition ~= nil and definition.allow_child_devices == true
  if expected and type(definition.is_expected_child) == TYPE_FUNCTION then
    expected = definition.is_expected_child(parent, device, definition) == true
  end
  if not expected then return false end

  -- Edge children do not carry a reliable Zigbee manufacturer/model pair.
  -- Cache the verified parent definition for child commands and refresh.
  -- Map the parent first: a child command can run before the parent's init,
  -- and an unmapped component would go to the parent's default endpoint.
  component_mapping.apply(parent, definition)
  preset_cache[device] = definition
  if type(definition.child_runtime_start) == TYPE_FUNCTION then
    definition.child_runtime_start(device, definition, parent)
  end
  return true
end

-- A manually selected card can be restored before its parent. Never send it
-- through destructive endpoint cleanup. The normal DALI path remains separate.
local function preserve_manual_child(driver, device)
  local definition = resolve_expected_child_definition(driver, device)
  if definition and definition.manual_child_prefix then return true end
  local key = device.parent_assigned_child_key
  if type(key) ~= TYPE_STRING then return false end
  for _, by_model in pairs(registry.all()) do
    for _, candidate in pairs(by_model) do
      local prefix = candidate.manual_child_prefix
      if prefix and key:sub(1, #prefix) == prefix then
        return true
      end
    end
  end
  return false
end

local function restore_manual_children(driver, parent, definition)
  if not (definition and definition.manual_child_keys) or
      type(parent.get_child_by_parent_assigned_key) ~= TYPE_FUNCTION then return end
  for _, key in ipairs(definition.manual_child_keys) do
    local child = parent:get_child_by_parent_assigned_key(key)
    if child and child.parent_device_id == parent.id and child.parent_assigned_child_key == key then
      activate_expected_child(driver, child)
    end
  end
end

child_mapping_allowed = function(preset, device, name)
  if not is_child_device(device) then return true end
  return type(preset) == TYPE_TABLE and
    type(preset.child_command_allowed) == TYPE_FUNCTION and
    preset.child_command_allowed(device, name, preset) == true
end

local function schedule_dynamic_child_creation(driver, device, definition)
  if type(definition) ~= TYPE_TABLE or type(definition.create_child_devices) ~= TYPE_FUNCTION then
    return
  end

  local create = function()
    definition.create_child_devices(driver, device, definition)
  end
  if device.thread ~= nil and type(device.thread.call_with_delay) == TYPE_FUNCTION then
    device.thread:call_with_delay(1, create, "create dynamic endpoint children")
    return
  end

  create()
end
-- BUILD_FEATURE dynamic_endpoint_children END

local function uses_zcl_on_off(device)
  local preset = get_preset(device)
  return preset ~= nil and preset.zcl_clusters ~= nil and zcl.has_cluster(preset.zcl_clusters, zcl.CLUSTER_ON_OFF)
end

local function resolve_component_endpoint(device, component_id)
  if type(device) ~= TYPE_TABLE or type(device.get_endpoint_for_component_id) ~= TYPE_FUNCTION then
    return 1
  end

  local endpoint = device:get_endpoint_for_component_id(component_id or MAIN_COMPONENT)
  if type(endpoint) == TYPE_TABLE then
    endpoint = endpoint[1]
  end

  if type(endpoint) ~= TYPE_NUMBER then
    return 1
  end

  return endpoint
end

local function supports_ias_warning_device(device)
  local preset = get_preset(device)
  return preset ~= nil and preset.zcl_clusters ~= nil and zcl.has_cluster(preset.zcl_clusters, IAS_WARNING_DEVICE_CLUSTER)
end

local function emit_alarm_state(device, component_id, value)
  local target_component = component_id or MAIN_COMPONENT
  if type(device) ~= TYPE_TABLE or not device:supports_capability_by_id(capabilities.alarm.ID, target_component) then
    return
  end

  device:emit_component_event({ id = target_component }, capabilities.alarm.alarm[value]())
end

local function send_alarm_mapping(device, command, mode)
  local preset = get_preset(device)
  local value = mode ~= "off"
  if preset ~= nil and preset.alarm_command_modes == true then
    value = mode
  end
  return send(device, command, "alarm", value)
end

local function send_ias_warning_command(device, component_id, warning_mode, strobe_enabled, siren_level, duration)
  if not supports_ias_warning_device(device) then
    return false
  end

  local siren_configuration = generated_clusters.IASWD.types.SirenConfiguration(0)
  siren_configuration:set_warning_mode(warning_mode)
  siren_configuration:set_strobe(strobe_enabled and 1 or 0)
  siren_configuration:set_siren_level(siren_level)

  local endpoint = resolve_component_endpoint(device, component_id)
  local command = generated_clusters.IASWD.server.commands.StartWarning(
    device,
    siren_configuration,
    data_types.Uint16(duration or 0),
    data_types.Uint8(0),
    generated_clusters.IASWD.types.IaswdLevel(strobe_enabled and IAS_WARNING_LEVEL_VERY_HIGH or IAS_WARNING_LEVEL_LOW)
  )

  device:send(command:to_endpoint(endpoint))
  return true
end

local custom_capability_runtime = custom_capability_runtime_factory.create({
  get_preset = get_preset,
  send = send,
  resolve_definition = resolve_definition,
})

local function configure_preset(driver, device, preset)
  if preset == nil then
    return
  end

  if type(preset.configure) == TYPE_FUNCTION then
    preset.configure(driver, device)
  end

  preset:start_configuration(device, driver)
  if preset.zcl_clusters and preset.zcl_configure ~= false then
    zcl.start_configuration(device, preset.zcl_clusters)
  end
  if type(preset.zcl_initial_writes) == TYPE_TABLE then
    for _, item in ipairs(preset.zcl_initial_writes) do
      zcl.send_named_command(device, preset.zcl_clusters, item.name, item.value)
    end
  end
end

local function start_preset_runtime(device, preset)
  if preset and preset.zcl_clusters then
    zcl.start_runtime(device, preset.zcl_clusters)
    zcl.emit_power_polling_state(device, preset.zcl_clusters)
-- BUILD_FEATURE ir_commands BEGIN
-- CONTRACT_SECTION ir_initial_state
    if zcl.emit_ir_state ~= nil then
      zcl.emit_ir_state(device, preset)
    end
-- BUILD_FEATURE ir_commands END
    if device.thread ~= nil and type(device.thread.call_with_delay) == TYPE_FUNCTION then
      device.thread:call_with_delay(2, function()
        zcl.emit_power_polling_state(device, preset.zcl_clusters)
-- BUILD_FEATURE ir_commands BEGIN
-- CONTRACT_SECTION ir_delayed_state
        if zcl.emit_ir_state ~= nil then
          zcl.emit_ir_state(device, preset)
        end
-- BUILD_FEATURE ir_commands END
      end, "zcl initial power polling state")
    end
-- BUILD_FEATURE ef00_power_polling BEGIN
-- CONTRACT_SECTION poll_start
  else
    start_ef00_power_polling(device, preset)
-- BUILD_FEATURE ef00_power_polling END
  end

  if preset ~= nil and preset.configure_options ~= nil and
      preset.configure_options.query_interval_seconds ~= nil then
    preset:start_query_timer(device)
  end

  if preset ~= nil and type(preset.runtime_start) == TYPE_FUNCTION then
    preset.runtime_start(device, preset)
  end
end

local function refresh_runtime_metadata(device, definition, diagnose_bindings)
  custom_capability_runtime.refresh_definitions(device)
  if diagnose_bindings then
    custom_capability_runtime.diagnose_bindings(device)
  end

  emit_button_metadata(device, definition)
  custom_capability_runtime.emit_numeric_metadata(device, definition)
  custom_capability_runtime.emit_enum_metadata(device, definition)
end

local function schedule_follow_up_reads(device, component_id, mapping_names, delay_s)
  if type(mapping_names) ~= TYPE_TABLE or mapping_names[1] == nil or device.thread == nil or type(device.thread.call_with_delay) ~= TYPE_FUNCTION then
    return
  end

  local preset = get_preset(device)
  if preset == nil or preset.zcl_clusters == nil then
    return
  end

  device.thread:call_with_delay(delay_s or 2, function()
    for _, mapping_name in ipairs(mapping_names) do
      zcl.read_named_attribute(device, preset.zcl_clusters, mapping_name, {
        component_id = component_id,
      })
    end
  end, string.format("zcl delayed read %s", tostring(component_id or MAIN_COMPONENT)))
end

-- BUILD_FEATURE ef00_switch_feedback BEGIN
-- CONTRACT_SECTION feedback_helpers
local function emit_ef00_switch_state(device, component_id, value)
  local target_component = component_id or MAIN_COMPONENT
  if type(device) ~= TYPE_TABLE or not device:supports_capability_by_id(capabilities.switch.ID, target_component) then
    return
  end

  local event = value and capabilities.switch.switch.on() or capabilities.switch.switch.off()
  device:emit_component_event({ id = target_component }, event)
end

local function schedule_ef00_state_request(device, delay_s, label)
  if type(device) ~= TYPE_TABLE or device.thread == nil or type(device.thread.call_with_delay) ~= TYPE_FUNCTION then
    return
  end

  device.thread:call_with_delay(delay_s, function()
    local preset = get_preset(device)
    if preset ~= nil and preset.datapoints ~= nil then
      preset:send_state_request(device)
    end
  end, label or "ef00 delayed state request")
end

local function after_ef00_switch_command(device, command, value)
  local component_id = command and command.component or MAIN_COMPONENT
  local preset = get_preset(device)
  if preset == nil or preset.datapoints == nil then
    return
  end
  local named = preset and preset.named_mappings_by_name
  if named == nil and preset and preset.datapoints then
    named = tuya.build_named_map(preset.datapoints, "name")
  end
  local mapping = named and named.switch
  if mapping == nil or mapping.suppress_optimistic_state ~= true then
    emit_ef00_switch_state(device, component_id, value)
  end
  if preset.post_switch_state_query ~= false then
    schedule_ef00_state_request(device, 1, "ef00 switch state read 1s")
    schedule_ef00_state_request(device, 3, "ef00 switch state read 3s")
  end
end

-- BUILD_FEATURE ef00_switch_feedback FALLBACK
--| local function after_ef00_switch_command() end
-- BUILD_FEATURE ef00_switch_feedback END
-- BUILD_FEATURE stateless_level_steps BEGIN
-- CONTRACT_SECTION step_helpers
local function clamp_switch_level(value)
  local numeric = tonumber(value)
  if numeric == nil then
    return nil
  end

  numeric = math.floor(numeric + 0.5)
  if numeric < 0 then
    return 0
  end
  if numeric > 100 then
    return 100
  end
  return numeric
end

local function current_switch_level(device, component_id)
  if type(device) ~= TYPE_TABLE or type(device.get_latest_state) ~= TYPE_FUNCTION then
    return 0
  end

  local level = device:get_latest_state(component_id or MAIN_COMPONENT, capabilities.switchLevel.ID, "level")
  return clamp_switch_level(level) or 0
end

local function configured_minimum_switch_level(device, component_id)
  local target_component = component_id or MAIN_COMPONENT
  if type(device) ~= TYPE_TABLE then
    return 0
  end

  local preset = get_preset(device)
  local metadata = custom_capabilities.by_emit_name[
    preset and preset.minimum_brightness_capability or "ef00Ts0601MinimumBrightness"
  ]
  if type(metadata) ~= TYPE_TABLE or not device:supports_capability_by_id(metadata.capability_id, target_component) then
    return 0
  end

  local raw_minimum_state = device:get_latest_state(
    target_component,
    metadata.capability_id,
    metadata.attribute_name
  )
  local raw_minimum = tonumber(raw_minimum_state)
  if raw_minimum == nil or raw_minimum <= 0 then
    return 0
  end

  return clamp_switch_level(math.ceil(raw_minimum * 100 / metadata.default_range.maximum)) or 0
end

local function emit_switch_level_state(device, component_id, level)
  local target_component = component_id or MAIN_COMPONENT
  if type(device) ~= TYPE_TABLE or not device:supports_capability_by_id(capabilities.switchLevel.ID, target_component) then
    return
  end

  device:emit_component_event({ id = target_component }, capabilities.switchLevel.level(level))
end

local function handle_stateless_switch_level_step(device, command)
  local component_id = command and command.component or MAIN_COMPONENT
  local step_size = command and command.args and command.args.stepSize or nil
  step_size = tonumber(step_size)
  if step_size == nil then
    return
  end

  step_size = math.floor(step_size + 0.5)
  if step_size < -100 then
    step_size = -100
  elseif step_size > 100 then
    step_size = 100
  end

  local target_level = clamp_switch_level(current_switch_level(device, component_id) + step_size)
  if target_level == nil then
    return
  end
  local minimum_level = configured_minimum_switch_level(device, component_id)
  if target_level < minimum_level then
    target_level = minimum_level
  end

  if target_level > 0 then
    send(device, command, "switch", true)
  end

  local handled = send(device, command, "brightness", target_level)
  if target_level == 0 then
    handled = send(device, command, "switch", false) or handled
  end

  if handled then
    emit_switch_level_state(device, component_id, target_level)
    if target_level == 0 then
      after_ef00_switch_command(device, command, false)
    else
      after_ef00_switch_command(device, command, true)
    end
  end
end

-- BUILD_FEATURE stateless_level_steps END
local function build_capability_handlers()
  local handlers = {}

  for _, def in ipairs(command_definitions) do
    local cap_id, cmd_name, map_name, raw_value, turn_on_first = def[1], def[2], def[3], def[4], def[5]

    if handlers[cap_id] == nil then
      handlers[cap_id] = {}
    end

    handlers[cap_id][cmd_name] = function(_, device, command)
      local value = raw_value
      if type(raw_value) == TYPE_FUNCTION then
        value = raw_value(command)
      elseif type(raw_value) == TYPE_STRING and command.args and command.args[raw_value] ~= nil then
        value = command.args[raw_value]
      end

      local preset = get_preset(device)
      -- BUILD_FEATURE dynamic_endpoint_children BEGIN
      if not child_mapping_allowed(preset, device, map_name) then
        return
      end
      -- BUILD_FEATURE dynamic_endpoint_children END
      if turn_on_first and (preset == nil or preset.auto_on_before_light_command ~= false) then
        send(device, command, "switch", true)
      end

      local handled = send(device, command, map_name, value)
      if handled then
        local follow_up = delayed_read_definitions[cap_id .. ":" .. cmd_name]
        if follow_up ~= nil then
          schedule_follow_up_reads(device, command.component, follow_up, 2)
        end
      end
    end
  end

  custom_capability_runtime.register_handlers(handlers)

  -- Shared commands can have different family writers and arguments.
  -- Select the current device's contract when the command is invoked.
  local registered_family_commands = {}
  local function register_family_commands(definition)
      for _, family_command in ipairs(definition.capability_commands or {}) do
        local capability_id = family_command.capability_id
        local command_name = family_command.command_name
        local registration_key = capability_id .. ":" .. command_name
        if not registered_family_commands[registration_key] then
          registered_family_commands[registration_key] = true
          handlers[capability_id] = handlers[capability_id] or {}
          local fallback = handlers[capability_id][command_name]
          handlers[capability_id][command_name] = function(driver, device, command)
            local preset = get_preset(device)
            for _, own_command in ipairs(preset and preset.capability_commands or {}) do
              if own_command.capability_id == capability_id and own_command.command_name == command_name then
                local value = own_command.value
                if own_command.argument_name ~= nil then
                  value = command.args and command.args[own_command.argument_name] or nil
                end
                -- BUILD_FEATURE dynamic_endpoint_children BEGIN
                if own_command.manual_child == true then
                  local writer = preset.protocol_writers and preset.protocol_writers[own_command.mapping_name]
                  if is_child_device(device) or type(writer) ~= TYPE_FUNCTION then return false end
                  return writer(device, value, command, driver)
                end
                -- BUILD_FEATURE dynamic_endpoint_children END
                return send(device, command, own_command.mapping_name, value)
              end
            end
            if fallback ~= nil then return fallback(driver, device, command) end
          end
        end
      end
    for _, variant in ipairs(definition.device_variants or {}) do register_family_commands(variant.definition) end
  end
  for _, definitions_by_model in pairs(registry.all()) do
    for _, definition in pairs(definitions_by_model) do register_family_commands(definition) end
  end

  handlers[capabilities.switch.ID] = handlers[capabilities.switch.ID] or {}
  handlers[capabilities.switch.ID][capabilities.switch.commands.on.NAME] = function(driver, device, command)
    -- BUILD_FEATURE dynamic_endpoint_children BEGIN
    local child_contract = is_child_device(device) and preset_cache[device]
    if child_contract and type(child_contract.child_switch_command) == TYPE_FUNCTION then
      return child_contract.child_switch_command(device, command, true)
    end
    if not child_mapping_allowed(get_preset(device), device, "switch") then return end
    -- BUILD_FEATURE dynamic_endpoint_children END
    switch_command_router.route({
      driver = driver,
      device = device,
      command = command,
      value = true,
      uses_zcl_on_off = uses_zcl_on_off,
      send_named = send,
      begin_power_poll_burst = function(target_device)
        local preset = get_preset(target_device)
        if preset ~= nil and preset.zcl_clusters ~= nil and zcl.begin_power_poll_burst ~= nil then
          zcl.begin_power_poll_burst(target_device, preset.zcl_clusters)
        end
      end,
      after_ef00_switch_command = after_ef00_switch_command,
      default_handler = switch_default_on,
    })
  end
  handlers[capabilities.switch.ID][capabilities.switch.commands.off.NAME] = function(driver, device, command)
    -- BUILD_FEATURE dynamic_endpoint_children BEGIN
    local child_contract = is_child_device(device) and preset_cache[device]
    if child_contract and type(child_contract.child_switch_command) == TYPE_FUNCTION then
      return child_contract.child_switch_command(device, command, false)
    end
    if not child_mapping_allowed(get_preset(device), device, "switch") then return end
    -- BUILD_FEATURE dynamic_endpoint_children END
    switch_command_router.route({
      driver = driver,
      device = device,
      command = command,
      value = false,
      uses_zcl_on_off = uses_zcl_on_off,
      send_named = send,
      after_ef00_switch_command = after_ef00_switch_command,
      default_handler = switch_default_off,
    })
  end

-- BUILD_FEATURE stateless_level_steps BEGIN
-- CONTRACT_SECTION step_handler
  handlers[STATELESS_SWITCH_LEVEL_STEP_ID] = {
    [STATELESS_SWITCH_LEVEL_STEP_COMMAND] = function(_, device, command)
      handle_stateless_switch_level_step(device, command)
    end,
  }

-- BUILD_FEATURE stateless_level_steps END
  handlers[capabilities.alarm.ID] = {
    [capabilities.alarm.commands.off.NAME] = function(_, device, command)
      local handled = send_ias_warning_command(
        device, command.component, IAS_WARNING_MODE_STOP, false, IAS_WARNING_LEVEL_LOW, 0
      )
      if not handled then
        handled = send_alarm_mapping(device, command, "off")
      end
      if handled then
        emit_alarm_state(device, command.component, "off")
      end
    end,
    [capabilities.alarm.commands.siren.NAME] = function(_, device, command)
      local handled = send_ias_warning_command(
        device, command.component, IAS_WARNING_MODE_EMERGENCY, false,
        IAS_WARNING_LEVEL_VERY_HIGH, DEFAULT_IAS_WARNING_DURATION
      )
      if not handled then
        handled = send_alarm_mapping(device, command, "siren")
      end
      if handled then
        emit_alarm_state(device, command.component, "siren")
      end
    end,
    [capabilities.alarm.commands.strobe.NAME] = function(_, device, command)
      local handled = send_ias_warning_command(
        device, command.component, IAS_WARNING_MODE_STOP, true,
        IAS_WARNING_LEVEL_LOW, DEFAULT_IAS_WARNING_DURATION
      )
      if not handled then
        handled = send_alarm_mapping(device, command, "strobe")
      end
      if handled then
        emit_alarm_state(device, command.component, "strobe")
      end
    end,
    [capabilities.alarm.commands.both.NAME] = function(_, device, command)
      local handled = send_ias_warning_command(
        device, command.component, IAS_WARNING_MODE_EMERGENCY, true,
        IAS_WARNING_LEVEL_VERY_HIGH, DEFAULT_IAS_WARNING_DURATION
      )
      if not handled then
        handled = send_alarm_mapping(device, command, "both")
      end
      if handled then
        emit_alarm_state(device, command.component, "both")
      end
    end,
  }

-- BUILD_FEATURE window_shade_commands BEGIN
-- CONTRACT_SECTION shade_handlers
  handlers[capabilities.windowShadePreset.ID] = {
    [capabilities.windowShadePreset.commands.setPresetPosition.NAME] = function(_, device, command)
      local level = command.args and command.args.position or nil
      if type(level) ~= TYPE_NUMBER then
        return
      end

      device:set_field(shade_preset_field_key(command.component), level, { persist = true })
      device:emit_component_event({ id = command.component }, capabilities.windowShadePreset.position(level))
    end,
    [capabilities.windowShadePreset.commands.presetPosition.NAME] = function(_, device, command)
      local level = resolve_window_shade_preset_level(device, command.component)
      send(device, command, "cover_position", level)
    end,
  }

-- BUILD_FEATURE window_shade_commands END
  handlers[capabilities.energyMeter.ID] = handlers[capabilities.energyMeter.ID] or {}
  handlers[capabilities.energyMeter.ID][capabilities.energyMeter.commands.resetEnergyMeter.NAME] =
    energy_reset.handle_reset

  handlers[capabilities.refresh.ID] = {
    [capabilities.refresh.commands.refresh.NAME] = function(driver, device)
      local preset = get_preset(device)
      if preset == nil then
        return
      end
      -- BUILD_FEATURE dynamic_endpoint_children BEGIN
      if is_child_device(device) and type(preset.child_refresh) == TYPE_FUNCTION then
        preset.child_refresh(device, preset)
        return
      end
      if not is_child_device(device) and type(preset.parent_refresh) == TYPE_FUNCTION then
        preset.parent_refresh(device, preset)
        return
      end
      -- BUILD_FEATURE dynamic_endpoint_children END
      if type(preset.parent_refresh) == TYPE_FUNCTION then
        preset.parent_refresh(device, preset, driver)
        return
      end
      if preset.datapoints and preset.refresh_state_query ~= false then
        preset:send_state_request(device)
      end
      if preset.zcl_clusters then
        if type(preset.zcl_refresh_before_read_all) == TYPE_FUNCTION then
          preset.zcl_refresh_before_read_all(device, preset)
        end
        zcl.read_all_attributes(device, preset.zcl_clusters)
      end
    end,
  }

  if power_poll_interval_metadata ~= nil then
    handlers[power_poll_interval_metadata.capability_id] = handlers[power_poll_interval_metadata.capability_id] or {}
    handlers[power_poll_interval_metadata.capability_id][power_poll_interval_metadata.command_name] = function(_, device, command)
      local preset = get_preset(device)
      if preset == nil then
        return
      end

      local value = command.args and command.args[power_poll_interval_metadata.argument_name] or nil
      if preset.zcl_clusters ~= nil then
        zcl.set_power_poll_interval(device, preset.zcl_clusters, value)
        return
      end

-- BUILD_FEATURE ef00_power_polling BEGIN
-- CONTRACT_SECTION poll_command
      if not supports_ef00_power_polling(device, preset) then
        return
      end

      local interval = clamp_ef00_power_poll_interval(value)
      if interval == nil then
        return
      end

      device:set_field(EF00_POWER_POLL_INTERVAL_FIELD, interval, { persist = true })
      start_ef00_power_polling(device, preset)
-- BUILD_FEATURE ef00_power_polling END
    end
  end

-- BUILD_FEATURE ir_commands BEGIN
-- CONTRACT_SECTION ir_handlers
  if learn_ir_code_metadata ~= nil then
    handlers[learn_ir_code_metadata.capability_id] = handlers[learn_ir_code_metadata.capability_id] or {}
    handlers[learn_ir_code_metadata.capability_id][learn_ir_code_metadata.command_name] = function(_, device, command)
      local preset = get_preset(device)
      if preset == nil or preset.ir_controller ~= true then
        return
      end

      local value = command.args and command.args[learn_ir_code_metadata.argument_name] or nil
      if value == "start" then
        zcl.start_ir_learning(device, preset)
      elseif value == "stop" then
        zcl.stop_ir_learning(device, preset)
      end
    end
  end

  if ir_code_to_send_metadata ~= nil then
    handlers[ir_code_to_send_metadata.capability_id] = handlers[ir_code_to_send_metadata.capability_id] or {}
    handlers[ir_code_to_send_metadata.capability_id][ir_code_to_send_metadata.command_name] = function(_, device, command)
      local preset = get_preset(device)
      if preset == nil or preset.ir_controller ~= true then
        return
      end

      local args = command.args or {}
      local value = args[ir_code_to_send_metadata.argument_name]
      if type(value) ~= TYPE_STRING and type(args.value) == TYPE_STRING then
        value = args.value
      end
      if type(value) ~= TYPE_STRING or value == "" then
        return
      end

      zcl.send_ir_code(device, preset, value)
    end
  end

-- BUILD_FEATURE ir_commands END
  return handlers
end


local driver_template = {
  supported_capabilities = {},
  additional_zcl_profiles = additional_zcl_profiles,
  zigbee_handlers = {
    cluster = build_cluster_handlers(),
    global = zcl.build_zigbee_global_handlers(get_preset),
    attr = zcl.build_zigbee_attr_handlers(get_preset),
    zdo = {
      [DEVICE_ANNOUNCE_CLUSTER_ID] = handle_device_announce,
    },
  },
  lifecycle_handlers = {
    init = function(driver, device)
      if is_child_device(device) then
        -- BUILD_FEATURE dynamic_endpoint_children BEGIN
        if activate_expected_child(driver, device) then return end

        if preserve_manual_child(driver, device) then
          preset_cache[device] = nil
          if device.thread and type(device.thread.call_with_delay) == TYPE_FUNCTION then
            device.thread:call_with_delay(1, function()
              activate_expected_child(driver, device)
            end, "revalidate manual child")
          end
          return
        end
        schedule_unexpected_child_cleanup(driver, device, function()
          -- Without its parent there is no telling whether a child is expected.
          -- Keep it: the parent's init decides.
          return activate_expected_child(driver, device) or
            driver:get_device_info(device.parent_device_id) == nil
        end)
        return
        -- BUILD_FEATURE dynamic_endpoint_children FALLBACK
        --| schedule_unexpected_child_cleanup(driver, device)
        --| return
        -- BUILD_FEATURE dynamic_endpoint_children END
      end

      local definition = resolve_definition(device)
      local valid_parent_profiles = definition and definition.valid_parent_profiles
      if definition and definition.profile and device.profile.id ~= definition.profile and
          not (type(definition.parent_profile_matches) == TYPE_FUNCTION and definition.parent_profile_matches(device)) and
          (type(valid_parent_profiles) ~= TYPE_TABLE or valid_parent_profiles[device.profile.id] ~= true) then
        device:try_update_metadata({ profile = definition.profile })
      end

      component_mapping.apply(device, definition)
      refresh_runtime_metadata(device, definition, true)
      custom_capability_runtime.emit_driver_message(device, "Custom motion controls initialized.")
      local preset = get_preset(device)
      start_preset_runtime(device, preset)
      battery_refresh.start_daily(device)
-- BUILD_FEATURE window_shade_commands BEGIN
-- CONTRACT_SECTION shade_init
      emit_window_shade_preset_state(device)
-- BUILD_FEATURE window_shade_commands END
      custom_capability_runtime.maybe_request_initial_custom_state(device, preset)
      -- BUILD_FEATURE dynamic_endpoint_children BEGIN
      restore_manual_children(driver, device, definition)
      schedule_dynamic_child_creation(driver, device, definition)
      -- BUILD_FEATURE dynamic_endpoint_children END
    end,
    doConfigure = function(driver, device)
      -- BUILD_FEATURE dynamic_endpoint_children BEGIN
      if is_child_device(device) then
        return
      end
      -- BUILD_FEATURE dynamic_endpoint_children END
      configure_preset(driver, device, get_preset(device))
    end,
    driverSwitched = function(driver, device)
      -- BUILD_FEATURE dynamic_endpoint_children BEGIN
      if is_child_device(device) then
        return
      end
      -- BUILD_FEATURE dynamic_endpoint_children END
      local preset = get_preset(device)
      if preset == nil then
        return
      end

      configure_preset(driver, device, preset)
      device:try_update_metadata({ provisioning_state = "PROVISIONED" })
    end,
    infoChanged = function(driver, device, _, args)
      -- BUILD_FEATURE dynamic_endpoint_children BEGIN
      if is_child_device(device) then
        return
      end
      -- BUILD_FEATURE dynamic_endpoint_children END
      if not args.old_st_store then
        return
      end

      local definition = resolve_definition(device)
      local profile_changed = device.profile.id ~= args.old_st_store.profile.id

      if profile_changed then
        component_mapping.apply(device, definition)
        configure_preset(driver, device, get_preset(device))
      end

      local preset = get_preset(device)
      if definition ~= nil and type(definition.preferences_changed) == TYPE_FUNCTION then
        definition.preferences_changed(device, args.old_st_store.preferences, driver)
      end
      if preset then
        preset:apply_preferences_changed(device, args.old_st_store.preferences)
        if preset.zcl_clusters then
          zcl.emit_power_polling_state(device, preset.zcl_clusters)
-- BUILD_FEATURE ef00_power_polling BEGIN
-- CONTRACT_SECTION poll_info_changed
        else
          emit_ef00_power_polling_state(device, preset)
-- BUILD_FEATURE ef00_power_polling END
        end
      end

      battery_refresh.start_daily(device)
-- BUILD_FEATURE window_shade_commands BEGIN
-- CONTRACT_SECTION shade_info_changed
      emit_window_shade_preset_state(device)
-- BUILD_FEATURE window_shade_commands END
      refresh_runtime_metadata(device, definition, profile_changed)
    end,
  },
  capability_handlers = build_capability_handlers(),
  health_check = false,
}


local ZigbeeDriver = require "st.zigbee"
local driver = ZigbeeDriver("tuya-universal", driver_template)
local dispatcher = driver.zigbee_message_dispatcher
local dispatch = dispatcher.dispatch
function dispatcher:dispatch(driver, device, zb_rx, ...)
  standard_invalid.filter(zb_rx)
  if zcl.retry_reporting_on_rx then zcl.retry_reporting_on_rx(device, zb_rx) end
  local preset = get_preset(device)
  if preset and preset.zigbee_message_handler then
    preset.zigbee_message_handler(device, zb_rx)
  end
  if device:supports_capability_by_id(capabilities.signalStrength.ID, MAIN_COMPONENT) then
    local options = { visibility = { displayed = false } }
    device:emit_event(capabilities.signalStrength.lqi(zb_rx.lqi.value, options))
    if zb_rx.rssi.value <= 0 then
      device:emit_event(capabilities.signalStrength.rssi({ value = zb_rx.rssi.value, unit = "dBm" }, options))
    end
  end
  return dispatch(self, driver, device, zb_rx, ...)
end
driver:run()
