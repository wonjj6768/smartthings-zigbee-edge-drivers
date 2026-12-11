-- Independent candidate. ZHC 26.141.0 / 3602110, src/lib/lumi.ts:2129-3213.
-- Pure Lua 5.3/5.4; no SDK imports, transport, registration or capability emission.
local M = {}
local MANUFACTURER, MODEL, MFG = "Aqara", "lumi.models.4447_8295", 0x115f
local sizes = {[0x10] = 1, [0x18] = 1, [0x20] = 1, [0x21] = 2, [0x28] = 1, [0x29] = 2, [0x30] = 1}
local movement = {"enter", "leave", "left_in", "right_out", "right_in", "left_out", "approach", "away"}

local function fail(code, offset)
    error({code = code, offset = offset}, 0)
end

local function safe(fn)
    return function(...)
        local ok, value, detail = pcall(fn, ...)
        if ok then return value, detail end
        if type(value) == "table" and value.code then return nil, value end
        error(value, 0)
    end
end

local function integer(value, low, high, code)
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < low or value > high then
        fail(code or "integer_range")
    end
    return value
end

local function dense(value, code)
    if type(value) ~= "table" then fail(code) end
    local n = #value
    for k in pairs(value) do
        if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or k > n then fail(code) end
    end
    for i = 1, n do if value[i] == nil then fail(code) end end
    return n
end

local function need(bytes, at, length)
    if at + length - 1 > #bytes then fail("truncated", at) end
end

local function u8(bytes, at)
    need(bytes, at, 1)
    return bytes:byte(at), at + 1
end

local function u16(bytes, at)
    need(bytes, at, 2)
    return bytes:byte(at) + 256 * bytes:byte(at + 1), at + 2
end

local function pack16(value)
    return string.char(value % 256, math.floor(value / 256))
end

local function from_hex(hex)
    if type(hex) ~= "string" or #hex % 2 ~= 0 or hex:find("[^0-9a-fA-F]") then fail("hex") end
    return (hex:gsub("..", function(pair) return string.char(tonumber(pair, 16)) end))
end

local function to_hex(bytes)
    if type(bytes) ~= "string" then fail("bytes") end
    return (bytes:gsub(".", function(c) return string.format("%02x", c:byte()) end))
end

local function mask_encode(hex)
    if type(hex) ~= "string" or #hex ~= 80 then fail("mask_length") end
    return from_hex(hex)
end

local function mask_decode(bytes)
    if type(bytes) ~= "string" or #bytes ~= 40 then fail("mask_length") end
    return to_hex(bytes)
end

local function scalar(bytes, at, typ)
    local size = sizes[typ]
    if not size then fail("unsupported_type", at) end
    need(bytes, at, size)
    local value = bytes:byte(at)
    if size == 2 then value = value + bytes:byte(at + 1) * 256 end
    if typ == 0x28 and value >= 128 then value = value - 256 end
    if typ == 0x29 and value >= 32768 then value = value - 65536 end
    return value, at + size
end

-- Zone STRUCTs have four known fields. Extra supported scalar/octet fields are
-- retained as opaque extensions; no meaning is assigned to them.
local function field(bytes, at)
    local typ
    typ, at = u8(bytes, at)
    local value
    if typ == 0x41 then
        local length
        length, at = u8(bytes, at)
        if length == 0xff then fail("null_octet_string", at - 1) end
        need(bytes, at, length)
        value, at = bytes:sub(at, at + length - 1), at + length
    else
        value, at = scalar(bytes, at, typ)
    end
    return {type = typ, value = value}, at
end

local function zone_struct(bytes, at)
    local count
    count, at = u16(bytes, at)
    if count < 4 then fail("zone_fields", at - 2) end
    local fields = {}
    for i = 1, count do fields[i], at = field(bytes, at) end
    if fields[1].type ~= 0x20 or fields[2].type ~= 0x30 or fields[3].type ~= 0x41
        or fields[4].type ~= 0x10 then fail("zone_field_types", at) end
    local enabled = fields[4].value
    if enabled ~= 0 and enabled ~= 1 then fail("zone_boolean", at - 1) end
    return {
        zone_id = fields[1].value, zone_type = fields[2].value,
        mask_hex = mask_decode(fields[3].value), enabled = enabled == 1,
        supported_type = fields[2].value == 0, fields = fields,
    }, at
end

local function encode_zone(zone)
    if type(zone) ~= "table" then fail("zone") end
    local id = integer(zone.zone_id, 1, 8, "zone_id")
    if zone.zone_type ~= nil and zone.zone_type ~= 0 then fail("zone_type_pending") end
    if zone.fields ~= nil and #zone.fields ~= 4 then fail("zone_extensions_pending") end
    local enabled = zone.enabled
    if enabled == nil then enabled = true end -- upstream native_zone default
    if type(enabled) ~= "boolean" then fail("zone_boolean") end
    return "\4\0\32" .. string.char(id) .. "\48\0\65\40" .. mask_encode(zone.mask_hex)
        .. "\16" .. string.char(enabled and 1 or 0)
end

local function zones_array(bytes, at)
    local typ, count
    typ, at = u8(bytes, at)
    if typ ~= 0x4c then fail("zone_array_type", at - 1) end
    count, at = u16(bytes, at)
    local zones = {}
    for i = 1, count do zones[i], at = zone_struct(bytes, at) end
    return zones, at
end

local function endpoint_array(bytes, at)
    local typ, count
    typ, at = u8(bytes, at)
    if typ ~= 0x20 then fail("endpoint_array_type", at - 1) end
    count, at = u16(bytes, at)
    need(bytes, at, count)
    local endpoints = {}
    for i = 1, count do endpoints[i], at = u8(bytes, at) end
    return endpoints, at
end

local function bounds_struct(bytes, at)
    local count
    count, at = u16(bytes, at)
    if count ~= 3 then fail("bounds_fields", at - 2) end
    local values = {}
    for i = 1, 3 do
        local item
        item, at = field(bytes, at)
        if item.type ~= 0x21 then fail("bounds_type", at) end
        values[i] = item.value
    end
    return {minimum = values[1], maximum = values[2], default = values[3]}, at
end

local function schema(name, typ, scope, writable, maximum)
    return {name = name, type = typ, scope = scope, writable = writable, maximum = maximum}
end

local attrs = {
    [0xfc0a] = {
        [0] = schema("installationMode", 0x30, "room", true, 2),
        [2] = schema("sideInstallation", 0x30, "room", true, 3),
        [4] = schema("installationHeight", 0x21, "room", true, 65535),
        [5] = schema("installationHeightMin", 0x21, "room"),
        [6] = schema("installationHeightMax", 0x21, "room"),
        [7] = schema("installationStatus", 0x30, "room"),
        [8] = schema("installationAngle", 0x20, "room"),
        [0x10] = schema("zones", 0x48, "room"),
        [0x12] = schema("entryExitRegion", 0x41, "room", true),
        [0x13] = schema("interferenceRegion", 0x41, "room", true),
        [0x14] = schema("monitoringRegion", 0x41, "room", true),
        [0x23] = schema("humanCountEnabled", 0x10, "room", true, 1),
        [0x29] = schema("aiHighPrecision", 0x10, "room", true, 1),
        [0x2a] = schema("aiAdaptiveSensitivity", 0x10, "room", true, 1),
        [0x2b] = schema("aiEntryExitRecognition", 0x10, "room", true, 1),
        [0x2c] = schema("aiInterferenceRecognition", 0x10, "room", true, 1),
        [0x2d] = schema("coordinateReverse", 0x30, "room", true, 2),
        [0x2e] = schema("detectionDirection", 0x30, "room", true, 1),
        [0x2f] = schema("proximityDistance", 0x30, "room", true, 2),
    },
    [0xfc0b] = {
        [0] = schema("childEndpointList", 0x48, "room"),
        [1] = schema("zoneId", 0x20, "zone"),
        [2] = schema("humanCount", 0x21, "presence"),
    },
    [0xfc0c] = {[7] = schema("activityState", 0x30, "room")},
    [0x0080] = {[0] = schema("presenceSensitivity", 0x20, "presence", true, 2)},
    [0x0406] = {
        [0] = schema("occupancy", 0x18, "presence"),
        [3] = schema("absenceTimeout", 0x21, "presence", true, 300),
        [4] = schema("absenceTimeoutBounds", 0x4c, "room"),
    },
    [0x0400] = {[0] = schema("measuredValue", 0x21, "light")},
}
local sync_ids = {[0x0406] = 0, [0x0400] = 0, [0xfc0b] = 2, [0xfc0c] = 7}

local function scope_ok(scope, endpoint)
    local zone = endpoint >= 3 and endpoint <= 10
    return scope == "room" and endpoint == 1 or scope == "light" and endpoint == 2
        or scope == "zone" and zone or scope == "presence" and (endpoint == 1 or zone)
end

local function context(ctx)
    if type(ctx) ~= "table" or ctx.manufacturer ~= MANUFACTURER or ctx.model ~= MODEL then fail("identity") end
    if type(ctx.peer) ~= "string" or ctx.peer == "" or ctx.peer ~= ctx.expected_peer then fail("peer") end
    if ctx.profile ~= 0x0104 then fail("profile") end
    integer(ctx.endpoint, 1, 240, "endpoint")
    if not attrs[ctx.cluster] then fail("cluster") end
end

local function header(bytes)
    if type(bytes) ~= "string" then fail("bytes") end
    local control, at = u8(bytes, 1)
    local frame_type = control & 3
    if frame_type > 1 or (control & 0xe0) ~= 0 then fail("frame_control", 1) end
    local manufacturer
    if (control & 4) ~= 0 then manufacturer, at = u16(bytes, at) end
    local sequence, command
    sequence, at = u8(bytes, at)
    command, at = u8(bytes, at)
    return {
        frame_type = frame_type, manufacturer_code = manufacturer, sequence = sequence,
        command = command, server_to_client = (control & 8) ~= 0,
        disable_default_response = (control & 0x10) ~= 0, payload_offset = at,
    }
end

local function check_manufacturer(h, cluster, sync)
    local expected = (sync or cluster >= 0xfc0a and cluster <= 0xfc0c) and MFG or nil
    if h.manufacturer_code ~= expected then fail("manufacturer") end
end

local function decode_attributes(ctx, h, bytes)
    local at = h.payload_offset
    if at > #bytes then fail("empty_attributes", at) end
    local result = {kind = "attributes", values = {}, records = {}}
    while at <= #bytes do
        local id, status, typ
        id, at = u16(bytes, at)
        local spec = attrs[ctx.cluster][id]
        if not spec or h.command == 0x8a and sync_ids[ctx.cluster] ~= id then fail("attribute", at - 2) end
        if not scope_ok(spec.scope, ctx.endpoint) then fail("endpoint") end
        if h.command == 0x01 then status, at = u8(bytes, at) end
        local record = {id = id, name = spec.name, status = status}
        if status == nil or status == 0 then
            typ, at = u8(bytes, at)
            if typ ~= spec.type then fail("attribute_type", at - 1) end
            local value
            if spec.name == "zones" then value, at = zones_array(bytes, at)
            elseif spec.name == "childEndpointList" then value, at = endpoint_array(bytes, at)
            elseif spec.name == "absenceTimeoutBounds" then value, at = bounds_struct(bytes, at)
            elseif typ == 0x41 then
                local length
                length, at = u8(bytes, at)
                if length ~= 40 then fail("mask_length", at - 1) end
                need(bytes, at, length)
                value, at = mask_decode(bytes:sub(at, at + length - 1)), at + length
            else value, at = scalar(bytes, at, typ) end
            record.type, record.value = typ, value
            -- Unknown enum numbers remain raw numbers. The parent must only emit
            -- documented enum labels, without clamping/defaulting unknown values.
            result.values[spec.name] = value
        end
        result.records[#result.records + 1] = record
    end
    return result
end

local function decode_targets(bytes, at)
    local event, typ, count
    event, at = u16(bytes, at)
    typ, at = u8(bytes, at)
    count, at = u16(bytes, at)
    if event ~= 0 or typ ~= 0x4c then fail("target_event") end
    local result = {kind = "targets", targets = {}, declared_count = count, partial = false}
    local completed = 0
    for _ = 1, count do
        if at + 1 > #bytes then result.partial = true; break end
        local fields
        fields, at = u16(bytes, at)
        if fields < 3 then fail("target_fields", at - 2) end
        local values = {}
        for _ = 1, fields do
            if at > #bytes then break end
            local ft = bytes:byte(at)
            local size = sizes[ft]
            if not size then fail("unsupported_target_type", at) end
            if at + size > #bytes then break end
            local value
            value, at = scalar(bytes, at + 1, ft)
            values[#values + 1] = value
        end
        if #values >= 3 then
            result.targets[#result.targets + 1] = {id = values[1], x = values[2], y = values[3], zone = values[9]}
        end
        if #values < fields then result.partial = true; break end
        completed = completed + 1
    end
    if completed < count then result.partial = true end
    if not result.partial and at <= #bytes then fail("target_trailing", at) end
    return result
end

local function decode_event(ctx, bytes, at)
    if ctx.cluster == 0xfc0c then
        if ctx.endpoint ~= 1 then fail("endpoint") end
        return decode_targets(bytes, at)
    end
    if ctx.cluster ~= 0xfc0b or not scope_ok("presence", ctx.endpoint) then fail("event_route") end
    local event, pos = u16(bytes, at)
    local length = #bytes - pos + 1
    if event ~= 0 or length < 1 or length > 2 then fail("movement_event") end
    -- Upstream accepts untyped one-byte and typed two-byte movement values.
    -- Preserve the optional tag; no extra semantics are inferred for it.
    local raw = bytes:byte(#bytes)
    local name = movement[raw + 1]
    if not name then fail("movement_value") end
    return {
        kind = "movement", movement = name, raw_value = raw,
        tag = length == 2 and bytes:byte(pos) or nil,
        action = ctx.endpoint == 1 and name or name .. "_" .. ctx.endpoint,
        evidence = (raw == 0 or raw == 1 or raw == 6 or raw == 7) and "captured" or "upstream_matter_enum",
    }
end

local responses = {[0x04] = 0x05, [0x06] = 0x07, [0x08] = 0x09}
local function decode_rx(ctx, bytes)
    context(ctx)
    local h = header(bytes)
    if not h.server_to_client then fail("direction") end
    local sync = h.frame_type == 0 and (h.command == 0x8a or h.command == 0x8b)
    check_manufacturer(h, ctx.cluster, sync)
    local result
    if h.frame_type == 0 and (h.command == 0x01 or h.command == 0x0a or h.command == 0x8a) then
        if h.command == 0x8a and not sync_ids[ctx.cluster] then fail("sync_cluster") end
        result = decode_attributes(ctx, h, bytes)
    elseif h.frame_type == 0 and h.command == 0x8b then result = decode_event(ctx, bytes, h.payload_offset)
    elseif h.frame_type == 1 and ctx.cluster == 0xfc0a
        and (h.command == 5 or h.command == 7 or h.command == 9) then
        if ctx.endpoint ~= 1 then fail("endpoint") end
        if #bytes ~= h.payload_offset then fail("status_length", h.payload_offset) end
        local status = bytes:byte(h.payload_offset)
        result = {kind = "zone_response", status = status, accepted = status == 0}
    else fail("unsupported_carrier") end
    result.header, result.endpoint, result.cluster = h, ctx.endpoint, ctx.cluster
    result.peer, result.profile = ctx.peer, ctx.profile
    result.carrier = sync and "manufacturer_global_raw" or "native_zcl"
    return result
end

local function tx(ctx, sequence, command, payload, cluster_specific)
    context(ctx)
    integer(sequence, 0, 255, "sequence")
    local manufacturer = ctx.cluster >= 0xfc0a and ctx.cluster <= 0xfc0c
    local control = (cluster_specific and 1 or 0) + (manufacturer and 4 or 0)
    local bytes = string.char(control) .. (manufacturer and pack16(MFG) or "")
        .. string.char(sequence, command) .. payload
    return {zcl = bytes, peer = ctx.peer, endpoint = ctx.endpoint, profile = ctx.profile,
        cluster = ctx.cluster, manufacturer_code = manufacturer and MFG or nil,
        sequence = sequence, command = command, response_command = responses[command]}
end

local function encode_command(ctx, command, value, sequence)
    context(ctx)
    if ctx.endpoint ~= 1 then fail("endpoint") end
    local payload
    if ctx.cluster == 0xfc0a and (command == 4 or command == 6) then payload = encode_zone(value)
    elseif ctx.cluster == 0xfc0a and command == 8 then
        payload = string.char(integer(value, 1, 8, "zone_id"))
    elseif ctx.cluster == 0xfc0a and command == 3 then
        if value ~= nil then fail("empty_command") end
        payload = ""
    elseif ctx.cluster == 0xfc0c and command == 0 then
        -- Only the upstream subscription timeout is established here.
        if value ~= 180 then fail("subscription_timeout_pending") end
        payload = pack16(value)
    else fail("command") end
    return tx(ctx, sequence, command, payload, true)
end

M.from_hex, M.to_hex = safe(from_hex), safe(to_hex)
M.decode_rx = safe(decode_rx)
M.encode_mask, M.decode_mask = safe(mask_encode), safe(mask_decode)
M.encode_zone_struct = safe(encode_zone)
M.decode_zone_struct = safe(function(bytes)
    if type(bytes) ~= "string" then fail("bytes") end
    local value, at = zone_struct(bytes, 1)
    if at ~= #bytes + 1 then fail("trailing", at) end
    return value
end)
M.decode_zone_array = safe(function(bytes)
    if type(bytes) ~= "string" then fail("bytes") end
    local value, at = zones_array(bytes, 1)
    if at ~= #bytes + 1 then fail("trailing", at) end
    return value
end)
M.encode_zone_array = safe(function(zones)
    local count, out = dense(zones, "zones"), {}
    integer(count, 0, 65535, "array_count")
    for i = 1, count do out[i] = encode_zone(zones[i]) end
    return "\76" .. pack16(count) .. table.concat(out)
end)
M.mask_to_cells = safe(function(bytes)
    mask_decode(bytes)
    local rows = {}
    for row = 0, 19 do
        rows[row + 1] = {}
        for col = 0, 15 do
            local byte = bytes:byte(row * 2 + math.floor(col / 8) + 1)
            rows[row + 1][col + 1] = (byte & (1 << (7 - col % 8))) ~= 0
        end
    end
    return rows
end)
M.cells_to_mask = safe(function(rows)
    if dense(rows, "mask_rows") ~= 20 then fail("mask_rows") end
    local out = {}
    for row = 1, 20 do
        if dense(rows[row], "mask_columns") ~= 16 then fail("mask_columns") end
        for start = 1, 16, 8 do
            local byte = 0
            for col = start, start + 7 do
                if type(rows[row][col]) ~= "boolean" then fail("mask_boolean") end
                if rows[row][col] then byte = byte | (1 << (7 - (col - start))) end
            end
            out[#out + 1] = string.char(byte)
        end
    end
    return table.concat(out)
end)
M.encode_command = safe(encode_command)
M.encode_read = safe(function(ctx, ids, sequence)
    context(ctx)
    local count, out = dense(ids, "attribute_ids"), {}
    if count == 0 then fail("attribute_ids") end
    for i, id in ipairs(ids) do
        local spec = attrs[ctx.cluster][id]
        if not spec or not scope_ok(spec.scope, ctx.endpoint) then fail("attribute_route") end
        out[i] = pack16(id)
    end
    local result = tx(ctx, sequence, 0, table.concat(out), false)
    result.response_command = 1
    return result
end)
M.encode_write = safe(function(ctx, id, value, sequence)
    context(ctx)
    local spec = attrs[ctx.cluster][id]
    if not spec or not spec.writable then fail("readonly_attribute") end
    if not scope_ok(spec.scope, ctx.endpoint) then fail("endpoint") end
    local payload
    if spec.type == 0x41 then payload = "\40" .. mask_encode(value)
    else
        if spec.type == 0x10 and type(value) == "boolean" then value = value and 1 or 0 end
        integer(value, 0, spec.maximum, "attribute_value")
        payload = spec.type == 0x21 and pack16(value) or string.char(value)
    end
    local result = tx(ctx, sequence, 2, pack16(id) .. string.char(spec.type) .. payload, false)
    result.response_command = 4
    return result
end)
M.zone_outcome = safe(function(reply, pending)
    if type(reply) ~= "table" or reply.kind ~= "zone_response" or type(pending) ~= "table"
        or type(reply.header) ~= "table"
        or not responses[pending.command] or reply.header.command ~= responses[pending.command]
        or reply.header.sequence ~= pending.sequence or reply.peer ~= pending.peer
        or reply.endpoint ~= pending.endpoint or reply.cluster ~= pending.cluster
        or reply.profile ~= pending.profile or reply.header.manufacturer_code ~= MFG then fail("response_mismatch") end
    if reply.status == 0 then return "accepted" end
    return pending.command == 6 and "append" or "rejected"
end)
M.illuminance_lux = safe(function(raw)
    integer(raw, 0, 65535)
    if raw == 65535 then fail("invalid_illuminance") end
    return raw == 0 and 0 or 10 ^ ((raw - 1) / 10000)
end)

return M
