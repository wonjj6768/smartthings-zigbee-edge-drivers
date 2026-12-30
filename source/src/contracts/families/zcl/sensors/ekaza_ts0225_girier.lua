local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local data_types = require "st.zigbee.data_types"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"

local registrations, register = family.definition_registry()

local function presence_delay(value, _, dp)
  if dp.datatype == tuya.DP_TYPE_VALUE and dp.length == 4 and value >= 1 and value <= 300 then
    return value
  end
end

local function raw_illuminance(value, _, dp)
  -- The pinned converter exposes the decoded number without a unit or scaling.
  if dp.datatype == tuya.DP_TYPE_VALUE and dp.length == 4 then
    return value
  end
end

register({
  profile = "safety-presence-ekaza-ts0225-girier",
  magic_packet = true,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  time_start = "off",
  datapoints = {
    tuya.dp_numeric(101, {
      name = "girier_ts0225_presence_delay",
      endpoint = 1,
      command_id = tuya.SEND_DATA,
      transaction = 0x0100, -- ZHC sendData sequence 1 serialized as little-endian bytes.
      field = false,
      suppress_optimistic_state = true,
      from_device = presence_delay,
      emit = emit.girierTs0225PresenceDelay and emit.girierTs0225PresenceDelay(),
    }),
    tuya.dp_numeric(104, {
      name = "girier_ts0225_illuminance_raw",
      endpoint = 1,
      read_only = true,
      field = false,
      from_device = raw_illuminance,
      emit = emit.girierTs0225IlluminanceRaw and emit.girierTs0225IlluminanceRaw(),
    }),
  },
  zcl_clusters = {
    zcl.motion({
      name = "girier_ts0225_presence",
      endpoint = 1,
      read_only = true,
      configure_reporting = false,
      emit = emit.presence(),
    }),
    zcl.cluster_attribute(0xE002, 0xE00B, {
      name = "girier_ts0225_detection_distance",
      endpoint = 1,
      data_type = data_types.Uint16,
      write_type = data_types.Uint16,
      read_on_configure = true,
      suppress_optimistic_state = true,
      from_device = function(value, _, context)
        if context.typed_value.ID == data_types.Uint16.ID and value >= 1 and value <= 6 then
          return value
        end
      end,
      emit = emit.girierTs0225DetectionDistance and emit.girierTs0225DetectionDistance(),
    }),
  },
}, {
  family.create_fingerprint("_TZ3210_eep3fewj", "TS0225"),
  family.create_fingerprint("_TZ3210_ekjc2rzh", "TS0225"),
})

return {
  id = "zcl.sensors.ekaza_ts0225_girier",
  registrations = registrations,
}
