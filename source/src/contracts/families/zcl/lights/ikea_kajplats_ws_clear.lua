-- KAJPLATS_WS_clear, IKEA Basic interviews G95 and G60. No model-only fallback.
local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.kajplats_clear"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local log = require "log"
local device_definitions, register = helpers.definition_registry()
local EP, POWER, LEVEL, COLOR, IDENTIFY = 1, 6, 8, 0x0300, 3
local OPTIONS, ON_LEVEL = 0x000F, 0x0011
local PREFIX = "kaj_clear_"
local function read(device, cluster, attr)
  return zcl.read_attribute(device, cluster, attr, EP)
end
local function tx(device, cluster, command, payload)
  if payload == nil or command == nil then return false end
  local sent = zcl.send_raw_cluster_command(device, cluster, command, payload, EP)
  if sent == false then return false end
  log.info(string.format("KAJPLATS EP1 TX %04x/%02x length %d", cluster, command, #payload))
  return true
end
local function write(device, cluster, attr, datatype, raw)
  if raw == nil then return false end
  local request = cluster_base.write_attribute(device, types.ClusterId(cluster),
    types.AttributeId(attr), datatype(raw)):to_endpoint(EP)
  if device:send(request) == false then return false end
  read(device, cluster, attr)
  return true
end

-- Only real reports and successful Read Attributes records reach converters.
local function eligible(rx, cluster)
  if not rx or rx.address_header.src_endpoint.value ~= EP or rx.address_header.profile.value ~= 0x0104
      or rx.address_header.cluster.value ~= cluster then return false end
  local h = rx.body.zcl_header
  return h ~= nil and (h.frame_ctrl.value & 0x0F) == 8
end
local function valid_record(record, datatype)
  return (not record.status or record.status.value == 0) and record.data_type
    and record.data_type.value == datatype and record.data and record.data.ID == datatype
end
local function observed(cluster, attr, datatype, convert)
  return function(raw, device, context)
    local rx = context and context.zb_rx
    if not eligible(rx, cluster) then return end
    local cmd = rx.body.zcl_header.cmd.value
    if cmd ~= 1 and cmd ~= 10 then return end
    for _, rec in ipairs(rx.body.zcl_body.attr_records or {}) do
      if rec.attr_id.value == attr and rec.data == context.typed_value and valid_record(rec, datatype) then
        -- API16 passes typed Options objects to non-scalar custom converters.
        if datatype == 0x18 then return convert(rec.data.value, device) end
        return convert(raw, device)
      end
    end
  end
end

local function level_readback(device)
  read(device, POWER, 0)
  read(device, LEVEL, 0)
end
local function cct_readback(device)
  read(device, COLOR, 7)
  read(device, COLOR, 8)
end
local function later(device, kind, seconds, callback)
  local key = PREFIX .. kind .. "_timer"
  local timer = device:get_field(key)
  if timer then device.thread:cancel_timer(timer) end
  device:set_field(key, device.thread:call_with_delay(seconds, function()
    device:set_field(key, nil)
    callback(device)
  end, "KAJPLATS " .. kind .. " observed readback"))
end

-- A single outstanding read per device/cluster/attribute. Never use an old
-- Options event as the basis for a write. Simultaneous changes merge by bit.
local function field(cluster, attr)
  return PREFIX .. cluster .. "_" .. attr
end
local function clear(device, key, pending)
  device:set_field(key, nil)
  if pending.timer then device.thread:cancel_timer(pending.timer) end
end
local function request_read(device, cluster, attr, pending)
  local key = field(cluster, attr)
  local req = cluster_base.read_attribute(device, types.ClusterId(cluster), types.AttributeId(attr)):to_endpoint(EP)
  -- The SDK constructor starts at sequence 0. Distinguish read/modify/write
  -- requests from ordinary refresh and stale readback on the same attribute.
  pending.seqno = (device:get_field(PREFIX .. "sequence") or 0) % 255 + 1
  device:set_field(PREFIX .. "sequence", pending.seqno)
  req.body.zcl_header.seqno = types.Uint8(pending.seqno)
  device:set_field(key, pending)
  pending.timer = device.thread:call_with_delay(10, function()
    if device:get_field(key) == pending then
      device:set_field(key, nil)
      log.info("KAJPLATS timed out " .. key)
    end
  end, "KAJPLATS pending read")
  if device:send(req) == false then clear(device, key, pending); return false end
  return true
end
local function option_writer(cluster, bit)
  return function(device, _, value)
    if value ~= "on" and value ~= "off" then return false end
    local pending = device:get_field(field(cluster, OPTIONS))
    local mask = value == "on" and bit or 0
    if pending then
      pending.mask = pending.mask | bit
      pending.bits = (pending.bits & ~bit) | mask
      return true
    end
    return request_read(device, cluster, OPTIONS, {mask = bit, bits = mask})
  end
end
local function cancel_on_level(device)
  local key = field(LEVEL, ON_LEVEL)
  local pending = device:get_field(key)
  if pending then clear(device, key, pending) end
end
local function set_level(device, value, transition, keep_power)
  local payload = codec.level(value, transition, keep_power)
  if not payload then return false end
  cancel_on_level(device)
  if not tx(device, LEVEL, keep_power and 0 or 4, payload) then return false end
  if not keep_power then
    if value == 0 and device:get_field(PREFIX .. "power") == true then
      device:set_field(PREFIX .. "before_off", device:get_field(PREFIX .. "level"))
    end
    device:set_field(PREFIX .. "off_transition", value == 0 or nil)
  end
  later(device, "level", (transition or 0) + 0.5, level_readback)
  return true
end
local function power_on(device, transition)
  if transition == nil and not device:get_field(PREFIX .. "off_transition") then
    cancel_on_level(device)
    if not tx(device, POWER, 1, "") then return false end
    level_readback(device)
    return true
  end
  if transition ~= nil and not codec.transition(transition) then return false end
  local pending = device:get_field(field(LEVEL, ON_LEVEL))
  if pending then pending.seconds = transition or 0; return true end
  return request_read(device, LEVEL, ON_LEVEL, {seconds = transition or 0})
end
local function restore_level(device, pending, raw)
  -- light_onoff_brightness uses 254 as the last-resort TX target when OnLevel
  -- is unsupported. It is never a cached level or a synthetic report.
  if raw == 0 or raw == 255 then
    raw = device:get_field(PREFIX .. "before_off") or device:get_field(PREFIX .. "level") or 254
  end
  if raw == 0 then raw = 1 end
  return set_level(device, raw, pending.seconds, false)
end
local function complete_read(device, rx)
  local cluster = rx.address_header.cluster.value
  if (cluster ~= LEVEL and cluster ~= COLOR) or not eligible(rx, cluster) then return end
  local h, body = rx.body.zcl_header, rx.body.zcl_body
  for _, attr in ipairs({OPTIONS, ON_LEVEL}) do
    local key = field(cluster, attr)
    local pending = device:get_field(key)
    if pending and h.seqno and h.seqno.value == pending.seqno then
      if h.cmd.value == 0x0B and body.cmd.value == 0 and body.status.value ~= 0 then
        clear(device, key, pending)
        log.info("KAJPLATS read rejected " .. key)
      elseif h.cmd.value == 1 then
        for _, rec in ipairs(body.attr_records or {}) do
          if rec.attr_id.value == attr then
            clear(device, key, pending)
            if attr == OPTIONS and valid_record(rec, 0x18) and codec.integer(rec.data.value, 0, 255) then
              write(device, cluster, OPTIONS, types.Bitmap8, (rec.data.value & ~pending.mask) | pending.bits)
            elseif attr == ON_LEVEL then
              if valid_record(rec, 0x20) and codec.integer(rec.data.value, 0, 255) then
                restore_level(device, pending, rec.data.value)
              elseif rec.status and rec.status.value == 0x86 then
                restore_level(device, pending, 255)
              end
            end
            break
          end
        end
      end
    end
  end
end

local function send_switch(device, _, value)
  if value == true or value == "on" then return power_on(device) end
  if value ~= false and value ~= "off" then return false end
  cancel_on_level(device)
  if not tx(device, POWER, 0, "") then return false end
  device:set_field(PREFIX .. "off_transition", nil)
  read(device, POWER, 0)
  return true
end
local function send_cct(device, value, seconds)
  if not tx(device, COLOR, 0x0A, codec.cct(value, seconds)) then return false end
  later(device, "cct", (seconds or 0) + 0.1, cct_readback)
  return true
end
local function level_move(onoff)
  return function(device, value)
    local cmd, payload = codec.level_move(value, onoff)
    if not payload then return false end
    cancel_on_level(device)
    if not tx(device, LEVEL, cmd, payload) then return false end
    if value == 0 then later(device, "level", 0.5, level_readback) end
    return true
  end
end
local function level_step(onoff)
  return function(device, value, command)
    local seconds = command.args.transition
    local payload = codec.level_step(value, seconds)
    if not payload then return false end
    cancel_on_level(device)
    if not tx(device, LEVEL, onoff and 6 or 2, payload) then return false end
    later(device, "level", (seconds or 0) + 0.5, level_readback)
    return true
  end
end
local function cct_move(device, payload, stop)
  if not tx(device, COLOR, 0x4B, payload) then return false end
  if stop then later(device, "cct", 0.1, cct_readback) end
  return true
end
local function binary(raw, bit)
  if codec.integer(raw, 0, 255) then return raw & bit ~= 0 and "on" or "off" end
end
local function observed_power(raw, device)
  if raw == true or raw == false or raw == 0 or raw == 1 then
    local on = raw == 1 or raw == true
    device:set_field(PREFIX .. "power", on)
    return on
  end
end
local function observed_level(raw, device)
  local level = codec.level_from(raw)
  if level ~= nil then device:set_field(PREFIX .. "level", raw) end
  return level
end

local lamp = {
  profile = "lights-ikea-kajplats-ws-clear",
  component_to_endpoint_map = {main = EP},
  color_temperature_range = {minimum = 2203, maximum = 6536},
  auto_on_before_light_command = false,
  initial_custom_state_query = false,
  zigbee_message_handler = complete_read,
  capability_commands = {
    {capability_id = "statelessPowerToggleButton", command_name = "setButton", argument_name = "button", mapping_name = "kaj_clear_toggle"},
    {capability_id = "concertmirror08464.kajClearPowerOn", command_name = "setPowerOn", argument_name = "powerOn", mapping_name = "kaj_clear_power_on"},
    {capability_id = "concertmirror08464.kajClearStartupLevel", command_name = "setStartupLevel", argument_name = "startupLevel", mapping_name = "kaj_clear_startup_level"},
    {capability_id = "concertmirror08464.kajClearStartupLevel", command_name = "useMinimum", value = 0, mapping_name = "kaj_clear_level_minimum"},
    {capability_id = "concertmirror08464.kajClearStartupLevel", command_name = "usePrevious", value = 255, mapping_name = "kaj_clear_level_previous"},
    {capability_id = "concertmirror08464.kajClearStartupMired", command_name = "setStartupMired", argument_name = "startupMired", mapping_name = "kaj_clear_startup_mired"},
    {capability_id = "concertmirror08464.kajClearStartupMired", command_name = "usePrevious", value = 65535, mapping_name = "kaj_clear_mired_previous"},
    {capability_id = "concertmirror08464.kajClearStartupMired", command_name = "setPreset", argument_name = "preset", mapping_name = "kaj_clear_startup_preset"},
    {capability_id = "concertmirror08464.kajClearTransition", command_name = "setTransition", argument_name = "transition", mapping_name = "kaj_clear_transition"},
    {capability_id = "concertmirror08464.kajClearLevelIfOff", command_name = "setLevelIfOff", argument_name = "levelIfOff", mapping_name = "kaj_clear_level_if_off"},
    {capability_id = "concertmirror08464.kajClearDimToWarm", command_name = "setDimToWarm", argument_name = "dimToWarm", mapping_name = "kaj_clear_dim_to_warm"},
    {capability_id = "concertmirror08464.kajClearColorIfOff", command_name = "setColorIfOff", argument_name = "colorIfOff", mapping_name = "kaj_clear_color_if_off"},
    {capability_id = "concertmirror08464.kajClearIdentify", command_name = "identify", value = 3, mapping_name = "kaj_clear_identify"},
    {capability_id = "concertmirror08464.kajClearIdentify", command_name = "identifyFor", argument_name = "duration", mapping_name = "kaj_clear_identify"},
    {capability_id = "concertmirror08464.kajClearEffect", command_name = "triggerEffect", argument_name = "effect", mapping_name = "kaj_clear_effect"},
    {capability_id = "concertmirror08464.kajClearTimedOn", command_name = "turnOnFor", argument_name = "onTime", mapping_name = "kaj_clear_timed_on"},
    {capability_id = "concertmirror08464.kajClearTimedOn", command_name = "waitAfterOff", argument_name = "offWaitTime", mapping_name = "kaj_clear_off_wait"},
    {capability_id = "concertmirror08464.kajClearRawLevel", command_name = "setBrightness", argument_name = "brightness", mapping_name = "kaj_clear_raw_level"},
    {capability_id = "concertmirror08464.kajClearRawLevel", command_name = "keepPower", argument_name = "brightness", mapping_name = "kaj_clear_keep_power"},
    {capability_id = "concertmirror08464.kajClearRawLevel", command_name = "fadeOn", argument_name = "transition", mapping_name = "kaj_clear_fade_on"},
    {capability_id = "concertmirror08464.kajClearRawLevel", command_name = "fadeOff", argument_name = "transition", mapping_name = "kaj_clear_fade_off"},
    {capability_id = "concertmirror08464.kajClearLevelMove", command_name = "move", argument_name = "rate", mapping_name = "kaj_clear_move"},
    {capability_id = "concertmirror08464.kajClearLevelMove", command_name = "moveWithPower", argument_name = "rate", mapping_name = "kaj_clear_move_power"},
    {capability_id = "concertmirror08464.kajClearLevelMove", command_name = "stop", value = 0, mapping_name = "kaj_clear_move"},
    {capability_id = "concertmirror08464.kajClearLevelStep", command_name = "step", argument_name = "step", mapping_name = "kaj_clear_step"},
    {capability_id = "concertmirror08464.kajClearLevelStep", command_name = "stepWithPower", argument_name = "step", mapping_name = "kaj_clear_step_power"},
    {capability_id = "concertmirror08464.kajClearMired", command_name = "setMired", argument_name = "mired", mapping_name = "kaj_clear_mired"},
    {capability_id = "concertmirror08464.kajClearMired", command_name = "setPercent", argument_name = "percent", mapping_name = "kaj_clear_mired_percent"},
    {capability_id = "concertmirror08464.kajClearMired", command_name = "setPreset", argument_name = "preset", mapping_name = "kaj_clear_mired_preset"},
    {capability_id = "concertmirror08464.kajClearMiredMove", command_name = "move", argument_name = "rate", mapping_name = "kaj_clear_mired_move"},
    {capability_id = "concertmirror08464.kajClearMiredMove", command_name = "moveLegacy", argument_name = "direction", mapping_name = "kaj_clear_mired_legacy"},
    {capability_id = "concertmirror08464.kajClearMiredMove", command_name = "stop", value = 0, mapping_name = "kaj_clear_mired_stop"},
    {capability_id = "concertmirror08464.kajClearMiredStep", command_name = "step", argument_name = "step", mapping_name = "kaj_clear_mired_step"},
  },
  zcl_clusters = {
    zcl.switch({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true,
      sender = send_switch, from_device = observed(POWER, 0, 0x10, observed_power)}),
    zcl.level({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true,
      sender = function(device, _, value, context)
        local seconds = context.transition_time
        if seconds ~= nil and not codec.integer(seconds, 0, 6553) then return false end
        return set_level(device, codec.percent(value), seconds, false)
      end, from_device = observed(LEVEL, 0, 0x20, observed_level)}),
    zcl.color_temperature({endpoint = EP, configure_reporting = false, suppress_optimistic_state = true,
      sender = function(device, _, value) return send_cct(device, codec.mired(value)) end,
      from_device = observed(COLOR, 7, 0x21, codec.kelvin)}),
    zcl.cluster_attribute(COLOR, 8, {name = "kaj_clear_color_mode", endpoint = EP, read_only = true,
      data_type = types.Enum8, from_device = observed(COLOR, 8, 0x30, function(raw)
        return ({[0] = "color", [1] = "color", [2] = "colorTemperature"})[raw]
      end),
      handler = function(device, mode)
        device:emit_component_event({id = "main"}, capabilities.colorMode.colorMode(mode))
      end}),
    zcl.cluster_attribute(POWER, 0x4003, {name = "kaj_clear_power_on", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Enum8, emit = emit.kajClearPowerOn(),
      from_device = observed(POWER, 0x4003, 0x30, codec.power_from),
      sender = function(device, _, value)
        return write(device, POWER, 0x4003, types.Enum8, codec.power_to(value))
      end}),
    zcl.cluster_attribute(LEVEL, 0x4000, {name = "kaj_clear_startup_level", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Uint8, emit = emit.kajClearStartupLevel(),
      from_device = observed(LEVEL, 0x4000, 0x20, function(v) if codec.integer(v, 0, 255) then return v end end),
      sender = function(device, _, value)
        return codec.integer(value, 1, 254) and write(device, LEVEL, 0x4000, types.Uint8, value)
      end}),
    zcl.cluster_attribute(COLOR, 0x4010, {name = "kaj_clear_startup_mired", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Uint16, emit = emit.kajClearStartupMired(),
      from_device = observed(COLOR, 0x4010, 0x21, codec.startup_mired),
      sender = function(device, _, value)
        return codec.integer(value, 153, 454) and write(device, COLOR, 0x4010, types.Uint16, value)
      end}),
    zcl.cluster_attribute(LEVEL, 0x0010, {name = "kaj_clear_transition", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Uint16, emit = emit.kajClearTransition(),
      from_device = observed(LEVEL, 0x0010, 0x21, function(v) if codec.integer(v, 0, 65535) then return v / 10 end end),
      sender = function(device, _, value)
        return write(device, LEVEL, 0x0010, types.Uint16, codec.transition(value))
      end}),
    zcl.cluster_attribute(LEVEL, OPTIONS, {name = "kaj_clear_level_if_off", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Bitmap8, emit = emit.kajClearLevelIfOff(),
      from_device = observed(LEVEL, OPTIONS, 0x18, function(v) return binary(v, 1) end),
      sender = option_writer(LEVEL, 1)}),
    zcl.cluster_attribute(LEVEL, OPTIONS, {name = "kaj_clear_dim_to_warm", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Bitmap8, emit = emit.kajClearDimToWarm(),
      from_device = observed(LEVEL, OPTIONS, 0x18, function(v) return binary(v, 2) end),
      sender = option_writer(LEVEL, 2)}),
    zcl.cluster_attribute(COLOR, OPTIONS, {name = "kaj_clear_color_if_off", endpoint = EP,
      suppress_optimistic_state = true, data_type = types.Bitmap8, emit = emit.kajClearColorIfOff(),
      from_device = observed(COLOR, OPTIONS, 0x18, function(v) return binary(v, 1) end),
      sender = option_writer(COLOR, 1)}),
  },
  -- A protocol writer receives the complete typed ST command, including optional
  -- parameters. Actions have no fictional cluster attributes or feedback.
  protocol_writers = {
    kaj_clear_toggle = function(device, value)
      if value ~= "powerToggle" then return false end
      cancel_on_level(device)
      if not tx(device, POWER, 2, "") then return false end
      device:set_field(PREFIX .. "off_transition", nil)
      level_readback(device)
      return true
    end,
    kaj_clear_timed_on = function(device, value, command)
      local payload = codec.timed(value, command.args.offWaitTime)
      if not payload then return false end
      cancel_on_level(device)
      if not tx(device, POWER, 0x42, payload) then return false end
      device:set_field(PREFIX .. "off_transition", nil)
      read(device, POWER, 0)
      if value > 0 then later(device, "timed", value + 0.1, function(d) read(d, POWER, 0) end) end
      return true
    end,
    kaj_clear_off_wait = function(device, value)
      if value == nil then return false end
      local payload = codec.timed(0, value)
      if not payload then return false end
      cancel_on_level(device)
      if not tx(device, POWER, 0x42, payload) then return false end
      device:set_field(PREFIX .. "off_transition", nil)
      read(device, POWER, 0)
      return true
    end,
    kaj_clear_level_minimum = function(device) return write(device, LEVEL, 0x4000, types.Uint8, 0) end,
    kaj_clear_level_previous = function(device) return write(device, LEVEL, 0x4000, types.Uint8, 255) end,
    kaj_clear_mired_previous = function(device) return write(device, COLOR, 0x4010, types.Uint16, 65535) end,
    kaj_clear_startup_preset = function(device, value)
      return write(device, COLOR, 0x4010, types.Uint16, codec.preset(value))
    end,
    kaj_clear_identify = function(device, value) return tx(device, IDENTIFY, 0, codec.identify(value)) end,
    kaj_clear_effect = function(device, value) return tx(device, IDENTIFY, 0x40, codec.effect(value)) end,
    kaj_clear_raw_level = function(device, value, command)
      return set_level(device, value, command.args.transition, false)
    end,
    kaj_clear_keep_power = function(device, value, command)
      return set_level(device, value, command.args.transition, true)
    end,
    kaj_clear_fade_on = function(device, value)
      return value ~= nil and power_on(device, value)
    end,
    kaj_clear_fade_off = function(device, value)
      return value ~= nil and set_level(device, 0, value, false)
    end,
    kaj_clear_move = level_move(false),
    kaj_clear_move_power = level_move(true),
    kaj_clear_step = level_step(false),
    kaj_clear_step_power = level_step(true),
    kaj_clear_mired = function(device, value, command)
      return send_cct(device, value, command.args.transition)
    end,
    kaj_clear_mired_preset = function(device, value, command)
      return send_cct(device, codec.preset(value), command.args.transition)
    end,
    kaj_clear_mired_percent = function(device, value, command)
      return send_cct(device, codec.mired_percent(value), command.args.transition)
    end,
    kaj_clear_mired_move = function(device, value, command)
      return cct_move(device, codec.cct_move(value, command.args.minimum, command.args.maximum), value == 0)
    end,
    kaj_clear_mired_legacy = function(device, value, command)
      return cct_move(device, codec.legacy_move(value, command.args.rate), value == "stop")
    end,
    kaj_clear_mired_stop = function(device) return cct_move(device, codec.cct_move(0), true) end,
    kaj_clear_mired_step = function(device, value, command)
      local seconds = command.args.transition
      if not tx(device, COLOR, 0x4C, codec.cct_step(value, seconds)) then return false end
      later(device, "cct", (seconds or 0) + 0.1, function(d) read(d, COLOR, 7) end)
      return true
    end,
  },
  configure = function(_, device)
    for _, attr in ipairs({0x400A, 0x400B, 0x400C}) do read(device, COLOR, attr) end
  end,
  runtime_start = function(device)
    -- Support metadata only. No assumed physical state at startup or restart.
    device:emit_component_event({id = "main"}, capabilities.colorTemperature.colorTemperatureRange({
      value = {minimum = 2203, maximum = 6536}, unit = "K"}))
    device:emit_component_event({id = "main"},
      capabilities.statelessPowerToggleButton.availablePowerToggleButtons({"powerToggle"}))
    return true
  end,
  parent_refresh = function(device)
    level_readback(device)
    read(device, POWER, 0x4003)
    -- Generic level_config GET also probes optional timing and OnLevel fields.
    -- Only the four features selected by this definition get controls.
    for _, attr in ipairs({0x0010, 0x0012, 0x0013, 0x4000, ON_LEVEL, OPTIONS}) do read(device, LEVEL, attr) end
    read(device, COLOR, 8)
    read(device, COLOR, 7)
    read(device, COLOR, 0x4010)
    read(device, COLOR, OPTIONS)
    return true
  end,
}

register(lamp, {
  helpers.create_fingerprint("IKEA of Sweden", "KAJPLATS E27 WS G95 clear 806lm"),
  helpers.create_fingerprint("IKEA of Sweden", "KAJPLATS E27 WS G60 clear 470lm"),
})

return {
  id = "zcl.lights.ikea_kajplats_ws_clear",
  registrations = device_definitions,
}
