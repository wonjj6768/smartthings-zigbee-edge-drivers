-- generated.package_registry가 manifest 순서대로 모든 package registration을 제공합니다.

local registrations = require "generated.package_registry"

local registry = {}
local fingerprint_index = nil

local function copy_entry_without_fingerprints(entry)
  local copied = {}
  if type(entry) ~= "table" then
    return copied
  end

  for key, value in pairs(entry) do
    if key ~= "fingerprints" then
      copied[key] = value
    end
  end

  return copied
end

local function build_index()
  if fingerprint_index then
    return fingerprint_index
  end

  fingerprint_index = {}

  for _, entry in ipairs(registrations) do
    for _, fp in ipairs(entry.fingerprints) do
      local manufacturer = fp.manufacturer
      local model = fp.model

      if model ~= nil and manufacturer ~= nil then
        fingerprint_index[manufacturer] = fingerprint_index[manufacturer] or {}
        fingerprint_index[manufacturer][model] = copy_entry_without_fingerprints(entry)
      end
    end
  end

  return fingerprint_index
end

function registry.find(manufacturer, model, device)
  local index = build_index()
  local by_manufacturer = index[manufacturer]
  if by_manufacturer and by_manufacturer[model] then
    local definition = by_manufacturer[model]
    if device and type(device.supports_server_cluster) == "function" then
      for _, variant in ipairs(definition.device_variants or {}) do
        if variant.manufacturer == manufacturer and variant.model == model then
          local matches = true
          for _, cluster in ipairs(variant.server_clusters or {}) do
            if not device:supports_server_cluster(cluster, variant.endpoint) then matches = false end
          end
          for _, cluster in ipairs(variant.absent_server_clusters or {}) do
            if device:supports_server_cluster(cluster, variant.endpoint) then matches = false end
          end
          if matches then return variant.definition end
        end
      end
    end
    return definition
  end

  return nil
end

function registry.all()
  return build_index()
end

return registry
