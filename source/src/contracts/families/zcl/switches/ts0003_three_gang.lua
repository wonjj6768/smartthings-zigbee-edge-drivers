-- ZHC 3602110 devices/tuya.ts 19053-19091. Only the two previously unregistered pairs.
-- The four prior TS0003 aliases stay on zcl.switches.switches[60] and rpt-lek.
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"

local definitions, register = family.definition_registry()
local ON = 0x0006
local components = {"main","switch2","switch3"}
local function supports(device, ep)
  return ep ~= nil and device:supports_server_cluster(ON, ep)
end

-- Reject a crossed or stale settings mapping even if the incoming wire is well formed.
-- A matching TS0003 model alone does not authorize an attribute.
local function setting_target(device, mapping)
  if device:get_model() ~= "TS0003" then return false end
  local maker, ep = device:get_manufacturer(), mapping.endpoint
  if maker ~= "_TZ3000_3hjasqun" and maker ~= "_TZ3000_qkixdnon" then return false end
  if not components[ep] or components[ep] ~= mapping.component then return false end
  if mapping.cluster_id == ON and mapping.attribute_id == 0x5000 then return ep == 1 end
  if maker == "_TZ3000_qkixdnon" then
    return ep == 1 and mapping.cluster_id == ON and mapping.attribute_id == 0x8002
  end
  return mapping.cluster_id == 0xE001 and mapping.attribute_id == 0xD010
end

local function observed(raw, device, context, mapping)
  if mapping.attribute_id ~= 0 and not setting_target(device, mapping) then return end
  local rx = context and context.zb_rx
  local address, body = rx and rx.address_header, rx and rx.body
  local header = body and body.zcl_header
  local frame = header and header.frame_ctrl and header.frame_ctrl.value
  local cmd = header and header.cmd and header.cmd.value
  if not address or (cmd ~= 1 and cmd ~= 10) or (frame ~= 0x08 and frame ~= 0x18)
      or header.mfg_code ~= nil or context.mfg_code ~= nil
      or not address.src_addr or address.src_addr.value ~= device:get_short_address()
      or not address.profile or address.profile.value ~= 0x0104
      or not address.cluster or address.cluster.value ~= mapping.cluster_id
      or not address.src_endpoint or address.src_endpoint.value ~= mapping.endpoint
      or not supports(device, mapping.endpoint) then return end
  local found = false
  for _, r in ipairs(body.zcl_body and body.zcl_body.attr_records or {}) do
    if r.attr_id and r.attr_id.value == mapping.attribute_id then
      local status = r.status and r.status.value
      if found or (cmd == 1 and status ~= 0) or (status ~= nil and status ~= 0)
          or not r.data_type or r.data_type.value ~= (mapping.attribute_id == 0 and 0x10 or 0x30)
          or not r.data or r.data.value ~= raw then return end
      found = true
    end
  end
  if not found then return end

  if mapping.attribute_id == 0 then
    if raw == 0 or raw == false then return false end
    if raw == 1 or raw == true then return true end
    return
  end
  if mapping.attribute_id == 0x5000 then return ({[0]="OFF",[1]="ON"})[raw] end
  return ({[0]="off",[1]="on",[2]="previous"})[raw]
end

local function setting(device, mapping, value, context)
  if not context or not setting_target(device, mapping) then return false end
  local ep = mapping.endpoint
  if context.component_id ~= mapping.component or context.endpoint ~= ep or not supports(device,ep) then return false end
  local raw = mapping.to_device(value)
  if raw == nil then return false end
  local write = cluster_base.write_attribute(device, types.ClusterId(mapping.cluster_id),
    types.AttributeId(mapping.attribute_id), types.Enum8(raw))
  if device:send(write:to_endpoint(ep)) == false then return false end
  zcl.read_attribute(device,mapping.cluster_id,mapping.attribute_id,ep)
  return true
end

local function actuate(device, ep, command, bytes)
  if not supports(device, ep) then return false end
  if zcl.send_raw_cluster_command(device, ON, command, bytes, ep) == false then return false end
  -- Request a fresh observation. An ACK never supplies state.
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

local function relay(profile, global)
  -- Keep OnOff reports separate: send_named_command would otherwise preempt writers.switch.
  local mappings = zcl.multi_switch(3, {
    name="ts0003_observed_switch", read_only=true, index_offset=1,
    suppress_optimistic_state=true, from_device=observed,
  })
  local commands, writers, endpoints, inverse = {}, {}, {}, {}
  local function option(ep, cluster, id, name, event, values)
    mappings[#mappings+1] = zcl.cluster_attribute(cluster,id,{
      name=name, endpoint=ep, component=components[ep], emit=event,
      data_type=types.Enum8, write_type=types.Enum8, read_on_configure=true,
      suppress_optimistic_state=true, from_device=observed, sender=setting,
      to_device=function(value) return values[value] end,
    })
  end
  mappings[#mappings+1]=zcl.tuya_magic_packet({endpoint=1})
  local modes={off=0,on=1,previous=2}
  if global then
    option(1,ON,0x8002,"ts0003_bseed_restore",emit.ts0003BseedRestore(),modes)
  else
    option(1,0xE001,0xD010,"ts0003_gang_l1_restore",emit.ts0003GangL1Restore(),modes)
    option(2,0xE001,0xD010,"ts0003_gang_l2_restore",emit.ts0003GangL2Restore(),modes)
    option(3,0xE001,0xD010,"ts0003_gang_l3_restore",emit.ts0003GangL3Restore(),modes)
  end
  option(1,ON,0x5000,"ts0003_gang_backlight",emit.ts0003GangBacklight(),{OFF=0,ON=1})
  local function command(id, name, mapping, argument, writer)
    commands[#commands + 1] = {capability_id=id, command_name=name, mapping_name=mapping, argument_name=argument}
    writers[mapping] = writer
  end
  local ids={"concertmirror08464.ts0003GangL1TimedOn","concertmirror08464.ts0003GangL2TimedOn","concertmirror08464.ts0003GangL3TimedOn"}
  for ep,component in ipairs(components) do
    endpoints[component],inverse[ep]=ep,component
    local key="ts0003_gang_l"..ep
    command(ids[ep],"turnOnFor",key.."_timed_on","onTime",timed(ep,component,false))
    command(ids[ep],"waitAfterOff",key.."_off_wait","offWaitTime",timed(ep,component,true))
  end
  writers.switch = function(device, value, request)
    if type(value) ~= "boolean" or type(request) ~= "table" then return false end
    local ep = endpoints[request.component or "main"]
    -- Consume unaddressable switch requests to prevent switch_command_router
    -- from retrying them on a default endpoint. Never register an ACK echo.
    if ep then actuate(device, ep, value and 1 or 0, "") end
    return true
  end
  command("statelessPowerToggleButton", "setButton", "ts0003_gang_toggle", "button", function(device, value, request)
    return value == "powerToggle" and type(request) == "table"
      and actuate(device, endpoints[request.component or "main"], 2, "")
  end)

  return {
    profile=profile, component_to_endpoint_map=endpoints, endpoint_to_component_map=inverse,
    zcl_clusters=mappings, protocol_writers=writers, capability_commands=commands,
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

local per_channel = relay("switches-ts0003-three-gang",false)
local bseed = relay("switches-ts0003-bseed",true)
register(per_channel, {
  family.create_fingerprint("_TZ3000_3hjasqun", "TS0003"),
})
register(bseed, {
  family.create_fingerprint("_TZ3000_qkixdnon", "TS0003"),
})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-tfex", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree"}},
  {2, "rpt-tiv", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr000600003 = "SwitchThree"}},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.switches.ts0003_three_gang", registrations = definitions, }
