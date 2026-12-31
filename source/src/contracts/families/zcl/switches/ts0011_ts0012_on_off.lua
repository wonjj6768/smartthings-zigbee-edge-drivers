local zcl = require "protocol.zcl"
local family = require "contracts.helpers.family"

local definitions, register = family.definition_registry()

local function relay(profile, components)
  local mappings = { zcl.tuya_magic_packet({ endpoint = 1 }) }
  for endpoint, component in ipairs(components) do
    mappings[#mappings + 1] = zcl.switch({
      endpoint = endpoint,
      component = component,
      configure_reporting = false,
      read_on_configure = true,
    })
  end

  return {
    profile = profile,
    zcl_clusters = mappings,
    configure = function(driver, device)
      for endpoint in ipairs(components) do
        zcl.bind_cluster(device, zcl.CLUSTER_ON_OFF, driver.environment_info.hub_zigbee_eui, endpoint)
      end
    end,
  }
end

register(relay("switches-switch-1", { "main" }), {
  family.create_fingerprint("_TZ3000_sqtauiry", "TS0011"),
})

register(relay("switches-switch-2", { "main", "switch2" }), {
  family.create_fingerprint("_TZ3000_5sssic9d", "TS0012"),
})

return { id = "zcl.switches.ts0011_ts0012_on_off", registrations = definitions, }
