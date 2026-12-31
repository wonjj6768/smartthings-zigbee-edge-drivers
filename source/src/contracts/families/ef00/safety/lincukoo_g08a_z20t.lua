local capabilities = require "st.capabilities"
local family = require "contracts.helpers.family"
local tuya = require "protocol.tuya"

local registrations, register = family.definition_registry()
local datapoints = {}
local capability_commands = {}
local namespace = "concertmirror08464.g08a"

local function command(capability_id, command_name, mapping_name, argument_name, value)
  capability_commands[#capability_commands + 1] = {
    capability_id = capability_id,
    command_name = command_name,
    mapping_name = mapping_name,
    argument_name = argument_name,
    value = value,
  }
end

local function mapping_options(name, event, from_device, to_device)
  return {
    name = name,
    emit = event,
    from_device = from_device,
    to_device = to_device,
    command_id = 0x00,
    -- dataRequest sequence 1 is a little-endian uint16 on the wire.
    transaction = 0x0100,
    suppress_optimistic_state = true,
  }
end

local function custom_setting(dp, factory, route, suffix, length, codec, unit)
  local name = "g08a_" .. route
  local id = namespace .. suffix
  local attribute = suffix:sub(1, 1):lower() .. suffix:sub(2)
  command(id, "set" .. suffix, name, attribute)
  local mapping
  mapping = factory(dp, mapping_options(name, function(_, value)
    local capability = capabilities.get_capability_definition(id, 1)
    return capability[attribute]({ value = value, unit = unit })
  end, function(value, _, info)
    if info.datatype == mapping.datatype and info.length == length then return codec.from(value) end
  end, codec.to))
  datapoints[#datapoints + 1] = mapping
end

local function enum(dp, route, suffix, values)
  custom_setting(dp, tuya.dp_enum, route, suffix, 1, tuya.converter.lookup_from_to(values))
end

local function integer(dp, route, suffix, minimum, maximum, step, unit)
  local function in_range(value)
    if type(value) == "number" and value >= minimum and value <= maximum and (value - minimum) % step == 0 then
      return value
    end
  end

  custom_setting(dp, tuya.dp_numeric, route, suffix, 4, { from = in_range, to = in_range }, unit)
end

local levels = { low = 0, middle = 1, high = 2 }
enum(1, "alarm_state", "AlarmState", { alarm = 0, normal = 1 })
enum(5, "alarm_volume", "AlarmVolume", levels)
integer(7, "alarm_repeat_count", "AlarmRepeatCount", 0, 100, 1, "times")

local mute_name = "g08a_mute"
local mute_from_device = { [true] = "muted", [false] = "unmuted" }
local mute_to_device = { muted = true, unmuted = false }
datapoints[#datapoints + 1] = tuya.dp_binary(16, mapping_options(mute_name, function(_, value)
  return capabilities.audioMute.mute(value)
end, function(value, _, info)
  if info.datatype == tuya.DP_TYPE_BOOL and info.length == 1 and value ~= nil then
    return mute_from_device[value]
  end
end, function(value) return mute_to_device[value] end))
command("audioMute", "setMute", mute_name, "state")
command("audioMute", "mute", mute_name, nil, "muted")
command("audioMute", "unmute", mute_name, nil, "unmuted")

enum(19, "alarm_mode", "AlarmMode", {
  sound_alarm = 0, light_alarm = 1, sound_light_alarm = 2, disable_alarm = 3,
})
enum(21, "alarm_ringtone", "AlarmRingtone", { ringtone_1 = 0, ringtone_2 = 1, ringtone_3 = 2 })
enum(23, "night_light_mode", "NightLightMode", { off = 0, auto = 1 })
enum(101, "night_light_brightness", "NightLightBrightness", levels)
integer(103, "presence_hold_time", "PresenceHoldTime", 5, 60, 5, "s")
enum(104, "voice_prompt", "VoicePrompt", {
  warning_smoke_detected = 0,
  warning_gas_leak_detected = 1,
  warning_carbon_monoxide_detected = 2,
  warning_methane_detected = 3,
  fall_detected = 4,
  abnormal_heart_rate = 5,
  door_opened = 6,
  water_leak_detected = 7,
  motion_detected = 8,
  vibration_detected = 9,
  high_temperature = 10,
  low_temperature = 11,
  high_humidity = 12,
  low_humidity = 13,
  soil_dry = 14,
  high_liquid_level = 15,
  low_liquid_level = 16,
  poor_water_quality = 17,
  high_noise = 18,
  high_pressure = 19,
  high_pm25_level = 20,
  high_carbon_dioxide = 21,
  high_formaldehyde = 22,
  high_voc_level = 23,
  power_on = 24,
  power_off = 25,
  light_on = 26,
  light_off = 27,
  water_valve_open = 28,
  water_valve_closed = 29,
  curtain_open = 30,
  curtain_closed = 31,
})

-- The shared Tuya dispatcher handles 0x01, 0x02, 0x05 and 0x06.
local function receive_alt_report(device, message)
  local address = message.address_header
  local header = message.body and message.body.zcl_header
  if address.profile.value ~= 0x0104 or address.cluster.value ~= tuya.EF00_CLUSTER
      or not header or header.cmd.value ~= 0x0A then return end
  local control = header.frame_ctrl.value
  if control ~= 0x09 and control ~= 0x19 then return end

  local frame = tuya.parse_datapoint_report(message)
  if not frame then return end
  for _, info in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, info, datapoints, { frame = frame, endpoint = frame.endpoint })
  end
end

register({
  profile = "safety-lincukoo-g08a-z20t",
  datapoints = datapoints,
  named_datapoints = true,
  capability_commands = capability_commands,
  zigbee_message_handler = receive_alt_report,
  magic_packet = true,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  time_start = "off",
}, family.create_fingerprints("TS0601", {
  "_TZE204_euszleja",
  "_TZE200_euszleja",
  "_TZE28C1000000_euszleja",
}))

return { id = "ef00.safety.lincukoo_g08a_z20t", registrations = registrations, }
