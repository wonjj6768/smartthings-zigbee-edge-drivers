-- Complete isolated candidate; module identity kept for the original SDK harness.
local zcl = require "protocol.zcl"
local codec = require "contracts.helpers.sonoff_duo_codec"
local pending_controls = require "contracts.helpers.sonoff_duo_pending"
local types = require "st.zigbee.data_types"
local base = require "st.zigbee.cluster_base"
local caps = require "st.capabilities"
local messages = require "st.zigbee.messages"
local constants = require "st.zigbee.constants"
local zcl_messages = require "st.zigbee.zcl"
local GenericBody = require "st.zigbee.generic_body"
local log = require "log"
local M = {}
local KINDS = {[0x10]=types.Boolean,[0x18]=types.Bitmap8,[0x20]=types.Uint8,
  [0x21]=types.Uint16,[0x29]=types.Int16,[0x30]=types.Enum8,[0x42]=types.CharString}
local COMPONENT = {[1]="main",[2]="switchTwo"}

local function address(value)
  value = codec.scalar(value)
  if type(value) == "number" then return value end
  if type(value) == "string" then return tonumber(value,16) end
end

local function peer_matches(device, rx)
  local actual, expected = address(rx.address_header.src_addr),address(device:get_short_address())
  return actual ~= nil and expected ~= nil and actual == expected
end

-- Read actual SDK record headers, including failed-read status. ACKs and setter
-- values never enter publish(). Ordinary FC11 attributes have NO mfg header.
local function carrier(device, context, cluster, endpoint, attribute, datatype, command_only)
  local rx = context and context.zb_rx
  if not rx or not rx.body or not rx.body.zcl_header or not peer_matches(device,rx) then return nil end
  local a, h = rx.address_header, rx.body.zcl_header
  if codec.scalar(a.profile) ~= 0x0104 or codec.scalar(a.cluster) ~= cluster or
      codec.scalar(a.src_endpoint) ~= endpoint or h.frame_ctrl:is_mfg_specific_set() then return nil end
  local command = codec.scalar(h.cmd)
  local sequence = codec.integer(h.seqno,0,255)
  if sequence == nil then return nil end
  if command_only then
    if h.frame_ctrl:get_frame_type() ~= 1 or h.frame_ctrl:is_direction_set() or command ~= 2 or
        codec.scalar(rx.body_length) ~= 3 then return nil end
    return {rx=rx,command=command,sequence=sequence}
  end
  if h.frame_ctrl:get_frame_type() ~= 0 or not h.frame_ctrl:is_direction_set() or
      (command ~= 1 and command ~= 0x0a) then return nil end
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    if codec.scalar(record.attr_id) == attribute then
      if record.status and codec.scalar(record.status) ~= 0 then return nil end
      if codec.scalar(record.data_type) ~= datatype then return nil end
      return {rx=rx,command=command,sequence=sequence,data=record.data}
    end
  end
end

local function publish(device, component, id, attribute, value, unit, event)
  if value == nil then return end
  local cap = caps.get_capability_definition(id,1)
  local payload = unit and {value=value,unit=unit} or value
  device:emit_component_event({id=component},cap[attribute](payload,event and {state_change=true} or nil))
end

local function plain_write(device, endpoint, cluster, attribute, kind, value)
  local tx = base.write_attribute(device,types.ClusterId(cluster),types.AttributeId(attribute),KINDS[kind](value))
  tx.body.zcl_header.frame_ctrl:unset_disable_default_response()
  device:send(tx:to_endpoint(endpoint))
end

-- Raw global WriteAttributes framing preserves the pinned standard
-- standard ARRAY<Uint8> bytes instead of the inspected API16 ArrayABC shape.
-- No SDK patch, undocumented datatype object or alternate physical state.
local function array_write(device, record)
  local tx = messages.ZigbeeMessageTx({
    address_header=messages.AddressHeader(constants.HUB.ADDR,constants.HUB.ENDPOINT,
      device:get_short_address(),1,constants.HA_PROFILE_ID,0xfc11),
    body=zcl_messages.ZclMessageBody({
      zcl_header=zcl_messages.ZclHeader({cmd=types.ZCLCommandId(2)}),
      zcl_body=GenericBody.GenericBody(record),
    }),
  })
  device:send(tx:to_endpoint(1))
end

function M.build(spec)
  local mappings, writers, commands, reads, reports = {}, {}, {}, {}, {}
  commands[1] = {capability_id="momentary",command_name="push",mapping_name="toggle"}
  writers.toggle = function(device,_,command_context)
    local ep = ({main=1,switchTwo=2})[command_context.component or "main"]
    if not ep then return false end
    zcl.send_raw_cluster_command(device,6,2,"",ep,nil,nil,false)
    zcl.read_attribute(device,6,0,ep)
    return true
  end
  local key = "__" .. spec.prefix .. "_"
  local function observe(name,cluster,attribute,endpoint,kind,fn,readable,options)
    options = options or {}
    options.name,options.endpoint,options.component = name,endpoint,COMPONENT[endpoint]
    options.data_type = KINDS[kind]
    options.read_only,options.configure_reporting = true,false
    options.read_on_configure,options.read_on_refresh,options.suppress_optimistic_state = false,false,true
    options.handler = function(device, raw, context)
      local actual = carrier(device,context,cluster,endpoint,attribute,kind)
      if actual then fn(device,codec.scalar(raw),actual,context) end
    end
    local mapping = zcl.cluster_attribute(cluster,attribute,options)
    mappings[#mappings+1] = mapping
    if readable then reads[#reads+1] = {cluster,attribute,endpoint} end
    return mapping
  end
  local function command(setting, fn)
    commands[#commands+1] = {capability_id=setting.id,command_name=setting.command,
      argument_name=setting.argument,mapping_name=setting.mapping}
    writers[setting.mapping] = function(device,value,command_context)
      if (command_context.component or "main") ~= setting.component then return false end
      local accepted = fn(device,value,command_context)
      if accepted ~= true then log.warn(spec.model .. " rejected " .. setting.mapping)
      else log.info(spec.model .. " accepted " .. setting.mapping .. "; no physical request-state echo") end
      return accepted == true
    end
  end
  for ep=1,2 do
    local endpoint = ep
    local mapping = observe("observed_switch_"..ep,6,0,ep,0x10,function(device,value)
      local state = codec.boolean(value)
      if state ~= nil then publish(device,COMPONENT[endpoint],"switch","switch",state and "on" or "off") end
    end,true)
    mapping.reporting_defaults = {minimum_interval=1,maximum_interval=1800,reportable_change=0}
    reports[#reports+1] = {cluster=6,attribute=0,data_type=types.Boolean,endpoint=ep,
      minimum_interval=1,maximum_interval=1800,reportable_change=0}
    mappings[#mappings+1] = zcl.cluster_attribute(6,nil,{
      name="switch",endpoint=ep,component=COMPONENT[ep],write_only=true,
      configure_reporting=false,read_on_configure=false,read_on_refresh=false,
      suppress_optimistic_state=true,
      sender=function(device,_,value,context)
        if context.endpoint ~= endpoint or type(value) ~= "boolean" then return false end
        zcl.send_raw_cluster_command(device,6,value and 1 or 0,"",endpoint,nil,nil,false)
        zcl.read_attribute(device,6,0,endpoint)
        return true
      end,
    })
  end

  local detach = {}
  for _, setting in ipairs(spec.settings) do
    if setting.kind == "detach" then
      detach[#detach+1] = setting
    else
      local row = setting
      observe("observed_"..row.mapping,row.cluster,row.attribute,row.endpoint,row.datatype,
        function(device,value)
          local decoded
          if row.kind == "number" then
            local raw = codec.integer(value,0,65535)
            decoded = raw and raw/2 or nil -- RX0 is real; SET still starts at0.5.
          elseif row.datatype == 0x10 then
            local bool = codec.boolean(value)
            if bool ~= nil then decoded = bool and "enabled" or "disabled" end
          else decoded = codec.enum_from(value,row.lookup) end
          publish(device,row.component,row.id,row.attribute_name,decoded,row.unit)
        end,true)
      command(row,function(device,value)
        local encoded
        if row.kind == "number" then encoded = codec.half_seconds(value,0.5,3599.5)
        else encoded = codec.enum_to(value,row.lookup) end
        if encoded == nil then return false end
        if row.datatype == 0x10 then encoded = encoded == 1 end
        plain_write(device,row.endpoint,row.cluster,row.attribute,row.datatype,encoded)
        zcl.read_attribute(device,row.cluster,row.attribute,row.endpoint)
        return true
      end)
    end
  end

  -- Read-through global-mask RMW. Only a successful, correlated EP1 read
  -- response may continue a pending write. Reports only publish observed bits.
  -- Sequence retention across SDK send remains an explicit parent SDK gate.
  observe("observed_detach_mask",0xfc11,0x0019,1,0x18,function(device,value,actual)
    local mask = codec.integer(value,0,255)
    if not mask then return end
    for _, row in ipairs(detach) do
      publish(device,row.component,row.id,row.attribute_name,
        (mask & (1 << row.bit)) ~= 0 and "enabled" or "disabled")
    end
    local pending = device:get_field(key.."detach_pending")
    if pending and actual.command == 1 and actual.sequence == pending.sequence then
      device:set_field(key.."detach_pending",nil)
      for bit,wanted in pairs(pending.bits) do
        if wanted then mask = mask | (1 << bit) else mask = mask & (~(1 << bit) & 255) end
      end
      plain_write(device,1,0xfc11,0x0019,0x18,mask)
      zcl.read_attribute(device,0xfc11,0x0019,1)
    end
  end,true)
  for _, setting in ipairs(detach) do
    local row = setting
    command(row,function(device,value)
      if value ~= "enabled" and value ~= "disabled" then return false end
      local pending = device:get_field(key.."detach_pending")
      if pending then pending.bits[row.bit] = value == "enabled"; return true end
      local sequence = ((device:get_field(key.."rmw_sequence") or 0) % 255)+1
      device:set_field(key.."rmw_sequence",sequence)
      local tx = base.read_attribute(device,types.ClusterId(0xfc11),types.AttributeId(0x0019)):to_endpoint(1)
      tx.body.zcl_header.seqno = types.Uint8(sequence)
      pending = {sequence=sequence,bits={[row.bit]=value=="enabled"}}
      device:set_field(key.."detach_pending",pending)
      device:send(tx)
      device.thread:call_with_delay(10,function()
        if device:get_field(key.."detach_pending") == pending then
          device:set_field(key.."detach_pending",nil)
          log.warn(spec.model .. " detach read timed out; pending request discarded")
        end
      end)
      return true
    end)
  end

  observe("actual_firmware",0,0x4000,1,0x42,function(device,value)
    if type(value) == "string" then device:set_field(key.."firmware",value) end
  end,true)
  local function emit_action(device,endpoint,value,actual)
    local duplicate_key = key.."action_"..endpoint
    local signature = tostring(codec.scalar(actual.rx.address_header.cluster))..":"..
      tostring(actual.command)..":"..tostring(actual.sequence)..":"..value
    local last, now = device:get_field(duplicate_key),os.time()
    if last and last.signature == signature and now >= last.at and now-last.at <= 2 then return end
    device:set_field(duplicate_key,{signature=signature,at=now})
    local row = spec.actions[endpoint]
    publish(device,row.component,row.id,"action",value,nil,true)
  end
  for ep=1,2 do
    local endpoint = ep
    observe(spec.actions[ep].mapping,0xfc11,0x0028,ep,0x20,function(device,value,actual)
      if actual.command ~= 0x0a or not codec.firmware_at_least(device:get_field(key.."firmware"),spec.minimum_firmware) then return end
      local action = ({[2]="double_click",[3]="long_press",[4]="switch_on",[5]="switch_off"})[value]
      if action then emit_action(device,endpoint,action,actual) end
    end,false)
    local toggle = zcl.cluster_attribute(6,nil,{
      name="observed_toggle_"..ep,endpoint=ep,component=COMPONENT[ep],
      read_only=true,command_id=2,configure_reporting=false,read_on_configure=false,read_on_refresh=false,
      -- Source command-only mappings invoke the extractor as the callback;
      -- mapping.handler is intentionally not dispatched for attribute_id=nil.
      command_extractor=function(rx,device)
        local actual = carrier(device,{zb_rx=rx},6,endpoint,nil,nil,true)
        if actual then emit_action(device,endpoint,"toggle",actual) end
      end,
    })
    mappings[#mappings+1] = toggle
    reports[#reports+1] = {cluster=0xfc11,attribute=0x0016,data_type=types.Uint8,endpoint=ep,
      minimum_interval=0,maximum_interval=3600,reportable_change=1}
  end

  local function send_inching(device,value,endpoint)
    local payload = codec.inching(value,endpoint)
    if not payload then return false end
    return zcl.send_raw_cluster_command(device,0xfc11,1,payload,endpoint,nil,0x1286,false)
  end
  local function send_sequence(device,value,sequence)
    local record = codec.sequence_array_record(value,sequence)
    if not record then return false end
    array_write(device,record)
    return true -- Only queued; no unsupported GET or device-state acknowledgement.
  end
  for _, setting in ipairs(spec.inching or {}) do
    local row = setting
    command(row,function(device,value)
      -- Actual pinned LIST_UINT8 command bytes, not OctetString framing.
      return send_inching(device,value,row.endpoint)
    end)
  end
  for _, setting in ipairs(spec.sequences or {}) do
    local row = setting
    command(row,function(device,value)
      return send_sequence(device,value,row.sequence)
    end)
  end
  if spec.sequences then
    observe(spec.stepper_mapping,0xfc11,0x0022,1,0x48,function(device,_,actual)
      if actual.command ~= 0x0a then return end -- Pin accepts reports, not ReadResponse.
      local bytes = codec.received_array(actual.data)
      local values = bytes and codec.sequence_reports(bytes)
      if not values then log.warn(spec.model .. " stepper SDK array rejected"); return end
      for i,value in pairs(values) do
        local row = spec.sequences[i]
        publish(device,"main",row.id,"summary",codec.summary(value))
      end
    end,false)
  end
  -- API16 retains the complete original ZCL bytes as GenericBody after its
  -- typed ARRAY parser warns/fails. Use only this family-owned dispatcher hook.
  -- Normal typed scalar handlers and their validation above are unchanged.
  local function raw_sequence_message(device,rx)
    if not spec.sequences or not rx or not rx.address_header or not rx.body or
        rx.body.NAME ~= "GenericBody" or rx.body.zcl_header ~= nil or
        type(rx.body.body_bytes) ~= "string" or not peer_matches(device,rx) then return end
    local a,bytes = rx.address_header,rx.body.body_bytes
    if codec.scalar(a.profile) ~= 0x0104 or codec.scalar(a.cluster) ~= 0xfc11 or
        codec.scalar(a.src_endpoint) ~= 1 or codec.scalar(a.dest_endpoint) ~= constants.HUB.ENDPOINT or
        codec.scalar(rx.body_length) ~= #bytes then return end
    local values = codec.raw_sequence_report(bytes)
    if not values then return end
    -- The whole report, including siblings and trailing length, has passed.
    -- No report value is ever copied to the independent LOCAL pending fields.
    for i,value in pairs(values) do
      local row = spec.sequences[i]
      publish(device,"main",row.id,"summary",codec.summary(value))
    end
  end
  pending_controls.attach(spec.pending_groups,command,publish,send_inching,send_sequence)
  local function refresh(device)
    for _, row in ipairs(reads) do zcl.read_attribute(device,row[1],row[2],row[3]) end
  end
  return {
    profile=spec.profile,magic_packet=false,initial_custom_state_query=false,query_on_announce=false,
    component_to_endpoint_map={main=1,switchTwo=2},endpoint_to_component_map=COMPONENT,
    zcl_clusters=mappings,protocol_writers=writers,capability_commands=commands,parent_refresh=refresh,
    zigbee_message_handler=spec.sequences and raw_sequence_message or nil,
    runtime_start=function(device)
      device:set_field(key.."detach_pending",nil)
      device:set_field(key.."firmware",nil)
      for ep=1,2 do device:set_field(key.."action_"..ep,nil) end
      -- Only saved local inputs are restored; physical status stays unknown.
      -- No pending Apply command is replayed on init/configure/announce/restart.
      pending_controls.restore(device,spec.pending_groups,publish)
    end,
    configure=function(driver,device)
      log.info(spec.model .. " configure; read only actual getter attributes")
      for ep=1,2 do
        zcl.bind_cluster(device,6,driver.environment_info.hub_zigbee_eui,ep)
        zcl.bind_cluster(device,0xfc11,driver.environment_info.hub_zigbee_eui,ep)
      end
      for _, report in ipairs(reports) do zcl.configure_reporting(device,report,report.endpoint) end
      refresh(device)
      for _, row in ipairs(spec.configure_extra_reads or {}) do
        zcl.read_attribute(device,row[1],row[2],row[3])
      end
    end,
    announce_handler=function() return true end,
  }
end

return M
