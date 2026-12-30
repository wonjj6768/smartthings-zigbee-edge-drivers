-- Moes ZM7LT3, ZHC 26.141.0 (3602110), moes.ts:60-297 and 3055-3144.
local family = require "contracts.helpers.family"
local ef00 = require "contracts.helpers.ef00"
local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"

local SEGMENT_CLUSTER = 0xED00
local CHUNK_LENGTH = 0x38
local MAX_TRANSFER_LENGTH = 4096
local TRANSFER_FIELD = "_zm7lt3_transfers"
local ALARM_FIELD = "_zm7lt3_alarm_settings"
local NAMESPACE = "concertmirror08464.zm7lt3"
local WRITE_POLICY = { command_id = 0x00, transaction = 0x0100 }
local function publish(device, component, id, attribute, value, unit)
  if device:supports_capability_by_id(id, component) then
    local cap = capabilities.get_capability_definition(id, 1)
    if cap and cap[attribute] then
      device:emit_component_event({ id = component }, cap[attribute]({ value = value, unit = unit }))
    end
  end
end

local function meter_value(dp, id, attribute, unit, divisor)
  return tuya.dp_numeric(dp, {
    read_only = true,
    from_device = function(_, _, info)
      if info.datatype == tuya.DP_TYPE_VALUE and info.length == 4 then
        return info.signed_value / divisor
      end
    end,
    handler = function(device, value)
      publish(device, "main", id, attribute, value, unit)
    end,
  })
end

local function phase_report(dp, index)
  local component = "phase" .. index
  local phase_capability = NAMESPACE .. "Phase" .. index
  return tuya.dp_raw(dp, {
    read_only = true,
    from_device = function(_, _, info)
      local bytes = info.value_bytes
      if info.datatype == tuya.DP_TYPE_RAW and #bytes == 18 and bytes:sub(1, 2) == "\2\15" then
        return bytes
      end
    end,
    handler = function(device, bytes)
      local voltage, current, power, reactive, apparent, factor, flags = string.unpack(">I2I3I3I3I3BB", bytes, 3)
      if flags & 0x01 ~= 0 then current = -current end
      if flags & 0x02 ~= 0 then power = -power end
      if flags & 0x04 ~= 0 then reactive = -reactive end
      publish(device, component, "voltageMeasurement", "voltage", voltage / 10, "V")
      publish(device, component, "currentMeasurement", "current", current / 1000, "A")
      publish(device, component, "powerMeter", "power", power, "W")
      publish(device, component, phase_capability .. "ReactivePower", "reactivePower", reactive, "var")
      publish(device, component, phase_capability .. "ApparentPower", "apparentPower", apparent, "VA")
      publish(device, component, phase_capability .. "PowerFactor", "powerFactor", factor / 100)
    end,
  })
end

local function alarm_status(_, _, info)
  if (info.datatype ~= tuya.DP_TYPE_BITMAP and info.datatype ~= tuya.DP_TYPE_VALUE) or
      info.length < 1 or info.length > 4 then return end
  local bits = info.int_value
  if info.length == 4 and info.signed_value < 0 then return tostring(info.signed_value) end
  if bits == 0 then return "normal" end
  local alarms = {}
  if bits & 0x01 ~= 0 then alarms[#alarms + 1] = "over_current_alarm" end
  if bits & 0x04 ~= 0 then alarms[#alarms + 1] = "over_voltage_alarm" end
  if bits & 0x08 ~= 0 then alarms[#alarms + 1] = "under_voltage_alarm" end
  local unknown = bits & ~0x0D
  if unknown ~= 0 then alarms[#alarms + 1] = string.format("unknown_fault_bits_0x%x", unknown) end
  return table.concat(alarms, ", ")
end

local thresholds = {
  { id = 1, capability = "OverCurrentThreshold", attribute = "overCurrentThreshold", min = 1, max = 63, unit = "A" },
  { id = 3, capability = "OverVoltageThreshold", attribute = "overVoltageThreshold", min = 230, max = 300, unit = "V" },
  { id = 4, capability = "UnderVoltageThreshold", attribute = "underVoltageThreshold", min = 90, max = 190, unit = "V" },
}

local function alarm_settings(_, _, info)
  local bytes = info.value_bytes
  if info.datatype == tuya.DP_TYPE_RAW and #bytes > 0 and #bytes % 4 == 0 then
    return bytes
  end
end

local function report_thresholds(device, bytes)
  local values = {}
  for offset = 1, #bytes, 4 do
    local id, _, value = string.unpack(">BBI2", bytes, offset)
    values[id] = value
  end
  for _, spec in ipairs(thresholds) do
    local value = values[spec.id]
    if value ~= nil then
      publish(device, "main", NAMESPACE .. spec.capability, spec.attribute, value, spec.unit)
    end
  end
end

local datapoints = {
  meter_value(1, NAMESPACE .. "ForwardEnergy", "forwardEnergy", "kWh", 100),
  meter_value(2, NAMESPACE .. "ReverseEnergy", "reverseEnergy", "kWh", 100),
  phase_report(6, 1),
  phase_report(7, 2),
  phase_report(8, 3),
  meter_value(9, "powerMeter", "power", "W", 1),
  tuya.dp_bitmap(10, {
    read_only = true, from_device = alarm_status,
    handler = function(device, value)
      publish(device, "main", NAMESPACE .. "AlarmStatus", "alarmStatus", value)
    end,
  }),
  tuya.dp_raw(17, {
    read_only = true, field = ALARM_FIELD, from_device = alarm_settings, handler = report_thresholds,
  }),
  meter_value(47, NAMESPACE .. "ReactivePower", "reactivePower", "var", 1),
  meter_value(48, NAMESPACE .. "ApparentPower", "apparentPower", "VA", 1),
  meter_value(49, NAMESPACE .. "AcFrequency", "acFrequency", "Hz", 100),
  meter_value(51, NAMESPACE .. "CombinedEnergy", "combinedEnergy", "kWh", 100),
  meter_value(53, NAMESPACE .. "PowerFactor", "powerFactor", nil, 100),
}

local capability_commands, named_mappings = {}, {}
local function threshold_writer(spec)
  return function(device, value)
    local raw = device:get_field(ALARM_FIELD)
    if raw == nil or type(value) ~= "number" or value % 1 ~= 0 or value < spec.min or value > spec.max then return end
    local record
    for offset = 1, #raw, 4 do
      if raw:byte(offset) == spec.id then
        if record then return end
        record = offset
      end
    end
    if record then
      -- Keep record order, enable bytes and unrelated records as received.
      return {
        dp = 17, datatype = tuya.DP_TYPE_RAW,
        value = raw:sub(1, record + 1) .. string.pack(">I2", value) .. raw:sub(record + 4),
        command_id = WRITE_POLICY.command_id, transaction = WRITE_POLICY.transaction,
      }
    end
  end
end

for _, spec in ipairs(thresholds) do
  capability_commands[#capability_commands + 1] = {
    capability_id = NAMESPACE .. spec.capability,
    command_name = "set" .. spec.capability, argument_name = spec.attribute, mapping_name = spec.attribute,
  }
  named_mappings[spec.attribute] = threshold_writer(spec)
end

local function press_command(suffix, name, mapping, value)
  capability_commands[#capability_commands + 1] = {
    capability_id = NAMESPACE .. suffix, command_name = "press", mapping_name = name, value = value,
  }
  named_mappings[name] = mapping
end

press_command("ClearEnergy", "clearEnergy",
  tuya.dp_binary(20, { name = "clearEnergy", write_only = true, send_policy = WRITE_POLICY }), true)
press_command("RefreshMeasurements", "refreshMeasurements",
  tuya.dp_enum(44, { name = "refreshMeasurements", write_only = true, send_policy = WRITE_POLICY }), 1)

local function segment_reply(device, endpoint, command, payload)
  zcl.send_raw_cluster_command(device, SEGMENT_CLUSTER, command, payload, endpoint, nil, nil, true)
end

local function payload(message, from_server)
  local header = message.body.zcl_header
  local control = header.frame_ctrl
  if control:is_mfg_specific_set() or not control:is_cluster_specific_set() or
      control:is_direction_set() ~= from_server then return end
  local body = message.body.zcl_body
  return body and body.body_bytes, message.address_header.src_endpoint.value
end

local function apply_report(device, packed, endpoint)
  if #packed <= 2 then return end
  local rows = tuya.parse_datapoints(packed, 3)
  if rows == nil then return end
  local frame = { command_id = 0x02, endpoint = endpoint, datapoints = rows }
  for _, row in ipairs(rows) do
    row.endpoint = endpoint
    tuya.apply_datapoint_mapping(device, row, datapoints, { frame = frame, endpoint = endpoint })
  end
end

local function start_transfer(message, device)
  local bytes, endpoint = payload(message, false)
  if bytes == nil or #bytes ~= 16 then return end
  local seq, length, _, cluster, _, command = string.unpack("<I2I4I4I2BB", bytes)
  if cluster ~= 0xEF00 or command ~= 0x02 or length < 2 or length > MAX_TRANSFER_LENGTH then return end

  local transfers = device:get_field(TRANSFER_FIELD) or {}
  device:set_field(TRANSFER_FIELD, transfers, { persist = false })
  local now = os.time()
  for key, transfer in pairs(transfers) do
    if now - transfer.started > 60 then transfers[key] = nil end
  end
  transfers[endpoint * 0x10000 + seq] = { length = length, position = 0, parts = {}, started = now }
  segment_reply(device, endpoint, 0x01, "\0" .. bytes)
  segment_reply(device, endpoint, 0x02, string.pack("<I2I4B", seq, 0, CHUNK_LENGTH))
end

local function accept_fragment(message, device)
  local bytes, endpoint = payload(message, true)
  local transfers = device:get_field(TRANSFER_FIELD)
  if transfers == nil or bytes == nil or #bytes < 9 then return end
  local seq, position, length = string.unpack("<I2I4B", bytes, 2)
  local key = endpoint * 0x10000 + seq
  local transfer = transfers[key]
  if transfer == nil or position < transfer.position then return end

  local crc = 0
  for index = 9, #bytes - 1 do crc = (crc + bytes:byte(index)) & 0xFF end
  if position ~= transfer.position or length == 0 or length + 9 ~= #bytes or
      position + length > transfer.length or crc ~= bytes:byte(-1) then
    transfers[key] = nil
    return
  end

  transfer.parts[#transfer.parts + 1] = bytes:sub(9, -2)
  transfer.position = position + length
  if transfer.position < transfer.length then
    segment_reply(device, endpoint, 0x02, string.pack("<I2I4B", seq, transfer.position, CHUNK_LENGTH))
    return
  end

  transfers[key] = nil
  segment_reply(device, endpoint, 0x04, string.pack("<BI2I2", 0, seq, 0))
  apply_report(device, table.concat(transfer.parts), endpoint)
end

local function finish_transfer(message, device)
  local bytes, endpoint = payload(message, true)
  local transfers = device:get_field(TRANSFER_FIELD)
  if transfers and bytes and #bytes == 4 then
    transfers[endpoint * 0x10000 + string.unpack("<I2", bytes)] = nil
  end
end

local function receive_report_alt(message, device)
  local bytes, endpoint = payload(message, true)
  if bytes then apply_report(device, bytes, endpoint) end
end

local function command_mapping(cluster, command, extractor)
  return zcl.cluster_attribute(cluster, nil, {
    command_id = command, command_extractor = extractor, read_only = true,
    configure_reporting = false, read_on_configure = false, read_on_refresh = false,
  })
end

local registrations, register = family.definition_registry()
register({
  profile = "meters-moes-zm7lt3",
  magic_packet = false, -- The candidate owns the configure sequence and its MCU byte order.
  configure = function(_, device)
    tuya.send_magic_packet(device)
    tuya.send_state_request(device)
    tuya.send_mcu_version_request(device, 0x0200) -- UINT16LE seq 2 through the BE sender.
  end,
  runtime_start = function(device, preset)
    preset:start_query_timer(device, 60)
  end,
  auto_time = false,
  time_start = "off",
  auto_connection_status = true,
  initial_custom_state_query = false,
  datapoints = datapoints,
  named_mappings = named_mappings,
  capability_commands = capability_commands,
  zcl_configure = false,
  zcl_clusters = {
    command_mapping(SEGMENT_CLUSTER, 0x00, start_transfer),
    command_mapping(SEGMENT_CLUSTER, 0x03, accept_fragment),
    command_mapping(SEGMENT_CLUSTER, 0x05, finish_transfer),
    command_mapping(0xEF00, 0x0A, receive_report_alt),
  },
}, ef00.ts0601_fingerprints({ "_TZE284_cf4b5ktf", "_TZE28C1000000_cf4b5ktf" }))

return {
  id = "ef00.din_rail.moes_zm7lt3",
  registrations = registrations,
}
