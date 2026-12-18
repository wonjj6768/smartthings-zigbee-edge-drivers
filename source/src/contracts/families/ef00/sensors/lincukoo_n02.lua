-- Pinned ZHC3602110 Lincukoo N02-Z10T; two exact selectors, seven actual DPs.
local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"
local capabilities = require "st.capabilities"

local definitions, register = family.definition_registry()

local function emit_custom(identifier, attribute, unit)
  return function(device, value)
    local capability = capabilities.get_capability_definition("concertmirror08464." .. identifier, 1)
    device:emit_event(capability[attribute](unit and { value = value, unit = unit } or value))
  end
end

local function number_from(minimum, maximum)
  return function(value, _, info)
    if not info or info.datatype ~= tuya.DP_TYPE_VALUE or info.length ~= 4 then return nil end
    if type(value) ~= "number" or value % 1 ~= 0 or value < minimum or value > maximum then return nil end
    return value
  end
end

local function number_to(minimum, maximum)
  return function(value)
    if type(value) ~= "number" or value % 1 ~= 0 or value < minimum or value > maximum then return nil end
    return value
  end
end

local function enum_from(values)
  return function(value, _, info)
    if not info or info.datatype ~= tuya.DP_TYPE_ENUM or info.length ~= 1 then return nil end
    return values[value]
  end
end

-- Per-preset command mapping composes with the air family's explicit handler.
local function receive_report_alt(message, device)
  local manufacturer = device:get_manufacturer()
  if device:get_model() ~= "TS0601" or (manufacturer ~= "_TZE2841000000_yfttaycl" and
      manufacturer ~= "_TZE284_yfttaycl") then return nil end
  local address = message.address_header
  local header = message.body and message.body.zcl_header
  if not address or not header or address.profile.value ~= 0x0104 or address.cluster.value ~= 0xEF00 or
      address.src_endpoint.value ~= 1 or header.cmd.value ~= 0x0A or
      header.frame_ctrl:get_frame_type() ~= 1 or not header.frame_ctrl:is_direction_set() or
      header.frame_ctrl:is_mfg_specific_set() then return nil end
  local expected = device:get_short_address()
  if type(expected) == "string" then expected = tonumber(expected, 16) end
  if address.src_addr.value ~= expected then return nil end
  local frame = tuya.parse_datapoint_report(message)
  if frame == nil then return nil end
  for _, datapoint in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, datapoint, definitions[1].datapoints, {
      frame = frame, endpoint = datapoint.endpoint or frame.endpoint,
    })
  end
  return nil
end

register({
  profile = "sensors-lincukoo-n02-z10t",
  zcl_configure = false,
  zcl_clusters = {
    zcl.cluster_attribute(0xEF00, nil, {
      name = "n02_report_alt", endpoint = 1, command_id = 0x0A, read_only = true,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      command_extractor = receive_report_alt,
    }),
  },
  magic_packet = true,
  mcu_version_request_on_configure = true,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  time_start = "off",
  capability_commands = {
    { capability_id = "concertmirror08464.n02ReportThreshold", command_name = "setNoiseReportThreshold",
      argument_name = "noiseReportThreshold", mapping_name = "n02_noise_report_threshold" },
    { capability_id = "concertmirror08464.n02ChangeThreshold", command_name = "setNoiseChangeThreshold",
      argument_name = "noiseChangeThreshold", mapping_name = "n02_noise_change_threshold" },
    { capability_id = "concertmirror08464.n02HoldTime", command_name = "setNoiseHoldTime",
      argument_name = "noiseHoldTime", mapping_name = "n02_noise_hold_time" },
    { capability_id = "concertmirror08464.n02Indicator", command_name = "setIndicator",
      argument_name = "indicator", mapping_name = "n02_indicator" },
  },
  datapoints = {
    tuya.dp_numeric(1, {
      name = "n02_sound_value", endpoint = 1, read_only = true,
      from_device = number_from(60, 130),
      emit = function(device, value)
        device:emit_event(capabilities.soundPressureLevel.soundPressureLevel({ value = value, unit = "dB" }))
      end,
    }),
    tuya.dp_enum(8, {
      name = "n02_noise_status", endpoint = 1, read_only = true,
      from_device = enum_from({ [0] = "low", [1] = "high" }),
      emit = emit_custom("n02NoiseStatus", "noiseStatus"),
    }),
    tuya.dp_numeric(12, {
      name = "battery", endpoint = 1, read_only = true,
      from_device = number_from(0, 100),
      emit = function(device, value) device:emit_event(capabilities.battery.battery(value)) end,
    }),
    tuya.dp_numeric(14, {
      name = "n02_noise_report_threshold", endpoint = 1, suppress_optimistic_state = true,
      from_device = number_from(80, 130), to_device = number_to(80, 130),
      emit = emit_custom("n02ReportThreshold", "noiseReportThreshold", "dB"),
    }),
    tuya.dp_numeric(21, {
      name = "n02_noise_change_threshold", endpoint = 1, suppress_optimistic_state = true,
      from_device = number_from(5, 20), to_device = number_to(5, 20),
      emit = emit_custom("n02ChangeThreshold", "noiseChangeThreshold", "dB"),
    }),
    tuya.dp_numeric(22, {
      name = "n02_noise_hold_time", endpoint = 1, suppress_optimistic_state = true,
      from_device = number_from(10, 300), to_device = number_to(10, 300),
      emit = emit_custom("n02HoldTime", "noiseHoldTime", "s"),
    }),
    tuya.dp_binary(23, {
      name = "n02_indicator", endpoint = 1, suppress_optimistic_state = true,
      from_device = function(value, _, info)
        if not info or info.datatype ~= tuya.DP_TYPE_BOOL or info.length ~= 1 then return nil end
        if info.value_bytes == "\1" then return "ON" end
        if info.value_bytes == "\0" then return "OFF" end
      end,
      to_device = function(value) if value == "ON" then return true elseif value == "OFF" then return false end end,
      emit = emit_custom("n02Indicator", "indicator"),
    }),
  },
}, {
  family.create_fingerprint("_TZE2841000000_yfttaycl", "TS0601"),
  family.create_fingerprint("_TZE284_yfttaycl", "TS0601"),
})

return { id = "ef00.sensors.lincukoo_n02", registrations = definitions, }
