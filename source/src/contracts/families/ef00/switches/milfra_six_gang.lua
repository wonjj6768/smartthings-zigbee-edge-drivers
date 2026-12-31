-- Exact converter: https://github.com/Koenkk/zigbee2mqtt/issues/33678#issuecomment-6848880400
local tuya = require "protocol.tuya"
local family = require "contracts.helpers.family"

local registrations, register = family.definition_registry()
local datapoints, component_endpoints = {}, {}
-- ZHC writes sequence 1 little-endian. The Edge sender serializes the word big-endian.
local relay_write = { command_id = tuya.SET_DATA, transaction = 0x0100 }

local function read_relay(value, _, record)
  if record.datatype == tuya.DP_TYPE_BOOL and record.length == 1 then return value end
end

for channel = 1, 6 do
  local component = channel == 1 and "main" or "switch" .. channel
  component_endpoints[component] = 1
  datapoints[channel] = tuya.dp_on_off(channel, {
    component = component,
    endpoint = 1,
    from_device = read_relay,
    send_policy = relay_write,
    suppress_optimistic_state = true,
  })
end

local function sync_time(device, message)
  local now = os.time()
  local utc = os.date("!*t", now)
  utc.isdst = os.date("*t", now).isdst
  local local_time = now + os.difftime(now, os.time(utc))
  return tuya.apply_time_request(device, message, now, local_time)
end

register({
  profile = "switches-switch-6",
  package_group = "switch-basic",
  component_to_endpoint_map = component_endpoints,
  endpoint_to_component_map = { [1] = "main" },
  datapoints = datapoints,
  magic_packet = true,
  query_on_configure = true,
  query_on_announce = true,
  initial_custom_state_query = false,
  refresh_state_query = false,
  post_switch_state_query = false,
  mcu_version_request_on_configure = false,
  time_start = "1970",
  time_handler = sync_time,
}, {
  family.create_fingerprint("_TZE204_ylthygdv", "TS0601"),
})

return { id = "ef00.switches.milfra_six_gang", registrations = registrations, }
