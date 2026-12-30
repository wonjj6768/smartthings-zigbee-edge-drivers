local family = require "contracts.helpers.family"
local tuya = require "protocol.tuya"
local capabilities = require "st.capabilities"
local clusters = require "st.zigbee.zcl.clusters"
local base = require "st.zigbee.cluster_base"
local types = require "st.zigbee.data_types"

local cover = clusters.WindowCovering
local commands = cover.server.commands
local reversal_attribute = 0xF002
local invert_field = "zc301:invert_cover"
local sequence_field = "zc301:sequence"
local registrations, register = family.definition_registry()

local function publish(device, event)
  device:emit_component_event(device.profile.components.main, event)
end

local function publish_calibration_completed(device, value)
  local capability = capabilities.get_capability_definition("concertmirror08464.zc301CalibrationCompleted", 1)
  publish(device, capability.calibrationCompleted(value))
end

local function publish_invert_cover(device, value)
  local capability = capabilities.get_capability_definition("concertmirror08464.zc301InvertCover", 1)
  publish(device, capability.invertCover(value))
end

local function send_cover(device, message)
  local endpoint = device:get_endpoint(cover.ID)
  if not endpoint then return false end
  device:send(message:to_endpoint(endpoint))
  return true
end

local function stop(device)
  local message = commands.Stop(device)
  message.body.zcl_header.frame_ctrl:unset_disable_default_response()
  return send_cover(device, message)
end

local function percent(value)
  return type(value) == "number" and value >= 0 and value <= 100
end

local function position(device, value)
  if device:get_field(invert_field) == "on" then return value end
  return 100 - value
end

local function send_bool(device, dp, value)
  if not device:get_endpoint(0xEF00) then return false end
  local sequence = (device:get_field(sequence_field) or 0) % 255 + 1
  device:set_field(sequence_field, sequence)
  -- Shared serializer writes the transaction big-endian. ZHC's LE (seq << 8)
  -- puts zero first, then the sequence.
  return tuya.send_datapoint(device, dp, tuya.DP_TYPE_BOOL, value, 0x04, false, sequence) ~= nil
end

local calibration_actions = {enter_mode = 0, up_start = 1, down_start = 2}
local writers = {
  cover_state = function(device, value)
    if value == "stop" then return stop(device) end
    local command = ({open = commands.UpOrOpen, close = commands.DownOrClose})[value]
    if not command then return false end
    return send_cover(device, command(device))
  end,
  cover_position = function(device, value)
    if not percent(value) then return false end
    return send_cover(device, commands.GoToLiftPercentage(device, math.floor(position(device, value) + 0.5)))
  end,
  calibration = function(device, value)
    if value == "save_limit" then return stop(device) end
    local raw = calibration_actions[value]
    if raw == nil then return false end
    if not send_cover(device, base.write_attribute(device, types.ClusterId(cover.ID),
        types.AttributeId(reversal_attribute), types.Enum8(raw))) then return false end
    -- Completion is tracked since the last calibration action.
    publish_calibration_completed(device, "no")
    return true
  end,
  close_direction = function(device, value)
    if value ~= "UP" and value ~= "DOWN" then return false end
    return send_bool(device, 107, value == "DOWN")
  end,
  charge_led = function(device, value)
    if value ~= "ON" and value ~= "OFF" then return false end
    return send_bool(device, 155, value == "ON")
  end,
  invert_cover = function(device, value)
    if value ~= "on" and value ~= "off" then return false end
    device:set_field(invert_field, value, {persist = true})
    publish_invert_cover(device, value)
    return true
  end,
}

local function calibration_status(device, value)
  if type(value) == "number" and value % 1 == 0 and value >= 0 and value <= 3 then
    publish_calibration_completed(device, value == 3 and "yes" or "no")
  end
end

local work_states = {[0] = "standby", [1] = "opening", [2] = "closing"}
local shade_states = {[0] = "paused", [1] = "opening", [2] = "closing"}
local charge_states = {[0] = "uncharged", [1] = "charging", [2] = "charged"}
local reports = {
  [3] = function(device, value)
    if percent(value) then
      publish(device, capabilities.windowShadeLevel.shadeLevel({value = position(device, value), unit = "%"}))
    end
  end,
  [5] = calibration_status,
  [7] = function(device, value)
    if work_states[value] then
      local capability = capabilities.get_capability_definition("concertmirror08464.zc301WorkState", 1)
      publish(device, capability.workState(work_states[value]))
      publish(device, capabilities.windowShade.windowShade(shade_states[value]))
    end
  end,
  [10] = function(device, value)
    if type(value) == "number" and value >= 0 and value <= 120000 then
      local capability = capabilities.get_capability_definition("concertmirror08464.zc301TravelTime", 1)
      publish(device, capability.travelTime({value = value / 1000, unit = "s"}))
    end
  end,
  [13] = function(device, value)
    if percent(value) then publish(device, capabilities.battery.battery({value = value, unit = "%"})) end
  end,
  [101] = function(device, value)
    if charge_states[value] then
      local capability = capabilities.get_capability_definition("concertmirror08464.zc301ChargeState", 1)
      publish(device, capability.chargeState(charge_states[value]))
    end
  end,
  [107] = function(device, value)
    if type(value) == "boolean" then
      local capability = capabilities.get_capability_definition("concertmirror08464.zc301CloseDirection", 1)
      publish(device, capability.closeDirection(value and "DOWN" or "UP"))
    end
  end,
  [155] = function(device, value)
    if type(value) == "boolean" then
      local capability = capabilities.get_capability_definition("concertmirror08464.zc301ChargeLed", 1)
      publish(device, capability.chargeLed(value and "ON" or "OFF"))
    end
  end,
}

local report_commands = {[0x01] = true, [0x02] = true, [0x05] = true, [0x06] = true, [0x0A] = true}
-- ZHC's DP5 converter consumes a decoded number without fixing a wire type.
-- Unlike DP101, DP7 also uses a numeric conversion instead of an enum lookup.
local report_datatypes = {[101] = tuya.DP_TYPE_ENUM, [107] = tuya.DP_TYPE_BOOL, [155] = tuya.DP_TYPE_BOOL}
local function receive(device, rx)
  local address, body = rx.address_header, rx.body
  if not address or not body or not body.zcl_header or not body.zcl_body then return end
  local header = body.zcl_header
  local cluster, command = address.cluster.value, header.cmd.value
  local flags = header.frame_ctrl
  if address.profile.value ~= 0x0104 or address.src_endpoint.value ~= device:get_endpoint(cluster)
      or not flags:is_direction_set() or flags:is_mfg_specific_set() then return end
  if cluster == cover.ID and flags:get_frame_type() == 0 and (command == 1 or command == 10) then
    for _, record in ipairs(body.zcl_body.attr_records) do
      if (not record.status or record.status.value == 0) and record.attr_id.value == reversal_attribute
          and record.data_type.value == types.Enum8.ID then
        calibration_status(device, record.data.value)
      end
    end
  elseif cluster == 0xEF00 and flags:get_frame_type() == 1 and report_commands[command] then
    local frame = tuya.parse_datapoint_report(rx)
    if not frame then return end
    for _, item in ipairs(frame.datapoints) do
      local handler = reports[item.dp]
      local datatype = report_datatypes[item.dp]
      if handler and (not datatype or item.datatype == datatype) then handler(device, item.value) end
    end
  end
end

local capability_commands = {
  {capability_id = "concertmirror08464.zc301CloseDirection", command_name = "setCloseDirection", argument_name = "closeDirection", mapping_name = "close_direction"},
  {capability_id = "concertmirror08464.zc301ChargeLed", command_name = "setChargeLed", argument_name = "chargeLed", mapping_name = "charge_led"},
  {capability_id = "concertmirror08464.zc301InvertCover", command_name = "setInvertCover", argument_name = "invertCover", mapping_name = "invert_cover"},
  {capability_id = "concertmirror08464.zc301Calibration", command_name = "enterMode", value = "enter_mode", mapping_name = "calibration"},
  {capability_id = "concertmirror08464.zc301Calibration", command_name = "startUp", value = "up_start", mapping_name = "calibration"},
  {capability_id = "concertmirror08464.zc301Calibration", command_name = "saveLimit", value = "save_limit", mapping_name = "calibration"},
  {capability_id = "concertmirror08464.zc301Calibration", command_name = "startDown", value = "down_start", mapping_name = "calibration"},
}

-- ZHC 26.141.0 moes.ts ZC301. EF00 status/configuration and ZCL motion/calibration.
register({
  profile = "covers-moes-zc301", package_group = "cover", datapoints = {},
  protocol_writers = writers, capability_commands = capability_commands, zigbee_message_handler = receive,
  magic_packet = false, query_on_configure = false, mcu_version_request_on_configure = false,
  bind_basic_on_configure = false, query_on_announce = false, initial_custom_state_query = false,
  refresh_state_query = false, auto_time = false, time_start = "off", auto_connection_status = false,
  respond_to_mcu_version_response = false, post_switch_state_query = false,
  configure = function(_, device) tuya.send_magic_packet(device) end,
  runtime_start = function(device)
    publish_invert_cover(device, device:get_field(invert_field) or "off")
  end,
}, family.create_fingerprints("TS030F", {"_TZ3210_hs01bacp"}))

return {id = "ef00.covers.moes_zc301", registrations = registrations,}
