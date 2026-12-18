local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.engo_erel16zb"
local zcl = require "protocol.zcl"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local device_management = require "st.zigbee.device_management"
local ReadAttribute = require "st.zigbee.zcl.global_commands.read_attribute"

local registrations, register = helpers.definition_registry()
local writers, commands = {}, {}
local PREFIX = "erel16zb:"
-- The ordered catalog in package_manifest.json selects zcl-switch-3-wonjj6768.
local definition = {
  profile="switch-engo-erel16zb", component_to_endpoint_map={main=1},
  zcl_clusters={}, protocol_writers=writers, capability_commands=commands,
  magic_packet=false, bind_basic_on_configure=false, query_on_configure=false,
  query_on_announce=false, initial_custom_state_query=false, refresh_state_query=false,
  post_switch_state_query=false, auto_time=false, auto_connection_status=false,
  respond_to_mcu_version_response=false,
}
local function endpoint_present(device)
  for _, ep in pairs(device.zigbee_endpoints or {}) do if ep.id==1 then return true end end
  return false
end
local function allowed(device, command)
  return endpoint_present(device) and (not command or command.component==nil or command.component=="main")
end
local function read(device, cluster, ids)
  if not endpoint_present(device) then return false end
  local tx = cluster_base.read_attribute(device,types.ClusterId(cluster),types.AttributeId(ids[1]))
  local attributes = {}
  for _, id in ipairs(ids) do attributes[#attributes+1]=types.AttributeId(id) end
  tx.body.zcl_body=ReadAttribute.ReadAttribute(attributes)
  return device:send(tx:to_endpoint(1))~=false
end
local function raw(device, command, cluster, id, payload, disable_response)
  if not allowed(device,command) then return false end
  return zcl.send_raw_cluster_command(device,cluster,id,payload,1,nil,nil,disable_response)~=false
end
local function write_enum(device, command, cluster, attribute, value, disable_response)
  if not allowed(device,command) or value==nil then return false end
  local tx = cluster_base.write_attribute(device,types.ClusterId(cluster),types.AttributeId(attribute),types.Enum8(value)):to_endpoint(1)
  if disable_response then tx.body.zcl_header.frame_ctrl:set_disable_default_response() end
  return device:send(tx)~=false
end
local function add(capability, command, mapping, argument)
  commands[#commands+1]={capability_id=capability,command_name=command,mapping_name=mapping,argument_name=argument}
end
writers.switch=function(device,value,command)
  if type(value)~="boolean" then return false end
  -- Ordinary state commands cancel the physical countdown. Only real RX can
  -- report that cancellation; an accepted request never emits countdown0.
  return raw(device,command,6,value and 1 or 0,"")
end
writers.erel_switch_type=function(device,value,command)
  return write_enum(device,command,0xE001,0xD030,codec.enum_to("switch_type",value),true)
end
writers.erel_power_on=function(device,value,command)
  return write_enum(device,command,0xE001,0xD010,codec.enum_to("power_on",value),false)
end
writers.erel_indicator=function(device,value,command)
  return write_enum(device,command,6,0x8001,codec.enum_to("indicator",value),false)
end
writers.erel_countdown=function(device,value,command)
  local payload=codec.countdown_to(value)
  return payload~=nil and raw(device,command,6,0x42,payload)
end
writers.erel_toggle=function(device,_,command) return raw(device,command,6,2,"") end
writers.erel_state_countdown=function(device,_,command)
  local args=command and command.args or {}
  local state,payload=codec.state_command(args.state),codec.countdown_to(args.countdown)
  if state==nil or payload==nil or not allowed(device,command) then return false end
  if not raw(device,command,6,state,"") then return false end
  return raw(device,command,6,0x42,payload)
end
writers.erel_state_countdown_text=function(device,_,command)
  local state,payload=codec.state_countdown_text(command and command.args and command.args.request)
  if state==nil or not allowed(device,command) then return false end
  if not raw(device,command,6,state,"") then return false end
  return raw(device,command,6,0x42,payload)
end
add("concertmirror08464.erelSwitchType","setSwitchType","erel_switch_type","switchType")
add("concertmirror08464.erelPowerOn","setPowerOn","erel_power_on","powerOn")
add("concertmirror08464.erelIndicatorMode","setIndicatorMode","erel_indicator","indicatorMode")
add("concertmirror08464.erelCountdown","setCountdown","erel_countdown","countdown")
add("concertmirror08464.erelCountdown","toggle","erel_toggle")
add("concertmirror08464.erelCountdown","setStateCountdown","erel_state_countdown")
add("concertmirror08464.erelCountdown","setStateCountdownText","erel_state_countdown_text")

definition.parent_refresh=function(device)
  read(device,6,{0,0x4001,0x8001})
  read(device,0xE001,{0xD030,0xD010})
  return true
end
local MAGIC={4,0,1,5,7,0xFFFE}
definition.configure=function(driver,device)
  if not endpoint_present(device) then return end
  -- index.ts runs the explicit configure before inherited configure hooks:
  -- explicit Basic magic + OnOff bind, then tuyaBase's Basic magic.
  read(device,0,MAGIC)
  device:send(device_management.build_bind_request(device,6,driver.environment_info.hub_zigbee_eui,1))
  read(device,0,MAGIC)
end

local function publish_main(device,event) device:emit_component_event({id="main"},event) end
local function body_bytes(body)
  if type(body)~="table" then return end
  if type(body.body_bytes)=="string" then return body.body_bytes end
  if type(body._serialize)=="function" then return body:_serialize() end
end
local function observed_version(device,version)
  local zigbee=device:get_field(PREFIX.."app_version")
  if device:get_field(PREFIX.."native_firmware") or not zigbee or not version then return end
  device:set_field(PREFIX.."firmware_id","Zigbee module: "..codec.version(zigbee)..", MCU module: "..codec.version(version),{persist=true})
end
definition.zigbee_message_handler=function(device,rx)
  local address, header=rx.address_header,rx.body and rx.body.zcl_header
  if not address or not header or address.profile.value~=0x0104 or address.src_endpoint.value~=1 or not endpoint_present(device) or
    header.frame_ctrl:is_mfg_specific_set() or not header.frame_ctrl:is_direction_set() then return end
  local cluster, command=address.cluster.value,header.cmd.value
  local body=rx.body.zcl_body
  local frame_type=header.frame_ctrl:get_frame_type()
  if frame_type==1 then
    if cluster==0xEF00 then
      local bytes=body_bytes(body)
      if command==0x25 then
        local reply=codec.gateway_reply(bytes)
        if reply then raw(device,nil,0xEF00,0x25,reply,true) end
      elseif command==0x11 then
        observed_version(device,codec.mcu_version(bytes))
      end
      -- tuyaBase timeStart is explicitly off. No time/DP query or periodic
      -- update is introduced, and no UI preference is added for Z2M options.
    end
    return
  end
  if frame_type~=0 or (command~=0x0A and command~=1) or type(body)~="table" then return end
  for _, record in ipairs(body.attr_records or {}) do
    if (record.status==nil or record.status.value==0) and record.attr_id and record.data_type and record.data then
      local attr,kind,value=record.attr_id.value,record.data_type.value,record.data.value
      if cluster==6 then
        if attr==0 and kind==0x10 and (value==true or value==false or value==0 or value==1) then
          publish_main(device,capabilities.switch.switch((value==true or value==1) and "on" or "off"))
        elseif (attr==0x4001 or attr==0x4002) and kind==0x21 and codec.countdown_from(value) then
          publish_main(device,capabilities["concertmirror08464.erelCountdown"].countdown({value=value,unit="s"}))
        elseif attr==0x8001 and kind==0x30 then
          local name=codec.enum_from("indicator",value)
          if name then publish_main(device,capabilities["concertmirror08464.erelIndicatorMode"].indicatorMode(name)) end
        end
      elseif cluster==0xE001 and kind==0x30 then
        if attr==0xD030 then
          local name=codec.enum_from("switch_type",value)
          if name then publish_main(device,capabilities["concertmirror08464.erelSwitchType"].switchType(name)) end
        elseif attr==0xD010 then
          local name=codec.enum_from("power_on",value)
          if name then publish_main(device,capabilities["concertmirror08464.erelPowerOn"].powerOn(name)) end
        end
      elseif cluster==0 then
        if attr==1 and kind==0x20 and codec.version(value) then
          device:set_field(PREFIX.."app_version",value,{persist=true})
          if not device:get_field(PREFIX.."native_firmware") and not device:get_field(PREFIX.."firmware_id") then
            device:set_field(PREFIX.."firmware_id",codec.version(value),{persist=true})
          end
        elseif attr==0x4000 and kind==0x42 and type(value)=="string" and #value>0 then
          device:set_field(PREFIX.."native_firmware",value,{persist=true})
          device:set_field(PREFIX.."firmware_id",value,{persist=true})
        end
      end
    end
  end
end
register(definition,{{manufacturer="_TZ3218_sfjr4fnz",model="TS0002"}})
return { id = "zcl.switches.engo_erel16zb", registrations = registrations, }
