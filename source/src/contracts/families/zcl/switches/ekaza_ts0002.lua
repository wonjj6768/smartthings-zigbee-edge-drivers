local zcl = require "protocol.zcl"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"
local device_helpers = require "contracts.helpers.zcl"
local device_management = require "st.zigbee.device_management"

local definitions, register = family.definition_registry()

local function configure(driver, device)
  for endpoint = 1, 2 do
    device:send(device_management.build_bind_request(
      device, zcl.CLUSTER_ON_OFF, driver.environment_info.hub_zigbee_eui, endpoint))
  end
end

local ekaza = {
  profile = "switches-ekaza-ts0002",
  zcl_clusters = zcl.multi_switch(2),
}
device_helpers.append_clusters(ekaza.zcl_clusters, zcl.tuya_magic_packet())
device_helpers.append_clusters(ekaza.zcl_clusters,
  zcl.countdown_timer({
    endpoint = 1, component = "main", name = "nfzb2_countdown_one",
    emit = emit.nfzbTwoCountdownOne(),
  }),
  zcl.countdown_timer({
    endpoint = 2, component = "switch2", name = "nfzb2_countdown_two",
    emit = emit.nfzbTwoCountdownTwo(),
  }))
ekaza.configure = configure

register(ekaza, {
  family.create_fingerprint("_TZ3000_hznzbl0x", "TS0002"),
})

-- ZCL REPORTING CAPABILITIES BEGIN
zcl.attach_reporting_capabilities(definitions, {
  {1, "rpt-tpk", {zr000600001 = "Switch", zr000600002 = "SwitchTwo"}},
})
-- ZCL REPORTING CAPABILITIES END

return { id = "zcl.switches.ekaza_ts0002", registrations = definitions, }
