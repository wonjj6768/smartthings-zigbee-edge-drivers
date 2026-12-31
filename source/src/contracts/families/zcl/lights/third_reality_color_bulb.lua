local capabilities = require "st.capabilities"
local cluster_base = require "st.zigbee.cluster_base"
local types = require "st.zigbee.data_types"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local definitions, register = family.definition_registry()
local EP, COLOR = 1, 0x0300
local MIN_MIRED, MAX_MIRED = 142, 454
local PREFIX = "concertmirror08464.trColorBulb"
local power_to = {off = 0, on = 1, toggle = 2, previous = 255}
local power_from = {[0] = "off", [1] = "on", [2] = "toggle", [255] = "previous"}

local function round(value)
  return math.floor(value + 0.5)
end

local function send_xy(device, _, value)
  if type(value) ~= "string" then return false end
  local x, y = value:match("^%s*(%d*%.?%d+)%s*,%s*(%d*%.?%d+)%s*$")
  x, y = tonumber(x), tonumber(y)
  if x == nil or y == nil or x > 1 or y > 1 then return false end
  return zcl.send_raw_cluster_command(device, COLOR, 0x07,
    string.pack("<I2I2I2BB", round(x * 65535), round(y * 65535), 0, 0, 0), EP)
end

local function send_effect(device, _, value)
  if value == "colorloop" then
    return zcl.send_raw_cluster_command(device, COLOR, 0x01, "\x01\x11\x00\x00", EP)
  end
  if value ~= "stop_colorloop" then return false end
  local sent = zcl.send_raw_cluster_command(device, COLOR, 0x01, "\x00\x01\x00\x00", EP)
  if sent ~= false then
    device.thread:call_with_delay(0.1, function()
      local request = cluster_base.read_attribute(device, types.ClusterId(COLOR), types.AttributeId(0x0000))
      request.body.zcl_body.attr_ids[2] = types.AttributeId(0x0008)
      device:send(request:to_endpoint(EP))
    end)
  end
  return sent
end

local function command(suffix, name, mapping, argument)
  return {
    capability_id = PREFIX .. suffix, command_name = name,
    mapping_name = mapping, argument_name = argument,
  }
end

local temperature_range = {minimum = round(1000000 / MAX_MIRED), maximum = round(1000000 / MIN_MIRED)}
local bulb = {
  profile = "lights-third-reality-color-bulb",
  component_to_endpoint_map = {main = EP},
  auto_on_before_light_command = false,
  color_temperature_range = temperature_range,
  runtime_start = function(device)
    device:emit_component_event({id = "main"}, capabilities.colorTemperature.colorTemperatureRange({
      value = temperature_range, unit = "K",
    }))
  end,
  capability_commands = {
    command("ColorXy", "setColorXy", "tr_color_bulb_xy", "colorXy"),
    command("PowerOnBehavior", "setPowerOnBehavior", "tr_color_bulb_power_on", "powerOnBehavior"),
    command("StartupCct", "setStartupColorTemperature", "tr_color_bulb_startup_cct", "startupColorTemperature"),
    command("Effect", "triggerEffect", "tr_color_bulb_effect", "effect"),
  },
  zcl_clusters = {
    zcl.switch({endpoint = EP, configure_reporting = false}),
    zcl.level({endpoint = EP, configure_reporting = false}),
    zcl.color_temperature({endpoint = EP, configure_reporting = false, to_device = function(value)
      if type(value) ~= "number" or value <= 0 then return nil end
      return math.max(MIN_MIRED, math.min(MAX_MIRED, round(1000000 / value)))
    end}),
    zcl.color_hue({endpoint = EP, configure_reporting = false}),
    zcl.color_saturation({endpoint = EP, configure_reporting = false}),
    zcl.color({endpoint = EP}),
    zcl.cluster_attribute(COLOR, 0x400A, {
      endpoint = EP, read_only = true, read_on_configure = true, data_type = types.Bitmap16,
    }),
    zcl.cluster_attribute(COLOR, 0x400B, {
      endpoint = EP, read_only = true, read_on_configure = true, data_type = types.Uint16,
    }),
    zcl.cluster_attribute(COLOR, 0x400C, {
      endpoint = EP, read_only = true, read_on_configure = true, data_type = types.Uint16,
    }),
    zcl.cluster_attribute(0x0006, 0x4003, {
      name = "tr_color_bulb_power_on", endpoint = EP, data_type = types.Enum8, suppress_optimistic_state = true,
      emit = emit.trColorBulbPowerOnBehavior(),
      to_device = function(value) return power_to[value] end,
      from_device = function(value) return power_from[value] end,
    }),
    zcl.cluster_attribute(COLOR, 0x4010, {
      name = "tr_color_bulb_startup_cct", endpoint = EP, data_type = types.Uint16, suppress_optimistic_state = true,
      emit = emit.trColorBulbStartupCct(),
      to_device = function(value)
        if type(value) == "number" and value % 1 == 0 and value >= MIN_MIRED and value <= MAX_MIRED then return value end
      end,
      from_device = function(value)
        if value >= MIN_MIRED and value <= MAX_MIRED then return value end
      end,
    }),
    {name = "tr_color_bulb_xy", cluster_id = COLOR, endpoint = EP, write_only = true, sender = send_xy},
    {name = "tr_color_bulb_effect", cluster_id = COLOR, endpoint = EP, write_only = true, sender = send_effect},
  },
}

local xy_event = emit.trColorBulbColorXy()
for _, mapping in ipairs(zcl.color_xy({endpoint = EP})) do
  if mapping.name ~= "color_mode" then
    local receive = mapping.from_device
    mapping.from_device = function(value, device, context, matched)
      if value == 0xFFFF then return end
      receive(value, device, context, matched)
      local x = device:get_field("_zcl_color_xy_1_color_x")
      local y = device:get_field("_zcl_color_xy_1_color_y")
      if x ~= nil and y ~= nil then
        local coordinate = string.format("%.4f,%.4f", x / 65535, y / 65535)
        device:emit_component_event({id = "main"}, xy_event(device, coordinate))
      end
    end
  end
  bulb.zcl_clusters[#bulb.zcl_clusters + 1] = mapping
end

register(bulb, {
  family.create_fingerprint("Thirdreality", "3RCB01057Z"),
})

register(bulb, {
  family.create_fingerprint("Third Reality, Inc", "3RCB01057Z"),
  family.create_fingerprint("Third Reality, Inc", "3RCB02070Z"),
  family.create_fingerprint("Third Reality, Inc", "3RCB1095Z"),
  family.create_fingerprint("Third Reality, Inc", "3RCB1097Z"),
  family.create_fingerprint("Third Reality, Inc", "3RCB1106Z"),
})

return {id = "zcl.lights.third_reality_color_bulb", registrations = definitions,}
