-- W600 wire contract, ZHC 3602110c7ac87dcf74a3b5091403547c3434f935 lib/lumi.ts.
local M = {}
M.presets = {"home", "away", "sleep", "vacation", "wind_down"}
M.preset_ids = {home=1, away=2, sleep=3, vacation=5, wind_down=6}
M.preset_names = {[1]="home", [2]="away", [3]="sleep", [5]="vacation", [6]="wind_down", [255]="none"}
function M.preset_id(value) return M.preset_ids[value] end
function M.preset_name(value) return M.preset_names[value] end
M.days = {"sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"}
M.external_ieee = string.char(0, 0x15, 0x8d, 0, 1, 0x9d, 0x1b, 0x98)
M.channels = {
    temperature = {slot=0x14, marker=string.char(0, 1, 0, 0x55),
        descriptor=string.char(0x15,0x0a,1,0,0,1,6,0xe6,0xb8,0xa9,0xe5,0xba,0xa6,0,0,0,0,0,1,1,7,0x65)},
    availability = {slot=0x17, marker=string.char(8, 0, 7, 0xfd),
        descriptor=string.char(0x15,0x0a,1,9,0xe8,0xae,0xbe,0xe5,0xa4,0x87,0xe5,0x9c,0xa8,0,0,0,0,0,1,1,3,0x65)},
}

function M.number(value, minimum, maximum, step)
    if type(value) ~= "number" or value ~= value or value < minimum or value > maximum then return end
    if step and math.abs(value / step - math.floor(value / step + 0.5)) > 0.000001 then return end
    return value
end

function M.heartbeat(value)
    if type(value) ~= "string" then return end
    local result, position = {}, 1
    while position + 1 <= #value do
        local key, kind = value:byte(position, position + 1)
        position = position + 2
        local format, size
        if kind == 0x10 or kind == 0x20 or kind == 0x30 then format, size = "B", 1
        elseif kind == 0x28 then format, size = "b", 1
        elseif kind == 0x21 then format, size = "<I2", 2
        elseif kind == 0x29 then format, size = "<i2", 2
        elseif kind == 0x23 then format, size = "<I4", 4
        elseif kind == 0x2b then format, size = "<i4", 4
        elseif kind == 0x41 or kind == 0x42 then
            if position > #value then break end
            size = value:byte(position)
            position = position + 1
            if position + size - 1 > #value then break end
            result[key] = value:sub(position, position + size - 1)
        else break end
        if format then
            if position + size - 1 > #value then break end
            result[key] = string.unpack(format, value, position)
        end
        position = position + size
    end
    return result
end

function M.heartbeat_alerts(value)
    if type(value) ~= "string" or #value < 8 then return end
    local status = value:byte(5)
    if status == 0 then return false, false end
    if status == 0x0d or status == 0x0e then return false, true end
    if status == 0x10 then return true, nil end
end

function M.decode_presets(value)
    if type(value) ~= "string" or #value < 1 then return end
    local result = {}
    for index = 0, value:byte(1) - 1 do
        local offset = 2 + index * 5
        if offset + 4 > #value then break end
        local name = M.preset_names[value:byte(offset)]
        if name and name ~= "none" then result[name] = string.unpack("<I2", value, offset + 3) end
    end
    return next(result) and result or nil
end

function M.encode_presets(values)
    local result = {string.char(5)}
    for _, name in ipairs(M.presets) do
        local value = values[name]
        if not M.number(value, 500, 3000, 50) then return nil, "Read all five preset temperatures first" end
        result[#result + 1] = string.pack("<BBBI2", M.preset_ids[name], 0, 0, value)
    end
    return table.concat(result)
end

function M.parse_day(value)
    if type(value) ~= "string" then return nil, "Schedule must be text" end
    local compact = value:gsub("%s", "")
    if compact == "" then return {}, "" end
    if compact:sub(-1) == "," or compact:sub(1, 1) == "," or compact:find(",,", 1, true) then
        return nil, "Empty schedule entry"
    end
    local records, seen = {}, {}
    for token in compact:gmatch("[^,]+") do
        local hour, minute, preset = token:match("^(%d%d?):(%d%d)/(.+)$")
        hour, minute = tonumber(hour), tonumber(minute)
        preset = preset and preset:lower():gsub("%-+", "_") or nil
        if not hour or hour > 23 or not minute or minute > 59 or not M.preset_ids[preset] then
            return nil, "Use HH:MM/home, away, sleep, vacation or wind_down"
        end
        local time = hour * 60 + minute
        if seen[time] then return nil, "Duplicate schedule time" end
        seen[time] = true
        records[#records + 1] = {minutes=time, preset=preset}
    end
    table.sort(records, function(a, b) return a.minutes < b.minutes end)
    local normalized = {}
    for _, record in ipairs(records) do
        normalized[#normalized + 1] = string.format("%02d:%02d/%s",
            math.floor(record.minutes / 60), record.minutes % 60, record.preset)
    end
    return records, table.concat(normalized, ", ")
end

function M.week(draft)
    local records, normalized = {}, {}
    for index, day in ipairs(M.days) do
        local transitions, text = M.parse_day(draft[day] or "")
        if not transitions then return nil, day .. ": " .. text end
        normalized[day] = text
        for _, transition in ipairs(transitions) do
            records[#records + 1] = {mask=1 << (index - 1), minutes=transition.minutes,
                preset=M.preset_ids[transition.preset]}
        end
    end
    if #records > 255 then return nil, "Weekly schedule has more than 255 records" end
    return records, normalized
end

local crc_table = {}
for index = 0, 255 do
    local value = index
    for _ = 1, 8 do value = ((value & 1) == 1) and ((value >> 1) ~ 0xedb88320) or (value >> 1) end
    crc_table[index] = value
end

function M.crc32(value)
    local crc = 0xffffffff
    for index = 1, #value do crc = crc_table[(crc ~ value:byte(index)) & 255] ~ (crc >> 8) end
    return (crc ~ 0xffffffff) & 0xffffffff
end

function M.image(records)
    if #records > 255 then return nil, "Weekly schedule has more than 255 records" end
    local parts = {"SCH2", string.char(#records)}
    for _, record in ipairs(records) do
        parts[#parts + 1] = string.pack("<BI2BB", record.mask, record.minutes, 1, record.preset) .. string.rep("\0", 7)
    end
    local sch2 = table.concat(parts)
    local sub = string.pack("<I4I4", 0x014f, #sch2 + 21) .. string.rep("\0", 14)
        .. string.char(1, 4, 1) .. string.rep("\0", 9) .. string.char(4) .. sch2
    sub = sub:sub(1, 10) .. string.pack("<I4", M.crc32(sub)) .. sub:sub(15)
    local size = 56 + 6 + #sub
    local name = "ROUTERX-ENCRYPTEDO00"
    local header = string.pack("<I4I2I2I2I2I2I4I2", 0x0beef11e, 0x0100, 56, 0, 0x115f, 0x1400, 0x100, 2)
        .. name .. string.rep("\0", 32 - #name) .. string.pack("<I4", size)
    return header .. string.pack("<I2I4", 0xf006, #sub) .. sub
end

function M.ieee(value)
    if type(value) ~= "string" then return end
    value = value:gsub("^0[xX]", ""):gsub(":", "")
    if #value ~= 16 or value:find("[^%x]") then return end
    return (value:gsub("..", function(pair) return string.char(tonumber(pair, 16)) end))
end

function M.sensor_payload(counter, action, payload)
    local header = string.char(0xaa, 0x71, #payload + 3, 0x44, counter)
    local sum = 0
    for index = 1, #header do sum = sum + header:byte(index) end
    return header .. string.char((512 - sum) & 255, action, 0x41, #payload) .. payload
end

function M.binding(counter, channel, device_ieee, timestamp, unbind)
    local spec = M.channels[channel]
    local body = string.pack(">I4B", timestamp, spec.slot) .. device_ieee
        .. (unbind and string.rep("\0", 12) or (M.external_ieee .. spec.marker .. spec.descriptor))
    return M.sensor_payload(counter, unbind and 4 or 2, body)
end

function M.sample(counter, channel, temperature)
    local value = channel == "temperature" and string.pack(">f", temperature) or string.pack(">I4", 1)
    return M.sensor_payload(counter, 5, M.external_ieee .. M.channels[channel].marker .. value)
end

function M.request_channel(value)
    if type(value) ~= "string" or #value ~= 21 then return end
    local a,b,c,d,_,_,action,kind,length = value:byte(1,9)
    if a ~= 0xaa or b ~= 0x71 or c ~= 15 or d ~= 0x84 or action ~= 6 or kind ~= 0x41
        or (length ~= 12 and length ~= 15) or value:sub(10,17) ~= M.external_ieee then return end
    local checksum = 0
    for index = 1, 6 do checksum = checksum + value:byte(index) end
    if checksum % 256 ~= 0 then return end
    for channel, spec in pairs(M.channels) do if value:sub(18) == spec.marker then return channel end end
end

return M
