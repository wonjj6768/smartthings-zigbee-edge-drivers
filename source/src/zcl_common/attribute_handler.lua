local TYPE_TABLE = "table"
local TYPE_FUNCTION = "function"
local TYPE_NUMBER = "number"

local function load_attribute_handler(zcl)

  local battery_refresh = require "runtime.battery_refresh"
  local on_off_ack = require "zcl_common.on_off_ack"
  local standard_invalid = require "runtime.standard_invalid"

  --- Only plain scalar values are compared; anything structured is always sent
  --- so richer payloads never get dropped by a shallow comparison.
  function zcl.is_duplicate_attribute_event(device, event, mapping_context)
    if type(event) ~= TYPE_TABLE or event.state_change == true or type(device.get_latest_state) ~= TYPE_FUNCTION then
      return false
    end

    local capability_id = type(event.capability) == TYPE_TABLE and event.capability.ID or nil
    local attribute_name = type(event.attribute) == TYPE_TABLE and event.attribute.NAME or nil
    if capability_id == nil or attribute_name == nil then
      return false
    end

    -- Only a bare `{ value = ... }` payload is safe to compare. Events carrying
    -- units or other metadata alongside the value are always emitted.
    local payload = event.value
    if type(payload) ~= TYPE_TABLE then
      return false
    end

    local value = payload.value
    for key in pairs(payload) do
      if key ~= "value" and key ~= "unit" then
        return false
      end
    end

    local value_type = type(value)
    if value_type ~= TYPE_NUMBER and value_type ~= "string" and value_type ~= "boolean" then
      return false
    end

    local component_id = mapping_context.component and mapping_context.component.id or "main"

    return device:get_latest_state(component_id, capability_id, attribute_name) == value
  end

  local function apply_scale(value, scale)
    if value == nil or scale == nil or scale == 1 then
      return value
    end

    if type(value) == TYPE_NUMBER and type(scale) == TYPE_NUMBER and scale ~= 0 then
      return value / scale
    end

    return value
  end

  local function apply_converter(value, fallback_value, meta, device, mapping_context, mapping)
    if meta.from_device ~= nil then
      return meta.from_device(value, device, mapping_context, mapping)
    end

    return fallback_value
  end

  local function base_type_name(meta)
    local attribute_def = meta and meta.attribute_def or nil
    local base_type = attribute_def and attribute_def.base_type or nil
    return type(base_type) == TYPE_TABLE and base_type.NAME or nil
  end

  local function is_scalar_base_type(name)
    if type(name) ~= "string" then
      return false
    end

    return name == "Boolean" or
      name == "SemiPrecisionFloat" or
      name == "SinglePrecisionFloat" or
      name == "DoublePrecisionFloat" or
      name == "TimeOfDay" or
      name == "Date" or
      name == "UtcTime" or
      name == "IeeeAddress" or
      name == "SecurityKey" or
      name:match("^Uint%d+$") ~= nil or
      name:match("^Int%d+$") ~= nil or
      name:match("^Enum%d+$") ~= nil or
      name:match("String$") ~= nil
  end

  local function should_prefer_typed_value(raw_value, meta, mapping_context)
    local typed_value = mapping_context.typed_value
    if typed_value == nil or typed_value == raw_value or type(typed_value) ~= TYPE_TABLE then
      return false
    end

    if meta.prefer_typed_value then
      return true
    end

    if not meta.custom_from_device then
      return false
    end

    local type_name = base_type_name(meta)
    if type_name ~= nil then
      return not is_scalar_base_type(type_name)
    end

    return type(raw_value) ~= TYPE_NUMBER and type(raw_value) ~= "boolean" and type(raw_value) ~= "string"
  end

  local function transform_value(raw_value, meta, device, mapping_context, mapping)
    local scaled_value = zcl.scale_mapping_value and
      zcl.scale_mapping_value(device, mapping, raw_value, meta, mapping_context) or
      apply_scale(raw_value, meta.scale)
    mapping_context.scaled_value = scaled_value

    local converter_value = should_prefer_typed_value(raw_value, meta, mapping_context) and
      mapping_context.typed_value or
      scaled_value

    return apply_converter(converter_value, scaled_value, meta, device, mapping_context, mapping)
  end

  local function emit_event(device, event, mapping_context)
    if event == nil then
      return
    end

    battery_refresh.maybe_schedule_after_event(device, event)

    -- Polled meters re-read the same attribute on every cycle, so an unchanged
    -- reading would otherwise be republished every few seconds. The platform
    -- discards duplicate values anyway, so dropping them here only removes hub
    -- and mesh work. State that must advance on every poll, such as the last
    -- response timestamp, carries a new value and is unaffected.
    if zcl.is_duplicate_attribute_event(device, event, mapping_context) then
      return
    end

    if mapping_context.component ~= nil and type(device.emit_component_event) == TYPE_FUNCTION then
      device:emit_component_event(mapping_context.component, event)
      return
    end

    if mapping_context.endpoint ~= nil and type(device.emit_event_for_endpoint) == TYPE_FUNCTION then
      device:emit_event_for_endpoint(mapping_context.endpoint, event)
      return
    end

    device:emit_event(event)
  end

  local function emit_events(device, events, mapping_context)
    if events == nil then
      return
    end

    if type(events) == TYPE_TABLE and events[1] ~= nil then
      for _, event in ipairs(events) do
        emit_event(device, event, mapping_context)
      end
      return
    end

    emit_event(device, events, mapping_context)
  end

  local function extract_source_endpoint(message)
    if type(message) ~= TYPE_TABLE then
      return nil
    end

    local endpoint = message.address_header and
      message.address_header.src_endpoint and
      message.address_header.src_endpoint.value or nil

    return zcl.normalize_endpoint(endpoint)
  end

  local function extract_mfg_code(message)
    if type(message) ~= TYPE_TABLE then
      return nil
    end

    local zcl_header = message.body and message.body.zcl_header or nil
    local frame_ctrl = zcl_header and zcl_header.frame_ctrl or nil
    if frame_ctrl == nil or type(frame_ctrl.is_mfg_specific_set) ~= TYPE_FUNCTION or not frame_ctrl:is_mfg_specific_set() then
      return nil
    end

    local mfg_code = zcl_header.mfg_code and zcl_header.mfg_code.value or nil
    return type(mfg_code) == TYPE_NUMBER and mfg_code or nil
  end

  local function extract_raw_attribute_value(value)
    if type(value) == TYPE_TABLE and value.value ~= nil then
      return value.value
    end

    return value
  end

  local function apply_single_mapping(device, mapping, raw_value, attribute_info)
    if mapping == nil then
      return nil
    end

    local meta = zcl.mapping_meta(mapping)
    if meta == nil or meta.write_only then
      return nil
    end

    local mapping_context = zcl.build_mapping_context(device, mapping, attribute_info, raw_value)
    mapping_context.raw_value = raw_value
    mapping_context.typed_value = attribute_info and attribute_info.typed_value or raw_value

    local value
    if mapping_context.command_result then
      -- A successful On/Off ACK confirms the logical command, not a new
      -- attribute transaction for report-only converters to deduplicate.
      value = raw_value
    else
      value = transform_value(raw_value, meta, device, mapping_context, mapping)
    end
    if value == nil then
      return nil
    end

    mapping_context.value = value

    if zcl.handle_metering_value ~= nil then
      zcl.handle_metering_value(device, mapping, value, meta, mapping_context)
    end

    if zcl.handle_switch_state ~= nil and meta.cluster_id == zcl.CLUSTER_ON_OFF and meta.attribute_id == zcl.ATTR_ON_OFF then
      zcl.handle_switch_state(device, mapping_context.zcl_clusters or nil, value)
    end

    if meta.handler ~= nil then
      meta.handler(device, value, mapping_context, mapping)
    end

    if meta.emit ~= nil then
      emit_events(device, meta.emit(device, value, mapping_context, mapping), mapping_context)
    end

    return value
  end

  ---@param device table SmartThings device 객체
  ---@param zcl_clusters table zcl_clusters 매핑 리스트
  ---@param cluster_id number ZCL 클러스터 ID
  ---@param attribute_id number ZCL attribute ID
  ---@param raw_value any attribute의 원시 값
  ---@param attribute_info table 추가 정보 (endpoint 등)
  ---@return boolean 매핑이 적용되었으면 true
  function zcl.apply_attribute(device, zcl_clusters, cluster_id, attribute_id, raw_value, attribute_info)
    local typed = attribute_info and attribute_info.typed_value
    if not (attribute_info and attribute_info.mfg_code) then
      local datatype = type(typed) == TYPE_TABLE and typed.ID
      if standard_invalid.value(cluster_id, attribute_id, datatype, extract_raw_attribute_value(raw_value)) then return false end
      if not datatype and ((cluster_id == 0x0402 and attribute_id == 0 and raw_value == -32768)
          or (cluster_id == 1 and (attribute_id == 0x20 or attribute_id == 0x21) and raw_value == 255)) then return false end
    end

    local context = attribute_info or {}
    local mappings = zcl.find_mappings(zcl_clusters, cluster_id, attribute_id, device, context)
    if mappings[1] == nil then
      return false
    end

    local applied = false
    for _, mapping in ipairs(mappings) do
      if apply_single_mapping(device, mapping, raw_value, context) ~= nil then
        applied = true
      end
    end

    if applied and context.zb_rx ~= nil and cluster_id == zcl.CLUSTER_ON_OFF and attribute_id == zcl.ATTR_ON_OFF then
      on_off_ack.clear(device, context.endpoint or context.src_endpoint)
    end

    if applied and cluster_id == 0x0001 and (attribute_id == 0x0020 or attribute_id == 0x0021) then
      battery_refresh.note_report(device)
    end
    return applied
  end

  ---@param get_preset function device → preset 조회 함수
  ---@return table zigbee_handlers.attr 테이블
  function zcl.build_zigbee_attr_handlers(get_preset)
    local function handler_factory(cluster_id, attribute_id)
      return function(_, device, value, zb_rx)
        local preset = get_preset(device)
        if preset and preset.zcl_clusters then
          local src_endpoint = extract_source_endpoint(zb_rx)
          local mfg_code = extract_mfg_code(zb_rx)
          local raw_value = extract_raw_attribute_value(value)
          if not mfg_code and standard_invalid.value(cluster_id, attribute_id, type(value) == TYPE_TABLE and value.ID, raw_value) then return end
          local attribute_info = {
            cluster_id = cluster_id,
            attribute_id = attribute_id,
            zb_rx = zb_rx,
            src_endpoint = src_endpoint,
            endpoint = src_endpoint,
            mfg_code = mfg_code,
            typed_value = value,
            zcl_clusters = preset.zcl_clusters,
          }

          zcl.handle_internal_attribute(device, cluster_id, attribute_id, value, attribute_info)
          zcl.apply_attribute(device, preset.zcl_clusters, cluster_id, attribute_id, raw_value, attribute_info)
        end
      end
    end

    return zcl.build_attribute_handlers(handler_factory)
  end

end

return load_attribute_handler
