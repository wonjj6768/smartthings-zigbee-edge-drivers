-- Sygonix SY-6872860 only. Pinned src/devices/sygonix.ts:13-141.
local helpers = require "contracts.helpers.family"
local codec = require "contracts.helpers.sygonix_sy6872860"
local tuya = require "protocol.tuya"
local capabilities = require "st.capabilities"
local registrations, register = helpers.definition_registry()
local prefix="sy6872860:"
local policy=prefix.."invert"
local favorite=prefix.."confirmed_native_favorite"
local reports={[0x01]=true,[0x02]=true,[0x05]=true,[0x06]=true,[0x0a]=true}
local function publish(device,event)
  device:emit_component_event({id="main"},event)
end
local function clear_favorite(device)
  device:set_field(favorite,nil,{persist=false})
end
local function inverted(device) return device:get_field(policy)=="on" end
local function policy_event(device)
  publish(device,capabilities["concertmirror08464.sy6872860InvertCover"].invertCover(device:get_field(policy)))
end
local function endpoint(device) return device:get_endpoint(0xEF00) end
local function query(device)
  if not endpoint(device) then return false end
  return tuya.send_state_request(device,0x03)
end
local function invalidate_and_query(device)
  clear_favorite(device)
  return query(device)
end
local function start(device)
  -- A driver-local option, never a report of physical motor rotation.
  if device:get_field(policy)==nil then device:set_field(policy,"off",{persist=true}) end
  policy_event(device)
  invalidate_and_query(device)
end
local function allowed(command)
  return not command or not command.component or command.component=="main"
end
local function send(device,id,kind,raw)
  if raw==nil or not endpoint(device) then return false end
  -- The shared serializer emits its transaction as BE. 0x0100 gives 01 00
  -- for ZHC dataRequest seq=1 (UINT16 LE). Payload length and value are BE.
  return tuya.send_datapoint(device,id,kind,raw,0x00,false,0x0100)~=nil
end
local writers={}
function writers.cover_state(device,value,command)
  if not allowed(command) then return false end
  return send(device,1,4,codec.action(value,inverted(device)))
end
function writers.cover_position(device,value,command)
  if not allowed(command) then return false end
  return send(device,2,2,codec.position(value,inverted(device)))
end
function writers.sy_motor_direction(device,value,command)
  if not allowed(command) then return false end
  clear_favorite(device)
  return send(device,5,4,codec.direction_to(value))
end
function writers.sy_cover_limit(device,value,command)
  if not allowed(command) then return false end
  clear_favorite(device)
  return send(device,16,4,codec.limit_to(value))
end
function writers.sy_favorite_position(device,value,command)
  if not allowed(command) then return false end
  clear_favorite(device)
  return send(device,19,2,codec.percent(value))
end
function writers.sy_goto_favorite(device,value,command)
  if value~="recall" or not allowed(command) then return false end
  -- The retained SmartThings attribute and a prior TX are never recall inputs.
  return send(device,2,2,codec.recall(device:get_field(favorite)))
end
function writers.sy_invert_cover(device,value,command)
  if not allowed(command) or (value~="on" and value~="off") then return false end
  device:set_field(policy,value,{persist=true})
  policy_event(device)
  return true
end
local commands={
  {capability_id="concertmirror08464.sy6872860Direction",command_name="setMotorDirection",argument_name="motorDirection",mapping_name="sy_motor_direction"},
  {capability_id="concertmirror08464.sy6872860CoverLimit",command_name="saveUpperLimit",value="up",mapping_name="sy_cover_limit"},
  {capability_id="concertmirror08464.sy6872860CoverLimit",command_name="saveLowerLimit",value="down",mapping_name="sy_cover_limit"},
  {capability_id="concertmirror08464.sy6872860Favorite",command_name="setFavoritePosition",argument_name="favoritePosition",mapping_name="sy_favorite_position"},
  {capability_id="concertmirror08464.sy6872860GoToFavorite",command_name="recall",value="recall",mapping_name="sy_goto_favorite"},
  {capability_id="concertmirror08464.sy6872860InvertCover",command_name="setInvertCover",argument_name="invertCover",mapping_name="sy_invert_cover"},
}
local function receive_report(device,rx,ep,sequence)
  local frame=tuya.parse_datapoint_report(rx)
  if not frame or #frame.datapoints==0 then return end
  local key=prefix.."tsn:"..ep
  local queue=device:get_field(key) or {}
  if codec.duplicate(queue,sequence,os.time()) then return end
  device:set_field(key,queue,{persist=false})
  local values,seen_position={},false
  local reverse=inverted(device)
  for _,info in ipairs(frame.datapoints) do
    local id=info.dp
    local value=codec.decode(info,reverse)
    if id==19 then
      -- A fresh 0 or invalid favorite revokes any previous permission to move.
      device:set_field(favorite,codec.recall(value),{persist=false})
    end
    -- The unnamed DP3 row keeps the first report (ZHC Object.assign). Named
    -- rows including DP19 keep the last value of the packet.
    if id~=3 or not seen_position then values[id]=value end
    if id==3 then seen_position=true end
  end
  if values[1] then publish(device,capabilities["concertmirror08464.sy6872860MotorState"].motorState(values[1])) end
  if values[3] then
    publish(device,capabilities.windowShadeLevel.shadeLevel({value=values[3],unit="%"}))
    publish(device,capabilities.windowShade.windowShade(values[3]==0 and "closed" or "open"))
  end
  if values[5] then publish(device,capabilities["concertmirror08464.sy6872860Direction"].motorDirection(values[5])) end
  if values[10] then publish(device,capabilities["concertmirror08464.sy6872860TravelTime"].travelTime({value=values[10],unit="ms"})) end
  if values[13] then publish(device,capabilities.battery.battery({value=values[13],unit="%"})) end
  if values[19] then publish(device,capabilities["concertmirror08464.sy6872860Favorite"].favoritePosition({value=values[19],unit="%"})) end
end
local function native(device)
  local version=device:get_field(prefix.."native") or (device.data and device.data.firmwareFullVersion)
  if type(version)=="string" and version~="" then return version end
end
local function firmware(device)
  local version=native(device)
  if not version then
    local app,mcu=codec.version(device:get_field(prefix.."app")),codec.version(device:get_field(prefix.."mcu"))
    if not app or not mcu then return end
    version="Zigbee module: "..app..", MCU module: "..mcu
  end
  if version~=device:get_field(prefix.."firmware") then device:set_field(prefix.."firmware",version,{persist=true}) end
end
local function basic(device,body)
  for _,rec in ipairs(body.attr_records or {}) do
    if (not rec.status or rec.status.value==0) and rec.attr_id and rec.data_type and rec.data then
      local id,kind,v=rec.attr_id.value,rec.data_type.value,rec.data.value
      if id==1 and kind==0x20 and codec.version(v) then device:set_field(prefix.."app",v,{persist=false})
      elseif id==0x4000 and kind==0x42 and type(v)=="string" and #v>0 then device:set_field(prefix.."native",v,{persist=true}) end
    end
  end
  firmware(device)
end
local function receive(device,rx)
  local address,body=rx.address_header,rx.body
  local h=body and body.zcl_header
  if not address or not h or not body.zcl_body or address.profile.value~=0x0104 then return end
  local flags=h.frame_ctrl
  if not flags:is_direction_set() or flags:is_mfg_specific_set() then return end
  local ep,cluster,command=address.src_endpoint.value,address.cluster.value,h.cmd.value
  if cluster==0 and ep==device:get_endpoint(0) and flags:get_frame_type()==0 and (command==1 or command==10) then
    basic(device,body.zcl_body)
    return
  end
  if cluster~=0xEF00 or ep~=endpoint(device) or flags:get_frame_type()~=1 then return end
  if reports[command] then
    receive_report(device,rx,ep,h.seqno and h.seqno.value)
    return
  end
  local bytes=body.zcl_body.body_bytes
  if type(bytes)~="string" then return end
  if command==0x25 and #bytes==2 then
    tuya.send_connection_status(device)
  elseif command==0x11 and #bytes==3 and not native(device) and codec.version(bytes:byte(3)) then
    device:set_field(prefix.."mcu",bytes:byte(3),{persist=false})
    firmware(device)
  end
end
local definition={
  profile="covers-sygonix-sy6872860", package_group="covers",
  datapoints={},protocol_writers=writers,capability_commands=commands,zigbee_message_handler=receive,
  runtime_start=start,runtime_stop=clear_favorite,parent_refresh=invalidate_and_query,
  announce_handler=clear_favorite,query_on_announce=true,announce_delay=0,
  -- The explicit configure callback preserves magic -> query -> MCU order.
  magic_packet=false,query_on_configure=false,mcu_version_request_on_configure=false,
  bind_basic_on_configure=false,auto_time=false,time_start="off",auto_connection_status=false,
  force_time_updates=false,respond_to_mcu_version_response=false,refresh_state_query=false,
  initial_custom_state_query=false,post_switch_state_query=false,
  configure=function(_,device)
    tuya.send_magic_packet(device)
    if endpoint(device)==1 then query(device) end
    if endpoint(device) and not native(device) then tuya.send_raw(device,0x10,"\x02\x00") end
  end,
}
register(definition,{{manufacturer="_TZE284_hva0ao7p",model="TS0601"}})
return { id = "ef00.covers.sygonix_sy6872860", registrations = registrations, }
