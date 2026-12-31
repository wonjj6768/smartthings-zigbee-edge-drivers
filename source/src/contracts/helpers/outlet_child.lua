-- Optional EDGE_CHILD device for a secondary outlet on a multi-outlet plug.
--
-- The parent keeps its component (and any routines that use it); the child
-- is a plain switch for that one outlet, which lets voice assistants
-- (Alexa, Google Home) list the outlet as its own device. Off by default:
-- the child is only created when the parent's boolean preference is on, and
-- removed again when it is turned off. While the preference is on, a child
-- deleted in the app comes back at the parent's next init: turn the
-- preference off to remove it.
--
-- Uses the dynamic_endpoint_children runtime hooks (allow_child_devices,
-- is_expected_child, create_child_devices, child_runtime_start,
-- child_refresh, child_switch_command).

local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local capabilities = require "st.capabilities"
local log = require "log"

local outlet_child = {}

local PROFILE = "plugs-outlet-child"
local PENDING_PREFIX = "_outlet_child_pending_"
local PENDING_SECONDS = 30
local DELETING_PREFIX = "_outlet_child_deleting_"
-- A delete the hub hasn't finished within this time is treated as failed.
local DELETE_WAIT_SECONDS = 60
local CHILD_ID_PREFIX = "_outlet_child_id_"
local CHECK_PREFIX = "_outlet_child_check_"
-- After a create, a delete or a preference change, keep checking until a
-- failed create or delete has been noticed and sent again.
local RECHECK_SECONDS = 10
local RECHECK_TRIES = 9
local CLUSTER_ON_OFF = 0x0006
local ATTR_ON_OFF = 0x0000

-- true or false as the user set it, nil when the hub didn't supply a value. A
-- missing value must not count as off: that would delete the user's device.
local function setting(device, preference)
  local preferences = device.preferences
  local value = type(preferences) == "table" and preferences[preference]
  if type(preferences) ~= "table" or type(value) ~= "boolean" then return nil end
  return value
end

local function only_main_switch(child)
  local components = child.profile and child.profile.components
  if type(components) ~= "table" or components.main == nil then return false end
  for id in pairs(components) do if id ~= "main" then return false end end
  return type(child.supports_capability_by_id) == "function" and
    child:supports_capability_by_id("switch", "main")
end

local function child_for(parent, component)
  if type(parent) ~= "table" or type(parent.get_child_by_parent_assigned_key) ~= "function" then
    return nil
  end
  local child = parent:get_child_by_parent_assigned_key(component)
  if child ~= nil then return child end
  -- The parent's own list of children can be behind: use the child that started.
  local field = CHILD_ID_PREFIX .. component
  local id = parent:get_field(field)
  if id == nil or type(parent.driver) ~= "table" then return nil end
  child = parent.driver:get_device_info(id)
  if child ~= nil and child.parent_assigned_child_key == component then return child end
  parent:set_field(field, nil, { persist = false })
  return nil
end

local function parent_of(child, component)
  if type(child) ~= "table" or child.parent_assigned_child_key ~= component or
      type(child.get_parent_device) ~= "function" then
    return nil
  end
  return child:get_parent_device()
end

local function mirror(parent, component, child)
  local value = parent:get_latest_state(component, capabilities.switch.ID, capabilities.switch.switch.NAME)
  if value == "on" then
    child:emit_event(capabilities.switch.switch.on())
  elseif value == "off" then
    child:emit_event(capabilities.switch.switch.off())
  end
end

-- spec = { component = "switch2", endpoint = 2, label = "Outlet 2",
--          preference = "outletChildDevices" }
function outlet_child.attach(definition, spec)
  local component, endpoint, preference = spec.component, spec.endpoint, spec.preference
  local switch_event = emit.switch()

  local function mirror_report(device, value, ...)
    local child = child_for(device, component)
    if child ~= nil and only_main_switch(child) then
      child:emit_event(switch_event(child, value, ...))
    end
  end

  -- Mirror the outlet's on/off reports onto the child as well as the parent.
  local wrapped = false
  for _, mapping in ipairs(definition.zcl_clusters) do
    if type(mapping) == "table" and mapping.cluster_id == CLUSTER_ON_OFF and
        mapping.attribute_id == ATTR_ON_OFF and mapping.component == component then
      local parent_emit = mapping.emit or switch_event
      mapping.emit = function(device, value, ...)
        if setting(device, preference) ~= false then
          -- A problem with the child must not lose the parent's own event.
          local ok, err = pcall(mirror_report, device, value, ...)
          if not ok then log.warn("outlet child: report not copied: " .. tostring(err)) end
        end
        return parent_emit(device, value, ...)
      end
      wrapped = true
    end
  end
  assert(wrapped, "outlet_child: no on/off mapping for component " .. tostring(component))

  local auxiliary = definition.auxiliary_profiles or {}
  auxiliary[#auxiliary + 1] = PROFILE
  definition.auxiliary_profiles = auxiliary
  definition.allow_child_devices = true
  -- A child that started before its parent is activated at the parent's init.
  definition.manual_child_keys = { component }

  -- Returns true while waiting on the hub: a create or a delete was just sent,
  -- or an earlier one hasn't finished.
  local function sync(driver, device, copy_state)
    if type(driver) ~= "table" then return false end
    local child = child_for(device, component)
    local deleting_field = DELETING_PREFIX .. component
    local deleting = device:get_field(deleting_field)
    local deleting_at = device:get_field(deleting_field .. "_at")
    local now = os.time()
    local wanted = setting(device, preference)
    if deleting ~= nil and (child == nil or type(deleting_at) ~= "number" or now < deleting_at or
        now - deleting_at >= DELETE_WAIT_SECONDS) then
      if child ~= nil then log.warn("outlet child: delete not finished, child kept or deleted again") end
      device:set_field(deleting_field, nil, { persist = false })
      device:set_field(deleting_field .. "_at", nil, { persist = false })
      deleting = nil
    end
    if wanted then
      if child ~= nil then
        if deleting ~= nil and child.id == deleting then return true end
        if copy_state then mirror(device, component, child) end
        return false
      end
      local field = PENDING_PREFIX .. component
      local last = device:get_field(field)
      -- A create is still in flight (even across an off/on): don't send another.
      if type(last) == "number" and now >= last and now - last < PENDING_SECONDS then return true end
      device:set_field(field, now, { persist = false })
      if type(last) == "number" then log.warn("outlet child: no child after the last create, trying again") end
      local ok, result, err = pcall(driver.try_create_device, driver, {
        type = "EDGE_CHILD",
        parent_device_id = device.id,
        parent_assigned_child_key = component,
        profile = PROFILE,
        label = string.format("%s %s", device.label or "Plug", spec.label),
        vendor_provided_label = spec.label,
      })
      if not ok or err ~= nil then
        log.warn("outlet child: create failed: " .. tostring(err or result))
      end
      return true
    elseif wanted == false then
      if child ~= nil and deleting == child.id then return true end
      if child ~= nil and type(driver.try_delete_device) == "function" then
        device:set_field(deleting_field, child.id, { persist = false })
        device:set_field(deleting_field .. "_at", now, { persist = false })
        local ok, result, err = pcall(driver.try_delete_device, driver, child.id)
        if not ok or err ~= nil then
          log.warn("outlet child: delete failed: " .. tostring(err or result))
        end
        return true
      end
    end
    return false
  end

  -- Checks at a fixed interval, whatever each check finds: a child rejected at
  -- its own init looks healthy until the hub has deleted it. A newer run
  -- replaces an older one.
  local function recheck(driver, device)
    if type(device.thread) ~= "table" or type(device.thread.call_with_delay) ~= "function" then
      return
    end
    local field = CHECK_PREFIX .. component
    local run = (device:get_field(field) or 0) + 1
    device:set_field(field, run, { persist = false })
    local function schedule(tries)
      device.thread:call_with_delay(RECHECK_SECONDS, function()
        if device:get_field(field) ~= run then return end
        sync(driver, device, false)
        if tries > 1 then schedule(tries - 1) end
      end, "outlet child recheck")
    end
    schedule(RECHECK_TRIES)
  end

  definition.create_child_devices = function(driver, device)
    if sync(driver, device, true) then recheck(driver, device) end
  end

  local previous_preferences_changed = definition.preferences_changed
  definition.preferences_changed = function(device, old_preferences, driver)
    if previous_preferences_changed ~= nil then
      previous_preferences_changed(device, old_preferences, driver)
    end
    local old = setting({ preferences = old_preferences }, preference)
    local wanted = setting(device, preference)
    if wanted ~= nil and wanted ~= old then
      sync(driver, device, true)
      recheck(driver, device)
    end
  end

  -- With the preference off, a late-arriving child is unexpected and removed.
  -- So is a second child for the same outlet (a create the hub ran twice).
  definition.is_expected_child = function(parent, child)
    if child.parent_assigned_child_key ~= component or not only_main_switch(child) or
        setting(parent, preference) == false then
      return false
    end
    local bound = child_for(parent, component)
    return bound == nil or bound.id == child.id or
      bound.id == parent:get_field(DELETING_PREFIX .. component)
  end

  definition.child_runtime_start = function(child, _, parent)
    if parent ~= nil and child.parent_assigned_child_key == component then
      parent:set_field(PENDING_PREFIX .. component, nil)
      parent:set_field(CHILD_ID_PREFIX .. component, child.id, { persist = false })
      mirror(parent, component, child)
    end
  end

  definition.child_refresh = function(child)
    local parent = parent_of(child, component)
    if parent == nil then return false end
    zcl.read_attribute(parent, CLUSTER_ON_OFF, ATTR_ON_OFF, endpoint)
    return true
  end

  -- Send the command to the parent's outlet; the plug's report updates both.
  -- Like the parent's own switch path, turning on starts a power-poll burst.
  definition.child_switch_command = function(child, command, on)
    local parent = parent_of(child, component)
    if parent == nil or type(command) ~= "table" or command.component ~= "main" or
        type(on) ~= "boolean" then
      return false
    end
    local handled = zcl.send_named_command(parent, definition.zcl_clusters, "switch", on, {
      component_id = component,
      zcl_clusters = definition.zcl_clusters,
    })
    if handled and on and type(zcl.begin_power_poll_burst) == "function" then
      zcl.begin_power_poll_burst(parent, definition.zcl_clusters)
    end
    return handled
  end

  return definition
end

return outlet_child
