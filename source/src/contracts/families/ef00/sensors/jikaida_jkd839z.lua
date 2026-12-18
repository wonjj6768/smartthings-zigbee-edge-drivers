-- Jikaida JKD-839Z, ZHC 3602110 src/devices/tuya.ts:5399-5413.
local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"
local capabilities = require "st.capabilities"

local definitions, register = family.definition_registry()
local carriers = { [0x01] = true, [0x02] = true, [0x05] = true, [0x06] = true, [0x0A] = true }
local self_test = { [0] = "checking", [1] = "success", [2] = "failure", [3] = "others" }
local silence = { ["\0"] = "OFF", ["\1"] = "ON" }
local native_build = "jkd839_native_sw_build"
local persist = { persist = true }

local function scalar(field)
  if type(field) == "table" then return field.value end
  return field
end

-- The upstream firmware query is conditional on a native Basic.SWBuildID.
-- Observe successful Basic records only. Never probe an extra Basic attribute.
local function observe_basic(device, body)
  for _, record in ipairs(body.attr_records or {}) do
    if not record.status or scalar(record.status) == 0 then
      local id, kind, value = scalar(record.attr_id), scalar(record.data_type), scalar(record.data)
      if id == 0x4000 and kind == 0x42 and type(value) == "string" then
        device:set_field(native_build, value ~= "" and value or nil, persist)
      elseif id == 1 and kind == 0x20 and type(value) == "number" then
        device:set_field("jkd839_app_version", value, persist)
      end
    end
  end
end

local function version(value)
  return string.format("%d.%d.%d", value >> 6, (value >> 4) & 3, value & 15)
end

-- Common EF00 mappings receive a parsed frame without the APS address and ZCL flags.
-- Carry only this dispatch's validated envelope across the two synchronous callbacks.
local verified = setmetatable({}, { __mode = "k" })
local function inspect_message(device, message)
  verified[device] = nil
  if device:get_manufacturer() ~= "_TZE204_mqij5jas" or device:get_model() ~= "TS0601" then return end
  local address = message.address_header
  local header = message.body and message.body.zcl_header
  local body = message.body and message.body.zcl_body
  if not address or not header or not body then return end
  if address.profile.value ~= 0x0104
      or address.src_endpoint.value ~= 1 or address.dest_endpoint.value ~= 1 then return end
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if not peer or address.src_addr.value ~= peer then return end
  local control = header.frame_ctrl
  if not control:is_direction_set() or control:is_mfg_specific_set() then return end
  local command, payload = header.cmd.value, body.body_bytes
  if address.cluster.value == 0 and control:get_frame_type() == 0 and (command == 1 or command == 0x0A) then
    return observe_basic(device, body)
  end
  if address.cluster.value ~= 0xEF00 or control:get_frame_type() ~= 1 or type(payload) ~= "string" then return end
  if carriers[command] then
    verified[device] = { command = command, payload = payload }
  elseif command == 0x11 and #payload == 3 and not device:get_field(native_build) then
    local app, mcu = device:get_field("jkd839_app_version"), payload:byte(3)
    if app and app > 0 and mcu > 0 then
      device:set_field("jkd839_module_versions", { zigbee = version(app), mcu = version(mcu) }, persist)
    end
  elseif command == 0x25 and #payload == 2 then
    -- Request is payloadSize only. Response is UINT16_LE(1) followed by UINT8(1).
    tuya.send_connection_status(device)
  end
end

local function receive(kind, width, convert)
  return function(_, device, info, context)
    local current, frame = verified[device], context and context.frame
    if not current or not frame or current.payload ~= frame.payload or current.command ~= frame.command_id
        or frame.endpoint ~= 1 or not info or info.datatype ~= kind or info.length ~= width then return nil end
    -- ZHC assigns one result per property. Only the final occurrence can provide that value.
    for i = #frame.datapoints, 1, -1 do
      local record = frame.datapoints[i]
      if record.dp == info.dp then
        if record == info then return convert(info) end
        return nil
      end
    end
  end
end

-- The common dispatcher already handles 01/02/05/06. Keep 0A local to this preset.
local function receive_alt(message, device)
  local current = verified[device]
  if not current or current.command ~= 0x0A then return nil end
  local frame = tuya.parse_datapoint_report(message)
  if not frame then return nil end
  for _, item in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, item, definitions[1].datapoints, {
      frame = frame, endpoint = frame.endpoint,
    })
  end
  return nil
end

local function emit_custom(id, attribute)
  return function(device, value)
    local capability = capabilities.get_capability_definition("concertmirror08464." .. id, 1)
    device:emit_event(capability[attribute](value))
  end
end

-- The common packet-id helpers write big-endian words. The ZHC command seq
-- is UINT16_LE (01 00 for SET, 02 00 for MCU). DP lengths remain big-endian.
local function configure(_, device)
  tuya.send_magic_packet(device)
  tuya.send_state_request(device)
  if not device:get_field(native_build) then tuya.send_mcu_version_request(device, 0x0200) end
end

register({
  profile = "sensors-jikaida-jkd839z",
  zigbee_message_handler = inspect_message,
  configure = configure, magic_packet = false, query_on_configure = false,
  mcu_version_request_on_configure = false, query_on_announce = true,
  initial_custom_state_query = false, refresh_state_query = true,
  auto_connection_status = false, time_start = "off", auto_time = false,
  zcl_configure = false,
  zcl_clusters = {
    zcl.cluster_attribute(0xEF00, nil, {
      name = "jkd839_report_alt", endpoint = 1, command_id = 0x0A, read_only = true,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      command_extractor = receive_alt,
    }),
  },
  capability_commands = {
    { capability_id = "concertmirror08464.jkd839Silence", command_name = "setSilence",
      argument_name = "silence", mapping_name = "jkd839_silence" },
  },
  datapoints = {
    tuya.dp_enum(1, {
      name = "gas", endpoint = 1, read_only = true,
      from_device = receive(tuya.DP_TYPE_ENUM, 1, function(info)
        return info.int_value == 0 and "detected" or "clear"
      end),
      emit = function(device, value) device:emit_event(capabilities.gasDetector.gas(value)) end,
    }),
    tuya.dp_numeric(2, {
      name = "jkd839_gas_value", endpoint = 1, read_only = true, signed = true,
      from_device = receive(tuya.DP_TYPE_VALUE, 4, function(info) return info.signed_value end),
      emit = emit_custom("jkd839GasValue", "gasValue"),
    }),
    tuya.dp_enum(9, {
      name = "jkd839_self_test_result", endpoint = 1, read_only = true,
      from_device = receive(tuya.DP_TYPE_ENUM, 1, function(info) return self_test[info.int_value] end),
      emit = emit_custom("jkd839SelfTestResult", "selfTestResult"),
    }),
    tuya.dp_binary(16, {
      name = "jkd839_silence", endpoint = 1, command_id = 0x00, transaction = 0x0100,
      suppress_optimistic_state = true,
      from_device = receive(tuya.DP_TYPE_BOOL, 1, function(info) return silence[info.value_bytes] end),
      skip = function(_, value) return value ~= "ON" and value ~= "OFF" end,
      to_device = function(value)
        if value == "ON" then return true end
        if value == "OFF" then return false end
      end,
      emit = emit_custom("jkd839Silence", "silence"),
    }),
  },
}, {
  family.create_fingerprint("_TZE204_mqij5jas", "TS0601"),
})

return { id = "ef00.sensors.jikaida_jkd839z", registrations = definitions, }
