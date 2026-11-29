local TYPE_TABLE = "table"
local TYPE_FUNCTION = "function"
local TYPE_NUMBER = "number"

local function load_mapping_preset(zcl)

  local emit = require "capabilities.events.all"
  local data_types = require "st.zigbee.data_types"
  local zigbee_constants = require "st.zigbee.constants"
  local safe_xy_to_hsv = require "st.utils.safe_xy_to_hsv"

  local function merge_options(target, source)
    if type(target) ~= TYPE_TABLE then
      target = {}
    end

    if type(source) ~= TYPE_TABLE then
      return target
    end

    for key, value in pairs(source) do
      target[key] = value
    end

    return target
  end

  local function apply_defaults(target, defaults)
    if type(target) ~= TYPE_TABLE or type(defaults) ~= TYPE_TABLE then
      return target
    end

    for key, value in pairs(defaults) do
      if target[key] == nil then
        target[key] = value
      end
    end

    return target
  end

  local function optional_emit(name, ...)
    local factory = emit[name]
    if type(factory) == TYPE_FUNCTION then
      return factory(...)
    end
    return nil
  end

  local function normalize_preset_options(name_or_options, options)
    local resolved = {}

    if type(name_or_options) == "string" then
      resolved.name = name_or_options
    else
      merge_options(resolved, name_or_options)
    end

    merge_options(resolved, options)
    return resolved
  end

  local function build_lookup_pair(map, default_from, default_to, aliases)
    local reverse = {}
    for key, value in pairs(map) do
      reverse[value] = key
    end

    if type(aliases) == TYPE_TABLE then
      for alias, target in pairs(aliases) do
        if reverse[target] ~= nil then
          reverse[alias] = reverse[target]
        end
      end
    end

    return {
      from = function(value)
        local mapped = map[value]
        if mapped ~= nil then
          return mapped
        end

        if default_from ~= nil then
          return default_from
        end

        return value
      end,
      to = function(value)
        local mapped = reverse[value]
        if mapped ~= nil then
          return mapped
        end

        if default_to ~= nil then
          return default_to
        end

        return value
      end,
    }
  end

  local function clamp(value, min_value, max_value)
    if value < min_value then
      return min_value
    end

    if value > max_value then
      return max_value
    end

    return value
  end

  local function level_percent_pair()
    return {
      from = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor(clamp(value, 0, 254) * 100 / 254 + 0.5)
      end,
      to = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor(clamp(value, 0, 100) * 254 / 100 + 0.5)
      end,
    }
  end

  local function percent_254_pair()
    return {
      from = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor(clamp(value, 0, 254) * 100 / 254 + 0.5)
      end,
      to = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor(clamp(value, 0, 100) * 254 / 100 + 0.5)
      end,
    }
  end

  local function illuminance_measurement_pair()
    return {
      from = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        if value <= 0 then
          return 0
        end

      -- math.pow was removed in Lua 5.3, which the hub runtime uses.
      local lux = 10 ^ ((value - 1) / 10000)
      return math.floor(lux + 0.5)
      end,
      to = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        if value <= 0 then
          return 0
        end

        local raw = 10000 * (math.log(value) / math.log(10)) + 1
        return math.floor(raw + 0.5)
      end,
    }
  end

  local function thermostat_mode_pair()
    return build_lookup_pair({
      [0] = "off",
      [1] = "auto",
      [3] = "cool",
      [4] = "heat",
      [5] = "emergency heat",
    })
  end

  local function fan_mode_pair()
    return build_lookup_pair({
      [0]="off",
      [1]="low",
      [2]="medium",
      [3]="high",
      [4]="on",
      [5]="auto",
      [6]="turbo",
    })
  end

  local function indicator_mode_pair()
    return build_lookup_pair({
      [0] = "off",
      [1] = "off/on",
      [2] = "on/off",
      [3] = "on",
    }, nil, nil, {
      off_on = "off/on",
      on_off = "on/off",
      normal = "off/on",
      inverted = "on/off",
    })
  end

  local function power_on_behavior_pair()
    return build_lookup_pair({
      [0] = "off",
      [1] = "on",
      [2] = "previous",
    }, nil, nil, {
      restore = "previous",
    })
  end

  local function power_outage_memory_pair()
    return build_lookup_pair({
      [0] = "off",
      [1] = "on",
      [2] = "restore",
    }, nil, nil, {
      previous = "restore",
    })
  end

  local function switch_type_pair()
    return build_lookup_pair({
      [0] = "toggle",
      [1] = "state",
      [2] = "momentary",
    })
  end

  local function gen_on_off_switch_type_pair()
    return build_lookup_pair({
      [0] = "momentary",
      [1] = "toggle",
      [2] = "state",
    })
  end

  local function ts110e_switch_type_pair()
    return build_lookup_pair({
      [0] = "momentary",
      [1] = "toggle",
      [2] = "state",
    })
  end

  local function switch_mode_pair()
    return build_lookup_pair({
      [0] = "switch",
      [1] = "scene",
    })
  end

  local function operation_mode_pair()
    return build_lookup_pair({
      [0] = "command",
      [1] = "event",
    })
  end

  local function light_type_pair()
    return build_lookup_pair({
      [0] = "led",
      [1] = "incandescent",
      [2] = "halogen",
    })
  end

  local function on_off_pair()
    return build_lookup_pair({
      [0] = "off",
      [1] = "on",
    })
  end

  local function encode_uint16_le(value)
    local numeric = math.floor(clamp(tonumber(value) or 0, 0, 0xFFFF) + 0.5)
    return string.char(numeric & 0xFF, (numeric >> 8) & 0xFF)
  end

  local function encode_uint32_le(value)
    local numeric = math.floor(clamp(tonumber(value) or 0, 0, 0xFFFFFFFF) + 0.5)
    return string.char(numeric & 0xFF, (numeric >> 8) & 0xFF,
      (numeric >> 16) & 0xFF, (numeric >> 24) & 0xFF)
  end

  local function encode_uint32_be(value)
    local numeric = math.floor(clamp(tonumber(value) or 0, 0, 0xFFFFFFFF) + 0.5)
    return string.char((numeric >> 24) & 0xFF, (numeric >> 16) & 0xFF,
      (numeric >> 8) & 0xFF, numeric & 0xFF)
  end

  local function ts110e_brightness_limit_pair()
    return {
      from = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor(clamp(value, 0, 1000) * 254 / 1000 + 1 + 0.5)
      end,
      to = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor((clamp(value, 1, 255) - 1) * 1000 / 254 + 0.5)
      end,
    }
  end

  local function define_enum_attribute(cluster_id, attribute_id, defaults)
    return function(name_or_options, options)
      local resolved = normalize_preset_options(name_or_options, options)
      local converter = defaults.converter_factory()

      apply_defaults(resolved, {
        name = defaults.name,
        emit = defaults.emit,
        converter = converter,
        to_device = function(value)
          return converter.to(value)
        end,
        data_type = data_types.Enum8,
        write_type = data_types.Enum8,
        attribute_name = defaults.attribute_name,
        mfg_code = defaults.mfg_code,
        read_on_configure = true,
      })

      return zcl.cluster_attribute(cluster_id, attribute_id, resolved)
    end
  end

  local function read_latest_state(device, capability_id, attribute_name, default)
    if type(device) == TYPE_TABLE and type(device.get_latest_state) == TYPE_FUNCTION then
      local latest = device:get_latest_state("main", capability_id, attribute_name)
      if latest ~= nil then
        return latest
      end
    end

    return default
  end

  local function parse_threshold_entries(zb_rx)
    local body_bytes = zb_rx and zb_rx.body and zb_rx.body.zcl_body and zb_rx.body.zcl_body.body_bytes or nil
    if type(body_bytes) ~= "string" or #body_bytes < 4 then
      return nil
    end

    local entries = {}
    local index = 1
    while index + 3 <= #body_bytes do
      local key = string.byte(body_bytes, index)
      if key == nil then
        break
      end

      entries[key] = {
        state = string.byte(body_bytes, index + 1) or 0,
        value = (((string.byte(body_bytes, index + 2) or 0) * 256) + (string.byte(body_bytes, index + 3) or 0)),
      }
      index = index + 4
    end

    return entries
  end

  local function threshold_command_extractor(command_id, key, field)
    return function(zb_rx)
      local actual_command = zb_rx and zb_rx.body and zb_rx.body.zcl_header and zb_rx.body.zcl_header.cmd and zb_rx.body.zcl_header.cmd.value or nil
      if actual_command ~= command_id then
        return nil
      end

      local entries = parse_threshold_entries(zb_rx)
      local entry = type(entries) == TYPE_TABLE and entries[key] or nil
      if type(entry) ~= TYPE_TABLE then
        return nil
      end

      if field == "state" then
        return entry.state
      end

      return entry.value
    end
  end

  local function ts0049_countdown_command_extractor(zb_rx)
    local body_bytes = zb_rx and zb_rx.body and zb_rx.body.zcl_body and zb_rx.body.zcl_body.body_bytes or nil
    if type(body_bytes) ~= "string" or #body_bytes < 12 then
      return nil
    end

    local command = string.byte(body_bytes, 3)
    local data_type = string.byte(body_bytes, 7)
    local key = string.byte(body_bytes, 8)
    if command ~= 0x0A or key ~= 0x0B or (data_type ~= 0x05 and data_type ~= 0x06) then
      return nil
    end

    local seconds = ((string.byte(body_bytes, 9) or 0) * 0x1000000) +
      ((string.byte(body_bytes, 10) or 0) * 0x10000) +
      ((string.byte(body_bytes, 11) or 0) * 0x100) +
      (string.byte(body_bytes, 12) or 0)
    return math.floor(seconds / 60 + 0.5)
  end

  local function build_threshold_payload(key, state_value, threshold_value)
    local numeric = tonumber(threshold_value)
    if type(numeric) ~= TYPE_NUMBER then
      return nil
    end

    numeric = math.floor(numeric + 0.5)
    if numeric < 0 then
      numeric = 0
    elseif numeric > 0xFFFF then
      numeric = 0xFFFF
    end

    local state = state_value == "on" and 1 or 0
    return string.char(
      key,
      state,
      (numeric >> 8) & 0xFF,
      numeric & 0xFF
    )
  end

  local function threshold_value_to_device(key, sibling_capability_id, sibling_attribute_name)
    return function(value, device)
      local state = read_latest_state(device, sibling_capability_id, sibling_attribute_name, "off")
      return build_threshold_payload(key, state, value)
    end
  end

  local function threshold_breaker_to_device(key, sibling_capability_id, sibling_attribute_name)
    return function(value, device)
      local threshold = read_latest_state(device, sibling_capability_id, sibling_attribute_name, 0)
      return build_threshold_payload(key, value, threshold)
    end
  end

  local function thermostat_running_state_pair()
    return {
      from = function(value)
        local numeric = value
        if type(value) == TYPE_TABLE then
          if type(value.is_heat_on_set) == TYPE_FUNCTION and (value:is_heat_on_set() or (type(value.is_heat_second_stage_on_set) == TYPE_FUNCTION and value:is_heat_second_stage_on_set())) then
            return "heating"
          end
          if type(value.is_cool_on_set) == TYPE_FUNCTION and (value:is_cool_on_set() or (type(value.is_cool_second_stage_on_set) == TYPE_FUNCTION and value:is_cool_second_stage_on_set())) then
            return "cooling"
          end
          if type(value.is_fan_on_set) == TYPE_FUNCTION and (
            value:is_fan_on_set() or
            (type(value.is_fan_second_stage_on_set) == TYPE_FUNCTION and value:is_fan_second_stage_on_set()) or
            (type(value.is_fan_third_stage_on_set) == TYPE_FUNCTION and value:is_fan_third_stage_on_set())
          ) then
            return "fan only"
          end
          numeric = value.value
        end

        if type(numeric) ~= TYPE_NUMBER then
          return numeric
        end

        if (numeric & 0x0009) ~= 0 then
          return "heating"
        end
        if (numeric & 0x0012) ~= 0 then
          return "cooling"
        end
        if (numeric & 0x0064) ~= 0 then
          return "fan only"
        end

        return "idle"
      end,
    }
  end

  local function color_temperature_pair()
    local conversion_constant = 1000000
    return {
      from = function(value)
        if type(value) ~= TYPE_NUMBER or value <= 0 then
          return value
        end

        return math.floor(conversion_constant / value + 0.5)
      end,
      to = function(value)
        if type(value) ~= TYPE_NUMBER or value <= 0 then
          return value
        end

        return math.floor(conversion_constant / value + 0.5)
      end,
    }
  end

  local function window_shade_state_from_position()
    return {
      from = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        local clamped = clamp(value, 0, 100)
        if clamped <= 0 then
          return "closed"
        end
        if clamped >= 100 then
          return "open"
        end

        return "partially open"
      end,
    }
  end

  local function zone_status_pair(mask)
    return {
      from = function(value)
        if type(value) == TYPE_TABLE then
          if mask == 0x0001 then
            if type(value.is_alarm1_set) == TYPE_FUNCTION and value:is_alarm1_set() then
              return true
            end
            if type(value.is_alarm2_set) == TYPE_FUNCTION and value:is_alarm2_set() then
              return true
            end
          elseif mask == 0x0004 and type(value.is_tamper_set) == TYPE_FUNCTION then
            return value:is_tamper_set()
          elseif value.value ~= nil then
            value = value.value
          else
            return value
          end
        end

        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return (value & mask) ~= 0
      end,
    }
  end

  local function shelly_handle_position_pair()
    return {
      from = function(value)
        local alarm1
        local alarm2
        if type(value) == TYPE_TABLE then
          if type(value.is_alarm1_set) == TYPE_FUNCTION then alarm1 = value:is_alarm1_set() end
          if type(value.is_alarm2_set) == TYPE_FUNCTION then alarm2 = value:is_alarm2_set() end
          if alarm1 == nil and value.value ~= nil then value = value.value end
        end
        if type(value) == TYPE_NUMBER then
          alarm1 = (value & 0x0001) ~= 0
          alarm2 = (value & 0x0002) ~= 0
        end
        if alarm1 == nil or alarm2 == nil then return value end
        if not alarm1 and not alarm2 then return "closed" end
        if alarm1 and not alarm2 then return "tilted" end
        return "open"
      end,
    }
  end

  local function extract_zone_status_from_command(zb_rx)
    local zone_status = zb_rx and zb_rx.body and zb_rx.body.zcl_body and zb_rx.body.zcl_body.zone_status or nil
    if zone_status == nil then
      return nil
    end

    return {
      raw_value = zone_status.value or zone_status,
      typed_value = zone_status,
    }
  end

  local function reporting_defaults(minimum_interval, maximum_interval, reportable_change)
    return {
      minimum_interval = minimum_interval,
      maximum_interval = maximum_interval,
      reportable_change = reportable_change,
      read_on_configure = true,
    }
  end

  local function merge_defaults(...)
    local merged = {}
    for _, defaults in ipairs({ ... }) do
      apply_defaults(merged, defaults)
    end
    return merged
  end

  local function define_preset(name, factory, defaults_builder)
    zcl[name] = function(name_or_options, options)
      local resolved = normalize_preset_options(name_or_options, options)
      local configure_reporting = resolved.configure_reporting
      local defaults = defaults_builder(resolved)
      resolved.configure_reporting = nil
      if configure_reporting == false then
        defaults.minimum_interval = nil
        defaults.maximum_interval = nil
        defaults.reportable_change = nil
        defaults.physical_reportable_change = nil
        defaults.reporting_defaults = nil
      end
      apply_defaults(resolved, defaults)
      return factory(resolved)
    end
  end

  define_preset("temperature", zcl.temperature_measurement, function()
    return merge_defaults(
      {
        emit = emit.temperature("C"),
        scale = 100,
      },
      reporting_defaults(30, 300, 50)
    )
  end)

  define_preset("humidity", zcl.relative_humidity, function()
    return merge_defaults(
      {
        emit = emit.humidity(),
        scale = 100,
      },
      reporting_defaults(30, 300, 100)
    )
  end)

  define_preset("battery", zcl.power_configuration_battery, function()
    return merge_defaults(
      {
        emit = emit.battery(),
        scale = 2,
      },
      reporting_defaults(300, 21600, 2)
    )
  end)

  define_preset("battery_voltage", zcl.power_configuration_battery_voltage, function()
    return merge_defaults(
      {
        emit = emit.voltage(),
        scale = 10,
      },
      reporting_defaults(300, 21600, 1)
    )
  end)

  define_preset("switch", zcl.on_off, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    if configure_reporting == false then
      return {
        emit = emit.switch(),
      }
    end

    return merge_defaults(
      {
        emit = emit.switch(),
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  zcl.indicator_mode = define_enum_attribute(zcl.CLUSTER_ON_OFF, 0x8001, {
    name = "indicator_mode",
    emit = optional_emit("indicator_mode"),
    attribute_name = "tuyaBacklightMode",
    converter_factory = indicator_mode_pair,
  })

  zcl.power_on_behavior = define_enum_attribute(zcl.CLUSTER_ON_OFF, 0x8002, {
    name = "power_on_behavior",
    emit = optional_emit("power_on_behavior"),
    attribute_name = "tuyaPowerOnBehavior",
    converter_factory = power_on_behavior_pair,
  })

  zcl.power_outage_memory = define_enum_attribute(zcl.CLUSTER_ON_OFF, 0x8002, {
    name = "power_on_behavior",
    emit = optional_emit("power_on_behavior"),
    attribute_name = "moesStartUpOnOff",
    converter_factory = power_on_behavior_pair,
  })

  zcl.tuya_power_outage_memory = define_enum_attribute(zcl.CLUSTER_ON_OFF, 0x8002, {
    name = "power_outage_memory",
    emit = optional_emit("power_outage_memory"),
    attribute_name = "moesStartUpOnOff",
    converter_factory = power_outage_memory_pair,
  })

  zcl.child_lock = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)

    apply_defaults(resolved, {
      name = "child_lock",
      emit = optional_emit("childLock"),
      from_device = function(value)
        return value and "on" or "off"
      end,
      to_device = function(value)
        return value == true or value == "on" or value == "lock" or value == "LOCK"
      end,
      data_type = data_types.Boolean,
      write_type = data_types.Boolean,
      attribute_name = "tuyaChildLock",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x8000, resolved)
  end

  zcl.tuya_magic_packet = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)

    apply_defaults(resolved, {
      name = "tuya_magic_packet",
      read_only = true,
      read_on_configure = true,
    })

    return zcl.cluster_attribute(0x0000, 0xFFFE, resolved)
  end

  zcl.operation_mode = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "operation_mode",
      emit = optional_emit("operation_mode"),
      converter = operation_mode_pair(),
      data_type = data_types.Enum8,
      attribute_name = "tuyaOperationMode",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x8004, resolved)
  end

  zcl.switch_mode = define_enum_attribute(0xE001, 0xD000, {
    name = "switch_mode",
    emit = optional_emit("switch_mode"),
    attribute_name = "tuyaSwitchMode",
    mfg_code = 0x1141,
    converter_factory = switch_mode_pair,
  })

  zcl.switch_type = define_enum_attribute(0xE001, 0xD030, {
    name = "switch_type",
    emit = optional_emit("switch_type"),
    attribute_name = "tuyaExternalSwitchType",
    mfg_code = 0x1141,
    converter_factory = switch_type_pair,
  })

  zcl.gen_on_off_switch_type = define_enum_attribute(zcl.CLUSTER_ON_OFF, 0x8001, {
    name = "switch_type",
    emit = optional_emit("switch_type"),
    attribute_name = "tuyaExternalSwitchType",
    mfg_code = 0x1141,
    converter_factory = gen_on_off_switch_type_pair,
  })

  zcl.countdown_timer = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "countdown_timer",
      emit = optional_emit("countdownTimerZclTwelveHours", "s"),
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      tx_command_id = 0x42,
      to_device = function(value)
        local countdown = clamp(tonumber(value) or 0, 0, 43200)
        return string.char(0x00) .. encode_uint16_le(countdown) .. encode_uint16_le(countdown)
      end,
      numeric_range = {
        minimum = 0,
        maximum = 43200,
        step = 1,
        unit = "s",
      },
      attribute_name = "onTime",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4001, resolved)
  end

  zcl.ts110e_countdown_timer = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    local countdown_emit = resolved.emit or optional_emit("countdownTsOneTenHours", "s")
    apply_defaults(resolved, {
      name = "countdown_timer",
      emit = countdown_emit,
      data_type = data_types.Uint32,
      tx_command_id = 0xF0,
      to_device = function(value)
        return encode_uint32_le(clamp(tonumber(value) or 0, 0, 43200))
      end,
      numeric_range = {
        minimum = 0,
        maximum = 43200,
        step = 1,
        unit = "s",
      },
      attribute_name = "tuyaCountdown",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4001, resolved)
  end

  zcl.ts0049_countdown_timer = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "countdown_timer",
      emit = optional_emit("valveCountdownTs0049Minutes", "min"),
      tx_command_id = 0xFE,
      command_id = 0x0A,
      command_extractor = ts0049_countdown_command_extractor,
      to_device = function(value)
        local minutes = math.floor(clamp(tonumber(value) or 0, 0, 255) + 0.5)
        return string.char(0x0B) .. encode_uint32_be(minutes * 60)
      end,
      numeric_range = {
        minimum = 0,
        maximum = 255,
        step = 1,
        unit = "min",
      },
      attribute_name = "tuyaTs0049Countdown",
      read_on_configure = false,
    })

    return zcl.cluster_attribute(0xE001, 0x006F, resolved)
  end

  local function threshold_value_mapping(name_or_options, options, defaults)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, defaults)
    return zcl.cluster_attribute(0xE001, defaults.attribute_id, resolved)
  end

  local function threshold_breaker_mapping(name_or_options, options, defaults)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, defaults)
    return zcl.cluster_attribute(0xE001, defaults.attribute_id, resolved)
  end

  zcl.temperature_threshold = function(name_or_options, options)
    return threshold_value_mapping(name_or_options, options, {
      name = "temperature_threshold",
      emit = optional_emit("temperature_threshold"),
      tx_command_id = 0xE6,
      command_id = 0xE6,
      command_extractor = threshold_command_extractor(0xE6, 0x05, "value"),
      to_device = threshold_value_to_device(0x05, "concertmirror08464.temperatureBreaker", "temperatureBreaker"),
      attribute_id = 0xF105,
    })
  end

  zcl.temperature_breaker = function(name_or_options, options)
    return threshold_breaker_mapping(name_or_options, options, {
      name = "temperature_breaker",
      emit = optional_emit("temperature_breaker"),
      converter = on_off_pair(),
      tx_command_id = 0xE6,
      command_id = 0xE6,
      command_extractor = threshold_command_extractor(0xE6, 0x05, "state"),
      to_device = threshold_breaker_to_device(0x05, "concertmirror08464.temperatureThreshold", "temperatureThreshold"),
      attribute_id = 0xF185,
    })
  end

  zcl.power_threshold = function(name_or_options, options)
    return threshold_value_mapping(name_or_options, options, {
      name = "power_threshold",
      emit = optional_emit("power_threshold"),
      tx_command_id = 0xE6,
      command_id = 0xE6,
      command_extractor = threshold_command_extractor(0xE6, 0x07, "value"),
      to_device = threshold_value_to_device(0x07, "concertmirror08464.powerBreaker", "powerBreaker"),
      attribute_id = 0xF107,
    })
  end

  zcl.power_breaker = function(name_or_options, options)
    return threshold_breaker_mapping(name_or_options, options, {
      name = "power_breaker",
      emit = optional_emit("power_breaker"),
      converter = on_off_pair(),
      tx_command_id = 0xE6,
      command_id = 0xE6,
      command_extractor = threshold_command_extractor(0xE6, 0x07, "state"),
      to_device = threshold_breaker_to_device(0x07, "concertmirror08464.powerThreshold", "powerThreshold"),
      attribute_id = 0xF187,
    })
  end

  zcl.over_current_threshold = function(name_or_options, options)
    return threshold_value_mapping(name_or_options, options, {
      name = "over_current_threshold",
      emit = optional_emit("over_current_threshold"),
      tx_command_id = 0xE7,
      command_id = 0xE7,
      command_extractor = threshold_command_extractor(0xE7, 0x01, "value"),
      to_device = threshold_value_to_device(0x01, "concertmirror08464.overCurrentBreaker", "overCurrentBreaker"),
      attribute_id = 0xF101,
    })
  end

  zcl.over_current_breaker = function(name_or_options, options)
    return threshold_breaker_mapping(name_or_options, options, {
      name = "over_current_breaker",
      emit = optional_emit("over_current_breaker"),
      converter = on_off_pair(),
      tx_command_id = 0xE7,
      command_id = 0xE7,
      command_extractor = threshold_command_extractor(0xE7, 0x01, "state"),
      to_device = threshold_breaker_to_device(0x01, "concertmirror08464.overCurrentThreshold", "overCurrentThreshold"),
      attribute_id = 0xF181,
    })
  end

  zcl.over_voltage_threshold = function(name_or_options, options)
    return threshold_value_mapping(name_or_options, options, {
      name = "over_voltage_threshold",
      emit = optional_emit("over_voltage_threshold"),
      tx_command_id = 0xE7,
      command_id = 0xE7,
      command_extractor = threshold_command_extractor(0xE7, 0x03, "value"),
      to_device = threshold_value_to_device(0x03, "concertmirror08464.overVoltageBreaker", "overVoltageBreaker"),
      attribute_id = 0xF103,
    })
  end

  zcl.over_voltage_breaker = function(name_or_options, options)
    return threshold_breaker_mapping(name_or_options, options, {
      name = "over_voltage_breaker",
      emit = optional_emit("over_voltage_breaker"),
      converter = on_off_pair(),
      tx_command_id = 0xE7,
      command_id = 0xE7,
      command_extractor = threshold_command_extractor(0xE7, 0x03, "state"),
      to_device = threshold_breaker_to_device(0x03, "concertmirror08464.overVoltageThreshold", "overVoltageThreshold"),
      attribute_id = 0xF183,
    })
  end

  zcl.under_voltage_threshold = function(name_or_options, options)
    return threshold_value_mapping(name_or_options, options, {
      name = "under_voltage_threshold",
      emit = optional_emit("under_voltage_threshold"),
      tx_command_id = 0xE7,
      command_id = 0xE7,
      command_extractor = threshold_command_extractor(0xE7, 0x04, "value"),
      to_device = threshold_value_to_device(0x04, "concertmirror08464.underVoltageBreaker", "underVoltageBreaker"),
      attribute_id = 0xF104,
    })
  end

  zcl.under_voltage_breaker = function(name_or_options, options)
    return threshold_breaker_mapping(name_or_options, options, {
      name = "under_voltage_breaker",
      emit = optional_emit("under_voltage_breaker"),
      converter = on_off_pair(),
      tx_command_id = 0xE7,
      command_id = 0xE7,
      command_extractor = threshold_command_extractor(0xE7, 0x04, "state"),
      to_device = threshold_breaker_to_device(0x04, "concertmirror08464.underVoltageThreshold", "underVoltageThreshold"),
      attribute_id = 0xF184,
    })
  end

  define_preset("level", zcl.level_control, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    local defaults = {
      name = "brightness",
      emit = emit.level(),
      converter = level_percent_pair(),
    }
    if configure_reporting == false then return defaults end
    return merge_defaults(defaults, reporting_defaults(1, 3600, 1))
  end)

  zcl.tuya_dimmer_level = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "brightness",
      emit = emit.level(),
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      attribute_name = "tuyaCurrentLevel",
      from_device = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        return math.floor(clamp(value, 0, 1000) / 10 + 0.5)
      end,
      to_device = function(value)
        if type(value) ~= TYPE_NUMBER then
          return value
        end

        local percent = clamp(value, 0, 100)
        return math.floor(10 + percent * 990 / 100 + 0.5)
      end,
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xF000, resolved)
  end

  define_preset("illuminance", zcl.illuminance_measurement, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    if configure_reporting == false then
      return {
        emit = emit.illuminance(),
        converter = illuminance_measurement_pair(),
        read_on_configure = true,
      }
    end

    return merge_defaults(
      {
        emit = emit.illuminance(),
        converter = illuminance_measurement_pair(),
      },
      reporting_defaults(30, 300, 100)
    )
  end)

  define_preset("pressure", zcl.pressure_measurement, function()
    return merge_defaults(
      {
        emit = emit.atmospheric_pressure(),
        scale = 10,
      },
      reporting_defaults(30, 300, 1)
    )
  end)

  zcl.occupancy = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    local ias_zone = resolved.ias_zone == true
    local configure_reporting = resolved.configure_reporting
    resolved.ias_zone = nil
    resolved.configure_reporting = nil

    if ias_zone then
      apply_defaults(resolved, merge_defaults(
        {
          name = "occupancy",
          emit = emit.occupancy(),
          converter = zone_status_pair(0x0001),
          ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
          command_id = 0x00,
          command_extractor = extract_zone_status_from_command,
        },
        reporting_defaults(30, 300, nil)
      ))
      return zcl.ias_zone(resolved)
    end

    if configure_reporting == false then
      apply_defaults(resolved, {
        emit = emit.occupancy(),
        converter = { from = function(value) return value == true or (type(value) == TYPE_NUMBER and (value & 1) ~= 0) end },
        read_on_configure = true,
      })
      return zcl.occupancy_sensing(resolved)
    end

    apply_defaults(resolved, merge_defaults(
      {
        emit = emit.occupancy(),
        converter = { from = function(value) return value == true or (type(value) == TYPE_NUMBER and (value & 1) ~= 0) end },
      },
      reporting_defaults(0, 300, nil)
    ))
    return zcl.occupancy_sensing(resolved)
  end

  define_preset("power", zcl.electrical_measurement_power, function()
    return merge_defaults(
      {
        emit = emit.power(),
        metering_kind = "power",
        -- A power mapping without poll_interval makes
        -- default_power_poll_interval() return nil, and
        -- set_power_poll_interval() then rejects every user change before it
        -- reaches the field. Family contracts that build cluster lists by hand
        -- rely on this canonical default.
        poll_interval = 300,
      },
      reporting_defaults(5, 300, 1)
    )
  end)

  define_preset("current", zcl.electrical_measurement_current, function()
    return merge_defaults(
      {
        emit = emit.current(),
        scale = 1000,
        metering_kind = "current",
        poll_interval = 300,
      },
      reporting_defaults(5, 300, 1)
    )
  end)

  define_preset("voltage", zcl.electrical_measurement_voltage, function()
    return merge_defaults(
      {
        emit = emit.voltage(),
        metering_kind = "voltage",
        poll_interval = 300,
      },
      reporting_defaults(5, 300, 1)
    )
  end)

  define_preset("energy", zcl.simple_metering, function()
    return {
      emit = emit.energy(),
      read_on_configure = true,
      metering_kind = "energy",
      poll_interval = 900,
    }
  end)

  define_preset("local_temperature", zcl.thermostat_local_temperature, function()
    return merge_defaults(
      {
        emit = emit.temperature("C"),
        scale = 100,
      },
      reporting_defaults(30, 300, 50)
    )
  end)

  define_preset("heating_setpoint", zcl.thermostat_heating_setpoint, function()
    return merge_defaults(
      {
        name = "current_heating_setpoint",
        emit = emit.heating_setpoint("C"),
        scale = 100,
      },
      reporting_defaults(30, 300, 50)
    )
  end)

  define_preset("system_mode", zcl.thermostat_system_mode, function()
    return merge_defaults(
      {
        emit = emit.thermostat_mode(),
        converter = thermostat_mode_pair(),
      },
      reporting_defaults(1, 300, nil)
    )
  end)

  define_preset("cooling_setpoint", zcl.thermostat_cooling_setpoint, function()
    return merge_defaults(
      {
        name = "current_cooling_setpoint",
        emit = emit.cooling_setpoint("C"),
        scale = 100,
      },
      reporting_defaults(30, 300, 50)
    )
  end)

  define_preset("thermostat_operating_state", zcl.thermostat_running_state, function()
    return merge_defaults(
      {
        name = "thermostat_operating_state",
        emit = emit.thermostat_operating_state(),
        converter = thermostat_running_state_pair(),
      },
      reporting_defaults(1, 300, nil)
    )
  end)

  define_preset("local_temperature_calibration", zcl.thermostat_local_temperature_calibration, function()
    return merge_defaults(
      {
        emit = emit.ecozyLocalTemperatureCalibration(),
        scale = 10,
      },
      reporting_defaults(1, 300, 1)
    )
  end)

  define_preset("pi_heating_demand", zcl.thermostat_pi_heating_demand, function()
    return merge_defaults(
      {
        emit = emit.ecozyPiHeatingDemand(),
        read_only = true,
      },
      reporting_defaults(1, 300, 1)
    )
  end)

  define_preset("fan_mode", zcl.fan_control_mode, function()
    return merge_defaults(
      {
        name = "fan_mode",
        emit = emit.fan_mode(),
        converter = fan_mode_pair(),
      },
      reporting_defaults(1, 300, nil)
    )
  end)

  define_preset("cover_position", zcl.window_covering_position, function()
    return merge_defaults(
      {
        emit = emit.shade_level(),
      },
      reporting_defaults(0, 600, 1)
    )
  end)

  define_preset("cover_state", zcl.window_covering_position, function()
    return {
      name = "cover_state",
      write_only = true,
    }
  end)

  define_preset("cover_tilt", zcl.window_covering_tilt, function()
    return merge_defaults(
      {
        name = "cover_tilt",
        emit = emit.shade_tilt_level(),
        tx_command_id = 0x08,
      },
      reporting_defaults(0, 600, 1)
    )
  end)

  define_preset("window_shade_state", zcl.window_covering_position, function()
    return merge_defaults(
      {
        name = "window_shade_state",
        emit = emit.shade_state(),
        converter = window_shade_state_from_position(),
      },
      reporting_defaults(0, 600, 1)
    )
  end)

  define_preset("color_temperature", zcl.color_control_temperature, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    local defaults = {
      name = "color_temperature",
      emit = emit.color_temperature(),
      converter = color_temperature_pair(),
      tx_command_id = 0x0A,
    }
    if configure_reporting == false then return defaults end
    return merge_defaults(defaults, reporting_defaults(1, 300, 1))
  end)

  zcl.min_brightness = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "min_brightness",
      emit = optional_emit("minBrightnessZclThousand"),
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      attribute_name = "tuyaMinBrightness",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xFC03, resolved)
  end

  zcl.max_brightness = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "max_brightness",
      emit = optional_emit("maxBrightnessZclThousand"),
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      attribute_name = "tuyaMaxBrightness",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xFC04, resolved)
  end

  zcl.ts110e_min_brightness = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "min_brightness",
      emit = optional_emit("minimumBrightnessTsOneTenMax"),
      converter = ts110e_brightness_limit_pair(),
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      attribute_name = "tuyaMinBrightness",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xFC03, resolved)
  end

  zcl.ts110e_max_brightness = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "max_brightness",
      emit = optional_emit("maxBrightnessTsOneTenMax"),
      converter = ts110e_brightness_limit_pair(),
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      attribute_name = "tuyaMaxBrightness",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xFC04, resolved)
  end

  zcl.ts110e_switch_type = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "switch_type",
      emit = optional_emit("switch_type"),
      converter = ts110e_switch_type_pair(),
      data_type = data_types.Enum8,
      write_type = data_types.Enum8,
      attribute_name = "tuyaSwitchType",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xFC02, resolved)
  end

  zcl.light_type = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "light_type",
      emit = optional_emit("light_type"),
      converter = light_type_pair(),
      data_type = data_types.Enum8,
      attribute_name = "tuyaLightType",
      read_on_configure = true,
    })

    return zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0xFC02, resolved)
  end

  define_preset("color_hue", zcl.color_control_hue, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    local defaults = {
      name = "color_hue",
      emit = emit.color_hue(),
      converter = percent_254_pair(),
      tx_command_id = 0x00,
      to_device = function(value)
        local encoded = percent_254_pair().to(value)
        return { encoded, 0x00, 0x0000, 0x00, 0x00 }
      end,
    }
    if configure_reporting == false then return defaults end
    return merge_defaults(defaults, reporting_defaults(1, 300, 1))
  end)

  define_preset("color_saturation", zcl.color_control_saturation, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    local defaults = {
      name = "color_saturation",
      emit = emit.color_saturation(),
      converter = percent_254_pair(),
      tx_command_id = 0x03,
      to_device = function(value)
        local encoded = percent_254_pair().to(value)
        return { encoded, 0x0000, 0x00, 0x00 }
      end,
    }
    if configure_reporting == false then return defaults end
    return merge_defaults(defaults, reporting_defaults(1, 300, 1))
  end)

  zcl.color = function(name_or_options, options)
    local resolved = normalize_preset_options(name_or_options, options)
    apply_defaults(resolved, {
      name = "color",
      cluster_id = zcl.CLUSTER_COLOR_CONTROL,
      attribute_id = zcl.ATTR_CURRENT_HUE,
      write_only = true,
      tx_command_id = 0x06,
      to_device = function(value)
        if type(value) ~= TYPE_TABLE then
          return value
        end

        local hue = percent_254_pair().to(value.hue)
        local saturation = percent_254_pair().to(value.saturation)
        if type(hue) ~= TYPE_NUMBER or type(saturation) ~= TYPE_NUMBER then
          return nil
        end

        return { hue, saturation, 0x0000, 0x00, 0x00 }
      end,
    })
    return zcl.cluster_attribute(resolved.cluster_id, resolved.attribute_id, resolved)
  end

  function zcl.color_xy(options)
    local function receive(value, device, context, mapping)
      value = type(value) == TYPE_TABLE and value.value or value
      local prefix = "_zcl_color_xy_" .. tostring(context.endpoint or 1) .. "_"
      device:set_field(prefix .. mapping.name, value)
      local x, y = device:get_field(prefix .. "color_x"), device:get_field(prefix .. "color_y")
      local mode = device:get_field(prefix .. "color_mode")
      if x ~= nil and y ~= nil and (mode == nil or mode == 1) then
        local hue, saturation = safe_xy_to_hsv(x, y)
        local component = context.component or { id = context.component_id or "main" }
        device:emit_component_event(component, emit.color_hue()(device, hue))
        device:emit_component_event(component, emit.color_saturation()(device, saturation))
      end
    end
    local mappings = {}
    for _, item in ipairs({ { "color_x", 0x0003 }, { "color_y", 0x0004 }, { "color_mode", 0x0008 } }) do
      local resolved = merge_options({}, options)
      resolved.name, resolved.read_only, resolved.from_device = item[1], true, receive
      resolved.data_type = item[2] == 0x0008 and data_types.Enum8 or data_types.Uint16
      mappings[#mappings + 1] = zcl.cluster_attribute(zcl.CLUSTER_COLOR_CONTROL, item[2], resolved)
    end
    return mappings
  end

  function zcl.send_light_effect(device, mapping, value, context)
    local endpoint = context.endpoint or 1
    local cluster, command, payload = 0x0003, 0x40, nil
    if value == "colorloop" or value == "stop_colorloop" then
      cluster, command = 0x0300, 0x01
      payload = string.char(value == "colorloop" and 1 or 0, value == "colorloop" and 17 or 1, 0, 0)
    else
      local effect = ({ blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255 })[value]
      if effect == nil then return false end
      payload = string.char(effect, 0)
    end
    local sent = zcl.send_raw_cluster_command(device, cluster, command, payload, endpoint)
    if sent ~= false then
      device:emit_component_event({ id = context.component_id or "main" }, mapping.emit(device, value))
      if value == "stop_colorloop" then
        device.thread:call_with_delay(0.1, function()
          zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x0000, { endpoint = endpoint }))
          zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x0008, { endpoint = endpoint }))
        end, "light colorloop stopped")
      end
    end
    return sent
  end

  define_preset("contact", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "contact",
        emit = emit.contact(),
        converter = zone_status_pair(0x0001),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(30, 300, nil)
    )
  end)

  define_preset("contact_alarm_1_or_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "contact",
        emit = emit.contact(),
        converter = zone_status_pair(0x0003),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(30, 300, nil)
    )
  end)

  define_preset("shelly_handle_position", zcl.ias_zone, function(options)
    return merge_defaults(
      {
        name = "shelly_handle_position",
        emit = options.emit or emit.shellyBluDoorHandlePosition(),
        converter = shelly_handle_position_pair(),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(30, 300, nil)
    )
  end)

  define_preset("water", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "water",
        emit = emit.water(),
        converter = zone_status_pair(0x0001),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("water_alarm_1_or_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "water",
        emit = emit.water(),
        converter = zone_status_pair(0x0003),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("smoke", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "smoke",
        emit = emit.smoke(),
        converter = zone_status_pair(0x0001),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 180, nil)
    )
  end)

  define_preset("smoke_alarm_1_or_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "smoke",
        emit = emit.smoke(),
        converter = zone_status_pair(0x0003),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("gas", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "gas",
        emit = emit.gas(),
        converter = zone_status_pair(0x0001),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("gas_alarm_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "gas",
        emit = emit.gas(),
        converter = zone_status_pair(0x0002),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("gas_alarm_1_or_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "gas",
        emit = emit.gas(),
        converter = zone_status_pair(0x0003),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("carbon_monoxide", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "carbon_monoxide",
        emit = emit.carbon_monoxide(),
        converter = zone_status_pair(0x0001),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 180, nil)
    )
  end)

  define_preset("carbon_monoxide_alarm_1_or_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "carbon_monoxide",
        emit = emit.carbon_monoxide(),
        converter = zone_status_pair(0x0003),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 180, nil)
    )
  end)

  define_preset("motion", zcl.ias_zone, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    local defaults = {
      name = "motion",
      emit = emit.motion(),
      converter = zone_status_pair(0x0001),
      ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
      command_id = 0x00,
      command_extractor = extract_zone_status_from_command,
      read_on_configure = true,
    }
    if configure_reporting == false then
      return defaults
    end
    return merge_defaults(defaults, reporting_defaults(30, 300, nil))
  end)

  define_preset("tamper", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "tamper",
        emit = emit.tamper(),
        converter = zone_status_pair(0x0004),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("battery_low", zcl.ias_zone, function(options)
    local configure_reporting = options.configure_reporting
    options.configure_reporting = nil
    local defaults = {
      name = "battery_low",
      emit = optional_emit("battery_low"),
      converter = zone_status_pair(0x0008),
      ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
      command_id = 0x00,
      command_extractor = extract_zone_status_from_command,
      read_on_configure = true,
    }
    if configure_reporting == false then
      return defaults
    end
    return merge_defaults(defaults, reporting_defaults(0, 300, nil))
  end)

  define_preset("hardware_fault", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "hardware_fault",
        emit = emit.hardware_fault(),
        converter = zone_status_pair(0x0040),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("alarm", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "alarm",
        emit = emit.alarm(),
        converter = zone_status_pair(0x0001),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

  define_preset("alarm_1_or_2", zcl.ias_zone, function()
    return merge_defaults(
      {
        name = "alarm",
        emit = emit.alarm(),
        converter = zone_status_pair(0x0003),
        ias_configure_method = zigbee_constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,
        command_id = 0x00,
        command_extractor = extract_zone_status_from_command,
      },
      reporting_defaults(0, 300, nil)
    )
  end)

end

return load_mapping_preset
