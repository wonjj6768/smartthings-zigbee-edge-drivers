-- Aqara lighting runtime; shared protocol and SDK dependencies are not copied.
local codec = require "contracts.helpers.aqara_next_lights_codec"
local zcl = require "protocol.zcl"
local types = require "st.zigbee.data_types"
local base = require "st.zigbee.cluster_base"
local capabilities = require "st.capabilities"
local json = require "st.json"
local log = require "log"
local M = {}
local MFG = 0x115f
local STANDARD = {
  switch={switch=capabilities.switch.switch},switchLevel={level=capabilities.switchLevel.level},
  colorControl={hue=capabilities.colorControl.hue,saturation=capabilities.colorControl.saturation},
  colorTemperature={colorTemperature=capabilities.colorTemperature.colorTemperature,
    colorTemperatureRange=capabilities.colorTemperature.colorTemperatureRange},
}
local function scalar(v)
  if type(v) == "table" and v.value ~= nil then return v.value end
  return v
end

local function raw_command(device, cluster, command, payload, manufacturer)
  return zcl.send_raw_cluster_command(device, cluster, command, payload, 1, nil, manufacturer, true)
end

local function write(device, cluster, attribute, kind, value, manufacturer)
  local tx
  if manufacturer then
    tx = base.write_manufacturer_specific_attribute(device, cluster, attribute, manufacturer, kind, value)
  else tx = base.write_attribute(device, types.ClusterId(cluster), types.AttributeId(attribute), kind(value)) end
  device:send(tx:to_endpoint(1))
  zcl.read_attribute(device, cluster, attribute, 1, manufacturer)
  return true -- queue acceptance only; no state emit
end

function M.build(options)
  local mappings, commands, reads = {}, assert(options.commands), {}
  local field = options.family .. "_runtime"
  local function state(device)
    local s = device:get_field(field)
    if not s then s = {}; device:set_field(field, s, {persist=false}) end
    return s
  end
  local function clear_pending(d, key)
    local s = state(d)
    local pending = s[key]
    if pending and pending.timer then d.thread:cancel_timer(pending.timer) end
    s[key] = nil
    return pending
  end
  local function cancel_restore(device)
    local s = state(device)
    if s.restore_pending then
      device.thread:cancel_timer(s.restore_pending.timer)
      s.restore_pending = nil
    end
  end
  local function publish(device, id, attribute, value, unit)
    if value ~= nil then
      device:emit_component_event({id="main"}, STANDARD[id][attribute](unit and {value=value,unit=unit} or value))
    end
  end
  local function custom(device, suffix, attribute, value, unit)
    if value ~= nil then options.emitters[suffix](device,value,unit) end
  end
  local function add(cluster, attribute, name, kind, settings)
    settings = settings or {}
    settings.name, settings.endpoint, settings.data_type = name, 1, kind
    settings.read_on_configure, settings.read_on_refresh, settings.configure_reporting = false, false, false
    mappings[#mappings + 1] = zcl.cluster_attribute(cluster, attribute, settings)
    return mappings[#mappings]
  end
  local function observe(cluster, attribute, kind, handler, manufacturer, configure_read)
    add(cluster, attribute, "observed_" .. cluster .. "_" .. attribute, kind, {
      read_only=true, mfg_code=manufacturer,
      handler=function(device, raw, context)
        local rx = context and context.zb_rx
        if not rx then return end -- no synthetic state carrier
        local head = rx.body.zcl_header
        local mf = head.frame_ctrl:is_mfg_specific_set() and head.mfg_code.value or nil
        if head.frame_ctrl:get_frame_type() ~= 0 or not head.frame_ctrl:is_direction_set()
          or (head.cmd.value ~= 1 and head.cmd.value ~= 0x0a)
          or rx.address_header.profile.value ~= 0x0104
          or rx.address_header.src_endpoint.value ~= 1 or rx.address_header.cluster.value ~= cluster
          or mf ~= manufacturer then return end
        for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
          if record.attr_id.value == attribute and (not record.status or record.status.value == 0)
            and record.data_type and record.data_type.value == kind.ID then
            return handler(device, scalar(raw), context)
          end
        end
      end,
    })
    reads[#reads + 1] = {cluster, attribute, manufacturer, configure_read}
  end
  local function writer(name, cluster, action)
    add(cluster, nil, name, nil, {write_only=true, suppress_optimistic_state=true,
      sender=function(device, _, value, context)
        local ok, result = pcall(action, device, value, context)
        if not ok then log.warn(options.family .. " " .. name .. ": " .. tostring(result)); return false end
        if result == false then log.warn(options.family .. " " .. name .. " rejected") end
        return result ~= false
      end})
  end
  local function command(suffix, attribute, name, verb, value)
    local wanted = verb or "set" .. attribute:sub(1,1):upper() .. attribute:sub(2)
    for _, row in ipairs(commands) do
      if row.mapping_name == name and row.command_name == wanted
        and row.argument_name == attribute and row.value == value then return end
    end
    error("Missing literal command declaration: " .. suffix .. "/" .. wanted)
  end

  observe(6, 0, types.Boolean, function(d, v)
    if v == true or v == 1 then publish(d,"switch","switch","on")
    elseif v == false or v == 0 then publish(d,"switch","switch","off") end
  end)
  writer("switch", 6, function(d, v)
    if type(v) ~= "boolean" then return false end
    clear_pending(d,"level_read_pending")
    cancel_restore(d)
    raw_command(d, 6, v and 1 or 0, "")
    zcl.read_attribute(d, 6, 0, 1)
    return true
  end)
  observe(8, 0, types.Uint8, function(d, v)
    local level = codec.level_from_wire(v)
    if level then
      local pending = state(d).restore_pending
      if pending and v ~= 254 and v ~= pending.level then cancel_restore(d) end
      state(d).level = v; publish(d,"switchLevel","level",level,"%")
    end
  end)
  writer("brightness", 8, function(d, v, context)
    local level = codec.level_to_wire(v)
    if level == nil then return false end
    local rate = context and context.transition_time or 0
    if not codec.number(rate,0,6553,1) then return false end
    clear_pending(d,"level_read_pending")
    cancel_restore(d)
    raw_command(d, 8, 4, string.pack("<BI2BB", level, rate * 10, 0, 0))
    zcl.read_attribute(d,8,0,1); zcl.read_attribute(d,6,0,1)
    if rate > 0 then
      local p = {}
      state(d).level_read_pending = p
      p.timer = d.thread:call_with_delay(rate + 0.1,function()
        if state(d).level_read_pending == p then
          state(d).level_read_pending = nil
          zcl.read_attribute(d,8,0,1); zcl.read_attribute(d,6,0,1)
        end
      end)
    end
    return true
  end)
  observe(0x0300, 7, types.Uint16, function(d, v)
    publish(d,"colorTemperature","colorTemperature",codec.mired_to_kelvin(v),"K")
  end)
  observe(0x0300,8,types.Enum8,function(d,v)
    if v ~= 0 and v ~= 1 and v ~= 2 then return end
    local s = state(d)
    s.color_mode = v
    if v == 1 and s.x and s.y then
      local hue,saturation = codec.xy_to_hsv(s.x,s.y)
      publish(d,"colorControl","hue",hue); publish(d,"colorControl","saturation",saturation)
    elseif v == 0 and options.hs then
      publish(d,"colorControl","hue",s.hue); publish(d,"colorControl","saturation",s.saturation)
    end
  end)
  writer("color_temperature", 0x0300, function(d,v)
    local mired = codec.kelvin_to_mired(v)
    if not mired then return false end
    clear_pending(d,"color_pending")
    cancel_restore(d)
    raw_command(d,0x0300,0x0a,string.pack("<I2I2BB",mired,0,0,0))
    zcl.read_attribute(d,0x0300,7,1); zcl.read_attribute(d,0x0300,8,1)
    return true
  end)

  local function xy_command(d, value)
    local x, y = codec.color_xy(value,true)
    if not x or x > 0xfeff or y > 0xfeff then return false end
    clear_pending(d,"color_pending")
    cancel_restore(d)
    raw_command(d,0x0300,7,string.pack("<I2I2I2BB",x,y,0,0,0))
    zcl.read_attribute(d,0x0300,3,1); zcl.read_attribute(d,0x0300,4,1)
    zcl.read_attribute(d,0x0300,8,1)
    return true
  end
  local function pending(d,key,value)
    clear_pending(d,key)
    local p = {value=value}
    state(d)[key] = p
    p.timer = d.thread:call_with_delay(10,function()
      if state(d)[key] == p then
        state(d)[key] = nil
        log.warn(options.family .. " " .. key .. " timed out; no write")
      end
    end)
    return p
  end
  local function read_sequence(d, cluster, attribute)
    local tx = base.read_attribute(d,types.ClusterId(cluster),types.AttributeId(attribute)):to_endpoint(1)
    -- Reserve a transaction sequence locally. An SDK run must still verify serialized/readback correlation.
    local sequence_key = options.family .. "_txsequence"
    local sequence = ((d:get_field(sequence_key) or 0) + 1) % 256
    d:set_field(sequence_key,sequence,{persist=true}) -- protocol context only, never a capability state
    tx.body.zcl_header.seqno = types.Uint8(sequence)
    d:send(tx)
    return sequence
  end
  local function partial_color(d, attribute, value)
    if not codec.number(value,0,100) then return false end
    cancel_restore(d)
    if options.hs then
      local command_id = attribute == "hue" and 0 or 3
      local payload = attribute == "hue" and string.pack("<BBI2BB",math.floor(value*254/100+0.5),0,0,0,0)
        or string.pack("<BI2BB",math.floor(value*254/100+0.5),0,0,0)
      raw_command(d,0x0300,command_id,payload)
      zcl.read_attribute(d,0x0300,attribute == "hue" and 0 or 1,1)
      zcl.read_attribute(d,0x0300,8,1)
    else
      local p = pending(d,"color_pending",{attribute=attribute,value=value})
      p.xseq, p.yseq = read_sequence(d,0x0300,3), read_sequence(d,0x0300,4)
    end
    return true
  end
  for _, pair in ipairs({{3,"x"},{4,"y"}}) do
    local id, key = pair[1], pair[2]
    observe(0x0300,id,types.Uint16,function(d,v,context)
      if not codec.number(v,0,65279,1) then return end
      local s, rx = state(d), context.zb_rx
      s[key] = v
      if s.color_mode == 1 and s.x and s.y then
        local hue, saturation = codec.xy_to_hsv(s.x,s.y)
        publish(d,"colorControl","hue",hue)
        publish(d,"colorControl","saturation",saturation)
      end
      local p = s.color_pending
      if p and rx.body.zcl_header.cmd.value == 1
        and scalar(p[key .. "seq"]) == rx.body.zcl_header.seqno.value then
        p[key] = v
        if p.x and p.y then
          clear_pending(d,"color_pending")
          local hue, saturation = codec.xy_to_hsv(p.x,p.y)
          if hue then
            local c = {hue=hue,saturation=saturation}
            c[p.value.attribute] = p.value.value
            xy_command(d,c)
          end
        end
      end
    end)
  end
  if options.hs then
    for _, pair in ipairs({{0,"hue"},{1,"saturation"}}) do
      local id, attr = pair[1], pair[2]
      observe(0x0300,id,types.Uint8,function(d,v)
        if codec.number(v,0,254,1) then
          local s = state(d)
          s[attr] = v*100/254
          if s.color_mode == 0 then publish(d,"colorControl",attr,s[attr]) end
        end
      end)
    end
  end
  writer("color_hue",0x0300,function(d,v) return partial_color(d,"hue",v) end)
  writer("color_saturation",0x0300,function(d,v) return partial_color(d,"saturation",v) end)
  writer("color",0x0300,function(d,v)
    if type(v) ~= "table" then return false end
    if v.hex then return xy_command(d,v.hex) end
    if not codec.number(v.hue,0,100) or not codec.number(v.saturation,0,100) then return false end
    if not options.hs then return xy_command(d,v) end
    cancel_restore(d)
    raw_command(d,0x0300,6,string.pack("<BBI2BB",math.floor(v.hue*254/100+0.5),
      math.floor(v.saturation*254/100+0.5),0,0,0))
    zcl.read_attribute(d,0x0300,0,1); zcl.read_attribute(d,0x0300,1,1)
    zcl.read_attribute(d,0x0300,8,1)
    return true
  end)

  local behavior = {[0]="off",[1]="on",[2]="toggle",[255]="previous"}
  observe(6,0x4003,types.Enum8,function(d,v) custom(d,"PowerBehavior","powerBehavior",behavior[v]) end)
  writer("power_behavior",6,function(d,v)
    local raw = ({off=0,on=1,toggle=2,previous=255})[v]
    if raw == nil then return false end
    return write(d,6,0x4003,types.Enum8,raw)
  end)
  command("PowerBehavior","powerBehavior","power_behavior")
  observe(0x0300,0x4010,types.Uint16,function(d,v) custom(d,"StartupMired","startupMired",codec.startup(v)) end)
  writer("startup_mired",0x0300,function(d,v)
    if not codec.startup(v) then return false end
    return write(d,0x0300,0x4010,types.Uint16,v)
  end)
  command("StartupMired","startupMired","startup_mired")
  command("StartupMired",nil,"startup_mired","usePrevious",65535)
  observe(8,15,types.Bitmap8,function(d,v,context)
    if not codec.number(v,0,255,1) then return end
    custom(d,"DimToWarm","dimToWarm",v & 2 ~= 0 and "on" or "off")
    local p = state(d).dim_pending
    local h = context.zb_rx.body.zcl_header
    if p and h.cmd.value == 1 and scalar(p.sequence) == h.seqno.value then
      clear_pending(d,"dim_pending")
      write(d,8,15,types.Bitmap8,codec.option(v,2,p.value))
    end
  end)
  writer("dim_to_warm",8,function(d,v)
    if v ~= "on" and v ~= "off" then return false end
    local p = pending(d,"dim_pending",v)
    p.sequence = read_sequence(d,8,15)
    return true
  end)
  command("DimToWarm","dimToWarm","dim_to_warm")
  local motions = {{"LevelMove","level_move",8,0},{"LevelStep","level_step",8,0},
    {"TempMove","temp_move",0x300,7},{"TempStep","temp_step",0x300,7}}
  if options.hs then
    for _, item in ipairs({{"HueMove","hue_move",0x300,0},{"HueStep","hue_step",0x300,0},
      {"SatMove","sat_move",0x300,1},{"SatStep","sat_step",0x300,1}}) do motions[#motions + 1] = item end
  end
  for _, item in ipairs(motions) do
    local suffix,name,cluster,attribute = table.unpack(item)
    writer(name,cluster,function(d,v)
      local c,cmd,payload = codec.motion(name,v)
      if not c then return false end
      if cluster == 0x300 then clear_pending(d,"color_pending") end
      if cluster == 8 then clear_pending(d,"level_read_pending") end
      cancel_restore(d)
      raw_command(d,c,cmd,payload)
      if name:match("_step$") or v == 0 then
        d.thread:call_with_delay(cluster == 8 and 0.5 or 0.1,function()
          zcl.read_attribute(d,cluster,attribute,1)
          zcl.read_attribute(d,cluster == 8 and 6 or 0x300,cluster == 8 and 0 or 8,1)
        end)
      end
      return true
    end)
    command(suffix,"amount",name,"send")
  end
  writer("identify",3,function(d) return raw_command(d,3,0,string.pack("<I2",3)) end)
  if options.hs then
    writer("generic_effect",3,function(d,v)
      local cluster, command_id, payload = codec.generic_effect(v)
      if not cluster then return false end
      local accepted = raw_command(d,cluster,command_id,payload)
      if accepted == false then return false end
      if v == "stop_colorloop" then
        d.thread:call_with_delay(0.1,function()
          zcl.read_attribute(d,0x0300,0,1); zcl.read_attribute(d,0x0300,8,1)
        end)
      end
      return true -- queue acceptance, not a reported state
    end)
    command("Effect","effect","generic_effect","runEffect")
  end

  if options.floor then
    for _, item in ipairs({{0x0012,"FadeOn","fadeOn"},{0x0013,"FadeOff","fadeOff"}}) do
      local id, suffix, attribute = item[1],item[2],item[3]
      observe(8,id,types.Uint16,function(d,v)
        if codec.number(v,0,100,1) then custom(d,suffix,attribute,v/10,"s") end
      end,nil,true)
      writer(attribute,8,function(d,v)
        local raw = codec.fade(v)
        if raw == nil then return false end
        return write(d,8,id,types.Uint16,raw)
      end)
      command(suffix,attribute,attribute)
    end
    for _, item in ipairs({{0x13,"MusicSync","musicSync",types.Boolean},
      {0x15,"MusicEffect","musicEffect",types.Enum8},{0x16,"Sensitivity","sensitivity",types.Uint8}}) do
      local id,suffix,attribute,kind = table.unpack(item)
      observe(0xfc0f,id,kind,function(d,v)
        local value = v
        if id == 0x13 then
          value = (v == 1 or v == true) and "on" or (v == 0 or v == false) and "off" or nil
          if value then state(d).music = value end
        elseif id == 0x15 then value = ({"stretch","pulse","dash","flash"})[v]
        elseif not codec.number(v,0,100,1) then value = nil end
        custom(d,suffix,attribute,value,id == 0x16 and "%" or nil)
      end,MFG,true)
      writer(attribute,0xfc0f,function(d,v)
        local raw
        if id == 0x13 then raw = ({on=true,off=false})[v]
        elseif id == 0x15 then raw = ({stretch=1,pulse=2,dash=3,flash=4})[v]
        elseif codec.number(v,0,100,1) then raw = v end
        if raw == nil then return false end
        return write(d,0xfc0f,id,kind,raw,MFG)
      end)
      command(suffix,attribute,attribute)
    end
    local function scene_send(d,cmd,payload,restore)
      clear_pending(d,"color_pending")
      local s = state(d)
      if s.music == "on" then write(d,0xfc0f,0x13,types.Boolean,false,MFG) end
      local old_level = s.level -- only an actual received raw brightness
      clear_pending(d,"restore_pending")
      raw_command(d,0xfc0f,cmd,payload,MFG)
      if restore and old_level and old_level >= 1 then
        local p = {level=old_level}
        s.restore_pending = p
        p.timer = d.thread:call_with_delay(0.3,function()
          if state(d).restore_pending == p then
            state(d).restore_pending = nil
            raw_command(d,8,0,string.pack("<BI2BB",p.level,0,0,0))
            zcl.read_attribute(d,8,0,1)
          end
        end)
      end
      zcl.read_attribute(d,6,0,1); zcl.read_attribute(d,0xfc0f,0x13,1,MFG)
      return true
    end
    writer("scene",0xfc0f,function(d,v)
      if not codec.number(v,0,255,1) then return false end
      return scene_send(d,0,string.char(v),false)
    end)
    command("Scene","scene","scene","recallScene")
    for _, item in ipairs({{"CustomScene","custom_scene"},{"CustomEffect","custom_effect"},{"Segments","segments"}}) do
      local suffix,name = item[1],item[2]
      writer(name,0xfc0f,function(d,v)
        if type(v) ~= "string" then return false end
        local args = json.decode(v)
        local data
        if name == "segments" then data = codec.segments(args)
        elseif name == "custom_scene" then
          if args[1] then args = {colors=args} end
          data = codec.static_scene(args.mode or "stretch",args.colors)
        else data = codec.effect_scene(args.effect,args.speed,args.colors) end
        -- Segments uses its own upstream sender; no music write or brightness restoration.
        if name == "segments" then
          clear_pending(d,"color_pending")
          cancel_restore(d) -- retire an older scene's delayed restore; no new segment side effect
          return raw_command(d,0xfc0f,0x0a,string.pack("<I2",#data)..data,MFG)
        end
        return scene_send(d,0x0a,string.pack("<I2",#data)..data,true)
      end)
      command(suffix,"payload",name,"send")
    end
  end

  local function refresh(device)
    for _, item in ipairs(reads) do zcl.read_attribute(device,item[1],item[2],1,item[3]) end
  end
  local function reset(device)
    local s = device:get_field(field)
    if s then
      for _, key in ipairs({"dim_pending","color_pending","restore_pending","level_read_pending"}) do clear_pending(device,key) end
    end
    device:set_field(field,{}, {persist=false})
  end
  local family = {
    profile=options.profile,magic_packet=false,initial_custom_state_query=false,
    query_on_announce=false,auto_on_before_light_command=false,
    component_to_endpoint_map={main=1},zcl_clusters=mappings,capability_commands=commands,
    color_temperature_range={minimum=2000,maximum=9009},
    runtime_start=function(device)
      reset(device)
      publish(device,"colorTemperature","colorTemperatureRange",{minimum=2000,maximum=9009},"K")
      -- This is static supported-range metadata, never a measured state.
    end,
    parent_refresh=refresh,
    configure=function(_,device)
      for _, attr in ipairs({0x400a,0x400b,0x400c}) do zcl.read_attribute(device,0x0300,attr,1) end
      for _, item in ipairs(reads) do
        if item[4] then zcl.read_attribute(device,item[1],item[2],1,item[3]) end
      end
      -- m.light configureReporting=false; numeric helpers only read. No Bind/ConfigureReporting.
    end,
    announce_handler=function(device) reset(device); return true end,
  }
  return family
end

return M
