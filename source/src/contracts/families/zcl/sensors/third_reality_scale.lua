-- ZHC3602110: third_reality.ts1927..2023 and scale_weight353..378.
-- One captured raw pair; EP1 ordinary ZCL headers. Node descriptor0x1407 is
-- identity evidence, not permission to add a manufacturer-specific header.
local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local log = require "log"

local definitions, register = family.definition_registry()
local SCALE_CLUSTER = 0xFF0C

local function is_target(device)
  return device:get_manufacturer() == "Third Reality, Inc" and device:get_model() == "3RKS030Z"
end

local function integer(value, minimum, maximum)
  return type(value) == "number" and value % 1 == 0 and value >= minimum and value <= maximum
end

local function receive_type(device, context, cluster, attribute, data_type)
  if not is_target(device) or type(context) ~= "table" or context.mfg_code ~= nil then return false end
  local message = context.zb_rx
  local address = message and message.address_header
  local header = message and message.body and message.body.zcl_header
  if not address or not header or address.profile.value ~= 0x0104 or address.cluster.value ~= cluster or
      address.src_endpoint.value ~= 1 or header.frame_ctrl:get_frame_type() ~= 0 or
      not header.frame_ctrl:is_direction_set() or header.frame_ctrl:is_mfg_specific_set() or
      (header.cmd.value ~= 0x01 and header.cmd.value ~= 0x0A) then return false end
  local expected = device:get_short_address()
  if type(expected) == "string" then expected = tonumber(expected, 16) end
  if address.src_addr.value ~= expected then return false end
  local body = message.body.zcl_body
  local typed = context.typed_value
  if type(typed) ~= "table" or typed.ID ~= data_type.ID or not body then return false end
  for _, record in ipairs(body.attr_records or {}) do
    if record.attr_id.value == attribute and rawequal(record.data, typed) then
      return (not record.status or record.status.value == 0) and
        record.data_type ~= nil and record.data_type.value == data_type.ID
    end
  end
  return false
end

local function weight_from_device(value, device, context)
  if receive_type(device, context, SCALE_CLUSTER, 0x0001, types.Int16) and
      integer(value, -32768, 32767) then return value end
end

local function battery_from_device(value, device, context)
  if receive_type(device, context, 0x0001, 0x0021, types.Uint8) and integer(value, 0, 200) then
    return value / 2
  end
end

local function emit_weight(device, grams)
  local total_ounces = grams / 28.3495
  local pounds = math.floor(total_ounces / 16)
  -- JavaScript % is a truncating remainder. Lua % would change negative tare
  -- reports, so retain the pinned converter's math.fmod-equivalent behavior.
  local ounces = tonumber(string.format("%.2f", math.fmod(total_ounces, 16)))
  if ounces == 0 then ounces = 0 end -- JavaScript interpolation renders -0 as0.
  local text = tostring(pounds) .. "lb " .. string.format("%.15g", ounces) .. "oz"
  local measured = capabilities.get_capability_definition("concertmirror08464.thirdScaleGrams", 1)
  local imperial = capabilities.get_capability_definition("concertmirror08464.thirdScaleImperial", 1)
  return { measured.weight({ value = grams, unit = "g" }), imperial.poundOunce(text) }
end

local function emit_battery(device, value)
  local capability = capabilities.get_capability_definition("concertmirror08464.thirdScaleBattery", 1)
  return capability.batteryPercent({ value = value, unit = "%" })
end

local function send_command(device, value, command, command_id, has_weight)
  if not is_target(device) or not command or (command.component ~= nil and command.component ~= "main") then
    return false
  end
  if has_weight and not integer(value, 0, 255) then return false end
  local payload = has_weight and string.char(value) or ""
  local sent = zcl.send_raw_cluster_command(device, SCALE_CLUSTER, command_id, payload, 1) == true
  if sent then
    log.info(string.format("3RKS030Z command0x%02X sent; no device state inferred", command_id))
  end
  return sent
end

register({
  profile = "sensors-third-reality-scale",
  package_group = "zcl-sensors-4",
  initial_custom_state_query = false,
  zcl_clusters = {
    zcl.cluster_attribute(SCALE_CLUSTER, 0x0001, {
      name = "third_scale_weight", endpoint = 1, data_type = types.Int16, read_only = true,
      read_on_configure = false, read_on_refresh = false,
      minimum_interval = 0, maximum_interval = 3600, reportable_change = 1,
      from_device = weight_from_device, emit = emit_weight,
    }),
    zcl.cluster_attribute(0x0001, 0x0021, {
      name = "third_scale_battery", endpoint = 1, data_type = types.Uint8, read_only = true,
      read_on_configure = true, read_on_refresh = true,
      minimum_interval = 3600, maximum_interval = 65000, reportable_change = 10,
      from_device = battery_from_device, emit = emit_battery,
    }),
    -- m.battery's explicit getter also attempts batteryVoltage even when its
    -- voltage expose is disabled. Preserve that refresh query without inventing
    -- a voltage state, automatic voltage report, or configure-time voltage read.
    zcl.cluster_attribute(0x0001, 0x0020, {
      name = "third_scale_battery_voltage_get", endpoint = 1, data_type = types.Uint8, read_only = true,
      read_on_configure = false, read_on_refresh = true,
      from_device = function() return nil end,
    }),
  },
  capability_commands = {
    { capability_id = "concertmirror08464.thirdScaleTare", command_name = "reset", mapping_name = "third_scale_reset" },
    { capability_id = "concertmirror08464.thirdScaleStartReports", command_name = "start",
      mapping_name = "third_scale_start_reports" },
    { capability_id = "concertmirror08464.thirdScaleStopReports", command_name = "stop",
      mapping_name = "third_scale_stop_reports" },
    { capability_id = "concertmirror08464.thirdScaleSetWeight", command_name = "setWeight", argument_name = "weight",
      mapping_name = "third_scale_set_weight" },
    { capability_id = "concertmirror08464.thirdScaleConvert", command_name = "convert",
      mapping_name = "third_scale_convert" },
  },
  protocol_writers = {
    third_scale_reset = function(device, value, command) return send_command(device, value, command, 0x00, false) end,
    third_scale_start_reports = function(device, value, command) return send_command(device, value, command, 0x01, false) end,
    third_scale_stop_reports = function(device, value, command) return send_command(device, value, command, 0x02, false) end,
    third_scale_set_weight = function(device, value, command) return send_command(device, value, command, 0x03, true) end,
    third_scale_convert = function(device, value, command) return send_command(device, value, command, 0x04, false) end,
  },
  -- zcl.start_configuration registers these two attributes. API16 configure()
  -- binds each server on EP1 before configuring it, once per cluster.
}, {
  family.create_fingerprint("Third Reality, Inc", "3RKS030Z"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zeh"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.sensors.third_reality_scale", registrations = definitions, }
