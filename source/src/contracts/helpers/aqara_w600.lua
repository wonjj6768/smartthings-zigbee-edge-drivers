-- W600 only. Wire source: ZHC 3602110c7ac87dcf74a3b5091403547c3434f935.
local codec = require "contracts.helpers.aqara_w600_codec"
local capabilities = require "st.capabilities"
local binding = require "runtime.capability_binding"
local types = require "st.zigbee.data_types"
local base = require "st.zigbee.cluster_base"
local zcl = require "protocol.zcl"
local log = require "log"
local M = {}
local PREFIX = "aqara_w600_"
local FCC0, THERMOSTAT, OTA = 0xfcc0, 0x0201, 0x0019
local MFG = 0x115f
local PERSIST = {persist=true}
local VOLATILE = {persist=false}

local function scalar(value)
    if type(value) == "table" and value.value ~= nil then return value.value end
    return value
end
M.scalar = scalar

local function state(device)
    local value = device:get_field(PREFIX .. "runtime")
    if not value then
        value = {actual={}, external={requests={}}, suppression=0}
        device:set_field(PREFIX .. "runtime", value, VOLATILE)
    end
    return value
end

local function publish(device, suffix, value)
    if value ~= nil then binding.emit_state(device, "main", "aqaraW600" .. suffix, value) end
end
M.publish = publish

local function send(device, tx)
    device:send(tx:to_endpoint(1))
    return true
end

local function write(device, cluster, attribute, kind, value, manufacturer, readback)
    local tx
    if manufacturer then
        tx = base.write_manufacturer_specific_attribute(device, cluster, attribute, manufacturer, kind, value)
    else
        tx = base.write_attribute(device, types.ClusterId(cluster), types.AttributeId(attribute), kind(value))
    end
    send(device, tx)
    if readback ~= false then zcl.read_attribute(device, cluster, attribute, 1, manufacturer) end
    return true
end
M.write = write

local function lumi(device, attribute, value, kind, readback)
    return write(device, FCC0, attribute, kind or types.Uint8, value, MFG, readback)
end

local function frame(device, cluster, command, payload, sequence, global)
    local tx = base.build_manufacturer_specific_command(device, cluster, command, MFG, payload)
    local header = tx.body.zcl_header
    header.frame_ctrl:unset_mfg_specific()
    header.mfg_code = nil
    header.frame_ctrl:set_direction()
    header.frame_ctrl:set_disable_default_response()
    if global then header.frame_ctrl:unset_frame_type() end
    if sequence ~= nil then header.seqno = types.Uint8(sequence) end
    return send(device, tx)
end
M.frame = frame

local function run(device, operation, action)
    local ok, result = pcall(action)
    if not ok then log.warn("W600 " .. operation .. " failed: " .. tostring(result)); return false end
    if result == false then log.warn("W600 " .. operation .. " rejected") end
    return result ~= false
end
M.run = run

function M.clear_external(device)
    local runtime = state(device)
    runtime.external = {requests={}}
end

local function next_counter(device)
    local counter = device:get_field(PREFIX .. "binding_counter") or 0x12
    device:set_field(PREFIX .. "binding_counter", (counter + 1) & 255, PERSIST)
    return counter
end

local function bind_external(device, unbind)
    local raw = device.zigbee_eui
    local ieee = assert(type(raw) == "string" and #raw == 8 and raw or codec.ieee(raw), "W600 device IEEE unavailable")
    for _, channel in ipairs({"temperature", "availability"}) do
        lumi(device, 0xfff2, codec.binding(next_counter(device), channel, ieee, os.time(), unbind), types.OctetString, false)
    end
end

local function sample(device, channel, value)
    return lumi(device, 0xfff2, codec.sample(next_counter(device), channel, value), types.OctetString, false)
end

function M.set_source(device, value)
    if value ~= "internal" and value ~= "external" then return false end
    M.clear_external(device)
    if value == "internal" then
        lumi(device, 0x0280, 0)
        bind_external(device, true)
    else
        bind_external(device, false)
        lumi(device, 0x0280, 1)
        state(device).external.armed = true
    end
    return true
end

function M.set_external(device, value)
    if not codec.number(value, -40, 125, 0.01) then return false end
    local runtime = state(device)
    if not runtime.external.armed then
        if runtime.actual.sensor ~= 1 then return false end
        M.set_source(device, "external")
    end
    local external = runtime.external
    sample(device, "temperature", math.floor(value * 100 + 0.5))
    external.sample = {value=math.floor(value * 100 + 0.5), time=os.time()}
    if not external.availability_sent then
        sample(device, "availability", external.sample.value)
        external.availability_sent = true
    end
    -- This is the accepted user input, never a measured room temperature.
    device:set_field(PREFIX .. "external_input", value, PERSIST)
    publish(device, "ExternalTemperature", value)
    return true
end

local function derive_mode(device)
    local actual = state(device).actual
    local mode = actual.heating == 0 and "off" or actual.heating == 1
        and (actual.schedule == 1 and "auto" or actual.schedule == 0 and "heat" or nil) or nil
    if mode then device:emit_event(capabilities.thermostatMode.thermostatMode(mode)) end
end

function M.set_mode(device, mode)
    if mode ~= "off" and mode ~= "heat" and mode ~= "auto" then return false end
    state(device).suppression = 0
    lumi(device, 0x0271, mode == "off" and 0 or 1)
    lumi(device, 0x027d, mode == "auto" and 1 or 0)
    write(device, THERMOSTAT, 0x0023, types.Enum8, 0)
    return true
end

function M.set_setpoint(device, value)
    if not codec.number(value, 5, 30, 0.5) then return false end
    local runtime = state(device)
    local wake = runtime.actual.heating == 0
    if wake then M.set_mode(device, "heat") end
    write(device, THERMOSTAT, 0x0012, types.Int16, math.floor(value * 100 + 0.5))
    if not wake and runtime.actual.schedule ~= 0 then write(device, THERMOSTAT, 0x0023, types.Enum8, 1) end
    runtime.suppression = os.time() + 15
    return true
end

function M.set_schedule(device, value)
    if value ~= "ON" and value ~= "OFF" then return false end
    if value == "OFF" then
        state(device).suppression = 0
        write(device, THERMOSTAT, 0x0023, types.Enum8, 0)
    end
    return lumi(device, 0x027d, value == "ON" and 1 or 0)
end

function M.set_preset(device, value)
    local runtime = state(device)
    if value ~= "none" and not codec.preset_id(value) then return false end
    if value == "none" then runtime.suppression = os.time() + 15
    else runtime.suppression = 0; lumi(device, 0x0311, codec.preset_id(value)) end
    if runtime.actual.schedule ~= 0 then write(device, THERMOSTAT, 0x0023, types.Enum8, 1) end
    return true
end

function M.set_preset_temperature(device, name, value)
    if not codec.number(value, 5, 30, 0.5) then return false end
    local runtime = state(device)
    if runtime.preset_write_pending then return false end
    local table_value = {}
    for key, number in pairs(runtime.presets or {}) do table_value[key] = number end
    table_value[name] = math.floor(value * 100 + 0.5)
    local payload, err = codec.encode_presets(table_value)
    if not payload then log.warn("W600 presets: " .. err); zcl.read_attribute(device, FCC0, 0x0317, 1, MFG); return false end
    lumi(device, 0x0317, payload, types.OctetString, false)
    runtime.preset_write_pending = true
    device:set_field(PREFIX .. "preset_write_pending", true, PERSIST)
    zcl.read_attribute(device,FCC0,0x0317,1,MFG)
    return true
end

local preset_suffix = {home="HomeTemperature", away="AwayTemperature", sleep="SleepTemperature",
    vacation="VacationTemperature", wind_down="WindDownTemperature"}

function M.observe(device, cluster, attribute, raw, context)
    local value = scalar(raw)
    local runtime = state(device)
    local actual = runtime.actual
    if cluster == THERMOSTAT then
        if attribute == 0x0023 and (value == 0 or value == 1) then
            actual.hold = value
            publish(device, "OverrideActive", value == 1 and "active" or "inactive")
            if value == 0 then runtime.suppression = 0 end
        end
        if runtime.suppression > os.time() and (attribute == 0x0012 or attribute == 0x0023 and value == 1) then
            publish(device, "Preset", "none")
        end
        return
    end
    if attribute == 0x0271 and (value == 0 or value == 1) then
        actual.heating = value
        if value == 0 then
            runtime.suppression = 0
            publish(device, "Schedule", "OFF")
            publish(device, "OverrideActive", "inactive")
            device:emit_event(capabilities.thermostatOperatingState.thermostatOperatingState("idle"))
            if actual.schedule ~= 0 then
                lumi(device, 0x027d, 0)
                write(device, THERMOSTAT, 0x0023, types.Enum8, 0)
            end
        end
        derive_mode(device)
    elseif attribute == 0x027d and (value == 0 or value == 1) then
        actual.schedule = value
        publish(device, "Schedule", actual.heating == 0 and "OFF" or value == 1 and "ON" or "OFF")
        derive_mode(device)
    elseif attribute == 0x0311 and codec.preset_name(value) then
        if value == 255 then runtime.suppression = os.time() + 15 end
        publish(device, "Preset", runtime.suppression > os.time() and "none" or codec.preset_name(value))
    elseif attribute == 0x0317 then
        local presets = codec.decode_presets(value)
        if presets then
            runtime.presets = presets
            runtime.preset_write_pending = nil
            device:set_field(PREFIX .. "preset_write_pending", nil, PERSIST)
            for name, number in pairs(presets) do
                if codec.number(number,500,3000,50) then publish(device, preset_suffix[name], number / 100) end
            end
        end
    elseif attribute == 0x0280 and (value == 0 or value == 1) then
        actual.sensor = value
        publish(device, "SensorSource", value == 1 and "external" or "internal")
        if value == 0 then M.clear_external(device) end
    elseif attribute == 0x027e and type(value) == "number" then
        publish(device, "ExternalProblem", value == 2 and "problem" or "normal")
    elseif attribute == 0xfff2 then
        local external, now = runtime.external, os.time()
        local channel = codec.request_channel(value)
        local cached = external.sample
        -- 60 s is ZHC's experimental host freshness policy, not a firmware timeout.
        if channel and external.armed and cached and now >= cached.time and now - cached.time <= 60 then
            local header = context and context.zb_rx and context.zb_rx.body.zcl_header
            local identity = tostring(header and header.seqno.value) .. ":" .. value
            for key, time in pairs(external.requests) do if now - time > 60 then external.requests[key] = nil end end
            if not external.requests[identity] then
                external.requests[identity] = now
                local count, oldest_key, oldest_time = 0, nil, math.huge
                for key, time in pairs(external.requests) do
                    count = count + 1
                    if time < oldest_time then oldest_key, oldest_time = key, time end
                end
                if count > 256 then external.requests[oldest_key] = nil end
                sample(device, channel, cached.value)
            end
        end
    elseif attribute == 0x0360 and codec.number(value, 0, 100) then
        publish(device, "ValvePosition", math.floor(value * 100 + 0.5) / 100)
        device:emit_event(capabilities.thermostatOperatingState.thermostatOperatingState(value > 0 and "heating" or "idle"))
    elseif attribute == 0x00f7 then
        local fields = codec.heartbeat(value)
        if not fields then return end
        if type(fields[24]) == "number" then
            device:emit_event(capabilities.battery.battery(math.max(0,math.min(100,fields[24]))))
        end
        if type(fields[23]) == "number" and fields[23] > 0 then
            device:emit_event(capabilities.voltageMeasurement.voltage({value=fields[23] / 1000, unit="V"}))
        end
        local alarm, open = codec.heartbeat_alerts(fields[0x9c])
        if alarm ~= nil then publish(device, "ValveAlarm", alarm and "alarm" or "clear") end
        if open ~= nil then publish(device, "WindowOpen", open and "open" or "closed") end
    end
end

local function upload_status(device, status, reason)
    device:set_field(PREFIX .. "upload_status", status, PERSIST)
    publish(device, "ScheduleUploadStatus", status)
    if reason then log.warn("W600 schedule " .. status .. ": " .. reason)
    else log.info("W600 schedule " .. status) end
end

local function cancel_timeout(device)
    local runtime = state(device)
    if runtime.upload_timer and device.thread then device.thread:cancel_timer(runtime.upload_timer) end
    runtime.upload_timer = nil
end

local function fail_upload(device, reason)
    cancel_timeout(device)
    state(device).stage = nil
    upload_status(device, "failed", reason)
end

local function arm_timeout(device)
    cancel_timeout(device)
    local runtime = state(device)
    if device.thread then
        local stage = runtime.stage
        runtime.upload_timer = device.thread:call_with_delay(300, function()
            if runtime.stage == stage then fail_upload(device, "OTA transfer timed out") end
        end, "W600 schedule upload")
    end
end

function M.set_day(device, day, value)
    local records, normalized = codec.parse_day(value)
    if not records then log.warn("W600 " .. day .. ": " .. normalized); return false end
    local draft = device:get_field(PREFIX .. "draft") or {}
    local copy = {}
    for key, text in pairs(draft) do copy[key] = text end
    copy[day] = normalized
    local week, err = codec.week(copy)
    if not week then log.warn("W600 " .. err); return false end
    device:set_field(PREFIX .. "draft", copy, PERSIST)
    publish(device, "WeeklySchedule" .. day:sub(1,1):upper() .. day:sub(2), normalized)
    return true
end

function M.save(device, clear)
    local runtime = state(device)
    if runtime.stage then return false end
    local records, draft = codec.week(clear and {} or device:get_field(PREFIX .. "draft") or {})
    if not records then log.warn("W600 schedule: " .. draft); return false end
    local image = assert(codec.image(records))
    device:set_field(PREFIX .. "draft", draft, PERSIST)
    runtime.stage = {image=image, time=os.time()}
    upload_status(device, "staged")
    arm_timeout(device)
    local ok, err = pcall(frame, device, OTA, 0, string.char(0, 48))
    if not ok then fail_upload(device, tostring(err)); return false end
    for _, day in ipairs(codec.days) do
        publish(device, "WeeklySchedule" .. day:sub(1,1):upper() .. day:sub(2), draft[day])
    end
    return true
end

local function payload(rx)
    local body = rx.body.zcl_body
    if type(body.body_bytes) == "string" then return body.body_bytes end
    if type(body._serialize) == "function" then return body:_serialize() end
end
M.payload = payload

function M.ota_rx(device, rx)
    local header = rx.body.zcl_header
    if rx.address_header.src_endpoint.value ~= 1 or not header.frame_ctrl:is_cluster_specific_set()
        or header.frame_ctrl:is_direction_set() or header.frame_ctrl:is_mfg_specific_set() then return end
    local runtime, now = state(device), os.time()
    local stage = runtime.stage
    if not stage then return end
    if now < stage.time or now - stage.time > 300 then fail_upload(device, "OTA stage expired"); return end
    local data = payload(rx)
    if type(data) ~= "string" then return end
    local command, sequence = header.cmd.value, header.seqno.value
    local minimum = command == 3 and 14 or 9
    if #data < minimum then return end
    local status_or_control, manufacturer, image_type, version = string.unpack("<BI2I2I4", data)
    local matching = manufacturer == MFG and image_type == 0x1400 and (command == 1 or version == 0x100)
    if not matching then
        if command == 1 then frame(device, OTA, 2, string.char(0x98), sequence)
        elseif command == 3 then frame(device, OTA, 5, string.char(0x96), sequence) end
        return
    end
    if command == 1 then
        upload_status(device, "in_progress")
        frame(device, OTA, 2, string.pack("<BI2I2I4I4", 0, MFG, 0x1400, 0x100, #stage.image), sequence)
    elseif command == 3 then
        local offset, count = string.unpack("<I4B", data, 10)
        if count == 0 or offset >= #stage.image then
            fail_upload(device, "Invalid OTA block request")
            frame(device, OTA, 5, string.char(0x95), sequence)
            return
        end
        if device:get_field(PREFIX .. "upload_status") ~= "in_progress" then upload_status(device, "in_progress") end
        local chunk = stage.image:sub(offset + 1, offset + count)
        frame(device, OTA, 5, string.pack("<BI2I2I4I4B", 0, MFG, 0x1400, 0x100, offset, #chunk) .. chunk, sequence)
    elseif command == 6 then
        if status_or_control ~= 0 then fail_upload(device, "Device OTA status " .. status_or_control); return end
        frame(device, OTA, 7, string.pack("<I2I2I4I4I4", MFG, 0x1400, 0x100, 0, 0), sequence)
        cancel_timeout(device)
        runtime.stage = nil
        upload_status(device, "success")
        return
    else return end
    stage.time = now
    arm_timeout(device)
end

function M.message(device, rx)
    local header = rx.body and rx.body.zcl_header
    if not header or rx.address_header.cluster.value ~= 0x000a or rx.address_header.src_endpoint.value ~= 1
        or header.cmd.value ~= 0 or header.frame_ctrl:is_cluster_specific_set()
        or header.frame_ctrl:is_mfg_specific_set() or header.frame_ctrl:is_direction_set() then return end
    local data = payload(rx)
    if not data or #data % 2 ~= 0 then return end
    local now = os.time()
    local local_time = os.date("*t", now)
    local utc_time = os.date("!*t", now)
    utc_time.isdst = local_time.isdst
    local seconds = now - 946684800 + os.difftime(os.time(local_time), os.time(utc_time))
    local records = {}
    for position = 1, #data, 2 do
        local attribute = string.unpack("<I2", data, position)
        records[#records + 1] = attribute == 0 and string.pack("<I2BBI4", attribute, 0, 0xe2, seconds)
            or string.pack("<I2B", attribute, 0x86)
    end
    frame(device, 0x000a, 1, table.concat(records), header.seqno.value, true)
end

function M.start(device)
    local old = device:get_field(PREFIX .. "upload_status")
    cancel_timeout(device)
    local actual = {}
    local mode = device:get_latest_state("main","thermostatMode","thermostatMode")
    if mode == "off" then actual.heating = 0
    elseif mode == "heat" or mode == "auto" then
        actual.heating, actual.schedule = 1, mode == "auto" and 1 or 0
    end
    local schedule = device:get_latest_state("main","concertmirror08464.aqaraW600Schedule","schedule")
    if schedule == "ON" or schedule == "OFF" then actual.schedule = schedule == "ON" and 1 or 0 end
    local sensor = device:get_latest_state("main","concertmirror08464.aqaraW600SensorSource","sensorSource")
    if sensor == "internal" or sensor == "external" then actual.sensor = sensor == "external" and 1 or 0 end
    local runtime = {actual=actual, external={requests={}}, suppression=0,
        preset_write_pending=device:get_field(PREFIX .. "preset_write_pending")}
    -- Only actually reported values seed the table; unknown peers are never filled.
    if not runtime.preset_write_pending then
        local presets = {}
        for name, suffix in pairs(preset_suffix) do
            local attribute = "preset" .. suffix
            local value = device:get_latest_state("main","concertmirror08464.aqaraW600" .. suffix,attribute)
            if codec.number(value,5,30,0.5) then presets[name] = math.floor(value * 100 + 0.5) end
        end
        if codec.encode_presets(presets) then runtime.presets = presets end
    end
    device:set_field(PREFIX .. "runtime", runtime, VOLATILE)
    if old == "staged" or old == "in_progress" then upload_status(device, "failed", "Driver restarted during transfer")
    else publish(device, "ScheduleUploadStatus", old or "idle") end
    for day, text in pairs(device:get_field(PREFIX .. "draft") or {}) do
        publish(device, "WeeklySchedule" .. day:sub(1,1):upper() .. day:sub(2), text)
    end
    local input = device:get_field(PREFIX .. "external_input")
    if input ~= nil then publish(device, "ExternalTemperature", input) end
end

return M
