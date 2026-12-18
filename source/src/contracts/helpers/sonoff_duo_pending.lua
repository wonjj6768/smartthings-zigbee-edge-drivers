-- Persistent LOCAL input fields for a later atomic command. Never device state.
local codec = require "contracts.helpers.sonoff_duo_codec"
local log = require "log"
local M = {}

local function valid(item, value)
  if item.values then
    for _, allowed in ipairs(item.values) do if value == allowed then return true end end
    return false
  end
  return type(value) == "number" and value == value and value >= item.minimum and
    value <= item.maximum and (value-item.minimum) % item.step == 0
end

local function field_key(item)
  return "__sonoff_duo_local_pending_v1:" .. item.id
end

-- Only validated, explicitly stored local scalars enter the snapshot. No device
-- report, schema minimum, remembered physical value or default fills missing fields.
local function snapshot(device, group)
  local value = group.kind == "sequence" and {steps={{},{},{},{}}} or {}
  for _, item in ipairs(group.items) do
    local stored = device:get_field(field_key(item))
    if not valid(item, stored) then return nil, item.id end
    local target = item.step_index and value.steps[item.step_index] or value
    if item.boolean then stored = stored == "enabled" end
    target[item.field] = stored
  end
  return value
end

function M.attach(groups, register, publish, send_inching, send_sequence)
  for _, candidate in ipairs(groups or {}) do
    local group = candidate
    for _, candidate_item in ipairs(group.items) do
      local item = candidate_item
      register({id=item.id,component=group.component,command="setPending",argument="pending",
        mapping=item.mapping},function(device, value)
        if not valid(item,value) then return false end
        device:set_field(field_key(item),value,{persist=true})
        publish(device,group.component,item.id,"pending",value,item.unit)
        log.info(item.id .. " saved LOCAL pending value; no Zigbee transmission")
        return true
      end)
    end
    register({id=group.apply_id,component=group.component,command="apply",
      mapping=group.apply_mapping},function(device)
      local value, missing = snapshot(device,group)
      if not value then
        log.warn(group.apply_id .. " incomplete local pending configuration: " .. missing)
        return false
      end
      -- These codecs validate the whole snapshot before either sender queues TX.
      if group.kind == "inching" then
        if not codec.inching(value,group.endpoint) then return false end
        return send_inching(device,value,group.endpoint)
      end
      if not codec.sequence_array_record(value,group.sequence) then return false end
      return send_sequence(device,value,group.sequence)
    end)
  end
end

function M.restore(device, groups, publish)
  for _, group in ipairs(groups or {}) do
    for _, item in ipairs(group.items) do
      local value = device:get_field(field_key(item))
      if valid(item,value) then publish(device,group.component,item.id,"pending",value,item.unit) end
    end
  end
end

return M
