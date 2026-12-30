local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"
local data_types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"

local definitions, register = device_helpers.definition_registry()

local level_cluster = 0x0008
local options_attribute = 0x000F
local options_field = "hzc_d726_options"
local pending_options_field = "hzc_d726_pending_execute_if_off"
local dimmer_modes = { [0] = "trailing_edge", [1] = "leading_edge" }
local dimmer_mode_values = { trailing_edge = 0, leading_edge = 1 }
local execute_if_off_values = { off = 0, on = 1 }

local function write_execute_if_off(device, options, flag, endpoint)
  local request = cluster_base.write_attribute(device, data_types.ClusterId(level_cluster),
    data_types.AttributeId(options_attribute), data_types.Bitmap8((options & 0xFE) | flag))
  device:send(request:to_endpoint(endpoint))
end

local function send_execute_if_off(device, _, value, context)
  local flag = execute_if_off_values[value]
  if flag == nil then return false end
  local options = device:get_field(options_field)
  if options == nil then
    device:set_field(pending_options_field, flag)
    return zcl.read_attribute(device, level_cluster, options_attribute, context.endpoint)
  end
  write_execute_if_off(device, options, flag, context.endpoint)
  return true
end

local function receive_options(value, device, context)
  if type(value) == "table" then value = value.value end
  device:set_field(options_field, value)
  local pending = device:get_field(pending_options_field)
  if pending ~= nil then
    device:set_field(pending_options_field, nil)
    write_execute_if_off(device, value, pending, context.endpoint)
  end
  return (value & 1) == 1 and "on" or "off"
end

register({
  profile = "lights-hzc-d726-zg",
  capability_commands = {
    {
      capability_id = "concertmirror08464.hzcD726OnLevel",
      command_name = "usePreviousOnLevel",
      mapping_name = "hzc_d726_on_level",
      value = "previous",
    },
  },
  zcl_clusters = {
    zcl.switch({ minimum_interval = 0, maximum_interval = 65000 }),
    zcl.level({ minimum_interval = 5, maximum_interval = 65000, reportable_change = 1 }),
    zcl.power({
      scale = 10, ignore_reported_scaler = true, poll_interval = 0, read_on_configure = true,
      minimum_interval = 10, maximum_interval = 65000, reportable_change = 50,
    }),
    zcl.voltage({
      scale = 10, ignore_reported_scaler = true, poll_interval = 0, read_on_configure = true,
      minimum_interval = 10, maximum_interval = 65000, reportable_change = 50,
    }),
    zcl.current({
      scale = 100, ignore_reported_scaler = true, poll_interval = 0, read_on_configure = true,
      minimum_interval = 10, maximum_interval = 65000, reportable_change = 5,
    }),
    zcl.energy({
      scale = 100, ignore_reported_scaler = true, poll_interval = 0,
      minimum_interval = 10, maximum_interval = 65000, reportable_change = 10,
    }),
    -- ZHC accepts unsolicited Metering demand using the energy scaler
    -- and converts kW to W. ActivePower remains the configured power source.
    zcl.cluster_attribute(zcl.CLUSTER_SIMPLE_METERING, 0x0400, {
      name = "hzc_d726_instantaneous_demand",
      data_type = data_types.Int24, read_only = true, read_on_refresh = false,
      from_device = function(value) return value * 10 end, emit = emit.power(),
    }),
    zcl.cluster_attribute(level_cluster, 0x0014, {
      name = "hzc_d726_dimming_speed", data_type = data_types.Uint8, write_type = data_types.Uint8,
      prefer_plain_attribute_write = true,
      numeric_range = { minimum = 1, maximum = 10, step = 1 }, read_on_configure = true,
      suppress_optimistic_state = true, emit = emit.hzcD726DimmingSpeed(),
    }),
    zcl.cluster_attribute(level_cluster, 0xB000, {
      name = "hzc_d726_dimmer_mode", data_type = data_types.Enum8, write_type = data_types.Enum8,
      from_device = function(value) return dimmer_modes[value] end,
      to_device = function(value) return dimmer_mode_values[value] end,
      read_on_configure = true, suppress_optimistic_state = true, emit = emit.hzcD726DimmerMode(),
    }),
    zcl.cluster_attribute(level_cluster, 0x0011, {
      name = "hzc_d726_on_level", data_type = data_types.Uint8, write_type = data_types.Uint8,
      numeric_range = { minimum = 1, maximum = 254, step = 1 },
      to_device = function(value)
        if value == "previous" then return 255 end
        return math.tointeger(value)
      end,
      read_on_configure = true, suppress_optimistic_state = true, emit = emit.hzcD726OnLevel(),
    }),
    zcl.cluster_attribute(level_cluster, options_attribute, {
      name = "hzc_d726_execute_if_off", data_type = data_types.Bitmap8,
      from_device = receive_options, sender = send_execute_if_off,
      read_on_configure = true, suppress_optimistic_state = true, emit = emit.hzcD726ExecuteIfOff(),
    }),
  },
}, {
  device_helpers.create_fingerprint("HZC", "D726-ZG"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-dro"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.lights.hzc_d726_zg", registrations = definitions, }
