local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local data_types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local log = require "log"

local definitions, register = family.definition_registry()
local MANUFACTURER_CODE = 0x1407
local PREFIX = "third_reality_gen3_"

local function send_setting(device, mapping, value)
  local meta = zcl.mapping_meta(mapping, false)
  local encoded = value
  if meta.to_device ~= nil then encoded = meta.to_device(value) end
  if encoded == nil then return false end
  local request
  if meta.mfg_code ~= nil then
    request = cluster_base.write_manufacturer_specific_attribute(
      device, meta.cluster_id, meta.attribute_id, meta.mfg_code, meta.data_type, encoded)
  else
    request = cluster_base.write_attribute(
      device, data_types.ClusterId(meta.cluster_id), data_types.AttributeId(meta.attribute_id), meta.data_type(encoded))
  end
  device:send(request:to_endpoint(1))
  zcl.read_mapping(device, mapping)
  log.info(string.format("ThirdReality Gen3 %s=%s; awaiting device readback", meta.name, tostring(value)))
  return true
end

local function enum_setting(suffix, attribute, cluster, attribute_id, data_type, lookup, manufacturer_code)
  local reverse = {}
  for label, raw in pairs(lookup) do reverse[raw] = label end
  return zcl.cluster_attribute(cluster, attribute_id, {
    name = PREFIX .. suffix,
    endpoint = 1,
    data_type = data_type,
    mfg_code = manufacturer_code,
    emit = emit[attribute](),
    read_on_configure = true,
    suppress_optimistic_state = true,
    sender = send_setting,
    from_device = function(value) return reverse[value] end,
    to_device = function(value) return lookup[value] end,
  })
end

local function numeric_setting(suffix, attribute, cluster, attribute_id, data_type, minimum, maximum)
  local function valid(value)
    return type(value) == "number" and value % 1 == 0 and value >= minimum and value <= maximum
  end
  return zcl.cluster_attribute(cluster, attribute_id, {
    name = PREFIX .. suffix,
    endpoint = 1,
    data_type = data_type,
    mfg_code = MANUFACTURER_CODE,
    emit = emit[attribute](),
    read_on_configure = true,
    suppress_optimistic_state = true,
    sender = send_setting,
    from_device = function(value) if valid(value) then return value end end,
    to_device = function(value) if valid(value) then return value end end,
  })
end

local clusters = {
  zcl.switch({
    endpoint = 1, data_type = data_types.Boolean,
    minimum_interval = 0, maximum_interval = 65000, reportable_change = 1,
    read_on_configure = true, suppress_optimistic_state = true,
  }),
  zcl.power({
    endpoint = 1, scale = 1, use_reported_unity_scaler = true, poll_interval = 0,
    minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = 5,
    read_on_configure = true,
  }),
  zcl.current({
    endpoint = 1, scale = 1, use_reported_unity_scaler = true, poll_interval = 0,
    minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = 0.05,
    read_on_configure = true,
  }),
  zcl.voltage({
    endpoint = 1, scale = 1, use_reported_unity_scaler = true, poll_interval = 0,
    minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = 5,
    read_on_configure = true,
  }),
  zcl.energy({
    endpoint = 1, scale = 1, use_reported_unity_scaler = true, poll_interval = 0,
    minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = 0.1,
    read_on_configure = true,
  }),
  zcl.cluster_attribute(0x0B04, 0x0300, {
    name = PREFIX .. "ac_frequency", endpoint = 1, data_type = data_types.Uint16,
    metering_kind = "frequency", scale = 1, use_reported_unity_scaler = true,
    read_only = true, read_on_configure = true,
    minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = 1,
    emit = emit.thirdPlugGen3Frequency(),
  }),
  zcl.cluster_attribute(0x0B04, 0x0510, {
    name = PREFIX .. "power_factor", endpoint = 1, data_type = data_types.Int8,
    read_only = true, read_on_configure = true,
    minimum_interval = 10, maximum_interval = 65000, reportable_change = 10,
    from_device = function(value) if value >= -100 and value <= 100 then return value end end,
    emit = emit.thirdPlugGen3PowerFactor(),
  }),
  enum_setting("power_on_behavior", "thirdPlugGen3PowerOnBehavior", 0x0006, 0x4003, data_types.Enum8,
    { off = 0, on = 1, toggle = 2, previous = 255 }),
  numeric_setting("led_brightness", "thirdPlugGen3LedBrightness", 0x0000, 0xFF01, data_types.Uint8, 0, 100),
  enum_setting("reset_total_energy", "thirdPlugGen3EnergyReset", 0xFF03, 0x0000, data_types.Uint8,
    { Reset = 1 }, MANUFACTURER_CODE),
  enum_setting("metering_only_mode", "thirdPlugGen3MeteringOnlyMode", 0xFF03, 0x0050, data_types.Uint8,
    { off = 0, on = 1 }, MANUFACTURER_CODE),
  enum_setting("overload_protection", "thirdPlugGen3OverloadProtection", 0xFF03, 0x0060, data_types.Uint8,
    { off = 0, on = 1 }, MANUFACTURER_CODE),
  numeric_setting("countdown_to_turn_off", "thirdPlugGen3CountdownOff", 0xFF03, 0x0001, data_types.Uint16, 0, 65535),
  numeric_setting("countdown_to_turn_on", "thirdPlugGen3CountdownOn", 0xFF03, 0x0002, data_types.Uint16, 0, 65535),
  numeric_setting("power_rise_threshold", "thirdPlugGen3PowerRiseThreshold", 0xFF03, 0x0040, data_types.Uint16, 1, 3200),
  numeric_setting("power_drop_threshold", "thirdPlugGen3PowerDropThreshold", 0xFF03, 0x0041, data_types.Uint16, 1, 3200),
}

for _, mapping in ipairs(clusters) do
  local meta = zcl.mapping_meta(mapping, false)
  local convert = meta.from_device
  mapping.from_device = function(value, device, context, current)
    if context and context.zb_rx then
      local typed = context.typed_value
      local wire_type = type(typed) == "table" and typed.ID or nil
      for _, record in ipairs(context.zb_rx.body.zcl_body.attr_records or {}) do
        if record.attr_id.value == meta.attribute_id then
          wire_type = record.data_type and record.data_type.value or wire_type
          break
        end
      end
      if wire_type ~= meta.data_type.ID or context.mfg_code ~= meta.mfg_code then
        return nil
      end
    end
    if convert then return convert(value, device, context, current) end
    return value
  end
end

register({
  profile = "plugs-third-reality-gen3",
  package_group = "zcl-plugs",
  zcl_clusters = clusters,
  configure = function(driver, device)
    for _, cluster in ipairs({ 0x0006, 0x0B04, 0x0702 }) do
      zcl.bind_cluster(device, cluster, driver.environment_info.hub_zigbee_eui, 1)
    end
  end,
}, {
  family.create_fingerprint("Third Reality, Inc", "3RSP02064Z"),
  family.create_fingerprint("Third Reality, Inc", "3RSPU01080Z"),
  family.create_fingerprint("Third Reality, Inc", "3RSPE02065Z"),
  family.create_fingerprint("Third Reality, Inc", "3RSP0186Z"),
  family.create_fingerprint("Third Reality, Inc", "3RSPJ0187Z"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zvr"},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.plugs.third_reality_gen3",
  registrations = definitions,
}
