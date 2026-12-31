
local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local zcl = require "protocol.zcl"
local device_helpers = require "contracts.helpers.family"
local common = require "contracts.helpers.ef00_presence"
local temperature_unit = require "contracts.helpers.temperature_unit"

local converter = tuya.converter
local device_definitions, register_device_definition = common.isolated_definition_registry(device_helpers.definition_registry)
local function register_presence_definition(definitions_or_table, fingerprint_list, ranges)
  return common.register_presence_definition(
    register_device_definition, definitions_or_table, fingerprint_list, ranges
  )
end
local ts0601_fingerprints = common.ts0601_fingerprints
local on_off_bool_converter = common.on_off_bool_converter
local radar_switch_converter = on_off_bool_converter
local zis01p_on_off_converter = converter.lookup_from_to({ ON = true, OFF = false })
local motion_detection_mode_zg204zm_converter = converter.lookup_from_to({
  only_pir = 0, pir_and_radar = 1, only_radar = 2,
})
local function raw_humidity_options()
  return { emit = emit.humidity(), scale = 1 }
end

local zg204zv_temperature_binding = temperature_unit.handlers({
  field_name = "zg204zv_temperature_unit",
  capability_id = "concertmirror08464.zg204zvTemperatureUnit",
  capability_emitter = emit.zg204zvTemperatureUnit(),
})


-- Z2M: _TZE284_pzm3wab5 (ZF24)


local presence_model_zf24 = {
  profile = "safety-presence-zf24-move-illuminance",
  package_group = "presence-general-2",
  datapoints = {
    tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1(), read_only = true }),
    tuya.dp_numeric(2, { name = "move_sensitivity", emit = emit.zf24MoveSensitivity() }),
    tuya.dp_static_detection_distance(4, {
      name = "detection_distance_max",
      emit = emit.zf24DetectionDistanceMax(),
    }),
    tuya.dp_target_distance(9, { name = "distance", read_only = true, emit = emit.zf24Distance() }),
    tuya.dp_numeric(101, { name = "presence_timeout", emit = emit.zf24PresenceTimeout() }),
    tuya.dp_illuminance(102, { emit = emit.illuminance(), read_only = true }),
    tuya.dp_numeric(103, { name = "presence_sensitivity", emit = emit.zf24PresenceSensitivity() }),
    tuya.dp_binary(104, { name = "state", emit = emit.zf24Function(), converter = on_off_bool_converter }),
    tuya.dp_binary(105, { name = "living_room", emit = emit.zf24LivingRoom(), converter = on_off_bool_converter }),
    tuya.dp_binary(106, { name = "bedroom", emit = emit.zf24Bedroom(), converter = on_off_bool_converter }),
    tuya.dp_binary(107, { name = "bathroom", emit = emit.zf24Bathroom(), converter = on_off_bool_converter }),
    tuya.dp_binary(108, { name = "sleep", emit = emit.zf24Sleep(), converter = on_off_bool_converter }),
    tuya.dp_binary(109, {
      name = "radar_switch",
      emit = emit.zf24RadarSwitch(),
      converter = radar_switch_converter,
    }),
  },
  query_on_configure = false,
}



register_presence_definition(presence_model_zf24, ts0601_fingerprints({

  "_TZE284_pzm3wab5",

  "_TZE284_twybxdzl",

  "_TZE284_hgeqeyuv",

  "_TZE28C1000000_hgeqeyuv",

  "_TZE28C1000000_pzm3wab5",

  "_TZE28C1000000_twybxdzl",

}))



-- Z2M: _TZE284_bw4ayyeh





























































































































local presence_model_zd24 = {

  profile = "safety-presence-zd24-illuminance-battery",
  package_group = "presence-general-2",

  datapoints = {

    tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

    -- Z2M ZD24 (tuya.ts:14896) reads DP4 raw; the value is already in metres.
    tuya.dp_numeric(4, { name = "distance", read_only = true, emit = emit.zd24Distance() }),

    tuya.dp_enum(11, {
      name = "motion_state",
      read_only = true,
      emit = emit.zd24MotionState(),
      converter = converter.from_only(converter.lookup_value({
        [0] = "none",
        [1] = "static",
        [2] = "small",
        [3] = "large",
      })),
    }),

    tuya.dp_numeric(12, { name = "fading_time", emit = emit.zd24FadingTime() }),

    tuya.dp_numeric(15, {
      name = "motion_detection_sensitivity",
      emit = emit.zd24MotionSensitivity(),
    }),

    tuya.dp_numeric(16, {
      name = "static_detection_sensitivity",
      emit = emit.zd24StaticSensitivity(),
    }),

    tuya.dp_illuminance(20, { emit = emit.illuminance() }),

    tuya.dp_battery(81, { emit = emit.battery() }),

    tuya.dp_on_off(101, {
      name = "init",
      emit = emit.zd24Init(),
      converter = on_off_bool_converter,
    }),

    -- Z2M maps DP102 with valueConverter.raw, so the wire value is the enum index.
    tuya.dp_enum(102, { datatype = tuya.DP_TYPE_VALUE,
      name = "motion_detection_mode",
      emit = emit.zd24MotionDetectionMode(),
      converter = converter.lookup_from_to({
        pir_and_radar = 0,
        only_radar = 1,
        pir_or_radar = 2,
      }),
    }),

  },

  query_on_configure = true,

}



register_presence_definition(presence_model_zd24, device_helpers.create_fingerprints("TS0601", {

  "_TZE284_bw4ayyeh",

  "_TZE2841000000_bw4ayyeh",

}))



-- Z2M: _TZE200_ikvncluo (TS0601_smart_human_presence_sensor_1)


local presence_model_zy_m100_l = {
  profile = "safety-presence-zym100l-fixed-illuminance",
  package_group = "presence-general-2",

  tuya.dp_presence(1, { emit = emit.presence() }),

  tuya.dp_numeric(2, { name = "presence_sensitivity", emit = emit.presenceSensitivityZym100l() }),

  tuya.dp_numeric(3, { name = "minimum_range", scale = 100, emit = emit.minimumRangeZym100l() }),

  tuya.dp_numeric(4, { name = "presence_detection_range", scale = 100, emit = emit.presenceDetectionRangeZym100l() }),

  -- Z2M exposes DP6 as a read-only six-value diagnostic result
  -- (legacy.ts tuyaHPSCheckingResult), not a writable on/off switch.
  tuya.dp_enum(6, {
    name = "self_test",
    read_only = true,
    emit = emit.zym100lSelfTest(),
    converter = converter.from_only(converter.lookup_value({
      [0] = "checking",
      [1] = "check_success",
      [2] = "check_failure",
      [3] = "others",
      [4] = "comm_fault",
      [5] = "radar_fault",
    })),
  }),

  tuya.dp_numeric(9, { name = "presence_target_distance", scale = 100, emit = emit.presenceTargetDistanceZym100l() }),

  tuya.dp_numeric(101, { name = "detection_delay", scale = 10, emit = emit.detectionDelayZym100l() }),

  tuya.dp_numeric(102, { name = "presence_fading_time", scale = 10, emit = emit.presenceFadingTimeZym100l() }),

  tuya.dp_illuminance(104, { emit = emit.illuminance() }),

}



register_presence_definition(presence_model_zy_m100_l, ts0601_fingerprints({

  "_TZE200_ikvncluo",

  "_TZE200_lyetpprm",

  "_TZE200_jva8ink8",

  "_TZE204_xpq2rzhq",

  "_TZE200_holel4dk",

  "_TZE200_xpq2rzhq",

  "_TZE200_wukb7rhc",

  "_TZE204_xsm7l9xa",

  "_TZE204_ztc6ggyl",

  "_TZE200_ztc6ggyl",

  "_TZE200_sgpeacqp",

  "_TZE204_fwondbzy",

  "_TZE284_fwondbzy",
  "_TZE28C1000000_fwondbzy",

  "_TZE284_xpq2rzhq",

}))



register_presence_definition(presence_model_zy_m100_l, {

  device_helpers.create_fingerprint("Tuya", "ZY-M100-L"),

  device_helpers.create_fingerprint("Moes", "ZSS-QY-HP"),

})



-- Z2M: _TZE204_sxm7l9xa (ZY-M100-S_1)


local presence_model_zy_m100_s_1 = {
  profile = "safety-presence-zym100s1-range-illuminance",
  package_group = "presence-general-2",

  tuya.dp_illuminance(104, { emit = emit.illuminance() }),

  tuya.dp_presence(105, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_numeric(106, { name = "radar_sensitivity", emit = emit.zym100s1RadarSensitivity() }),

  tuya.dp_numeric(107, { name = "maximum_range", scale = 100, emit = emit.zym100s1MaximumRange() }),

  tuya.dp_numeric(108, { name = "minimum_range", scale = 100, emit = emit.zym100s1MinimumRange() }),

  tuya.dp_numeric(109, {
    name = "target_distance",
    scale = 100,
    read_only = true,
    emit = emit.zym100s1TargetDistance(),
  }),

  tuya.dp_numeric(110, { name = "fading_time", scale = 10, emit = emit.zym100s1FadingTime() }),

  tuya.dp_numeric(111, { name = "detection_delay", scale = 10, emit = emit.zym100s1DetectionDelay() }),

}



register_presence_definition(presence_model_zy_m100_s_1, ts0601_fingerprints({

  "_TZE204_sxm7l9xa",

  "_TZE204_e5m9c5hl",

}))



register_presence_definition(presence_model_zy_m100_s_1, {

  device_helpers.create_fingerprint("Wenzhi", "WZ-M100-W"),

})



-- Z2M: _TZE204_qasjif9e (ZY-M100-S_2)


local presence_model_zy_m100_s_2 = {
  profile = "safety-presence-zym100s2-range-illuminance",
  package_group = "presence-general-2",

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_numeric(2, { name = "radar_sensitivity", emit = emit.zym100s2RadarSensitivity() }),

  tuya.dp_numeric(3, { name = "minimum_range", scale = 100, emit = emit.zym100s2MinimumRange() }),

  tuya.dp_numeric(4, { name = "maximum_range", scale = 100, emit = emit.zym100s2MaximumRange() }),

  tuya.dp_numeric(9, {
    name = "target_distance",
    scale = 100,
    read_only = true,
    emit = emit.zym100s2TargetDistance(),
  }),

  tuya.dp_numeric(101, { name = "detection_delay", scale = 10, emit = emit.zym100s2DetectionDelay() }),

  tuya.dp_numeric(102, { name = "fading_time", scale = 10, emit = emit.zym100s2FadingTime() }),

  tuya.dp_illuminance(104, { emit = emit.illuminance() }),

}



register_presence_definition(presence_model_zy_m100_s_2, ts0601_fingerprints({

  "_TZE204_qasjif9e",

  "_TZE200_qasjif9e",

  "_TZE204_ztqnh5cg",

  "_TZE204_iadro9bf",

}))



register_presence_definition(presence_model_zy_m100_s_2, {

  device_helpers.create_fingerprint("iHseno", "TY_24G_Sensor_V2"),

})

-- Z2M ZY-M100-S_2 (tuya.ts:13894) branches on manufacturerName: _TZE284_iadro9bf
-- reports presence with trueFalse0 instead of trueFalse1 and puts illuminance on
-- DP12 rather than DP104, so it cannot share the definition above.
local presence_model_zy_m100_s_2_iadro9bf = {
  profile = "safety-presence-zym100s2-range-illuminance",
  package_group = "presence-general-2",

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false0() }),

  tuya.dp_numeric(2, { name = "radar_sensitivity", emit = emit.zym100s2RadarSensitivity() }),

  tuya.dp_numeric(3, { name = "minimum_range", scale = 100, emit = emit.zym100s2MinimumRange() }),

  tuya.dp_numeric(4, { name = "maximum_range", scale = 100, emit = emit.zym100s2MaximumRange() }),

  tuya.dp_numeric(9, {
    name = "target_distance",
    scale = 100,
    read_only = true,
    emit = emit.zym100s2TargetDistance(),
  }),

  tuya.dp_illuminance(12, { emit = emit.illuminance() }),

  tuya.dp_numeric(101, { name = "detection_delay", scale = 10, emit = emit.zym100s2DetectionDelay() }),

  tuya.dp_numeric(102, { name = "fading_time", scale = 10, emit = emit.zym100s2FadingTime() }),

}

register_presence_definition(presence_model_zy_m100_s_2_iadro9bf, ts0601_fingerprints({

  "_TZE284_iadro9bf",

}))




local presence_model_zy_hps01 = {

  tuya.dp_illuminance(12, { emit = emit.illuminance() }),

  -- Z2M ZY_HPS01 (tuya.ts:22335-22404) reports DP101 as occupancy, and every range
  -- datapoint is a raw centimetre value rather than a /100 metre reading.
  tuya.dp_occupancy(101, { emit = emit.occupancy(), converter = converter.true_false0() }),

  tuya.dp_numeric(104, { name = "presence_timeout", emit = emit.zyhps01PresenceTimeout() }),

  tuya.dp_numeric(105, { name = "move_sensitivity", emit = emit.zyhps01MoveSensitivity() }),

  tuya.dp_numeric(107, { name = "breath_sensitivity", emit = emit.zyhps01BreathSensitivity() }),

  tuya.dp_numeric(109, { name = "move_maximum_range", emit = emit.zyhps01MoveMaximumRange() }),

  tuya.dp_numeric(110, { name = "move_minimum_range", emit = emit.zyhps01MoveMinimumRange() }),

  tuya.dp_numeric(111, { name = "breath_maximum_range", emit = emit.zyhps01BreathMaximumRange() }),

  tuya.dp_numeric(112, { name = "breath_minimum_range", emit = emit.zyhps01BreathMinimumRange() }),

}



local presence_model_zy_hps01_entry = {

  profile = "safety-presence-zy-hps01-illuminance",
  package_group = "presence-general-2",

  datapoints = presence_model_zy_hps01,

  query_on_configure = true,

}



register_device_definition(presence_model_zy_hps01_entry, ts0601_fingerprints({

  "_TZE204_ex3rcdha",

  "_TZE204_lbbg34rj",

}))



register_device_definition(presence_model_zy_hps01_entry, {

  device_helpers.create_fingerprint("Nova Digital", "ZTS-MM"),

})



-- Z2M: _TZE200_kb5noeto (ZG-204ZM)


local presence_model_zg_204zm = {
  profile = "safety-presence-zg204zm-illuminance-battery",
  package_group = "presence-general-2",
  magic_packet = true,
  query_on_configure = false,
  time_start = "off",

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_static_detection_sensitivity(2, { emit = emit.zg204zmStaticSensitivity() }),

  tuya.dp_static_detection_distance(4, {
    name = "static_detection_distance",
    emit = emit.zg204zmStaticDistance(),
  }),

  tuya.dp_motion_state(101, {
    read_only = true,
    emit = emit.zg204zmMotionState(),
    converter = converter.from_only(converter.lookup_value({
      [0] = "none",
      [1] = "large",
      [2] = "small",
      [3] = "static",
    })),
  }),

  tuya.dp_fading_time(102, { emit = emit.zg204zmFadingTime() }),

  tuya.dp_illuminance(106, { emit = emit.illuminance() }),

  tuya.dp_indicator(107, {
    emit = emit.zg204zmIndicator(),
    converter = on_off_bool_converter,
  }),

  tuya.dp_battery(121, { emit = emit.battery() }),

  tuya.dp_motion_detection_mode(122, {
    emit = emit.zg204zmMotionDetectionMode(),
    converter = motion_detection_mode_zg204zm_converter,
  }),

  tuya.dp_motion_detection_sensitivity(123, { emit = emit.zg204zmMotionSensitivity() }),

}

-- Z2M notes this model reports illuminance over the standard ZCL cluster in
-- addition to DP106 (Koenkk/zigbee-herdsman-converters#10897), so both paths
-- feed the same capability.
presence_model_zg_204zm.zcl_clusters = {
  zcl.illuminance({ configure_reporting = false, read_only = true }),
}



register_presence_definition(presence_model_zg_204zm, {

  device_helpers.create_fingerprint("AOYAN", "AY205Z"),
  device_helpers.create_fingerprint("HOBEIAN", "ZG-204ZM"),

  device_helpers.create_fingerprint("_TZE200_2aaelwxk", "TS0601"),

  device_helpers.create_fingerprint("_TZE200_kb5noeto", "TS0601"),

  device_helpers.create_fingerprint("_TZE200_tyffvoij", "TS0601"),

  device_helpers.create_fingerprint("_TZE200_yflzeeqj", "TS0601"),

})



-- Z2M: _TZE200_ka8l86iu / _TZE200_zbfmvj13


local presence_model_zg_204zk = {
  profile = "safety-presence-zg204zk-battery",
  package_group = "presence-general-2",

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_static_detection_sensitivity(2, { emit = emit.zg204zkStaticSensitivity() }),

  tuya.dp_static_detection_distance(4, {
    name = "detection_distance",
    emit = emit.zg204zkDetectionDistance(),
  }),

  tuya.dp_fading_time(102, { emit = emit.zg204zkFadingTime() }),

  -- Z2M ZG-204ZK has no illuminance expose, so DP106 stays internal.
  tuya.dp_illuminance(106, {}),

  tuya.dp_indicator(107, {
    emit = emit.zg204zkIndicator(),
    converter = on_off_bool_converter,
  }),

  tuya.dp_battery(121, { emit = emit.battery() }),

  tuya.dp_binary(122, {
    name = "anti_interference",
    emit = emit.zg204zkAntiInterference(),
    converter = on_off_bool_converter,
  }),

  tuya.dp_motion_detection_sensitivity(123, { emit = emit.zg204zkMotionSensitivity() }),

}



register_presence_definition(presence_model_zg_204zk, {

  device_helpers.create_fingerprint("_TZE200_ka8l86iu", "TS0601"),

  device_helpers.create_fingerprint("_TZE200_zbfmvj13", "TS0601"),

  device_helpers.create_fingerprint("HOBEIAN", "ZG-204ZK"),

})



-- Z2M: ZG-204ZE / _TZE200_cq8lu23i / _TZE200_4pm4pekt


local presence_model_zg_204ze = {
  profile = "safety-presence-zg204ze-illuminance-battery",
  package_group = "presence-general-2",

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_motion_detection_sensitivity(2, { emit = emit.zg204zeMotionSensitivity() }),

  tuya.dp_fading_time(102, { emit = emit.zg204zeFadingTime() }),

  tuya.dp_illuminance(106, { emit = emit.illuminance() }),

  tuya.dp_illuminance_interval(107, { emit = emit.zg204zeIlluminanceInterval() }),

  tuya.dp_indicator(108, {
    emit = emit.zg204zeIndicator(),
    converter = on_off_bool_converter,
  }),

  tuya.dp_battery(110, { emit = emit.battery() }),

}



register_presence_definition(presence_model_zg_204ze, {

  device_helpers.create_fingerprint("ZG-204ZE", "CK-BL702-MWS-01(7016)"),

  device_helpers.create_fingerprint("_TZE200_cq8lu23i", "TS0601"),

  device_helpers.create_fingerprint("_TZE200_4pm4pekt", "TS0601"),

  -- Z2M lists _TZE200_y8jijhba under ZG-204ZE (tuya.ts:24769), not ZG-204ZV.
  device_helpers.create_fingerprint("_TZE200_y8jijhba", "TS0601"),

  device_helpers.create_fingerprint("HOBEIAN", "ZG-204ZE"),

})



-- Z2M: _TZE200_uli8wasj / _TZE200_grgol3xp / _TZE200_rhgsbacq / _TZE200_y8jijhba


local function ay204t_report(mapping)
  local from_device = mapping.from_device or (mapping.converter and mapping.converter.from)
  mapping.from_device = function(value, device, context)
    local manufacturer = device:get_manufacturer()
    if (manufacturer ~= "AOYAN" and manufacturer ~= "AOYAN " and manufacturer ~= "AOYAN  ")
      or device:get_model() ~= "AY204T"
      or context.raw_value == 0xFFFF then return nil end
    if from_device then return from_device(value, device, context, mapping) end
    return value
  end
  return mapping
end

local presence_model_zg_204zv = {
  profile = "safety-presence-zg204zv-illuminance-temp-humidity-battery",
  package_group = "presence-general-2",

  -- #49 confirms these EP1 reports only for the existing AY204T exact.
  -- No standard reporting configuration or extra queries are established.
  zcl_clusters = {
    ay204t_report(zcl.temperature({endpoint=1, read_only=true, configure_reporting=false,
      read_on_configure=false, read_on_refresh=false})),
    ay204t_report(zcl.humidity({endpoint=1, read_only=true, configure_reporting=false,
      read_on_configure=false, read_on_refresh=false})),
    ay204t_report(zcl.illuminance({endpoint=1, read_only=true, configure_reporting=false,
      read_on_configure=false, read_on_refresh=false})),
  },

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_motion_detection_sensitivity(2, { emit = emit.zg204zvMotionSensitivity() }),

  tuya.dp_humidity(101, raw_humidity_options()),

  tuya.dp_fading_time(102, { emit = emit.zg204zvFadingTime() }),

  tuya.dp_humidity_calibration(104, { emit = emit.zg204zvHumidityCalibration() }),

  tuya.dp_temperature_calibration(105, { emit = emit.zg204zvTemperatureCalibration() }),

  tuya.dp_illuminance(106, { emit = emit.illuminance() }),

  tuya.dp_illuminance_interval(107, { emit = emit.zg204zvIlluminanceInterval() }),

  tuya.dp_indicator(108, {
    emit = emit.zg204zvIndicator(),
    converter = on_off_bool_converter,
  }),

  tuya.dp_temperature_unit(109, { datatype = tuya.DP_TYPE_VALUE,
    emit = zg204zv_temperature_binding.unit_emitter,
    converter = zg204zv_temperature_binding.converter,
  }),

  tuya.dp_battery(110, { emit = emit.battery() }),

  tuya.dp_temperature(111, {
    emit = zg204zv_temperature_binding.temperature_emitter,
    read_only = true,
  }),

}



local presence_model_zg_204zv_fingerprints = ts0601_fingerprints({

  "_TZE200_uli8wasj",

  "_TZE200_grgol3xp",

  "_TZE200_rhgsbacq",

  "HOBEIAN:ZG-204ZV",

})

-- The original Z2M identity and both #49 identities are explicit aliases.
-- Preserve each raw string; do not trim arbitrary Basic-cluster values.
presence_model_zg_204zv_fingerprints[#presence_model_zg_204zv_fingerprints + 1] = {
  manufacturer = "AOYAN",
  model = "AY204T",
}
presence_model_zg_204zv_fingerprints[#presence_model_zg_204zv_fingerprints + 1] = {
  manufacturer = "AOYAN ",
  model = "AY204T",
}
presence_model_zg_204zv_fingerprints[#presence_model_zg_204zv_fingerprints + 1] = {
  manufacturer = "AOYAN  ",
  model = "AY204T",
}
register_presence_definition(presence_model_zg_204zv, presence_model_zg_204zv_fingerprints)



-- Z2M: _TZE200_vuqzj1ej / _TZE200_hdih4foa


local presence_model_zg_204zh = {
  profile = "safety-presence-zg204zh-illuminance-temp-humidity-battery",
  package_group = "presence-general-2",

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),

  tuya.dp_static_detection_sensitivity(2, { emit = emit.zg204zhStaticSensitivity() }),

  tuya.dp_numeric(4, {
    name = "static_detection_distance",
    scale = 100,
    emit = emit.zg204zhStaticDistance(),
  }),

  tuya.dp_humidity(101, raw_humidity_options()),

  tuya.dp_fading_time(102, { emit = emit.zg204zhFadingTime() }),

  tuya.dp_enum(103, {
    name = "motion_state",
    read_only = true,
    emit = emit.zg204zhMotionState(),
    converter = converter.from_only(converter.lookup_value({
      [0] = "none",
      [1] = "large",
      [2] = "small",
      [3] = "static",
    })),
  }),

  tuya.dp_humidity_calibration(104, { emit = emit.zg204zhHumidityCalibration() }),

  tuya.dp_temperature_calibration(105, { emit = emit.zg204zhTemperatureCalibration() }),

  tuya.dp_illuminance(106, { emit = emit.illuminance() }),

  tuya.dp_illuminance_interval(107, { emit = emit.zg204zhIlluminanceInterval() }),

  tuya.dp_indicator(108, {
    emit = emit.zg204zhIndicator(),
    converter = on_off_bool_converter,
  }),

  tuya.dp_temperature_unit(109, { datatype = tuya.DP_TYPE_VALUE, emit = emit.zg204zhTemperatureUnit() }),

  tuya.dp_battery(110, { emit = emit.battery() }),

  tuya.dp_temperature(111, { emit = emit.temperature() }),

  tuya.dp_motion_detection_mode(112, { emit = emit.zg204zhMotionDetectionMode() }),

  tuya.dp_motion_detection_sensitivity(123, { emit = emit.zg204zhMotionSensitivity() }),

}



register_presence_definition(presence_model_zg_204zh, ts0601_fingerprints({

  "_TZE200_vuqzj1ej",

  "_TZE200_hdih4foa",

  "AOYAN:AY208Z",

  "HOBEIAN:ZG-204ZH",

}))



-- Z2M: _TZE200_p9zbdqgs


local presence_model_zg_204zq = {

  profile = "safety-presence-zg204zq-illuminance-temp-humidity-battery",
  package_group = "presence-general-2",

  datapoints = {

  tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1(), read_only = true }),

  tuya.dp_humidity(101, { emit = emit.humidity(), scale = 1, read_only = true }),

  tuya.dp_fading_time(102, { emit = emit.zg204zqFadingTime() }),

  tuya.dp_humidity_calibration(104, { emit = emit.zg204zqHumidityCalibration() }),

  tuya.dp_temperature_calibration(105, { emit = emit.zg204zqTemperatureCalibration() }),

  tuya.dp_illuminance(106, { emit = emit.illuminance(), read_only = true }),

  tuya.dp_illuminance_interval(107, { emit = emit.zg204zqIlluminanceInterval() }),

  tuya.dp_indicator(108, { emit = emit.zg204zqIndicator(), converter = on_off_bool_converter }),

  tuya.dp_temperature_unit(109, { datatype = tuya.DP_TYPE_VALUE,
    emit = emit.zg204zqTemperatureUnit(),
    converter = converter.lookup_from_to({ celsius = 0, fahrenheit = 1 }),
  }),

  tuya.dp_battery(110, { emit = emit.battery(), read_only = true }),

  tuya.dp_temperature(111, {
    emit = emit.temperature("C"),
    converter = converter.signed_number_pair(10),
    signed = true,
    read_only = true,
  }),

  },

  query_on_configure = false,

}



register_device_definition(presence_model_zg_204zq, ts0601_fingerprints({

  "_TZE200_p9zbdqgs",

}))



-- Z2M: _TZE284_vceqncho / _TZE284_who1jxwd


local presence_model_zis_01p = {

  profile = "safety-presence-zis01p-illuminance-battery",
  package_group = "presence-general-2",

  datapoints = {

    tuya.dp_occupancy(1, {
      emit = emit.motion(),
      converter = converter.true_false1(),
      read_only = true,
    }),

    tuya.dp_numeric(101, { name = "radar_delay", read_only = true }),

    tuya.dp_numeric(102, {
      name = "presence_distance",
      emit = emit.zis01pPresenceDistance(),
    }),

    tuya.dp_numeric(103, {
      name = "presence_sensitivity",
      emit = emit.zis01pPresenceSensitivity(),
    }),

    tuya.dp_binary(104, {
      name = "radar_switch",
      emit = emit.zis01pRadarSwitch(),
      converter = zis01p_on_off_converter,
    }),

    tuya.dp_numeric(105, {
      name = "pir_sensitivity",
      emit = emit.zis01pPirSensitivity(),
    }),

    tuya.dp_numeric(106, {
      name = "delay_time",
      emit = emit.zis01pDelayTime(),
    }),

    tuya.dp_binary(107, {
      name = "led_switch",
      emit = emit.zis01pLedSwitch(),
      converter = zis01p_on_off_converter,
    }),

    tuya.dp_illuminance(108, { emit = emit.illuminance(), read_only = true }),

    tuya.dp_battery(109, { emit = emit.battery(), read_only = true }),

    tuya.dp_numeric(160, { name = "pir_threshold", emit = emit.zis01pPirThreshold() }),

    tuya.dp_numeric(161, { name = "pir_trigger_pulses", read_only = true }),

    tuya.dp_numeric(162, { name = "pir_trigger_time", read_only = true }),

    tuya.dp_numeric(163, { name = "pir_lock_time", read_only = true }),

    tuya.dp_numeric(164, { name = "radar_threshold", emit = emit.zis01pRadarThreshold() }),

    tuya.dp_numeric(165, { name = "radar_distance_door_test", read_only = true }),

  },

  query_on_configure = false,

}



register_device_definition(presence_model_zis_01p, ts0601_fingerprints({

  "_TZE284_vceqncho",

  "_TZE284_who1jxwd",

}))

-- Z2M lists AOYAN AY-204ZX as a ZG-204ZK whiteLabel.
register_device_definition({
  profile = "safety-presence-zg204zk-battery",
  package_group = "presence-general-2",
  datapoints = {
    tuya.dp_presence(1, { emit = emit.presence(), converter = converter.true_false1() }),
    tuya.dp_static_detection_sensitivity(2, { emit = emit.zg204zkStaticSensitivity() }),
    tuya.dp_static_detection_distance(4, {
      name = "detection_distance", emit = emit.zg204zkDetectionDistance(),
    }),
    tuya.dp_fading_time(102, { emit = emit.zg204zkFadingTime() }),
    tuya.dp_indicator(107, { emit = emit.zg204zkIndicator(), converter = on_off_bool_converter }),
    tuya.dp_battery(121, { emit = emit.battery() }),
    tuya.dp_binary(122, {
      name = "anti_interference", emit = emit.zg204zkAntiInterference(),
      converter = on_off_bool_converter,
    }),
    tuya.dp_motion_detection_sensitivity(123, { emit = emit.zg204zkMotionSensitivity() }),
  },
  query_on_configure = true,
}, { device_helpers.create_fingerprint("AOYAN", "AY-204ZX") })

-- HS204ZV. Keep AY204T's standard-cluster overrides on its own registration.
do
  local previous = presence_model_zg_204zv
  local sensor = {
    profile = "safety-presence-hs204zv", package_group = "presence-general-2",
    datapoints = {}, magic_packet = true, mcu_version_request_on_configure = false,
    capability_commands = {
      { capability_id = "concertmirror08464.hs204zvMotionDetectionSensitivity", command_name = "setMotionDetectionSensitivity",
        argument_name = "motionDetectionSensitivity", mapping_name = "motion_detection_sensitivity" },
      { capability_id = "concertmirror08464.hs204zvFadingTime", command_name = "setFadingTime",
        argument_name = "fadingTime", mapping_name = "fading_time" },
      { capability_id = "concertmirror08464.hs204zvHumidityCalibration", command_name = "setHumidityCalibration",
        argument_name = "humidityCalibration", mapping_name = "humidity_calibration" },
      { capability_id = "concertmirror08464.hs204zvTemperatureCalibration", command_name = "setTemperatureCalibration",
        argument_name = "temperatureCalibration", mapping_name = "temperature_calibration" },
      { capability_id = "concertmirror08464.hs204zvIlluminanceInterval", command_name = "setIlluminanceInterval",
        argument_name = "illuminanceInterval", mapping_name = "illuminance_interval" },
      { capability_id = "concertmirror08464.hs204zvIndicator", command_name = "setIndicator",
        argument_name = "indicator", mapping_name = "indicator" },
      { capability_id = "concertmirror08464.hs204zvTemperatureUnit", command_name = "setTemperatureUnit",
        argument_name = "temperatureUnit", mapping_name = "temperature_unit" },
    },
  }
  local limits = { [2] = {0, 19} }
  local display_unit = emit.hs204zvTemperatureUnit()
  -- DP109 affects display only. DP111 is always tenths of a degree Celsius.
  local function celsius(raw) return raw / 10 end
  sensor.query_on_configure, sensor.query_on_announce = false, false
  sensor.initial_custom_state_query, sensor.refresh_state_query = false, true
  sensor.auto_time, sensor.force_time_updates, sensor.time_start = false, false, "off"
  sensor.auto_connection_status, sensor.respond_to_mcu_version_response = false, false
  sensor.message = { datapoints = false } -- apply the validated frame exactly once

  local function endpoint(device)
    local ep = device:get_endpoint(0xEF00)
    local cached = device:get_field("tuya_cluster_endpoint")
    if type(ep) == "number" and ep % 1 == 0 and ep > 0 and ep <= 240 and (not cached or ep == cached) then
      return ep
    end
  end

  -- Limits are expressed in raw device units. Never round an invalid setting into range.
  limits[102], limits[104], limits[105], limits[107] = {0, 28800}, {-30, 30}, {-20, 20, 10}, {1, 720}
  local function reject(device, value, mapping)
    if not endpoint(device) then return true end
    local dp = mapping.dp
    if dp == 103 or dp == 108 then return value ~= "on" and value ~= "off" end
    if dp == 109 then return value ~= "celsius" and value ~= "fahrenheit" end
    local bounds = limits[dp]
    if not bounds or type(value) ~= "number" or value ~= value then return true end
    local scale = bounds[3] or 1
    return value < bounds[1] / scale or value > bounds[2] / scale
      or math.floor(value * scale + 0.5) / scale ~= value
  end

  -- Copy mappings before changing policy. Do not copy the neighbour's ZCL or lifecycle.
  local emitters = {
    [102] = emit.hs204zvFadingTime(),
    [2] = emit.hs204zvMotionDetectionSensitivity(),
    [108] = emit.hs204zvIndicator(),
    [105] = emit.hs204zvTemperatureCalibration(),
    [104] = emit.hs204zvHumidityCalibration(),
    [107] = emit.hs204zvIlluminanceInterval(),
  }
  local by_dp = {}
  for _, original in ipairs(previous) do
    local item = {}
    for key, value in pairs(original) do item[key] = value end
    local dp = item.dp
    item.component = "main"
    if emitters[dp] then item.emit = emitters[dp] end
    item.read_only = dp == 1 or dp == 101 or dp == 106 or dp == 110 or dp == 111
    if dp == 109 then
      local unit_converter = converter.lookup_from_to({ celsius = 0, fahrenheit = 1 })
      item.converter = unit_converter
      item.emit = display_unit
      item.field, item.persist = "hs204_reported_unit", true
    elseif dp == 111 then
      item.from_device, item.emit = celsius, emit.temperature("C")
    end
    if not item.read_only then
      item.skip, item.suppress_optimistic_state = reject, true
      item.command_id, item.transaction = 0x00, 0x0100 -- UINT16 seq 1 via the shared >I2 encoder
    end
    by_dp[dp] = item
    sensor.datapoints[#sensor.datapoints + 1] = item
  end

  local function valid(info)
    local dp, kind, length, value = info.dp, info.datatype, info.length, info.value
    if not by_dp[dp] then return false end
    if dp == 103 or dp == 108 then
      return kind == 1 and length == 1 and type(value) == "boolean"
    end
    -- ZHC getDataValue distinguishes a number from a boolean. trueFalse1 uses numeric 1.
    if type(value) ~= "number" or not ((kind == 2 and length == 4) or (kind == 4 and length == 1)
        or (kind == 5 and (length == 1 or length == 2 or length == 4))) then return false end
    if dp == 1 or dp == 109 then return value == 0 or value == 1 end
    if dp == 101 or dp == 110 then return value >= 0 and value <= 100 end
    if dp == 106 then return value >= 0 and value <= 100000 end
    if dp == 111 then return true end
    local bounds = limits[dp]
    return bounds and value >= bounds[1] and value <= bounds[2]
  end

  local function duplicate(device, ep, sequence)
    if sequence == nil then return false end
    local key = "hs204_recent_" .. ep
    local recent, now = device:get_field(key) or {}, os.time()
    for i = #recent, 1, -1 do
      if recent[i].expires <= now then table.remove(recent, i)
      elseif recent[i].seq == sequence then return true end
    end
    if #recent == 5 then table.remove(recent, 1) end
    recent[#recent + 1] = { seq = sequence, expires = now + 10 }
    device:set_field(key, recent, { persist = false })
    return false
  end
  local function remember(device, key, value)
    if value and device:get_field(key) ~= value then device:set_field(key, value, { persist = true }) end
  end
  local function native_build(device)
    local native = device:get_field("hs204_sw_build") or (device.data and device.data.firmwareFullVersion)
    if type(native) == "string" and native ~= "" then return native end
  end
  local function basic_version(device, body)
    for _, row in ipairs(body.attr_records or {}) do
      if (not row.status or row.status.value == 0) and row.attr_id and row.data_type and row.data then
        local id, kind, value = row.attr_id.value, row.data_type.value, row.data.value
        if id == 0x4000 and kind == 0x42 and type(value) == "string" and value ~= "" then
          remember(device, "hs204_sw_build", value)
        elseif id == 1 and kind == 0x20 and type(value) == "number" and value > 0 and value <= 255 then
          remember(device, "hs204_app", string.format("%d.%d.%d", value >> 6, (value >> 4) & 3, value & 15))
        end
      end
    end
    local version = native_build(device)
    if device:get_model() ~= "TS0601" then version = version or device:get_field("hs204_app") end
    remember(device, "hs204_firmware", version)
  end

  local carriers = { [1] = true, [2] = true, [5] = true, [6] = true, [10] = true }
  sensor.zigbee_message_handler = function(device, msg)
    local address = msg and msg.address_header
    local header = msg and msg.body and msg.body.zcl_header
    local body = msg and msg.body and msg.body.zcl_body
    if not address or not header or not body or not address.profile or address.profile.value ~= 0x0104
        or not address.dest_endpoint or address.dest_endpoint.value ~= 1
        or not address.cluster or not address.src_endpoint or not address.src_addr then return end
    local peer = device:get_short_address()
    if type(peer) == "string" then peer = tonumber(peer, 16) end
    if not peer or address.src_addr.value ~= peer then return end
    local cluster, ep = address.cluster.value, address.src_endpoint.value
    local fc, cmd = header.frame_ctrl and header.frame_ctrl.value, header.cmd and header.cmd.value
    if cluster == 0 and ep and ep == device:get_endpoint(0) and (fc == 8 or fc == 24) and (cmd == 1 or cmd == 10) then
      basic_version(device, body)
      return
    end
    if cluster ~= 0xEF00 or not ep or ep ~= endpoint(device) or (fc ~= 9 and fc ~= 25)
        or type(body.body_bytes) ~= "string" then return end
    if cmd == 0x25 then
      if #body.body_bytes == 2 then tuya.send_connection_status(device, nil, "\1") end
      return
    end
    if cmd == 0x11 and device:get_model() == "TS0601" and not native_build(device) then
      local app = device:get_field("hs204_app")
      local mcu = #body.body_bytes == 3 and tuya.parse_mcu_version_response(msg)
      if app and mcu and mcu.version_raw ~= 0 then
        remember(device, "hs204_firmware", "Zigbee module: " .. app .. ", MCU module: " .. mcu.version)
      end
      return
    end
    if not carriers[cmd] then return end
    local frame = tuya.parse_datapoint_report(msg)
    if not frame or frame.endpoint ~= ep then return end
    local last = {}
    for _, info in ipairs(frame.datapoints) do last[info.dp] = info end
    frame.hs204_previous_unit = device:get_field("hs204_reported_unit")
    local accepted = false
    for _, info in ipairs(frame.datapoints) do
      if last[info.dp] == info and valid(info) then
        if not accepted and duplicate(device, ep, header.seqno and header.seqno.value) then return end
        accepted = true
        tuya.apply_datapoint_mapping(device, info, sensor.datapoints, { frame = frame, endpoint = ep })
      end
    end
  end
  register_presence_definition(sensor, {
    device_helpers.create_fingerprint("_TZD200_vfh3tuo1", "TS0202"),
  })
end

return {
  id = "ef00.presence.general.2",
  registrations = device_definitions,
}
