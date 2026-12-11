local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local data_types = require "st.zigbee.data_types"
local wire = require "contracts.helpers.third_reality_dual_wire"
local codec = require "contracts.helpers.third_reality_dual_codec"

local definitions, register = family.definition_registry()
local clusters, commands = {}, {}
local channels = {
  {
    endpoint = 1, component = "main", word = "One", suffix = "one",
    power_on = emit.thirdDualPowerOnOne(), energy_reset = emit.thirdDualEnergyResetOne(),
    metering_only = emit.thirdDualMeteringOnlyOne(), countdown_off = emit.thirdDualCountdownOffOne(),
    countdown_on = emit.thirdDualCountdownOnOne(), frequency = emit.thirdDualFrequencyOne(),
    power_factor = emit.thirdDualPowerFactorOne(),
  },
  {
    endpoint = 2, component = "switch2", word = "Two", suffix = "two",
    power_on = emit.thirdDualPowerOnTwo(), energy_reset = emit.thirdDualEnergyResetTwo(),
    metering_only = emit.thirdDualMeteringOnlyTwo(), countdown_off = emit.thirdDualCountdownOffTwo(),
    countdown_on = emit.thirdDualCountdownOnTwo(), frequency = emit.thirdDualFrequencyTwo(),
    power_factor = emit.thirdDualPowerFactorTwo(),
  },
}

local function add(mapping) clusters[#clusters + 1] = mapping end

for _, channel in ipairs(channels) do
  local endpoint, component = channel.endpoint, channel.component
  local function setting(name, capability, attribute_name, cluster, attribute, datatype, lookup, minimum, maximum, state_maximum)
    local mapping_name = "third_dual_" .. name .. "_" .. channel.suffix
    add(wire.setting({
      name = mapping_name, emit = channel[name], endpoint = endpoint, component = component,
      cluster = cluster, attribute = attribute, datatype = datatype,
      manufacturer = cluster == 0xFF03 and 0x1407 or nil,
      lookup = lookup, minimum = minimum, maximum = maximum, state_maximum = state_maximum,
    }))
    -- Family-owned raw arguments bypass the shared custom numeric clamp, especially for countdowns.
    commands[#commands + 1] = {
      capability_id = "concertmirror08464.thirdDual" .. capability .. channel.word,
      command_name = "set" .. attribute_name:sub(1, 1):upper() .. attribute_name:sub(2),
      argument_name = attribute_name, mapping_name = mapping_name,
    }
  end
  add(zcl.switch({
    endpoint = endpoint, component = component, data_type = data_types.Boolean,
    minimum_interval = 0, maximum_interval = 65000, reportable_change = 1,
    read_on_configure = true, suppress_optimistic_state = true,
  }))
  for _, item in ipairs({ { zcl.power, 5 }, { zcl.current, 0.05 }, { zcl.voltage, 5 } }) do
    add(item[1]({
      endpoint = endpoint, component = component, scale = 1, use_reported_unity_scaler = true,
      minimum_interval = 10, maximum_interval = 65000, physical_reportable_change = item[2],
      read_on_configure = true, poll_interval = 0,
    }))
  end
  add(zcl.energy({
    endpoint = endpoint, component = component, data_type = data_types.Uint48,
    scale = 1000, ignore_reported_scaler = true, poll_interval = 0,
    minimum_interval = 10, maximum_interval = 65000, reportable_change = 100,
    read_on_configure = true,
  }))
  add(zcl.cluster_attribute(0x0B04, 0x0300, {
    name = "third_dual_frequency_" .. channel.suffix, endpoint = endpoint, component = component,
    data_type = data_types.Uint16, metering_kind = "frequency", scale = 1, use_reported_unity_scaler = true,
    read_only = true, read_on_configure = true, minimum_interval = 10, maximum_interval = 65000,
    physical_reportable_change = 1, emit = channel.frequency,
  }))
  add(zcl.cluster_attribute(0x0B04, 0x0510, {
    name = "third_dual_power_factor_" .. channel.suffix, endpoint = endpoint, component = component,
    data_type = data_types.Int8, read_only = true, read_on_configure = true,
    minimum_interval = 10, maximum_interval = 65000, reportable_change = 10,
    from_device = codec.power_factor, emit = channel.power_factor,
  }))
  setting("power_on", "PowerOn", "powerOnBehavior", 0x0006, 0x4003, data_types.Enum8,
    { off = 0, on = 1, toggle = 2, previous = 255 })
  setting("energy_reset", "EnergyReset", "resetTotalEnergy", 0xFF03, 0x0000, data_types.Uint8, { Reset = 1 })
  setting("metering_only", "MeteringOnly", "meteringOnlyMode", 0xFF03, 0x0050, data_types.Uint8, { off = 0, on = 1 })
  setting("countdown_off", "CountdownOff", "countdownToTurnOff", 0xFF03, 0x0001, data_types.Uint16, nil, 0, 60000, 65535)
  setting("countdown_on", "CountdownOn", "countdownToTurnOn", 0xFF03, 0x0002, data_types.Uint16, nil, 0, 60000, 65535)
end

-- Latest ZHC 3602110 Basic/FF01 declares no manufacturer code. Gen3's 0x1407 is not inherited.
add(wire.setting({
  name = "third_dual_led_brightness", emit = emit.thirdDualLedBrightness(),
  endpoint = 1, component = "main", cluster = 0x0000, attribute = 0xFF01,
  datatype = data_types.Uint8, minimum = 0, maximum = 100,
}))
commands[#commands + 1] = {
  capability_id = "concertmirror08464.thirdDualLedBrightness", command_name = "setLedBrightness",
  argument_name = "ledBrightness", mapping_name = "third_dual_led_brightness",
}
for _, mapping in ipairs(clusters) do wire.guard_mapping(mapping) end

register({
  profile = "plugs-third-reality-dual",
  package_group = "zcl-plugs",
  component_to_endpoint_map = { main = 1, switch2 = 2 },
  endpoint_to_component_map = { [1] = "main", [2] = "switch2" },
  zcl_clusters = clusters,
  capability_commands = commands,
  configure = function(driver, device)
    for endpoint = 1, 2 do
      for _, cluster in ipairs({ 0x0006, 0x0B04, 0x0702 }) do
        zcl.bind_cluster(device, cluster, driver.environment_info.hub_zigbee_eui, endpoint)
      end
    end
  end,
}, {
  family.create_fingerprint("Third Reality, Inc", "3RDP01072Z"),
  family.create_fingerprint("Third Reality, Inc", "3RWP01073Z"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-zyd", {zr000600001 = "Switch", zr000600002 = "SwitchTwo", zr070200001 = "Energy", zr070200002 = "EnergyTwo", zr0b0403001 = "Frequency", zr0b0403002 = "FrequencyTwo", zr0b0405051 = "Voltage", zr0b0405052 = "VoltageTwo", zr0b0405081 = "Current", zr0b0405082 = "CurrentTwo", zr0b04050b1 = "Power", zr0b04050b2 = "PowerTwo"}},
})
-- ZCL REPORTING CAPABILITIES END

return {
  id = "zcl.plugs.third_reality_dual",
  registrations = definitions,
}
