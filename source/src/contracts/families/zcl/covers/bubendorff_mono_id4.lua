local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local registrations, register = family.definition_registry()
local WINDOW_COVERING = 0x0102

local function server_endpoint(device)
  return device:get_endpoint(WINDOW_COVERING)
end

local function reverse_percentage(value)
  if type(value) == "number" and value >= 0 and value <= 100 then
    return 100 - value
  end
end

local function shade_state(value)
  local level = reverse_percentage(value)
  if level ~= nil then
    return level == 0 and "closed" or "open"
  end
end

local position = {
  converter = { from = reverse_percentage, to = reverse_percentage },
  minimum_interval = 1,
  maximum_interval = 65000,
  reportable_change = 1,
}

register({
  profile = "covers-bubendorff-mono-id4",
  magic_packet = false,
  initial_custom_state_query = false,
  component_to_endpoint = server_endpoint,
  parent_refresh = function(device)
    local endpoint = server_endpoint(device)
    zcl.read_attribute(device, WINDOW_COVERING, 0x0008, endpoint)
    zcl.read_attribute(device, WINDOW_COVERING, 0x0009, endpoint)
  end,
  zcl_clusters = {
    zcl.cover_position(position),
    zcl.cover_tilt(position),
    zcl.window_shade_state({
      converter = { from = shade_state },
      configure_reporting = false,
      read_on_configure = false,
    }),
    zcl.cover_state(),
  },
}, {
  family.create_fingerprint("Bubendorff", "Roller Shutter with RU motor"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(registrations, {
  {1, "rpt-rvx"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.covers.bubendorff_mono_id4",
  registrations = registrations,
}
