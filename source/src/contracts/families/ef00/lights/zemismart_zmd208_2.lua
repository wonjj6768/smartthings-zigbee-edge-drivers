-- Zemismart ZMD-208-2, pinned ZHC 3602110 zemismart.ts:1351-1384.
local family = require "contracts.helpers.family"
local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local codec = require "contracts.helpers.zemismart_zmd208_2_codec"
local log = require "log"

local definitions, register = family.definition_registry()
-- tuya.getHandlersForDP is narrower than tuyaBase({dp=true}).
local reports = { [0x01] = true, [0x02] = true, [0x05] = true, [0x06] = true }

local function transmit(value, _, item)
  return codec.encode(item.dp, value)
end

local function reject(device, value, item)
  return codec.encode(item.dp, value) == nil or device:get_endpoint(0xEF00) ~= 1
end

local function receive(_, _, info)
  return codec.decode(info.dp, info.datatype, info.value_bytes)
end

local dimmer = {
  profile = "lights-zemismart-zmd208-2",
  named_datapoints = true,
  component_to_endpoint_map = { main = 1, switch2 = 1 },
  endpoint_to_component_map = { [1] = "main" },
  magic_packet = true,
  bind_basic_on_configure = false,
  query_on_configure = false,
  mcu_version_request_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  refresh_state_query = false,
  post_switch_state_query = false,
  respond_to_mcu_version_response = false,
  auto_time = false,
  time_start = "off",
  force_time_updates = false,
  auto_connection_status = false,
  auto_on_before_light_command = false,
  message = { datapoints = false },
  datapoints = {
    tuya.dp_binary(1, { name = "switch", component = "main", emit = emit.switch() }),
    tuya.dp_numeric(2, {
      name = "zmd208_brightness_one", component = "main", emit = emit.zmd208BrightnessOne(),
    }),
    tuya.dp_binary(7, { name = "switch", component = "switch2", emit = emit.switch() }),
    tuya.dp_numeric(8, {
      name = "zmd208_brightness_two", component = "switch2", emit = emit.zmd208BrightnessTwo(),
    }),
    tuya.dp_raw(106, {
      name = "zmd208_screen_name_one", component = "main", emit = emit.zmd208ScreenNameOne({ allow_empty = true }),
    }),
    tuya.dp_raw(107, {
      name = "zmd208_screen_name_two", component = "switch2", emit = emit.zmd208ScreenNameTwo({ allow_empty = true }),
    }),
  },
  -- Preserve the argument exactly. Reject invalid levels and names before a
  -- shared numeric handler could normalize a request to another value.
  capability_commands = {
    { capability_id = "concertmirror08464.zmd208BrightnessOne", command_name = "setBrightnessOne",
      argument_name = "brightnessOne", mapping_name = "zmd208_brightness_one" },
    { capability_id = "concertmirror08464.zmd208BrightnessTwo", command_name = "setBrightnessTwo",
      argument_name = "brightnessTwo", mapping_name = "zmd208_brightness_two" },
    { capability_id = "concertmirror08464.zmd208ScreenNameOne", command_name = "setScreenNameOne",
      argument_name = "screenNameOne", mapping_name = "zmd208_screen_name_one" },
    { capability_id = "concertmirror08464.zmd208ScreenNameTwo", command_name = "setScreenNameTwo",
      argument_name = "screenNameTwo", mapping_name = "zmd208_screen_name_two" },
  },
}

for _, mapping in ipairs(dimmer.datapoints) do
  -- The factory sets field=name. DP1 and DP7 both use "switch" on EP1.
  -- Only component events hold reported values, including after a rejected DP.
  mapping.field = nil
  mapping.endpoint = 1
  mapping.from_device = receive
  mapping.to_device = transmit
  mapping.skip = reject
  mapping.command_id = 0
  -- One seq=1 UINT16_LE per dataRequest. The shared sender packs a BE word.
  mapping.transaction = 0x0100
  mapping.suppress_optimistic_state = true
end

dimmer.zigbee_message_handler = function(device, message)
  local addr, header = message.address_header, message.body and message.body.zcl_header
  if not addr or not header or addr.profile.value ~= 0x0104 or addr.cluster.value ~= 0xEF00
      or addr.src_endpoint.value ~= 1 or addr.dest_endpoint.value ~= 1 then return end
  local peer = device:get_short_address()
  if type(peer) == "string" then peer = tonumber(peer, 16) end
  if not peer or addr.src_addr.value ~= peer then return end
  local fc = header.frame_ctrl.value
  if (fc ~= 0x19 and fc ~= 0x09) or not reports[header.cmd.value] then return end
  local frame = tuya.parse_datapoint_report(message)
  if not frame or frame.endpoint ~= 1 then
    log.info("ZMD-208-2 ignored incomplete EF00 report")
    return
  end
  -- The first occurrence wins, even if its type fails validation. Each DP
  -- converter in tuya.ts:4614 uses find() independently within this frame.
  local first = {}
  for _, info in ipairs(frame.datapoints) do
    if first[info.dp] == nil then first[info.dp] = info end
  end
  for _, mapping in ipairs(dimmer.datapoints) do
    local info = first[mapping.dp]
    if info then
      tuya.apply_datapoint_mapping(device, info, dimmer.datapoints, { frame = frame, endpoint = 1 })
    end
  end
end

register(dimmer, {
  family.create_fingerprint("_TZE28C1000000_gheewd2t", "TS0601"),
})

return { id = "ef00.lights.zemismart_zmd208_2", registrations = definitions, }
