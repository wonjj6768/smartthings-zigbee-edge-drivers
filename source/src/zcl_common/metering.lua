local TYPE_FUNCTION = "function"
local TYPE_NUMBER = "number"
local TYPE_TABLE = "table"

local function load_metering(zcl)

  local capabilities = require "st.capabilities"
  local custom_capabilities = require "runtime.capability_metadata"
  local capability_support = require "runtime.capability_support"
  local zigbee_constants = require "st.zigbee.constants"

  local POWER_POLL_INTERVAL_METADATA = custom_capabilities.by_emit_name.power_poll_interval
  local LAST_POWER_RESPONSE_TIME_METADATA = custom_capabilities.by_emit_name.last_power_response_time
  local POWER_POLL_INTERVAL_FIELD = "_zcl_power_poll_interval_seconds"
  local LAST_POWER_RESPONSE_AT_FIELD = "_zcl_last_power_response_at"
  local SWITCH_STATE_FIELD = "_zcl_switch_state"
  local POWER_POLL_INTERVAL_DEFAULT_RANGE = POWER_POLL_INTERVAL_METADATA and POWER_POLL_INTERVAL_METADATA.default_range or {}
  local POWER_POLL_INTERVAL_MIN = POWER_POLL_INTERVAL_DEFAULT_RANGE.minimum or 5
  local POWER_POLL_INTERVAL_MAX = POWER_POLL_INTERVAL_DEFAULT_RANGE.maximum or 3600
  local POWER_POLL_INTERVAL_STEP = POWER_POLL_INTERVAL_DEFAULT_RANGE.step or 5
  local POWER_POLL_INTERVAL_UNIT = POWER_POLL_INTERVAL_DEFAULT_RANGE.unit or "s"
  local LAST_POWER_RESPONSE_WAITING_TEXT = "--"
  local OFF_STATE_POLL_INTERVAL = 3600
  local ON_STATE_CONFIRM_POLL_DELAYS = { 1, 3, 10, 30 }
  local OFF_STATE_CONFIRM_POLL_DELAYS = { 1, 3 }

  local metering_specs = {}
  local simple_metering_kinds = { demand = "energy", summation = "energy" }
  local poll_timers = setmetatable({}, { __mode = "k" })
  local scaler_pair_reports = setmetatable({}, { __mode = "k" })

  local function normalize_numeric(value)
    if type(value) == TYPE_TABLE then
      value = value.value
    end

    if type(value) ~= TYPE_NUMBER then
      return nil
    end

    return value
  end

  local function normalize_endpoint(endpoint)
    return zcl.normalize_endpoint(endpoint) or 1
  end

  local function normalize_integer(value)
    if type(value) == TYPE_TABLE then
      value = value.value
    end

    if type(value) == "string" and value ~= "" then
      local parsed = tonumber(value)
      if parsed ~= nil then
        value = parsed
      end
    end

    if type(value) ~= TYPE_NUMBER or value ~= value or value == math.huge or value == -math.huge then
      return nil
    end

    return math.floor(value + 0.5)
  end

  local function clamp_power_poll_interval(value)
    value = normalize_integer(value)
    if value == nil then
      return nil
    end

    if value < POWER_POLL_INTERVAL_MIN then
      value = POWER_POLL_INTERVAL_MIN
    elseif value > POWER_POLL_INTERVAL_MAX then
      value = POWER_POLL_INTERVAL_MAX
    end

    value = math.floor((value / POWER_POLL_INTERVAL_STEP) + 0.5) * POWER_POLL_INTERVAL_STEP

    if value < POWER_POLL_INTERVAL_MIN then
      value = POWER_POLL_INTERVAL_MIN
    elseif value > POWER_POLL_INTERVAL_MAX then
      value = POWER_POLL_INTERVAL_MAX
    end

    return value
  end

  local function supports_main_capability(device, capability)
    if capability == nil then
      return false
    end
    return capability_support.supports(device, capability.ID, "main")
  end

  local function supports_main_capability_id(device, capability_id)
    return capability_support.supports(device, capability_id, "main")
  end

  local function emit_main_event(device, event)
    if event == nil then
      return false
    end

    if type(device.emit_component_event) == TYPE_FUNCTION then
      device:emit_component_event({ id = "main" }, event)
      return true
    end

    if type(device.emit_event) == TYPE_FUNCTION then
      device:emit_event(event)
      return true
    end

    return false
  end

  local is_callable = capability_support.is_callable

  local function resolve_capability_attribute(device, metadata, attribute_name)
    if type(metadata) ~= TYPE_TABLE or type(attribute_name) ~= "string" or attribute_name == "" then
      return nil, nil
    end

    if not supports_main_capability_id(device, metadata.capability_id) then
      return nil, nil
    end

    local capability = capabilities[metadata.capability_id]
    local attribute = capability and capability[attribute_name] or nil

    if not is_callable(attribute) and capability and type(capability.attributes) == TYPE_TABLE then
      attribute = capability.attributes[attribute_name]
    end

    if not is_callable(attribute) then
      attribute = nil
    end

    return capability, attribute
  end

  local function format_power_response_time(epoch)
    if type(epoch) ~= TYPE_NUMBER or epoch <= 0 then
      return LAST_POWER_RESPONSE_WAITING_TEXT
    end

    return os.date("!%Y-%m-%d %H:%M:%S UTC", epoch)
  end

  local function select_primary_power_mapping(device, zcl_clusters)
    if type(zcl_clusters) ~= TYPE_TABLE then
      return nil
    end

    local first_match = nil

    for _, mapping in ipairs(zcl_clusters) do
      if type(mapping) == TYPE_TABLE then
        local meta = zcl.mapping_meta(mapping)
        if meta ~= nil and meta.metering_kind == "power" and not meta.write_only then
          local context = zcl.build_mapping_context(device, mapping, nil)
          local candidate = {
            mapping = mapping,
            meta = meta,
            context = context,
          }

          if context.component_id == "main" then
            return candidate
          end

          if first_match == nil then
            first_match = candidate
          end
        end
      end
    end

    return first_match
  end

  local function default_power_poll_interval(device, zcl_clusters)
    local entry = select_primary_power_mapping(device, zcl_clusters)
    if entry == nil then
      return nil
    end

    return clamp_power_poll_interval(entry.meta.poll_interval)
  end

  local function resolved_power_poll_interval(device, zcl_clusters)
    local override = clamp_power_poll_interval(device:get_field(POWER_POLL_INTERVAL_FIELD))
    if override ~= nil then
      return override
    end

    return default_power_poll_interval(device, zcl_clusters)
  end

  local function normalize_switch_state(value)
    if value == true or value == "on" then
      return "on"
    end

    if value == false or value == "off" then
      return "off"
    end

    return nil
  end

  local function switch_state_value(device)
    local state = normalize_switch_state(device:get_field(SWITCH_STATE_FIELD))
    if state ~= nil then
      return state
    end

    local latest = normalize_switch_state(type(device.get_latest_state) == TYPE_FUNCTION and
      device:get_latest_state("main", capabilities.switch.ID, "switch") or nil)
    if latest ~= nil then
      return latest
    end

    return nil
  end

  local function switch_aware_polling_enabled(device)
    return supports_main_capability(device, capabilities.switch)
  end

  local function read_metering_mappings_once(device, zcl_clusters)
    if type(zcl_clusters) ~= TYPE_TABLE then
      return false
    end

    local read_count = 0
    local seen = {}

    for _, mapping in ipairs(zcl_clusters) do
      if type(mapping) == TYPE_TABLE then
        local meta = zcl.mapping_meta(mapping)
        if meta ~= nil and meta.metering_kind ~= nil and not meta.write_only then
          local mapping_context = zcl.build_mapping_context(device, mapping, nil)
          local key = string.format(
            "%04X:%04X:%s:%s",
            meta.cluster_id or 0,
            meta.attribute_id or 0,
            tostring(mapping_context.endpoint),
            tostring(meta.mfg_code)
          )

          if not seen[key] then
            seen[key] = true
            zcl.read_mapping(device, mapping, mapping_context)
            read_count = read_count + 1
          end
        end
      end
    end

    return read_count > 0
  end

  local function schedule_state_confirm_polls(device, zcl_clusters, expected_state, delays, timer_name)
    if type(zcl_clusters) ~= TYPE_TABLE or device.thread == nil or type(device.thread.call_with_delay) ~= TYPE_FUNCTION then
      return false
    end

    if type(delays) ~= TYPE_TABLE then
      return false
    end

    local scheduled = false
    local timers = poll_timers[device]
    if type(timers) ~= TYPE_TABLE then
      timers = {}
      poll_timers[device] = timers
    end

    for _, delay in ipairs(delays) do
      if type(delay) == TYPE_NUMBER and delay > 0 then
        local timer = device.thread:call_with_delay(delay, function()
          if switch_state_value(device) == expected_state then
            read_metering_mappings_once(device, zcl_clusters)
          end
        end, timer_name)

        if timer ~= nil then
          timers[#timers + 1] = timer
          scheduled = true
        end
      end
    end

    return scheduled
  end

  local function effective_poll_interval(device, zcl_clusters, meta)
    if meta == nil then
      return nil
    end

    local poll_interval = meta.poll_interval
    if meta.metering_kind == "power" then
      poll_interval = resolved_power_poll_interval(device, zcl_clusters)
    end

    if type(poll_interval) ~= TYPE_NUMBER or poll_interval <= 0 then
      return poll_interval
    end

    if not switch_aware_polling_enabled(device) or meta.metering_kind == nil then
      return poll_interval
    end

    if switch_state_value(device) == "off" and meta.metering_kind ~= "voltage" then
      return OFF_STATE_POLL_INTERVAL
    end

    return poll_interval
  end

  local function emit_power_poll_interval_state(device, zcl_clusters)
    local interval = resolved_power_poll_interval(device, zcl_clusters)
    local capability, attribute = resolve_capability_attribute(
      device,
      POWER_POLL_INTERVAL_METADATA,
      POWER_POLL_INTERVAL_METADATA and POWER_POLL_INTERVAL_METADATA.attribute_name or nil
    )
    if interval == nil or attribute == nil or not supports_main_capability(device, capability) then
      return false
    end

    local _, range_attribute = resolve_capability_attribute(
      device,
      POWER_POLL_INTERVAL_METADATA,
      POWER_POLL_INTERVAL_METADATA and POWER_POLL_INTERVAL_METADATA.range_attribute_name or nil
    )

    if range_attribute ~= nil then
      emit_main_event(device, range_attribute({
        value = {
          minimum = POWER_POLL_INTERVAL_MIN,
          maximum = POWER_POLL_INTERVAL_MAX,
          step = POWER_POLL_INTERVAL_STEP,
        },
        unit = POWER_POLL_INTERVAL_UNIT,
      }))
    end

    emit_main_event(device, attribute({
      value = interval,
      unit = POWER_POLL_INTERVAL_UNIT,
    }))

    return true
  end

  local function emit_last_power_response_state(device)
    local capability, attribute = resolve_capability_attribute(
      device,
      LAST_POWER_RESPONSE_TIME_METADATA,
      LAST_POWER_RESPONSE_TIME_METADATA and LAST_POWER_RESPONSE_TIME_METADATA.attribute_name or nil
    )
    if attribute == nil or not supports_main_capability(device, capability) then
      return false
    end

    emit_main_event(device, attribute({
      value = format_power_response_time(device:get_field(LAST_POWER_RESPONSE_AT_FIELD)),
    }))

    return true
  end

  local function field_key(kind, field_name, endpoint)
    return string.format("_zcl_metering:%s:%s:%d", tostring(kind), tostring(field_name), normalize_endpoint(endpoint))
  end

  local function build_spec(kind, cluster_name, multiplier_name, divisor_name, multiplier_store_key, divisor_store_key)
    local cluster_id = zcl.get_generated_cluster_id(cluster_name)
    local multiplier = zcl.get_generated_attribute_by_name(cluster_name, multiplier_name)
    local divisor = zcl.get_generated_attribute_by_name(cluster_name, divisor_name)
    if cluster_id == nil or multiplier == nil or divisor == nil then
      return nil
    end

    return {
      kind = kind,
      cluster_id = cluster_id,
      multiplier_attribute_id = multiplier.ID,
      divisor_attribute_id = divisor.ID,
      multiplier_store_key = multiplier_store_key,
      divisor_store_key = divisor_store_key,
    }
  end

  local function set_scaler(device, spec, field_name, value, endpoint)
    local numeric = normalize_numeric(value)
    if numeric == nil then
      return false
    end

    device:set_field(field_key(spec.kind, field_name, endpoint), numeric, { persist = true })

    if normalize_endpoint(endpoint) == 1 then
      if field_name == "multiplier" and spec.multiplier_store_key ~= nil then
        device:set_field(spec.multiplier_store_key, numeric, { persist = true })
      elseif field_name == "divisor" and spec.divisor_store_key ~= nil then
        device:set_field(spec.divisor_store_key, numeric, { persist = true })
      end
    end

    return true
  end

  local function get_scaler(device, spec, field_name, endpoint)
    endpoint = normalize_endpoint(endpoint)

    local numeric = device:get_field(field_key(spec.kind, field_name, endpoint))
    if type(numeric) == TYPE_NUMBER then
      return numeric
    end

    if endpoint == 1 then
      local compatibility_key = field_name == "multiplier" and spec.multiplier_store_key or spec.divisor_store_key
      if compatibility_key ~= nil then
        numeric = device:get_field(compatibility_key)
        if type(numeric) == TYPE_NUMBER then
          return numeric
        end
      end
    end

    return nil
  end

  local function exact_raw_reportable_change(device, mapping, meta, spec, endpoint)
    local physical = meta.physical_reportable_change
    if type(physical) ~= TYPE_NUMBER or physical <= 0 then
      return nil
    end

    local multiplier = get_scaler(device, spec, "multiplier", endpoint)
    local divisor = get_scaler(device, spec, "divisor", endpoint)
    if type(multiplier) ~= TYPE_NUMBER or multiplier <= 0 or type(divisor) ~= TYPE_NUMBER or divisor <= 0 then
      return nil
    end

    local raw = physical * divisor / multiplier
    if raw ~= raw or raw == math.huge or raw == -math.huge then
      return nil
    end

    local integer = math.floor(raw + 0.5)
    if integer <= 0 or math.abs(raw - integer) > 0.000000001 then
      return nil
    end

    if type(meta.data_type) == TYPE_FUNCTION then
      return meta.data_type(integer)
    end
    if type(meta.data_type) == TYPE_TABLE then
      local mt = getmetatable(meta.data_type)
      if type(mt) == TYPE_TABLE and type(mt.__call) == TYPE_FUNCTION then
        return meta.data_type(integer)
      end
    end
    return integer
  end

  local function send_scaler_aware_reporting(device, spec, endpoint, zcl_clusters)
    if type(zcl_clusters) ~= TYPE_TABLE or type(device.send) ~= TYPE_FUNCTION then
      return false
    end

    local sent = false
    local seen = {}
    for _, mapping in ipairs(zcl_clusters) do
      local meta = type(mapping) == TYPE_TABLE and zcl.mapping_meta(mapping) or nil
      if meta ~= nil and meta.metering_kind == spec.kind and meta.physical_reportable_change ~= nil then
        local context = zcl.build_mapping_context(device, mapping, nil)
        local mapping_endpoint = normalize_endpoint(context.endpoint)
        if mapping_endpoint == endpoint and meta.cluster_id ~= nil and meta.attribute_id ~= nil then
          local key = string.format("%04X:%04X:%d", meta.cluster_id, meta.attribute_id, endpoint)
          if not seen[key] then
            seen[key] = true
            local reportable_change = exact_raw_reportable_change(device, mapping, meta, spec, endpoint)
            if reportable_change ~= nil then
              local reporting = require "zcl_common.reporting"
              local config = reporting.configuration(zcl, device, mapping, reportable_change) or {
                cluster = meta.cluster_id,
                attribute = meta.attribute_id,
                minimum_interval = meta.minimum_interval or 0,
                maximum_interval = meta.maximum_interval or 300,
                data_type = meta.data_type,
                reportable_change = reportable_change,
                mfg_code = meta.mfg_code,
              }
              local descriptor = reporting.describe(zcl, mapping, device)
              reporting.send_config(device, descriptor and descriptor.key, config, endpoint)
              sent = true
            end
          end
        end
      end
    end
    return sent
  end

  local function note_scaler_pair_report(device, spec, field_name, endpoint, zcl_clusters)
    local by_kind = scaler_pair_reports[device]
    if by_kind == nil then
      by_kind = {}
      scaler_pair_reports[device] = by_kind
    end
    by_kind[spec.kind] = by_kind[spec.kind] or {}
    local pair = by_kind[spec.kind][endpoint] or {}
    by_kind[spec.kind][endpoint] = pair
    pair[field_name] = true

    if pair.multiplier ~= true or pair.divisor ~= true then
      return false
    end

    -- Require a fresh pair for every reconfiguration. This prevents a newly
    -- reported multiplier from being combined with a stale persisted divisor.
    by_kind[spec.kind][endpoint] = {}
    return send_scaler_aware_reporting(device, spec, endpoint, zcl_clusters)
  end

  local function reset_scaler_pair_report(device, spec, endpoint)
    local by_kind = scaler_pair_reports[device]
    if by_kind == nil then
      by_kind = {}
      scaler_pair_reports[device] = by_kind
    end
    by_kind[spec.kind] = by_kind[spec.kind] or {}
    by_kind[spec.kind][endpoint] = {}
  end

  local function read_scaler(device, spec, attribute_id, endpoint)
    if zcl.read_attribute == nil then
      return false
    end

    return zcl.read_attribute(device, spec.cluster_id, attribute_id, endpoint)
  end

  local function cancel_poll_timers(device)
    local timers = poll_timers[device]
    if type(timers) ~= TYPE_TABLE or device.thread == nil or type(device.thread.cancel_timer) ~= TYPE_FUNCTION then
      poll_timers[device] = nil
      return
    end

    for _, timer in ipairs(timers) do
      if timer ~= nil then
        device.thread:cancel_timer(timer)
      end
    end

    poll_timers[device] = nil
  end

  local function ensure_metering_specs()
    if next(metering_specs) ~= nil then
      return
    end

    metering_specs.energy = build_spec(
      "energy",
      "SimpleMetering",
      "Multiplier",
      "Divisor",
      zigbee_constants.SIMPLE_METERING_MULTIPLIER_KEY,
      zigbee_constants.SIMPLE_METERING_DIVISOR_KEY
    )
    metering_specs.power = build_spec(
      "power",
      "ElectricalMeasurement",
      "ACPowerMultiplier",
      "ACPowerDivisor",
      zigbee_constants.ELECTRICAL_MEASUREMENT_MULTIPLIER_KEY,
      zigbee_constants.ELECTRICAL_MEASUREMENT_DIVISOR_KEY
    )
    metering_specs.voltage = build_spec(
      "voltage",
      "ElectricalMeasurement",
      "ACVoltageMultiplier",
      "ACVoltageDivisor"
    )
    metering_specs.current = build_spec(
      "current",
      "ElectricalMeasurement",
      "ACCurrentMultiplier",
      "ACCurrentDivisor"
    )
    metering_specs.frequency = build_spec(
      "frequency",
      "ElectricalMeasurement",
      "ACFrequencyMultiplier",
      "ACFrequencyDivisor"
    )

    for _, spec in pairs(metering_specs) do
      if spec ~= nil then
        zcl.register_attribute(spec.cluster_id, spec.multiplier_attribute_id)
        zcl.register_attribute(spec.cluster_id, spec.divisor_attribute_id)
      end
    end
  end

  local function valid_scaler_source(cluster_id, attribute_id, raw_value, attribute_info)
    local datatype = type(raw_value) == TYPE_TABLE and raw_value.ID or nil
    if type(attribute_info) == TYPE_TABLE then
      if attribute_info.mfg_code ~= nil then return false end
      if attribute_info.zb_rx ~= nil then
        local body = attribute_info.zb_rx.body
        local header = body and body.zcl_header
        local frame = header and header.frame_ctrl
        if frame == nil or type(frame.is_mfg_specific_set) ~= TYPE_FUNCTION or frame:is_mfg_specific_set()
            or type(frame.get_frame_type) ~= TYPE_FUNCTION or frame:get_frame_type() ~= 0 then return false end
        local command = header.cmd and header.cmd.value
        if command ~= 0x01 and command ~= 0x0A then return false end
        datatype = nil
        -- SDK augmentation can replace the scalar metatable; retain the original record's wire type/status.
        for _, record in ipairs(body.zcl_body and body.zcl_body.attr_records or {}) do
          if record.attr_id.value == attribute_id then
            local status = record.status and record.status.value
            if (command == 0x01 and status ~= 0) or (status ~= nil and status ~= 0) then return false end
            datatype = record.data_type and record.data_type.value
            break
          end
        end
        if datatype == nil then return false end
      end
    end
    -- Trusted numeric calls have no wire carrier (including existing source-only callers).
    if datatype == nil then return true end
    -- ZHC defines UInt24; API16 defines Int24 for SimpleMetering. Preserve both evidenced 24-bit contracts.
    if cluster_id == 0x0702 then return datatype == 0x22 or datatype == 0x2A end
    return datatype == 0x21
  end

  function zcl.handle_internal_attribute(device, cluster_id, attribute_id, raw_value, attribute_info)
    ensure_metering_specs()

    local endpoint = normalize_endpoint(type(attribute_info) == TYPE_TABLE and
      (attribute_info.endpoint or attribute_info.src_endpoint) or nil)
    local zcl_clusters = type(attribute_info) == TYPE_TABLE and attribute_info.zcl_clusters or nil
    for _, spec in pairs(metering_specs) do
      if spec ~= nil and cluster_id == spec.cluster_id then
        if attribute_id == spec.multiplier_attribute_id then
          if not valid_scaler_source(cluster_id, attribute_id, raw_value, attribute_info) then return false end
          local applied = set_scaler(device, spec, "multiplier", raw_value, endpoint)
          if applied then
            note_scaler_pair_report(device, spec, "multiplier", endpoint, zcl_clusters)
          end
          return applied
        end

        if attribute_id == spec.divisor_attribute_id then
          if not valid_scaler_source(cluster_id, attribute_id, raw_value, attribute_info) then return false end
          local applied = set_scaler(device, spec, "divisor", raw_value, endpoint)
          if applied then
            note_scaler_pair_report(device, spec, "divisor", endpoint, zcl_clusters)
          end
          return applied
        end
      end
    end

    return false
  end

  function zcl.scale_mapping_value(device, mapping, raw_value, meta, mapping_context)
    if raw_value == nil or meta == nil then
      return raw_value
    end

    local spec = meta.metering_kind and metering_specs[simple_metering_kinds[meta.metering_kind] or meta.metering_kind] or nil
    -- Some plugs report a SimpleMetering multiplier/divisor pair that is simply
    -- wrong (the Mercator Ikuu SPP02GIP reports a 0x200010 ratio, so 61.63 kWh
    -- became 12,924,846,384 kWh). Mappings flagged ignore_reported_scaler always
    -- use their fixed meta.scale instead, as Zigbee2MQTT does for that plug.
    if spec ~= nil and type(raw_value) == TYPE_NUMBER and not meta.ignore_reported_scaler then
      local endpoint = mapping_context and mapping_context.endpoint or nil
      local reported_multiplier = get_scaler(device, spec, "multiplier", endpoint)
      local reported_divisor = get_scaler(device, spec, "divisor", endpoint)

      if simple_metering_kinds[meta.metering_kind] then
        local factor = reported_multiplier and reported_multiplier ~= 0 and
          reported_divisor and reported_divisor ~= 0 and reported_multiplier / reported_divisor
        return raw_value * (factor and factor * (meta.metering_kind == "demand" and 1000 or 1) or 1)
      end

      local multiplier = reported_multiplier or 1
      local divisor = reported_divisor or 1
      if divisor == 0 then
        divisor = 1
      end

      -- Preserve the fixed-scale fallback for legacy plug unity ratios
      -- (TS011F 1280/1280 previously turned 2399.95 kWh into 239995).
      -- Audited families such as Candeo can accept a valid reported unity ratio.
      if multiplier ~= divisor or (meta.use_reported_unity_scaler and
          reported_multiplier ~= nil and reported_divisor ~= nil and reported_divisor ~= 0) then
        return raw_value * multiplier / divisor
      end
    end

    if meta.scale == nil or meta.scale == 1 then
      return raw_value
    end

    if type(raw_value) == TYPE_NUMBER and type(meta.scale) == TYPE_NUMBER and meta.scale ~= 0 then
      return raw_value / meta.scale
    end

    return raw_value
  end

  function zcl.read_metering_scalers(device, zcl_clusters)
    ensure_metering_specs()

    if type(zcl_clusters) ~= TYPE_TABLE then
      return false
    end

    local sent = false
    local seen = {}
    local reset_pairs = {}

    for _, mapping in ipairs(zcl_clusters) do
      if type(mapping) == TYPE_TABLE then
        local meta = zcl.mapping_meta(mapping)
        local spec = meta and meta.metering_kind and metering_specs[simple_metering_kinds[meta.metering_kind] or meta.metering_kind] or nil
        if spec ~= nil and not meta.ignore_reported_scaler then
          local mapping_context = zcl.build_mapping_context(device, mapping, nil)
          local endpoint = normalize_endpoint(mapping_context.endpoint)

          local pair_key = string.format("%s:%d", spec.kind, endpoint)
          if not reset_pairs[pair_key] then
            reset_pairs[pair_key] = true
            reset_scaler_pair_report(device, spec, endpoint)
          end

          local multiplier_key = string.format("%04X:%04X:%d", spec.cluster_id, spec.multiplier_attribute_id, endpoint)
          if not seen[multiplier_key] then
            seen[multiplier_key] = true
            sent = read_scaler(device, spec, spec.multiplier_attribute_id, endpoint) or sent
          end

          local divisor_key = string.format("%04X:%04X:%d", spec.cluster_id, spec.divisor_attribute_id, endpoint)
          if not seen[divisor_key] then
            seen[divisor_key] = true
            sent = read_scaler(device, spec, spec.divisor_attribute_id, endpoint) or sent
          end
        end
      end
    end

    return sent
  end

  function zcl.emit_power_polling_state(device, zcl_clusters)
    if select_primary_power_mapping(device, zcl_clusters) == nil then
      return false
    end

    local emitted = false

    emitted = emit_power_poll_interval_state(device, zcl_clusters) or emitted
    emitted = emit_last_power_response_state(device) or emitted

    return emitted
  end

  function zcl.set_power_poll_interval(device, zcl_clusters, value)
    if default_power_poll_interval(device, zcl_clusters) == nil then
      return false
    end

    local interval = clamp_power_poll_interval(value)
    if interval == nil then
      return false
    end

    device:set_field(POWER_POLL_INTERVAL_FIELD, interval, { persist = true })
    zcl.start_runtime(device, zcl_clusters)
    zcl.emit_power_polling_state(device, zcl_clusters)

    return true
  end

  function zcl.handle_metering_value(device, _, value, meta)
    if meta == nil or meta.metering_kind ~= "power" or type(value) ~= TYPE_NUMBER then
      return false
    end

    local epoch = os.time()
    if type(epoch) ~= TYPE_NUMBER then
      return false
    end

    device:set_field(LAST_POWER_RESPONSE_AT_FIELD, epoch, { persist = false })
    emit_last_power_response_state(device)

    return true
  end

  function zcl.begin_power_poll_burst(device, zcl_clusters)
    if not switch_aware_polling_enabled(device) then
      return false
    end

    device:set_field(SWITCH_STATE_FIELD, "on", { persist = false })

    if type(zcl_clusters) == TYPE_TABLE then
      zcl.start_runtime(device, zcl_clusters)
      schedule_state_confirm_polls(device, zcl_clusters, "on", ON_STATE_CONFIRM_POLL_DELAYS, "zcl on-state confirm poll")
    end

    return true
  end

  function zcl.handle_switch_state(device, zcl_clusters, value)
    value = normalize_switch_state(value)
    if not switch_aware_polling_enabled(device) or value == nil then
      return false
    end

    local previous = switch_state_value(device)
    device:set_field(SWITCH_STATE_FIELD, value, { persist = false })

    if value == "on" and previous ~= "on" then
      return zcl.begin_power_poll_burst(device, zcl_clusters)
    end

    if value == "off" and previous ~= "off" then
      if type(zcl_clusters) == TYPE_TABLE then
        zcl.start_runtime(device, zcl_clusters)
        schedule_state_confirm_polls(device, zcl_clusters, "off", OFF_STATE_CONFIRM_POLL_DELAYS, "zcl off-state confirm poll")
      end
      return true
    end

    return false
  end

  function zcl.start_runtime(device, zcl_clusters)
    cancel_poll_timers(device)

    if type(zcl_clusters) ~= TYPE_TABLE or device.thread == nil or type(device.thread.call_on_schedule) ~= TYPE_FUNCTION then
      return false
    end

    local timers = {}
    local seen = {}

    for _, mapping in ipairs(zcl_clusters) do
      if type(mapping) == TYPE_TABLE then
        local meta = zcl.mapping_meta(mapping)
        local poll_interval = effective_poll_interval(device, zcl_clusters, meta)

        if meta ~= nil and type(poll_interval) == TYPE_NUMBER and poll_interval > 0 and not meta.write_only then
          local mapping_context = zcl.build_mapping_context(device, mapping, nil)
          local key = string.format(
            "%04X:%04X:%s:%s",
            meta.cluster_id or 0,
            meta.attribute_id or 0,
            tostring(mapping_context.endpoint),
            tostring(meta.mfg_code)
          )

          if not seen[key] then
            seen[key] = true
            local timer = device.thread:call_on_schedule(poll_interval, function()
              zcl.read_mapping(device, mapping, zcl.build_mapping_context(device, mapping, nil))
            end, string.format("zcl metering poll %s", tostring(meta.name or key)))

            if timer ~= nil then
              timers[#timers + 1] = timer
            end
          end
        end
      end
    end

    poll_timers[device] = timers
    return #timers > 0
  end

  function zcl.stop_runtime(device)
    cancel_poll_timers(device)
  end

  ensure_metering_specs()
end

return load_metering
