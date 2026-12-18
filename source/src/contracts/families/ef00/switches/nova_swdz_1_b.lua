-- ZHC 3602110, devices/tuya.ts:8595-8650. No TO-DM-W/B indicator or backlight.
local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.nova_swdz_1_b"
local tuya = require "protocol.tuya"
local capabilities = require "st.capabilities"

local registrations, register = helpers.definition_registry()
local prefix = "nova_swdz_1_b:"
local reports = {[0x01]=true,[0x02]=true,[0x05]=true,[0x06]=true,[0x0A]=true}
local function endpoint(device) return device:get_endpoint(0xEF00) end

-- tuya_common serializes transaction in network order. 0x0100 encodes the
-- herdsman UINT16 seq=1 as 01 00. Its remaining length/value bytes are BE.
local function write_options(name, transform)
  return {
    name=name, component="main", write_only=true, to_device=transform,
    suppress_optimistic_state=true, command_id=0x00, transaction=0x0100,
    match_transaction=false,
    skip=function(device, value, _, context)
      return (context.component_id and context.component_id~="main") or
        not endpoint(device) or transform(value)==nil
    end,
  }
end
local datapoints = {
  tuya.dp_binary(1,write_options("switch",codec.state_to)),
  tuya.dp_numeric(2,write_options("swdz_brightness",codec.level_to)),
  tuya.dp_numeric(3,write_options("swdz_brightness_min",codec.limit_to)),
  tuya.dp_enum(4,write_options("swdz_light_type",codec.lamp_to)),
  tuya.dp_numeric(5,write_options("swdz_brightness_max",codec.limit_to)),
  tuya.dp_numeric(6,write_options("swdz_countdown",codec.seconds)),
  tuya.dp_enum(14,write_options("swdz_power_on",codec.restore_to)),
}

-- Standard switchLevel is percent. The custom brightness route retains all
-- 255 values. A bare level (even zero) never implicitly writes the switch.
local function brightness_writer(state)
  return function(device, value, command)
    if command and command.component and command.component~="main" then return false end
    local wire
    if state==nil then wire=codec.percent_to(value) else wire=codec.level_to(value) end
    if wire==nil or not endpoint(device) then return false end
    -- tuya.skip.stateOnAndBrightnessPresent compares the last received state
    -- for BOTH on and off. The check only applies to a paired request.
    if state~=nil and device:get_field(prefix.."state")~=state then
      if not tuya.send_datapoint(device,1,0x01,state=="on",0x00,false,0x0100) then return false end
    end
    return tuya.send_datapoint(device,2,0x02,wire,0x00,false,0x0100)~=nil
  end
end
local writers = {
  brightness=brightness_writer(nil),
  swdz_on_brightness=brightness_writer("on"),
  swdz_off_brightness=brightness_writer("off"),
}
local function route(id, name, argument, mapping)
  return {capability_id=id,command_name=name,argument_name=argument,mapping_name=mapping}
end
local commands = {
  route("concertmirror08464.swdzBrightness","setBrightness","brightness","swdz_brightness"),
  route("concertmirror08464.swdzBrightness","setOnBrightness","brightness","swdz_on_brightness"),
  route("concertmirror08464.swdzBrightness","setOffBrightness","brightness","swdz_off_brightness"),
  route("concertmirror08464.swdzBrightnessMin","setBrightnessMin","brightnessMin","swdz_brightness_min"),
  route("concertmirror08464.swdzLightType","setLightType","lightType","swdz_light_type"),
  route("concertmirror08464.swdzBrightnessMax","setBrightnessMax","brightnessMax","swdz_brightness_max"),
  route("concertmirror08464.swdzCountdown","setCountdown","countdown","swdz_countdown"),
  route("concertmirror08464.swdzPowerOn","setPowerOn","powerOn","swdz_power_on"),
}
local function publish(device, event)
  device:emit_component_event({id="main"},event)
end
local function receive_report(device, rx, ep, tsn)
  local frame=tuya.parse_datapoint_report(rx)
  if not frame or #frame.datapoints==0 then return end
  local key=prefix.."tsn:"..ep
  local entries=device:get_field(key) or {}
  if codec.duplicate(entries,tsn,os.time()) then return end
  device:set_field(key,entries,{persist=false})
  -- ZHC named properties use the last record. Do not apply the TX skip on RX.
  local state={}
  for _,info in ipairs(frame.datapoints) do state[info.dp]=codec.decode(info) end
  if state[1] then
    device:set_field(prefix.."state",state[1],{persist=false})
    publish(device,capabilities.switch.switch(state[1]))
  end
  if state[2] then
    publish(device,capabilities.switchLevel.level({value=codec.percent_from(state[2]),unit="%"}))
    publish(device,capabilities["concertmirror08464.swdzBrightness"].brightness(state[2]))
  end
  if state[3] then publish(device,capabilities["concertmirror08464.swdzBrightnessMin"].brightnessMin({value=state[3],unit="%"})) end
  if state[4] then publish(device,capabilities["concertmirror08464.swdzLightType"].lightType(state[4])) end
  if state[5] then publish(device,capabilities["concertmirror08464.swdzBrightnessMax"].brightnessMax({value=state[5],unit="%"})) end
  if state[6] then publish(device,capabilities["concertmirror08464.swdzCountdown"].countdown({value=state[6],unit="s"})) end
  if state[14] then publish(device,capabilities["concertmirror08464.swdzPowerOn"].powerOn(state[14])) end
end

local function native_firmware(device)
  local value=device:get_field(prefix.."native") or (device.data and device.data.firmwareFullVersion)
  if type(value)=="string" and value~="" then return value end
end
local function update_firmware(device)
  local version=native_firmware(device)
  if not version then
    local app=codec.version(device:get_field(prefix.."app"))
    local mcu=codec.version(device:get_field(prefix.."mcu"))
    if not app or not mcu then return end
    version="Zigbee module: "..app..", MCU module: "..mcu
  end
  if version~=device:get_field(prefix.."firmware") then
    device:set_field(prefix.."firmware",version,{persist=true})
  end
end
local function on_basic(device, body)
  for _,record in ipairs(body.attr_records or {}) do
    if (not record.status or record.status.value==0) and record.attr_id and record.data_type and record.data then
      local id,kind,value=record.attr_id.value,record.data_type.value,record.data.value
      if id==1 and kind==0x20 and codec.version(value) then
        device:set_field(prefix.."app",value,{persist=false})
      elseif id==0x4000 and kind==0x42 and type(value)=="string" and #value>0 then
        device:set_field(prefix.."native",value,{persist=true})
      end
    end
  end
  update_firmware(device)
end
local function sync_clock(device)
  -- Match the local timezone of the host running the converter. No user
  -- preference or fixed geographic offset is used.
  local now=os.time()
  local utc=os.date("!*t",now)
  utc.isdst=os.date("*t",now).isdst
  local offset=os.difftime(now,os.time(utc))
  tuya.send_time(device,now,now+offset)
end
local function on_message(device, rx)
  local address,body=rx.address_header,rx.body
  local header=body and body.zcl_header
  if not address or not header or not body.zcl_body or address.profile.value~=0x0104 then return end
  local flags=header.frame_ctrl
  if not flags:is_direction_set() or flags:is_mfg_specific_set() then return end
  local cluster,ep,cmd=address.cluster.value,address.src_endpoint.value,header.cmd.value
  if cluster==0 and ep==device:get_endpoint(0) and flags:get_frame_type()==0 and (cmd==1 or cmd==0x0A) then
    on_basic(device,body.zcl_body)
    return
  end
  if cluster~=0xEF00 or ep~=endpoint(device) or flags:get_frame_type()~=1 then return end
  if reports[cmd] then
    receive_report(device,rx,ep,header.seqno and header.seqno.value)
    return
  end
  local bytes=body.zcl_body.body_bytes
  if type(bytes)~="string" then return end
  if cmd==0x11 and #bytes==3 and not native_firmware(device) and codec.version(bytes:byte(3)) then
    device:set_field(prefix.."mcu",bytes:byte(3),{persist=false})
    update_firmware(device)
  elseif cmd==0x24 and #bytes==2 then
    sync_clock(device)
  elseif cmd==0x25 and #bytes==2 then
    tuya.send_connection_status(device)
  end
end
local definition = {
  profile="switches-nova-swdz-1-b", package_group="switch-panel",
  datapoints=datapoints, named_datapoints=true, protocol_writers=writers, capability_commands=commands,
  auto_on_before_light_command=false, post_switch_state_query=false,
  initial_custom_state_query=false, refresh_state_query=false,
  magic_packet=false, mcu_version_request_on_configure=false, bind_basic_on_configure=false,
  query_on_configure=false, query_on_announce=false, respond_to_mcu_version_response=false,
  -- Only the guarded message handler responds to the MCU, once per request.
  auto_time=false, time_start="1970", force_time_updates=false, auto_connection_status=false,
  zigbee_message_handler=on_message,
  configure=function(_,device)
    tuya.send_magic_packet(device)
    if endpoint(device) and not native_firmware(device) then
      tuya.send_raw(device,0x10,"\x02\x00")
    end
  end,
}
register(definition,{{manufacturer="_TZE28C1000000_1co7rppm",model="TS0601"}})
return { id = "ef00.switches.nova_swdz_1_b", registrations = registrations, }
