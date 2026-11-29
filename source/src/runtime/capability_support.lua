local TYPE_TABLE = "table"
local capability_support = {}

function capability_support.is_callable(value)
  if type(value) == "function" then
    return true
  end

  if type(value) ~= TYPE_TABLE then
    return false
  end

  local metatable = getmetatable(value)
  return type(metatable) == TYPE_TABLE and type(metatable.__call) == "function"
end

local function profile_components(device)
  if type(device) ~= TYPE_TABLE then
    return nil
  end

  local profile = device.profile
  if type(profile) ~= TYPE_TABLE and type(device.st_store) == TYPE_TABLE then
    profile = device.st_store.profile
  end

  return type(profile) == TYPE_TABLE and profile.components or nil
end

local function component_has_capability(component, capability_id)
  local declared = type(component) == TYPE_TABLE and component.capabilities or nil
  if type(declared) ~= TYPE_TABLE then
    return false
  end

  if declared[capability_id] ~= nil then
    return true
  end

  for _, capability in pairs(declared) do
    if type(capability) == TYPE_TABLE and capability.id == capability_id then
      return true
    end
  end

  return false
end

function capability_support.supports(device, capability_id, component_id)
  if type(device) ~= TYPE_TABLE or type(capability_id) ~= "string" or capability_id == "" then
    return false
  end

  component_id = component_id or "main"
  if type(device.supports_capability_by_id) == "function" then
    return device:supports_capability_by_id(capability_id, component_id)
  end

  local components = profile_components(device)
  local component = type(components) == TYPE_TABLE and components[component_id] or nil
  return component_has_capability(component, capability_id)
end

return capability_support
