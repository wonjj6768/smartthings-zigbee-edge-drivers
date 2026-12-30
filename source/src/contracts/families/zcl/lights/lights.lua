
local zcl = require "protocol.zcl"
local device_helpers = require "contracts.helpers.family"
local capabilities = require "st.capabilities"
local emit = require "capabilities.events.all"
local data_types = require "st.zigbee.data_types"

local device_definitions, register_device_definition = device_helpers.definition_registry()

local dimmer_light = {
  profile = "lights-dimmer",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
  },
}

local nordtronic_remote = {
  profile = "controllers-nordtronic-98426061", magic_packet = false,
  advanced_remote = true, unprefixed_remote_actions = true,
  remote_action_emit_name = "nordtronic98426061Action",
  zcl_clusters = {
    zcl.cluster_attribute(1, 0x21, {
      name = "battery", endpoint = 1, data_type = data_types.Uint8,
      read_only = true, read_on_configure = true, scale = 2,
      minimum_interval = 3600, maximum_interval = 65000, reportable_change = 10,
      from_device = function(value) if value >= 0 and value <= 100 then return value end end,
      emit = function(_, value) return capabilities.battery.battery(math.floor(value + 0.5)) end,
    }),
  },
  configure = function(driver, device)
    local management = require "st.zigbee.device_management"
    for _, cluster in ipairs({6, 8, 0x0300}) do
      device:send(management.build_bind_request(device, cluster, driver.environment_info.hub_zigbee_eui, 1))
    end
  end,
}

local cct_light = {
  profile = "lights-color-temperature",
  zcl_clusters = {
    zcl.switch(),
    zcl.level(),
    zcl.color_temperature(),
  },
}

local function build_cct_light(mired_minimum, mired_maximum, options)
  options = options or {}
  local light = {
    profile = "lights-color-temperature",
    zcl_clusters = {
      zcl.switch(),
      zcl.level(),
      zcl.color_temperature(),
    },
  }

  if options.tuya_magic == true then
    table.insert(light.zcl_clusters, 1, zcl.tuya_magic_packet())
  end

  light.color_temperature_range = {
    minimum = math.floor((1000000 / mired_maximum) + 0.5),
    maximum = math.floor((1000000 / mired_minimum) + 0.5),
  }
  light.runtime_start = function(device)
    device:emit_component_event(
      { id = "main" },
      capabilities.colorTemperature.colorTemperatureRange({
        value = light.color_temperature_range,
        unit = "K",
      })
    )
    return true
  end

  return light
end

local function build_color_cct_light(mired_minimum, mired_maximum, options)
  local light = build_cct_light(mired_minimum, mired_maximum, options)
  light.profile = "lights-color-temperature-color"
  light.zcl_clusters[#light.zcl_clusters + 1] = zcl.color_hue()
  light.zcl_clusters[#light.zcl_clusters + 1] = zcl.color_saturation()
  light.zcl_clusters[#light.zcl_clusters + 1] = zcl.color()
  return light
end

local domraem_cct_light = build_cct_light(158, 495)
local paulmann_cct_i_light = build_cct_light(153, 370)
local qa_cct_light = build_cct_light(153, 500, { tuya_magic = true })
local tuya_ts0505b_1_light = build_color_cct_light(153, 500)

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

local function ts0505b_setting_sender(device, mapping, value, context)
  local command, payload, cluster = nil, nil, 0x0300
  if mapping.name:match("_do_not_disturb$") then
    command, payload = 0xFA, string.char(value == "enabled" and 1 or 0)
  elseif mapping.name:match("_color_power_on_behavior$") then
    local mode = ({ initial = 0, previous = 1, customized = 2 })[value]
    if mode == nil then return false end
    command, payload = 0xF9, string.char(0, mode) .. string.rep(string.char(0), 10)
  elseif value == "colorloop" or value == "stop_colorloop" then
    command, payload = 0x01, string.char(value == "colorloop" and 1 or 0, value == "colorloop" and 17 or 1, 0, 0)
  else
    local effect = ({ blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255 })[value]
    if effect == nil then return false end
    cluster, command, payload = 0x0003, 0x40, string.char(effect, 0)
  end
  local sent = zcl.send_raw_cluster_command(device, cluster, command, payload, context.endpoint)
  if sent ~= false then
    device:emit_component_event({ id = context.component_id or "main" }, mapping.emit(device, value))
    if value == "stop_colorloop" then
      device.thread:call_with_delay(0.1, function()
        zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x0000, { endpoint = context.endpoint }))
        zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x0008, { endpoint = context.endpoint }))
      end, "ts0505b colorloop stopped")
    end
  end
  return sent
end

local function livarno_led_sender(device, mapping, value, context)
  local endpoint = context.endpoint or 1
  local brightness = device:get_field("livarno_led_brightness") or 100
  local name = mapping.name
  if name == "color_temperature" then
    local mired = math.max(153, math.min(500, math.floor(1000000 / value + 0.5)))
    local encoded =  device:get_manufacturer() == "_TZ3210_iystcadi" and mired
      or math.floor((500 - mired) * 254 / 346 + 0.5)
    zcl.send_raw_cluster_command(device, 0x0300, 0xF0, string.char(0), endpoint)
    zcl.send_raw_cluster_command(device, 0x0300, 0x0A, string.char(encoded % 256, math.floor(encoded / 256), 0, 0, 0, 0), endpoint)
    zcl.send_raw_cluster_command(device, 0x0008, 0x00, string.char(brightness, 0, 0, 0, 0), endpoint)
    device:set_field("livarno_led_rgb_mode", false)
    return true
  end
  if name == "brightness" then
    brightness = math.floor(math.max(0, math.min(100, value)) * 254 / 100 + 0.5)
    if device:get_field("livarno_led_rgb_mode") == false then
      zcl.send_raw_cluster_command(device, 0x0008, 0x00, string.char(brightness, 0, 0, 0, 0), endpoint)
      device:set_field("livarno_led_brightness", brightness)
      return true
    end
  end
  local hue = device:get_latest_state("main", "colorControl", "hue")
  local saturation = device:get_latest_state("main", "colorControl", "saturation")
  if name == "color" then hue, saturation = value.hue, value.saturation
  elseif name == "color_hue" then hue = value
  elseif name == "color_saturation" then saturation = value end
  hue = hue ~= nil and math.floor(math.max(0, math.min(100, hue)) * 254 / 100 + 0.5) or 100
  saturation = saturation ~= nil and math.floor(math.max(0, math.min(100, saturation)) * 254 / 100 + 0.5) or 100
  zcl.send_raw_cluster_command(device, 0x0300, 0xF0, string.char(1), endpoint)
  zcl.send_raw_cluster_command(device, 0x0300, 0x06, string.char(hue, saturation, 0, 0, brightness), endpoint)
  device:set_field("livarno_led_brightness", brightness)
  device:set_field("livarno_led_rgb_mode", true)
  return true
end

local function livarno_rgb_mode(value, device)
  device:set_field("livarno_led_rgb_mode", value == 1)
  return nil
end

local lidl_livarno_rgbcct = {
  profile = "lights-lidl-livarno-rgbcct",
  auto_on_before_light_command = false,
  color_temperature_range = { minimum = 2000, maximum = 6536 },
  zcl_clusters = {
    zcl.switch({ endpoint = 1, configure_reporting = false }),
    zcl.level({ endpoint = 1, configure_reporting = false, sender = livarno_led_sender }),
    zcl.color_temperature({ endpoint = 1, configure_reporting = false, sender = livarno_led_sender }),
    zcl.color_hue({ endpoint = 1, configure_reporting = false, sender = livarno_led_sender }),
    zcl.color_saturation({ endpoint = 1, configure_reporting = false, sender = livarno_led_sender }),
    zcl.color({ endpoint = 1, sender = livarno_led_sender }),
    zcl.cluster_attribute(0x0300, 0xF000, {
      name = "livarno_rgb_mode", endpoint = 1, data_type = data_types.Uint8,
      read_only = true, from_device = livarno_rgb_mode,
    }),
    zcl.cluster_attribute(0x0300, 0xF001, {
      name = "livarno_rgb_brightness", endpoint = 1, data_type = data_types.Uint8,
      read_only = true, emit = emit.level(),
      from_device = function(value) return math.floor(value * 100 / 254 + 0.5) end,
    }),
    zcl.cluster_attribute(0x0008, 0xF000, {
      name = "livarno_tuya_brightness", endpoint = 1, data_type = data_types.Uint16,
      read_only = true, emit = emit.level(),
      from_device = function(value) return math.floor(value / 10 + 0.5) end,
    }),
    zcl.cluster_attribute(0x0003, 0xFFFF, {
      name = "livarno_effect", endpoint = 1, write_only = true,
      emit = emit.livarnoEffect(), sender = ts0505b_setting_sender,
    }),
    zcl.cluster_attribute(0x0300, 0xFFFE, {
      name = "livarno_do_not_disturb", endpoint = 1, write_only = true,
      emit = emit.livarnoDoNotDisturb(), sender = ts0505b_setting_sender,
    }),
    zcl.cluster_attribute(0x0300, 0xFFFD, {
      name = "livarno_color_power_on_behavior", endpoint = 1, write_only = true,
      emit = emit.livarnoColorPowerBehavior(), sender = ts0505b_setting_sender,
    }),
  },
  configure = function(_, device)
    zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x400A, { endpoint = 1 }))
    zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x400B, { endpoint = 1 }))
    zcl.read_mapping(device, zcl.cluster_attribute(0x0300, 0x400C, { endpoint = 1 }))
  end,
  runtime_start = function(device)
    device:emit_component_event({ id = "main" }, capabilities.colorTemperature.colorTemperatureRange({
      value = { minimum = 2000, maximum = 6536 }, unit = "K",
    }))
    return true
  end,
}

local two = require "contracts.helpers.ts0505b_two"
local tuya_ts0505b_two = {
  profile = "lights-tuya-ts0505b-two",
  component_to_endpoint_map = {main = 1},
  auto_on_before_light_command = false,
  initial_custom_state_query = false,
  color_temperature_range = { minimum = 2000, maximum = 6536 },
  zcl_clusters = {
    zcl.switch({endpoint = 1, configure_reporting = false, suppress_optimistic_state = true,
      sender = two.send, from_device = two.receive}),
    zcl.level({endpoint = 1, configure_reporting = false, suppress_optimistic_state = true,
      sender = two.send, from_device = two.receive}),
    zcl.color_temperature({endpoint = 1, configure_reporting = false, suppress_optimistic_state = true,
      sender = two.send, from_device = two.receive}),
    zcl.color_hue({endpoint = 1, configure_reporting = false, suppress_optimistic_state = true,
      sender = two.send, from_device = two.receive}),
    zcl.color_saturation({endpoint = 1, configure_reporting = false, suppress_optimistic_state = true,
      sender = two.send, from_device = two.receive}),
    zcl.color({endpoint = 1, suppress_optimistic_state = true, sender = two.send}),
    zcl.cluster_attribute(0x0008, 0xF000, {
      name = "ts0505b_two_tuya_brightness", endpoint = 1, data_type = data_types.Uint16,
      read_only = true, emit = emit.level(), from_device = two.receive,
    }),
    zcl.cluster_attribute(0x0300, 0x0008, {
      name = "ts0505b_two_color_mode", endpoint = 1, data_type = data_types.Enum8,
      read_only = true, from_device = two.receive,
    }),
    zcl.cluster_attribute(0x0008, 0x000F, {
      name = "ts0505b_two_dim_to_warm", endpoint = 1, data_type = data_types.Bitmap8,
      emit = emit.ts0505bTwoDimToWarm(), from_device = two.receive,
      suppress_optimistic_state = true, sender = two.send,
    }),
    zcl.cluster_attribute(0x0003, 0xFFFF, {
      name = "ts0505b_two_effect", endpoint = 1, write_only = true,
      suppress_optimistic_state = true, sender = two.send,
    }),
    zcl.cluster_attribute(0x0300, 0xFFFE, {
      name = "ts0505b_two_do_not_disturb", endpoint = 1, write_only = true,
      suppress_optimistic_state = true, sender = two.send,
    }),
    zcl.cluster_attribute(0x0300, 0xFFFD, {
      name = "ts0505b_two_color_power_on_behavior", endpoint = 1, write_only = true,
      suppress_optimistic_state = true, sender = two.send,
    }),
  },
  configure = two.configure,
  runtime_start = function(device)
    device:emit_component_event({ id = "main" }, capabilities.colorTemperature.colorTemperatureRange({
      value = { minimum = 2000, maximum = 6536 }, unit = "K",
    }))
    return true
  end,
}

register_device_definition(dimmer_light, device_helpers.create_fingerprints("TS0501A", {
  "_TZ3000_j2w1dw29",
  "_TZ3000_nosnx7im",
  "_TZ3000_7dcddnye",
  "_TZ3000_nbnmw9nc",
}))

register_device_definition(dimmer_light, device_helpers.create_fingerprints("TS0501B", {
  "_TZ3210_dxroobu3",
  "_TZ3210_dbilpfqk",
  "_TZ3000_juq7i1fr",
  "_TZ3210_yluvwhjc",
  "_TZ3000_4whigl8i",
  "_TZ3210_9q49basr",
  "_TZ3210_4zinq6io",
  "_TZ3210_e5t9bfdv",
  "_TZ3210_i680rtja",
  "_TZ3210_agjx0pxt",
  "_TZ3210_d062rv7j",
  "_TZ3210_syh4kuef",
}))

register_device_definition(dimmer_light, device_helpers.create_fingerprints("TS0501B", {
  "_TZB210_g01ie5wu",
}))

register_device_definition(dimmer_light, device_helpers.create_fingerprints("TS0052", {
  "_TZ3000_mgusv51k",
}))

register_device_definition(cct_light, device_helpers.create_fingerprints("TS0501B", {
  "_TZB210_rkgngb5o",
}))

register_device_definition(cct_light, device_helpers.create_fingerprints("TS0502A", {
  "_TZ3000_oborybow",
  "_TZ3000_el5kt5im",
  "_TZ3000_49qchf10",
  "_TZ3000_rylaozuc",
  "_TZ3000_5fkufhn1",
  "_TZ3000_8uaoilu9",
  "_TZ3000_9evm3otq",
  "_TZ3000_oh7jddmx",
}))

register_device_definition(cct_light, device_helpers.create_fingerprints("TS0502B", {
  "_TZ3000_zw7wr5uo",
  "_TZ3000_g1glzzfk",
  "_TZ3000_bumeauzp",
  "_TZ3210_frm6149r",
  "_TZ3210_jtifm80b",
  "_TZ3210_xwqng7ol",
  "_TZB210_ue01a0s2",
  "_TZB210_ayx58ft5",
  "_TZB210_eiwanbeb",
  "_TZB210_0bkzabht",
  "_TZ3210_c2iwpxf1",
  "_TZ3210_09hzmirw",
  "_TZ3000_6dwfra5l",
  "_TZ3210_claeh5ds",
  "_TZ3210_rnj5wxxg",
  "_TZ3210_3632cjza",
}))

register_device_definition(cct_light, {
  device_helpers.create_fingerprint("Aqara", "lumi.dimmer.acn004"),
  device_helpers.create_fingerprint("Aqara", "lumi.light.acn003"),
  device_helpers.create_fingerprint("Aqara", "lumi.light.acn006"),
  device_helpers.create_fingerprint("Aqara", "lumi.light.acn026"),
  device_helpers.create_fingerprint("Aqara", "lumi.light.acn040"),
  device_helpers.create_fingerprint("Aqara", "lumi.light.acn128"),
  device_helpers.create_fingerprint("LUMI", "lumi.dimmer.acn003"),
  device_helpers.create_fingerprint("LUMI", "lumi.dimmer.acn004"),
  device_helpers.create_fingerprint("LUMI", "lumi.dimmer.acn005"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn004"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn006"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn003"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn014"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn023"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn024"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn025"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn026"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn040"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn128"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.aqcn02"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwac02"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwacn1"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwjwcn01"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwjwcn02"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwopcn01"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwopcn02"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.cwopcn03"),
})

register_device_definition(domraem_cct_light, {
  device_helpers.create_fingerprint("DOMRAEM", "CCT"),
})

register_device_definition(paulmann_cct_i_light, {
  device_helpers.create_fingerprint("Paulmann Licht GmbH", "CCT-I"),
})

register_device_definition(qa_cct_light, device_helpers.create_fingerprints("TS0502B", {
  "_TZ3218_op6ztaju",
}))

register_device_definition(dimmer_light, {
  { manufacturer = "Megaman" .. string.char(0), model = "ZLL-DimmableLight" },
})

register_device_definition(dimmer_light, {
  device_helpers.create_fingerprint("LUMI", "lumi.light.cbacn1"),
})

register_device_definition(cct_light, {
  device_helpers.create_fingerprint("_TZB210_lmqquxus", "TS0503B"),
  device_helpers.create_fingerprint("_TZ3210_pz9zmxjj", "TS0503B"),
})

register_device_definition(color_light, device_helpers.create_fingerprints("TS0503A", {
  "_TZ3000_obacbukl",
}))

register_device_definition(color_light, device_helpers.create_fingerprints("TS0503B", {
  "_TZB210_zdvrsts8",
}))

register_device_definition(color_cct_light, device_helpers.create_fingerprints("TS0505A", {

  "_TZ3000_odygigth",
  "_TZ3000_kdpxju99",
  "_TZ3000_dbou1ap4",
  "_TZ3000_9cpuaca6",
  "_TZ3000_gek6snaj",
  "_TZ3000_evag0pvn",
  "_TZ3000_riwp3k79",
  "_TZ3000_keabpigv",
}))

register_device_definition(color_cct_light, {
  device_helpers.create_fingerprint("Aqara", "lumi.light.acn132"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.acn132"),
  device_helpers.create_fingerprint("LUMI", "lumi.light.rgbac1"),
})

register_device_definition(color_cct_light, device_helpers.create_fingerprints("TS0505B", {
  "_TZB210_3zfp8mki",
  "_TZB210_gj0ccsar",
  "_TZ3210_jaap6jeb",
  "_TZ3210_bfwvfyx1",
}))

register_device_definition(lidl_livarno_rgbcct, {
  device_helpers.create_fingerprint("_TZ3210_iystcadi", "TS0505B"),
})

register_device_definition(tuya_ts0505b_two, {
  device_helpers.create_fingerprint("_TZ3210_it1u8ahz", "TS0505B"),
  device_helpers.create_fingerprint("_TZB210_azjhlyvy", "TS0505B"),
})

register_device_definition(tuya_ts0505b_1_light, device_helpers.create_fingerprints("TS0505B", {
  "_TZ3210_8etggm4u",
  "_TZ3210_cqqb61yo",
  "_TZ3210_htdm5hvw",
  "_TZ3210_o4vasvef",
  "_TZ3210_r3wubmyh",
}))

register_device_definition(color_cct_light, device_helpers.create_fingerprints("TS0505B", {
  "_TZ3000_7hcgjxpc",
  "_TZ3000_bwlvyjwk",
  "_TZ3000_gb5gaeca",
  "_TZ3000_iivsrikg",
  "_TZ3000_j0gtlepx",
  "_TZ3000_q50zhdsc",
  "_TZ3000_qd7hej8u",
  "_TZ3000_quqaeew6",
  "_TZ3000_taspddvq",
  "_TZ3000_th6zqqy6",
  "_TZ3000_v1srfw9x",
  "_TZ3000_wr6g6olr",
  "_TZ3210_b3kiq1i0",
  "_TZ3210_b8jdosxo",
  "_TZ3210_c0s1xloa",
  "_TZ3210_cieijuw1",
  "_TZ3210_dkul5xix",
  "_TZ3210_dn5higyl",
  "_TZ3210_dwzfzfjc",
  "_TZ3210_hicxa0rh",
  "_TZ3210_hxtfthp5",
  "_TZ3210_ifga63rg",
  "_TZ3210_iw0zkcu8",
  "_TZ3210_jd3z4yig",
  "_TZ3210_jicmoite",
  "_TZ3210_jjqdqxfq",
  "_TZ3210_ljoasixl",
  "_TZ3210_mja6r5ix",
  "_TZ3210_p9ao60da",
  "_TZ3210_qigbovcq",
  "_TZ3210_r0xgkft5",
  "_TZ3210_r5afgmkl",
  "_TZ3210_rcggc0ys",
  "_TZ3210_s9lumfhn",
  "_TZ3210_sln7ah6r",
  "_TZ3210_sw9uxoea",
  "_TZ3210_umi6vbsz",
  "_TZ3210_wbsgmojq",
  "_TZ3210_wxa85bwk",
  "_TZ3210_x13bu7za",
  "_TZ3210_z1vlyufu",
  "_TZ3210_zbabx9wh",
  "_TZ3210_zrvxvydd",
  "_TZB210_417ikxay",
  "_TZB210_6eed09b9",
  "_TZB210_endmggws",
  "_TZB210_lnnkh3f9",
  "_TZB210_rs0ufzwg",
  "_TZB210_rwy5hexp",
  "_TZB210_u3ri0968",
  "_TZB210_uoiqhjqe",
  "_TZB210_w9hcix2r",
  "_TZB210_wxazcmsh",
  "_TZB210_wy1pyu1q",
  "_TZB210_yatkpuha",
  "_TZB210_zmppwawa",
  "_TZ3000_lxw3zcdk",
  "_TZ3000_xr5m6kfg",
  "_TZ3210_hzy4rjz3",
  "_TZ3210_klsm24op",
  "_TZ3210_mcm6m1ma",
  "_TZ3210_mntza0sw",
  "_TZ3210_pdqu9pot",
  "_TZ3210_pwauw3g2",
  "_TZ3210_r0vzq1oj",
}))

register_device_definition(dimmer_light, {
  device_helpers.create_fingerprint("Candeo", "Candeo Zigbee Dimmer"),
  device_helpers.create_fingerprint("Candeo", "HK-DIM-A"),
  device_helpers.create_fingerprint("Candeo", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("HZC", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("Heatit Controls AB", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("Hilux", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("Light Solutions", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("Samotech", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("Shyugj", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("Smart Dim", "Dimmer-Switch-ZB3.0"),
  device_helpers.create_fingerprint("idinio", "Dimmer-Switch-ZB3.0"),
})

register_device_definition(dimmer_light, {
  device_helpers.create_fingerprint("Samotech", "HK_DIM_A"),
  device_helpers.create_fingerprint("Shyugj", "HK_DIM_A"),
})

register_device_definition(dimmer_light, {
  device_helpers.create_fingerprint("DOMRAEM", "DIMMER"),
  device_helpers.create_fingerprint("NorLum Dim OP", "DIMMER"),
})

register_device_definition(dimmer_light, {
  device_helpers.create_fingerprint("Iluminize", "DIM Lighting"),
  device_helpers.create_fingerprint("Namron As", "DIM Lighting"),
  device_helpers.create_fingerprint("Sunricher", "DIM Lighting"),
})

register_device_definition(nordtronic_remote, {
  device_helpers.create_fingerprint("Nordtronic", "98426061"),
  device_helpers.create_fingerprint("Nordtronic A/S", "98426061"),
})

register_device_definition(nordtronic_remote, {
  device_helpers.create_fingerprint("Nordtronic", "WSZ 98426061"),
  device_helpers.create_fingerprint("Nordtronic A/S", "WSZ 98426061"),
})

register_device_definition(dimmer_light, {
  device_helpers.create_fingerprint("Candeo", "C-ZB-DM204"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20-Dim"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20v2-Dim"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-RD1"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-RD1P-DIM"),
})

register_device_definition(cct_light, {
  device_helpers.create_fingerprint("Astuta/ZB-CCT", "CCT Light"),
  device_helpers.create_fingerprint("Paulmann lamp", "CCT Light"),
  device_helpers.create_fingerprint("ZB/Ajax Online", "CCT Light"),
  device_helpers.create_fingerprint("ZigBee/CCT", "CCT Light"),
})

register_device_definition(cct_light, {
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20-CCT"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20v2-CCT"),
})

register_device_definition(color_light, {
  device_helpers.create_fingerprint("DOMRAEM", "RGB"),
  device_helpers.create_fingerprint("Paulmann Licht GmbH", "RGB"),
})

register_device_definition(color_light, {
  device_helpers.create_fingerprint("DOMRAEM", "RGBW"),
  device_helpers.create_fingerprint("Paulmann Licht", "RGBW"),
  device_helpers.create_fingerprint("Paulmann Licht GmbH", "RGBW"),
})

register_device_definition(color_cct_light, device_helpers.create_fingerprints("TS0504B", {
  "_TZ3210_sroezl0s",
  "_TZ3210_ttkgurpb",
}))

register_device_definition(color_light, {
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20-RGB"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20v2-RGB"),
})

register_device_definition(color_cct_light, {
  device_helpers.create_fingerprint("_TZ3210_f0byevky", "TS0503B"),
  device_helpers.create_fingerprint("KURVIA", "ZB-CL01"),
  device_helpers.create_fingerprint("YSRSAI", "ZB-CL01"),
  device_helpers.create_fingerprint("YSRSAI", "ZB-CL03"),
  device_helpers.create_fingerprint("eWeLi" .. string.char(0x01, 0x10), "ZB-CL01"),
  device_helpers.create_fingerprint("eWeLight", "ZB-CL01"),
  device_helpers.create_fingerprint("eWeLink", "ZB-CL01"),
})

register_device_definition(color_cct_light, {
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20-RGBCCT"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20v2-RGBCCT"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20-RGBW"),
  device_helpers.create_fingerprint("Candeo", "C-ZB-LC20v2-RGBW"),
})

local tuya_ts0505a_led = {
  profile = "lights-color-temperature-color",
  auto_on_before_light_command = false,
  color_temperature_range = lidl_livarno_rgbcct.color_temperature_range,
  runtime_start = lidl_livarno_rgbcct.runtime_start,
  zcl_clusters = {},
}
for index = 1, 8 do
  tuya_ts0505a_led.zcl_clusters[index] = lidl_livarno_rgbcct.zcl_clusters[index]
end
register_device_definition(tuya_ts0505a_led, {
  device_helpers.create_fingerprint("_TZ3000_sosdczdl", "TS0505A"),
})

-- ECD-48V-MGT and LUUMR G9 share the pinned TS0502B light contract.
local ecodo_magtrac = build_cct_light(153, 500)
ecodo_magtrac.profile = "lights-luumr-g9"
ecodo_magtrac.auto_on_before_light_command = false
ecodo_magtrac.zcl_clusters = {
  zcl.tuya_magic_packet({endpoint = 1}),
  zcl.switch({endpoint = 1, minimum_interval = 0, maximum_interval = 65000}),
  zcl.level({endpoint = 1, minimum_interval = 5, maximum_interval = 65000, reportable_change = 1}),
  zcl.color_temperature({
    endpoint = 1, minimum_interval = 10, maximum_interval = 65000, reportable_change = 1,
    to_device = function(value) return math.max(153, math.min(500, math.floor(1000000 / value + 0.5))) end,
  }),
  zcl.cluster_attribute(0x0008, 0xF000, {
    name = "ecodo_magtrac_tuya_brightness", endpoint = 1, data_type = data_types.Uint16,
    read_only = true, read_on_configure = false, read_on_refresh = false, emit = emit.level(),
    from_device = function(value) return math.floor(value / 10 + 0.5) end,
  }),
  zcl.cluster_attribute(0x0300, 0xFFFE, {
    name = "luumr_g9_do_not_disturb", endpoint = 1, write_only = true,
    emit = emit.luumrG9DoNotDisturb(),
    sender = function(device, _, value, context)
      return zcl.send_raw_cluster_command(device, 0x0300, 0xFA, string.char(value == "enabled" and 1 or 0), context.endpoint)
    end,
  }),
  zcl.cluster_attribute(0x0003, 0xFFFF, {
    name = "luumr_g9_effect", endpoint = 1, write_only = true, suppress_optimistic_state = true,
    emit = emit.luumrG9Effect(),
    sender = function(device, _, value, context)
      local effect = ({blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255})[value]
      return zcl.send_raw_cluster_command(device, 0x0003, 0x40, string.char(effect, 0), context.endpoint)
    end,
  }),
}
ecodo_magtrac.configure = function(driver, device)
  for _, cluster in ipairs({0x0006, 0x0008, 0x0300}) do
    zcl.bind_cluster(device, cluster, driver.environment_info.hub_zigbee_eui, 1)
  end
end
register_device_definition(ecodo_magtrac, {
  device_helpers.create_fingerprint("_TZ3210_tlwlmwm6", "TS0502B"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(device_definitions, {
  {1, "rpt-tmf"},
  {2, "rpt-tmf"},
  {3, "rpt-tmf"},
  {4, "rpt-tmf"},
  {5, "rpt-txx"},
  {6, "rpt-txx"},
  {7, "rpt-txx"},
  {8, "rpt-txx"},
  {9, "rpt-txx"},
  {10, "rpt-txx"},
  {11, "rpt-txx"},
  {12, "rpt-tmf"},
  {13, "rpt-tmf"},
  {14, "rpt-txx"},
  {15, "rpt-tot"},
  {16, "rpt-tot"},
  {17, "rpt-tkj"},
  {18, "rpt-tkj"},
  {19, "rpt-tkj"},
  {22, "rpt-tkj"},
  {23, "rpt-tkj"},
  {24, "rpt-tmf"},
  {25, "rpt-tmf"},
  {26, "rpt-tmf"},
  {27, "rpt-tmf"},
  {28, "rpt-zwl"},
  {29, "rpt-zwl"},
  {30, "rpt-tmf"},
  {31, "rpt-txx"},
  {32, "rpt-txx"},
  {33, "rpt-tot"},
  {34, "rpt-tot"},
  {35, "rpt-tkj"},
  {36, "rpt-tot"},
  {37, "rpt-tkj"},
  {38, "rpt-tkj"},
  {40, "rpt-tcn"},
})
-- ZCL REPORTING CAPABILITIES END

-- ZCL REPORTING POSTLUDE
-- Copy the final reporting/profile contract into the exact WZ5 variant.
for _, entry in ipairs(device_definitions) do
  for _, fingerprint in ipairs(entry.fingerprints) do
    if fingerprint.manufacturer == "_TZB210_3zfp8mki" and fingerprint.model == "TS0505B" then
      entry.device_variants = {{manufacturer = fingerprint.manufacturer, model = fingerprint.model,
        endpoint = 1, server_clusters = {0x0300}, absent_server_clusters = {},
        definition = require("contracts.helpers.wz5_led").create(entry)}}
    end
  end
end

return {
  id = "zcl.lights.lights",
  registrations = device_definitions,
}
