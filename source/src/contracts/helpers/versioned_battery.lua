local zcl = require "protocol.zcl"
local data_types = require "st.zigbee.data_types"

local helper = {}

-- These exact firmware families changed from whole-percent to ZCL half-percent.
-- Preserve the raw report so a late Basic response can correct the same sample.
function helper.apply(definition, family)
  local battery_emit
  local version_field = "__" .. family .. "_battery_version"
  local raw_field = "__" .. family .. "_battery_raw"
  local function old_firmware(version, device)
    if family == "thirdreality_3rms" then return type(version) == "number" and version < 24 end
    if type(version) ~= "string" then return false end
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)
    if major == nil then return false end
    if device:get_model() == "TREDANSEN block-out cellul blind" then
      return major < 24 or major == 24 and (minor < 4 or minor == 4 and patch < 13)
    end
    return major < 2 or major == 2 and minor < 4
  end
  local function percent(raw, device)
    if type(raw) ~= "number" or raw < 0 or raw > 200 then return nil end
    return math.min(100, raw / (old_firmware(device:get_field(version_field), device) and 1 or 2))
  end
  for _, mapping in ipairs(definition.zcl_clusters) do
    if mapping.cluster_id == 1 and mapping.attribute_id == 0x21 then
      battery_emit = mapping.emit
      mapping.scale = 1
      mapping.from_device = function(raw, device)
        if type(raw) ~= "number" or raw < 0 or raw > 200 then return nil end
        device:set_field(raw_field, raw, { persist = true })
        return percent(raw, device)
      end
    end
  end
  local version_options = {
      name = family .. "_battery_version", read_only = true, read_on_configure = true,
      data_type = family == "thirdreality_3rms" and data_types.Uint8 or data_types.CharString,
      from_device = function(version, device)
        if family == "thirdreality_3rms" and type(version) ~= "number" then return nil end
        if family ~= "thirdreality_3rms" and (type(version) ~= "string" or not version:match("^%d+%.%d+%.%d+$")) then return nil end
        device:set_field(version_field, version, { persist = true })
        return percent(device:get_field(raw_field), device)
      end,
    }
  version_options.emit = function(device, value, context, mapping) return battery_emit(device, value, context, mapping) end
  definition.zcl_clusters[#definition.zcl_clusters + 1] = zcl.cluster_attribute(0,
    family == "thirdreality_3rms" and 1 or 0x4000, version_options)
end

return helper
