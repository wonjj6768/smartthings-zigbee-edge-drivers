-- ZHC 26.141.0 hobeian.ts, ZG-308Z definition and HS308Z exact white label.
local tuya = require "protocol.tuya"
local converter = tuya.converter
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local capabilities = require "st.capabilities"
local support = require "runtime.capability_support"

local registrations, register = family.definition_registry()
local commands = {}
local write_policy = { command_id = 0x00, transaction = 0x0100 }

local function bool_from(_, _, info)
  if info.datatype ~= tuya.DP_TYPE_BOOL then return nil end
  if info.value_bytes == "\0" then return false end
  if info.value_bytes == "\1" then return true end
end

local function number_in_range(maximum)
  return function(value)
    if type(value) == "number" and value % 1 == 0 and value >= 0 and value <= maximum then
      return value
    end
  end
end

local function number_from(maximum)
  local check = number_in_range(maximum)
  return function(value, _, info)
    if info.datatype == tuya.DP_TYPE_VALUE and info.length == 4 then return check(value) end
  end
end

local function custom_options(capability_id, attribute, mapping_name, command, unit)
  if command then
    commands[#commands + 1] = {
      capability_id = capability_id, command_name = command,
      argument_name = attribute, mapping_name = mapping_name,
    }
  end
  return {
    name = mapping_name, endpoint = 1, read_only = command == nil,
    send_policy = command and write_policy or nil,
    emit = function(device, value)
      if not support.supports(device, capability_id, "main") then return end
      local capability = capabilities.get_capability_definition(capability_id, 1)
      return capability[attribute](unit and { value = value, unit = unit } or { value = value })
    end,
  }
end

local function enum_options(options, values)
  local lookup = converter.lookup_from_to(values)
  options.from_device = function(value, _, info)
    if info.datatype == tuya.DP_TYPE_ENUM and info.length == 1 then return lookup.from(value) end
  end
  if not options.read_only then options.to_device = lookup.to end
  return options
end

local function seconds_options(options, maximum)
  options.from_device = number_from(maximum)
  if not options.read_only then options.to_device = number_in_range(maximum) end
  return options
end

local weather_switch = custom_options("concertmirror08464.hs308zWeatherOnOff", "weatherOnOff",
  "hs308z_weather_onoff", "setWeatherOnOff")
local weather_request = custom_options("concertmirror08464.hs308zGetWeather", "getWeather", "hs308z_get_weather")
local weather_bool = converter.lookup_from_to({ OFF = false, ON = true })
local function weather_bool_from(value, device, info)
  return weather_bool.from(bool_from(value, device, info))
end
weather_switch.from_device = weather_bool_from
weather_switch.to_device = weather_bool.to
weather_request.from_device = weather_bool_from

local datapoints = {
  tuya.dp_on_off(1, { endpoint = 1, emit = emit.switch(), from_device = bool_from,
    send_policy = write_policy, suppress_optimistic_state = true }),
  tuya.dp_numeric(7, { name = "battery", endpoint = 1, read_only = true,
    from_device = number_from(100), emit = emit.battery() }),
  tuya.dp_numeric(9, seconds_options(custom_options("concertmirror08464.hs308zTotalIrrigationDuration",
    "totalIrrigationDuration", "hs308z_total_irrigation_duration", nil, "s"), 0x7FFFFFFF)),
  tuya.dp_enum(10, enum_options(custom_options("concertmirror08464.hs308zWeatherDelay",
    "weatherDelay", "hs308z_weather_delay", "setWeatherDelay"),
    { cancel = 0, hour_12h = 1, hour_24h = 2, hour_48h = 3, hour_72h = 4 })),
  tuya.dp_numeric(11, seconds_options(custom_options("concertmirror08464.hs308zCountdown",
    "countdown", "hs308z_countdown", "setCountdown", "s"), 86400)),
  tuya.dp_enum(12, enum_options(custom_options("concertmirror08464.hs308zValveStatus",
    "valveStatus", "hs308z_valve_status"), { auto = 0, manual = 1, idle = 2 })),
  tuya.dp_enum(13, enum_options(custom_options("concertmirror08464.hs308zCurrentWeather",
    "currentWeather", "hs308z_current_weather", "setCurrentWeather"),
    { sunny = 0, clear = 1, cloud = 2, cloudy = 3, rainy = 4, snow = 5, fog = 6 })),
  tuya.dp_binary(14, weather_switch),
  tuya.dp_numeric(15, seconds_options(custom_options("concertmirror08464.hs308zValveDuration",
    "valveDuration", "hs308z_valve_duration", nil, "s"), 0x7FFFFFFF)),
  tuya.dp_enum(101, enum_options(custom_options("concertmirror08464.hs308zWeatherStatus",
    "weatherStatus", "hs308z_weather_status"), { sunny = 0, cloudy = 1, rainy = 2, snow = 3, null = 4 })),
  tuya.dp_binary(102, weather_request),
}

local function receive_report_alt(message, device)
  local address = message.address_header
  local header = message.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if address.profile.value ~= 0x0104 or address.cluster.value ~= 0xEF00 or
      address.src_addr.value ~= peer or address.src_endpoint.value ~= 1 or header.cmd.value ~= 0x0A or
      header.frame_ctrl:get_frame_type() ~= 1 or not header.frame_ctrl:is_direction_set() or
      header.frame_ctrl:is_mfg_specific_set() then return end
  local frame = tuya.parse_datapoint_report(message)
  if frame == nil then return end
  for _, dp in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, dp, datapoints, { frame = frame, endpoint = frame.endpoint })
  end
end

register({
  profile = "valves-hs308z",
  magic_packet = true,
  mcu_version_request_on_configure = false,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  post_switch_state_query = false,
  time_start = "off",
  datapoints = datapoints,
  capability_commands = commands,
  zcl_clusters = {
    zcl.cluster_attribute(0xEF00, nil, {
      name = "hs308z_report_alt", endpoint = 1, command_id = 0x0A, read_only = true,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      command_extractor = receive_report_alt,
    }),
  },
}, {
  family.create_fingerprint("HYSYIOT", "HS308Z"),
  family.create_fingerprint("_TZD200_y0rvjm11", "TS0601"),
})

return { id = "ef00.valves.hs308z", registrations = registrations, }
