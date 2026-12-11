-- Local software rectangle policy, separate from all native sensor settings.
-- Caller owns one state object per peer, persistence and capability presentation.
local M = {}
local keys = {x_min = true, x_max = true, y_min = true, y_max = true}

local function finite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function dense(value)
    if type(value) ~= "table" then return false end
    local n = #value
    for k in pairs(value) do
        if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or k > n then return false end
    end
    for i = 1, n do if value[i] == nil then return false end end
    return true
end

function M.validate_rectangles(rectangles)
    if not dense(rectangles) then return nil, {code = "rectangles_array"} end
    local copy = {}
    for i, rect in ipairs(rectangles) do
        if type(rect) ~= "table" then return nil, {code = "rectangle", index = i} end
        for key in pairs(rect) do
            if not keys[key] then return nil, {code = "rectangle_key", index = i} end
        end
        for key in pairs(keys) do
            if not finite(rect[key]) then return nil, {code = "rectangle_finite", index = i, key = key} end
        end
        if rect.x_min >= rect.x_max or rect.y_min >= rect.y_max then
            return nil, {code = "rectangle_order", index = i}
        end
        copy[i] = {x_min = rect.x_min, x_max = rect.x_max, y_min = rect.y_min, y_max = rect.y_max}
    end
    return copy
end

function M.new(peer)
    if type(peer) ~= "string" or peer == "" then return nil, {code = "peer"} end
    return {peer = peer, rectangles = {}, revision = 0}
end

function M.set_rectangles(state, rectangles)
    local copy, err = M.validate_rectangles(rectangles)
    if not copy then return nil, err end
    state.rectangles, state.revision, state.last_zones = copy, state.revision + 1, nil
    -- The parent persists this local configuration; it sends no Zigbee write.
    return copy
end

function M.evaluate(state, decoded)
    if type(decoded) ~= "table" or decoded.kind ~= "targets" or decoded.endpoint ~= 1
        or decoded.cluster ~= 0xfc0c or decoded.peer ~= state.peer then return nil, {code = "target_route"} end
    local zones, changed = {}, state.last_zones == nil
    for i, rect in ipairs(state.rectangles) do
        local count = 0
        for _, target in ipairs(decoded.targets) do
            if target.x >= rect.x_min and target.x < rect.x_max
                and target.y >= rect.y_min and target.y < rect.y_max then count = count + 1 end
        end
        zones[i] = {occupancy = count > 0, count = count}
        if not state.last_zones or not state.last_zones[i] or state.last_zones[i].count ~= count then changed = true end
    end
    state.last_zones = zones
    return {zones = zones, changed = changed, partial = decoded.partial, revision = state.revision}
end

function M.publish_targets(state, decoded, now_ms)
    if type(decoded) ~= "table" or decoded.kind ~= "targets" or decoded.endpoint ~= 1
        or decoded.cluster ~= 0xfc0c or decoded.peer ~= state.peer then return nil, {code = "target_route"} end
    if not finite(now_ms) then return nil, {code = "clock"} end
    local count, previous = #decoded.targets, state.last_targets
    if previous and previous.count == count and now_ms >= previous.time and now_ms - previous.time < 1000 then
        return false
    end
    state.last_targets = {count = count, time = now_ms}
    return true
end

return M
