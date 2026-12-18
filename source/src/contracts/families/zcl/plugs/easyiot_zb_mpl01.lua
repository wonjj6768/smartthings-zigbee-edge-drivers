-- easyiot ZB-MPL01. ZHC 3602110 easyiot.ts 1114-1141 and 1340-1346.
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local types = require "st.zigbee.data_types"
local cluster_base = require "st.zigbee.cluster_base"
local capabilities = require "st.capabilities"

local definitions, register = family.definition_registry()
local ON, EM, SE = 0x0006, 0x0B04, 0x0702

-- The definition has no fixed endpoint. Resolve each server independently.
-- get_endpoint may return the device default for an unsupported cluster.
local function server(device, cluster)
  local ep = device:get_endpoint(cluster)
  if ep and device:supports_server_cluster(cluster, ep) then return ep end
  for _, entry in pairs(device.zigbee_endpoints or {}) do
    if device:supports_server_cluster(cluster, entry.id) then return entry.id end
  end
end

local function endpoint(device, mapping)
  return server(device, mapping.cluster_id)
end

local function main(component)
  return component == nil or component == "main"
end

local function command(device, id, payload, component)
  local ep = server(device, ON)
  if not ep or not main(component) then return false end
  -- No pending OnOff ACK entry. Only an attribute can confirm the switch.
  return zcl.send_raw_cluster_command(device, ON, id, payload, ep) ~= false
end

local function switch_sender(device, _, value, context)
  if type(value) ~= "boolean" then return false end
  -- Consume requests that cannot be addressed. Returning false would let
  -- switch_command_router retry a default endpoint on this exact model.
  if not server(device, ON) then return true end
  return command(device, value and 1 or 0, "", context.component_id)
end

local function timed(device, on_seconds, wait_seconds, request)
  local function tenths(seconds)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 or seconds > 6553.4 then return end
    local ticks = math.floor(seconds * 10 + 0.5)
    if ticks <= 0xfffe then return ticks end
  end
  local on_time, off_wait_time = tenths(on_seconds), tenths(wait_seconds)
  if not on_time or not off_wait_time then return false end
  return command(device, 0x42, string.pack("<BI2I2", 0, on_time, off_wait_time), request.component)
end

local function send_setting(device, mapping, value, context)
  local ep = server(device, ON)
  if not ep or not main(context.component_id) then return false end
  local raw = mapping.to_device(value)
  if raw == nil then return false end
  local tx = cluster_base.write_attribute(device, types.ClusterId(ON),
    types.AttributeId(mapping.attribute_id), mapping.data_type(raw))
  if device:send(tx:to_endpoint(ep)) == false then return false end
  zcl.read_mapping(device, mapping, context)
  return true
end

local function boolean(value)
  if value == true or value == 1 then return true end
  if value == false or value == 0 then return false end
end

local startup = {off=0, on=1, toggle=2, previous=255}
local startup_name = {[0]="off", [1]="on", [2]="toggle", [255]="previous"}
local lock = {ON=true, OFF=false}

local function meter(kind, change)
  return {
    endpoint = endpoint, component = "main", read_only = true, read_on_configure = true,
    scale = 1, use_reported_unity_scaler = true, poll_interval = 0,
    minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = change,
    metering_kind = kind,
  }
end

local clusters = {
  zcl.switch({
    endpoint = endpoint, component = "main", data_type = types.Boolean,
    minimum_interval = 0, maximum_interval = 65000, reportable_change = 1,
    read_on_configure = true, suppress_optimistic_state = true,
    sender = switch_sender, from_device = boolean,
  }),
  zcl.cluster_attribute(ON, 0x4003, {
    name = "mpl_power_on_behavior", endpoint = endpoint, component = "main",
    data_type = types.Enum8, emit = emit.mplPowerOnBehavior(),
    read_on_configure = true, suppress_optimistic_state = true, sender = send_setting,
    from_device = function(raw) return startup_name[raw] end,
    to_device = function(value) return startup[value] end,
  }),
  zcl.cluster_attribute(ON, 0x8010, {
    name = "mpl_child_safety_lock", endpoint = endpoint, component = "main",
    data_type = types.Boolean, emit = emit.mplChildLock(),
    read_on_configure = true, suppress_optimistic_state = true, sender = send_setting,
    from_device = function(raw)
      local state = boolean(raw)
      if state ~= nil then return state and "ON" or "OFF" end
    end,
    to_device = function(value) return lock[value] end,
  }),
  zcl.power(meter("power", 5)),
  zcl.current(meter("current", 0.05)),
  zcl.voltage(meter("voltage", 5)),
  zcl.energy(meter("energy", 0.1)),
  -- fz.metering can also deliver power. Both configure and GET select
  -- activePower in the default "both" configuration.
  zcl.cluster_attribute(SE, 0x0400, {
    name = "mpl_demand", endpoint = endpoint, component = "main", read_only = true,
    read_on_configure = false, read_on_refresh = false, data_type = types.Int24,
    emit = emit.power(),
  }),
}

-- The shared polling scheduler treats zero as its five-second lower bound
-- for power. Only reports, configure, refresh and standard confirmations
-- are needed by this contract.
clusters[4].poll_interval = nil

local function valid_carrier(device, context, meta)
  local rx = context.zb_rx
  if not rx then return true end
  local address, body = rx.address_header, rx.body
  local header = body and body.zcl_header
  if not header or address.profile.value ~= 0x0104 or address.cluster.value ~= meta.cluster_id
      or address.src_endpoint.value ~= server(device, meta.cluster_id)
      or context.mfg_code ~= nil or header.frame_ctrl:is_mfg_specific_set()
      or not header.frame_ctrl:is_direction_set() or header.frame_ctrl:get_frame_type() ~= 0 then return false end
  local cmd = header.cmd.value
  if cmd ~= 0x0A and cmd ~= 0x01 then return false end
  local matched = false
  for _, record in ipairs(body.zcl_body.attr_records or {}) do
    if record.attr_id.value == meta.attribute_id then
      local status = record.status and record.status.value
      if matched or (cmd == 1 and status ~= 0) or (status ~= nil and status ~= 0)
          or not record.data_type or record.data_type.value ~= meta.data_type.ID then return false end
      matched = true
    end
  end
  return matched
end

-- The ZHC factor defaults to unity if either half of a pair is absent or
-- zero. The shared meter otherwise supplies the endpoint-scaled value.
local function measurement(device, kind, context, scaled)
  local raw = context.raw_value
  if type(raw) ~= "number" or raw % 1 ~= 0 then return end
  if kind == "power" then
    if raw <= -32768 or raw > 32767 then return end
  elseif kind == "energy" then
    if raw < 0 or raw >= 0xffffffffffff then return end
  elseif kind == "demand" then
    if raw <= -0x800000 or raw > 0x7fffff then return end
  elseif raw < 0 or raw >= 65535 then return end
  local function scaler(name)
    local field = kind == "demand" and "energy" or kind
    return device:get_field(string.format("_zcl_metering:%s:%s:%d", field, name, context.endpoint))
  end
  local multiplier, divisor = scaler("multiplier"), scaler("divisor")
  if not multiplier or not divisor or multiplier == 0 or divisor == 0 then return raw end
  if multiplier < 0 or divisor < 0 then return end
  -- Multiply by the fraction first so Uint48 x Uint24 cannot overflow a Lua integer.
  if kind == "energy" then return raw * (multiplier / divisor) end
  if kind == "demand" then return raw * (multiplier / divisor) * 1000 end
  return scaled
end

for _, mapping in ipairs(clusters) do
  local meta = zcl.mapping_meta(mapping, false)
  local convert = meta.from_device
  mapping.from_device = function(value, device, context)
    if not valid_carrier(device, context, meta) then return end
    if meta.name == "mpl_demand" then return measurement(device, "demand", context, value) end
    if meta.metering_kind then return measurement(device, meta.metering_kind, context, value) end
    return convert(value)
  end
end

register({
  profile = "plugs-easyiot-zb-mpl01",
  zcl_clusters = clusters,
  capability_commands = {
    {capability_id="statelessPowerToggleButton", command_name="setButton",
     mapping_name="mpl_toggle", argument_name="button"},
    {capability_id="concertmirror08464.mplTimedOn", command_name="turnOnFor",
     mapping_name="mpl_timed_on", argument_name="onTime"},
    {capability_id="concertmirror08464.mplTimedOn", command_name="waitAfterOff",
     mapping_name="mpl_off_wait", argument_name="offWaitTime"},
  },
  protocol_writers = {
    mpl_toggle = function(device, value, request)
      return value == "powerToggle" and command(device, 2, "", request.component)
    end,
    mpl_timed_on = function(device, value, request)
      local wait = request.args and request.args.offWaitTime
      return timed(device, value, wait == nil and 0 or wait, request)
    end,
    mpl_off_wait = function(device, value, request)
      return timed(device, 0, value, request)
    end,
  },
  runtime_start = function(device)
    device:emit_component_event({id="main"},
      capabilities.statelessPowerToggleButton.availablePowerToggleButtons({"powerToggle"}))
    return true
  end,
  configure = function(driver, device)
    for _, cluster in ipairs({ON, EM, SE}) do
      local ep = server(device, cluster)
      if ep then zcl.bind_cluster(device, cluster, driver.environment_info.hub_zigbee_eui, ep) end
    end
  end,
}, {
  family.create_fingerprint("easyiot", "ZB-MPL01"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zcs"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.plugs.easyiot_zb_mpl01", registrations = definitions, }
