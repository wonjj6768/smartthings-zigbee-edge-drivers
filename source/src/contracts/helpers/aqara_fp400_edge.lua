-- Source-owned FP400 SDK adapter. ARRAY typed failures remain failures; their
-- original GenericBody bytes reach this existing post-deserialize family hook.
local runtime = require "contracts.helpers.aqara_fp400_runtime"
local contract = require "contracts.helpers.aqara_fp400_contract"
local capabilities = require "st.capabilities"
local binding = require "runtime.capability_binding"
local messages = require "st.zigbee.messages"
local constants = require "st.zigbee.constants"
local generic = require "st.zigbee.generic_body"
local zcl = require "protocol.zcl"
local json = require "st.json"
local log = require "log"
local M = {}
local FIELD, SAVED, TIMER = "aqara_fp400_runtime", "aqara_fp400_local_policy", "aqara_fp400_poll"
local ARRAY_META = {__jsontype = "array"}
local RECEIVE_CLUSTERS = {[0x0400] = true, [0x0406] = true, [0x0080] = true,
    [0xfc0a] = true, [0xfc0b] = true, [0xfc0c] = true}

local function identity(device)
    return device:get_manufacturer() == "Aqara" and device:get_model() == "lumi.models.4447_8295"
end

local function now_ms()
    -- Registry/catalog loading has no native socket environment. Resolve this
    -- runtime-only dependency after the actual driver has started.
    local socket = require "cosock.socket"
    return socket.gettime() * 1000
end

local function environment(device)
    return {
        now_ms = now_ms,
        log = function(level, operation, detail)
            local writer = level == "warn" and log.warn or log.trace
            writer("FP400 " .. operation .. ": " .. tostring(detail))
        end,
        encode_json = json.encode,
        array = function(value) return setmetatable(value, json.array_mt or ARRAY_META) end,
        decode_json = function(text)
            if type(text) ~= "string" then return nil, "JSON string required" end
            local ok, value, position, problem = pcall(json.decode, text)
            if not ok or value == nil then return nil, problem or value or "invalid JSON" end
            if type(position) == "number" and text:sub(position):find("%S") then
                return nil, "trailing JSON data"
            end
            return value
        end,
        persist = function(saved)
            -- SDK datastore tables require string keys and no JSON metatables.
            -- Keep the owned policy as JSON; reported endpoints are explicit object keys.
            local reported = {}
            for ep, configured in pairs(saved.reported or {}) do reported[tostring(ep)] = configured end
            device:set_field(SAVED, json.encode({tracking = saved.tracking,
                rectangles = saved.rectangles, reported = reported}), {persist = true})
        end,
        bind = function(ep, cluster)
            log.warn("FP400 bind requires the real family configure driver context")
            return false
        end,
        send = function(tx)
            if tx.peer ~= tostring(device:get_short_address()) then return false end
            -- Generic body contains the complete native ZCL header and payload.
            -- No SDK Array serializer, synthetic SDK command or shared patch is used.
            local message = messages.ZigbeeMessageTx({
                address_header = messages.AddressHeader(constants.HUB.ADDR, constants.HUB.ENDPOINT,
                    device:get_short_address(), tx.endpoint, tx.profile, tx.cluster),
                body = generic.GenericBody(tx.zcl),
            })
            device:send(message)
            return true
        end,
        publish = function(route, component, value, change)
            if not device:supports_capability_by_id(route.capability_id, component) then return false end
            local payload = {value = value}
            local unit = route.key == "illuminance" and "lux" or route.value_contract and route.value_contract.unit
            if unit then payload.unit = unit end
            local event
            if route.capability_id == "occupancySensor" then
                event = capabilities.occupancySensor.occupancy(payload)
            elseif route.capability_id == "illuminanceMeasurement" then
                event = capabilities.illuminanceMeasurement.illuminance(payload)
            else
                -- IDs/attribute names are supplied by the audited catalog fragment;
                -- no dynamic SDK capability member access or default state is used.
                return binding.emit_state(device, component, route.capability_id, value,
                    {unit = unit, state_change = change == true})
            end
            if component == "main" then device:emit_event(event)
            else device:emit_component_event({id = component}, event) end
            return true
        end,
    }
end

local function core(device)
    if not identity(device) then return nil end
    local peer = tostring(device:get_short_address())
    local instance = device:get_field(FIELD)
    if not instance or instance.peer ~= peer then
        local saved = device:get_field(SAVED)
        if type(saved) == "string" then
            saved = json.decode(saved)
            local reported = {}
            for ep, configured in pairs(saved.reported or {}) do reported[tonumber(ep)] = configured end
            saved.reported = reported
        end
        instance = runtime.new(peer, environment(device), saved)
        device:set_field(FIELD, instance, {persist = false})
    end
    return instance
end

function M.run(device, operation, action)
    local ok, value = pcall(action)
    if not ok then log.warn("FP400 " .. operation .. " failed: " .. tostring(value)); return false end
    if value == false then log.warn("FP400 " .. operation .. " rejected") end
    return value ~= false
end

function M.execute(device, key, mapping_context, value)
    local instance = core(device)
    if not instance then return false end
    local component = mapping_context and mapping_context.component_id
    -- Mapping metadata and command component must agree; there is no main fallback.
    if not component then return false end
    local ep = contract.endpoint(component)
    if not ep then return false end
    if mapping_context.endpoint and mapping_context.endpoint ~= ep then return false end
    return M.run(device, key, function() return instance:execute(key, component, value) end)
end

function M.receive_raw(device, peer, ep, cluster, profile, full_zcl_bytes, carrier)
    local instance = core(device)
    if not instance then return false end
    return M.run(device, "raw receive", function()
        return instance:receive({manufacturer = device:get_manufacturer(), model = device:get_model(),
            peer = tostring(peer), expected_peer = instance.peer, endpoint = ep, cluster = cluster, profile = profile},
            full_zcl_bytes, carrier)
    end)
end

function M.message(device, rx)
    local address, body = rx.address_header, rx.body
    if not address or not body or not identity(device) then return false end
    if not RECEIVE_CLUSTERS[address.cluster.value] then return true end
    if not body.zcl_header and type(body.body_bytes) == "string" then
        -- Real SDK messages.lua:299-302 already logged the typed parse error and
        -- reset its Reader. This is full original ZCL, never a synthesized RX.
        if address.profile.value ~= 0x0104 or address.src_endpoint.value ~= 1
            or (address.cluster.value ~= 0xfc0a and address.cluster.value ~= 0xfc0b)
            or not rx.body_length or rx.body_length.value ~= #body.body_bytes then return false end
        return M.receive_raw(device, address.src_addr.value, address.src_endpoint.value, address.cluster.value,
            address.profile.value, body.body_bytes, "SDK_ENVELOPE_GENERIC_FALLBACK")
    end
    if not body.zcl_header or not body.zcl_body then return false end
    local value = body.zcl_body
    for _, record in ipairs(value.attr_records or {}) do
        if record.data_type and record.data_type.value == 0x48 then
            -- API16 cannot faithfully deserialize the FP400 single-tag ARRAY.
            -- Re-serializing an SDK Array would forge different bytes.
            log.warn("FP400 unexpected typed ARRAY retained; refusing to serialize it as original FP400 wire")
            return false
        end
    end
    local payload = value.body_bytes or value:_serialize()
    local carrier = type(value.body_bytes) == "string" and "SDK_OPAQUE_BODY" or "SDK_NATIVE_SCALAR"
    return M.receive_raw(device, address.src_addr.value, address.src_endpoint.value, address.cluster.value,
        address.profile.value, body.zcl_header:_serialize() .. payload, carrier)
end

function M.start(device)
    local instance = core(device)
    if not instance then return end
    instance:publish_local() -- saved local values only, no guessed sensor state
    instance:subscribe(now_ms())
    local previous = device:get_field(TIMER)
    if previous then device.thread:cancel_timer(previous) end
    local timer = device.thread:call_on_schedule(60, function()
        M.run(device, "60s poll", function() return core(device):tick() end)
    end, "FP400 poll")
    device:set_field(TIMER, timer, {persist = false})
end

function M.refresh(device)
    local instance = core(device)
    return instance and M.run(device, "refresh", function() return instance:refresh() end) or false
end

function M.configure(driver, device)
    local instance = core(device)
    if not instance then return false end
    -- The environment retains the real driver through the family configure call.
    instance.env.bind = function(ep, cluster)
        return zcl.bind_cluster(device, cluster, driver.environment_info.hub_zigbee_eui, ep)
    end
    return M.run(device, "configure", function() return instance:configure() end)
end

return M
