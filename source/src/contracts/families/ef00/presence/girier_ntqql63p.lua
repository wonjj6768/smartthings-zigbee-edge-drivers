-- Complete pinned selector/contract: girier.ts:21-98 at ZHC3602110.
-- Future coding candidate: independent product date and scalar RX capture pending.
local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local codec = require "contracts.helpers.girier_ntqql63p_codec"
local log = require "log"

local definitions, register = family.definition_registry()
local presence_event = emit.presence()
local motion_event = emit.motion()
local state_event = emit.girierPresenceState()

local function receive(value, device, info)
  if type(info) ~= "table" then return nil end
  local decoded = codec.decode(info.dp, info.datatype, info.value_bytes)
  if decoded == nil then log.info("Girier ntqql63p: ignored invalid DP value/type/width") end
  return decoded
end

local sensor = {
  profile = "presence-girier-ntqql63p",
  named_datapoints = true,
  -- The default report callback only passes parsed DPs, losing the APS profile.
  -- Keep its lifecycle/queue processing, but map RX once through the hook below.
  message = { datapoints = false },
  magic_packet = true,
  mcu_version_request_on_configure = true,
  query_on_configure = true,
  query_on_announce = false,
  initial_custom_state_query = false,
  time_start = "off",
  force_time_updates = false,
  tuya.dp_enum(1, {
    name = "girier_presence_state", endpoint = 1, read_only = true,
    from_device = receive,
    emit = function(device, state)
      local present, occupied = codec.presence_flags(state)
      if present == nil then return nil end
      -- These official projections are upstream's same DP1 truth table.
      -- The independent custom enum retains sensor_close without collapsing it.
      return { state_event(device, state), presence_event(device, present), motion_event(device, occupied) }
    end,
  }),
  tuya.dp_numeric(106, {
    name = "girier_presence_delay", endpoint = 1, command_id = 0x00,
    suppress_optimistic_state = true,
    from_device = receive, to_device = codec.delay_to_value,
    emit = emit.girierPresenceDelay(),
  }),
  tuya.dp_raw(117, {
    name = "girier_detection_distance", endpoint = 1, command_id = 0x00,
    suppress_optimistic_state = true,
    from_device = receive, to_device = codec.distance_to_raw,
    emit = emit.girierDetectionDistance(),
  }),
  capability_commands = {
    {
      capability_id = "concertmirror08464.girierPresenceDelay", command_name = "setDelay",
      argument_name = "delay", mapping_name = "girier_presence_delay",
    },
    {
      capability_id = "concertmirror08464.girierDetectionDistance", command_name = "setDistance",
      argument_name = "distance", mapping_name = "girier_detection_distance",
    },
  },
}

-- This preset alone accepts the additional Tuya report command.
local alternate_command_id = 0x0A
local reports = {
  [0x01] = true, [0x02] = true, [0x05] = true, [0x06] = true,
  [alternate_command_id] = true,
}
sensor.zigbee_message_handler = function(device, message)
  local address = message.address_header
  if address.profile.value ~= 0x0104 or address.cluster.value ~= 0xEF00
      or address.src_endpoint.value ~= 1 then return end
  local header = message.body and message.body.zcl_header
  if not header or not reports[header.cmd.value] then return end
  -- Server-to-client, cluster specific, no manufacturer header. Either default
  -- response setting is valid. Reject global commands sharing a command number.
  local control = header.frame_ctrl.value
  if control ~= 0x09 and control ~= 0x19 then return end
  local frame = tuya.parse_datapoint_report(message)
  if not frame or frame.endpoint ~= 1 then return end
  for _, datapoint in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, datapoint, sensor, {
      frame = frame, endpoint = frame.endpoint,
    })
  end
end

register(sensor, {
  family.create_fingerprint("_TZE28C1000000_ntqql63p", "TS0601"),
})

return { id = "ef00.presence.girier_ntqql63p", registrations = definitions, }
