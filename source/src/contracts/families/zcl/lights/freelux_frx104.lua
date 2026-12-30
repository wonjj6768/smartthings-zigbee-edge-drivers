local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local data_types = require "st.zigbee.data_types"

local definitions, register = device_helpers.definition_registry()
local behavior_names = { [0] = "off", [1] = "on", [2] = "toggle", [255] = "previous" }
local behavior_values = { off = 0, on = 1, toggle = 2, previous = 255 }

local function send_level(device, _, value, context)
  if type(value) ~= "number" or value ~= value then return false end

  local power = device:get_latest_state(context.component_id or "main", "switch", "switch")
  if power == "off" and value > 0 and context.transition_time == nil then
    return zcl.send_raw_cluster_command(device, zcl.CLUSTER_ON_OFF, 0x00, "", context.endpoint)
  end

  local level = math.max(0, math.min(254, math.floor(value * 255 / 100 + 0.5)))
  if power == "off" then
    level = 0
  elseif level == 0 then
    level = 1
  end
  local transition = math.max(0, math.min(0xFFFF, math.floor(tonumber(context.transition_time) or 0)))
  local payload = string.pack("<BI2BB", level, transition, 0, 0)
  return zcl.send_raw_cluster_command(device, zcl.CLUSTER_LEVEL_CONTROL, 0x00, payload, context.endpoint)
end

register({
  profile = "lights-freelux-frx104",
  zcl_clusters = {
    zcl.switch({ configure_reporting = false }),
    zcl.level({ configure_reporting = false, sender = send_level }),
    zcl.cluster_attribute(zcl.CLUSTER_ON_OFF, 0x4003, {
      name = "freelux_frx104_power_on_behavior",
      data_type = data_types.Enum8,
      suppress_optimistic_state = true,
      from_device = function(value) return behavior_names[value] end,
      to_device = function(value) return behavior_values[value] end,
      emit = emit.freeluxFrx104PowerBehavior(),
    }),
  },
}, {
  device_helpers.create_fingerprint("Freelux", "Smart Dimmer"),
  device_helpers.create_fingerprint("Freelux", "Smart Dimmer\x00\x00"),
})

return { id = "zcl.lights.freelux_frx104", registrations = definitions, }
