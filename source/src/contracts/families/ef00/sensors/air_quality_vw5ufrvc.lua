local tuya = require "protocol.tuya"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local log = require "log"

local definitions, register = family.definition_registry()
local converter = tuya.converter

local function main_endpoint(device)
  -- Keep the same ZCL instance and its 0x0A handler alive while this mapping
  -- is registered. The Edge module cache holds weak references.
  return zcl.normalize_endpoint(device:get_endpoint_for_component_id("main"))
end

-- The pinned numeric decoder is signed32. "raw" is an identity converter,
-- not wire datatype RAW. VALUE2/4 bytes is the numeric candidate contract;
-- a hardware capture of the per-DP datatype is still outstanding.
local function numeric_value(divisor, minimum, maximum)
  local conversion = converter.signed_number_pair(divisor)
  return function(value, device, datapoint)
    if datapoint.datatype ~= tuya.DP_TYPE_VALUE or datapoint.length ~= 4 or type(value) ~= "number" then
      log.info(string.format("vw5ufrvc: ignored DP%d datatype/width outside numeric contract", datapoint.dp))
      return nil
    end
    value = conversion.from(value, device, datapoint)
    -- These are official capability schema limits, NOT an inferred device
    -- measurement range. Drop an unrepresentable value; never clamp it.
    if value < minimum or value > maximum then
      log.info(string.format("vw5ufrvc: ignored DP%d outside official event schema", datapoint.dp))
      return nil
    end
    return value
  end
end

-- The pinned fromZigbee converter also accepts dataReportAlt (0x0A).
-- Keep this missing carrier in the family's explicit RX hook until the
-- parent integrates a common dispatcher. Use the same datapoint mappings
-- and endpoint checks as the ordinary Tuya report path.
zcl.register_cluster_command_handler(0xEF00, 0x0A, function(device, preset, message)
  if device:get_manufacturer() ~= "_TZE204_vw5ufrvc" or device:get_model() ~= "TS0601" then
    return false
  end
  local frame = tuya.parse_datapoint_report(message)
  if frame == nil then return false end
  for _, datapoint in ipairs(frame.datapoints) do
    tuya.apply_datapoint_mapping(device, datapoint, preset.datapoints, {
      frame = frame, endpoint = datapoint.endpoint or frame.endpoint,
    })
  end
  return true
end)

register({
  profile = "sensors-tuya-air-vw5ufrvc",
  magic_packet = true,
  query_on_configure = true,
  mcu_version_request_on_configure = true,
  query_on_announce = true,
  time_start = "off",
  -- An empty list opts into the existing explicit-command dispatcher only;
  -- there are no ZCL measurement/reporting/binding/configuration contracts.
  zcl_clusters = {},
  zcl_configure = false,
  datapoints = {
    tuya.dp_co2(2, {
      endpoint = main_endpoint, read_only = true,
      from_device = numeric_value(1, 0, 1000000), emit = emit.co2(),
    }),
    tuya.dp_temperature(18, {
      endpoint = main_endpoint, read_only = true, signed = true,
      from_device = numeric_value(10, -460, 10000), emit = emit.temperature("C"),
    }),
    tuya.dp_humidity(19, {
      endpoint = main_endpoint, read_only = true,
      from_device = numeric_value(1, 0, 100), emit = emit.humidity(),
    }),
    tuya.dp_voc(21, {
      endpoint = main_endpoint, read_only = true,
      from_device = numeric_value(1, 0, 1000000), emit = emit.voc("ppb"),
    }),
    tuya.dp_formaldehyde(22, {
      name = "formaldehyd", endpoint = main_endpoint, read_only = true,
      from_device = numeric_value(1000, 0, 1000000), emit = emit.formaldehyde("mg/m^3"),
    }),
  },
}, {
  family.create_fingerprint("_TZE204_vw5ufrvc", "TS0601"),
})

return {
  id = "ef00.sensors.air_quality_vw5ufrvc",
  registrations = definitions,
}
