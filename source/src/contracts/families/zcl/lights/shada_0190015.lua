local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local clusters = require "st.zigbee.zcl.clusters"
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local definitions, register = family.definition_registry()
local EP = 1
local ON_OFF = clusters.OnOff
local STARTUP = ON_OFF.attributes.StartUpOnOff
local POWER_CAPABILITY = "concertmirror08464.shadaDimmerPowerOnBehavior"
local EFFECT_CAPABILITY = "concertmirror08464.shadaDimmerEffect"
local powers = { off = 0, on = 1, toggle = 2, previous = 255 }
local power_labels = { [0] = "off", [1] = "on", [2] = "toggle", [255] = "previous" }
local effects = { blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255 }

local function write_power(device, mapping, value)
  local raw = powers[value]
  if raw == nil then return false end
  if device:send(STARTUP:write(device, raw):to_endpoint(EP)) == false then return false end
  zcl.read_mapping(device, mapping)
  return true
end

local function has_wire_type(context, attribute_id, datatype)
  local rx = context.zb_rx
  if not rx or context.mfg_code ~= nil or rx.address_header.profile.value ~= 0x0104 then return false end
  -- API 16 can decode a known attribute as its declared type despite a different wire tag.
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    if record.attr_id.value == attribute_id and record.data == context.typed_value
        and record.data_type and record.data_type.value == datatype.ID then
      return true
    end
  end
  return false
end

local function read_switch(value, _, context)
  if has_wire_type(context, 0, types.Boolean) then return value end
end

local function read_power(value, _, context)
  if has_wire_type(context, STARTUP.ID, types.Enum8) then
    return power_labels[value]
  end
end

local function read_level(value, _, context)
  if has_wire_type(context, 0, types.Uint8) and value <= 254 then
    return math.floor(value * 100 / 254 + 0.5)
  end
end

register({
  profile = "lights-shada-0190015",
  component_to_endpoint_map = { main = EP },
  magic_packet = false,
  auto_on_before_light_command = false,
  runtime_start = function(device)
    device:emit_event(capabilities.statelessPowerToggleButton.availablePowerToggleButtons({ "powerToggle" }))
  end,
  capability_commands = {
    { capability_id = "statelessPowerToggleButton", command_name = "setButton",
      argument_name = "button", mapping_name = "shada_dimmer_toggle" },
    { capability_id = POWER_CAPABILITY, command_name = "setPowerOnBehavior",
      argument_name = "powerOnBehavior", mapping_name = "shada_dimmer_power_on_behavior" },
    { capability_id = EFFECT_CAPABILITY, command_name = "triggerEffect",
      argument_name = "effect", mapping_name = "shada_dimmer_effect" },
  },
  zcl_clusters = {
    zcl.switch({
      endpoint = EP, data_type = types.Boolean, from_device = read_switch,
      minimum_interval = 0, maximum_interval = 65000, suppress_optimistic_state = true,
    }),
    zcl.level({
      endpoint = EP, data_type = types.Uint8, from_device = read_level,
      minimum_interval = 5, maximum_interval = 65000, reportable_change = 1, suppress_optimistic_state = true,
    }),
    zcl.cluster_attribute(ON_OFF.ID, STARTUP.ID, {
      name = "shada_dimmer_power_on_behavior", endpoint = EP, data_type = types.Enum8,
      read_on_refresh = true, suppress_optimistic_state = true,
      sender = write_power, from_device = read_power,
      emit = function(_, value)
        return capabilities.get_capability_definition(POWER_CAPABILITY, 1).powerOnBehavior(value)
      end,
    }),
    { name = "shada_dimmer_toggle", cluster_id = ON_OFF.ID, endpoint = EP, write_only = true,
      sender = function(device, _, value)
        if value ~= "powerToggle" then return false end
        return zcl.send_raw_cluster_command(device, ON_OFF.ID, 0x02, "", EP)
      end },
    { name = "shada_dimmer_effect", cluster_id = clusters.Identify.ID, endpoint = EP, write_only = true,
      sender = function(device, _, value)
        local raw = effects[value]
        if raw == nil then return false end
        return zcl.send_raw_cluster_command(device, clusters.Identify.ID, 0x40, string.char(raw, 0), EP)
      end },
  },
}, {
  family.create_fingerprint("LED's LIGHT", "0190015"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zra"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.lights.shada_0190015", registrations = definitions, }
