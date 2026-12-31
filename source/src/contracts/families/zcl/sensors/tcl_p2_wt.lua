local capabilities = require "st.capabilities"
local constants = require "st.zigbee.constants"
local management = require "st.zigbee.device_management"
local types = require "st.zigbee.data_types"
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local endpoint, power, ias = 1, 0x0001, 0x0500
local percent, voltage = 0x0021, 0x0020

local function configure(driver, device)
  local hub = driver.environment_info.hub_zigbee_eui
  management.configure_ias_zone(device, constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE, hub)
  zcl.bind_cluster(device, power, hub, endpoint)
  zcl.configure_reporting(device, {
    cluster = power, attribute = percent, data_type = types.Uint8,
    minimum_interval = 3600, maximum_interval = 65000, reportable_change = 10,
  }, endpoint, {auto_endpoint = true})
  zcl.read_attribute(device, power, percent, endpoint)
end

local function refresh(device)
  zcl.read_attribute(device, power, percent, endpoint)
  zcl.read_attribute(device, power, voltage, endpoint)
end

local function emit_zone(device, status)
  local water = capabilities.waterSensor.water
  local tamper = capabilities.tamperAlert.tamper
  local battery = capabilities.batteryLevel.battery
  device:emit_event((status & 0x01) ~= 0 and water.wet() or water.dry())
  device:emit_event((status & 0x04) ~= 0 and tamper.detected() or tamper.clear())
  device:emit_event((status & 0x08) ~= 0 and battery.critical() or battery.normal())
end

local function receive(device, rx)
  local address, header = rx.address_header, rx.body.zcl_header
  if not header or address.profile.value ~= constants.HA_PROFILE_ID or address.src_endpoint.value ~= endpoint
    or address.src_addr.value ~= device:get_short_address() then return end
  local frame, command = header.frame_ctrl, header.cmd.value
  if frame:is_mfg_specific_set() or not frame:is_direction_set() then return end
  local cluster, body = address.cluster.value, rx.body.zcl_body
  if frame:is_cluster_specific_set() then
    if cluster == ias and command == 0x00 and body.zone_status then
      emit_zone(device, body.zone_status.value)
    end
    return
  end
  if (command ~= 0x0A and command ~= 0x01) or (cluster ~= ias and cluster ~= power) then return end
  for _, record in ipairs(body.attr_records or {}) do
    if record.data then
      local attribute, datatype, value = record.attr_id.value, record.data_type.value, record.data.value
      if cluster == ias and attribute == 0x0002 and datatype == types.Bitmap16.ID then
        emit_zone(device, value)
      elseif cluster == power and attribute == percent and datatype == types.Uint8.ID and value <= 200 then
        device:emit_event(capabilities.battery.battery(math.floor(value / 2 + 0.5)))
      end
    end
  end
end

local registrations, register = family.definition_registry()
register({
  profile = "safety-water-tcl-p2-wt",
  magic_packet = false,
  initial_custom_state_query = false,
  query_on_announce = false,
  configure = configure,
  parent_refresh = refresh,
  zigbee_message_handler = receive,
}, {family.create_fingerprint("TCL", "P2-WT")})

return {id = "zcl.sensors.tcl_p2_wt", registrations = registrations, }
