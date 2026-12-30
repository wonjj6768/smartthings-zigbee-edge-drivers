-- Xenon Smart X7633 / Zorro Alert JT-ZL2010Z, ZHC 3602110 src/devices/tuya.ts:5357-5396.
local capabilities = require "st.capabilities"
local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"

local definitions, register = family.definition_registry()
local manufacturer = "_TZE204_0corc0ph"
local model = "TS0601"
local namespace = "concertmirror08464."
local native_build_field = "x7633_native_sw_build"
local fault_flags = {
  { "Fault", "fault", 0x01 },
  { "SeriousFault", "seriousFault", 0x02 },
  { "SensorFault", "sensorFault", 0x04 },
  { "ProbeFault", "probeFault", 0x08 },
  { "PowerFault", "powerFault", 0x10 },
}

local function state_event(suffix, attribute, active)
  local capability = capabilities.get_capability_definition(namespace .. "x7633" .. suffix, 1)
  return capability[attribute](active and "on" or "off")
end

local function boolean_report(_, _, info)
  if info.datatype == tuya.DP_TYPE_BOOL and info.length == 1 then
    return info.int_value == 1
  end
end

local function basic_value(field)
  if type(field) == "table" then return field.value end
  return field
end

local function observe_native_build(device, message)
  local address = message.address_header
  local header = message.body and message.body.zcl_header
  local body = message.body and message.body.zcl_body
  if not address or not header or not body or address.cluster.value ~= 0x0000 or
      address.src_endpoint.value ~= 1 or header.frame_ctrl:get_frame_type() ~= 0 then return end
  local command = header.cmd.value
  if command ~= 0x01 and command ~= 0x0A then return end
  for _, record in ipairs(body.attr_records or {}) do
    if basic_value(record.attr_id) == 0x4000 and basic_value(record.data_type) == 0x42 and
        (not record.status or basic_value(record.status) == 0) then
      local value = basic_value(record.data)
      if type(value) == "string" then
        device:set_field(native_build_field, value ~= "" and value or nil, { persist = true })
      end
    end
  end
end

local function configure(_, device)
  tuya.send_magic_packet(device)
  if not device:get_field(native_build_field) then
    -- The common sender packs big endian. ZHC seq 0x0002 is UINT16_LE.
    tuya.send_mcu_version_request(device, 0x0200)
  end
end

local function receive_report_alt(message, device)
  if device:get_manufacturer() ~= manufacturer or device:get_model() ~= model then return end
  local address = message.address_header
  local header = message.body and message.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if not address or not header or not peer or address.src_addr.value ~= peer or
      address.profile.value ~= 0x0104 or address.cluster.value ~= 0xEF00 or
      address.src_endpoint.value ~= 1 or header.cmd.value ~= 0x0A or
      header.frame_ctrl:get_frame_type() ~= 1 or not header.frame_ctrl:is_direction_set() or
      header.frame_ctrl:is_mfg_specific_set() then return end
  local frame = tuya.parse_datapoint_report(message)
  if not frame then return end
  for _, item in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, item, definitions[1].datapoints, {
      frame = frame, endpoint = frame.endpoint,
    })
  end
end

register({
  profile = "safety-xenon-x7633",
  configure = configure,
  zigbee_message_handler = observe_native_build,
  magic_packet = false,
  mcu_version_request_on_configure = false,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  time_start = "off",
  zcl_configure = false,
  zcl_clusters = {
    zcl.cluster_attribute(0xEF00, nil, {
      name = "x7633_report_alt", endpoint = 1, command_id = 0x0A, read_only = true,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      command_extractor = receive_report_alt,
    }),
  },
  datapoints = {
    tuya.dp_enum(1, {
      name = "gas", endpoint = 1, read_only = true,
      from_device = function(_, _, info)
        if info.datatype == tuya.DP_TYPE_ENUM and info.length == 1 then
          return info.int_value == 0 and "detected" or "clear"
        end
      end,
      emit = function(_, value) return capabilities.gasDetector.gas(value) end,
    }),
    tuya.dp_binary(10, {
      name = "x7633_preheat", endpoint = 1, read_only = true,
      from_device = boolean_report,
      emit = function(_, value) return state_event("Preheat", "preheat", value) end,
    }),
    tuya.dp_bitmap(11, {
      name = "x7633_fault_bitmap", endpoint = 1, read_only = true,
      from_device = function(_, _, info)
        if info.datatype == tuya.DP_TYPE_BITMAP and info.length > 0 and info.length <= 4 then
          return info.int_value
        end
      end,
      emit = function(_, value)
        local events = { state_event("FaultAlarm", "faultAlarm", value ~= 0) }
        for _, flag in ipairs(fault_flags) do
          events[#events + 1] = state_event(flag[1], flag[2], (value & flag[3]) ~= 0)
        end
        return events
      end,
    }),
    tuya.dp_binary(12, {
      name = "x7633_end_of_life", endpoint = 1, read_only = true,
      from_device = boolean_report,
      emit = function(_, value) return state_event("EndOfLife", "endOfLife", not value) end,
    }),
  },
}, {
  family.create_fingerprint(manufacturer, model),
})

return { id = "ef00.safety.xenon_x7633", registrations = definitions, }
