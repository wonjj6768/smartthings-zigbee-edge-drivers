-- HomyCloud EPT-A30Z/GY-PL. Complete homycloud.ts:9-126 at ZHC 3602110.
local tuya = require "protocol.tuya"
local family = require "contracts.helpers.family"
local codec = require "contracts.helpers.homycloud_ept_codec"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local constants = require "st.zigbee.constants"
local messages = require "st.zigbee.messages"
local sdk_zcl = require "st.zigbee.zcl"
local data_types = require "st.zigbee.data_types"
local generic_body = require "st.zigbee.generic_body"
local log = require "log"

local definitions, register = family.definition_registry()
local AC_POWER, AC_MODE = "homycloud_ac_power", "homycloud_ac_mode"
local RECENT = "homycloud_rx_sequences"
local function receive(_, device, info, context)
  local value = codec.decode(info.dp, info.datatype, info.value_bytes)
  if value == nil then return nil end
  if info.dp ~= 1 and info.dp ~= 4 then return value end
  local key = info.dp == 1 and AC_POWER or AC_MODE
  device:set_field(key, value, { persist = true })
  -- A report may contain both fragments in either order. Publish just the
  -- final observed combination, never a transient mix with the preceding frame.
  if context and context.defer_ac then return nil end
  return codec.observed_mode(device:get_field(AC_POWER), device:get_field(AC_MODE))
end

local function transmit(value, _, item)
  return codec.encode(item.dp, value)
end

local function report_header(message)
  local address = message.address_header
  if address.profile.value ~= 0x0104 or address.cluster.value ~= 0xEF00 then return nil end
  local header = message.body and message.body.zcl_header
  if not header then return nil end
  local control = header.frame_ctrl.value
  if control == 0x09 or control == 0x19 then return header end
end

-- tuyaBase sends service responses to msg.endpoint. Datapoints are EP1 only.
local function service_reply(device, message, command, payload)
  local header = sdk_zcl.ZclHeader({ cmd = data_types.ZCLCommandId(command) })
  header.frame_ctrl:set_cluster_specific()
  header.frame_ctrl:set_disable_default_response()
  device:send(messages.ZigbeeMessageTx({
    address_header = messages.AddressHeader(constants.HUB.ADDR, constants.HUB.ENDPOINT,
      device:get_short_address(), message.address_header.src_endpoint.value, constants.HA_PROFILE_ID, 0xEF00),
    body = sdk_zcl.ZclMessageBody({ zcl_header = header, zcl_body = generic_body.GenericBody(payload) }),
  }))
  return true
end

local function time_reply(device, message)
  local header = report_header(message)
  if not header or header.cmd.value ~= 0x24 then return false end
  local now = os.time()
  local utc = os.date("!*t", now)
  utc.isdst = os.date("*t", now).isdst
  local offset = os.difftime(now, os.time(utc))
  return service_reply(device, message, 0x24, string.pack("<I2>I4I4", 8, now, now + offset))
end

local function start(device)
  local function climate(component, modes, speeds)
    local target = { id = component }
    local hidden = { visibility = { displayed = false } }
    if modes then
      device:emit_component_event(target, capabilities.thermostatMode.supportedThermostatModes(modes, hidden))
      device:emit_component_event(target, capabilities.thermostatHeatingSetpoint.heatingSetpointRange({
        value = { minimum = 16, maximum = 32, step = 0.5 }, unit = "C",
      }))
    end
    if speeds then
      device:emit_component_event(target, capabilities.fanMode.supportedFanModes(speeds, hidden))
    end
  end
  climate("ac", { "off", "auto", "cool", "heat", "dryair", "fanonly" }, { "low", "medium", "high", "auto" })
  climate("floor", { "off", "heat" })
  climate("freshAir", nil, { "low", "medium", "high" })
end

local function wake(_, value)
  return capabilities["concertmirror08464.homyEptScreenWake"].action({ value = value }, { state_change = true })
end

local thermostat = {
  profile = "thermostats-homycloud-ept",
  package_group = "fcu",
  component_to_endpoint_map = { main = 1, ac = 1, floor = 1, freshAir = 1 },
  endpoint_to_component_map = { [1] = "main" },
  -- Preserve the list for switch, fan_mode and current_heating_setpoint:
  -- build_named_map alone would discard all but one component for each key.
  named_mapping = { named_mappings = { system_mode = codec.mode_writes } },
  runtime_start = start,
  -- The shared transaction encoder is big-endian. Only the Tuya seq
  -- field is ZCL UINT16 LE. Keep the Basic read and one-second interval.
  magic_packet = false,
  mcu_version_request_on_configure = false,
  configure = function(_, device)
    tuya.send_magic_packet(device)
    device.thread:call_with_delay(1, function()
      tuya.send_mcu_version_request(device, 0x0200) -- seq 2 = 02 00
    end)
  end,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  post_switch_state_query = false,
  time_start = "1970",
  time_handler = time_reply,
  force_time_updates = false,
  auto_connection_status = false,
  -- Keep the EF00 queue and lifecycle. Decode reports once in the family hook
  -- with APS, direction, ZCL sequence, endpoint and dataReportAlt available.
  message = { datapoints = false },

  tuya.dp_binary(1, { name = "system_mode", component = "ac", emit = emit.thermostat_mode() }),
  tuya.dp_numeric(2, { name = "current_heating_setpoint", component = "ac", emit = emit.heating_setpoint("C") }),
  tuya.dp_numeric(3, {
    name = "local_temperature", component = "ac", read_only = true, emit = emit.temperature("C"),
    handler = function(device, value)
      device:emit_component_event({ id = "floor" },
        capabilities.temperatureMeasurement.temperature({ value = value, unit = "C" }))
    end,
  }),
  tuya.dp_enum(4, { name = "system_mode", component = "ac", emit = emit.thermostat_mode() }),
  tuya.dp_enum(5, { name = "fan_mode", component = "ac", emit = emit.fan_mode() }),
  tuya.dp_binary(101, { name = "switch", component = "main", emit = emit.switch() }),
  tuya.dp_binary(102, { name = "homy_ept_frost", component = "main", emit = emit.homyEptFrostProtection() }),
  tuya.dp_enum(103, { name = "homy_ept_backlight", component = "main", emit = emit.homyEptBacklightState() }),
  tuya.dp_enum(104, { name = "homy_ept_timeout", component = "main", emit = emit.homyEptBacklightTimeout() }),
  tuya.dp_binary(105, { name = "switch", component = "freshAir", emit = emit.switch() }),
  tuya.dp_enum(106, { name = "fan_mode", component = "freshAir", emit = emit.fan_mode() }),
  tuya.dp_enum(107, { name = "homy_ept_page", component = "main", emit = emit.homyEptDisplayPage() }),
  tuya.dp_binary(108, { name = "system_mode", component = "floor", emit = emit.thermostat_mode() }),
  tuya.dp_numeric(109, { name = "current_heating_setpoint", component = "floor", emit = emit.heating_setpoint("C") }),
  tuya.dp_enum(111, { name = "homy_ept_config", component = "main", emit = emit.homyEptSystemConfig() }),
  -- Enum is the primary test carrier only. The converter validates numeric 1
  -- on each supported numeric carrier. Actual DP210 datatype is still pending.
  tuya.dp_enum(210, { name = "homy_ept_wake", component = "main", read_only = true, emit = wake }),
}

for _, mapping in ipairs(thermostat) do
  mapping.endpoint = 1
  mapping.field = nil -- factory field defaults would collide across components
  mapping.from_device = receive
  if not mapping.read_only then
    mapping.command_id, mapping.transaction = 0, 0x0100 -- seq 1 = 01 00
    mapping.suppress_optimistic_state = true
    mapping.to_device = transmit
  end
end

-- utils.ts:109-159 uses five ZCL sequence numbers per device/endpoint for
-- ten seconds. This family accepts application reports on just one endpoint.
local function duplicate(device, header)
  local seq = header.seqno and header.seqno.value
  if seq == nil then return false end
  local now, recent = os.time(), device:get_field(RECENT) or {}
  for i = #recent, 1, -1 do
    if recent[i].expires <= now then
      table.remove(recent, i)
    elseif recent[i].seq == seq then
      return true
    end
  end
  if #recent >= 5 then table.remove(recent, 1) end
  recent[#recent + 1] = { seq = seq, expires = now + 10 }
  device:set_field(RECENT, recent, { persist = false })
  return false
end

local reports = { [1] = true, [2] = true, [5] = true, [6] = true, [0x0A] = true }
thermostat.zigbee_message_handler = function(device, message)
  local header = report_header(message)
  if not header then return end
  local command = header.cmd.value
  if command == 0x25 then
    if tuya.parse_connection_status(message) then service_reply(device, message, command, "\1\0\1") end
    return
  end
  if not reports[command] or message.address_header.src_endpoint.value ~= 1 then return end
  local frame = tuya.parse_datapoint_report(message)
  if not frame or frame.endpoint ~= 1 then
    log.info("HomyCloud EPT ignored a malformed report")
    return
  end
  if duplicate(device, header) then return end
  local last_ac, last_wake
  for _, info in ipairs(frame.datapoints) do
    if (info.dp == 1 or info.dp == 4 or info.dp == 210)
        and codec.decode(info.dp, info.datatype, info.value_bytes) ~= nil then
      if info.dp == 210 then last_wake = info else last_ac = info end
    end
  end
  for _, info in ipairs(frame.datapoints) do
    if info.dp ~= 210 or info == last_wake then
      tuya.apply_datapoint_mapping(device, info, thermostat, {
        frame = frame, endpoint = frame.endpoint, defer_ac = info ~= last_ac,
      })
    end
  end
end

register(thermostat, {
  family.create_fingerprint("_TZE200_urvgsb2x", "TS0601"),
})

return { id = "ef00.thermostats.homycloud_ept", registrations = definitions, }
