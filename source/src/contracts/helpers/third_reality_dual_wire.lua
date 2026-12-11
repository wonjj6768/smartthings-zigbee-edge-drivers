local codec = require "contracts.helpers.third_reality_dual_codec"
local zcl = require "protocol.zcl"
local data_types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local log = require "log"
local helper = {}

function helper.sender(device, mapping, value)
  local meta = zcl.mapping_meta(mapping, false)
  local encoded = meta.to_device and meta.to_device(value) or nil
  if encoded == nil then
    log.warn(string.format("Third Reality Dual %s EP%d rejected %s", meta.name, meta.endpoint, tostring(value)))
    return false
  end
  local request
  if meta.mfg_code ~= nil then
    request = cluster_base.write_manufacturer_specific_attribute(
      device, meta.cluster_id, meta.attribute_id, meta.mfg_code, meta.data_type, encoded)
  else
    request = cluster_base.write_attribute(device, data_types.ClusterId(meta.cluster_id),
      data_types.AttributeId(meta.attribute_id), meta.data_type(encoded))
  end
  device:send(request:to_endpoint(meta.endpoint))
  zcl.read_mapping(device, mapping)
  log.info(string.format("Third Reality Dual %s EP%d=%s; awaiting device readback",
    meta.name, meta.endpoint, tostring(value)))
  return true
end

function helper.setting(spec)
  local mapping = zcl.cluster_attribute(spec.cluster, spec.attribute, {
    name = spec.name, endpoint = spec.endpoint, component = spec.component,
    data_type = spec.datatype, mfg_code = spec.manufacturer, emit = spec.emit,
    read_on_configure = true, suppress_optimistic_state = true, sender = helper.sender,
  })
  if spec.lookup then
    mapping.from_device = function(value) return codec.enum_from_raw(value, spec.lookup) end
    mapping.to_device = function(value) return codec.enum_to_raw(value, spec.lookup) end
  else
    mapping.from_device = function(value)
      return codec.integer(value, spec.state_minimum or spec.minimum, spec.state_maximum or spec.maximum)
    end
    mapping.to_device = function(value) return codec.integer(value, spec.minimum, spec.maximum) end
  end
  return mapping
end

function helper.guard_mapping(mapping)
  local meta = zcl.mapping_meta(mapping, false)
  local convert = meta.from_device
  mapping.from_device = function(value, device, context, current)
    if context and context.zb_rx then
      local actual_type = type(context.typed_value) == "table" and context.typed_value.ID or nil
      local status
      -- SDK scalar validation can replace a typed value's metatable. The original carrier type is authoritative.
      for _, record in ipairs(context.zb_rx.body.zcl_body.attr_records or {}) do
        if record.attr_id.value == meta.attribute_id then
          actual_type = record.data_type and record.data_type.value or actual_type
          status = record.status and record.status.value
          break
        end
      end
      if not codec.accept_rx(meta.data_type.ID, meta.mfg_code, actual_type, context.mfg_code, status) then return nil end
      if context.endpoint ~= nil and context.endpoint ~= meta.endpoint then return nil end
    end
    if convert then return convert(value, device, context, current) end
    return value
  end
  return mapping
end

return helper
