local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local family = require "contracts.helpers.family"
local zcl_device = require "contracts.helpers.zcl"
local zcl = require "protocol.zcl"

local IDENTIFY = "concertmirror08464.halemeierMw2RemoteIdentify"
local POWER, SCENES, ON_OFF, LEVEL, COLOR = 0x0001, 0x0005, 0x0006, 0x0008, 0x0300
local components = { "main", "channel2", "channel3", "channel4" }
local output_clusters = { SCENES, ON_OFF, LEVEL, COLOR }

local function decode_action(name, body, data)
  local function field(key) return body[key] and body[key].value end
  if type(name) == "function" then return name(field, data) end
  return name
end

local function level_target(field, data)
  data.action_level = field("level")
  data.action_transition_time = field("transition_time") / 10
  return "brightness_move_to_level"
end

local function level_move(field, data)
  data.action_rate = field("rate")
  return field("move_mode") == 1 and "brightness_move_down" or "brightness_move_up"
end

local function step(prefix, up_mode, temperature)
  return function(field, data)
    local mode = field("step_mode")
    local up = up_mode == nil and mode ~= 1 or mode == up_mode
    data.action_step_size = field("step_size")
    data.action_transition_time = field("transition_time") / 10
    if temperature then data.action_color_temperature_delta = up and data.action_step_size or -data.action_step_size end
    return prefix .. (up and "up" or "down")
  end
end

local level_step = step("brightness_step_")
local color_move_actions = { [0] = "color_temperature_move_stop", [1] = "color_temperature_move_up", [3] = "color_temperature_move_down" }
local hue_move_actions = { [1] = "hue_move", [3] = "hue_down" }
local loop_actions = { [0] = "deactivate", [1] = "activate_from_color_loop_start_enhanced_hue", [2] = "activate_from_enhanced_current_hue" }

local function round(value, digits)
  local scale = 10 ^ digits
  return math.floor(value * scale + 0.5) / scale
end

local function scene_action(prefix)
  return function(field)
    local scene = field("scene_id")
    if scene ~= nil then return prefix .. scene end
  end
end

-- Match the pinned command converters, including the parameters carried with an action.
local actions = {
  [ON_OFF] = { [0] = "off", [1] = "on", [2] = "toggle", [0x40] = "off" },
  [SCENES] = {
    [0] = "add", [2] = "remove", [3] = "remove_all",
    [4] = scene_action("store_"), [5] = scene_action("recall_"),
  },
  [LEVEL] = {
    [0] = level_target, [1] = level_move, [2] = level_step, [3] = "brightness_stop",
    [4] = level_target, [5] = level_move, [6] = level_step, [7] = "brightness_stop",
  },
  [COLOR] = {
    [0x00] = function(field, data)
      data.action_hue = field("hue")
      data.action_direction = field("direction") == 0 and "decrement" or "increment"
      data.action_transition_time = field("transition_time") / 10
      return "move_to_hue"
    end,
    [0x01] = function(field, data)
      data.action_rate = field("rate")
      return hue_move_actions[field("move_mode")] or "hue_stop"
    end,
    [0x02] = step("color_hue_step_", 1),
    [0x03] = function(field, data)
      data.action_saturation = field("saturation")
      data.action_transition_time = field("transition_time")
      return "move_to_saturation"
    end,
    [0x05] = step("color_saturation_step_", 1),
    [0x06] = function(field, data)
      data.action_hue = field("hue")
      data.action_saturation = field("saturation")
      data.action_transition_time = field("transition_time")
      return "move_to_hue_and_saturation"
    end,
    [0x07] = function(field, data)
      data.action_color = { x = round(field("color_x") / 65535, 3), y = round(field("color_y") / 65535, 3) }
      data.action_transition_time = field("transition_time")
      return "color_move"
    end,
    [0x0A] = function(field, data)
      data.action_color_temperature = field("color_temperature_mireds")
      data.action_transition_time = field("transition_time")
      return "color_temperature_move"
    end,
    [0x43] = function(field, data)
      data.action_enhanced_hue = field("enhanced_hue")
      data.action_hue = round(data.action_enhanced_hue * 360 / 65535, 1)
      data.action_saturation = field("saturation")
      data.action_transition_time = field("transition_time")
      return "enhanced_move_to_hue_and_saturation"
    end,
    [0x44] = function(field, data)
      local flags = field("update_flags")
      data.action_update_flags = {
        action = flags & 1 ~= 0, direction = flags & 2 ~= 0,
        time = flags & 4 ~= 0, start_hue = flags & 8 ~= 0,
      }
      data.action_action = loop_actions[field("action")]
      data.action_direction = field("direction") == 0 and "decrement" or "increment"
      data.action_time = field("time")
      data.action_start_hue = field("start_hue")
      return "color_loop_set"
    end,
    [0x47] = "stop_move_step",
    [0x4B] = function(field, data)
      data.action_rate = field("rate")
      data.action_minimum = field("color_temperature_minimum_mireds")
      data.action_maximum = field("color_temperature_maximum_mireds")
      return color_move_actions[field("move_mode")]
    end,
    [0x4C] = step("color_temperature_step_", 1, true),
  },
}

local function receive(device, rx)
  local address, header = rx.address_header, rx.body.zcl_header
  local commands = actions[address.cluster.value]
  local endpoint = address.src_endpoint.value
  local component = components[endpoint]
  if not commands or not component or not header or address.profile.value ~= 0x0104 then return end
  local frame = header.frame_ctrl
  if not frame:is_cluster_specific_set() or frame:is_direction_set() or frame:is_mfg_specific_set() then return end
  local decoder = commands[header.cmd.value]
  if not decoder then return end

  local data = {}
  local action = decode_action(decoder, rx.body.zcl_body, data)
  if not action or zcl_device.duplicate_transaction(device, endpoint, header.seqno.value, "halemeierMw2Transactions") then return end
  local group = address.dest_addr.value
  if group >= 1 and group <= 0xFFF7 then data.action_group = group end
  local capability = capabilities.get_capability_definition("concertmirror08464.halemeierMw2RemoteAction", 1)
  device:emit_component_event({ id = component }, capability.action(action .. "_" .. endpoint, {
    state_change = true, data = next(data) and data or nil,
  }))
end

local function configure(driver, device)
  local hub = driver.environment_info.hub_zigbee_eui
  -- Pinned m.battery() configures only the first Power Configuration server.
  local battery_endpoint = device:get_endpoint(POWER)
  zcl.bind_cluster(device, POWER, hub, battery_endpoint)
  zcl.configure_reporting(device, {
    cluster = POWER, attribute = 0x0021, data_type = types.Uint8,
    minimum_interval = 3600, maximum_interval = 65000, reportable_change = types.Uint8(10),
  }, battery_endpoint, { auto_endpoint = true })
  zcl.read_attribute(device, POWER, 0x0021, battery_endpoint)

  for _, endpoint in pairs(device.zigbee_endpoints) do
    if components[endpoint.id] then
      for _, cluster in ipairs(output_clusters) do
        zcl.bind_cluster(device, cluster, hub, endpoint.id)
      end
    end
  end
end

local registrations, register = family.definition_registry()
register({
  profile = "controls-halemeier-ha-zgmw2-s",
  package_group = "controls",
  magic_packet = false,
  initial_custom_state_query = false,
  query_on_announce = false,
  zcl_configure = false,
  component_to_endpoint_map = { main = 1, channel2 = 2, channel3 = 3, channel4 = 4 },
  zcl_clusters = {
    zcl.cluster_attribute(POWER, 0x0021, {
      name = "battery", read_only = true, data_type = types.Uint8,
      configure_reporting = false, read_on_configure = false, read_on_refresh = false,
      from_device = function(value, _, context)
        if components[context.src_endpoint] and type(value) == "number" and value >= 0 and value <= 200 then
          return value / 2
        end
      end,
      handler = function(device, value)
        device:emit_event(capabilities.battery.battery(math.floor(value + 0.5), { data = { percentage = value } }))
      end,
    }),
  },
  zigbee_message_handler = receive,
  configure = configure,
  parent_refresh = function(device)
    local endpoint = device:get_endpoint(POWER)
    zcl.read_attribute(device, POWER, 0x0021, endpoint)
    zcl.read_attribute(device, POWER, 0x0020, endpoint)
    return true
  end,
  capability_commands = {
    { capability_id = IDENTIFY, command_name = "identify", mapping_name = "halemeier_mw2_identify", value = 3 },
    { capability_id = IDENTIFY, command_name = "setIdentifyTime", mapping_name = "halemeier_mw2_identify", argument_name = "identifyTime" },
  },
  protocol_writers = { halemeier_mw2_identify = zcl_device.identify },
}, { family.create_fingerprint("Halemeier GmbH", "HA-ZGMW2-S") })

return { id = "zcl.controls.halemeier_ha_zgmw2_s", registrations = registrations, }
