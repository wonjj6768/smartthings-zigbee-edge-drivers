-- Aqara W600 / WT-A03E. ZHC 3602110c7ac87dcf74a3b5091403547c3434f935.
local zcl = require "protocol.zcl"
local helpers = require "contracts.helpers.family"
local runtime = require "contracts.helpers.aqara_w600"
local codec = require "contracts.helpers.aqara_w600_codec"
local capabilities = require "st.capabilities"
local types = require "st.zigbee.data_types"
local base = require "st.zigbee.cluster_base"
local definitions, register = helpers.definition_registry()
local mappings, commands = {}, {}
local MFG, FCC0, THERMOSTAT = 0x115f, 0xfcc0, 0x0201
local NAMESPACE = "concertmirror08464."

local function add(cluster, attribute, name, kind, options)
    options = options or {}
    options.name, options.data_type, options.endpoint = name, kind, options.endpoint or 1
    options.read_on_configure, options.read_on_refresh = false, false
    if cluster == FCC0 then options.mfg_code = MFG end
    local handler = options.handler
    if handler and kind then
        options.handler = function(device, raw, context, mapping)
            local rx = context and context.zb_rx
            if rx then
                local header, found = rx.body.zcl_header, false
                local manufacturer = header.frame_ctrl:is_mfg_specific_set() and header.mfg_code.value or nil
                if rx.address_header.src_endpoint.value ~= options.endpoint
                    or rx.address_header.cluster.value ~= cluster or manufacturer ~= options.mfg_code then return end
                -- SDK attribute augmentation may replace the scalar's metatable.
                -- The raw record datatype remains the actual wire discriminator.
                for _, record in ipairs(rx.body.zcl_body.attr_records or {}) do
                    if record.attr_id.value == attribute then
                        found = true
                        if not record.data_type or record.data_type.value ~= kind.ID then return end
                    end
                end
                if not found then return end
            elseif context and context.typed_value and context.typed_value.ID ~= kind.ID then return end
            return handler(device, raw, context, mapping)
        end
    end
    local mapping = zcl.cluster_attribute(cluster, attribute, options)
    mappings[#mappings + 1] = mapping
    return mapping
end

local function observe(cluster, attribute)
    return function(device, value, context) runtime.observe(device, cluster, attribute, value, context) end
end

local function writer(cluster, attribute, name, kind, action)
    return add(cluster, attribute, name, kind, {
        write_only=true, suppress_optimistic_state=true,
        sender=function(device, _, value)
            return runtime.run(device, name, function() return action(device, value) end)
        end,
    })
end

local function custom(suffix, attribute, mapping, command)
    commands[#commands + 1] = {capability_id=NAMESPACE .. "aqaraW600" .. suffix,
        command_name=command or ("set" .. attribute:sub(1,1):upper() .. attribute:sub(2)),
        mapping_name=mapping, argument_name=attribute, value=attribute == nil and true or nil}
end

local function temperature(device, value, component)
    value = runtime.scalar(value)
    if type(value) ~= "number" or value == -32768 or value < -27315 or value > 32767 then return end
    local event = capabilities.temperatureMeasurement.temperature({value=value / 100, unit="C"})
    if component == "internal" then device:emit_component_event({id="internal"}, event) else device:emit_event(event) end
end

add(THERMOSTAT, 0, "local_temperature", types.Int16, {read_only=true,
    reporting_defaults={minimum_interval=0,maximum_interval=3600,reportable_change=10},
    handler=function(device, value) temperature(device, value) end})
add(THERMOSTAT, 0, "internal_temperature", types.Int16, {read_only=true, endpoint=2, component="internal",
    handler=function(device, value) temperature(device, value, "internal") end})
add(THERMOSTAT, 0x0012, "observed_heating_setpoint", types.Int16, {read_only=true,
    reporting_defaults={minimum_interval=0,maximum_interval=3600,reportable_change=10},
    handler=function(device, raw, context)
        local value = runtime.scalar(raw)
        if codec.number(value, 500, 3000) then
            device:emit_event(capabilities.thermostatHeatingSetpoint.heatingSetpoint({value=value / 100, unit="C"}))
            runtime.observe(device, THERMOSTAT, 0x0012, raw, context)
        end
    end})
writer(THERMOSTAT, nil, "current_heating_setpoint", types.Int16, runtime.set_setpoint)
writer(FCC0, nil, "system_mode", types.Uint8, runtime.set_mode)
for _, mode in ipairs({"off", "heat", "auto"}) do
    commands[#commands + 1] = {capability_id="thermostatMode", command_name=mode, mapping_name="system_mode", value=mode}
end
commands[#commands + 1] = {capability_id="thermostatMode", command_name="setThermostatMode",
    mapping_name="system_mode", argument_name="mode"}
commands[#commands + 1] = {capability_id="thermostatHeatingSetpoint", command_name="setHeatingSetpoint",
    mapping_name="current_heating_setpoint", argument_name="setpoint"}

for _, item in ipairs({
    {0x0271,"observed_heating_enable",types.Uint8}, {0x027d,"observed_schedule",types.Uint8},
    {0x0311,"observed_preset",types.Uint8}, {0x0317,"observed_preset_table",types.OctetString},
    {0x0280,"observed_sensor_source",types.Uint8}, {0x027e,"aqara_w600_external_temperature_problem",types.Uint8},
    {0xfff2,"observed_external_sensor_request",types.OctetString}, {0x0360,"aqara_w600_valve_position",types.SinglePrecisionFloat},
    {0x00f7,"observed_heartbeat",types.OctetString},
}) do
    add(FCC0, item[1], item[2], item[3], {read_only=true, handler=observe(FCC0,item[1])})
end
add(THERMOSTAT, 0x0023, "aqara_w600_override_active", types.Enum8,
    {read_only=true, handler=observe(THERMOSTAT,0x0023)})
add(THERMOSTAT, 0x0029, "observed_running_state", types.Bitmap16, {read_only=true,
    handler=function(device, raw)
        local value=runtime.scalar(raw)
        if value==0 or value==1 then
            device:emit_event(capabilities.thermostatOperatingState.thermostatOperatingState(value==1 and "heating" or "idle"))
        end
    end})

local function control(suffix, attribute, name, cluster, id, kind, convert, reverse, limits)
    local mapping_name = "aqara_w600_" .. name
    add(cluster, id, "observed_" .. name, kind, {read_only=true, handler=function(device, raw)
        local value = runtime.scalar(raw)
        local converted = convert(value)
        if converted ~= nil then runtime.publish(device, suffix, converted) end
    end})
    writer(cluster, nil, mapping_name, kind, function(device, value)
        if limits and not codec.number(value, limits[1], limits[2], limits[3]) then return false end
        local encoded = reverse(value)
        if encoded == nil then return false end
        return runtime.write(device, cluster, id, kind, encoded, cluster == FCC0 and MFG or nil)
    end)
    custom(suffix, attribute, mapping_name)
end

control("TemperatureCalibration", "temperatureCalibration", "temperature_calibration", THERMOSTAT, 0x0010, types.Int8,
    function(v) if codec.number(v,-50,50) then return v/10 end end,
    function(v) return math.floor(v*10+0.5) end, {-5,5,0.1})
add(THERMOSTAT, 0x0024, "observed_hold_duration", types.Uint16, {read_only=true,
    handler=function(device, raw)
        local value=runtime.scalar(raw)
        if codec.number(value,0,65535,1) then runtime.publish(device,"HoldDuration",value) end
    end})
writer(THERMOSTAT, nil, "aqara_w600_hold_duration", types.Uint16, function(device,value)
    if not codec.number(value,0,65535,1) then return false end
    -- W600 requires Write Attributes Undivided for this attribute.
    local tx=base.write_attribute(device,types.ClusterId(THERMOSTAT),types.AttributeId(0x0024),types.Uint16(value))
    tx.body.zcl_header.cmd=types.ZCLCommandId(0x03)
    device:send(tx:to_endpoint(1))
    zcl.read_attribute(device,THERMOSTAT,0x0024,1)
    return true
end)
custom("HoldDuration","holdDuration","aqara_w600_hold_duration")

for _, item in ipairs({
    {"TemperatureControlAlert","temperatureControlAlert","temperature_control_alert",0x0274,"ON","OFF"},
    {"DisplayFlip","displayFlip","display_flip",0x0330,"ON","OFF"},
    {"WindowDetection","windowDetection","window_detection",0x0273,"ON","OFF"},
    {"ChildLock","childLock","child_lock",0x0277,"LOCK","UNLOCK"},
}) do
    control(item[1],item[2],item[3],FCC0,item[4],types.Uint8,
        function(v) if v==1 then return item[5] elseif v==0 then return item[6] end end,
        function(v) if v==item[5] then return 1 elseif v==item[6] then return 0 end end)
end
control("AntiFreezeTemperature","antiFreezeTemperature","anti_freeze_temperature",FCC0,0x0279,types.Uint32,
    function(v) if codec.number(v,500,1500) then return v/100 end end,
    function(v) return math.floor(v*100+0.5) end,{5,15,0.5})

local routes = {
    {"Preset","preset","preset",runtime.set_preset},
    {"Schedule","schedule","schedule",runtime.set_schedule},
    {"SensorSource","sensorSource","sensor_source",runtime.set_source},
    {"ExternalTemperature","externalTemperature","external_temperature",runtime.set_external,types.OctetString},
}
for _, item in ipairs(routes) do
    writer(FCC0,nil,"aqara_w600_"..item[3],item[5] or types.Uint8,item[4])
    custom(item[1],item[2],"aqara_w600_"..item[3])
end
local suffixes={home="Home",away="Away",sleep="Sleep",vacation="Vacation",wind_down="WindDown"}
for _, preset in ipairs(codec.presets) do
    local mapping="aqara_w600_preset_"..preset.."_temperature"
    writer(FCC0,nil,mapping,types.OctetString,function(device,value)
        return runtime.set_preset_temperature(device,preset,value)
    end)
    custom(suffixes[preset].."Temperature","preset"..suffixes[preset].."Temperature",mapping)
end
for _, day in ipairs(codec.days) do
    local suffix=day:sub(1,1):upper()..day:sub(2)
    local mapping="aqara_w600_weekly_schedule_"..day
    writer(0x0019,nil,mapping,types.CharString,function(device,value) return runtime.set_day(device,day,value) end)
    custom("WeeklySchedule"..suffix,"weeklySchedule"..suffix,mapping)
end

writer(FCC0,nil,"aqara_w600_calibrate",types.Uint8,function(device) return runtime.write(device,FCC0,0x0270,types.Uint8,1,MFG,false) end)
custom("Calibrate",nil,"aqara_w600_calibrate","calibrate")
writer(0x0019,nil,"aqara_w600_save_schedule",types.OctetString,function(device) return runtime.save(device,false) end)
writer(0x0019,nil,"aqara_w600_clear_schedule",types.OctetString,function(device) return runtime.save(device,true) end)
custom("SaveSchedule",nil,"aqara_w600_save_schedule","saveSchedule")
custom("ClearSchedule",nil,"aqara_w600_clear_schedule","clearSchedule")
writer(3,nil,"aqara_w600_identify",types.Uint16,function(device)
    return zcl.send_raw_cluster_command(device,3,0,string.pack("<I2",3),1)
end)
custom("Identify",nil,"aqara_w600_identify","identify")
add(FCC0,0x027b,"aqara_w600_calibration_status",types.Uint8,{read_only=true,
    handler=function(device,raw)
        local value=({[0]="not_ready","ready","error","in_progress"})[runtime.scalar(raw)]
        runtime.publish(device,"CalibrationStatus",value)
    end})
-- Derivative values have one real carrier, 0x00F7; only its observer decodes them.
for _, name in ipairs({"valve_alarm","window_open"}) do
    add(FCC0,0x00f7,"aqara_w600_"..name,types.OctetString,{read_only=true})
end
for _, command in ipairs({1,3,6}) do
    add(0x0019,nil,"w600_ota_receive_"..command,nil,{read_only=true,command_id=command,
        command_extractor=function(rx,device)
            runtime.run(device,"OTA receive",function() runtime.ota_rx(device,rx) end)
        end})
end

local reads={
    {THERMOSTAT,0,1},{THERMOSTAT,0,2},{THERMOSTAT,0x0012,1},{THERMOSTAT,0x0010,1},
    {THERMOSTAT,0x0023,1},{THERMOSTAT,0x0024,1},
}
for _, attribute in ipairs({0x00f7,0x0271,0x027d,0x0311,0x0317,0x0280,0x027e,0x0360,
    0x027b,0x0274,0x0330,0x0273,0x0277,0x0279}) do reads[#reads+1]={FCC0,attribute,1,MFG} end
local function refresh(device)
    for _, item in ipairs(reads) do
        if item[3] ~= 2 or device:supports_server_cluster(THERMOSTAT,2) then
            zcl.read_attribute(device,item[1],item[2],item[3],item[4])
        end
    end
end
local family={
    profile="thermostats-aqara-w600",magic_packet=false,initial_custom_state_query=false,
    query_on_announce=false,zcl_clusters=mappings,capability_commands=commands,
    thermostat_supported_modes={"off","heat","auto"},
    heating_setpoint_range={minimum=5,maximum=30,step=0.5,unit="C"},
    component_to_endpoint=function(_,component) return component=="internal" and 2 or 1 end,
    endpoint_to_component=function(_,endpoint) return endpoint==2 and "internal" or "main" end,
    zigbee_message_handler=function(device,rx)
        runtime.run(device,"Time response",function() runtime.message(device,rx) end)
    end,
    announce_handler=function(device) runtime.clear_external(device);return true end,
    runtime_start=function(device)
        runtime.start(device)
        device:emit_event(capabilities.thermostatMode.supportedThermostatModes({"off","heat","auto"}))
        device:emit_event(capabilities.thermostatOperatingState.supportedThermostatOperatingStates({"idle","heating"}))
        device:emit_event(capabilities.thermostatHeatingSetpoint.heatingSetpointRange({value={minimum=5,maximum=30,step=0.5},unit="C"}))
    end,
    parent_refresh=refresh,
    configure=function(driver,device)
        zcl.bind_cluster(device,THERMOSTAT,driver.environment_info.hub_zigbee_eui,1)
        -- configure_reporting resolves the same endpoint-specific persisted
        -- overrides exposed below; defaults never replace a confirmed user choice.
        for _, attribute in ipairs({0x0000,0x0012}) do
            zcl.configure_reporting(device,{cluster=THERMOSTAT,attribute=attribute,data_type=types.Int16,
                minimum_interval=0,maximum_interval=3600,reportable_change=10},1)
        end
        refresh(device)
    end,
}
register(family,{helpers.create_fingerprint("Aqara","lumi.airrtc.aeu005")})
-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-lawn"},
})
-- ZCL REPORTING CAPABILITIES END

return {id="zcl.thermostats.aqara_w600",registrations=definitions,}
