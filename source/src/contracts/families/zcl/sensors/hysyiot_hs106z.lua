-- ZHC 3602110 hobeian.ts:1000-1019. Only the white label has a complete pair.
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"

local registrations, register = family.definition_registry()
local lux_event = emit.hs106zIlluminance()
local raw_display = emit.hs106zRawDisplay()
local battery_event = emit.battery()
local option_key = "hs106z:illuminance_raw"

local function target(device)
  return device:get_manufacturer() == "HYSYIOT" and device:get_model() == "HS106Z"
end

local function publish(device, event)
  if event then device:emit_event(event) end
end

-- This is the converter option, never a device command or a sensor reading.
local function display_state(device)
  if target(device) then
    publish(device, raw_display(device, device:get_field(option_key) == true and "on" or "off"))
  end
end

local function set_display(device, _, value, context)
  if not target(device) or (context.component_id and context.component_id ~= "main")
      or (value ~= "on" and value ~= "off") then return false end
  device:set_field(option_key, value == "on", {persist = true})
  display_state(device)
  return true
end

-- The definition imposes no fixed endpoint. Use the interviewed device, including
-- non-1 endpoints. Never borrow another device's frame or family callback.
local function command(device, message, cluster, frame_type)
  if not target(device) or not message then return end
  local address = message.address_header
  local head = message.body and message.body.zcl_header
  local ctrl = head and head.frame_ctrl
  local ep = address and address.src_endpoint and address.src_endpoint.value
  if not ctrl or not ep or ep < 1 or ep > 240 or not address.cluster or address.cluster.value ~= cluster
      or not address.profile or address.profile.value ~= 0x0104 or not head.cmd
      or ctrl:get_frame_type() ~= frame_type or not ctrl:is_direction_set() or ctrl:is_mfg_specific_set() then return end
  local expected = device:get_short_address()
  if type(expected) == "string" then expected = tonumber(expected, 16) end
  if not expected or not address.src_addr or address.src_addr.value ~= expected then return end
  -- Datastore-backed endpoint arrays can implement __pairs without raw keys.
  local described = false
  for _, endpoint in pairs(device.zigbee_endpoints or {}) do
    described = true
    if endpoint.id == ep then return head.cmd.value end
  end
  if not described then return head.cmd.value end
end

local function measurement(device, context, cluster, wire)
  local id = command(device, context.zb_rx, cluster, 0)
  if id ~= 0x01 and id ~= 0x0A then return end
  if context.mfg_code or type(context.typed_value) ~= "table" or context.typed_value.ID ~= wire.ID then return end
  local value = context.raw_value
  if type(value) == "number" and value >= 0 and value % 1 == 0 then return value end
end

local function illuminance(_, device, context)
  local raw = measurement(device, context, 0x0400, types.Uint16)
  if raw and raw < 0xFFFF then return raw == 0 and 0 or 10 ^ ((raw - 1) / 10000) end
end

local function raw_illuminance(_, device, context)
  if device:get_field(option_key) ~= true then return end
  local raw = measurement(device, context, 0x0400, types.Uint16)
  if raw and raw < 0xFFFF then return raw end
end

local function percentage(_, device, context)
  local raw = measurement(device, context, 1, types.Uint8)
  if raw and raw <= 200 then return raw / 2 end
end

local function voltage(_, device, context)
  local raw = measurement(device, context, 1, types.Uint8)
  if raw and raw < 0xFF then return raw / 10 end -- 100 mV per count, ST uses V
end

local function alarm(_, device, context)
  local raw = measurement(device, context, 1, types.Bitmap32)
  if raw and raw <= 0xFFFFFFFF then return (raw & 0x00F03C0F) ~= 0 end
end

local function alarm_event(_, low)
  if low then return capabilities.batteryLevel.battery.critical() end
  return capabilities.batteryLevel.battery.normal()
end

-- legacy.ts getDataValue. Numeric carriers only, with the legacy signed
-- four-byte shift result. No per-model wire datatype is declared by TS0222.
local function numeric(bytes, pos, kind, size)
  if (kind == 2 and size == 4) or (kind == 4 and size == 1)
      or (kind == 5 and (size == 1 or size == 2 or size == 4)) then
    local value = 0
    for index = pos, pos + size - 1 do value = value * 256 + bytes:byte(index) end
    if value < 0x80000000 then return value end
  end
end

-- Only legacy TS0222 dataResponse and dataReport. Validate the complete
-- frame before emitting. The last occurrence of each key wins as in ZHC.
local function legacy(device, message)
  local id = command(device, message, 0xEF00, 1)
  if id ~= 0x01 and id ~= 0x02 then return end
  local payload = message.body.zcl_body
  local bytes = payload and payload.body_bytes
  if type(bytes) ~= "string" or #bytes < 2 then return end
  local pos, lux, percent = 3, nil, nil
  while pos <= #bytes do
    if pos + 3 > #bytes then return end
    local dp, kind, hi, lo = bytes:byte(pos, pos + 3)
    local size = hi * 256 + lo
    pos = pos + 4
    if pos + size - 1 > #bytes then return end
    if dp == 2 then lux = numeric(bytes, pos, kind, size)
    elseif dp == 4 then percent = numeric(bytes, pos, kind, size) end
    pos = pos + size
  end
  if lux then publish(device, lux_event(device, lux)) end
  if percent and percent <= 100 then publish(device, battery_event(device, percent)) end
end

local function passive(attribute, name, wire, decode, event)
  return zcl.cluster_attribute(1, attribute, {
    name = name, data_type = wire, read_only = true, read_on_configure = false,
    read_on_refresh = false, from_device = decode, emit = event,
  })
end

local function read_light(device, preset)
  if not target(device) then return end
  local described = false
  for _, endpoint in pairs(device.zigbee_endpoints or {}) do
    described = true
    if device:supports_server_cluster(0x0400, endpoint.id) then
      zcl.read_named_attribute(device, preset.zcl_clusters, "hs106z_illuminance", {endpoint = endpoint.id})
    end
  end
  if not described then
    zcl.read_named_attribute(device, preset.zcl_clusters, "hs106z_illuminance")
  end
end

local sensor = {
  profile = "sensors-hysyiot-hs106z",
  magic_packet = false, query_on_configure = false, query_on_announce = false, initial_custom_state_query = false,
  zcl_configure = false, parent_refresh = read_light,
  runtime_start = display_state,
  zigbee_message_handler = legacy,
  zcl_clusters = {
    -- This mapping performs the Basic multi-read, not an EF00 state query.
    zcl.tuya_magic_packet({endpoint = function(device)
      local first = device.zigbee_endpoints and device.zigbee_endpoints[1]
      return first and first.id or device:get_endpoint(0x0000)
    end}),
    zcl.illuminance({
      name = "hs106z_illuminance", read_only = true, read_on_configure = false,
      minimum_interval = 10, maximum_interval = 3600, reportable_change = 5,
      from_device = illuminance, emit = lux_event,
    }),
    zcl.cluster_attribute(0x0400, 0, {
      name = "hs106z_raw", data_type = types.Uint16, read_only = true,
      read_on_configure = false, read_on_refresh = false,
      from_device = raw_illuminance, emit = emit.hs106zRaw(),
    }),
    zcl.cluster_attribute(0x0400, nil, {
      name = "hs106z_raw_display", component = "main", write_only = true,
      read_on_configure = false, read_on_refresh = false,
      suppress_optimistic_state = true, sender = set_display,
    }),
    passive(0x0021, "battery", types.Uint8, percentage, battery_event),
    passive(0x0020, "battery_voltage", types.Uint8, voltage, emit.voltage()),
    passive(0x003E, "battery_alarm_state", types.Bitmap32, alarm, alarm_event),
  },
}

-- modernExtend.numeric reads each illuminance server after bind/configure.
-- The common configure pass is called once here, without a duplicate first read.
sensor.configure = function(_, device)
  if not target(device) then return end
  zcl.start_configuration(device, sensor.zcl_clusters)
  read_light(device, sensor)
end

register(sensor, {family.create_fingerprint("HYSYIOT", "HS106Z")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(registrations, {
  {1, "rpt-hzm"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.sensors.hysyiot_hs106z",
  registrations = registrations,
}
