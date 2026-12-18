-- Third Reality Smart Filter Sensor. Pressure depends on the interview descriptor.
local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"
local caps = require "st.capabilities"
local types = require "st.zigbee.data_types"
local constants = require "st.zigbee.constants"
local log = require "log"
local definitions, register = family.definition_registry()
local ID = {
  battery="concertmirror08464.trfBatteryPercent",
  dirty="concertmirror08464.trfDirtyLevel",
  pressure="concertmirror08464.trfPressure",
}
local PROFILE = "sensors-thirdreality-filter"
local NO_PRESSURE_PROFILE = "sensors-thirdreality-filter-no-pressure"

local function scalar(value)
  return type(value) == "table" and value.value or value
end
local function address(value)
  value=scalar(value)
  return type(value) == "string" and tonumber(value,16) or value
end
local function endpoints(device,cluster)
  local result={}
  for _, endpoint in pairs(device.zigbee_endpoints or {}) do
    if device:supports_server_cluster(cluster,endpoint.id) then result[#result+1]=endpoint.id end
  end
  table.sort(result)
  return result
end
local function pressure_supported(device)
  return #endpoints(device,0x0403)>0
end
local function observed_value(value,device,context,mapping)
  local rx=context and context.zb_rx
  if not rx or not rx.address_header or not rx.body or not rx.body.zcl_header then return nil end
  local cluster,attribute,datatype=mapping.cluster_id,mapping.attribute_id,mapping.data_type.ID
  local a,h=rx.address_header,rx.body.zcl_header
  local endpoint=scalar(a.src_endpoint)
  local source,expected=address(a.src_addr),address(device:get_short_address())
  if not endpoint or source==nil or expected==nil or source~=expected or scalar(a.profile)~=0x0104 or
      scalar(a.cluster)~=cluster or scalar(a.dest_endpoint)~=constants.HUB.ENDPOINT or
      not device:supports_server_cluster(cluster,endpoint) or h.frame_ctrl:is_mfg_specific_set() or
      h.frame_ctrl:get_frame_type()~=0 or not h.frame_ctrl:is_direction_set() then return nil end
  local command=scalar(h.cmd)
  if command~=1 and command~=10 then return nil end
  local data
  for _, record in ipairs(rx.body.zcl_body and rx.body.zcl_body.attr_records or {}) do
    if scalar(record.attr_id)==attribute then
      if data or (command==1 and scalar(record.status)~=0) then return nil end
      if scalar(record.data_type)~=datatype or record.data==nil then return nil end
      data=record.data
    end
  end
  if not data then return nil end
  if datatype==0x39 then
    -- API16 FloatABC.value adds a hidden bit even for exceptional exponents.
    -- Keep the typed binary32 fields. Exponent 255 is Inf/NaN, 0 is subnormal.
    if data.exponent==128 then return nil end
    if data.exponent==-127 then
      return (data.sign_bit==1 and -1 or 1)*data.mantissa*2^(-126)
    end
  end
  return scalar(value)
end
local function publish(device,id,attribute,value,unit)
  if type(value)~="number" or value~=value or value==math.huge or value==-math.huge then return end
  if not device:supports_capability_by_id(id,"main") then return end
  local capability=caps.get_capability_definition(id,1)
  device:emit_component_event({id="main"},capability[attribute]({value=value,unit=unit}))
end
local function mapping(name,cluster,attribute,datatype,handler,reporting)
  return zcl.cluster_attribute(cluster,attribute,{
    name=name,component="main",data_type=datatype,read_only=true,
    read_on_configure=false,read_on_refresh=false,reporting_defaults=reporting,
    suppress_optimistic_state=true,from_device=observed_value,handler=handler,
  })
end
local mappings={
  mapping("trf_battery_percent",1,0x21,types.Uint8,function(device,value)
    if type(value)=="number" and value>=0 and value<255 and value%1==0 then
      publish(device,ID.battery,"batteryPercent",value/2,"%")
    end
  end,{minimum_interval=3600,maximum_interval=65000,reportable_change=10,
    supported=function(device) return #endpoints(device,1)>0 end}),
  mapping("trf_dirty_level",0x000c,0x55,types.SinglePrecisionFloat,function(device,value)
    -- Upstream has no numeric bounds: preserve finite negative and >100 reports.
    publish(device,ID.dirty,"dirtyLevel",value,"%")
  end),
  mapping("trf_pressure",0x0403,0,types.Int16,function(device,value)
    if type(value)=="number" and value>=-32767 and value<=32767 and value%1==0 then
      publish(device,ID.pressure,"pressure",value,"hPa")
    end
  end,{minimum_interval=10,maximum_interval=3600,reportable_change=5,all_endpoints=true,supported=pressure_supported}),
}
local function read_all(device)
  local battery_endpoint=endpoints(device,1)[1]
  if battery_endpoint then
    zcl.read_attribute(device,1,0x21,battery_endpoint)
    -- The pinned explicit battery getter tries voltage too; voltage has no expose.
    zcl.read_attribute(device,1,0x20,battery_endpoint)
  end
  for _, endpoint in ipairs(endpoints(device,0x000c)) do zcl.read_attribute(device,0x000c,0x55,endpoint) end
  for _, endpoint in ipairs(endpoints(device,0x0403)) do zcl.read_attribute(device,0x0403,0,endpoint) end
end
local function family_profile(device)
  -- Both variants have the same mandatory items. Let the descriptor choose the
  -- variant even when native profile.id is a UUID instead of the YAML name.
  return device:supports_capability_by_id(ID.battery,"main") and
    device:supports_capability_by_id(ID.dirty,"main") and
    device:supports_capability_by_id("refresh","main") and
    device:supports_capability_by_id("signalStrength","main")
end
local function ensure_profile(device)
  local pressure=pressure_supported(device)
  if family_profile(device) and device:supports_capability_by_id(ID.pressure,"main")==pressure then
    return true
  end
  -- Read the full name after the reporting author has bound the primary profile.
  local selected=pressure and definitions[1].profile or NO_PRESSURE_PROFILE
  log.info("3RAP0149BZ descriptor profile request "..selected)
  device:try_update_metadata({profile=selected})
  return false
end
register({
  profile=PROFILE,magic_packet=false,initial_custom_state_query=false,query_on_announce=false,
  auxiliary_profiles={NO_PRESSURE_PROFILE},parent_profile_matches=family_profile,
  component_to_endpoint_map={main=1},zcl_clusters=mappings,parent_refresh=read_all,
  runtime_start=ensure_profile,
  configure=function(driver,device)
    log.info("3RAP0149BZ configure actual supported getter/reporting clusters")
    if not ensure_profile(device) then return end
    local battery_endpoint=endpoints(device,1)[1]
    if battery_endpoint then
      local endpoint=battery_endpoint
      zcl.bind_cluster(device,1,driver.environment_info.hub_zigbee_eui,endpoint)
      zcl.configure_reporting(device,{cluster=1,attribute=0x21,data_type=types.Uint8,
        minimum_interval=3600,maximum_interval=65000,reportable_change=10},endpoint,{auto_endpoint=true})
      zcl.read_attribute(device,1,0x21,endpoint)
    end
    for _, endpoint in ipairs(endpoints(device,0x0403)) do
      zcl.bind_cluster(device,0x0403,driver.environment_info.hub_zigbee_eui,endpoint)
      zcl.configure_reporting(device,{cluster=0x0403,attribute=0,data_type=types.Int16,
        minimum_interval=10,maximum_interval=3600,reportable_change=5},endpoint,{auto_endpoint=true})
      zcl.read_attribute(device,0x0403,0,endpoint)
    end
    -- No dirty-level reporting, private cluster, calibration, reset, or write is declared by the pin.
    for _, endpoint in ipairs(endpoints(device,0x000c)) do zcl.read_attribute(device,0x000c,0x55,endpoint) end
  end,
},{family.create_fingerprint("Third Reality, Inc","3RAP0149BZ")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zsv"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.sensors.thirdreality_filter", registrations = definitions, }
