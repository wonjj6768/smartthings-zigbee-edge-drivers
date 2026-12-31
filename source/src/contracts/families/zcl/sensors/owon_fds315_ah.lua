local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local constants = require "st.zigbee.constants"
local management = require "st.zigbee.device_management"
local messages = require "st.zigbee.messages"
local zcl_messages = require "st.zigbee.zcl"
local commands = require "st.zigbee.zcl.global_commands"
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local endpoint, cluster, manufacturer_code = 1, 0xFD00, 0x113C
local identify_cluster, ias_cluster = 0x0003, 0x0500
local settings_attributes = {0x0100, 0x0101, 0x0102, 0x0103, 0x0108, 0x0109, 0x010C, 0x010D, 0x010E}
local settings_types = {}
for index, attribute in ipairs(settings_attributes) do
  settings_types[attribute] = index <= 6 and types.Int16 or types.Uint16
end
local states = {[0] = "unoccupied", "occupied", "sitting", "on_the_bed", "low_posture", "falling"}
local measurements = {
  [0x0002] = {types.Uint8, function(value)
    local cap = capabilities.get_capability_definition("concertmirror08464.owonFds315BreathingRate", 1)
    return cap.breathingRate({value = value, unit = "breaths/min"})
  end},
  [0x0003] = {types.Int16, function(value)
    local cap = capabilities.get_capability_definition("concertmirror08464.owonFds315LocationX", 1)
    return cap.locationX({value = value, unit = "cm"})
  end},
  [0x0004] = {types.Int16, function(value)
    local cap = capabilities.get_capability_definition("concertmirror08464.owonFds315LocationY", 1)
    return cap.locationY({value = value, unit = "cm"})
  end},
}

local function send(device, command)
  local header = zcl_messages.ZclHeader({cmd = types.ZCLCommandId(command.ID)})
  header.frame_ctrl:set_mfg_specific()
  header.mfg_code = types.Uint16(manufacturer_code)
  local tx = messages.ZigbeeMessageTx({
    address_header = messages.AddressHeader(constants.HUB.ADDR, constants.HUB.ENDPOINT,
      device:get_short_address(), endpoint, constants.HA_PROFILE_ID, cluster),
    body = zcl_messages.ZclMessageBody({zcl_header = header, zcl_body = command}),
  })
  device:send(tx)
end

local function read_settings(device)
  local attributes = {}
  for index, attribute in ipairs(settings_attributes) do attributes[index] = types.AttributeId(attribute) end
  send(device, commands.ReadAttribute(attributes))
end

local function write_settings(device, value, command)
  if command.component ~= "main" or type(value) ~= "string" then return false end
  local records = {}
  -- Adding a trailing delimiter preserves empty cells so malformed CSV cannot shift the fields.
  for cell in (value .. ","):gmatch("([^,]*),") do
    local index = #records + 1
    local attribute = settings_attributes[index]
    local number = cell:match("^%s*[+-]?%d+%s*$") and math.tointeger(tonumber(cell))
    if not attribute or not number then return false end
    local datatype = settings_types[attribute]
    if datatype == types.Int16 then
      if number < -32768 or number > 32767 then return false end
    elseif number < 0 or number > 65535 then
      return false
    end
    records[index] = commands.WriteAttribute.AttributeRecord(
      types.AttributeId(attribute), types.ZigbeeDataType(datatype.ID), datatype(number))
  end
  if #records ~= #settings_attributes then return false end
  send(device, commands.WriteAttribute(records))
  return true
end

local function receive(device, rx)
  local address, header = rx.address_header, rx.body.zcl_header
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if not header or address.profile.value ~= constants.HA_PROFILE_ID or address.src_endpoint.value ~= endpoint
    or address.src_addr.value ~= peer then return end
  local frame, command_id = header.frame_ctrl, header.cmd.value
  if frame:is_cluster_specific_set() or not frame:is_direction_set()
    or (command_id ~= 0x0A and command_id ~= 0x01) then return end
  local received_cluster = address.cluster.value
  if received_cluster == identify_cluster and not frame:is_mfg_specific_set() then
    local cap = capabilities.get_capability_definition("concertmirror08464.owonFds315Identify", 1)
    device:emit_event(cap.action("identify", {state_change = true}))
    return
  end
  if received_cluster ~= cluster or (header.mfg_code and header.mfg_code.value ~= manufacturer_code) then return end

  local settings = {}
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    if record.data then
      local attribute, data_type, value = record.attr_id.value, record.data_type.value, record.data.value
      local measurement = measurements[attribute]
      local setting_type = settings_types[attribute]
      if attribute == 0x0000 and data_type == types.Enum8.ID then
        local cap = capabilities.get_capability_definition("concertmirror08464.owonFds315Status", 1)
        device:emit_event(cap.status(states[value] or string.format("Unknown (%d)", value)))
      elseif measurement and data_type == measurement[1].ID then
        device:emit_event(measurement[2](value))
      elseif setting_type and data_type == setting_type.ID then
        settings[attribute] = value
      end
    end
  end
  local values = {}
  for index, attribute in ipairs(settings_attributes) do
    if settings[attribute] == nil then return end
    values[index] = settings[attribute]
  end
  local cap = capabilities.get_capability_definition("concertmirror08464.owonFds315Settings", 1)
  device:emit_event(cap.settings(table.concat(values, ",")))
end

local registrations, register = family.definition_registry()
register({
  profile = "sensors-owon-fds315-ah",
  magic_packet = false,
  initial_custom_state_query = false,
  query_on_announce = false,
  configure = function(driver, device)
    local hub = driver.environment_info.hub_zigbee_eui
    management.configure_ias_zone(device, constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE, hub)
    for _, bound in ipairs({ias_cluster, 0x0000, cluster}) do
      zcl.bind_cluster(device, bound, hub, endpoint)
    end
  end,
  parent_refresh = read_settings,
  zigbee_message_handler = receive,
  capability_commands = {{
    capability_id = "concertmirror08464.owonFds315Settings", command_name = "setSettings",
    argument_name = "settings", mapping_name = "owon_fds315_settings",
  }},
  protocol_writers = {owon_fds315_settings = write_settings},
}, {family.create_fingerprint("OWON", "FDS315-AH")})

return {id = "zcl.sensors.owon_fds315_ah", registrations = registrations, }
