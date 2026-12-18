-- SONOFF S60ZBTPF, issue 63. ZHC sonoff.ts: on_off_clear_electricity,
-- customClusterEwelink (mA, mV, mW), and Simple Metering (kWh).
local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local types = require "st.zigbee.data_types"
local caps = require "st.capabilities"

local definitions, register = family.definition_registry()
local ON_OFF, EWELINK, METERING = 0x0006, 0xFC11, 0x0702
local switch = emit.switch()

local function valid(context, datatype)
  local typed = context.typed_value
  if type(typed) == "table" and typed.ID ~= datatype.ID then return false end
  local rx = context.zb_rx
  if not rx then return true end
  local h = rx.body.zcl_header
  return rx.address_header.src_endpoint.value == 1 and rx.address_header.profile.value == 0x0104
    and h.frame_ctrl:get_frame_type() == 0 and h.frame_ctrl:is_direction_set()
    and not h.frame_ctrl:is_mfg_specific_set() and (h.cmd.value == 0x0A or h.cmd.value == 0x01)
end

local function relay(value, _, context)
  if not valid(context, types.Boolean) then return end
  if value == 1 or value == true then return true end
  if value == 0 or value == false then return false end
end

-- The device can continue sending its last nonzero readings after Off.
-- Clear both immediately without manufacturing a power response timestamp.
local function relay_events(device, on)
  local event = switch(device, on)
  if on then return event end
  return {event, caps.currentMeasurement.current({value=0, unit="A"}),
    caps.powerMeter.power({value=0, unit="W"})}
end

local function measurement(attribute, kind, event)
  return zcl.cluster_attribute(EWELINK, attribute, {
    name = kind, metering_kind = kind, emit = event, endpoint = 1, component = "main",
    data_type = types.Uint32, read_only = true, scale = 1000, ignore_reported_scaler = true,
    read_on_configure = true, read_on_refresh = true, poll_interval = 300,
    from_device = function(value, device, context)
      if not valid(context, types.Uint32) or context.raw_value == 0xffffffff then return end
      if kind ~= "voltage" and device:get_latest_state("main", "switch", "switch") ~= "on" then return 0 end
      return value
    end,
  })
end
local frame_factor
local function summation(_, device, context)
  if not valid(context, types.Uint48) or context.raw_value == 0xffffffffffff then return end
  local factor = frame_factor(device, context.zb_rx)
  local value = factor and context.raw_value * factor or zcl.scale_mapping_value(
    device, nil, context.raw_value, {metering_kind="summation"}, context)
  -- Preserve integral Uint48 readings through API16 JSON float formatting.
  return math.tointeger(value) or value
end

register({
  profile = "plugs-switch-power-energy-voltage-current",
  zcl_clusters = {
    zcl.switch({endpoint=1, component="main", data_type=types.Boolean, read_on_configure=true,
      minimum_interval=1, maximum_interval=1800, suppress_optimistic_state=true,
      from_device=relay, emit=relay_events}),
    measurement(0x7004, "current", emit.current()),
    measurement(0x7005, "voltage", emit.voltage()),
    measurement(0x7006, "power", emit.power()),
    zcl.energy({endpoint=1, component="main", read_only=true, data_type=types.Uint48,
      minimum_interval=5, maximum_interval=3600, reportable_change=257, from_device=summation}),
  },
  configure = function(driver, device)
    -- Switch and summation are configured by the standard reporting path.
    zcl.bind_cluster(device, EWELINK, driver.environment_info.hub_zigbee_eui, 1)
    for _, attribute in ipairs({0x7004, 0x7006}) do
      zcl.configure_reporting(device, {cluster=EWELINK, attribute=attribute, data_type=types.Uint32,
        minimum_interval=10, maximum_interval=65000,
        reportable_change=types.Uint32(attribute == 0x7004 and 2 or 1)}, 1)
    end
  end,
}, {family.create_fingerprint("SONOFF", "S60ZBTPF")})

-- Consult all valid 0702 records before computing this sample, even if 0000
-- precedes its scalers. Leave persistence and later frames to zcl_common.
frame_factor = function(device, rx)
  if not rx or not rx.address_header.cluster or rx.address_header.cluster.value ~= METERING then return end
  local body = rx.body.zcl_body
  local records = body and body.attr_records
  if not records or #records < 2 then return end
  local m, d
  for _, rec in ipairs(records) do
    local id = rec.attr_id.value
    if id == 0x0301 or id == 0x0302 then
      local status = rec.status and rec.status.value
      local t = rec.data_type and rec.data_type.value
      local n = rec.data and rec.data.value
      if (status == 0 or (status == nil and rx.body.zcl_header.cmd.value == 0x0A))
          and (t == 0x22 or t == 0x2A) and type(n) == "number" then
        if id == 0x0301 then m = n else d = n end
      end
    end
  end
  if m == nil and d == nil then return end
  m = m or device:get_field("_zcl_metering:energy:multiplier:1") or device:get_field("_simple_metering_multiplier")
  d = d or device:get_field("_zcl_metering:energy:divisor:1") or device:get_field("_simple_metering_divisor")
  return type(m) == "number" and m ~= 0 and type(d) == "number" and d ~= 0 and m / d or 1
end

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-ssj"},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.plugs.sonoff_s60zbtpf", registrations = definitions, }
