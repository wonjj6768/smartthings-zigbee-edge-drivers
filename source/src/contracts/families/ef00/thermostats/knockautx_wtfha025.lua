local family = require "contracts.helpers.family"
local thermostat_metadata = require "contracts.helpers.ef00_thermostat_metadata"
local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local messages = require "st.zigbee.messages"
local zigbee_zcl = require "st.zigbee.zcl"
local data_types = require "st.zigbee.data_types"
local constants = require "st.zigbee.constants"
local generic_body = require "st.zigbee.generic_body"

local registrations, register = family.definition_registry()
local reports = { [0x01] = true, [0x02] = true, [0x05] = true, [0x06] = true, [0x0A] = true }
local recent_sequences = "knockautx_wtfha025_recent_sequences"
local mode_values = { heat = 0, auto = 1 }
local mode_names = { [0] = "heat", [1] = "auto" }
-- The shared sender packs a BE word. ZHC's UINT16_LE sequence 1 is 01 00.
local write_policy = { command_id = 0x00, transaction = 0x0100 }

local function value_in_tenths(info)
  if info.datatype == tuya.DP_TYPE_VALUE and info.length == 4 then
    return string.unpack(">i4", info.value_bytes) / 10
  end
end

local function tenths_setting(dp, name, minimum, maximum, step, event)
  local function valid(value)
    return type(value) == "number" and value >= minimum and value <= maximum and (value - minimum) % step == 0
  end

  return tuya.dp_numeric(dp, {
    name = name, endpoint = 1, signed = minimum < 0, send_policy = write_policy,
    suppress_optimistic_state = true, emit = event,
    from_device = function(_, _, info)
      local value = value_in_tenths(info)
      if valid(value) then return value end
    end,
    to_device = function(value)
      if valid(value) then return value * 10 end
    end,
  })
end

local function temperature_from(_, _, info)
  local value = value_in_tenths(info)
  -- Only the standard capability's envelope is known for this measurement.
  if value ~= nil and value >= -460 and value <= 10000 then return value end
end

local function mode_from(value, _, info)
  if info.datatype == tuya.DP_TYPE_ENUM and info.length == 1 then return mode_names[value] end
end

local datapoints = {
  tenths_setting(109, "knockautx_calibration", -9, 9, 1, emit.knockautxCalibration()),
  tenths_setting(110, "knockautx_deadzone", 0.5, 2.5, 0.5, emit.knockautxDeadzone()),
  tenths_setting(123, "knockautx_auto_setpoint", 5, 35, 0.5, emit.knockautxAutoSetpoint()),
  tenths_setting(126, "current_heating_setpoint", 5, 35, 0.5, emit.heating_setpoint("C")),
  tuya.dp_numeric(127, {
    name = "local_temperature", endpoint = 1, signed = true, read_only = true,
    from_device = temperature_from, emit = emit.temperature("C"),
  }),
  tuya.dp_enum(128, {
    name = "system_mode", endpoint = 1, send_policy = write_policy,
    suppress_optimistic_state = true, from_device = mode_from,
    to_device = function(value) return mode_values[value] end,
    emit = emit.thermostat_mode(),
  }),
}

local function request_header(device, message)
  local address = message.address_header
  local header = message.body and message.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if address.profile.value == 0x0104 and address.cluster.value == 0xEF00 and address.src_addr.value == peer
      and header and (header.frame_ctrl.value == 0x09 or header.frame_ctrl.value == 0x19) then
    return header
  end
end

local function reply(device, message, command, payload)
  local header = zigbee_zcl.ZclHeader({ cmd = data_types.ZCLCommandId(command) })
  header.frame_ctrl:set_cluster_specific()
  header.frame_ctrl:set_disable_default_response()
  device:send(messages.ZigbeeMessageTx({
    address_header = messages.AddressHeader(constants.HUB.ADDR, constants.HUB.ENDPOINT,
      device:get_short_address(), message.address_header.src_endpoint.value, constants.HA_PROFILE_ID, tuya.EF00_CLUSTER),
    body = zigbee_zcl.ZclMessageBody({ zcl_header = header, zcl_body = generic_body.GenericBody(payload) }),
  }))
  return true
end

local function sync_time(device, message)
  if not request_header(device, message) then return false end
  local now = os.time()
  local utc = os.date("!*t", now)
  utc.isdst = os.date("*t", now).isdst
  local offset = os.difftime(now, os.time(utc))
  return reply(device, message, 0x24, string.pack("<I2>I4I4", 8, now, now + offset))
end

-- The upstream converter deduplicates the last five report sequences for ten seconds per endpoint.
local function duplicate_report(device, sequence)
  local now = os.time()
  local recent = device:get_field(recent_sequences) or {}
  for index = #recent, 1, -1 do
    local item = recent[index]
    if item.expires <= now then
      table.remove(recent, index)
    elseif item.sequence == sequence then
      return true
    end
  end
  if #recent == 5 then table.remove(recent, 1) end
  recent[#recent + 1] = { sequence = sequence, expires = now + 10 }
  device:set_field(recent_sequences, recent, { persist = false })
  return false
end

local function receive(device, message)
  local header = request_header(device, message)
  if not header then return end
  local command = header.cmd.value
  if command == 0x25 and tuya.parse_connection_status(message) then
    reply(device, message, command, "\1\0\1")
    return
  end
  if not reports[command] or message.address_header.src_endpoint.value ~= 1 then return end
  local frame = tuya.parse_datapoint_report(message)
  if frame == nil or duplicate_report(device, header.seqno.value) then return end

  -- Emit the last valid tuple for each exposed DP, once across all five carriers.
  for _, mapping in ipairs(datapoints) do
    for index = #frame.datapoints, 1, -1 do
      local info = frame.datapoints[index]
      if info.dp == mapping.dp and mapping.from_device(info.value, device, info) ~= nil then
        tuya.apply_datapoint_mapping(device, info, datapoints, { frame = frame, endpoint = 1 })
        break
      end
    end
  end
end

local definition = {
  profile = "thermostats-knockautx-wtfha025",
  datapoints = datapoints,
  named_datapoints = true,
  zigbee_message_handler = receive,
  message = { datapoints = false },
  magic_packet = false,
  configure = function(_, device)
    tuya.send_magic_packet(device)
    device.thread:call_with_delay(1, function()
      tuya.send_mcu_version_request(device, 0x0200) -- UINT16_LE sequence 2.
    end)
  end,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  time_start = "1970",
  time_handler = sync_time,
  auto_connection_status = false,
}

thermostat_metadata.attach(definition, { "heat", "auto" }, 5, 35, 0.5)
register(definition, { family.create_fingerprint("_TZE200_kafooqvr", "TS0601") })

return { id = "ef00.thermostats.knockautx_wtfha025", registrations = registrations, }
