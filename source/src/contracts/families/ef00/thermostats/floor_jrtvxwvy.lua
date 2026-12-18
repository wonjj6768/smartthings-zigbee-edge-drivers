-- ZHC 26.141.0 / 3602110c7ac87dcf74a3b5091403547c3434f935
-- src/devices/tuya.ts:23500-23530: complete definition; no white-label/conditional selectors.
local tuya = require "protocol.tuya"
local zcl_contract = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local helpers = require "contracts.helpers.family"
local thermostat_metadata = require "contracts.helpers.ef00_thermostat_metadata"
local messages = require "st.zigbee.messages"
local sdk_zcl = require "st.zigbee.zcl"
local data_types = require "st.zigbee.data_types"
local generic_body = require "st.zigbee.generic_body"
local constants = require "st.zigbee.constants"

local definitions, register = helpers.definition_registry()
local converter = tuya.converter

local function bounded(value, minimum, maximum, step)
  if type(value) ~= "number" or value ~= value or value < minimum or value > maximum then return nil end
  if math.abs((value - minimum) / step - math.floor((value - minimum) / step + 0.5)) > 0.000001 then
    return nil
  end
  return value
end

local function calibration_from(value)
  if type(value) ~= "number" then return nil end
  if value >= 0x80000000 then value = value - 0x100000000 end
  return bounded(value, -9, 9, 1)
end

local function time_reply(device, message)
  local endpoint = message.address_header.src_endpoint.value
  local now = os.time()
  local utc = os.date("!*t", now)
  utc.isdst = false
  local zone = os.difftime(now, os.time(utc))
  local header = sdk_zcl.ZclHeader({ cmd = data_types.ZCLCommandId(0x24) })
  header.frame_ctrl:set_cluster_specific()
  header.frame_ctrl:set_disable_default_response()
  device:send(messages.ZigbeeMessageTx({
    address_header = messages.AddressHeader(constants.HUB.ADDR, constants.HUB.ENDPOINT,
      device:get_short_address(), endpoint, constants.HA_PROFILE_ID, 0xEF00),
    body = sdk_zcl.ZclMessageBody({ zcl_header = header, zcl_body = generic_body.GenericBody(
      string.pack("<I2", 8) .. string.pack(">I4I4", now - 946684800, now + zone - 946684800)) }),
  }))
  return true
end

local floor = {
  profile = "thermostats-floor-jrtvxwvy",
  magic_packet = true,
  named_datapoints = true,
  mcu_version_request_on_configure = true,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  time_start = "2000",
  time_handler = time_reply,
  force_time_updates = false,
  tuya.dp_binary(1, {
    name = "system_mode", endpoint = 1, suppress_optimistic_state = true,
    converter = converter.lookup_from_to({ off = false, heat = true }),
    emit = emit.thermostat_mode(),
  }),
  tuya.dp_enum(2, {
    name = "floor_jrt_preset", endpoint = 1, suppress_optimistic_state = true,
    converter = converter.lookup_from_to({ manual = 0, program = 1 }),
    emit = emit.floorJrtPreset(),
  }),
  tuya.dp_enum(3, {
    name = "running_state", endpoint = 1, read_only = true,
    converter = converter.from_only(function(value) return ({ [0] = "idle", [1] = "heating" })[value] end),
    emit = emit.thermostat_operating_state(),
  }),
  tuya.dp_numeric(16, {
    name = "current_heating_setpoint", endpoint = 1, suppress_optimistic_state = true,
    from_device = function(value)
      if type(value) ~= "number" then return nil end
      return bounded(value / 10, 5, 45, 0.5)
    end,
    to_device = function(value)
      local checked = bounded(value, 5, 45, 0.5)
      return checked and math.floor(checked * 10 + 0.5) or nil
    end,
    emit = emit.heating_setpoint("C"),
  }),
  tuya.dp_numeric(24, {
    name = "local_temperature", endpoint = 1, read_only = true,
    converter = converter.divide_by_pair(10), emit = emit.temperature("C"),
  }),
  tuya.dp_numeric(27, {
    name = "floor_jrt_calibration", endpoint = 1, signed = true, suppress_optimistic_state = true,
    from_device = calibration_from,
    to_device = function(value) return bounded(value, -9, 9, 1) end,
    emit = emit.floorJrtCalibration(),
  }),
  tuya.dp_binary(40, {
    name = "floor_jrt_child_lock", endpoint = 1, suppress_optimistic_state = true,
    converter = converter.lookup_from_to({ lock = true, unlock = false }),
    emit = emit.floorJrtChildLock(),
  }),
  tuya.dp_enum(43, {
    name = "floor_jrt_sensor", endpoint = 1, suppress_optimistic_state = true,
    converter = converter.lookup_from_to({ internal = 0, external = 1, both = 2 }),
    emit = emit.floorJrtSensor(),
  }),
  -- Use the family command path so fractional/out-of-range calibration input is
  -- rejected by this exact contract instead of the common UI numeric normalizer.
  capability_commands = {
    {
      capability_id = "concertmirror08464.floorJrtCalibration", command_name = "setCalibration",
      argument_name = "calibration", mapping_name = "floor_jrt_calibration",
    },
  },
}

-- Full Source Tuya RX dispatch selects by DP/endpoint. Keep this exact family's
-- scalar datatype/width contract at its own converter boundary as well.
for _, mapping in ipairs(floor) do
  local receive = mapping.from_device or (mapping.converter and mapping.converter.from)
  local datatype = mapping.datatype
  mapping.from_device = function(value, device, info, context)
    if info.datatype ~= datatype or info.length ~= (datatype == tuya.DP_TYPE_VALUE and 4 or 1) then
      return nil
    end
    if datatype == tuya.DP_TYPE_BOOL and info.value_bytes ~= "\0" and info.value_bytes ~= "\1" then
      return nil
    end
    return receive and receive(value, device, info, context) or nil
  end
end

-- dataReportAlt is in the pinned Tuya DP converter but absent from the shared
-- EF00 dispatcher. A per-preset mapped command composes with other families'
-- explicit handlers instead of overwriting their shared command registration.
floor.zcl_configure = false
floor.zcl_clusters = {
  zcl_contract.cluster_attribute(0xEF00, nil, {
    command_id = 0x0A, endpoint = 1, read_only = true,
    command_extractor = function(message, device)
      if device:get_manufacturer() ~= "_TZE204_jrtvxwvy" or device:get_model() ~= "TS0601" then
        return nil
      end
      local frame = tuya.parse_datapoint_report(message)
      if frame == nil then return nil end
      for _, datapoint in ipairs(frame.datapoints) do
        tuya.apply_datapoint_mapping(device, datapoint, floor, {
          frame = frame, endpoint = datapoint.endpoint or frame.endpoint,
        })
      end
      return nil
    end,
  }),
}

thermostat_metadata.attach(floor, { "off", "heat" }, 5, 45, 0.5)
local start_metadata = floor.runtime_start
floor.runtime_start = function(device)
  start_metadata(device)
  device:emit_component_event({ id = "main" },
    capabilities.thermostatOperatingState.supportedThermostatOperatingStates({ "idle", "heating" }))
end

register(floor, {
  helpers.create_fingerprint("_TZE204_jrtvxwvy", "TS0601"),
})

return { id = "ef00.thermostats.floor_jrtvxwvy", registrations = definitions, }
