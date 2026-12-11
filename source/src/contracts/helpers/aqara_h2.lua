-- Independent pinned family contract; validation evidence is kept in analysis.
local codec = require "contracts.helpers.aqara_h2_codec"
local zcl = require "protocol.zcl"
local types = require "st.zigbee.data_types"
local base = require "st.zigbee.cluster_base"
local capabilities = require "st.capabilities"
local log = require "log"
local M = {}
local MFG, LUMI = 0x115f, 0xfcc0
local KINDS = {[0x10]=types.Boolean, [0x20]=types.Uint8, [0x21]=types.Uint16, [0x29]=types.Int16,
  [0x23]=types.Uint32, [0x39]=types.SinglePrecisionFloat, [0x41]=types.OctetString}

local function scalar(v)
  if type(v) == "table" and v.value ~= nil then return v.value end
  return v
end

local function publish(device, component, id, attribute, value, unit, metadata)
  if value == nil then return end
  local payload = unit and {value=value, unit=unit} or value
  local capability = capabilities.get_capability_definition(id, 1)
  device:emit_component_event({id=component}, capability[attribute](payload, metadata))
end

local function carrier(context, attribute)
  local rx = context and context.zb_rx
  if not rx then return nil end
  local h = rx.body.zcl_header
  for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
    if record.attr_id.value == attribute then
      return {
        profile=rx.address_header.profile.value, cluster=rx.address_header.cluster.value,
        endpoint=rx.address_header.src_endpoint.value,
        manufacturer=h.frame_ctrl:is_mfg_specific_set() and h.mfg_code.value or nil,
        frame_type=h.frame_ctrl:get_frame_type(), server_to_client=h.frame_ctrl:is_direction_set(),
        command=h.cmd.value, datatype=record.data_type and record.data_type.value,
        status=record.status and record.status.value,
      }
    end
  end
end

local function write(device, endpoint, attribute, kind, value)
  local typed
  -- API16 SinglePrecisionFloat has no ordinary scalar constructor.
  if kind.ID == 0x39 then
    typed = kind.deserialize(require("st.buf").Reader(string.pack("<f", value)))
  else typed = kind(value) end
  local tx = base.write_manufacturer_specific_attribute(device, LUMI, attribute, MFG, kind, typed)
  device:send(tx:to_endpoint(endpoint))
end

function M.build(spec)
  local uk = spec.model == "WP-P09D"
  local endpoints = uk and {1,2,3} or {1}
  local components = uk and {[1]="main", [2]="socketTwo", [3]="usb"} or {[1]="main"}
  local mappings, reads, reports = {}, {}, {}
  local function add(cluster, attribute, name, endpoint, kind, options)
    options = options or {}
    options.name, options.endpoint, options.component = name, endpoint, components[endpoint]
    options.data_type = kind and KINDS[kind] or nil
    options.read_on_configure, options.read_on_refresh, options.configure_reporting = false, false, false
    options.suppress_optimistic_state = true
    local mapping = zcl.cluster_attribute(cluster, attribute, options)
    mappings[#mappings+1] = mapping
    return mapping
  end
  local function observe(cluster, attribute, name, endpoint, kind, manufacturer, fn, readable)
    -- ZHC accepts FCC0 Report/ReadResponse without a manufacturer header.
    -- Keep TX manufacturer-specific; validate optional RX headers in the codec.
    local allow_unflagged = cluster == LUMI and manufacturer == MFG
    local expected = {cluster=cluster, endpoint=endpoint, datatype=kind, manufacturer=manufacturer,
      allow_unflagged_manufacturer=allow_unflagged}
    local mapping = add(cluster, attribute, name, endpoint, kind, {
      read_only=true, mfg_code=not allow_unflagged and manufacturer or nil,
      handler=function(device, raw, context)
        if codec.accept_rx(expected, carrier(context, attribute)) then fn(device, scalar(raw), context) end
      end,
    })
    if readable then reads[#reads+1] = {cluster, attribute, endpoint, manufacturer} end
    return mapping
  end
  local function writer(name, endpoint, cluster, fn)
    return add(cluster, nil, name, endpoint, nil, {write_only=true,
      sender=function(device, _, value, context)
        local accepted = fn(device, value, context)
        if accepted == false then log.warn(spec.model .. " " .. name .. " rejected")
        else log.info(spec.model .. " " .. name .. " queued; awaiting device report") end
        return accepted
      end,
    })
  end
  for _, ep in ipairs(endpoints) do
    local relay = observe(6, 0, "observed_switch", ep, 0x10, nil, function(d,v)
      publish(d,components[ep],"switch","switch",codec.switch(v))
    end, true)
    relay.reporting_defaults = {minimum_interval=0,maximum_interval=65000,reportable_change=1}
    writer("switch", ep, 6, function(d,v)
      if type(v) ~= "boolean" then return false end
      zcl.send_raw_cluster_command(d, 6, v and 1 or 0, "", ep, nil, nil, false)
      zcl.read_attribute(d,6,0,ep)
      return true
    end)
    reports[#reports+1] = {cluster=6,attribute=0,data_type=types.Boolean,
      minimum_interval=0,maximum_interval=65000,reportable_change=1,endpoint=ep}
    -- Meter endpoints intentionally do NOT follow the relay component labels.
    local target = uk and ({[1]="main", [2]="socketOneUsbPower", [3]="socketTwo"})[ep] or "main"
    local power = observe(0x0b04,0x050b,"observed_power",ep,0x29,nil,function(d,v)
      publish(d,target,"powerMeter","power",codec.power(v),"W")
    end, not uk)
    if not uk then
      power.reporting_defaults = {minimum_interval=10,maximum_interval=65000,reportable_change=5}
    end
  end
  if not uk then
    reports[#reports+1] = {cluster=0x0b04,attribute=0x050b,data_type=types.Int16,
      minimum_interval=10,maximum_interval=65000,reportable_change=5,endpoint=1}
  end
  for _, setting in ipairs(spec.settings) do
    local rx_endpoints = setting.global and endpoints or {setting.endpoint}
    local function decode(v)
      if setting.lookup then return codec.enum_from(v, setting.lookup) end
      return codec.overload(v, setting.maximum)
    end
    for _, ep in ipairs(rx_endpoints) do
      observe(LUMI,setting.attribute,"observed_"..setting.mapping,ep,setting.datatype,MFG,function(d,v)
        publish(d,setting.component,setting.capability,setting.state,decode(v),setting.unit)
      end, setting.readable)
    end
    writer(setting.mapping,setting.endpoint,LUMI,function(d,v)
      local raw
      if setting.lookup then raw = codec.enum_to(v,setting.lookup)
      else raw = codec.overload(v,setting.maximum) end
      if raw == nil then return false end
      if setting.datatype == 0x10 then raw = raw == 1 end
      write(d,setting.endpoint,setting.attribute,KINDS[setting.datatype],raw)
      if setting.readable then zcl.read_attribute(d,LUMI,setting.attribute,setting.endpoint,MFG) end
      return true
    end)
  end
  local function telemetry(device, ep, tag, value)
    if tag == 240 then
      for _, setting in ipairs(spec.settings) do
        if setting.attribute == 240 then
          publish(device,setting.component,setting.capability,setting.state,
            codec.enum_from(value,setting.lookup),setting.unit)
        end
      end
      return
    end
    local field, decoded = codec.telemetry(tag,value)
    if field == "energy" then publish(device,"main",spec.energy_capability,"energy",decoded,"kWh")
    elseif field == "current" then publish(device,"main","currentMeasurement","current",decoded,"A")
    elseif field == "power" then publish(device,"main","powerMeter","power",decoded,"W")
    elseif field == "outageCount" then
      publish(device,"main",spec.outage_capability,"outageCount",decoded)
    elseif field == "switch" and not uk then publish(device,components[ep],"switch","switch",decoded) end
    -- WP generic tag100 is unpostfixed upstream; do not guess a relay from it.
  end
  for _, ep in ipairs(endpoints) do
    for _, tag in ipairs({5,100,149,151,152}) do
      local tag_name = tag == 5 and "outage_count" or tag == 149 and "lumi_energy" or "lumi_tag_"..tag
      observe(LUMI,tag,tag_name,ep,nil,MFG,function(d,v,context)
        local actual = carrier(context,tag)
        if actual.datatype and (actual.datatype == 0x10 or
          (actual.datatype >= 0x20 and actual.datatype <= 0x2d) or actual.datatype == 0x39 or actual.datatype == 0x3a) then
          telemetry(d,ep,tag,v)
        end
      end,false)
    end
    observe(LUMI,0x00f7,"lumi_heartbeat",ep,0x41,MFG,function(d,v)
      local values, failure = codec.heartbeat(v)
      if not values then log.warn(spec.model .. " heartbeat rejected: " .. failure); return end
      for _, tag in ipairs({5,100,149,151,152,240}) do
        if values[tag] ~= nil then telemetry(d,ep,tag,values[tag]) end
      end
    end,false)
  end
  if uk then
    for ep=1,2 do
      observe(0x0012,0x0055,"button_action",ep,0x21,nil,function(d,v)
        publish(d,components[ep],"button","button",codec.action(v),nil,{state_change=true})
      end,false)
    end
  end
  writer("identify",1,3,function(d,v)
    v = codec.number(v,1,30,true)
    if not v then return false end
    zcl.send_raw_cluster_command(d,3,0,string.pack("<I2",v),1,nil,nil,false)
    return true
  end)
  local function refresh(device)
    for _, row in ipairs(reads) do zcl.read_attribute(device,row[1],row[2],row[3],row[4]) end
  end
  local component_map = {main=1}
  if uk then component_map = {main=1,socketTwo=2,usb=3,socketOneUsbPower=2} end
  return {
    profile=spec.profile,package_group="zcl-plugs",magic_packet=false,
    initial_custom_state_query=false,query_on_announce=false,
    component_to_endpoint_map=component_map,endpoint_to_component_map=components,
    zcl_clusters=mappings,capability_commands=spec.commands,parent_refresh=refresh,
    runtime_start=function(device)
      if uk then
        for _, comp in ipairs({"main","socketTwo"}) do
          publish(device,comp,"button","supportedButtonValues",{"pushed","double","held","up"})
          publish(device,comp,"button","numberOfButtons",1)
        end
      end
      -- Only static support metadata. No device state initialization or timer.
    end,
    configure=function(driver,device)
      for _, ep in ipairs(endpoints) do zcl.bind_cluster(device,6,driver.environment_info.hub_zigbee_eui,ep) end
      if not uk then zcl.bind_cluster(device,0x0b04,driver.environment_info.hub_zigbee_eui,1) end
      for _, report in ipairs(reports) do zcl.configure_reporting(device,report,report.endpoint) end
      refresh(device)
    end,
    announce_handler=function() return true end,
  }
end

return M
