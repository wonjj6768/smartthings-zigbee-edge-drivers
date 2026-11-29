local capabilities = require "st.capabilities"
local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"

local device_definitions, register_device_definition = device_helpers.definition_registry()
local converter = tuya.converter

local function clamp(value, minimum, maximum)
  if value < minimum then return minimum end
  if value > maximum then return maximum end
  return value
end

local function round(value)
  return math.floor(value + 0.5)
end

  -- Skydance WZ5 legacy EF00 contract from Z2M v26.99.0
  -- (skydance.ts and legacy.ts tuya_light_wz5). All five operating modes use
  -- DP1 state, DP2 white/color mode, DP3 white brightness, DP4 color
  -- temperature and DP5 a 12-hex-digit H/S/B string. The exposed surface is
  -- mode-specific, and RGBW/RGB+CCT keep white brightness separate from the
  -- color-channel switchLevel value. These legacy definitions do not use
  -- tuyaBase, so they also have no magic/query/refresh/connection-status
  -- lifecycle and do not turn the device on before a mode+value command.
  local WZ5_HUE_FIELD = "wz5_color_hue"
  local WZ5_SATURATION_FIELD = "wz5_color_saturation"
  local WZ5_BRIGHTNESS_FIELD = "wz5_color_brightness"
  local WZ5_COLOR_TEMPERATURE_RANGE = { minimum = 2203, maximum = 4000 }

  local function wz5_color_part(value, offset)
    if type(value) ~= "string" or #value < 12 then return nil end
    return tonumber(value:sub(offset, offset + 3), 16)
  end

  local function wz5_hue_from_device(value, device)
    local degrees = wz5_color_part(value, 1)
    if degrees == nil then return nil end
    local hue = clamp(degrees / 3.6, 0, 100)
    device:set_field(WZ5_HUE_FIELD, hue, { persist = false })
    return hue
  end

  local function wz5_saturation_from_device(value, device)
    local raw = wz5_color_part(value, 5)
    if raw == nil then return nil end
    local saturation = clamp(raw / 10, 0, 100)
    device:set_field(WZ5_SATURATION_FIELD, saturation, { persist = false })
    return saturation
  end

  local function wz5_color_brightness_from_device(value, device)
    local raw = wz5_color_part(value, 9)
    if raw == nil then return nil end
    local brightness = clamp(round(raw / 10), 0, 100)
    device:set_field(WZ5_BRIGHTNESS_FIELD, brightness, { persist = false })
    return brightness
  end

  local function wz5_white_brightness_from_device(value)
    -- Z2M maps raw 0..1000 to 0..255 but declares the white_brightness expose
    -- as 0..254. Keep the declared contract at the SmartThings schema edge.
    return clamp(round((tonumber(value) or 0) * 255 / 1000), 0, 254)
  end

  local function wz5_latest(device, field, capability_id, attribute_name, fallback)
    local value = device:get_field(field)
    if value == nil and type(device.get_latest_state) == "function" then
      value = device:get_latest_state("main", capability_id, attribute_name)
    end
    local numeric = tonumber(value)
    if numeric == nil then return fallback end
    return numeric
  end

  local function wz5_color_payload(device, hue, saturation, brightness)
    -- An explicit zero hue/saturation is a requested value. Only an omitted
    -- channel falls back to the cached value while translating the
    -- SmartThings 0..100 hue to degrees.
    local degrees = 360
    local requested_hue = false
    local hue_value = tonumber(hue)
    if hue_value ~= nil then
      degrees = hue_value * 3.6
      requested_hue = true
    else
      local latest_hue = wz5_latest(device, WZ5_HUE_FIELD, "colorControl", "hue", 0)
      if latest_hue ~= 0 then degrees = latest_hue * 3.6 end
    end
    if requested_hue and degrees >= 360 then degrees = 359 end
    degrees = clamp(round(degrees), 0, requested_hue and 359 or 360)

    local saturation_raw = 1000
    local saturation_value = tonumber(saturation)
    if saturation_value ~= nil then
      saturation_raw = round(clamp(saturation_value, 0, 100) * 10)
    else
      local latest_saturation = wz5_latest(
        device, WZ5_SATURATION_FIELD, "colorControl", "saturation", 0
      )
      if latest_saturation ~= 0 then
        saturation_raw = round(clamp(latest_saturation, 0, 100) * 10)
      end
    end

    local brightness_raw = 1000
    local brightness_value = tonumber(brightness)
    if brightness_value ~= nil then
      brightness_raw = round(clamp(brightness_value, 0, 100) * 10)
    else
      local latest_brightness = wz5_latest(
        device, WZ5_BRIGHTNESS_FIELD, "switchLevel", "level", nil
      )
      if latest_brightness ~= nil then
        brightness_raw = round(clamp(latest_brightness, 0, 100) * 10)
      end
    end

    device:set_field(WZ5_HUE_FIELD, degrees / 3.6, { persist = false })
    device:set_field(WZ5_SATURATION_FIELD, saturation_raw / 10, { persist = false })
    device:set_field(WZ5_BRIGHTNESS_FIELD, brightness_raw / 10, { persist = false })
    return string.format("%04x%04x%04x", degrees, saturation_raw, brightness_raw)
  end

  local function wz5_white_brightness_write(_, value)
    local brightness = clamp(tonumber(value) or 0, 0, 254)
    return {
      { dp = 2, datatype = tuya.DP_TYPE_ENUM, value = 0 },
      { dp = 3, datatype = tuya.DP_TYPE_VALUE, value = round(brightness * 1000 / 255) },
    }
  end

  local function wz5_standard_brightness_write(_, value)
    local brightness = clamp(tonumber(value) or 0, 0, 100)
    return {
      { dp = 2, datatype = tuya.DP_TYPE_ENUM, value = 0 },
      { dp = 3, datatype = tuya.DP_TYPE_VALUE, value = round(brightness * 10) },
    }
  end

  local function wz5_color_write(device, value)
    if type(value) ~= "table" then return nil end
    return {
      { dp = 2, datatype = tuya.DP_TYPE_ENUM, value = 1 },
      {
        dp = 5,
        datatype = tuya.DP_TYPE_STRING,
        value = wz5_color_payload(device, value.hue, value.saturation, value.brightness),
      },
    }
  end

  local function wz5_color_brightness_write(device, value)
    return {
      { dp = 2, datatype = tuya.DP_TYPE_ENUM, value = 1 },
      { dp = 5, datatype = tuya.DP_TYPE_STRING, value = wz5_color_payload(device, nil, nil, value) },
    }
  end

  local function wz5_hue_write(device, value)
    return wz5_color_write(device, {
      hue = value,
      saturation = wz5_latest(device, WZ5_SATURATION_FIELD, "colorControl", "saturation", 100),
    })
  end

  local function wz5_saturation_write(device, value)
    return wz5_color_write(device, {
      hue = wz5_latest(device, WZ5_HUE_FIELD, "colorControl", "hue", 0),
      saturation = value,
    })
  end

  local function wz5_color_temperature_from_device(value)
    local raw = clamp(tonumber(value) or 0, 0, 1000)
    local mired = round(454 + raw * (250 - 454) / 1000)
    if mired <= 0 then return nil end
    return round(1000000 / mired)
  end

  local function wz5_color_temperature_write(_, value)
    local kelvin = clamp(tonumber(value) or WZ5_COLOR_TEMPERATURE_RANGE.minimum,
      WZ5_COLOR_TEMPERATURE_RANGE.minimum, WZ5_COLOR_TEMPERATURE_RANGE.maximum)
    local mired = clamp(round(1000000 / kelvin), 250, 454)
    local raw = round((454 - mired) * 1000 / (454 - 250))
    return {
      { dp = 2, datatype = tuya.DP_TYPE_ENUM, value = 0 },
      { dp = 4, datatype = tuya.DP_TYPE_VALUE, value = raw },
    }
  end

  local function wz5_color_temperature_runtime_start(device)
    device:emit_component_event(
      { id = "main" },
      capabilities.colorTemperature.colorTemperatureRange({
        value = WZ5_COLOR_TEMPERATURE_RANGE,
        unit = "K",
      })
    )
    return true
  end

  local function make_wz5_family(options)
    local switch_mapping = tuya.dp_on_off(1, {
      name = "switch",
      emit = emit.switch(),
      transaction = 1,
    })
    local named_mappings = { switch = switch_mapping }
    local datapoints = {
      switch_mapping,
      tuya.dp_enum(2, { name = "wz5_work_mode", read_only = true }),
    }

    if options.separate_white then
      named_mappings.brightness = wz5_color_brightness_write
      named_mappings[options.white_mapping_name] = wz5_white_brightness_write
      datapoints[#datapoints + 1] = tuya.dp_numeric(3, {
        name = options.white_mapping_name,
        read_only = true,
        emit = options.white_emitter,
        converter = converter.from_only(wz5_white_brightness_from_device),
      })
    else
      named_mappings.brightness = wz5_standard_brightness_write
      datapoints[#datapoints + 1] = tuya.dp_numeric(3, {
        name = "brightness",
        read_only = true,
        emit = emit.level(),
        converter = converter.from_only(function(value)
          return clamp(round((tonumber(value) or 0) / 10), 0, 100)
        end),
      })
    end

    if options.color_temperature then
      named_mappings.color_temperature = wz5_color_temperature_write
      datapoints[#datapoints + 1] = tuya.dp_numeric(4, {
        name = "wz5_color_temperature_report",
        read_only = true,
        emit = emit.color_temperature(),
        converter = converter.from_only(wz5_color_temperature_from_device),
      })
    end

    if options.color then
      named_mappings.color = wz5_color_write
      named_mappings.color_hue = wz5_hue_write
      named_mappings.color_saturation = wz5_saturation_write
      datapoints[#datapoints + 1] = tuya.dp_string(5, {
        name = "wz5_color_hue_report",
        read_only = true,
        emit = emit.color_hue(),
        converter = converter.from_only(wz5_hue_from_device),
      })
      datapoints[#datapoints + 1] = tuya.dp_string(5, {
        name = "wz5_color_saturation_report",
        read_only = true,
        emit = emit.color_saturation(),
        converter = converter.from_only(wz5_saturation_from_device),
      })
      datapoints[#datapoints + 1] = tuya.dp_string(5, {
        name = "wz5_color_brightness_report",
        read_only = true,
        emit = emit.level(),
        converter = converter.from_only(wz5_color_brightness_from_device),
      })
    end

    local family = {
      profile = options.profile,
      magic_packet = false,
      query_on_configure = false,
      time_start = "off",
      auto_connection_status = false,
      initial_custom_state_query = false,
      refresh_state_query = false,
      auto_on_before_light_command = false,
      named_mapping = { named_mappings = named_mappings },
      datapoints = datapoints,
    }
    if options.color_temperature then
      family.color_temperature_range = WZ5_COLOR_TEMPERATURE_RANGE
      family.runtime_start = wz5_color_temperature_runtime_start
    end
    return family
  end

  local wz5_dim = make_wz5_family({ profile = "lights-dimmer-skydance-wz5-dim" })
  register_device_definition(wz5_dim, device_helpers.create_fingerprints("TS0601", {
    "_TZE200_6qoazbre",
    "_TZE200_fcooykb4",
  }))

  local wz5_cct = make_wz5_family({
    profile = "lights-color-temperature-skydance-wz5-cct",
    color_temperature = true,
  })
  register_device_definition(wz5_cct, device_helpers.create_fingerprints("TS0601", {
    "_TZE200_2gtsuokt",
    "_TZE200_gz3n0tzf",
    "_TZE200_na98lvjp",
    "_TZE200_nthosjmx",
  }))

  local wz5_rgb = make_wz5_family({
    profile = "lights-color-skydance-wz5-rgb",
    color = true,
  })
  register_device_definition(wz5_rgb, device_helpers.create_fingerprints("TS0601", {
    "_TZE200_9hghastn",
    "_TZE200_9mt3kgn0",
  }))

  local wz5_rgbw = make_wz5_family({
    profile = "lights-color-skydance-wz5-rgbw",
    color = true,
    separate_white = true,
    white_mapping_name = "wz5_rgbw_white_brightness",
    white_emitter = emit.wz5RgbwWhiteBrightness(),
  })
  register_device_definition(wz5_rgbw, device_helpers.create_fingerprints("TS0601", {
    "_TZE200_3thxjahu",
    "_TZE200_g9jdneiu",
  }))

  local wz5_rgbcct = make_wz5_family({
    profile = "lights-color-temperature-color-skydance-wz5-rgbcct",
    color = true,
    color_temperature = true,
    separate_white = true,
    white_mapping_name = "wz5_rgbcct_white_brightness",
    white_emitter = emit.wz5RgbcctWhiteBrightness(),
  })
  register_device_definition(wz5_rgbcct, device_helpers.create_fingerprints("TS0601", {
    "_TZE200_aa9awrng",
    "_TZE200_mde0utnv",
    "_TZE204_zhiqbr7l",
  }))

  local zdms16_brightness = converter.scale_pair(0, 1000, 0, 100)
  local zdms16_switch_type = converter.lookup_from_to({
    toggle = 0,
    state = 1,
    momentary = 2,
  })

  -- Z2M AVATTO ZDMS16-1 contract (avatto.ts): DP1 state, DP2 brightness,
  -- DP3/DP5 minimum/maximum brightness, DP4 switch type, DP6 countdown and
  -- DP14 power-on behavior. All option capabilities are family-specific.
  local avatto_zdms16_1 = {
    profile = "lights-dimmer-zdms16-1",
    -- Current tuyaBase always requests the MCU firmware identifier during
    -- configure. Keep the exact family lifecycle aligned with that contract.
    mcu_version_request_on_configure = true,
    tuya.dp_on_off(1, { name = "switch", emit = emit.switch() }),
    tuya.dp_numeric(2, { name = "brightness", emit = emit.level(), converter = zdms16_brightness }),
    tuya.dp_numeric(3, { name = "zdms161_minimum_brightness", emit = emit.zdmsOneMinimumBrightness(), converter = zdms16_brightness }),
    tuya.dp_enum(4, { name = "zdms161_switch_type", emit = emit.zdmsOneSwitchType(), converter = zdms16_switch_type }),
    tuya.dp_numeric(5, { name = "zdms161_maximum_brightness", emit = emit.zdmsOneMaximumBrightness(), converter = zdms16_brightness }),
    tuya.dp_countdown(6, { name = "zdms161_countdown", emit = emit.zdmsOneCountdown() }),
    tuya.dp_power_on_behavior(14, { name = "zdms161_power_on_behavior", emit = emit.zdmsOnePowerOnBehavior() }),
  }

register_device_definition(avatto_zdms16_1, device_helpers.create_fingerprints("TS0601", {
  "_TZE28C1000000_nqqylykc",
  "_TZE28C1000000_huu3td85",
}))

  -- MakeGood MG-DIM02Z. Current Z2M tuya.ts maps DP141 state, DP142
  -- brightness (raw 0..1000), and readonly DP21/22/23 current/power/voltage.
  -- Its brightness writer turns the relay off for zero and sends ON before a
  -- positive level, so preserve that ordered two-frame wire contract here.
  local mg_dim02z_brightness = converter.from_only(function(value)
    return clamp(round((tonumber(value) or 0) / 10), 0, 100)
  end)
  local function mg_dim02z_brightness_write(_, value)
    local level = clamp(round(tonumber(value) or 0), 0, 100)
    if level <= 0 then
      return {
        { dp = 141, datatype = tuya.DP_TYPE_BOOL, value = false, transaction = 1 },
      }
    end
    return {
      { dp = 141, datatype = tuya.DP_TYPE_BOOL, value = true, transaction = 1 },
      { dp = 142, datatype = tuya.DP_TYPE_VALUE, value = level * 10, transaction = 2 },
    }
  end
  local mg_dim02z = {
    profile = "lights-dimmer-power-voltage-current-core",
    magic_packet = true,
    mcu_version_request_on_configure = true,
    query_on_configure = false,
    time_start = "off",
    named_mapping = {
      named_mappings = {
        brightness = mg_dim02z_brightness_write,
      },
    },
    datapoints = {
      tuya.dp_on_off(141, { name = "switch", emit = emit.switch() }),
      tuya.dp_numeric(142, {
        name = "brightness",
        read_only = true,
        emit = emit.level(),
        converter = mg_dim02z_brightness,
      }),
      tuya.dp_current(21, { name = "current", scale = 1000, read_only = true, emit = emit.current() }),
      tuya.dp_power(22, { name = "power", scale = 10, read_only = true, emit = emit.power() }),
      tuya.dp_voltage(23, { name = "voltage", scale = 10, read_only = true, emit = emit.voltage() }),
    },
  }

  register_device_definition(mg_dim02z, device_helpers.create_fingerprints("TS0601", {
    "_TZE284_da26abzz",
  }))

  local tuya_brightness_limit = converter.from_to(
    function(value) return round(value * 254 / 1000) end,
    function(value) return round(value * 1000 / 254) end
  )
  local sfd02_brightness = converter.scale_pair(0, 1000, 0, 100)
  local moes_sfd02_core = {
    profile = "lights-dimmer-moes-sfd02-core",
    magic_packet = true,
    mcu_version_request_on_configure = true,
    query_on_configure = false,
    query_on_announce = false,
    refresh_state_query = false,
    time_start = "off",
    tuya.dp_on_off(1, { name = "switch", emit = emit.switch(), skip = tuya.skip.state_on_and_brightness_present() }),
    tuya.dp_numeric(2, { name = "brightness", emit = emit.level(), converter = sfd02_brightness }),
    tuya.dp_numeric(3, { name = "moes_sfd02_min_brightness", emit = emit.moesSfd02MinBrightness(), converter = tuya_brightness_limit }),
    tuya.dp_numeric(5, { name = "moes_sfd02_max_brightness", emit = emit.moesSfd02MaxBrightness(), converter = tuya_brightness_limit }),
    tuya.dp_numeric(4, {
      name = "moes_sfd02_light_type", emit = emit.moesSfd02LightType(), receive_datatypes = {2, 4},
      converter = converter.lookup_from_to({led = 0, incandescent = 1, halogen = 2}),
    }),
    tuya.dp_countdown(6, { name = "moes_sfd02_countdown", emit = emit.moesSfd02Countdown() }),
    tuya.dp_numeric(14, {
      name = "moes_sfd02_power_behavior", emit = emit.moesSfd02PowerBehavior(), receive_datatypes = {2, 4},
      converter = converter.lookup_from_to({off = 0, on = 1, previous = 2}),
    }),
    tuya.dp_enum(21, {
      name = "moes_sfd02_backlight_mode", emit = emit.moesSfd02BacklightMode(),
      converter = converter.lookup_from_to({off = 0, normal = 1, inverted = 2}),
    }),
    tuya.dp_binary(26, {
      name = "moes_sfd02_induction_mode", emit = emit.moesSfd02InductionMode(),
      converter = converter.lookup_from_to({ON = true, OFF = false}),
    }),
    tuya.dp_enum(101, {
      name = "moes_sfd02_indicator_status", emit = emit.moesSfd02IndicatorStatus(),
      converter = converter.lookup_from_to({off = 0, relay = 1, invert = 2}),
    }),
    tuya.dp_enum(102, {
      name = "moes_sfd02_vibration_mode", emit = emit.moesSfd02VibrationMode(),
      converter = converter.lookup_from_to({["Gear 0"] = 0, ["Gear 1"] = 1, ["Gear 2"] = 2, ["Gear 3"] = 3}),
    }),
  }

  register_device_definition(moes_sfd02_core, device_helpers.create_fingerprints("TS0601", {
    "_TZE284_t88bjhfu",
  }))

  local sfd02_two = {
    profile = "lights-dimmer-moes-sfd02-two",
    magic_packet = true, mcu_version_request_on_configure = true,
    query_on_configure = false, query_on_announce = false, refresh_state_query = false, time_start = "off",
    tuya.dp_on_off(1, { name = "switch", emit = emit.switch(), skip = tuya.skip.state_on_and_brightness_present() }),
    tuya.dp_numeric(2, { name = "brightness", emit = emit.level(), converter = sfd02_brightness }),
    tuya.dp_numeric(3, { name = "sfd02_two_min_brightness", emit = emit.sfd02TwoMinBrightness(), converter = tuya_brightness_limit }),
    tuya.dp_numeric(5, { name = "sfd02_two_max_brightness", emit = emit.sfd02TwoMaxBrightness(), converter = tuya_brightness_limit }),
    tuya.dp_numeric(4, { name = "sfd02_two_light_type", emit = emit.sfd02TwoLightType(), receive_datatypes = {2, 4},
      converter = converter.lookup_from_to({ led = 0, incandescent = 1, halogen = 2 }) }),
    tuya.dp_countdown(6, { name = "sfd02_two_countdown", emit = emit.sfd02TwoCountdown() }),
    tuya.dp_numeric(14, { name = "sfd02_two_power_behavior", emit = emit.sfd02TwoPowerBehavior(), receive_datatypes = {2, 4},
      converter = converter.lookup_from_to({ off = 0, on = 1, previous = 2 }) }),
    tuya.dp_enum(21, { name = "sfd02_two_indicator_status", emit = emit.sfd02TwoIndicatorStatus(),
      converter = converter.lookup_from_to({ none = 0, relay = 1, pos = 2 }) }),
    tuya.dp_binary(26, { name = "sfd02_two_backlight_switch", emit = emit.sfd02TwoBacklightSwitch(),
      converter = converter.lookup_from_to({ ON = true, OFF = false }) }),
    tuya.dp_enum(101, { name = "sfd02_two_indicator_brightness", emit = emit.sfd02TwoIndicatorBrightness(),
      converter = converter.lookup_from_to({ ["0"] = 0, ["1"] = 1, ["2"] = 2 }) }),
    tuya.dp_enum(102, { name = "sfd02_two_vibration_gear", emit = emit.sfd02TwoVibrationGear(),
      converter = converter.lookup_from_to({ ["0"] = 0, ["1"] = 1, ["2"] = 2, ["3"] = 3 }) }),
  }
  register_device_definition(sfd02_two, device_helpers.create_fingerprints("TS0601", { "_TZE284_z98viqa6" }))

  -- Mercator Ikuü SISWD11-ZB. Z2M v26.99.0 mercator.ts:191-204 uses
  -- BOOL DP1 and VALUE DP2 raw 0..1000. Z2M represents the latter as 0..254;
  -- SmartThings represents the same wire range as the standard 0..100% level.
  local siswd11_brightness = converter.from_to(
    function(value)
      return clamp(round((tonumber(value) or 0) * 100 / 1000), 0, 100)
    end,
    function(value)
      return clamp(round((tonumber(value) or 0) * 1000 / 100), 0, 1000)
    end
  )
  local light_model_mercator_siswd11_zb = {
    profile = "lights-dimmer-mercator-siswd11-zb",
    query_on_configure = false,
    time_start = "off",
    tuya.dp_on_off(1, { name = "switch", emit = emit.switch() }),
    tuya.dp_numeric(2, { name = "brightness", emit = emit.level(), converter = siswd11_brightness }),
  }

  register_device_definition(light_model_mercator_siswd11_zb, device_helpers.create_fingerprints("TS0601", {
    "_TZE200_jowqowye",
  }))

  -- Tuya MS032Z stair-light controller core. Current Z2M maps DP1 to the
  -- light relay and DP127 to brightness. The controller firmware uses a
  -- native 0..100 value on DP127, which matches SmartThings switchLevel.
  -- Hardware traffic captured for Z2M confirms DP128/129 are the separately
  -- paired upper/lower stair motion channels. Strip layout, effects and
  -- timing remain deferred until their own family-specific capability audit.
  local tuya_ms032z_core = {
    profile = "lights-stair-ms032z-core",
    magic_packet = true,
    mcu_version_request_on_configure = true,
    query_on_configure = true,
    query_on_announce = true,
    time_start = "off",
    datapoints = {
      tuya.dp_on_off(1, { name = "switch", emit = emit.switch() }),
      tuya.dp_numeric(127, { name = "brightness", emit = emit.level() }),
      tuya.dp_occupancy(128, {
        name = "motion_up",
        component = "motionUp",
        read_only = true,
        emit = emit.motion(),
      }),
      tuya.dp_occupancy(129, {
        name = "motion_down",
        component = "motionDown",
        read_only = true,
        emit = emit.motion(),
      }),
    },
  }

  register_device_definition(tuya_ms032z_core, device_helpers.create_fingerprints("TS0601", {
    "_TZE284_rovbuqdo",
  }))

local qadz1lr_brightness = converter.from_to(
  function(value) return round(value/10) end,
  function(value) return round(value*10) end
)
local qadz1lr = {
  profile="lights-qa-qadz1lr",
  magic_packet=true,
  mcu_version_request_on_configure=true,
  query_on_configure=false,
  query_on_announce=false,
  time_start="off",
  datapoints={
    tuya.dp_on_off(1,{name="switch",emit=emit.switch(),skip=tuya.skip.state_on_and_brightness_present()}),
    tuya.dp_numeric(2,{name="brightness",emit=emit.level(),converter=qadz1lr_brightness}),
    tuya.dp_numeric(3,{name="qadz1lr_min_brightness",emit=emit.qadz1lrMinBrightness(),converter=tuya_brightness_limit}),
    tuya.dp_numeric(5,{name="qadz1lr_max_brightness",emit=emit.qadz1lrMaxBrightness(),converter=tuya_brightness_limit}),
    tuya.dp_countdown(6,{name="qadz1lr_countdown",emit=emit.qadz1lrCountdown()}),
    tuya.dp_enum(14,{
      name="qadz1lr_power_on_behavior",emit=emit.qadz1lrPowerBehavior(),
      converter=converter.lookup_from_to({off=0,on=1,previous=2}),
    }),
    tuya.dp_enum(101,{
      name="qadz1lr_switch_type",emit=emit.qadz1lrSwitchType(),
      converter=converter.lookup_from_to({toggle=0,momentary=1}),
    }),
    tuya.dp_numeric(102,{name="qadz1lr_dimming_time",emit=emit.qadz1lrDimmingTime()}),
  },
}
register_device_definition(qadz1lr,device_helpers.create_fingerprints("TS0601",{"_TZE28C1000000_brx4eku5"}))

local function sp107_color_part(value, offset, divisor)
  if type(value) ~= "string" or #value ~= 12 then return nil end
  local raw = tonumber(value:sub(offset, offset + 3), 16)
  return raw and raw / divisor or nil
end

local function sp107_color_write(device, value, context)
  local component = context and context.component_id or "main"
  local hue = value.hue or device:get_latest_state(component, "colorControl", "hue") or 0
  local saturation = value.saturation or device:get_latest_state(component, "colorControl", "saturation") or 100
  return { dp = component == "fallingDot" and 113 or 5, datatype = tuya.DP_TYPE_STRING,
    value = string.format("%04x%04x03e8", round(clamp(hue, 0, 100) * 3.6), round(clamp(saturation, 0, 100) * 10)) }
end

local sp107e = {
  profile = "lights-sp107e", named_datapoints = true,
  magic_packet = true, query_on_configure = true, auto_on_before_light_command = false,
  datapoints = {
    tuya.dp_on_off(1, { name = "switch", emit = emit.switch() }),
    tuya.dp_numeric(106, { name = "brightness", emit = emit.level() }),
    tuya.dp_numeric(101, { name = "sp107_segment_count", emit = emit.sp107SegmentCount() }),
    tuya.dp_numeric(102, { name = "sp107_segment_pixels", emit = emit.sp107SegmentPixels() }),
    tuya.dp_enum(103, { name = "sp107_rgb_order", emit = emit.sp107RgbOrder(),
      converter = converter.lookup_from_to({ RGB = 0, RBG = 1, GRB = 2, GBR = 3, BRG = 4, BGR = 5 }) }),
    tuya.dp_enum(104, { name = "sp107_mode", emit = emit.sp107Mode(),
      converter = converter.lookup_from_to({ solid = 1, effects = 2, music_strip = 3, music_screen = 4 }) }),
    tuya.dp_numeric(107, { name = "sp107_speed", emit = emit.sp107Speed() }),
    tuya.dp_numeric(108, { name = "sp107_effect", emit = emit.sp107Effect() }),
    tuya.dp_numeric(109, { name = "sp107_strip_pattern", emit = emit.sp107StripPattern() }),
    tuya.dp_numeric(110, { name = "sp107_sensitivity", emit = emit.sp107Sensitivity() }),
    tuya.dp_enum(112, { name = "sp107_led_chip", emit = emit.sp107LedChip(),
      converter = converter.lookup_from_to({ WS2811 = 0, DMX512 = 1, FW1935 = 2, APA102 = 3, SC6803 = 4,
        WS2801 = 5, UCS1903 = 6, TM1812 = 7, TM1814 = 8, SK6812 = 9 }) }),
    tuya.dp_numeric(114, { name = "sp107_screen_pattern", emit = emit.sp107ScreenPattern() }),
  },
  named_mapping = { named_mappings = {
    color = sp107_color_write,
    color_hue = function(device, value, context) return sp107_color_write(device, { hue = value }, context) end,
    color_saturation = function(device, value, context) return sp107_color_write(device, { saturation = value }, context) end,
  } },
}
for _, item in ipairs({ { 5, "main" }, { 113, "fallingDot" } }) do
  sp107e.datapoints[#sp107e.datapoints + 1] = tuya.dp_string(item[1], {
    name = "color_hue", component = item[2], read_only = true,
    converter = converter.from_only(function(value) return sp107_color_part(value, 1, 3.6) end), emit = emit.color_hue(),
  })
  sp107e.datapoints[#sp107e.datapoints + 1] = tuya.dp_string(item[1], {
    name = "color_saturation", component = item[2], read_only = true,
    converter = converter.from_only(function(value) return sp107_color_part(value, 5, 10) end), emit = emit.color_saturation(),
  })
end
register_device_definition(sp107e, device_helpers.create_fingerprints("TS0601", { "_TZE204_zajeikkt" }))

return {
  id = "ef00.lights.z2m_absorption",
  registrations = device_definitions,
}
