-- Pure value/payload codec. No SDK, device state, timers or transport dependencies.
local codec = {}
codec.modes = {"single_rocker", "single_push_button", "dual_rocker", "dual_push_button"}
codec.effects = {"blink", "breathe", "okay", "channel_change", "candle", "sunset", "sunrise",
  "sparkle", "opal", "glisten", "underwater", "cosmos", "sunbeam", "enchant",
  "none", "finish_effect", "stop_effect", "stop_hue_effect"}
codec.native_effects = {candle = 1, sunrise = 9, sparkle = 10, opal = 11, glisten = 12,
  sunset = 13, underwater = 14, cosmos = 15, sunbeam = 16, enchant = 17}
local effect_names = {[0] = "none"}
for name, value in pairs(codec.native_effects) do effect_names[value] = name end

function codec.native_effect(value)
  return codec.native_effects[value]
end

function codec.mode_from(raw, _, context)
  if context and context.zb_rx then
    -- SDK Basic augmentation may replace the value metatable. The original
    -- record, rather than the augmented value.ID, identifies the wire datatype.
    local found = false
    for _, record in ipairs(context.zb_rx.body.zcl_body.attr_records or {}) do
      if record.attr_id.value == 0x0034 then
        if not record.data_type or record.data_type.value ~= 0x30 then return end
        found = true
        break
      end
    end
    if not found then return end
  end
  if type(raw) == "number" and raw % 1 == 0 then return codec.modes[raw + 1] end
end

function codec.mode_to(value)
  for index, mode in ipairs(codec.modes) do if mode == value then return index - 1 end end
end

function codec.notification(button, kind)
  local side = ({[1] = "left", [2] = "right"})[button]
  local action = ({[0] = "press", "hold", "press_release", "hold_release"})[kind]
  if side and action then return side .. "_" .. action, side,
    ({[1] = "held", [2] = "pushed"})[kind] end
end

-- Pinned philips.ts addManuSpecificPhilipsCluster commandsResponse.hueNotification:
-- uint8 button, uint24 unknown1, uint8 type, uint8 unknown2, uint8 time, uint8 unknown3.
function codec.notification_payload(payload)
  if type(payload) ~= "string" or #payload ~= 8 then return end
  return codec.notification(payload:byte(1), payload:byte(5))
end

function codec.level_to(value)
  if type(value) ~= "number" or value ~= value or value < 0 or value > 100 then return end
  local raw = math.floor(value * 254 / 100 + 0.5)
  return raw == 1 and 2 or raw
end

function codec.level_from(value)
  if type(value) == "number" and value >= 0 and value <= 254 and value % 1 == 0 then
    return math.floor(value * 100 / 254 + 0.5)
  end
end

function codec.effect(value)
  local standard = ({blink = 0, breathe = 1, okay = 2, channel_change = 11,
    finish_effect = 254, stop_effect = 255})[value]
  if value == "none" or value == "stop_hue_effect" or value == "finish_effect" or value == "stop_effect" then
    return string.char(0x20, 0, 0), standard and string.char(standard, 0), "none"
  elseif codec.native_effects[value] then
    return string.char(0x21, 0, 1, codec.native_effects[value]), nil, value
  elseif standard then return nil, string.char(standard, 0) end
end

function codec.speed(value)
  if type(value) ~= "number" or value ~= value or value < 0 or value > 1 then return end
  return string.char(0x80, 0, math.floor(value * 255))
end

function codec.identify(value)
  if type(value) == "number" and value % 1 == 0 and value >= 1 and value <= 30 then
    return string.pack("<I2", value)
  end
end

function codec.native_from(value)
  if type(value) ~= "string" or #value < 2 then return end
  local flags, position = string.unpack("<I2", value)
  if flags & 0xFE00 ~= 0 then return end
  local fields = {}
  for _, field in ipairs({{1, 1}, {2, 1}, {4, 2}, {8, 4}, {16, 2}, {32, 1}, {256, 0}, {128, 1}, {64, 2}}) do
    if flags & field[1] ~= 0 then
      local size = field[2]
      if field[1] == 256 then
        if position > #value then return end
        size = value:byte(position) + 1
      end
      if position + size - 1 > #value then return end
      fields[field[1]] = value:sub(position, position + size - 1)
      position = position + size
    end
  end
  if position ~= #value + 1 then return end
  local result = {}
  if fields[1] and fields[1]:byte() <= 1 then result.switch = fields[1]:byte() == 1 end
  if fields[2] then result.level = codec.level_from(fields[2]:byte()) end
  if fields[32] then result.effect = effect_names[fields[32]:byte()] end
  if fields[128] then result.speed = fields[128]:byte() / 255 end
  return result
end

-- Pure ZCL envelope oracle used by draft tests. It is not the SDK serializer.
function codec.frame(command, payload, sequence, manufacturer, cluster_specific, disable_response)
  local control = (cluster_specific and 1 or 0) | (manufacturer and 4 or 0) | (disable_response and 16 or 0)
  return string.char(control) .. (manufacturer and string.pack("<I2", manufacturer) or "") ..
    string.char(sequence, command) .. payload
end

return codec
