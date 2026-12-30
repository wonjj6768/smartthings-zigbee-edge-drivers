local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"
local cluster_base = require "st.zigbee.cluster_base"
local types = require "st.zigbee.data_types"
local family = require "contracts.helpers.family"
local zcl_helpers = require "contracts.helpers.zcl"
local emit = require "capabilities.events.all"

local definitions, register = family.definition_registry()
local EP, COLOR, LEVEL = 1, 0x0300, 0x0008
local MIN_MIRED, MAX_MIRED = 153, 370
local PHYSICAL_MIN, PHYSICAL_MAX = "awox_eglo_cct_min", "awox_eglo_cct_max"
local PENDING_DIM_TO_WARM = "awox_eglo_pending_dim_to_warm"
local DIM_TO_WARM_SEQUENCE = "awox_eglo_dim_to_warm_sequence"
local LEVEL_OPTIONS = 0x000F
local DIM_TO_WARM_BIT = 0x02
local READ_RESPONSE_TIMEOUT = 10
local PREFIX = "concertmirror08464.awoxEglo"

local function kelvin(mired)
  return math.floor(1000000 / mired + 0.5)
end

local function bounds(device)
  local minimum = device:get_field(PHYSICAL_MIN) or MIN_MIRED
  local maximum = device:get_field(PHYSICAL_MAX) or MAX_MIRED
  if minimum > maximum then return MIN_MIRED, MAX_MIRED end
  return minimum, maximum
end

local function clamp_mired(device, value)
  local minimum, maximum = bounds(device)
  return math.max(minimum, math.min(maximum, value))
end

local function emit_range(device)
  local minimum, maximum = bounds(device)
  device:emit_component_event({ id = "main" }, capabilities.colorTemperature.colorTemperatureRange({
    value = { minimum = kelvin(maximum), maximum = kelvin(minimum) }, unit = "K",
  }))
end

local function physical_bound(attribute, field)
  return zcl.cluster_attribute(COLOR, attribute, {
    endpoint = EP, data_type = types.Uint16, read_only = true, read_on_refresh = false,
    handler = function(device, value)
      if value > 0 and value < 0xFFFF and device:get_field(field) ~= value then
        device:set_field(field, value, { persist = true })
        emit_range(device)
      end
    end,
  })
end

local function set_color_temperature(device, _, value, context)
  if type(value) ~= "number" or value <= 0 then return false end
  local mired = clamp_mired(device, math.floor(1000000 / value + 0.5))
  return zcl.send_raw_cluster_command(device, COLOR, 0x0A,
    string.pack("<I2I2BB", mired, context.transition_time or 0, 0, 0), EP)
end

local power_from = { [0] = "off", [1] = "on", [2] = "toggle", [255] = "previous" }
local power_to = { off = 0, on = 1, toggle = 2, previous = 255 }
local dim_to_warm_flags = { off = 0, on = DIM_TO_WARM_BIT }

local function set_dim_to_warm(device, _, value)
  local flag = dim_to_warm_flags[value]
  if flag == nil then return false end
  local sequence = (device:get_field(DIM_TO_WARM_SEQUENCE) or 0) % 255 + 1
  local request = cluster_base.read_attribute(device, types.ClusterId(LEVEL), types.AttributeId(LEVEL_OPTIONS))
  request.body.zcl_header.seqno = types.Uint8(sequence)
  device:set_field(DIM_TO_WARM_SEQUENCE, sequence)
  device:set_field(PENDING_DIM_TO_WARM, { flag = flag, sequence = sequence, expires = os.time() + READ_RESPONSE_TIMEOUT })
  device:send(request:to_endpoint(EP))
  return true
end

local function is_bitmap8_options_response(context)
  local rx = context and context.zb_rx
  local records = rx and rx.body and rx.body.zcl_body and rx.body.zcl_body.attr_records
  if type(records) == "table" then
    for _, record in ipairs(records) do
      if record.attr_id and record.attr_id.value == LEVEL_OPTIONS then
        return record.data_type and record.data_type.value == types.Bitmap8.ID
      end
    end
  end

  local typed = context and context.typed_value
  return type(typed) == "table" and typed.ID == types.Bitmap8.ID
end

local function receive_options(value, device, context)
  if not is_bitmap8_options_response(context) then return nil end
  if type(value) == "table" then value = value.value end
  local pending = device:get_field(PENDING_DIM_TO_WARM)
  local rx = context.zb_rx
  local header = rx and rx.body and rx.body.zcl_header
  if pending and os.time() >= pending.expires then
    device:set_field(PENDING_DIM_TO_WARM, nil)
  elseif pending and header and header.cmd.value == 0x01 and header.seqno.value == pending.sequence then
    device:set_field(PENDING_DIM_TO_WARM, nil)
    local updated = (value & ~DIM_TO_WARM_BIT) | pending.flag
    if updated ~= value then
      local request = cluster_base.write_attribute(device, types.ClusterId(LEVEL),
        types.AttributeId(LEVEL_OPTIONS), types.Bitmap8(updated))
      device:send(request:to_endpoint(EP))
    end
  end
  return (value & DIM_TO_WARM_BIT) ~= 0 and "on" or "off"
end

register({
  profile = "lights-awox-eglo-zmb-tw",
  component_to_endpoint_map = { main = EP },
  auto_on_before_light_command = false,
  color_temperature_range = { minimum = kelvin(MAX_MIRED), maximum = kelvin(MIN_MIRED) },
  runtime_start = emit_range,
  configure = function(_, device)
    zcl.read_attribute(device, COLOR, 0x400A, EP)
    local request = cluster_base.read_attribute(device, types.ClusterId(COLOR), types.AttributeId(0x400B))
    request.body.zcl_body.attr_ids[2] = types.AttributeId(0x400C)
    device:send(request:to_endpoint(EP))
  end,
  protocol_writers = { awox_eglo_identify = zcl_helpers.identify },
  capability_commands = {
    { capability_id = PREFIX .. "Identify", command_name = "identify",
      mapping_name = "awox_eglo_identify", value = 3 },
    { capability_id = PREFIX .. "Identify", command_name = "setIdentifyTime",
      mapping_name = "awox_eglo_identify", argument_name = "identifyTime" },
    { capability_id = PREFIX .. "StartupCct", command_name = "usePreviousColorTemperature",
      mapping_name = "awox_eglo_startup_cct", value = "previous" },
  },
  zcl_clusters = {
    zcl.switch({ endpoint = EP, configure_reporting = false }),
    zcl.level({ endpoint = EP, configure_reporting = false }),
    zcl.color_temperature({
      endpoint = EP, configure_reporting = false, sender = set_color_temperature,
      from_device = function(value)
        if value > 0 and value < 65535 then return kelvin(value) end
      end,
    }),
    physical_bound(0x400B, PHYSICAL_MIN),
    physical_bound(0x400C, PHYSICAL_MAX),
    zcl.cluster_attribute(0x0006, 0x4003, {
      name = "awox_eglo_power_on_behavior", endpoint = EP, data_type = types.Enum8,
      from_device = function(value) return power_from[value] end,
      to_device = function(value) return power_to[value] end,
      emit = emit.awoxEgloPowerOnBehavior(), suppress_optimistic_state = true,
    }),
    zcl.cluster_attribute(COLOR, 0x4010, {
      name = "awox_eglo_startup_cct", endpoint = EP, data_type = types.Uint16,
      numeric_range = { minimum = MIN_MIRED, maximum = MAX_MIRED, step = 1, unit = "mired" },
      to_device = function(value, device)
        if value == "previous" then return 65535 end
        return clamp_mired(device, value)
      end,
      from_device = function(value)
        if value == 65535 or (value >= MIN_MIRED and value <= MAX_MIRED) then return value end
      end,
      emit = emit.awoxEgloStartupCct(), suppress_optimistic_state = true,
    }),
    zcl.cluster_attribute(LEVEL, LEVEL_OPTIONS, {
      name = "awox_eglo_dim_to_warm", endpoint = EP, data_type = types.Bitmap8,
      from_device = receive_options, sender = set_dim_to_warm,
      emit = emit.awoxEgloDimToWarm(), suppress_optimistic_state = true,
    }),
  },
}, { family.create_fingerprint("AwoX", "EGLO-ZMB-TW") })

return { id = "zcl.lights.awox_eglo_zmb_tw", registrations = definitions, }
