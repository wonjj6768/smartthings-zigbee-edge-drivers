local family = require "contracts.helpers.family"
local zcl = require "protocol.zcl"

local registrations, register = family.definition_registry()

local on_off_actions = { [0] = "off", [1] = "on", [2] = "toggle", [0x40] = "off" }
local cover_actions = { [0] = "open", [1] = "close", [2] = "stop" }
local output_clusters = { [0x0006] = true, [0x0008] = true, [0x0102] = true }

local function resolve_action(rx, cluster, command)
  local frame = rx.body.zcl_header.frame_ctrl
  if frame:is_direction_set() or frame:is_mfg_specific_set() then
    return nil, nil, true
  end

  if cluster == zcl.CLUSTER_ON_OFF then
    return on_off_actions[command], "main", true
  elseif cluster == zcl.CLUSTER_WINDOW_COVERING then
    return cover_actions[command], "main", true
  end

  -- The shared Level Control decoder handles all four WithOnOff variants.
  return nil, "main", cluster ~= zcl.CLUSTER_LEVEL_CONTROL
end

register({
  profile = "controls-vimar-remote",
  magic_packet = false,
  initial_custom_state_query = false,
  advanced_remote = true,
  zcl_clusters = {},
  unprefixed_remote_actions = true,
  remote_action_emit_name = "vimarRemoteAction",
  standard_action_metadata_emit_names = {
    action_group = "vimarRemoteActionGroup",
    action_level = "vimarRemoteActionLevel",
    action_transition_time = "vimarRemoteActionTransition",
    action_rate = "vimarRemoteActionRate",
    action_step_size = "vimarRemoteActionStepSize",
  },
  standard_command_action_resolver = resolve_action,
  configure = function(driver, device)
    for _, endpoint in pairs(device.zigbee_endpoints) do
      for _, cluster in ipairs(endpoint.client_clusters or {}) do
        if output_clusters[cluster] then
          zcl.bind_cluster(device, cluster, driver.environment_info.hub_zigbee_eui, endpoint.id)
        end
      end
    end
  end,
}, { family.create_fingerprint("Vimar", "RemoteControl_v1.0") })

return {
  id = "zcl.controls.vimar_remote",
  registrations = registrations,
}
