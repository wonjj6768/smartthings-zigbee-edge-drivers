local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local zcl_device_helpers = require "contracts.helpers.zcl"
local device_management = require "st.zigbee.device_management"
local capabilities = require "st.capabilities"
local data_types = require "st.zigbee.data_types"

local device_definitions, register = device_helpers.definition_registry()

local function create_model_fingerprints(manufacturer, models)
  local fingerprints = {}
  for _, model in ipairs(models) do
    fingerprints[#fingerprints + 1] = device_helpers.create_fingerprint(manufacturer, model)
  end
  return fingerprints
end

local dimmer_light = {
  profile = "lights-dimmer",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
  },
}
local metered_dimmer_light = {
  profile = "lights-dimmer-power-voltage-current",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
    zcl.power(),
    zcl.voltage(),
    zcl.current(),
    zcl.energy(),
  },
  configure = function(driver, device)
    for _, cluster_id in ipairs({
      zcl.CLUSTER_ON_OFF,
      zcl.CLUSTER_LEVEL_CONTROL,
      zcl.CLUSTER_ELECTRICAL_MEASUREMENT,
      zcl.CLUSTER_SIMPLE_METERING,
    }) do
      device:send(device_management.build_bind_request(
        device,
        cluster_id,
        driver.environment_info.hub_zigbee_eui,
        1
      ))
    end
  end,
}

local function clamp_round(value, minimum, maximum)
  value = tonumber(value)
  if value == nil then return nil end
  return math.max(minimum, math.min(maximum, math.floor(value + 0.5)))
end

local function level_config_seconds_from_device(value)
  value = tonumber(value)
  if value == nil then return nil end
  return value / 10
end

local function level_config_seconds_to_device(value)
  if value == "disabled" then return 65535 end
  value = tonumber(value)
  if value == nil then return nil end
  if value >= 6553.5 then return 65535 end
  return math.max(0, math.min(65534, math.floor((value * 10) + 0.5)))
end

-- Z2M v26.99.0 C-ZB-RD1P-DPM: endpoint 1 is the local dimmer and
-- metering server; endpoint 2 emits the nine RD1P rotary/button actions.
-- Level-config reports keep numeric wire sentinels so the exact raw values
-- survive in SmartThings state. Commands expose Z2M's numeric ranges and use
-- dedicated preset buttons for previous/minimum/disabled.
local candeo_rd1p_dpm = {
  profile = "lights-candeo-rd1p-dpm",
  capability_commands = {
    {
      capability_id = "concertmirror08464.candeoRd1pDpmOnLevel",
      command_name = "usePreviousOnLevel",
      mapping_name = "candeo_rd1p_dpm_on_level",
      value = "previous",
    },
    {
      capability_id = "concertmirror08464.candeoRd1pDpmStartupLevel",
      command_name = "useMinimumStartupLevel",
      mapping_name = "candeo_rd1p_dpm_startup_level",
      value = "minimum",
    },
    {
      capability_id = "concertmirror08464.candeoRd1pDpmStartupLevel",
      command_name = "usePreviousStartupLevel",
      mapping_name = "candeo_rd1p_dpm_startup_level",
      value = "previous",
    },
    {
      capability_id = "concertmirror08464.candeoRd1pDpmOnTransitionTime",
      command_name = "disableOnTransitionTime",
      mapping_name = "candeo_rd1p_dpm_on_transition_time",
      value = "disabled",
    },
    {
      capability_id = "concertmirror08464.candeoRd1pDpmOffTransitionTime",
      command_name = "disableOffTransitionTime",
      mapping_name = "candeo_rd1p_dpm_off_transition_time",
      value = "disabled",
    },
  },
  advanced_remote = true,
  unprefixed_remote_actions = true,
  remote_action_emit_name = "candeoRd1pDpmAction",
  standard_command_action_resolver = zcl_device_helpers.resolve_rd1p_rotary_action,
  zcl_clusters = {
    zcl.switch({
      endpoint = 1,
      minimum_interval = 0,
      maximum_interval = 65000,
    }),
    zcl.level({
      endpoint = 1,
      minimum_interval = 1,
      maximum_interval = 3600,
      reportable_change = 1,
    }),
    zcl.power({
      endpoint = 1,
      minimum_interval = 5,
      maximum_interval = 300,
      reportable_change = 10,
    }),
    zcl.voltage({
      endpoint = 1,
      minimum_interval = 5,
      maximum_interval = 600,
      reportable_change = 500,
    }),
    zcl.current({
      endpoint = 1,
      minimum_interval = 5,
      maximum_interval = 900,
      reportable_change = 10,
    }),
    zcl.energy({
      endpoint = 1,
      minimum_interval = 5,
      maximum_interval = 1800,
      reportable_change = 50,
    }),
    zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4003, {
      name = "candeo_rd1p_dpm_power_on_behavior",
      emit = emit.candeoRd1pDpmPowerBehavior(),
      endpoint = 1,
      from_device = function(value)
        return ({ [0] = "off", [1] = "on", [2] = "toggle", [255] = "previous" })[value]
      end,
      to_device = function(value)
        return ({ off = 0, on = 1, toggle = 2, previous = 255 })[value]
      end,
      data_type = data_types.Enum8,
      write_type = data_types.Enum8,
      read_on_configure = true,
    }),
    zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0x0011, {
      name = "candeo_rd1p_dpm_on_level",
      emit = emit.candeoRd1pDpmOnLevel(),
      endpoint = 1,
      from_device = function(value) return clamp_round(value, 0, 255) end,
      to_device = function(value)
        if value == "previous" then return 255 end
        return clamp_round(value, 1, 255)
      end,
      numeric_range = { minimum = 0, maximum = 255, step = 1 },
      data_type = data_types.Uint8,
      write_type = data_types.Uint8,
      read_on_configure = true,
    }),
    zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0x4000, {
      name = "candeo_rd1p_dpm_startup_level",
      emit = emit.candeoRd1pDpmStartupLevel(),
      endpoint = 1,
      from_device = function(value) return clamp_round(value, 0, 255) end,
      to_device = function(value)
        if value == "minimum" then return 0 end
        if value == "previous" then return 255 end
        return clamp_round(value, 0, 255)
      end,
      numeric_range = { minimum = 0, maximum = 255, step = 1 },
      data_type = data_types.Uint8,
      write_type = data_types.Uint8,
      read_on_configure = true,
    }),
    zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0x0012, {
      name = "candeo_rd1p_dpm_on_transition_time",
      emit = emit.candeoRd1pDpmOnTransitionTime(),
      endpoint = 1,
      from_device = level_config_seconds_from_device,
      to_device = level_config_seconds_to_device,
      numeric_range = { minimum = 0, maximum = 6553.5, step = 0.1, unit = "s" },
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      read_on_configure = true,
    }),
    zcl.cluster_attribute(zcl.CLUSTER_LEVEL_CONTROL, 0x0013, {
      name = "candeo_rd1p_dpm_off_transition_time",
      emit = emit.candeoRd1pDpmOffTransitionTime(),
      endpoint = 1,
      from_device = level_config_seconds_from_device,
      to_device = level_config_seconds_to_device,
      numeric_range = { minimum = 0, maximum = 6553.5, step = 0.1, unit = "s" },
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      read_on_configure = true,
    }),
  },
  configure = function(driver, device)
    for _, binding in ipairs({
      { endpoint = 1, cluster_id = zcl.CLUSTER_ON_OFF },
      { endpoint = 1, cluster_id = zcl.CLUSTER_LEVEL_CONTROL },
      { endpoint = 1, cluster_id = zcl.CLUSTER_ELECTRICAL_MEASUREMENT },
      { endpoint = 1, cluster_id = zcl.CLUSTER_SIMPLE_METERING },
      { endpoint = 2, cluster_id = zcl.CLUSTER_ON_OFF },
      { endpoint = 2, cluster_id = zcl.CLUSTER_LEVEL_CONTROL },
    }) do
      device:send(device_management.build_bind_request(
        device,
        binding.cluster_id,
        driver.environment_info.hub_zigbee_eui,
        binding.endpoint
      ))
    end
  end,
}
local dual_dimmer = {
  profile = "lights-dimmer-2-zcl-basic",
  zcl_clusters = {},
}
for _, cluster in ipairs(zcl.multi_switch(2, { component_prefix = "switch" })) do
  dual_dimmer.zcl_clusters[#dual_dimmer.zcl_clusters + 1] = cluster
end
for _, cluster in ipairs(zcl.multi_level(2, { component_prefix = "switch" })) do
  dual_dimmer.zcl_clusters[#dual_dimmer.zcl_clusters + 1] = cluster
end
local cct_light = {
  profile = "lights-color-temperature",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
    zcl.color_temperature(),
  },
}
local color_light = {
  profile = "lights-color",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
    zcl.color_hue(),
    zcl.color_saturation(),
    zcl.color(),
  },
}
local color_cct_light = {
  profile = "lights-color-temperature-color",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
    zcl.color_temperature(),
    zcl.color_hue(),
    zcl.color_saturation(),
    zcl.color(),
  },
}

local ledvance_a60 = {
  profile = "lights-ledvance-a60-rgbw-t",
  auto_on_before_light_command = false,
  color_temperature_range = { minimum = 2703, maximum = 6536 },
  zcl_clusters = {
    zcl.switch({ endpoint = 1, configure_reporting = false }),
    zcl.level({ endpoint = 1, configure_reporting = false }),
    zcl.color_temperature({
      endpoint = 1, configure_reporting = false,
      to_device = function(value) return math.max(153, math.min(370, math.floor(1000000 / value + 0.5))) end,
    }),
    zcl.color_hue({ endpoint = 1, configure_reporting = false }),
    zcl.color_saturation({ endpoint = 1, configure_reporting = false }),
    zcl.color({ endpoint = 1 }),
    zcl.cluster_attribute(0x0006, 0x4003, {
      name = "ledvance_a60_power_behavior", endpoint = 1,
      emit = emit.ledvanceA60PowerBehavior(),
      from_device = function(value)
        value = type(value) == "table" and value.value or value
        return ({ [0] = "off", [1] = "on", [2] = "toggle", [255] = "previous" })[value]
      end,
      to_device = function(value) return ({ off = 0, on = 1, toggle = 2, previous = 255 })[value] end,
      data_type = data_types.Enum8, write_type = data_types.Enum8,
    }),
    zcl.cluster_attribute(0x0003, 0xFFFF, {
      name = "ledvance_a60_effect", endpoint = 1, write_only = true,
      emit = emit.ledvanceA60Effect(), sender = zcl.send_light_effect,
    }),
  },
  configure = function(_, device)
    for _, attribute in ipairs({ 0x400A, 0x400B, 0x400C }) do
      zcl.read_mapping(device, zcl.cluster_attribute(0x0300, attribute, { endpoint = 1 }))
    end
  end,
  runtime_start = function(device)
    device:emit_component_event({ id = "main" }, capabilities.colorTemperature.colorTemperatureRange({
      value = { minimum = 2703, maximum = 6536 }, unit = "K",
    }))
    return true
  end,
}
zcl_device_helpers.append_clusters(ledvance_a60.zcl_clusters, zcl.color_xy({ endpoint = 1 }))































































































register(dimmer_light, {
  device_helpers.create_fingerprint("Candeo", "C203"),
  device_helpers.create_fingerprint("Candeo", "C204"),
  device_helpers.create_fingerprint("Candeo", "C210"),
  device_helpers.create_fingerprint("Candeo", "HK-LN-DIM-A"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("Philips", "929003822801"),
  device_helpers.create_fingerprint("Philips", "929003845801"),
  device_helpers.create_fingerprint("Philips", "929003845901"),
  device_helpers.create_fingerprint("Philips", "9290042959"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("MLI", "ZBT-DimmableLight"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("Paulmann Licht GmbH", "Dimmable"),
  device_helpers.create_fingerprint("Paulmann lamp", "Dimmable Light"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("Sunricher", "HK-SL-DIM-A"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("Namron", "4512751"),
  device_helpers.create_fingerprint("Sunricher", "SR-ZG9040A-S"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("CTM Lyng", "CTM_DimmerPille"),
  device_helpers.create_fingerprint("Paulmann", "984.43"),
  device_helpers.create_fingerprint("Philips", "929003711301"),
  device_helpers.create_fingerprint("Philips", "929003711401"),
})

register(candeo_rd1p_dpm, {
  device_helpers.create_fingerprint("Candeo", "C-ZB-RD1P-DPM"),

})

register(dual_dimmer, {
  device_helpers.create_fingerprint("Sunricher", "DIM"),
})

register(cct_light, {
  device_helpers.create_fingerprint("TERNCY", "DL001"),
  device_helpers.create_fingerprint("TERNCY", "CL001"),
})

register(cct_light, {
  device_helpers.create_fingerprint("Philips", "5633030P9"),
  device_helpers.create_fingerprint("Philips", "929003099302"),
  device_helpers.create_fingerprint("Philips", "929003777201"),
  device_helpers.create_fingerprint("Philips", "929003855201"),
})

register(cct_light, {
  device_helpers.create_fingerprint("Philips", "929003823001"),
  device_helpers.create_fingerprint("Philips", "929003823101"),
  device_helpers.create_fingerprint("Philips", "929003823201"),
  device_helpers.create_fingerprint("Philips", "929003823301"),
  device_helpers.create_fingerprint("Philips", "929003823401"),
  device_helpers.create_fingerprint("Philips", "929003846001"),
  device_helpers.create_fingerprint("Philips", "929003846101"),
  device_helpers.create_fingerprint("Philips", "929003846401"),
  device_helpers.create_fingerprint("Philips", "929003846501"),
})

register(cct_light, {
  device_helpers.create_fingerprint("MLI", "Bulb white"),
})

register(cct_light, {
  device_helpers.create_fingerprint("DOMRAEM", "WW/CW"),
  device_helpers.create_fingerprint("LDS", "ZBT-CCTLight-GU100904"),
  device_helpers.create_fingerprint("_TZ3210_6pwpez2j", "TS0502C"),
})

register(cct_light, {
  device_helpers.create_fingerprint("Paulmann Licht GmbH", "CCT"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("Third Reality", "3RCB02070Z"),
})

register(cct_light, {
  device_helpers.create_fingerprint("Third Reality, Inc", "3RSL011Z"),
  device_helpers.create_fingerprint("Third Reality, Inc", "3RSL012Z"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("Philips", "8720169264212"),
  device_helpers.create_fingerprint("Philips", "8720169264274"),
  device_helpers.create_fingerprint("Philips", "9290012574"),
  device_helpers.create_fingerprint("Philips", "929003115901"),
  device_helpers.create_fingerprint("Philips", "929003116201"),
  device_helpers.create_fingerprint("Philips", "929003853701"),
  device_helpers.create_fingerprint("Philips", "9290038535A"),
  device_helpers.create_fingerprint("Philips", "929003853601"),
  device_helpers.create_fingerprint("Philips", "9290038538A"),
  device_helpers.create_fingerprint("Philips", "929004291001"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("Philips", "929003823501"),
  device_helpers.create_fingerprint("Philips", "929003823601"),
  device_helpers.create_fingerprint("Philips", "929003823701"),
  device_helpers.create_fingerprint("Philips", "929003823801"),
  device_helpers.create_fingerprint("Philips", "929003823901"),
  device_helpers.create_fingerprint("Philips", "929003824001"),
  device_helpers.create_fingerprint("Philips", "929003846201"),
  device_helpers.create_fingerprint("Philips", "929003846301"),
  device_helpers.create_fingerprint("Philips", "929003846601"),
  device_helpers.create_fingerprint("Philips", "929003846701"),
  device_helpers.create_fingerprint("Philips", "929004320201"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("Philips", "929004608003"),
  device_helpers.create_fingerprint("Philips", "929004608004"),
  device_helpers.create_fingerprint("Philips", "929004608101"),
  device_helpers.create_fingerprint("Philips", "929004608103"),
  device_helpers.create_fingerprint("Philips", "929004608201"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("MLI", "Bulb white+color"),
  device_helpers.create_fingerprint("MLI", "Candle white+color"),
  device_helpers.create_fingerprint("MLI", "Ceiling light"),
  device_helpers.create_fingerprint("MLI", "Desk lamp"),
  device_helpers.create_fingerprint("MLI", "GU10 white+color"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("MLI", "Garden light"),
  device_helpers.create_fingerprint("MLI", "LED Strip"),
})

register(cct_light, {
  device_helpers.create_fingerprint("HEIMAN", "TemperLight"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("HEIMAN", "ColorLight"),
})

register(metered_dimmer_light, create_model_fingerprints("Sunricher", {
  "HK-SL-DIM-UK",
  "ZG2837RAC-K4",
  "HK-SL-DIM-AU-K-A",
  "HK-SL-DIM-US-A",
  "Micro Smart Dimmer",
  "SM311",
  "HK-SL-RDIM-A",
  "HK-SL-DIM-EU-A",
  "HK-SL-DIM-AU-R-A",
}))

register(metered_dimmer_light, {
  device_helpers.create_fingerprint("Candeo", "C-ZB-DM204V2"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-DM204v2"),
})

register(dimmer_light, create_model_fingerprints("Sunricher", {
  "HK-SL-DIM-CLN",
  "ZG9101SAC-HP",
  "HK-ZD-DIM-A",
  "HK-DIM",
}))

register(cct_light, create_model_fingerprints("Sunricher", {
  "HK-ZD-CCT-A",
  "CCT Lighting",
  "3986",
}))

register(dimmer_light, create_model_fingerprints("LEDVANCE", {
  "LEDVANCE DIM",
  "A60 DIM T",
  "B40 DIM T",
  "PAR16 DIM T",
  "P40 DIM T",
  "DR_ZBD_NFC_P_45W_220-240V_1A2",
  "A60 FIL DIM T",
  "EDISON60 FIL DIM T",
  "GLOBE60 FIL DIM T",
  "Connected Tube Value II",
}))

register(cct_light, create_model_fingerprints("LEDVANCE", {
  "A60S TW",
  "Panel TW Z3",
  "PL HCL300x1200 01",
  "PL_HCL600_01",
  "PL_HCL625_01",
  "PAR16S TW",
  "B40 TW Z3",
  "P40S TW",
  "B40S TW",
  "P40 TW Value",
  "Undercabinet TW Z3",
  "Tibea TW Z3",
  "CLA60 TW Value",
  "A60 TW T",
  "P40 TW T",
  "PAR16 TW T",
  "B40 TW T",
}))

register(color_cct_light, create_model_fingerprints("LEDVANCE", {
  "Panel Light 2x2 TW",
  "Panel TW 620 UGR19",
  "A60 RGBW Value II",
  "PAR16 RGBW Value",
  "PAR16S RGBW",
  "PAR16 RGBW T",
  "FLEX RGBW Z3",
  "Outdoor FLEX RGBW Z3",
  "Gardenpole Mini RGBW Z3",
  "CLA60 RGBW JP",
  "A60S RGBW",
  "GARDENPOLE RGBW T",
  "A60 RGBW B22D T",
  "FLEX RGBW T",
  "OUTDOOR FLEX RGBW T",
}))

register(ledvance_a60, create_model_fingerprints("LEDVANCE", { "A60 RGBW T" }))

register(color_light, create_model_fingerprints("OSRAM", {
  "Gardenspot RGB",
}))

register(dimmer_light, create_model_fingerprints("OSRAM", {
  "PAR16 DIM Z3",
  "A60 DIM Z3",
  "Classic A60 W clear - LIGHTIFY",
  "LIGHTIFY PAR38 ON/OFF/DIM",
  "Gardenspot W",
  "B40 DIM Z3",
  "SubstiTube",
  "Connected Tube Z3",
}))

local function osram_dali_endpoint(device)
  if device:get_model() == "Zigbee 3.0 DALI CONV LI" then return 10 end
end

register({
  profile = cct_light.profile,
  component_to_endpoint = osram_dali_endpoint,
  zcl_clusters = {
    zcl.switch({ endpoint = osram_dali_endpoint }),
    zcl.level({ endpoint = osram_dali_endpoint }),
    zcl.color_temperature({ endpoint = osram_dali_endpoint }),
  },
}, create_model_fingerprints("OSRAM", {
  "A60 TW Z3",
  "CLA60 TW OSRAM",
  "LIGHTIFY A19 Tunable White",
  "Classic A60 TW",
  "PAR16 50 TW",
  "PAR16 TW Z3",
  "Classic B40 TW - LIGHTIFY",
  "Ceiling TW OSRAM",
  "Surface Light TW",
  "ZLO-CeilingTW-OS",
  "Control box TW",
  "MR16 TW OSRAM",
  "Panel TW 595 UGR22",
  "Zigbee 3.0 DALI CONV LI",
  "LIGHTIFY Under Cabinet TW",
}))

register(color_cct_light, create_model_fingerprints("OSRAM", {
  "Outdoor Lantern W RGBW OSRAM",
  "Outdoor Lantern B50 RGBW OSRAM",
  "LIGHTIFY RT RGBW",
  "Classic A60 RGBW",
  "CLA60 RGBW OSRAM",
  "CLA60 RGBW Z3",
  "CLA60 RGBW II Z3",
  "Flex RGBW",
  "LIGHTIFY Indoor Flex RGBW",
  "LIGHTIFY Flex RGBW",
  "LIGHTIFY Outdoor Flex RGBW",
  "LIGHTIFY FLEX OUTDOOR RGBW",
  "Flex Outdoor RGBW",
  "Gardenpole RGBW-Lightify",
  "Gardenpole RGBW Z3",
  "Gardenpole Mini RGBW OSRAM",
  "PAR 16 50 RGBW - LIGHTIFY",
  "PAR16 RGBW Z3",
}))

register(color_cct_light, {
  device_helpers.create_fingerprint("DOMRAEM", "RGBWC"),
  device_helpers.create_fingerprint("Letsleds China", "RGBW Down Light"),
  device_helpers.create_fingerprint("Light", "01F"),
  device_helpers.create_fingerprint("Seastar Intelligence", "07073L"),
  device_helpers.create_fingerprint("eWeLight", "ZB-CL02"),
  device_helpers.create_fingerprint("eWeLink", "Z102LG03-1"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("Paulmann Licht", "RGBW Controller"),
})







register(color_cct_light, {
  device_helpers.create_fingerprint("Iluminize", "RGBW-CCT"),
  device_helpers.create_fingerprint("Iluminize", "RGBWW Lighting"),
})

register(cct_light, {
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-002P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-004P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-C-004P"),
})

register(cct_light, {
  device_helpers.create_fingerprint("Innr", "AE 270 T"),
  device_helpers.create_fingerprint("Innr", "AE 270 T-2"),
  device_helpers.create_fingerprint("Innr", "RB 178 T"),
  device_helpers.create_fingerprint("Innr", "RB 272 T"),
  device_helpers.create_fingerprint("Innr", "RB 278 T"),
  device_helpers.create_fingerprint("Innr", "RB 279 T"),
  device_helpers.create_fingerprint("Innr", "RCL 231 T"),
  device_helpers.create_fingerprint("Innr", "RF 271 T"),
  device_helpers.create_fingerprint("Innr", "RF 273 T"),
  device_helpers.create_fingerprint("Innr", "RF 274 T"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-001P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-001Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-001ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-003P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-007P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-007Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-007ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-008P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-008Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-B-008ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-001P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-002P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-003P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-003Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-003ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-004P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-004Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-004ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-005P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-005Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-005ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-006P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-007P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-008P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-009P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-010P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-013P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-D-015P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-001P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-004P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-004TZ"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-004TZP"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-004TZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-005P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-005TZ"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-005TZP"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-005TZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-006P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-006TZ"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-006TZP"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-006TZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-FL-007P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-G-003P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-G-004P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-G-005P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-004P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-004Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-004ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-005P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-005Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-007P"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-007Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-007Z(lk)"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-007ZS"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-008Z"),
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-014P"),
})

register(color_cct_light, {
  device_helpers.create_fingerprint("Innr", "AE 280 C"),
  device_helpers.create_fingerprint("Innr", "AE 282 C"),
  device_helpers.create_fingerprint("Innr", "AE 287 C"),
  device_helpers.create_fingerprint("Innr", "BB 282 C"),
  device_helpers.create_fingerprint("Innr", "BB 287 C"),
  device_helpers.create_fingerprint("Innr", "BB 287 C-2"),
  device_helpers.create_fingerprint("Innr", "BY 178 T"),
  device_helpers.create_fingerprint("Innr", "BY 185 C"),
  device_helpers.create_fingerprint("Innr", "BY 285 C"),
  device_helpers.create_fingerprint("Innr", "BY 286 C"),
  device_helpers.create_fingerprint("Innr", "FL 122 C"),
  device_helpers.create_fingerprint("Innr", "FL 230 C"),
  device_helpers.create_fingerprint("Innr", "FL 250 C"),
  device_helpers.create_fingerprint("Innr", "OFL 120 C"),
  device_helpers.create_fingerprint("Innr", "OFL 122 C"),
  device_helpers.create_fingerprint("Innr", "OFL 140 C"),
  device_helpers.create_fingerprint("Innr", "OFL 142 C"),
  device_helpers.create_fingerprint("Innr", "OGL 130 C"),
  device_helpers.create_fingerprint("Innr", "OPL 130 C"),
  device_helpers.create_fingerprint("Innr", "RB 185 C"),
  device_helpers.create_fingerprint("Innr", "RB 246 T"),
  device_helpers.create_fingerprint("Innr", "RB 250 C"),
  device_helpers.create_fingerprint("Innr", "RB 251 C"),
  device_helpers.create_fingerprint("Innr", "RB 252 C"),
  device_helpers.create_fingerprint("Innr", "RB 255 C"),
  device_helpers.create_fingerprint("Innr", "RB 256 C"),
  device_helpers.create_fingerprint("Innr", "RB 282 C"),
  device_helpers.create_fingerprint("Innr", "RB 285 C"),
  device_helpers.create_fingerprint("Innr", "RB 286 C"),
  device_helpers.create_fingerprint("Innr", "RB 287 C"),
  device_helpers.create_fingerprint("Innr", "RCL 232 C"),
})

register({
  profile = color_light.profile,
  zcl_clusters = color_light.zcl_clusters,
  component_to_endpoint = function(device)
    return device.zigbee_endpoints[12] ~= nil and 12 or 11
  end,
}, {
  device_helpers.create_fingerprint("GLEDOPTO", "GL-S-003Z"),
})

register(dimmer_light, {
  device_helpers.create_fingerprint("Innr", "AE 260"),
  device_helpers.create_fingerprint("Innr", "AE 262"),
  device_helpers.create_fingerprint("Innr", "AE 264"),
  device_helpers.create_fingerprint("Innr", "BB 262"),
  device_helpers.create_fingerprint("Innr", "BE 220"),
  device_helpers.create_fingerprint("Innr", "BF 263"),
  device_helpers.create_fingerprint("Innr", "BF 265"),
  device_helpers.create_fingerprint("Innr", "BY 165"),
  device_helpers.create_fingerprint("Innr", "BY 265"),
  device_helpers.create_fingerprint("Innr", "BY 266"),
  device_helpers.create_fingerprint("Innr", "OLS 210"),
  device_helpers.create_fingerprint("Innr", "PL 110"),
  device_helpers.create_fingerprint("Innr", "PL 115"),
  device_helpers.create_fingerprint("Innr", "RB 162"),
  device_helpers.create_fingerprint("Innr", "RB 165"),
  device_helpers.create_fingerprint("Innr", "RB 172 W"),
  device_helpers.create_fingerprint("Innr", "RB 175 W"),
  device_helpers.create_fingerprint("Innr", "RB 262"),
  device_helpers.create_fingerprint("Innr", "RB 265"),
  device_helpers.create_fingerprint("Innr", "RB 266"),
  device_helpers.create_fingerprint("Innr", "RB 267"),
  device_helpers.create_fingerprint("Innr", "RCL 110"),
  device_helpers.create_fingerprint("Innr", "RF 261"),
  device_helpers.create_fingerprint("Innr", "RF 262"),
  device_helpers.create_fingerprint("Innr", "RF 263"),
  device_helpers.create_fingerprint("Innr", "RF 264"),
  device_helpers.create_fingerprint("Innr", "RF 265"),
  device_helpers.create_fingerprint("Innr", "RSL 110"),
  device_helpers.create_fingerprint("Innr", "RSL 115"),
  device_helpers.create_fingerprint("Innr", "ST 110"),
  device_helpers.create_fingerprint("Innr", "UC 110"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-tmf"},
  {2, "rpt-tmf"},
  {3, "rpt-tmf"},
  {4, "rpt-tmf"},
  {5, "rpt-tmf"},
  {6, "rpt-tmf"},
  {7, "rpt-tmf"},
  {8, "rpt-cxt"},
  {9, "rpt-tww", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000800001 = "Level", zr000800002 = "LevelTwo"}},
  {10, "rpt-txx"},
  {11, "rpt-txx"},
  {12, "rpt-txx"},
  {13, "rpt-txx"},
  {14, "rpt-txx"},
  {15, "rpt-txx"},
  {16, "rpt-tkj"},
  {17, "rpt-txx"},
  {18, "rpt-tkj"},
  {19, "rpt-tkj"},
  {20, "rpt-tkj"},
  {21, "rpt-tkj"},
  {22, "rpt-tkj"},
  {23, "rpt-txx"},
  {24, "rpt-tkj"},
  {25, "rpt-hll"},
  {26, "rpt-hll"},
  {27, "rpt-tmf"},
  {28, "rpt-txx"},
  {29, "rpt-tmf"},
  {30, "rpt-txx"},
  {31, "rpt-tkj"},
  {33, "rpt-tot"},
  {34, "rpt-tmf"},
  {35, "rpt-txx"},
  {36, "rpt-tkj"},
  {37, "rpt-tkj"},
  {38, "rpt-tkj"},
  {39, "rpt-tkj"},
  {40, "rpt-txx"},
  {41, "rpt-txx"},
  {42, "rpt-tkj"},
  {43, "rpt-tkj"},
  {44, "rpt-tot"},
  {45, "rpt-tmf"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.lights.retail",
  registrations = device_definitions,
}
