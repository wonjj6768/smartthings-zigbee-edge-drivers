-- Source FP400 core. No SDK imports. All wire work reuses the accepted codec.
-- Environment owns send/publish/log/JSON/persistence/bind/clock; no global engine hooks.
local codec = require "contracts.helpers.aqara_fp400_codec"
local policy = require "contracts.helpers.aqara_fp400_policy"
local contract = require "contracts.helpers.aqara_fp400_contract"
local M = {}
local Runtime = {}
Runtime.__index = Runtime
local PERSISTENT_KEYS = {tracking = true, rectangles = true, reported = true}

local function contains(list, value)
    for _, candidate in ipairs(list or {}) do if candidate == value then return true end end
    return false
end

local function component(endpoint)
    return contract.component(endpoint)
end

local function endpoint(name)
    return contract.endpoint(name)
end

local function hex(bytes)
    return assert(codec.to_hex(bytes))
end

function Runtime:log(level, operation, detail)
    self.env.log(level, operation, detail)
end

function Runtime:save()
    local saved = {}
    for key in pairs(PERSISTENT_KEYS) do saved[key] = self[key] end
    self.env.persist(saved)
end

function Runtime:context(cluster, ep)
    return {manufacturer = "Aqara", model = "lumi.models.4447_8295", peer = self.peer,
        expected_peer = self.peer, endpoint = ep, profile = 0x0104, cluster = cluster}
end

function Runtime:sequence()
    for _ = 1, 256 do
        local value = self.counter
        self.counter = (value + 1) % 256
        if not self.reporting_pending[value] and not (self.zone_pending and self.zone_pending.tx.sequence == value) then
            return value
        end
    end
    return nil
end

function Runtime:send(tx, operation)
    if not tx then return false end
    local ok = self.env.send(tx)
    if ok == false then self:log("warn", operation, "send rejected") end
    return ok ~= false
end

function Runtime:publish(route, part, value, change)
    if value == nil or not route or not route.attribute then return false end
    return self.env.publish(route, part, value, change == true)
end

function Runtime:json(value, array)
    return self.env.encode_json(array and self.env.array(value) or value)
end

function Runtime:read(cluster, attr, ep)
    local sequence = self:sequence()
    if sequence == nil then return false end
    local tx, err = codec.encode_read(self:context(cluster, ep), {attr}, sequence)
    if not tx then self:log("warn", "read encode", err.code); return false end
    return self:send(tx, "read")
end

function Runtime:read_zones(reason)
    -- A failed/truncated list never becomes an empty list. No periodic retry loop.
    self:log("debug", "zone list read", reason)
    return self:read(0xfc0a, 0x10, 1)
end

function Runtime:refresh(part)
    local selected = part and endpoint(part) or nil
    if part and not selected then return false end
    local seen = {}
    for _, route in ipairs(contract.routes) do
        if route.cluster and route.attribute_id and route.key ~= "native_zones" then
            for _, ep in ipairs(route.endpoints) do
                if not selected or selected == ep then
                    local key = ep .. ":" .. route.cluster .. ":" .. route.attribute_id
                    if not seen[key] then self:read(route.cluster, route.attribute_id, ep); seen[key] = true end
                end
            end
        end
    end
    if not selected or selected == 1 then self:read_zones("explicit refresh") end
    return true
end

function Runtime:subscribe(now)
    if not self.tracking and #self.rectangles == 0 then return end
    if self.last_subscription and now >= self.last_subscription and now - self.last_subscription < 60000 then return end
    local sequence = self:sequence()
    if sequence == nil then return end
    local tx, err = codec.encode_command(self:context(0xfc0c, 1), 0, 180, sequence)
    if not tx then self:log("warn", "subscription encode", err.code); return end
    if self:send(tx, "subscription") then self.last_subscription = now end
end

function Runtime:publish_local()
    self:publish(self.by_key.tracking_enabled, "main", self.tracking and "on" or "off")
    self:publish(self.by_key.software_rectangles, "main", self:json(self.rectangles, true))
end

function Runtime:configure_reporting(ep, maximum)
    local cluster, typ = ep == 2 and 0x0400 or 0x0406, ep == 2 and 0x21 or 0x18
    local sequence = self:sequence()
    if sequence == nil then return false end
    local minimum = ep == 2 and 10 or 0
    -- Bitmap8 is discrete: no reportable-change bytes. Illuminance Uint16 carries 5.
    local payload = string.pack("<BI2BI2I2", 0, 0, typ, minimum, maximum)
        .. (typ == 0x21 and string.pack("<I2", 5) or "")
    local tx = {peer = self.peer, profile = 0x0104, endpoint = ep, cluster = cluster,
        sequence = sequence, command = 6, zcl = string.char(0, sequence, 6) .. payload}
    if self:send(tx, "ConfigureReporting") then
        self.reporting_pending[sequence] = {endpoint = ep, cluster = cluster, maximum = maximum,
            time = self.env.now_ms()}
        return true
    end
    return false
end

function Runtime:allocate_reporting()
    if not self.configuring then return end
    local occupied = {}
    for ep, configured in pairs(self.reported) do if configured then occupied[ep] = true end end
    for _, pending in pairs(self.reporting_pending) do
        if pending.maximum ~= 65535 then occupied[pending.endpoint] = true end
    end
    local count = 0
    for _ in pairs(occupied) do count = count + 1 end
    local desired = {1, 2}
    for _, ep in ipairs(self.active_endpoints or {}) do desired[#desired + 1] = ep end
    for _, ep in ipairs(desired) do
        if count < 5 and not occupied[ep] and not self.report_attempted[ep] then
            self.report_attempted[ep] = true
            self.env.bind(ep, ep == 2 and 0x0400 or 0x0406)
            if self:configure_reporting(ep, 3600) then count = count + 1 end
        end
    end
end

function Runtime:configure()
    self.configuring, self.report_attempted = true, {}
    -- Pairing write is documented, meaning unknown; not a user setting or success state.
    local sequence = self:sequence()
    if sequence then
        self:send({peer = self.peer, profile = 0x0104, endpoint = 1, cluster = 0xfcc0,
            sequence = sequence, command = 2,
            zcl = string.char(4, 0x5f, 0x11, sequence, 2) .. "\160\0\32\1"}, "pairing initialization")
    end
    self:allocate_reporting()
    self:refresh()
end

function Runtime:expire(now)
    if self.zone_pending and now - self.zone_pending.time >= 30000 then
        self:log("warn", "zone command", "local 30s response deadline expired; no append or success assumed")
        self.zone_pending = nil
    end
    for sequence, pending in pairs(self.reporting_pending) do
        if now - pending.time >= 30000 then
            self:log("warn", "ConfigureReporting", "local response deadline expired; endpoint remains polled")
            self.reporting_pending[sequence] = nil
        end
    end
end

function Runtime:tick()
    local now = self.env.now_ms()
    self:expire(now)
    self:subscribe(now)
    self:read(0xfc0b, 2, 1)
    self:read(0xfc0c, 7, 1)
    self:read(0xfc0b, 0, 1)
    if not self.reported[1] then self:read(0x0406, 0, 1) end
    if not self.reported[2] then self:read(0x0400, 0, 2) end
    for ep = 3, 10 do
        self:read(0xfc0b, 1, ep)
        self:read(0xfc0b, 2, ep)
        if not self.reported[ep] then self:read(0x0406, 0, ep) end
    end
end

function Runtime:association(list)
    local active = {}
    for ep = 3, 10 do if contains(list, ep) then active[#active + 1] = ep end end
    local signature = table.concat(active, ",")
    if self.membership_signature ~= signature then
        self.membership_signature = signature
        local old = self.active_endpoints
        self.active_endpoints = active
        if self.configuring then
            for ep = 3, 10 do
                if self.reported[ep] and not contains(active, ep) then self:configure_reporting(ep, 65535) end
                if not contains(old, ep) then self.report_attempted[ep] = nil end
            end
            self:allocate_reporting()
        end
        self:read_zones("first active endpoint list or membership change")
    end
end

function Runtime:report_reply(ctx, bytes)
    if #bytes < 4 or (bytes:byte(1) & 0xef) ~= 8 or bytes:byte(3) ~= 7 then return false end
    local pending = self.reporting_pending[bytes:byte(2)]
    if not pending or pending.cluster ~= ctx.cluster or pending.endpoint ~= ctx.endpoint then return false end
    local status = bytes:byte(4)
    if status == 0 then
        if #bytes ~= 4 then return false end
    else
        if #bytes ~= 7 or bytes:byte(5) ~= 0 or bytes:byte(6) ~= 0 or bytes:byte(7) ~= 0 then return false end
    end
    self.reporting_pending[bytes:byte(2)] = nil
    if status == 0 then
        self.reported[ctx.endpoint] = pending.maximum ~= 65535 or nil
        self:save()
        if pending.maximum ~= 65535 and ctx.endpoint >= 3 and self.active_endpoints
            and not contains(self.active_endpoints, ctx.endpoint) then
            -- Membership may change while a configuration response is in flight.
            -- Free the now-unused real entry before allocating another slot.
            self:configure_reporting(ctx.endpoint, 65535)
        end
    else self:log("warn", "ConfigureReporting status", string.format("EP%d raw=%02x", ctx.endpoint, status)) end
    self:allocate_reporting()
    return true
end

function Runtime:observed(route, decoded, value)
    local part = component(decoded.endpoint)
    if route.kind == "occupancy" then
        self:publish(route, part, (value & 1) == 1 and "occupied" or "unoccupied")
    elseif route.kind == "illuminance" then
        self:publish(self.by_key.illuminance_raw, "light", value)
        local lux, err = codec.illuminance_lux(value)
        if lux and lux <= 100000 then self:publish(route, "light", lux)
        else self:log("warn", "illuminance", err and err.code or "above official schema range; raw retained") end
    elseif route.key == "child_endpoint_list" then
        self:association(value)
        self:publish(route, part, self:json(value, true))
    elseif route.key == "zone_id" then
        self.zone_ids[decoded.endpoint] = value -- never derives membership or a new endpoint from this ID
        self:publish(route, part, value)
    elseif route.key == "native_zones" then
        local zones = {}
        for i, zone in ipairs(value) do
            zones[i] = {zone_id = zone.zone_id, zone_type = zone.zone_type, mask_hex = zone.mask_hex,
                enabled = zone.enabled, supported_type = zone.supported_type}
        end
        self:publish(route, part, self:json(zones, true))
    elseif route.kind == "json" then self:publish(route, part, self:json(value, false))
    elseif route.decode_enum then
        local label = route.decode_enum[tostring(value)]
        if label then self:publish(route, part, label)
        else self:log("warn", route.key, "unknown raw enum " .. tostring(value)) end
    elseif route.kind == "numeric" then
        local limits = route.schema or {}
        if type(value) ~= "number" or value ~= value or value % 1 ~= 0
            or limits.minimum and value < limits.minimum or limits.maximum and value > limits.maximum then
            self:log("warn", route.key, "out-of-contract raw number " .. tostring(value))
            return
        end
        self:publish(route, part, value)
    else self:publish(route, part, value) end
end

function Runtime:positions(decoded)
    local now = self.env.now_ms()
    if self.tracking and policy.publish_targets(self.policy, decoded, now) then
        self:publish(self.by_key.targets, "main", self:json({targets = self.env.array(decoded.targets),
            partial = decoded.partial, declaredCount = decoded.declared_count}, false))
    end
    -- Explicit candidate local policy: incomplete snapshots never create absence/count changes.
    if #self.rectangles > 0 and not decoded.partial then
        local computed = assert(policy.evaluate(self.policy, decoded))
        if computed.changed then
            local presence, counts = {}, {}
            for i, zone in ipairs(computed.zones) do
                presence[i], counts[i] = {index = i, occupied = zone.occupancy}, {index = i, count = zone.count}
            end
            self:publish(self.by_key.software_zone_occupancy, "main", self:json(presence, true))
            self:publish(self.by_key.software_zone_count, "main", self:json(counts, true))
        end
    end
end

function Runtime:zone_response(decoded)
    local pending = self.zone_pending
    local outcome, err = codec.zone_outcome(decoded, pending and pending.tx)
    self:publish(self.by_key.zone_reply_raw, "main", self:json({command = decoded.header.command,
        sequence = decoded.header.sequence, status = decoded.status, matched = outcome ~= nil}, false), true)
    if not outcome then self:log("warn", "unmatched zone response", err.code); return end
    self.zone_pending = nil
    if outcome == "append" then
        self:zone_command(4, pending.zone)
    elseif outcome == "accepted" then self:read_zones("matched zone command status0")
    else self:log("warn", "zone response raw status", tostring(decoded.status)) end
end

function Runtime:receive(ctx, bytes, carrier)
    if ctx.peer ~= self.peer or ctx.expected_peer ~= self.peer or ctx.profile ~= 0x0104
        or ctx.manufacturer ~= "Aqara" or ctx.model ~= "lumi.models.4447_8295"
        or type(bytes) ~= "string" then return false end
    self:expire(self.env.now_ms())
    if self:report_reply(ctx, bytes) then return true end
    if carrier == "SDK_ENVELOPE_GENERIC_FALLBACK" then
        self.accounting.sdkEnvelopeFallback = self.accounting.sdkEnvelopeFallback + 1
    elseif carrier == "SDK_OPAQUE_BODY" then
        self.accounting.sdkOpaqueBody = self.accounting.sdkOpaqueBody + 1
    end
    local decoded, err = codec.decode_rx(ctx, bytes)
    if not decoded then
        -- Retain concrete raw event bytes; do not label an undocumented learning result.
        self:log("debug", "raw receive " .. err.code, hex(bytes))
        return false
    end
    if carrier == "SDK_ENVELOPE_GENERIC_FALLBACK" then
        if decoded.kind ~= "attributes" or (decoded.values.zones == nil and decoded.values.childEndpointList == nil) then
            self:log("warn", "GenericBody fallback", "not a complete native ARRAY record")
            return false
        end
        self.accounting.familyRawArrayDecode = self.accounting.familyRawArrayDecode + 1
        -- sdkTypedArraySuccess is permanently zero; do not rewrite or hide the
        -- SDK's original warning or create attr_records for its dispatcher.
    end
    if decoded.kind == "targets" then self:positions(decoded)
    elseif decoded.kind == "movement" then
        self:publish(self.by_key.movement, component(decoded.endpoint), decoded.movement, true)
    elseif decoded.kind == "zone_response" then self:zone_response(decoded)
    elseif decoded.kind == "attributes" then
        self.actual[decoded.endpoint] = self.actual[decoded.endpoint] or {}
        for _, record in ipairs(decoded.records) do
            if record.value ~= nil then
                self.actual[decoded.endpoint][record.name] = record.value
                local key = decoded.cluster .. ":" .. record.id .. ":" .. decoded.endpoint
                for _, route in ipairs(self.observers[key] or {}) do self:observed(route, decoded, record.value) end
            elseif record.status then self:log("warn", "attribute raw status", record.name .. ":" .. record.status) end
        end
    end
    return true
end

function Runtime:zone_command(command, value)
    self:expire(self.env.now_ms())
    if self.zone_pending then self:log("warn", "zone command", "another transaction pending"); return false end
    local sequence = self:sequence()
    if sequence == nil then return false end
    local tx, err = codec.encode_command(self:context(0xfc0a, 1), command, value, sequence)
    if not tx then self:log("warn", "zone command encode", err.code); return false end
    if not self:send(tx, "zone command") then return false end
    self.zone_pending = {tx = tx, zone = command ~= 8 and value or nil, time = self.env.now_ms()}
    return true
end

function Runtime:execute(key, part, value)
    local route, ep = self.by_key[key], endpoint(part)
    if not route or not contains(route.components, part) or not ep then return false end
    if key == "tracking_enabled" then
        if value ~= "off" and value ~= "on" then return false end
        self.tracking = value == "on"
        self:save(); self:publish_local(); self:subscribe(self.env.now_ms())
        return true
    elseif key == "software_rectangles" then
        if type(value) ~= "string" or not value:match("^%s*%[") then return false end
        local list, err = self.env.decode_json(value)
        if not list then self:log("warn", key, tostring(err)); return false end
        local rects, problem = policy.set_rectangles(self.policy, list)
        if not rects then self:log("warn", key, problem.code); return false end
        self.rectangles = rects
        self:save(); self:publish_local(); self:subscribe(self.env.now_ms())
        return true
    elseif key == "native_zone_set" then
        if type(value) ~= "string" or not value:match("^%s*{") then return false end
        local zone, err = self.env.decode_json(value)
        if type(zone) ~= "table" then self:log("warn", key, tostring(err)); return false end
        for name in pairs(zone) do
            if name ~= "zone_id" and name ~= "mask_hex" and name ~= "enabled" then return false end
        end
        return self:zone_command(6, zone)
    elseif key == "native_zone_remove" then return self:zone_command(8, value)
    elseif key == "spatial_learning" then
        local sequence = self:sequence()
        if sequence == nil then return false end
        return self:send(codec.encode_command(self:context(0xfc0a, 1), 3, nil, sequence), key)
    elseif key == "identify" then
        local sequence = self:sequence()
        if sequence == nil then return false end
        return self:send({peer = self.peer, profile = 0x0104, endpoint = 1, cluster = 3,
            sequence = sequence, command = 0, zcl = string.char(1, sequence, 0, 3, 0)}, key)
    elseif route.access ~= "RW" then return false end
    if route.decode_enum then
        local raw
        for number, label in pairs(route.decode_enum) do if label == value then raw = tonumber(number) end end
        if raw == nil then return false end
        value = raw
    end
    local sequence = self:sequence()
    if sequence == nil then return false end
    local tx, err = codec.encode_write(self:context(route.cluster, ep), route.attribute_id, value, sequence)
    if not tx then self:log("warn", key, err.code); return false end
    if not self:send(tx, key) then return false end
    self:read(route.cluster, route.attribute_id, ep)
    -- All sensor settings remain observed-only: no optimistic emit after send.
    return true
end

function M.new(peer, env, saved)
    local self = setmetatable({peer = peer, env = env, counter = 0, reporting_pending = {},
        actual = {}, zone_ids = {}, report_attempted = {}, by_key = {},
        reported = {}, tracking = false, rectangles = {}, observers = {},
        accounting = {sdkEnvelopeFallback = 0, sdkOpaqueBody = 0, familyRawArrayDecode = 0,
            sdkTypedArraySuccess = 0}}, Runtime)
    for _, route in ipairs(contract.routes) do
        self.by_key[route.key] = route
        if route.cluster and route.attribute_id then
            for _, ep in ipairs(route.endpoints) do
                local key = route.cluster .. ":" .. route.attribute_id .. ":" .. ep
                self.observers[key] = self.observers[key] or {}
                self.observers[key][#self.observers[key] + 1] = route
            end
        end
    end
    self.policy = assert(policy.new(peer))
    saved = saved or {}
    self.tracking = saved.tracking == true
    if type(saved.rectangles) == "table" then
        local accepted = policy.set_rectangles(self.policy, saved.rectangles)
        if accepted then self.rectangles = accepted else self:log("warn", "restore policy", "invalid rectangles") end
    end
    if type(saved.reported) == "table" then
        for ep, configured in pairs(saved.reported) do
            if type(ep) == "number" and ep >= 1 and ep <= 10 and configured == true then self.reported[ep] = true end
        end
    end
    return self
end

return M
