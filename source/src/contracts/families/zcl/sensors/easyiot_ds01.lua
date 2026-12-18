-- easyiot ZB-DS01 (0476). Exact EndDevice interview required for both model literals.
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local constants = require "st.zigbee.constants"
local messages = require "st.zigbee.messages"
local zdo = require "st.zigbee.zdo"
local generic = require "st.zigbee.generic_body"
local management = require "st.zigbee.device_management"
local log = require "log"
local definitions, register = family.definition_registry()
local battery_id = "concertmirror08464.easyDs01Battery"
local low_id = "concertmirror08464.easyDs01BatteryLow"
local sequence_field = "easyiot_ds01_node_tsn"
local interviews = setmetatable({}, { __mode = "k" })

local function exact(device)
  local model = device:get_model()
  return device:get_manufacturer() == "easyiot" and (model == "DS01" or model == "ZB-DS01")
end
local function scalar(item)
  if type(item) == "table" then return item.value end
  return item
end
local function unsigned(value, maximum)
  return type(value) == "number" and value >= 0 and value <= maximum and value % 1 == 0
end
local function qualified(device)
  local state = interviews[device]
  return state ~= nil and state.role == 2 and state.address == device:get_short_address() and exact(device)
end
local function server(device, cluster)
  local ep = device:get_endpoint(cluster)
  if unsigned(ep, 240) and ep > 0 and device:supports_server_cluster(cluster, ep) then return ep end
end
local function battery_supported(device)
  return qualified(device) and server(device, 1) ~= nil
end
local function refresh(device)
  local ep = server(device, 1)
  if ep then
    zcl.read_attribute(device, 1, 0x21, ep)
    zcl.read_attribute(device, 1, 0x20, ep)
  end
end
local function configure(device, eui)
  -- This is the Edge IAS enrollment, separate from ZHC's battery configuration.
  if server(device, 0x0500) then
    management.configure_ias_zone(device, constants.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE, eui)
  end
  local ep = server(device, 1)
  if ep then
    zcl.bind_cluster(device, 1, eui, ep)
    zcl.configure_reporting(device, {cluster=1, attribute=0x21, data_type=types.Uint8,
      minimum_interval=3600, maximum_interval=65000, reportable_change=10}, ep, {auto_endpoint=true})
    zcl.read_attribute(device, 1, 0x21, ep)
  end
end

-- Fingerprint matching itself carries only manufacturer/model. Neither power
-- source nor the endpoint device ID establishes the logical node type.
local function request(device, eui, read)
  local address = device:get_short_address()
  if not exact(device) or not unsigned(address, 0xfff7) or address == constants.HUB.ADDR then return end
  local state = interviews[device]
  if not state or state.address ~= address then
    state = {address=address}
    interviews[device] = state
  end
  if state.role ~= nil then
    if state.role == 2 then
      if eui then configure(device, eui) end
      if read then refresh(device) end
    end
    return
  end
  state.eui = eui or state.eui
  state.read = read or state.read
  local now = os.time()
  if state.sequence and now < state.expires then return end
  -- Only the sequence cursor survives restart. Re-interview the actual peer.
  local sequence = ((device:get_field(sequence_field) or 0) + 1) % 256
  device:set_field(sequence_field, sequence, {persist=true})
  state.sequence, state.expires = sequence, now + 30
  device:send(messages.ZigbeeMessageTx({
    address_header=messages.AddressHeader(constants.HUB.ADDR, 0, address, 0, 0, 0x0002),
    body=zdo.ZdoMessageBody({zdo_header=zdo.ZdoHeader(sequence),
      zdo_body=generic.GenericBody(string.pack("<I2", address))}),
  }))
end
local function descriptor(device, rx)
  local state, header, body = interviews[device], rx.address_header, rx.body
  if not state or not state.sequence or state.address ~= device:get_short_address() or
      os.time() >= state.expires or scalar(header.src_endpoint) ~= 0 or scalar(header.dest_endpoint) ~= 0 or
      scalar(header.cluster) ~= 0x8002 or scalar(header.src_addr) ~= state.address or
      scalar(header.dest_addr) ~= constants.HUB.ADDR or not body.zdo_header or
      scalar(body.zdo_header.seqno) ~= state.sequence or scalar(rx.body_length) ~= 17 then return end
  local payload = body.zdo_body and body.zdo_body.body_bytes
  if type(payload) ~= "string" or #payload ~= 16 or payload:byte(1) ~= 0 or
      string.unpack("<I2", payload, 2) ~= state.address then return end
  local eui, read = state.eui, state.read
  state.role = payload:byte(4) & 7
  state.sequence, state.eui, state.read = nil, nil, nil
  if state.role ~= 2 then
    log.info("easyiot ZB-DS01 non-EndDevice node descriptor")
    return
  end
  -- The parent may attach the shared reporting controller after authoring.
  -- Its initial settings are meaningful only once the descriptor is known.
  local entry = definitions[1]
  if entry.reporting_settings then entry.runtime_start(device, entry) end
  if eui then configure(device, eui) end
  if read then refresh(device) end
end
local function incoming(device, rx, cluster)
  if not qualified(device) or not rx or not rx.body or not rx.address_header then return end
  local a, h = rx.address_header, rx.body.zcl_header
  local ep = scalar(a.src_endpoint)
  if not h or not h.frame_ctrl or scalar(a.profile) ~= 0x0104 or scalar(a.cluster) ~= cluster or
      scalar(a.src_addr) ~= device:get_short_address() or scalar(a.dest_addr) ~= constants.HUB.ADDR or
      scalar(a.dest_endpoint) ~= constants.HUB.ENDPOINT or not unsigned(ep, 240) or ep == 0 or
      not device:supports_server_cluster(cluster, ep) or h.frame_ctrl:is_mfg_specific_set() or
      not h.frame_ctrl:is_direction_set() then return end
  return rx.body.zcl_body, scalar(h.cmd), h.frame_ctrl:get_frame_type()
end
local function attribute(body, command, frame, id, datatype)
  if frame ~= 0 or (command ~= 1 and command ~= 10) then return end
  local result
  for _, record in ipairs(body.attr_records or {}) do
    if scalar(record.attr_id) == id then
      if result ~= nil or (command == 1 and scalar(record.status) ~= 0) or
          scalar(record.data_type) ~= datatype or scalar(record.data) == nil then return end
      result = scalar(record.data)
    end
  end
  return result
end
local function battery_raw(value, device, context)
  local body, command, frame = incoming(device, context and context.zb_rx, 1)
  if not body then return end
  local raw = attribute(body, command, frame, 0x0021, 0x20)
  -- ZHC declares 0..100 %. Do not clamp reserved 201..254 or unknown 255.
  if unsigned(raw, 200) and scalar(value) == raw then return raw end
end
local function battery_event(device, raw)
  if qualified(device) and unsigned(raw, 200) and device:supports_capability_by_id(battery_id, "main") then
    local battery = capabilities.get_capability_definition(battery_id, 1)
    device:emit_component_event({id="main"}, battery.batteryPercent({value=raw/2, unit="%"}))
  end
end
local function receive(device, rx)
  if not rx or not rx.address_header or not rx.body or not exact(device) then return end
  if scalar(rx.address_header.profile) == 0 then
    descriptor(device, rx)
    return
  end
  local cluster = scalar(rx.address_header.cluster)
  if cluster ~= 0x0500 and cluster ~= 1 then return end
  if not qualified(device) then
    if scalar(rx.address_header.src_addr) == device:get_short_address() then request(device) end
    return
  end
  local body, command, frame = incoming(device, rx, 0x0500)
  if not body then return end
  local status
  if frame == 1 and command == 0 then
    if scalar(rx.body_length) ~= 9 or not unsigned(scalar(body.extended_status), 255) or
        not unsigned(scalar(body.zone_id), 255) or not unsigned(scalar(body.delay), 65535) then return end
    status = scalar(body.zone_status)
  else
    status = attribute(body, command, frame, 2, 0x19)
  end
  if not unsigned(status, 65535) then return end
  -- ZHC uses generic alarm_1. Bit 1 and tamper do not affect either state.
  if device:supports_capability_by_id("contactSensor", "main") then
    local event = (status & 1) ~= 0 and capabilities.contactSensor.contact.open()
      or capabilities.contactSensor.contact.closed()
    device:emit_component_event({id="main"}, event)
  end
  if device:supports_capability_by_id(low_id, "main") then
    local low = capabilities.get_capability_definition(low_id, 1)
    device:emit_component_event({id="main"}, low.batteryLow((status & 8) ~= 0 and "low" or "clear"))
  end
end
register({
  profile="sensors-easyiot-ds01", magic_packet=false, initial_custom_state_query=false,
  query_on_announce=false, zcl_configure=false, zigbee_message_handler=receive,
  runtime_start=function(device) request(device) end,
  configure=function(driver, device) request(device, driver.environment_info.hub_zigbee_eui) end,
  parent_refresh=function(device) request(device, nil, true) end,
  zcl_clusters={
    zcl.cluster_attribute(1, 0x21, {
      name="easyiot_ds01_battery_percent", component="main", data_type=types.Uint8,
      read_only=true, read_on_configure=false, read_on_refresh=false, suppress_optimistic_state=true,
      reporting_defaults={minimum_interval=3600, maximum_interval=65000, reportable_change=10,
        supported=battery_supported},
      from_device=battery_raw, handler=battery_event,
    }),
  },
}, {
  family.create_fingerprint("easyiot", "DS01"),
  family.create_fingerprint("easyiot", "ZB-DS01"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-dre"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.sensors.easyiot_ds01", registrations = definitions, }
