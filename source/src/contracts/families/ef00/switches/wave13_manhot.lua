-- Frozen Zigbee2MQTT v26.99.0: src/devices/manhot.ts:34-758.

local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local device_helpers = require "contracts.helpers.family"

local converter = tuya.converter
local device_definitions, register_device_definition = device_helpers.definition_registry()

local WORDS = {
  "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight",
}
local LOWER_WORDS = {
  "one", "two", "three", "four", "five", "six", "seven", "eight",
}
local COLORS = {
  red = 0,
  orange = 1,
  green = 2,
  cyan = 3,
  blue = 4,
  purple = 5,
  magenta = 6,
  cold_white = 7,
  warm_yellow = 8,
}

local function custom(name)
  return assert(emit[name], "missing Wave13 custom emitter: " .. name)()
end

local function state_dp(index)
  return index <= 6 and index or index + 107
end

local function countdown_dp(index)
  return index <= 6 and index + 6 or index + 109
end

local function component(index)
  return index == 1 and "main" or ("switch" .. tostring(index))
end

local function append(definition, mapping)
  definition.datapoints[#definition.datapoints + 1] = mapping
end

local function build_mh(profile, capability_prefix, mapping_prefix, gangs)
  local definition = {
    profile = profile,
    package_group = "screen-switch",
    magic_packet = true,
    query_on_configure = false,
    respond_to_mcu_version_response = true,
    datapoints = {},
    component_to_endpoint_map = {},
    endpoint_to_component_map = {[1] = "main"},
  }

  for index = 1, gangs do
    definition.component_to_endpoint_map[component(index)] = 1
    append(definition, tuya.dp_on_off(state_dp(index), {
      name = "switch",
      component = component(index),
      endpoint = 1,
      emit = emit.switch(),
    }))
  end

  for index = 1, gangs do
    append(definition, tuya.dp_numeric(countdown_dp(index), {
      name = mapping_prefix .. "_countdown_" .. LOWER_WORDS[index],
      emit = custom(capability_prefix .. "Countdown" .. WORDS[index]),
    }))
  end

  append(definition, tuya.dp_enum(14, {
    name = mapping_prefix .. "_relay_status",
    converter = converter.lookup_from_to({ off = 0, on = 1, memory = 2 }),
    emit = custom(capability_prefix .. "RelayStatus"),
  }))
  append(definition, tuya.dp_enum(15, {
    name = mapping_prefix .. "_light_mode",
    converter = converter.lookup_from_to({ none = 0, relay = 1, pos = 2 }),
    emit = custom(capability_prefix .. "LightMode"),
  }))
  append(definition, tuya.dp_binary(16, {
    name = mapping_prefix .. "_backlight_switch",
    converter = converter.lookup_from_to({ ON = true, OFF = false }),
    emit = custom(capability_prefix .. "BacklightSwitch"),
  }))
  append(definition, tuya.dp_numeric(101, {
    name = mapping_prefix .. "_backlight_lightness",
    emit = custom(capability_prefix .. "BacklightLightness"),
  }))
  append(definition, tuya.dp_enum(102, {
    name = mapping_prefix .. "_on_color",
    converter = converter.lookup_from_to(COLORS),
    emit = custom(capability_prefix .. "OnColor"),
  }))
  append(definition, tuya.dp_enum(103, {
    name = mapping_prefix .. "_off_color",
    converter = converter.lookup_from_to(COLORS),
    emit = custom(capability_prefix .. "OffColor"),
  }))
  append(definition, tuya.dp_numeric(104, {
    name = mapping_prefix .. "_displayoff_delay",
    emit = custom(capability_prefix .. "DisplayOffDelay"),
  }))
  append(definition, tuya.dp_binary(105, {
    name = mapping_prefix .. "_child_lock",
    converter = converter.lookup_from_to({ ON = true, OFF = false }),
    emit = custom(capability_prefix .. "ChildLock"),
  }))

  for index = 1, gangs do
    append(definition, tuya.dp_string(105 + index, {
      name = mapping_prefix .. "_switch_name_" .. LOWER_WORDS[index],
      emit = custom(capability_prefix .. "SwitchName" .. WORDS[index]),
    }))
  end

  if gangs > 1 then
    local press_values = { disable = 0 }
    for index = 1, gangs do press_values["press_switch_" .. tostring(index)] = index end
    append(definition, tuya.dp_enum(118, {
      name = mapping_prefix .. "_press_on_function",
      converter = converter.lookup_from_to(press_values),
      emit = custom(capability_prefix .. "PressOnFunction"),
    }))
    append(definition, tuya.dp_enum(119, {
      name = mapping_prefix .. "_press_off_function",
      converter = converter.lookup_from_to(press_values),
      emit = custom(capability_prefix .. "PressOffFunction"),
    }))
  end

  return definition
end

local definitions = {
  {
    build_mh("switches-wave13-manhot-mh03-1", "mhOne", "mh_one", 1),
    { "_TZE284_ncc7uahd", "_TZE28C1000000_ncc7uahd" },
  },
  {
    build_mh("switches-wave13-manhot-mh03-2", "mhTwo", "mh_two", 2),
    { "_TZE284_dnhhp8ew", "_TZE28C1000000_dnhhp8ew" },
  },
  {
    build_mh("switches-wave13-manhot-mh03-3", "mhThree", "mh_three", 3),
    { "_TZE284_59dz7ioi", "_TZE28C1000000_59dz7ioi" },
  },
  {
    build_mh("switches-wave13-manhot-mh03-4", "mhFour", "mh_four", 4),
    { "_TZE284_esnu2jxv", "_TZE28C1000000_esnu2jxv" },
  },
  {
    build_mh("switches-wave13-manhot-mh03-6", "mhSix", "mh_six", 6),
    {
      "_TZE284_zykra2yj",
      "_TZE28C1000000_zykra2yj",
      "_TZE284_wkvfb2ld",
      "_TZE28C1000000_wkvfb2ld",
    },
  },
  {
    build_mh("switches-wave13-manhot-mh03-8", "mhEight", "mh_eight", 8),
    {
      "_TZE284_hwv3by9k",
      "_TZE28C1000000_hwv3by9k",
      "_TZE284_4ngwn2pj",
      "_TZE28C1000000_4ngwn2pj",
    },
  },
}

-- Issue 60. The original six parent switches remain the authority for routines.
-- Child keys are logical relay numbers, not endpoint numbers or DALI hex keys.
local six, six_manufacturers = definitions[5][1], definitions[5][2]
local CARD = "concertmirror08464.mhSixAddCard"
local CHILD_PROFILE = "switches-wave13-manhot-mh03-6-child"
local PREFIX = "mh03-6z:"
local PENDING = "_mh_six_pending_"
local QUERY = "_mh_six_query"
local event = emit.switch()

local function six_parent(parent)
  if type(parent) ~= "table" or not parent.id or parent.parent_device_id or
      parent.parent_assigned_child_key or type(parent.get_model) ~= "function" or
      type(parent.get_manufacturer) ~= "function" or parent:get_model() ~= "TS0601" or
      type(parent.get_child_by_parent_assigned_key) ~= "function" then return false end
  local manufacturer = parent:get_manufacturer()
  for _, exact in ipairs(six_manufacturers) do
    if manufacturer == exact then return true end
  end
  return false
end

local function card_channel(parent, child)
  if not six_parent(parent) or type(child) ~= "table" or not child.id or child.id == parent.id or
      child.parent_device_id ~= parent.id then return nil end
  local key = child.parent_assigned_child_key
  local channel = type(key) == "string" and key:match("^mh03%-6z:([2-6])$")
  if not channel then return nil end
  local bound = parent:get_child_by_parent_assigned_key(key)
  if not bound or bound.id ~= child.id then return nil end
  local components = child.profile and child.profile.components
  if type(components) ~= "table" or not components.main or
      type(child.supports_capability_by_id) ~= "function" then return nil end
  for id in pairs(components) do if id ~= "main" then return nil end end
  if not child:supports_capability_by_id("switch", "main") or
      not child:supports_capability_by_id("refresh", "main") or
      child:supports_capability_by_id("switchLevel", "main") then return nil end
  return tonumber(channel)
end

local function card_target(child)
  if type(child.get_parent_device) ~= "function" then return nil end
  local parent = child:get_parent_device()
  local channel = card_channel(parent, child)
  if channel then return parent, channel end
end

local function physical_parent(parent)
  if not six_parent(parent) or type(parent.get_endpoint) ~= "function" or
      type(parent.get_field) ~= "function" or parent:get_endpoint(0xEF00) ~= 1 then return false end
  local cached = parent:get_field("tuya_cluster_endpoint")
  return cached == nil or cached == 1
end

local function query_once(parent)
  if parent:get_field(QUERY) then return end
  local function query()
    parent:set_field(QUERY, nil)
    if physical_parent(parent) then tuya.send_state_request(parent) end
  end
  if parent.thread and type(parent.thread.call_with_delay) == "function" then
    parent:set_field(QUERY, true, {persist = false})
    parent.thread:call_with_delay(1, query, "MH03-6Z read relays")
  else
    query()
  end
end

local function request_card(parent, index, command, driver)
  if type(driver) ~= "table" or type(driver.try_create_device) ~= "function" or
      not six_parent(parent) or type(command) ~= "table" or command.component ~= "main" or
      (command.args ~= nil and (type(command.args) ~= "table" or next(command.args) ~= nil)) or
      type(index) ~= "number" or index < 2 or index > 6 or index % 1 ~= 0 or
      type(parent.supports_capability_by_id) ~= "function" or
      not parent:supports_capability_by_id(CARD, "main") or
      not parent:supports_capability_by_id("switch", component(index)) then return false end
  local key = PREFIX .. index
  local existing = parent:get_child_by_parent_assigned_key(key)
  if existing then return card_channel(parent, existing) == index end
  local field = PENDING .. index
  local now, last = os.time(), parent:get_field(field)
  if last and now >= last and now - last < 30 then return false end
  parent:set_field(field, now, {persist = false})
  local ok, accepted = pcall(driver.try_create_device, driver, {
    type = "EDGE_CHILD", parent_device_id = parent.id, parent_assigned_child_key = key,
    profile = CHILD_PROFILE, label = (parent.label or "MH03-6Z") .. " " .. index,
  })
  if not ok or accepted == false then
    parent:set_field(field, nil)
    return false
  end
  return true
end

six.allow_child_devices = true
six.auxiliary_profiles = {CHILD_PROFILE}
six.manual_child_prefix = PREFIX
six.manual_child_keys = {}
six.is_expected_child = function(parent, child)
  return card_channel(parent, child) ~= nil
end
six.child_runtime_start = function(child, _, parent)
  local index = card_channel(parent, child)
  if not index then return end
  parent:set_field(PENDING .. index, nil)
  query_once(parent)
end
six.child_refresh = function(child)
  local parent = card_target(child)
  if physical_parent(parent) then return tuya.send_state_request(parent) end
  return false
end
-- Do not run the parent switch router or its optimistic feedback on a child.
six.child_switch_command = function(child, command, on)
  if type(command) ~= "table" or command.component ~= "main" or type(on) ~= "boolean" or
      (command.args ~= nil and (type(command.args) ~= "table" or next(command.args) ~= nil)) then return false end
  local parent, index = card_target(child)
  if not physical_parent(parent) then return false end
  if not tuya.send_datapoint(parent, index, tuya.DP_TYPE_BOOL, on) then return false end
  query_once(parent)
  return true
end
six.protocol_writers = { mh_six_add_card = request_card }
six.capability_commands = {}
for index = 2, 6 do
  local key = PREFIX .. index
  six.manual_child_keys[#six.manual_child_keys + 1] = key
  six.capability_commands[#six.capability_commands + 1] = {
    capability_id = CARD, command_name = "addSwitch" .. WORDS[index],
    mapping_name = "mh_six_add_card", value = index, manual_child = true,
  }
  -- dp_on_off retains the original parent emitter. Only mirror real EP1 BOOL RX.
  six.datapoints[index].handler = function(parent, value, info)
    if type(info) ~= "table" or info.dp ~= index or info.endpoint ~= 1 or
        info.datatype ~= tuya.DP_TYPE_BOOL or info.length ~= 1 or type(value) ~= "boolean" or
        info.value ~= value or info.value_bytes ~= (value and "\1" or "\0") or
        not six_parent(parent) then return end
    local child = parent:get_child_by_parent_assigned_key(key)
    if child and card_channel(parent, child) == index then
      -- A concurrently removed card must not interrupt the original parent emitter.
      pcall(child.emit_event, child, event(child, value))
    end
  end
end

for _, item in ipairs(definitions) do
  register_device_definition(item[1], device_helpers.create_fingerprints("TS0601", item[2]))
end

return {
  id = "ef00.switches.wave13.manhot",
  registrations = device_definitions,
}
