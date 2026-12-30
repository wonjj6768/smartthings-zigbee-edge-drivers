-- ZHC 26.141.0, nova_digital.ts:247-283.
local tuya = require "protocol.tuya"
local converter = tuya.converter
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local capabilities = require "st.capabilities"
local support = require "runtime.capability_support"

local registrations, register = family.definition_registry()
local datapoints, commands = {}, {}
local write_policy = { command_id = 0x00, transaction = 0x0100 }

for channel = 1, 4 do
  datapoints[channel] = tuya.dp_on_off(channel, {
    name = "switch",
    component = channel == 1 and "main" or "switch" .. channel,
    endpoint = 1,
    emit = emit.switch(),
    send_policy = write_policy,
    suppress_optimistic_state = true,
  })
end

local function setting(dp, suffix, attribute, command, datatype, values)
  local id = "concertmirror08464." .. suffix
  local lookup = converter.lookup_from_to(values)
  local options = {
    name = suffix,
    endpoint = 1,
    send_policy = write_policy,
    from_device = function(value, _, info)
      if info.datatype == datatype and info.length == 1 then return lookup.from(value) end
    end,
    to_device = lookup.to,
    emit = function(device, value)
      if not support.supports(device, id, "main") then return end
      return capabilities.get_capability_definition(id, 1)[attribute]({ value = value })
    end,
  }
  if datatype == tuya.DP_TYPE_BOOL then
    datapoints[#datapoints + 1] = tuya.dp_binary(dp, options)
  else
    datapoints[#datapoints + 1] = tuya.dp_enum(dp, options)
  end
  commands[#commands + 1] = {
    capability_id = id, command_name = command, argument_name = attribute, mapping_name = suffix,
  }
end

setting(14, "novaNd4PowerBehavior", "powerBehavior", "setPowerBehavior",
  tuya.DP_TYPE_ENUM, { off = 0, on = 1, previous = 2 })
setting(15, "novaNd4BacklightMode", "backlightMode", "setBacklightMode",
  tuya.DP_TYPE_ENUM, { off = 0, relay = 1, position = 2 })
setting(16, "novaNd4Backlight", "backlight", "setBacklight",
  tuya.DP_TYPE_BOOL, { ON = true, OFF = false })

local function receive_report_alt(message, device)
  local address = message.address_header
  local header = message.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if address.profile.value ~= 0x0104 or address.src_endpoint.value ~= 1 or
      address.src_addr.value ~= peer or header.frame_ctrl:get_frame_type() ~= 1 or
      not header.frame_ctrl:is_direction_set() or header.frame_ctrl:is_mfg_specific_set() then return end
  local frame = tuya.parse_datapoint_report(message)
  if frame == nil then return end
  for _, dp in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, dp, datapoints, { frame = frame, endpoint = frame.endpoint })
  end
end

local function sync_time(device, message)
  local now = os.time()
  local utc = os.date("!*t", now)
  utc.isdst = os.date("*t", now).isdst
  local local_time = now + os.difftime(now, os.time(utc))
  return tuya.apply_time_request_with_offset(device, message, 946684800, now, local_time)
end

register({
  profile = "switches-nova-nd-4gang",
  magic_packet = true,
  mcu_version_request_on_configure = false,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  post_switch_state_query = false,
  time_start = "2000",
  time_handler = sync_time,
  datapoints = datapoints,
  capability_commands = commands,
  zcl_clusters = {
    zcl.cluster_attribute(0xEF00, nil, {
      name = "nova_nd_4gang_report_alt", endpoint = 1, command_id = 0x0A, read_only = true,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      command_extractor = receive_report_alt,
    }),
  },
}, {
  family.create_fingerprint("_TZE204_tayx2ud6", "TS0601"),
})

return { id = "ef00.switches.nova_nd_4gang", registrations = registrations, }
