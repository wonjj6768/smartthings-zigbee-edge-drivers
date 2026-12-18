-- ZHC 3602110 easyiot.ts:1114-1173,1494-1589. One registration per endpoint set.
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"

local definitions, register = family.definition_registry()
local ON, STARTUP, LOCK, MODE = 0x0006, 0x4003, 0x8010, 0x8011
local start_value = {off=0, on=1, toggle=2, previous=255}
local start_name = {[0]="off", [1]="on", [2]="toggle", [255]="previous"}
local binary_value = {ON=true, OFF=false}
local components = {"main", "switch2", "switch3", "switch4"}

local function supports(device, ep)
  return ep ~= nil and device:supports_server_cluster(ON, ep)
end

local function observed(raw, device, context, mapping)
  local rx = context and context.zb_rx
  local address, body = rx and rx.address_header, rx and rx.body
  local header = body and body.zcl_header
  local frame = header and header.frame_ctrl and header.frame_ctrl.value
  local cmd = header and header.cmd and header.cmd.value
  if not address or (cmd ~= 1 and cmd ~= 10) or (frame ~= 0x08 and frame ~= 0x18)
      or header.mfg_code ~= nil or context.mfg_code ~= nil
      or not address.src_addr or address.src_addr.value ~= device:get_short_address()
      or not address.profile or address.profile.value ~= 0x0104
      or not address.cluster or address.cluster.value ~= ON
      or not address.src_endpoint or address.src_endpoint.value ~= mapping.endpoint
      or not supports(device, mapping.endpoint) then return end
  local found = false
  for _, r in ipairs(body.zcl_body and body.zcl_body.attr_records or {}) do
    if r.attr_id and r.attr_id.value == mapping.attribute_id then
      local status = r.status and r.status.value
      if found or (cmd == 1 and status ~= 0) or (status ~= nil and status ~= 0)
          or not r.data_type or r.data_type.value ~= mapping.data_type.ID
          or not r.data or r.data.value ~= raw then return end
      found = true
    end
  end
  if not found then return end
  if mapping.attribute_id == STARTUP then return start_name[raw] end
  if raw ~= 0 and raw ~= 1 and raw ~= true and raw ~= false then return end
  local value = raw == true or raw == 1
  if mapping.attribute_id == 0 then return value end
  return value and "ON" or "OFF"
end

local function setting(device, mapping, value, context)
  local ep = mapping.endpoint
  if not supports(device, ep) or context.component_id ~= mapping.component or context.endpoint ~= ep then return false end
  local raw = mapping.to_device(value)
  if raw == nil then return false end
  local tx = cluster_base.write_attribute(device, types.ClusterId(ON),
    types.AttributeId(mapping.attribute_id), mapping.data_type(raw))
  if device:send(tx:to_endpoint(ep)) == false then return false end
  zcl.read_attribute(device, ON, mapping.attribute_id, ep)
  return true
end

local function actuate(device, ep, command, bytes)
  if not supports(device, ep) then return false end
  if zcl.send_raw_cluster_command(device, ON, command, bytes, ep) == false then return false end
  -- There is no ConfigureReporting here. Only a fresh report/read can change state.
  zcl.read_attribute(device, ON, 0, ep)
  return true
end

local function ticks(seconds)
  if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 or seconds > 6553.4 then return end
  return math.floor(seconds * 10 + 0.5)
end

local function timed(ep, component, wait_only)
  return function(device, value, command)
    local args = command and command.args
    if type(args) ~= "table" or (command.component or "main") ~= component then return false end
    for k in pairs(args) do
      if k ~= "offWaitTime" and (wait_only or k ~= "onTime") then return false end
    end
    local seconds = wait_only and 0 or args.onTime
    local wait = args.offWaitTime
    if wait_only then
      if wait == nil or value ~= wait then return false end
    else
      if seconds == nil or value ~= seconds then return false end
      if wait == nil then wait = 0 end
    end
    local on_ticks, wait_ticks = ticks(seconds), ticks(wait)
    if not on_ticks or not wait_ticks then return false end
    return actuate(device, ep, 0x42, string.pack("<BI2I2", 0, on_ticks, wait_ticks))
  end
end

local function relay(profile, channels)
  local mappings, commands, writers, endpoints, inverse = {}, {}, {}, {}, {}
  local function command(id, name, mapping, argument, writer)
    commands[#commands + 1] = {capability_id=id, command_name=name, mapping_name=mapping, argument_name=argument}
    writers[mapping] = writer
  end
  for ep, row in ipairs(channels) do
    local component, key = components[ep], row[1]
    endpoints[component], inverse[ep] = ep, component
    local function attribute(id, suffix, event, lookup)
      local options = {
        name=key .. suffix, endpoint=ep, component=component, emit=event,
        data_type=id == STARTUP and types.Enum8 or types.Boolean,
        read_on_configure=false, read_on_refresh=false, suppress_optimistic_state=true,
        from_device=observed,
      }
      if lookup then
        options.sender = setting
        options.to_device = function(value) return lookup[value] end
      else
        options.read_only = true
      end
      mappings[#mappings + 1] = zcl.cluster_attribute(ON, id, options)
    end
    attribute(0, "_observed", emit.switch())
    attribute(STARTUP, "_startup", row[3], start_value)
    attribute(LOCK, "_child_lock", row[4], binary_value)
    attribute(MODE, "_switch_mode", row[5], binary_value)
    command(row[2], "turnOnFor", key .. "_timed_on", "onTime", timed(ep, component, false))
    command(row[2], "waitAfterOff", key .. "_off_wait", "offWaitTime", timed(ep, component, true))
  end

  writers.switch = function(device, value, request)
    if type(value) ~= "boolean" or type(request) ~= "table" then return false end
    local ep = endpoints[request.component or "main"]
    -- Consume unaddressable switch requests to prevent switch_command_router
    -- from retrying them on a default endpoint. Never register an ACK echo.
    if ep then actuate(device, ep, value and 1 or 0, "") end
    return true
  end
  command("statelessPowerToggleButton", "setButton", "zbsw_toggle", "button", function(device, value, request)
    return value == "powerToggle" and type(request) == "table"
      and actuate(device, endpoints[request.component or "main"], 2, "")
  end)

  local function read(device, ids)
    for _, id in ipairs(ids) do
      for ep = 1, #channels do
        if supports(device, ep) then zcl.read_attribute(device, ON, id, ep) end
      end
    end
    return true
  end
  return {
    profile=profile, component_to_endpoint_map=endpoints, endpoint_to_component_map=inverse,
    zcl_clusters=mappings, protocol_writers=writers, capability_commands=commands,
    zcl_configure=false,
    -- modernExtend.onOff has configureReporting=false. Each binary extension
    -- requests a GET at configure even with reporting disabled.
    configure=function(_, device) return read(device, {LOCK, MODE}) end,
    parent_refresh=function(device) return read(device, {0, STARTUP, LOCK, MODE}) end,
    runtime_start=function(device)
      for ep, id in ipairs(inverse) do
        if supports(device, ep) then
          device:emit_component_event({id=id},
            capabilities.statelessPowerToggleButton.availablePowerToggleButtons({"powerToggle"}))
        end
      end
      return true
    end,
  }
end

local sw1 = relay("switches-easyiot-zbsw-1", {
  {"zbsw1_l1", "concertmirror08464.zbsw1L1TimedOn",
    emit.zbsw1L1Startup(), emit.zbsw1L1ChildLock(), emit.zbsw1L1SwitchMode()},
})
register(sw1, {
  family.create_fingerprint("easyiot", "ZB-SW01"),
  family.create_fingerprint("Lerlink", "ZB-SW01"),
})

local sw2 = relay("switches-easyiot-zbsw-2", {
  {"zbsw2_l1", "concertmirror08464.zbsw2L1TimedOn",
    emit.zbsw2L1Startup(), emit.zbsw2L1ChildLock(), emit.zbsw2L1SwitchMode()},
  {"zbsw2_l2", "concertmirror08464.zbsw2L2TimedOn",
    emit.zbsw2L2Startup(), emit.zbsw2L2ChildLock(), emit.zbsw2L2SwitchMode()},
})
register(sw2, {
  family.create_fingerprint("easyiot", "ZB-SW02"),
  family.create_fingerprint("Lerlink", "ZB-SW02"),
})

local sw3 = relay("switches-easyiot-zbsw-3", {
  {"zbsw3_l1", "concertmirror08464.zbsw3L1TimedOn",
    emit.zbsw3L1Startup(), emit.zbsw3L1ChildLock(), emit.zbsw3L1SwitchMode()},
  {"zbsw3_l2", "concertmirror08464.zbsw3L2TimedOn",
    emit.zbsw3L2Startup(), emit.zbsw3L2ChildLock(), emit.zbsw3L2SwitchMode()},
  {"zbsw3_l3", "concertmirror08464.zbsw3L3TimedOn",
    emit.zbsw3L3Startup(), emit.zbsw3L3ChildLock(), emit.zbsw3L3SwitchMode()},
})
register(sw3, {
  family.create_fingerprint("easyiot", "ZB-SW03"),
  family.create_fingerprint("Lerlink", "ZB-SW03"),
})

local sw4 = relay("switches-easyiot-zbsw-4", {
  {"zbsw4_l1", "concertmirror08464.zbsw4L1TimedOn",
    emit.zbsw4L1Startup(), emit.zbsw4L1ChildLock(), emit.zbsw4L1SwitchMode()},
  {"zbsw4_l2", "concertmirror08464.zbsw4L2TimedOn",
    emit.zbsw4L2Startup(), emit.zbsw4L2ChildLock(), emit.zbsw4L2SwitchMode()},
  {"zbsw4_l3", "concertmirror08464.zbsw4L3TimedOn",
    emit.zbsw4L3Startup(), emit.zbsw4L3ChildLock(), emit.zbsw4L3SwitchMode()},
  {"zbsw4_l4", "concertmirror08464.zbsw4L4TimedOn",
    emit.zbsw4L4Startup(), emit.zbsw4L4ChildLock(), emit.zbsw4L4SwitchMode()},
})
register(sw4, {
  family.create_fingerprint("easyiot", "ZB-SW04"),
  family.create_fingerprint("Lerlink", "ZB-SW04"),
})

return { id = "zcl.switches.easyiot_zb_sw", registrations = definitions, }
