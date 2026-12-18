local tuya = require "protocol.tuya"
local helpers = require "contracts.helpers.family"
local binding = require "runtime.capability_binding"
local capabilities = require "st.capabilities"

local registrations, register = helpers.definition_registry()
local state_routes = {
  [24] = {component="relay1"},
  [25] = {component="relay2"},
  [26] = {component="relay3"},
  [130] = {component="scene11", first=true},
  [131] = {component="scene12", first=true},
  [132] = {component="scene13", first=true},
  [133] = {component="scene14", first=true},
  [134] = {component="scene21", first=true},
  [135] = {component="scene22", first=true},
  [136] = {component="scene23", first=true},
  [137] = {component="scene24", first=true},
  [138] = {component="scene31", first=true},
  [139] = {component="scene32", first=true},
  [140] = {component="scene33", first=true},
  [141] = {component="scene34", first=true},
}
-- One independent readonly capability for each action-producing DP.
-- Literal IDs keep the package closure visible to the source tools.
local actions = {
  [5] = {component="main", values={"scene_1"},
    emit=function(device, value)
      return binding.emit_state(device, "main",
        "concertmirror08464.t3eMuaDp5Action", value, {state_change=true})
    end},
  [6] = {component="main", values={"scene_2"},
    emit=function(device, value)
      return binding.emit_state(device, "main",
        "concertmirror08464.t3eMuaDp6Action", value, {state_change=true})
    end},
  [7] = {component="main", values={"scene_3"},
    emit=function(device, value)
      return binding.emit_state(device, "main",
        "concertmirror08464.t3eMuaDp7Action", value, {state_change=true})
    end},
  [8] = {component="main", values={"scene_4"},
    emit=function(device, value)
      return binding.emit_state(device, "main",
        "concertmirror08464.t3eMuaDp8Action", value, {state_change=true})
    end},
  [9] = {component="main", values={"scene_5"},
    emit=function(device, value)
      return binding.emit_state(device, "main",
        "concertmirror08464.t3eMuaDp9Action", value, {state_change=true})
    end},
  [10] = {component="main", values={"scene_6"},
    emit=function(device, value)
      return binding.emit_state(device, "main",
        "concertmirror08464.t3eMuaDp10Action", value, {state_change=true})
    end},
  [104] = {component="coverActions", values={"smart_curtain_open"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp104Action", value, {state_change=true})
    end},
  [105] = {component="coverActions", values={"smart_curtain_stop"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp105Action", value, {state_change=true})
    end},
  [106] = {component="coverActions", values={"smart_curtain_close"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp106Action", value, {state_change=true})
    end},
  [107] = {component="coverActions", values={"roller_shutter_down"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp107Action", value, {state_change=true})
    end},
  [108] = {component="coverActions", values={"roller_shutter_stop"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp108Action", value, {state_change=true})
    end},
  [109] = {component="coverActions", values={"roller_shutter_up"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp109Action", value, {state_change=true})
    end},
  [110] = {component="coverActions", values={"blinds_open"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp110Action", value, {state_change=true})
    end},
  [111] = {component="coverActions", values={"blinds_stop"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp111Action", value, {state_change=true})
    end},
  [112] = {component="coverActions", values={"blinds_close"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp112Action", value, {state_change=true})
    end},
  [115] = {component="coverActions", values={"screen_down"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp115Action", value, {state_change=true})
    end},
  [116] = {component="coverActions", values={"screen_stop"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp116Action", value, {state_change=true})
    end},
  [117] = {component="coverActions", values={"screen_up"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp117Action", value, {state_change=true})
    end},
  [118] = {component="coverActions", values={"gauze_curtain_open"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp118Action", value, {state_change=true})
    end},
  [119] = {component="coverActions", values={"gauze_curtain_stop"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp119Action", value, {state_change=true})
    end},
  [120] = {component="coverActions", values={"gauze_curtain_close"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp120Action", value, {state_change=true})
    end},
  [121] = {component="coverActions", values={"smart_window_open"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp121Action", value, {state_change=true})
    end},
  [122] = {component="coverActions", values={"smart_window_stop"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp122Action", value, {state_change=true})
    end},
  [123] = {component="coverActions", values={"smart_window_close"},
    emit=function(device, value)
      return binding.emit_state(device, "coverActions",
        "concertmirror08464.t3eMuaDp123Action", value, {state_change=true})
    end},
  [124] = {component="climateActions", values={"air_conditioner_on"},
    emit=function(device, value)
      return binding.emit_state(device, "climateActions",
        "concertmirror08464.t3eMuaDp124Action", value, {state_change=true})
    end},
  [125] = {component="climateActions", values={"air_conditioner_off"},
    emit=function(device, value)
      return binding.emit_state(device, "climateActions",
        "concertmirror08464.t3eMuaDp125Action", value, {state_change=true})
    end},
  [126] = {component="climateActions", values={"air_conditioner_cooling"},
    emit=function(device, value)
      return binding.emit_state(device, "climateActions",
        "concertmirror08464.t3eMuaDp126Action", value, {state_change=true})
    end},
  [127] = {component="climateActions", values={"air_conditioner_heating"},
    emit=function(device, value)
      return binding.emit_state(device, "climateActions",
        "concertmirror08464.t3eMuaDp127Action", value, {state_change=true})
    end},
  [130] = {component="scene11", values={"scene_switch_1_1_on", "scene_switch_1_1_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene11",
        "concertmirror08464.t3eMuaDp130Action", value, {state_change=true})
    end},
  [131] = {component="scene12", values={"scene_switch_1_2_on", "scene_switch_1_2_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene12",
        "concertmirror08464.t3eMuaDp131Action", value, {state_change=true})
    end},
  [132] = {component="scene13", values={"scene_switch_1_3_on", "scene_switch_1_3_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene13",
        "concertmirror08464.t3eMuaDp132Action", value, {state_change=true})
    end},
  [133] = {component="scene14", values={"scene_switch_1_4_on", "scene_switch_1_4_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene14",
        "concertmirror08464.t3eMuaDp133Action", value, {state_change=true})
    end},
  [134] = {component="scene21", values={"scene_switch_2_1_on", "scene_switch_2_1_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene21",
        "concertmirror08464.t3eMuaDp134Action", value, {state_change=true})
    end},
  [135] = {component="scene22", values={"scene_switch_2_2_on", "scene_switch_2_2_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene22",
        "concertmirror08464.t3eMuaDp135Action", value, {state_change=true})
    end},
  [136] = {component="scene23", values={"scene_switch_2_3_on", "scene_switch_2_3_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene23",
        "concertmirror08464.t3eMuaDp136Action", value, {state_change=true})
    end},
  [137] = {component="scene24", values={"scene_switch_2_4_on", "scene_switch_2_4_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene24",
        "concertmirror08464.t3eMuaDp137Action", value, {state_change=true})
    end},
  [138] = {component="scene31", values={"scene_switch_3_1_on", "scene_switch_3_1_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene31",
        "concertmirror08464.t3eMuaDp138Action", value, {state_change=true})
    end},
  [139] = {component="scene32", values={"scene_switch_3_2_on", "scene_switch_3_2_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene32",
        "concertmirror08464.t3eMuaDp139Action", value, {state_change=true})
    end},
  [140] = {component="scene33", values={"scene_switch_3_3_on", "scene_switch_3_3_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene33",
        "concertmirror08464.t3eMuaDp140Action", value, {state_change=true})
    end},
  [141] = {component="scene34", values={"scene_switch_3_4_on", "scene_switch_3_4_off"},
    emit=function(device, value)
      return binding.emit_state(device, "scene34",
        "concertmirror08464.t3eMuaDp141Action", value, {state_change=true})
    end},
}
local numeric_types = {[0x02]=true, [0x04]=true, [0x05]=true}
-- herdsman 11.4.0 commandsResponse: dataReportAlt is 0x0A, S->C,
-- with the identical seq + datapoints payload. API16 retains GenericBody bytes.
local report_commands = {[0x01]=true, [0x02]=true, [0x05]=true, [0x06]=true, [0x0A]=true}
local DEDUP = "t3e_mua_rx_sequences"

local function already_processed(device, sequence)
  if sequence == nil then return false end
  local now, entries = os.time(), device:get_field(DEDUP) or {}
  for _, entry in ipairs(entries) do
    if entry.sequence == sequence and entry.expires > now then return true end
  end
  -- A Lua hash table has no insertion order. Preserve the source Map's FIFO
  -- tie-break when several frames arrive in one clock tick and TSNs wrap.
  for index = #entries, 1, -1 do
    if entries[index].expires <= now then table.remove(entries, index) end
  end
  if #entries > 4 then table.remove(entries, 1) end
  entries[#entries+1] = {sequence=sequence, expires=now+10}
  device:set_field(DEDUP, entries, {persist=false})
  return false
end

local function boolean_value(info)
  -- Pinned getDataValue: a BOOL packet is true iff its first byte is 1.
  -- Require a real one-byte BOOL record; no absent/malformed-state defaults.
  if info.datatype ~= 0x01 or info.length ~= 1 then return nil end
  return info.value_bytes:byte(1) == 1
end

local function on_message(device, rx)
  local address, header = rx.address_header, rx.body and rx.body.zcl_header
  if not address or not header or address.cluster.value ~= 0xEF00 or
      address.src_endpoint.value ~= 1 or address.profile.value ~= 0x0104 or
      not header.frame_ctrl:is_cluster_specific_set() or
      not header.frame_ctrl:is_direction_set() then return end
  local command = header.cmd.value
  if not report_commands[command] then return end
  local frame = tuya.parse_datapoint_report(rx)
  if not frame or already_processed(device, header.seqno.value) then return end

  local states, first_action, action_value = {}, nil, nil
  for _, info in ipairs(frame.datapoints) do
    local state, action = state_routes[info.dp], actions[info.dp]
    if state then
      local value = boolean_value(info)
      -- ZHC null-key scene RX rows precede named TX rows. Its Object.assign
      -- keeps the first scene value; ordinary named relay rows keep the last.
      if value ~= nil and (not state.first or states[info.dp] == nil) then
        states[info.dp] = value
      end
      if action and first_action == nil and value ~= nil then
        first_action, action_value = action, action.values[value and 1 or 2]
      end
    elseif action and first_action == nil and numeric_types[info.datatype] and
        type(info.value) == "number" and info.value == 0 then
      -- Exact on-air datatype is deliberately not fixed to ENUM. The shared
      -- parser decoded this actual VALUE/ENUM/BITMAP packet before this check.
      first_action, action_value = action, action.values[1]
    end
  end
  for dp, value in pairs(states) do
    device:emit_component_event({id=state_routes[dp].component},
      capabilities.switch.switch(value and "on" or "off"))
  end
  if first_action then first_action.emit(device, action_value) end
end

local function to_boolean(value)
  if type(value) == "boolean" then return value end
  -- Standard switch on/off handlers supply booleans. No inferred toggle.
  return nil
end

local definition = {
  profile="switches-t3e-mua6ucdj", package_group="switch-panel",
  datapoints={},
  magic_packet=false, mcu_version_request_on_configure=false,
  query_on_configure=false, query_on_announce=false,
  initial_custom_state_query=false, refresh_state_query=false, post_switch_state_query=false,
  auto_time=false, auto_connection_status=true, time_start="off", force_time_updates=false,
  component_to_endpoint=function() return 1 end,
  endpoint_to_component=function() return "main" end,
  zigbee_message_handler=on_message,
  configure=function(_, device)
    tuya.send_magic_packet(device)
    -- Upstream seq is UINT16 little endian. Keep firmware metadata separate
    -- from user-facing state and don't manufacture a capability event.
    local firmware = device.data and device.data.firmwareFullVersion
    if not firmware or firmware == "" then
      tuya.send_raw(device, 0x10, "\x02\0")
    end
  end,
}
for dp, route in pairs(state_routes) do
  definition.datapoints[#definition.datapoints+1] = tuya.dp_binary(dp, {
    name="switch", component=route.component, endpoint=1,
    -- Writes use the normal app->named mapping->protocol sender. RX lives in
    -- on_message so datatype guards, multi-DP precedence and dedup are shared
    -- by all state/action effects of the same packet without duplicate emits.
    write_only=true, to_device=to_boolean,
    suppress_optimistic_state=true, command_id=0x00, transaction=0x0100, match_transaction=false,
  })
end
table.sort(definition.datapoints, function(a, b) return a.dp < b.dp end)
register(definition, {{manufacturer="_TZE200_mua6ucdj", model="TS0601"}})
return {id="ef00.switch.panel.t3e_mua6ucdj", registrations=registrations, }
