local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.hue_lcx049_codec"
local scenes = require "contracts.helpers.hue_lcx049_scenes"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local json = require "st.json"
local log = require "log"
local definitions, register = helpers.definition_registry()
local PREFIX, EP = "lcx049_", 11

local function publish(device, emitter, value)
  if value ~= nil then device:emit_component_event({id = "main"}, emitter(device, value)) end
end
local function read_native(device) return zcl.read_attribute(device, 0xFC03, 2, EP, 0x100B) end
local function sync_native(device)
  if device:get_field(PREFIX .. "sync") then return end
  device:set_field(PREFIX .. "sync", device.thread:call_with_delay(1, function()
    device:set_field(PREFIX .. "sync", nil)
    read_native(device)
  end, "LCX049 state readback"))
end
local function tx(device, cluster, command, payload, manufacturer)
  if payload == nil then return false end
  local sent = zcl.send_raw_cluster_command(device, cluster, command, payload, EP, nil, manufacturer)
  if sent == false then
    log.warn(string.format("LCX049 TX rejected cluster=%04x command=%02x", cluster, command))
    return false
  end
  log.info(string.format("LCX049 TX cluster=%04x command=%02x bytes=%d", cluster, command, #payload))
  sync_native(device)
  return true
end
local function native(device, payload) return tx(device, 0xFC03, 0, payload, 0x100B) end
local function write(device, cluster, attr, datatype, value, manufacturer)
  if value == nil then return false end
  local request = cluster_base.write_attribute(device, types.ClusterId(cluster),
    types.AttributeId(attr), datatype(value)):to_endpoint(EP)
  if manufacturer then
    request.body.zcl_header.frame_ctrl:set_mfg_specific()
    request.body.zcl_header.mfg_code = types.Uint16(manufacturer)
  end
  if device:send(request) == false then
    log.warn(string.format("LCX049 write rejected cluster=%04x attribute=%04x", cluster, attr))
    return false
  end
  -- A successful write response alone never emits a requested state.
  zcl.read_attribute(device, cluster, attr, EP, manufacturer)
  return true
end
local function parse(value)
  if type(value) ~= "string" or value:match("^#?%x%x%x%x%x%x$") then return value end
  local ok, decoded = pcall(json.decode, value)
  if ok then return decoded end
end
local function good_record(context, attr, datatype, manufacturer)
  if not context or context.endpoint ~= EP or context.mfg_code ~= manufacturer then return false end
  local rx = context.zb_rx
  if not rx then return false end
  if rx.address_header.profile.value ~= 0x0104 then return false end
  local header = rx.body.zcl_header
  local command = header.cmd.value
  if command ~= 0x0A and command ~= 0x01 then return false end
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    if record.attr_id.value == attr then
      return record.data_type and record.data_type.value == datatype
    end
  end
  return false
end
local function receive_native(device, raw, context)
  if not good_record(context, 2, 0x41, 0x100B) then return end
  local value = codec.native_from(raw)
  if not value then log.warn("LCX049 malformed native state ignored"); return end
  if value.switch ~= nil then
    publish(device, emit.switch(), value.switch)
  end
  publish(device, emit.level(), value.level)
  publish(device, emit.color_temperature(), value.temperature)
  if value.x ~= nil then
    local hue, saturation = codec.xy_hs(value.x, value.y)
    publish(device, emit.color_hue(), hue)
    publish(device, emit.color_saturation(), saturation)
  end
  if value.effect ~= nil then
    device:set_field(PREFIX .. "effect", value.effect)
    publish(device, emit.hueCurtainEffect(), value.effect)
  end
  publish(device, emit.hueCurtainEffectSpeed(), value.speed)
  if value.colors then
    -- Only observed RX colors/style are retained. TX never overwrites them.
    device:set_field(PREFIX .. "gradient", value.colors)
    device:set_field(PREFIX .. "gradient_raw", value.gradient_raw)
    device:set_field(PREFIX .. "style", value.style)
    publish(device, emit.hueCurtainGradient(), json.encode(value.colors))
    publish(device, emit.hueCurtainGradientStyle(), value.style)
    device:emit_component_event({id = "main"},
      capabilities.get_capability_definition("concertmirror08464.hueCurtainGradient", 1)
        .gradientXy(json.encode(value.xy)))
  end
end
local function receive_options(device, raw, context)
  if not good_record(context, 0x000F, 0x18, nil) or not codec.number(raw, 0, 255, 1) then return end
  device:set_field(PREFIX .. "level_options", raw)
  publish(device, emit.hueCurtainDimToWarm(), raw & 2 ~= 0 and "on" or "off")
end
local function write_options(device, _, value)
  local raw = device:get_field(PREFIX .. "level_options")
  if raw == nil then
    zcl.read_attribute(device, 8, 0x000F, EP)
    log.warn("LCX049 dim-to-warm requires observed Level Options before read-modify-write")
    return false
  end
  if value ~= "on" and value ~= "off" then return false end
  return write(device, 8, 0x000F, types.Bitmap8, (raw & 0xFD) | (value == "on" and 2 or 0))
end
local function write_power(device, _, value)
  return write(device, 6, 0x4003, types.Enum8, ({off = 0, on = 1, toggle = 2, previous = 255})[value])
end
local function write_startup(device, _, value)
  return write(device, 0x0300, 0x4010, types.Uint16, codec.startup_from(value))
end
local function transition(context)
  local seconds = context and context.transition_time or 0
  if not codec.number(seconds, 0, 6553.5) then return end
  return math.floor(seconds * 10 + 0.5)
end
local function send_core(device, mapping, value, context)
  local fade = transition(context)
  if fade == nil then return false end
  if mapping.name == "switch" then
    if value ~= true and value ~= false and value ~= "on" and value ~= "off" then return false end
    if not tx(device, 6, (value == true or value == "on") and 1 or 0, "") then return false end
    zcl.read_attribute(device, 6, 0, EP)
    return true
  elseif mapping.name == "brightness" then
    local raw = codec.level_to(value)
    if raw == nil then return false end
    if not tx(device, 8, 4, string.pack("<BI2BB", raw, fade, 0, 0)) then return false end
    zcl.read_attribute(device, 8, 0, EP)
    return true
  elseif mapping.name == "color_temperature" then
    local raw = codec.mired_to(value)
    if raw == nil then return false end
    return tx(device, 0x0300, 0x0A, string.pack("<I2I2BB", raw, fade, 0, 0))
  elseif mapping.name == "color_hue" then
    if not codec.number(value, 0, 100) then return false end
    return tx(device, 0x0300, 0x40, string.pack("<I2BI2BB", math.floor(value * 65535 / 100 + 0.5), 0, fade, 0, 0))
  elseif mapping.name == "color_saturation" then
    if not codec.number(value, 0, 100) then return false end
    return tx(device, 0x0300, 3, string.pack("<BI2BB", math.floor(value * 254 / 100 + 0.5), fade, 0, 0))
  elseif mapping.name == "color" then
    if type(value) ~= "table" or not codec.number(value.hue, 0, 100)
        or not codec.number(value.saturation, 0, 100) then return false end
    return tx(device, 0x0300, 0x43, string.pack("<I2BI2BB",
      math.floor(value.hue * 65535 / 100 + 0.5), math.floor(value.saturation * 254 / 100 + 0.5), fade, 0, 0))
  end
  return false
end
local function send_setting(device, mapping, value)
  local name = mapping.name
  if name == PREFIX .. "effect" then
    local payload, standard = codec.effect(value)
    if payload == nil and standard == nil then return false end
    if payload and not native(device, payload) then return false end
    if standard then return tx(device, 3, 0x40, standard) end
    return true
  elseif name == PREFIX .. "effect_speed" then return native(device, codec.speed(value))
  elseif name == PREFIX .. "effect_color" then
    return native(device, codec.effect_color(parse(value), device:get_field(PREFIX .. "effect")))
  elseif name == PREFIX .. "gradient_scale" then return native(device, codec.params(value, 0))
  elseif name == PREFIX .. "gradient_offset" then return native(device, codec.params(1, value))
  elseif name == PREFIX .. "gradient_scene" then
    local hex = scenes.get(value)
    if not hex then return false end
    return native(device, (hex:gsub("%x%x", function(pair) return string.char(tonumber(pair, 16)) end)))
  elseif name == PREFIX .. "gradient" or name == PREFIX .. "gradient_style" then
    local colors, style, seconds
    if name == PREFIX .. "gradient" then
      local decoded = parse(value)
      if type(decoded) ~= "table" then return false end
      colors, seconds = decoded.colors or decoded, decoded.transition
      style = decoded.style or device:get_field(PREFIX .. "style") or "linear"
    else
      local observed = device:get_field(PREFIX .. "gradient_raw")
      if observed == nil then
        read_native(device)
        log.warn("LCX049 gradient style requires observed gradient colors")
        return false
      end
      return native(device, codec.gradient_style(observed, value))
    end
    return native(device, codec.gradient(colors, style, seconds))
  elseif name == PREFIX .. "color_xy" then
    local x, y = codec.color_xy(parse(value))
    if not x then return false end
    return tx(device, 0x0300, 7, string.pack("<I2I2I2BB",
      math.floor(x * 65535), math.floor(y * 65535), 0, 0, 0))
  elseif name == PREFIX .. "identify" then
    if not codec.number(value, 1, 30, 1) then return false end
    return tx(device, 3, 0, string.pack("<I2", value))
  end
  return false
end
local definition = {
  profile = "lights-philips-lcx049", component_to_endpoint_map = {main = EP},
  auto_on_before_light_command = false, initial_custom_state_query = false,
  color_temperature_range = {minimum = 2000, maximum = 6536},
  capability_commands = {
    {capability_id = "concertmirror08464.hueCurtainPowerOn", command_name = "setPowerOn", argument_name = "powerOn", mapping_name = PREFIX .. "power_on"},
    {capability_id = "concertmirror08464.hueCurtainStartupMired", command_name = "setStartupMired", argument_name = "startupMired", mapping_name = PREFIX .. "startup_mired"},
    {capability_id = "concertmirror08464.hueCurtainStartupMired", command_name = "usePrevious", value = 65535, mapping_name = PREFIX .. "startup_mired"},
    {capability_id = "concertmirror08464.hueCurtainDimToWarm", command_name = "setDimToWarm", argument_name = "dimToWarm", mapping_name = PREFIX .. "dim_to_warm"},
    {capability_id = "concertmirror08464.hueCurtainEffect", command_name = "setEffect", argument_name = "effect", mapping_name = PREFIX .. "effect"},
    {capability_id = "concertmirror08464.hueCurtainEffectSpeed", command_name = "setEffectSpeed", argument_name = "effectSpeed", mapping_name = PREFIX .. "effect_speed"},
    {capability_id = "concertmirror08464.hueCurtainEffectColor", command_name = "setEffectColor", argument_name = "effectColor", mapping_name = PREFIX .. "effect_color"},
    {capability_id = "concertmirror08464.hueCurtainGradient", command_name = "setGradient", argument_name = "gradient", mapping_name = PREFIX .. "gradient"},
    {capability_id = "concertmirror08464.hueCurtainGradientStyle", command_name = "setGradientStyle", argument_name = "gradientStyle", mapping_name = PREFIX .. "gradient_style"},
    {capability_id = "concertmirror08464.hueCurtainGradientScene", command_name = "setGradientScene", argument_name = "gradientScene", mapping_name = PREFIX .. "gradient_scene"},
    {capability_id = "concertmirror08464.hueCurtainGradientScale", command_name = "setGradientScale", argument_name = "gradientScale", mapping_name = PREFIX .. "gradient_scale"},
    {capability_id = "concertmirror08464.hueCurtainGradientOffset", command_name = "setGradientOffset", argument_name = "gradientOffset", mapping_name = PREFIX .. "gradient_offset"},
    {capability_id = "concertmirror08464.hueCurtainColorXy", command_name = "setColorXy", argument_name = "colorXy", mapping_name = PREFIX .. "color_xy"},
    {capability_id = "concertmirror08464.hueCurtainIdentify", command_name = "identify", value = 3, mapping_name = PREFIX .. "identify"},
    {capability_id = "concertmirror08464.hueCurtainIdentify", command_name = "identifyFor", argument_name = "duration", mapping_name = PREFIX .. "identify"},
  },
  zcl_clusters = {
    zcl.switch({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true, sender = send_core,
      from_device = function(v, _, c)
        if good_record(c, 0, 0x10, nil) and (v == true or v == false or v == 0 or v == 1) then
          return v == true or v == 1
        end
      end}),
    zcl.level({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true,
      sender = send_core, to_device = codec.level_to,
      from_device = function(v, _, c) if good_record(c, 0, 0x20, nil) then return codec.level_from(v) end end}),
    zcl.color_temperature({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true,
      sender = send_core, to_device = codec.mired_to,
      from_device = function(v, _, c) if good_record(c, 7, 0x21, nil) then return codec.mired_from(v) end end}),
    zcl.color_hue({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true, sender = send_core,
      from_device = function(v, _, c)
        if good_record(c, 0, 0x20, nil) and codec.number(v, 0, 254, 1) then return v * 100 / 254 end
      end}),
    zcl.color_saturation({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true,
      sender = send_core, from_device = function(v, _, c)
        if good_record(c, 1, 0x20, nil) and codec.number(v, 0, 254, 1) then return v * 100 / 254 end
      end}),
    zcl.color({endpoint = EP, suppress_optimistic_state = true, sender = send_core}),
    zcl.cluster_attribute(0x0300, 0x4000, {name = PREFIX .. "enhanced_hue", endpoint = EP, read_only = true,
      data_type = types.Uint16, emit = emit.color_hue(),
      from_device = function(v, _, c)
        if good_record(c, 0x4000, 0x21, nil) and codec.number(v, 0, 65535, 1) then return v * 100 / 65535 end
      end}),
    zcl.cluster_attribute(0xFC03, 2, {name = PREFIX .. "native_state", endpoint = EP, mfg_code = 0x100B,
      read_only = true, data_type = types.OctetString, handler = receive_native}),
    zcl.cluster_attribute(6, 0x4003, {name = PREFIX .. "power_on", endpoint = EP,
      data_type = types.Enum8, suppress_optimistic_state = true, sender = write_power,
      from_device = function(v, _, c)
        if good_record(c, 0x4003, 0x30, nil) then
          return ({[0] = "off", [1] = "on", [2] = "toggle", [255] = "previous"})[v]
        end
      end,
      emit = emit.hueCurtainPowerOn()}),
    zcl.cluster_attribute(0x0300, 0x4010, {name = PREFIX .. "startup_mired", endpoint = EP,
      data_type = types.Uint16, suppress_optimistic_state = true, sender = write_startup,
      from_device = function(v, _, c)
        if good_record(c, 0x4010, 0x21, nil) then return codec.startup_from(v) end
      end, emit = emit.hueCurtainStartupMired()}),
    zcl.cluster_attribute(8, 0x000F, {name = PREFIX .. "dim_to_warm", endpoint = EP,
      data_type = types.Bitmap8, suppress_optimistic_state = true, sender = write_options, handler = receive_options}),
  },
  configure = function(_, device)
    -- Pinned lightConfigure reads these limits; reporting is false by default.
    for _, attr in ipairs({0x400A, 0x400B, 0x400C}) do zcl.read_attribute(device, 0x0300, attr, EP) end
    zcl.read_attribute(device, 8, 0x000F, EP)
    read_native(device)
  end,
  runtime_start = function(device)
    device:emit_component_event({id = "main"}, capabilities.colorTemperature.colorTemperatureRange({
      value = {minimum = 2000, maximum = 6536}, unit = "K"}))
    -- Confirmed constant range is capability support metadata, not a measured state.
    read_native(device)
    return true
  end,
  parent_refresh = function(device)
    for _, row in ipairs({{6, 0}, {8, 0}, {8, 0x000F}, {6, 0x4003},
        {0x0300, 0}, {0x0300, 1}, {0x0300, 3}, {0x0300, 4},
        {0x0300, 7}, {0x0300, 8}, {0x0300, 0x4000}, {0x0300, 0x4010}}) do
      zcl.read_attribute(device, row[1], row[2], EP)
    end
    read_native(device)
    return true
  end,
}
for _, mapping in ipairs(zcl.color_xy({endpoint = EP, configure_reporting = false})) do
  local receive, attr = mapping.from_device, mapping.attribute_id
  mapping.from_device = function(v, d, c, m)
    if good_record(c, attr, attr == 8 and 0x30 or 0x21, nil) then return receive(v, d, c, m) end
  end
  definition.zcl_clusters[#definition.zcl_clusters + 1] = mapping
end
for _, row in ipairs({
  {"effect", 0xFC03}, {"effect_speed", 0xFC03}, {"effect_color", 0xFC03}, {"gradient", 0xFC03},
  {"gradient_style", 0xFC03}, {"gradient_scene", 0xFC03}, {"gradient_scale", 0xFC03},
  {"gradient_offset", 0xFC03}, {"color_xy", 0x0300}, {"identify", 3},
}) do
  definition.zcl_clusters[#definition.zcl_clusters + 1] = zcl.cluster_attribute(row[2], nil, {
    name = PREFIX .. row[1], endpoint = EP, write_only = true,
    suppress_optimistic_state = true, sender = send_setting,
  })
end
register(definition, {helpers.create_fingerprint("Signify Netherlands B.V.", "LCX049")})
return { id = "zcl.lights.philips_lcx049", registrations = definitions, }
