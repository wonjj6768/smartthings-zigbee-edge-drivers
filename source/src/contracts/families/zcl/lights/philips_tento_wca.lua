local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local data_types = require "st.zigbee.data_types"
local hue_wired_codec = require "contracts.helpers.hue_wired_codec"

local definitions, register = device_helpers.definition_registry()

local wca_endpoint, wca_color = 11, 0x0300
local wca_manufacturer = "Signify Netherlands B.V."
local wca_models = {"929003823501", "929003823901", "929003846301"}
local wca_min_mired, wca_max_mired = 153, 500
local wca_min_kelvin = math.floor(1000000 / wca_max_mired + 0.5)
local wca_max_kelvin = math.floor(1000000 / wca_min_mired + 0.5)

local function wca_bounded(value, minimum, maximum)
  return type(value) == "number" and value >= minimum and value <= maximum
end

local function wca_round(value)
  return math.floor(value + 0.5)
end

local function wca_mired_from(value)
  if wca_bounded(value, wca_min_mired, wca_max_mired) then
    return wca_round(1000000 / value)
  end
end

local function wca_mired_to(value)
  if wca_bounded(value, wca_min_kelvin, wca_max_kelvin) then
    return wca_round(1000000 / value)
  end
end

local function wca_basic_color_from(value)
  if wca_bounded(value, 0, 254) then return wca_round(value * 100 / 254) end
end

local function wca_send_hue(device, _, value, context)
  if not wca_bounded(value, 0, 100) then return false end
  local transition = context and context.transition_time or 0
  return zcl.send_raw_cluster_command(device, wca_color, 0x40,
    string.pack("<I2BI2BB", wca_round(value * 65535 / 100), 0, transition, 0, 0), wca_endpoint)
end

local function wca_send_color(device, _, value, context)
  if type(value) ~= "table" or not wca_bounded(value.hue, 0, 100) or
      not wca_bounded(value.saturation, 0, 100) then return false end
  local transition = context and context.transition_time or 0
  return zcl.send_raw_cluster_command(device, wca_color, 0x43,
    string.pack("<I2BI2BB", wca_round(value.hue * 65535 / 100),
      wca_round(value.saturation * 254 / 100), transition, 0, 0), wca_endpoint)
end

local wca = {
  profile = "lights-color-temperature-color",
  component_to_endpoint_map = {main = wca_endpoint},
  auto_on_before_light_command = false,
  initial_custom_state_query = false,
  configure = function(_, device)
    for _, attribute in ipairs({0x400A, 0x400B, 0x400C}) do
      zcl.read_attribute(device, wca_color, attribute, wca_endpoint)
    end
  end,
  zcl_clusters = {
    zcl.switch({endpoint = wca_endpoint, configure_reporting = false, suppress_optimistic_state = true}),
    zcl.level({endpoint = wca_endpoint, configure_reporting = false, suppress_optimistic_state = true,
      from_device = hue_wired_codec.level_from, to_device = hue_wired_codec.level_to}),
    zcl.color_temperature({endpoint = wca_endpoint, configure_reporting = false, suppress_optimistic_state = true,
      from_device = wca_mired_from, to_device = wca_mired_to}),
    zcl.color_hue({endpoint = wca_endpoint, configure_reporting = false, suppress_optimistic_state = true,
      from_device = wca_basic_color_from, sender = wca_send_hue}),
    zcl.color_saturation({endpoint = wca_endpoint, configure_reporting = false, suppress_optimistic_state = true,
      from_device = wca_basic_color_from}),
    zcl.color({endpoint = wca_endpoint, suppress_optimistic_state = true, sender = wca_send_color}),
    zcl.cluster_attribute(wca_color, 0x4000, {name = "philips_tento_enhanced_hue", endpoint = wca_endpoint,
      read_only = true, data_type = data_types.Uint16, emit = emit.color_hue(),
      from_device = function(value)
        if wca_bounded(value, 0, 65535) then return wca_round(value * 100 / 65535) end
      end}),
  },
}

for _, mapping in ipairs(zcl.color_xy({endpoint = wca_endpoint, configure_reporting = false})) do
  local receive = mapping.from_device
  local maximum = mapping.name == "color_mode" and 2 or 0xFEFF
  mapping.from_device = function(value, device, context, resolved)
    local raw = type(value) == "table" and value.value or value
    if wca_bounded(raw, 0, maximum) then return receive(value, device, context, resolved) end
  end
  wca.zcl_clusters[#wca.zcl_clusters + 1] = mapping
end

local wca_fingerprints = {}
for _, model in ipairs(wca_models) do
  wca_fingerprints[#wca_fingerprints + 1] = device_helpers.create_fingerprint(wca_manufacturer, model)
end
register(wca, wca_fingerprints)

return { id = "zcl.lights.philips_tento_wca", registrations = definitions, }
