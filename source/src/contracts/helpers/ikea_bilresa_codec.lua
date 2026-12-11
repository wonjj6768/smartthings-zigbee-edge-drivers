-- Independent pinned family contract; validation evidence is kept in analysis.
local M = {}
local declared = {
    ["09B9"] = {on=true, off=true, on_double=true, off_double=true,
        brightness_move_up=true, brightness_move_down=true, brightness_stop=true},
    ["09BA"] = {on=true, off=true, on_double=true, off_double=true, brightness_move_to_level=true},
}

function M.integer(v, low, high)
    return type(v)=="number" and v==v and v%1==0 and v>=low and v<=high
end

function M.identity(manufacturer, model)
    return manufacturer=="IKEA of Sweden" and declared[model]~=nil
end

function M.identify_payload(seconds)
    if M.integer(seconds,1,30) then return string.pack("<I2",seconds) end
end

local function payload_size(payload, base, options_allowed)
    return #payload==base or options_allowed and #payload==base+2
end

local function command(cluster, id, p)
    if cluster==6 then
        local name=({[0]="off",[1]="on",[2]="toggle",[0x40]="off"})[id]
        if name and #p==(id==0x40 and 2 or 0) then return {action=name} end
    elseif cluster==8 then
        local options=id<4
        if (id==0 or id==4) and payload_size(p,3,options) then
            return {action="brightness_move_to_level",level=p:byte(1),transition=string.unpack("<I2",p,2)/10}
        elseif (id==1 or id==5) and payload_size(p,2,options) and p:byte(1)<=1 then
            return {action=p:byte(1)==1 and "brightness_move_down" or "brightness_move_up",rate=p:byte(2)}
        elseif (id==2 or id==6) and payload_size(p,4,options) and p:byte(1)<=1 then
            return {action=p:byte(1)==1 and "brightness_step_down" or "brightness_step_up",
                step=p:byte(2),transition=string.unpack("<I2",p,3)/10}
        elseif (id==3 or id==7) and payload_size(p,0,options) then
            return {action="brightness_stop"}
        end
    elseif cluster==5 and id==7 and #p==4 then
        local value,value2=string.unpack("<I2I2",p)
        -- Deliberately preserve upstream's else branch for every value except 257.
        return {action=value==257 and "off_double" or "on_double",scene_value=value,scene_value_two=value2}
    end
end

local fixed_width = {[0x10]=1,[0x18]=1,[0x19]=2,[0x1b]=4,[0x20]=1,[0x21]=2,
    [0x23]=4,[0x28]=1,[0x29]=2,[0x2b]=4,[0x30]=1,[0x31]=2,[0x39]=4}

local function attributes(payload, is_read)
    local i, result=1,{}
    while i<=#payload do
        if i+1>#payload then return nil,"truncated attribute id" end
        local attr=string.unpack("<I2",payload,i); i=i+2
        local success=true
        if is_read then
            if i>#payload then return nil,"missing read status" end
            success=payload:byte(i)==0; i=i+1
        end
        if success then
            if i>#payload then return nil,"missing attribute datatype" end
            local dtype=payload:byte(i); i=i+1
            local size=fixed_width[dtype]
            if not size or i+size-1>#payload then return nil,"unsupported or truncated attribute" end
            local raw=payload:byte(i)
            if dtype==0x20 then
                if attr==0x21 and raw<=200 then result[#result+1]={kind="battery",value=raw/2} end
                if attr==0x20 and raw<255 then result[#result+1]={kind="voltage",value=raw/10} end
            end
            i=i+size
        end
    end
    return result
end

function M.decode(meta, bytes)
    if not M.identity(meta.manufacturer,meta.model) or meta.peer~=meta.expected_peer
        or meta.endpoint~=1 or meta.profile~=0x0104 then return nil,"identity/peer/endpoint/profile" end
    if type(bytes)~="string" or #bytes<3 then return nil,"short ZCL header" end
    local flags,seq,id=bytes:byte(1,3)
    if flags&0xe4~=0 then return nil,"manufacturer/reserved frame bits" end
    local frame_type, direction=flags&3,(flags>>3)&1
    local p=bytes:sub(4)
    if frame_type==1 and direction==0 then
        local event=command(meta.cluster,id,p)
        if not event then return nil,"unsupported command/payload" end
        event.kind,event.sequence,event.endpoint="action",seq,1
        event.declared=declared[meta.model][event.action]==true
        if meta.cluster~=5 and M.integer(meta.group,1,0xfff7) then event.group=meta.group end
        return {event}
    elseif frame_type==0 and direction==1 and meta.cluster==1 and (id==0x0a or id==1) then
        return attributes(p,id==1)
    end
    return nil,"unhandled frame"
end

-- Exactly the pinned duplicate policy: endpoint + TSN, expiry 10s, last five entries.
-- Never persist monotonic timestamps; driver restart begins a new transport session.
function M.accept(state, event, now)
    if event.kind~="action" then return true end
    local entries,oldest,expiry={},nil,math.huge
    for _,entry in ipairs(state.transactions or {}) do
        if entry[1]==event.sequence and entry[2]>now then return false end
        if entry[2]>now then
            entries[#entries+1]=entry
            if entry[2]<expiry then oldest,expiry=#entries,entry[2] end
        end
    end
    if #entries>4 then table.remove(entries,oldest) end
    entries[#entries+1]={event.sequence,now+10}
    state.transactions=entries
    return true
end

-- Relative CONTROL percentage, never an angle. First observation only sets baseline.
-- Quantize absolute control percentages before subtraction to meet integer knob schema.
function M.knob_delta(state, event)
    if event.action~="brightness_move_to_level" or not M.integer(event.level,0,254) then return nil end
    local current=math.floor(event.level*100/254+0.5)
    local previous=state.level_percent
    state.level_percent=current
    if previous~=nil and current~=previous then return current-previous end
end

M.commands = {{6,0},{6,1},{6,2},{6,0x40},{8,0},{8,1},{8,2},{8,3},
    {8,4},{8,5},{8,6},{8,7},{5,7}}
return M
