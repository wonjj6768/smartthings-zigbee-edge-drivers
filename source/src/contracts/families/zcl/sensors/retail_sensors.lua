local SHARED_VALUE_0 = "eWeLink"
local SHARED_VALUE_1 = "HEIMAN"
local SHARED_VALUE_2 = "Schneider Electric"
local THIRD_REALITY = "Third Reality, Inc"
local CONST_1 = "third_ws_application_version"
local zcl = require "protocol.zcl"
local versioned_battery = require "contracts.helpers.versioned_battery"
local device_helpers = require "contracts.helpers.family"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"
local device_management = require "st.zigbee.device_management"
local cluster_base = require "st.zigbee.cluster_base"
local shared_definitions = require "contracts.helpers.zcl_sensor_definitions"
local fp = device_helpers.create_fingerprint

local device_definitions, register = device_helpers.definition_registry()

local function bind_clusters_by_endpoint(bindings)
  return function(driver, device)
    for _, binding in ipairs(bindings) do
      for _, cluster_id in ipairs(binding.clusters) do
        device:send(device_management.build_bind_request(
          device,
          cluster_id,
          driver.environment_info.hub_zigbee_eui,
          binding.endpoint
        ))
      end
    end
  end
end

local function notification_only_ias(mapping)
  -- ZHC m.iasZoneAlarm receives ZoneStatus notifications without configuring
  -- attribute reporting or an initial read; SmartThings auto-enroll stays set.
  mapping.minimum_interval = nil
  mapping.maximum_interval = nil
  mapping.reportable_change = nil
  mapping.read_on_configure = false
  return mapping
end

local ewelink_motion_sensor = {
  profile = "safety-motion-battery-low-battery-voltage-ewelink-pending",
  zcl_clusters = {
    notification_only_ias(zcl.motion()),
    notification_only_ias(zcl.battery_low()),
    zcl.battery({
      minimum_interval = 3600,
      maximum_interval = 7200,
    }),
    zcl.battery_voltage({
      minimum_interval = 3600,
      maximum_interval = 7200,
      reportable_change = 100,
    }),
  },
}
local third_reality_3rms_motion_sensor = {
  profile = "safety-motion-battery-low-battery-voltage-3rms-pending",
  zcl_clusters = {
    zcl.motion(),
    zcl.battery_low(),
    zcl.battery(),
    zcl.battery_voltage(),
  },
}
versioned_battery.apply(third_reality_3rms_motion_sensor, "thirdreality_3rms")
local third_reality_3rsmr_motion_sensor = {
  profile = "safety-motion-battery-low-battery-voltage-3rsmr-pending",
  zcl_clusters = {
    zcl.motion(),
    zcl.battery_low(),
    zcl.battery(),
    zcl.battery_voltage(),
  },
}
local third_reality_3rps_presence_sensor = {
  profile = "safety-motion-battery-3rps-pending",
  zcl_clusters = {
    zcl.motion(),
    zcl.battery(),
    zcl.cluster_attribute(0xFF01, 0x0060, {
      name = "rps_sensitivity", endpoint = 1, mfg_code = 0x1407,
      data_type = data_types.Uint8, write_type = data_types.Uint8,
      read_on_configure = true, emit = emit.rpsSensitivity(),
    }),
    zcl.cluster_attribute(0xFF01, 0x0003, {
      name = "rps_calibration", endpoint = 1, mfg_code = 0x1407,
      data_type = data_types.Uint8, write_type = data_types.Uint8,
      read_on_configure = true, emit = emit.rpsCalibration(),
      from_device = function(value) return value == 1 and "Press" or nil end,
      to_device = function(value) return value == "Press" and 1 or nil end,
    }),
  },
}
local motion_tamper_battery_low_battery_sensor = {
  profile = "safety-motion-tamper-battery-battery-low",
  zcl_clusters = {
    zcl.motion(),
    zcl.tamper(),
    zcl.battery_low(),
    zcl.battery(),
  },
}
local occupancy_motion_illuminance_sensor = {
  profile = "safety-motion-illuminance",
  zcl_clusters = {
    zcl.occupancy({ emit = emit.motion() }),
    zcl.illuminance(),
  },
}
local candeo_motion_illuminance_sensor = {
  profile = "safety-motion-illuminance-battery-candeo-pending",
  datapoints = {
    { dp = 9, datatype = 0x04, name = "candeo_motion_sensitivity", emit = emit.candeoMotionSensitivity(),
      from_device = function(value) return ({ [0] = "low", "medium", "high" })[value] end,
      to_device = function(value) return ({ low = 0, medium = 1, high = 2 })[value] end },
    { dp = 10, datatype = 0x04, name = "candeo_motion_keep_time", emit = emit.candeoMotionKeepTime(),
      from_device = function(value) return ({ [0] = "10", "30", "60", "120" })[value] end,
      to_device = function(value) return ({ ["10"] = 0, ["30"] = 1, ["60"] = 2, ["120"] = 3 })[value] end },
    -- ZHC valueConverter.raw is numeric identity here; the wire type is VALUE.
    { dp = 102, datatype = 0x02, name = "candeo_light_interval", emit = emit.candeoLightInterval("min") },
  },
  zcl_clusters = {
    zcl.tuya_magic_packet(),
    zcl.motion(),
    zcl.illuminance({ configure_reporting = false,
      converter = { from = function(raw)
        local lux = 10 ^ ((raw - 1) / 10000)
        if lux <= 2200 then lux = -7.969192 + 0.0151988 * lux
        elseif lux <= 2500 then lux = -1069.189434 + 0.4950663 * lux
        else lux = 78029.21628 - 61.73575 * lux + 0.01223567 * lux * lux end
        return math.floor(math.max(1, lux) + 0.5)
      end },
    }),
    zcl.battery(),
  },
}
local contact_sensor = {
  profile = "safety-contact-battery",
  zcl_clusters = {
    zcl.contact(),
    zcl.battery(),
  },
}

local contact_battery_low_sensor = {
  profile = "safety-contact-battery-low-battery",
  zcl_clusters = {
    zcl.contact(),
    zcl.battery_low(),
    zcl.battery(),
  },
}

local shyugj_contact_sensor = {
  profile = "safety-contact-tamper-battery-low-battery",
  zcl_clusters = {
    zcl.contact_alarm_1_or_2(),
    zcl.tamper(),
    zcl.battery_low(),
    zcl.battery(),
  },
}

local ewelink_contact_sensor = {
  profile = "safety-contact-battery-low-battery-voltage",
  zcl_clusters = {
    zcl.contact(),
    zcl.battery_low(),
    zcl.battery(),
    zcl.battery_voltage(),
  },
}

local third_reality_door_sensor = {
  profile = "safety-contact-battery-low-battery-voltage",
  zcl_clusters = {
    zcl.contact(),
    zcl.battery_low(),
    zcl.battery(),
    zcl.battery_voltage(),
  },
}

local third_reality_tilt_sensor = {
  profile = "safety-contact-battery-low-battery",
  zcl_clusters = {
    zcl.contact(),
    zcl.battery_low(),
    zcl.battery(),
  },
}
local water_sensor = {
  profile = "safety-water-leak-battery",
  zcl_clusters = {
    zcl.water(),
    zcl.battery(),
  },
}
local water_battery_low_battery_sensor = shared_definitions.water_battery_low_battery_sensor
local function third_ws_setting(device, mapping, value)
  local raw = value
  if mapping.attribute_id==0x10 then raw=({ON=1,OFF=0})[value] end
  if type(raw)~="number" or raw%1~=0 or raw<0 or raw>255 then return false end
  device:send(cluster_base.write_manufacturer_specific_attribute(device,0xFF01,mapping.attribute_id,
    0x1233,data_types.Uint8,raw):to_endpoint(1))
  device:send(cluster_base.read_manufacturer_specific_attribute(device,0xFF01,mapping.attribute_id,0x1233):to_endpoint(1))
  return true
end

local third_ws_water = zcl.water({endpoint=1,read_only=true,read_on_refresh=false,ias_configure_method=0})
third_ws_water.minimum_interval, third_ws_water.maximum_interval, third_ws_water.reportable_change = nil, nil, nil
third_ws_water.read_on_configure = false

local third_reality_water_sensor = {
  profile = "safety-water-leak-battery-low-battery-3rws18bz-pending",
  magic_packet = false,
  zcl_clusters = {
    zcl.switch({endpoint=1,minimum_interval=0,maximum_interval=65000,suppress_optimistic_state=true}),
    third_ws_water,
    zcl.battery_low({endpoint=1,configure_reporting=false,read_only=true,read_on_configure=false,
      read_on_refresh=false,ias_configure_method=0,emit=function(_,value)
        return value and capabilities.batteryLevel.battery.critical() or capabilities.batteryLevel.battery.normal()
      end}),
    zcl.battery({endpoint=1,read_only=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,
      from_device=function(value,device,context)
        if context.raw_value==255 then return nil end
        local version=device:get_field(CONST_1)
        return version and version<=0x17 and context.raw_value or value
      end}),
    zcl.cluster_attribute(0,1,{name=CONST_1,endpoint=1,data_type=data_types.Uint8,
      read_only=true,read_on_configure=true,emit=function(device,value)
        device:set_field(CONST_1,value,{persist=true})
      end}),
    zcl.cluster_attribute(0xFF01,0x10,{name="third_ws_buzzer",endpoint=1,data_type=data_types.Uint8,
      write_type=data_types.Uint8,mfg_code=0x1233,read_on_configure=true,suppress_optimistic_state=true,
      emit=emit.thirdWsBuzzer(),sender=third_ws_setting,
      from_device=function(value) return value==1 and "ON" or "OFF" end}),
    zcl.cluster_attribute(0xFF01,0x11,{name="third_ws_buzzer_minutes",endpoint=1,data_type=data_types.Uint8,
      write_type=data_types.Uint8,mfg_code=0x1233,read_on_configure=true,suppress_optimistic_state=true,
      numeric_range={minimum=0,maximum=255},emit=emit.thirdWsBuzzerMinutes(),sender=third_ws_setting}),
  },
}
local temp_humidity_sensor = {
  profile = "sensors-temp-humidity-battery",
  zcl_clusters = {
    zcl.temperature(),
    zcl.humidity(),
    zcl.battery(),
  },
}
local temp_humidity_voltage_sensor = {
  profile = "sensors-temp-humidity-battery-voltage",
  zcl_clusters = {
    zcl.temperature(),
    zcl.humidity(),
    zcl.battery(),
    zcl.battery_voltage(),
  },
}
local frient_temp_humidity_sensor = {
  profile = "sensors-temp-humidity-battery-voltage",
  zcl_clusters = {
    zcl.temperature({ endpoint = 38 }),
    zcl.humidity({ endpoint = 38 }),
    zcl.battery({ endpoint = 38 }),
    zcl.battery_voltage({ endpoint = 38 }),
  },
  configure = bind_clusters_by_endpoint({
    { endpoint = 38, clusters = { 0x0402, 0x0405, 0x0001 } },
  }),
}
local third_reality_3rths_sensor = {
  profile = "sensors-temp-humidity-battery-3rths-pending",
  zcl_clusters = {
    zcl.temperature(),
    zcl.humidity(),
    zcl.battery(),
  },
}
local third_reality_3rths0324_sensor = {
  profile = "sensors-temp-humidity-battery-3rths0324-pending",
  advanced_remote = true,
  zcl_clusters = {
    zcl.temperature(),
    zcl.humidity(),
    zcl.battery(),
    zcl.cluster_attribute(0xFF01, 0x0031, {
      name = "third_rths0324_celsius_calibration",
      emit = emit.thirdRths0324CelsiusCal(),
      data_type = data_types.Int16,
      scale = 100,
      mfg_code = 0x1407,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 100,
    }),
    zcl.cluster_attribute(0xFF01, 0x0032, {
      name = "third_rths0324_humidity_calibration",
      emit = emit.thirdRths0324HumidityCal(),
      data_type = data_types.Int16,
      scale = 100,
      mfg_code = 0x1407,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 100,
    }),
    zcl.cluster_attribute(0xFF01, 0x0033, {
      name = "third_rths0324_fahrenheit_calibration",
      emit = emit.thirdRths0324FahrenheitCal(),
      data_type = data_types.Int16,
      scale = 100,
      mfg_code = 0x1407,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 100,
    }),
  },
}
local heiman_ht_em_sensor = {
  profile = "sensors-temp-humidity-battery",
  zcl_clusters = {
    zcl.temperature({ endpoint = 1 }),
    zcl.humidity({ endpoint = 2 }),
    zcl.battery({ endpoint = 2 }),
  },
  configure = bind_clusters_by_endpoint({
    { endpoint = 1, clusters = { 0x0402 } },
    { endpoint = 2, clusters = { 0x0405, 0x0001 } },
  }),
}
local heiman_ht_n_sensor = {
  profile = "sensors-temp-humidity-battery",
  zcl_clusters = {
    zcl.temperature({ endpoint = 1 }),
    zcl.humidity({ endpoint = 2 }),
    zcl.battery({ endpoint = 1 }),
  },
  configure = bind_clusters_by_endpoint({
    { endpoint = 1, clusters = { 0x0402, 0x0001 } },
    { endpoint = 2, clusters = { 0x0405 } },
  }),
}
local sunricher_zg9032b_sensor = {
  profile = "sensors-temp-humidity-battery-zg9032b",
  zcl_clusters = {
    zcl.temperature({ endpoint = 1 }),
    zcl.humidity({ endpoint = 2 }),
    zcl.battery({ endpoint = 1 }),
    zcl.cluster_attribute(0x0402, 0x1000, {
      name = "zg9032b_temperature_compensation",
      endpoint = 1,
      emit = emit.zg9032bTemperatureCompensation(),
      data_type = data_types.Int8,
      write_type = data_types.Int8,
      mfg_code = 0x1224,
      numeric_range = { minimum = -5, maximum = 5, step = 1, unit = "C" },
      read_on_configure = true,
    }),
    zcl.cluster_attribute(0x0402, 0x1001, {
      name = "zg9032b_temperature_display_unit",
      endpoint = 1,
      emit = emit.zg9032bTemperatureDisplayUnit(),
      data_type = data_types.Enum8,
      write_type = data_types.Enum8,
      mfg_code = 0x1224,
      from_device = function(value)
        return ({ [0] = "celsius", [1] = "fahrenheit" })[value]
      end,
      to_device = function(value)
        return ({ celsius = 0, fahrenheit = 1 })[value]
      end,
      read_on_configure = true,
    }),
    zcl.cluster_attribute(0x0405, 0x1000, {
      name = "zg9032b_humidity_compensation",
      endpoint = 2,
      emit = emit.zg9032bHumidityCompensation(),
      data_type = data_types.Int8,
      write_type = data_types.Int8,
      mfg_code = 0x1224,
      numeric_range = { minimum = -5, maximum = 5, step = 1, unit = "%" },
      read_on_configure = true,
    }),
  },
  configure = bind_clusters_by_endpoint({
    { endpoint = 1, clusters = { 0x0402, 0x0001 } },
    { endpoint = 2, clusters = { 0x0405 } },
  }),
}
local schneider_smoke_sensor = {
  profile = "safety-smoke-temp-tamper-battery-low-battery-voltage-schneider-pending",magic_packet=false,
  zcl_clusters = {
    zcl.smoke({minimum_interval=0,maximum_interval=65000,reportable_change=0,read_on_configure=true}),
    zcl.temperature({minimum_interval=10,maximum_interval=3600,reportable_change=100}),
    zcl.tamper({minimum_interval=0,maximum_interval=65000,reportable_change=0,read_on_configure=false}),
    zcl.battery_low({minimum_interval=0,maximum_interval=65000,reportable_change=0,read_on_configure=false,
      emit=function(_,value)
        return value and capabilities.batteryLevel.battery.critical() or capabilities.batteryLevel.battery.normal()
      end}),
    zcl.battery({minimum_interval=3600,maximum_interval=65000,reportable_change=10,
      from_device=function(value,_,context) if context.raw_value~=255 then return value end end}),
    zcl.battery_voltage({minimum_interval=3600,maximum_interval=65000,reportable_change=10,
      from_device=function(value,_,context) if context.raw_value~=255 then return value end end}),
  },
}

local heiman_air_quality = {
  profile = "sensors-heiman-hs2aq-air-quality",
  zcl_clusters = {
    zcl.temperature(),
    zcl.humidity(),
    zcl.battery(),
    zcl.cluster_attribute(0x042A, 0x0000, {
      name = "pm25",
      emit = emit.pm25(),
      data_type = data_types.Uint16,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
    zcl.cluster_attribute(0x042B, 0x0000, {
      name = "formaldehyde",
      emit = emit.formaldehyde(),
      data_type = data_types.Uint16,
      scale = 1000,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
    zcl.cluster_attribute(0xFC81, 0xF002, {
      name = "heiman_battery_state",
      emit = emit.heimanHs2aqBatteryState(),
      data_type = data_types.Uint8,
      mfg_code = 0x120B,
      from_device = function(value)
        return ({ [0] = "not_charging", [1] = "charging", [2] = "charged" })[value]
      end,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
    zcl.cluster_attribute(0xFC81, 0xF003, {
      name = "heiman_pm10",
      emit = emit.heimanHs2aqPm10(),
      data_type = data_types.Uint16,
      mfg_code = 0x120B,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
    zcl.cluster_attribute(0xFC81, 0xF004, {
      name = "voc",
      emit = emit.voc(),
      data_type = data_types.Uint16,
      mfg_code = 0x120B,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
    zcl.cluster_attribute(0xFC81, 0xF005, {
      name = "heiman_aqi",
      emit = emit.heimanHs2aqAqi(),
      data_type = data_types.Uint16,
      mfg_code = 0x120B,
      minimum_interval = 0,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
  },
  configure = function(driver, device)
    for _, cluster_id in ipairs({ 0x0001, 0x000A, 0x0402, 0x0405, 0x042A, 0x042B, 0xFC81 }) do
      device:send(device_management.build_bind_request(
        device,
        cluster_id,
        driver.environment_info.hub_zigbee_eui,
        1
      ))
    end
    -- HS2AQ does not request time after binding. Send the complete time record.
    local utc = os.time()
    local local_date, utc_date = os.date("*t", utc), os.date("!*t", utc)
    utc_date.isdst = local_date.isdst
    local offset = os.difftime(os.time(local_date), os.time(utc_date))
    local tx
    for _, field in ipairs({ {1, data_types.Bitmap8(3)}, {0, data_types.UtcTime(utc - 946684800)}, {2, data_types.Int32(offset)} }) do
      local part = cluster_base.write_attribute(device, data_types.ClusterId(0x000A), data_types.AttributeId(field[1]), field[2])
      if tx then tx.body.zcl_body.attr_records[#tx.body.zcl_body.attr_records + 1] = part.body.zcl_body.attr_records[1]
      else tx = part end
    end
    device:send(tx:to_endpoint(1))
  end,
}

local terncy_dc01 = {
  profile = "safety-contact-temp-battery",
  zcl_clusters = {
    zcl.cluster_attribute(0x000F, 0x0055, {
      name = "contact",
      emit = emit.contact(),
      data_type = data_types.Boolean,
      read_only = true,
      read_on_configure = true,
      read_on_refresh = true,
      from_device = function(value)
        return value == false or value == 0
      end,
    }),
    zcl.temperature({ scale = 10 }),
    zcl.cluster_attribute(zcl.CLUSTER_POWER_CONFIGURATION, zcl.ATTR_BATTERY_PERCENTAGE_REMAINING, {
      name = "battery",
      emit = emit.battery(),
      data_type = data_types.Uint8,
      scale = 1,
      minimum_interval = 300,
      maximum_interval = 21600,
      reportable_change = 1,
    }),
  },
}

local sunricher_terncy_dc01 = {
  profile = "safety-contact-battery",
  zcl_clusters = {
    notification_only_ias(zcl.contact({
      endpoint = 1,
      read_only = true,
      read_on_refresh = false,
      from_device = function(_, _, context)
        -- ZHC wally U02I007C01: EP1 notifications only; alarm1 means open.
        if context.command_id ~= 0x00 then return nil end
        return ((context.raw_value) & (0x0001)) ~= 0
      end,
    })),
    zcl.cluster_attribute(zcl.CLUSTER_POWER_CONFIGURATION, zcl.ATTR_BATTERY_PERCENTAGE_REMAINING, {
      name = "battery",
      emit = emit.battery(),
      data_type = data_types.Uint8,
      scale = 2,
      from_device = function(value, _, context)
        if context.raw_value == 255 then return nil end
        return value
      end,
      minimum_interval = 300,
      maximum_interval = 21600,
      reportable_change = 1,
    }),
  },
}

register(motion_tamper_battery_low_battery_sensor, {
  fp("LDS", "ZHA-PirSensor"),
})

register(occupancy_motion_illuminance_sensor, {
  fp("Leedarson", "ZHA-PIRSensor"),
})

register(ewelink_motion_sensor, {
  fp(SHARED_VALUE_0, "CK-TLSR8656-SS5-01(7002)"),
  fp(SHARED_VALUE_0, "MS01"),
  fp(SHARED_VALUE_0, "MSO1"),
  fp(SHARED_VALUE_0, "SNZB-03"),
  -- User-directed SONOFF manufacturer exacts for the same ZHC definition.
  -- The observed eWeLink identities remain registered alongside them.
  fp("SONOFF", "CK-TLSR8656-SS5-01(7002)"),
  fp("SONOFF", "MS01"),
  fp("SONOFF", "MSO1"),
  fp("SONOFF", "SNZB-03"),
})

register(candeo_motion_illuminance_sensor, {
  fp("Candeo", "C-ZB-SEMO"),
})

register(contact_sensor, {
  fp("Candeo", "C-ZB-SEDC"),
})

register(contact_sensor, {
  fp("Sunricher", "HK-SENSOR-CT-A"),
})

register(contact_battery_low_sensor, {
  fp("Sunricher", "HK-SENSOR-CT-MINI"),
})

register(shyugj_contact_sensor, {
  fp("Shyugj", "DoorSensor-ZB3.0"),
})

register(ewelink_contact_sensor, {
  fp(SHARED_VALUE_0, "CK-TLSR8656-SS5-01(7003)"),
  fp(SHARED_VALUE_0, "SNZB-04"),
})

register(water_sensor, {
  fp("Candeo", "C-ZB-SEWA"),
})

register(third_reality_water_sensor, {
  fp(THIRD_REALITY, "3RWS18BZ"),
  fp("THIRDREALITY", "3RWS18BZ"),
})

register(water_sensor, {
  fp(THIRD_REALITY, "3RWS0218Z"),
})

register(water_battery_low_battery_sensor, {
  fp(SHARED_VALUE_0, "CK-TLSR8656-SS5-01(7019)"),
  fp(SHARED_VALUE_0, "SNZB-05"),
})

register(temp_humidity_sensor, {
  fp("Candeo", "C-ZB-SETE"),
})

register(frient_temp_humidity_sensor, {
  fp("Frient", "HMSZB-120"),
})

register(third_reality_3rths_sensor, {
  fp(THIRD_REALITY, "3RTHS24BZ"),
  fp(THIRD_REALITY, "3RTHS0224Z"),
})

register(third_reality_3rths0324_sensor, {
  fp(THIRD_REALITY, "3RTHS0324Z"),
})

register(heiman_ht_em_sensor, {
  fp(SHARED_VALUE_1, "HT-EM"),
  fp(SHARED_VALUE_1, "TH-EM"),
  fp(SHARED_VALUE_1, "TH-T_V14"),
})

register(heiman_ht_n_sensor, {
  fp(SHARED_VALUE_1, "HT-N"),
  fp(SHARED_VALUE_1, "HT-EF-3.0"),
  fp(SHARED_VALUE_1, "HS3HT-EFA-3.0"),
})

register(sunricher_zg9032b_sensor, {
  fp("Sunricher", "ZG9032B"),
})

register(temp_humidity_voltage_sensor, {
  fp(SHARED_VALUE_0, "CK-TLSR8656-SS5-01(7014)"),
  fp("Zbeacon", "TH01"),
})

register(heiman_air_quality, {
  fp(SHARED_VALUE_1, "HS2AQ-EM"),
  fp(SHARED_VALUE_1, "HS2AQ-EM-3.0"),
})

register(terncy_dc01, {
  fp("TERNCY", "TERNCY-DC01"),
})

register(sunricher_terncy_dc01, {
  fp("Sunricher", "TERNCY-DC01"),
})

register(schneider_smoke_sensor, {
  fp(SHARED_VALUE_2, "755WSA"),
  fp(SHARED_VALUE_2, "W599501"),
  fp(SHARED_VALUE_2, "W599001"),
})

register(third_reality_3rms_motion_sensor, {
  fp(THIRD_REALITY, "3RMS16BZ"),
})

register(third_reality_3rsmr_motion_sensor, {
  fp(THIRD_REALITY, "3RSMR01067Z"),
})

register(third_reality_3rps_presence_sensor, {
  fp(THIRD_REALITY, "3RPS01083Z"),
})

register(third_reality_door_sensor, {
  fp(THIRD_REALITY, "3RDS17BZ"),
})

register(third_reality_tilt_sensor, {
  fp(THIRD_REALITY, "3RDTS01056Z"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-txk"},
  {2, "rpt-zcl"},
  {3, "rpt-cep"},
  {4, "rpt-cgl"},
  {5, "rpt-cvm"},
  {6, "rpt-cvm"},
  {7, "rpt-hqa"},
  {8, "rpt-rab"},
  {9, "rpt-tku"},
  {10, "rpt-cxv"},
  {11, "rpt-zjd"},
  {12, "rpt-cxv"},
  {13, "rpt-tml"},
  {14, "rpt-tgdf"},
  {15, "rpt-sgy"},
  {16, "rpt-tgdf"},
  {17, "rpt-zkk"},
  {18, "rpt-tgdf"},
  {19, "rpt-tgdf"},
  {20, "rpt-zzw"},
  {21, "rpt-sgy"},
  {22, "rpt-hlk"},
  {23, "rpt-trc"},
  {24, "rpt-tcg"},
  {25, "rpt-zxh"},
  {26, "rpt-tctq"},
  {27, "rpt-tctq"},
  {28, "rpt-zjr"},
  {29, "rpt-tku"},
  {30, "rpt-hqa"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.sensors.retail_sensors",
  registrations = device_definitions,
}
