local device_helpers = require "contracts.helpers.family"
local device_management = require "st.zigbee.device_management"
local log = require "log"
local tuya = require "protocol.tuya"

local garage_door_opener = require "contracts.families.ef00.garage_door_opener"
local garage_door_opener_countdown = require "contracts.families.ef00.garage_door_opener_countdown"

local device_definitions, register_device_definition = device_helpers.definition_registry()

local BASIC_CLUSTER, BIND_RESPONSE, ENDPOINT = 0x0000, 0x8021, 1
local BIND_PENDING = "ts0603_garage_bind_pending"
local REPORT_HISTORY = "ts0603_garage_report_history"
local APP_VERSION = "ts0603_garage_app_version"
local MCU_VERSION = "ts0603_garage_mcu_version"
local NATIVE_BUILD = "ts0603_garage_native_build"
local FIRMWARE = "ts0603_garage_firmware"
local REPORT_CARRIERS = { [0x01] = true, [0x02] = true, [0x05] = true, [0x06] = true, [0x0A] = true }
local datapoints = garage_door_opener.definition.datapoints

local function configure_ts0603(driver, device)
  local environment = driver.environment_info
  local hub_eui = environment and environment.hub_zigbee_eui
  if type(hub_eui) ~= "string" or #hub_eui ~= 8 then
    log.warn("TS0603 garage Basic bind requires the hub Zigbee EUI")
    return
  end

  local now = os.time()
  if (device:get_field(BIND_PENDING) or 0) > now then return end
  device:set_field(BIND_PENDING, now + 10, { persist = false })
  device:send(device_management.build_bind_request(device, BASIC_CLUSTER, hub_eui, ENDPOINT))
end

local function handle_bind_response(device, body)
  local response = body and body.zdo_body
  local status = response and response.status and response.status.value
  if status == nil or (device:get_field(BIND_PENDING) or 0) <= os.time() then return end

  -- The hub assigns the ZDO sequence. This preset sends only one bind at a time.
  device:set_field(BIND_PENDING, nil)
  if status == 0 then
    tuya.send_magic_packet(device)
  else
    log.warn(string.format("TS0603 garage Basic bind failed with status 0x%02X", status))
  end
end

local function persist_value(device, field, value)
  if device:get_field(field) ~= value then
    device:set_field(field, value, { persist = true })
  end
end

local function update_firmware(device)
  local native = device:get_field(NATIVE_BUILD) or (device.data and device.data.firmwareFullVersion)
  if type(native) == "string" and native ~= "" then
    persist_value(device, FIRMWARE, native)
    return
  end

  local app = device:get_field(APP_VERSION)
  if app == nil then return end
  local zigbee_version = string.format("%d.%d.%d", app >> 6, (app >> 4) & 3, app & 15)
  local mcu = device:get_field(MCU_VERSION)
  local firmware = zigbee_version
  if mcu then firmware = "Zigbee module: " .. zigbee_version .. ", MCU module: " .. mcu end
  persist_value(device, FIRMWARE, firmware)
end

local function handle_basic(device, body)
  for _, record in ipairs(body.attr_records or {}) do
    if (record.status == nil or record.status.value == 0) and record.data then
      local attr, value = record.attr_id.value, record.data.value
      if attr == 0x0001 and record.data_type.value == 0x20 and value > 0 then
        persist_value(device, APP_VERSION, value)
      elseif attr == 0x4000 and record.data_type.value == 0x42 and value ~= "" then
        persist_value(device, NATIVE_BUILD, value)
      end
    end
  end
  update_firmware(device)
end

local function duplicate_report(device, tsn)
  if tsn == nil then return false end
  local now = os.time()
  local recent = device:get_field(REPORT_HISTORY) or {}
  for index = #recent, 1, -1 do
    local entry = recent[index]
    if entry.expires <= now then
      table.remove(recent, index)
    elseif entry.tsn == tsn then
      return true
    end
  end
  if #recent == 5 then table.remove(recent, 1) end
  recent[#recent + 1] = { tsn = tsn, expires = now + 10 }
  device:set_field(REPORT_HISTORY, recent, { persist = false })
  return false
end

local function handle_report(device, message, tsn)
  local packet = tuya.parse_datapoint_report(message)
  if not packet or duplicate_report(device, tsn) then return end

  -- Match the last DP3 in the packet and only emit a valid Boolean contact.
  for index = #packet.datapoints, 1, -1 do
    local info = packet.datapoints[index]
    if info.dp == 3 then
      if info.datatype == tuya.DP_TYPE_BOOL and info.length == 1 and type(info.value) == "boolean" then
        tuya.apply_datapoint_mapping(device, info, datapoints, { frame = packet, endpoint = ENDPOINT })
      end
      return
    end
  end
end

local function handle_ts0603_message(device, message)
  local address, body = message.address_header, message.body
  if not address or not body or address.src_addr.value ~= device:get_short_address() then return end

  local profile, cluster, endpoint = address.profile.value, address.cluster.value, address.src_endpoint.value
  if profile == 0x0000 and cluster == BIND_RESPONSE and endpoint == 0 then
    handle_bind_response(device, body)
    return
  end
  if profile ~= 0x0104 or endpoint ~= ENDPOINT then return end

  local header, zcl_body = body.zcl_header, body.zcl_body
  if not header or not zcl_body then return end
  local command, frame = header.cmd.value, header.frame_ctrl.value
  if cluster == BASIC_CLUSTER and (frame == 0x08 or frame == 0x18) and (command == 0x01 or command == 0x0A) then
    handle_basic(device, zcl_body)
    return
  end
  if cluster ~= tuya.EF00_CLUSTER or (frame ~= 0x09 and frame ~= 0x19) then return end

  if REPORT_CARRIERS[command] then
    handle_report(device, message, header.seqno and header.seqno.value)
  elseif command == tuya.CONNECTION_STATUS then
    local status = tuya.parse_connection_status(message)
    if status and status.payload_size == #status.payload - 2 then tuya.send_connection_status(device) end
  elseif command == tuya.MCU_VERSION_RESPONSE then
    local version = tuya.parse_mcu_version_response(message)
    if version and #version.payload == 3 and version.version_raw > 0 then
      persist_value(device, MCU_VERSION, version.version)
      update_firmware(device)
    end
  end
end

local ts0603_definition = {}
for key, value in pairs(garage_door_opener.definition) do ts0603_definition[key] = value end
ts0603_definition.configure = configure_ts0603
ts0603_definition.magic_packet = false
ts0603_definition.query_on_configure = false
ts0603_definition.initial_custom_state_query = false
ts0603_definition.time_start = "off"
ts0603_definition.auto_connection_status = false
-- The family hook owns all five carriers. Keep the shared RX handler from emitting again.
ts0603_definition.message = { datapoints = false }
ts0603_definition.zigbee_message_handler = handle_ts0603_message

local ts0603_fingerprints = { table.unpack(garage_door_opener.fingerprint_groups[1]) }
ts0603_fingerprints[#ts0603_fingerprints + 1] = { manufacturer = "_TZE608_pnthwqsg", model = "TS0603" }
register_device_definition(ts0603_definition, ts0603_fingerprints)
register_device_definition(garage_door_opener.definition, garage_door_opener.fingerprint_groups[2])
register_device_definition(
  garage_door_opener_countdown.definition,
  garage_door_opener_countdown.fingerprint_groups[1]
)

return {
  id = "ef00.garage_doors",
  registrations = device_definitions,
}
