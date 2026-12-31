local capabilities = require "st.capabilities"
local cluster_base = require "st.zigbee.cluster_base"
local types = require "st.zigbee.data_types"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local definitions, register = family.definition_registry()
local EP, LEVEL, COLOR = 1, 0x0008, 0x0300
local MIN_MIRED, MAX_MIRED = 153, 370
local PREFIX = "concertmirror08464.adeoZbek30"
local OPTIONS_FIELD = "adeo_zbek_30_level_options"
local effects = {blink = 0, breathe = 1, okay = 2, channel_change = 11, finish_effect = 254, stop_effect = 255}
local power_to = {off = 0, on = 1, toggle = 2, previous = 255}
local power_from = {[0] = "off", [1] = "on", [2] = "toggle", [255] = "previous"}

local function round(value)
  return math.floor(value + 0.5)
end

local function in_range(value, min, max)
  return type(value) == "number" and value >= min and value <= max
end

local function clamp_mired(value)
  return math.max(MIN_MIRED, math.min(MAX_MIRED, value))
end

local function transition(context)
  return math.max(0, math.min(65535, round(context.transition_time or 0)))
end

local function send_hue(device, _, value, context)
  if not in_range(value, 0, 100) then return false end
  return zcl.send_raw_cluster_command(device, COLOR, 0x40,
    string.pack("<I2BI2BB", round(value * 65535 / 100), 0, transition(context), 0, 0), EP)
end

local function send_color(device, _, value, context)
  if type(value) ~= "table" or not in_range(value.hue, 0, 100)
      or not in_range(value.saturation, 0, 100) then return false end
  return zcl.send_raw_cluster_command(device, COLOR, 0x43,
    string.pack("<I2BI2BB", round(value.hue * 65535 / 100), round(value.saturation * 254 / 100),
      transition(context), 0, 0), EP)
end

local function send_xy(device, _, value, context)
  if type(value) ~= "string" or #value > 256 then return false end
  local x, y = value:match("^%s*(%d*%.?%d+)%s*,%s*(%d*%.?%d+)%s*$")
  x, y = tonumber(x), tonumber(y)
  if not in_range(x, 0, 1) or not in_range(y, 0, 1) then return false end
  return zcl.send_raw_cluster_command(device, COLOR, 0x07,
    string.pack("<I2I2I2BB", round(x * 65535), round(y * 65535), transition(context), 0, 0), EP)
end

local function send_effect(device, _, value)
  local effect = effects[value]
  if effect ~= nil then
    return zcl.send_raw_cluster_command(device, 0x0003, 0x40, string.char(effect, 0), EP)
  end
  if value == "colorloop" then
    return zcl.send_raw_cluster_command(device, COLOR, 0x01, string.char(1, 17, 0, 0), EP)
  end
  if value ~= "stop_colorloop" then return false end
  local sent = zcl.send_raw_cluster_command(device, COLOR, 0x01, string.char(0, 1, 0, 0), EP)
  if sent ~= false then
    device.thread:call_with_delay(0.1, function()
      local request = cluster_base.read_attribute(device, types.ClusterId(COLOR), types.AttributeId(0x0000))
      request.body.zcl_body.attr_ids[2] = types.AttributeId(0x0008)
      device:send(request:to_endpoint(EP))
    end)
  end
  return sent
end

local function receive_options(raw, device)
  raw = type(raw) == "table" and raw.value or raw
  device:set_field(OPTIONS_FIELD, raw)
  return raw & 2 ~= 0 and "on" or "off"
end

local function send_dim_to_warm(device, _, value)
  if value ~= "on" and value ~= "off" then return false end
  -- The pinned converter preserves ExecuteIfOff from the last known level options.
  local raw = ((device:get_field(OPTIONS_FIELD) or 0) & 1) | (value == "on" and 2 or 0)
  local request = cluster_base.write_attribute(device, types.ClusterId(LEVEL),
    types.AttributeId(0x000F), types.Bitmap8(raw))
  device:send(request:to_endpoint(EP))
  zcl.read_attribute(device, LEVEL, 0x000F, EP)
  return true
end

local function command(suffix, name, mapping, argument, value)
  return {
    capability_id = PREFIX .. suffix, command_name = name,
    mapping_name = mapping, argument_name = argument, value = value,
  }
end

local temperature_range = {minimum = round(1000000 / MAX_MIRED), maximum = round(1000000 / MIN_MIRED)}
local lamp = {
  profile = "lights-adeo-zbek-30",
  component_to_endpoint_map = {main = EP},
  auto_on_before_light_command = false,
  color_temperature_range = temperature_range,
  configure = function(_, device)
    zcl.read_attribute(device, COLOR, 0x400A, EP)
    local request = cluster_base.read_attribute(device, types.ClusterId(COLOR), types.AttributeId(0x400B))
    request.body.zcl_body.attr_ids[2] = types.AttributeId(0x400C)
    device:send(request:to_endpoint(EP))
  end,
  runtime_start = function(device)
    device:emit_component_event({id = "main"}, capabilities.colorTemperature.colorTemperatureRange({
      value = temperature_range, unit = "K",
    }))
    device:emit_component_event({id = "main"},
      capabilities.statelessPowerToggleButton.availablePowerToggleButtons({"powerToggle"}))
  end,
  capability_commands = {
    {capability_id = "statelessPowerToggleButton", command_name = "setButton",
      mapping_name = "adeo_toggle", argument_name = "button"},
    command("PowerOnBehavior", "setPowerOnBehavior", "adeo_power_on", "powerOnBehavior"),
    command("StartupCct", "setStartupColorTemperature", "adeo_startup_cct", "startupColorTemperature"),
    command("StartupCct", "usePreviousColorTemperature", "adeo_startup_cct", nil, "previous"),
    command("DimToWarm", "setDimToWarm", "adeo_dim_to_warm", "dimToWarm"),
    command("ColorXy", "setColorXy", "adeo_color_xy", "colorXy"),
    command("Effect", "triggerEffect", "adeo_effect", "effect"),
  },
  zcl_clusters = {
    zcl.switch({endpoint = EP, configure_reporting = false}),
    zcl.level({endpoint = EP, configure_reporting = false, to_device = function(value)
      local raw = round(value * 254 / 100)
      return raw == 1 and 2 or raw
    end}),
    zcl.color_temperature({endpoint = EP, configure_reporting = false, to_device = function(value)
      if type(value) ~= "number" or value <= 0 then return nil end
      return clamp_mired(round(1000000 / value))
    end}),
    zcl.color_hue("adeo_current_hue", {endpoint = EP, configure_reporting = false, read_only = true}),
    zcl.color_saturation({endpoint = EP, configure_reporting = false}),
    zcl.color({endpoint = EP, sender = send_color}),
    zcl.cluster_attribute(COLOR, 0x4000, {
      name = "color_hue", endpoint = EP, sender = send_hue, data_type = types.Uint16,
      emit = emit.color_hue(), from_device = function(raw) return round(raw * 100 / 65535) end,
    }),
    zcl.cluster_attribute(0x0006, 0x4003, {
      name = "adeo_power_on", endpoint = EP, data_type = types.Enum8, suppress_optimistic_state = true,
      emit = emit.adeoZbek30PowerOnBehavior(),
      to_device = function(value) return power_to[value] end,
      from_device = function(raw) return power_from[raw] end,
    }),
    zcl.cluster_attribute(COLOR, 0x4010, {
      name = "adeo_startup_cct", endpoint = EP, data_type = types.Uint16, suppress_optimistic_state = true,
      emit = emit.adeoZbek30StartupCct(),
      to_device = function(value)
        if value == "previous" then return 65535 end
        if in_range(value, MIN_MIRED, MAX_MIRED) and value % 1 == 0 then return value end
      end,
      from_device = function(raw)
        if raw == 65535 or in_range(raw, MIN_MIRED, MAX_MIRED) then return raw end
      end,
    }),
    zcl.cluster_attribute(LEVEL, 0x000F, {
      name = "adeo_dim_to_warm", endpoint = EP, data_type = types.Bitmap8, suppress_optimistic_state = true,
      emit = emit.adeoZbek30DimToWarm(), from_device = receive_options, sender = send_dim_to_warm,
    }),
    {name = "adeo_toggle", cluster_id = 0x0006, endpoint = EP, write_only = true,
      sender = function(device, _, value)
        if value ~= "powerToggle" then return false end
        return zcl.send_raw_cluster_command(device, 0x0006, 0x02, "", EP)
      end},
    {name = "adeo_color_xy", cluster_id = COLOR, endpoint = EP, write_only = true, sender = send_xy},
    {name = "adeo_effect", cluster_id = 0x0003, endpoint = EP, write_only = true, sender = send_effect},
  },
}

local receive_xy = emit.adeoZbek30ColorXy()
for _, mapping in ipairs(zcl.color_xy({endpoint = EP})) do
  local receive = mapping.from_device
  if mapping.name == "color_x" or mapping.name == "color_y" then
    mapping.from_device = function(value, device, context, entry)
      receive(value, device, context, entry)
      local x = device:get_field("_zcl_color_xy_1_color_x")
      local y = device:get_field("_zcl_color_xy_1_color_y")
      if x ~= nil and y ~= nil then
        device:emit_component_event({id = "main"}, receive_xy(device, string.format("%.4f,%.4f", x / 65535, y / 65535)))
      end
    end
  end
  lamp.zcl_clusters[#lamp.zcl_clusters + 1] = mapping
end

register(lamp, {family.create_fingerprint("Adeo", "ZBEK-30")})
return {id = "zcl.lights.adeo_zbek_30", registrations = definitions,}
