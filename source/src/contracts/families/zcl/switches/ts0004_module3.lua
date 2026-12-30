local base64 = require "base64"
local json = require "st.json"
local types = require "st.zigbee.data_types"
local family = require "contracts.helpers.family"
local emit = require "capabilities.events.all"
local zcl = require "protocol.zcl"

local definitions, register = family.definition_registry()
local ON_OFF, INCHING = 0x0006, 0xE000
local components = { "main", "switch2", "switch3", "switch4" }
local endpoints = { main = 1, switch2 = 2, switch3 = 3, switch4 = 4 }
local observed_key = "ts0004_module3_observed_inching"
local submitted_key = "ts0004_module3_submitted_inching"
local controls, times, validators = {}, {}, {}

local function integer_in_range(value, minimum, maximum)
  return type(value) == "number" and value >= minimum and value <= maximum and value % 1 == 0
end

for channel = 1, #components do
  controls[channel] = "inching_control_" .. channel
  times[channel] = "inching_time_" .. channel
  validators[controls[channel]] = function(value) return value == "ENABLE" or value == "DISABLE" end
  validators[times[channel]] = function(value) return integer_in_range(value, 1, 65535) end
end

local function cluster_command(device, cluster, command, payload, endpoint)
  return zcl.send_raw_cluster_command(device, cluster, command, payload, endpoint, nil, nil, true)
end

-- ZHC 26.141.0 tuyaInchingSwitchFullTable(4). Each record is three raw
-- bytes before base64 encoding, including durations with bytes above 0x7F.
local function receive_inching(value, device)
  if type(value) ~= "string" or #value == 0 or #value > 16 or #value % 4 ~= 0
      or value:find("[^A-Za-z0-9+/]") then return end

  local records = base64.decode(value)
  local observed = {}
  for offset = 1, #records, 3 do
    local flags, seconds = string.unpack(">BI2", records, offset)
    local channel = (flags >> 1) + 1
    if channel > #components or observed[controls[channel]] ~= nil then return end
    observed[controls[channel]] = flags & 1 == 1 and "ENABLE" or "DISABLE"
    observed[times[channel]] = seconds
  end
  device:set_field(observed_key, observed)
  return json.encode(observed)
end

local function send_inching(device, _, value)
  if type(value) ~= "string" then return false end
  local ok, update = pcall(json.decode, value)
  if not ok or type(update) ~= "table" or next(update) == nil then return false end

  local settings = {}
  local previous = device:get_field(submitted_key) or device:get_field(observed_key) or {}
  for key, setting in pairs(previous) do settings[key] = setting end
  for key, setting in pairs(update) do
    if not validators[key] or not validators[key](setting) then return false end
    settings[key] = setting
  end

  local records = {}
  for channel = 1, #components do
    local mode, seconds = settings[controls[channel]], settings[times[channel]]
    if not validators[controls[channel]](mode) or not validators[times[channel]](seconds) then return false end
    local flags = ((channel - 1) << 1) | (mode == "ENABLE" and 1 or 0)
    records[channel] = string.pack(">BI2", flags, seconds)
  end
  -- Edge handlers submit synchronously. Commit after submission so the next
  -- handler merges with this table and a failed submission leaves it intact.
  if cluster_command(device, INCHING, 0xFB, base64.encode(table.concat(records)), 1) == false then return false end
  device:set_field(submitted_key, settings)
  return true
end

local mappings = zcl.multi_switch(4, {
  index_offset = 1,
  configure_reporting = false,
  suppress_optimistic_state = true,
  sender = function(device, mapping, value)
    return cluster_command(device, ON_OFF, value and 0x01 or 0x00, "", mapping.endpoint)
  end,
})
mappings[#mappings + 1] = zcl.tuya_magic_packet({ endpoint = 1 })

local power_modes = { [0] = "off", [1] = "on", [2] = "previous" }
local power_values = { off = 0, on = 1, previous = 2 }
for endpoint, component in ipairs(components) do
  mappings[#mappings + 1] = zcl.countdown_timer({
    name = "ts0004_module3_countdown", endpoint = endpoint, component = component,
    emit = emit.ts0004Module3Countdown(),
    suppress_optimistic_state = true,
    sender = function(device, mapping, seconds)
      if not integer_in_range(seconds, 0, 43200) then return false end
      return cluster_command(device, ON_OFF, 0x42, string.pack("<BI2I2", 0, seconds, seconds), mapping.endpoint)
    end,
  })
  mappings[#mappings + 1] = zcl.cluster_attribute(0xE001, 0xD010, {
    name = "ts0004_module3_power_on_behavior", endpoint = endpoint, component = component,
    emit = emit.ts0004Module3PowerOnBehavior(),
    data_type = types.Enum8, write_type = types.Enum8, read_on_configure = true,
    from_device = function(value) return power_modes[value] end,
    to_device = function(value) return power_values[value] end,
  })
end

mappings[#mappings + 1] = zcl.cluster_attribute(INCHING, 0xD003, {
  name = "ts0004_module3_inching", endpoint = 1, component = "main",
  emit = emit.ts0004Module3Inching(),
  data_type = types.CharString, read_on_configure = false,
  from_device = receive_inching, sender = send_inching,
  suppress_optimistic_state = true,
})

register({
  profile = "switches-ts0004-module3",
  component_to_endpoint_map = endpoints,
  endpoint_to_component_map = components,
  zcl_clusters = mappings,
  configure = function(driver, device)
    for endpoint = 1, #components do
      zcl.bind_cluster(device, ON_OFF, driver.environment_info.hub_zigbee_eui, endpoint)
    end
  end,
}, {
  family.create_fingerprint("_TZ3000_uz6ibhib", "TS0004"),
})

return { id = "zcl.switches.ts0004_module3", registrations = definitions, }
