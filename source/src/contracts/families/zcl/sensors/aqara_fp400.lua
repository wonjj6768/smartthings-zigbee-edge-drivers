-- Aqara FP400. Owner zcl-sensors-6-wonjj6768; ZHC 26.141.0 / 3602110.
local zcl = require "protocol.zcl"
local device_helpers = require "contracts.helpers.family"
local edge = require "contracts.helpers.aqara_fp400_edge"
local contract = require "contracts.helpers.aqara_fp400_contract"
local types = require "st.zigbee.data_types"
local definitions, register = device_helpers.definition_registry()
local mappings = {}
local wire_types = {Enum8 = types.Enum8, Uint8 = types.Uint8, Uint16 = types.Uint16,
    Boolean = types.Boolean, Bitmap8 = types.Bitmap8, ["OctetString length40"] = types.OctetString,
    ["ARRAY of STRUCT"] = types.Array, ["ARRAY(Uint8)"] = types.Array,
    ["STRUCT(Uint16,Uint16,Uint16)"] = types.Structure}

for _, route in ipairs(contract.routes) do
    if route.cluster and route.attribute_id then
        for _, ep in ipairs(route.endpoints) do
            local part = contract.component(ep)
            mappings[#mappings + 1] = zcl.cluster_attribute(route.cluster, route.attribute_id, {
                name = "observed_" .. route.key .. "_" .. part, endpoint = ep, component = part,
                read_only = true, read_on_configure = false, read_on_refresh = false,
                data_type = wire_types[route.wire_type],
                mfg_code = route.cluster >= 0xfc0a and 0x115f or nil,
                handler = function() end, -- exactly one emitter: validated family raw/scalar hook
            })
        end
    end
    if route.command then
        local writer_route = route
        for _, part in ipairs(route.components) do
            local writer_part = part
            mappings[#mappings + 1] = zcl.cluster_attribute(route.key == "identify" and 3 or route.cluster or 0xfc0c, nil, {
                name = route.mapping_name, component = writer_part,
                endpoint = contract.endpoint(writer_part),
                write_only = true, suppress_optimistic_state = true,
                read_on_configure = false, read_on_refresh = false,
                sender = function(device, _, value, context)
                    return edge.execute(device, writer_route.key, context, value)
                end,
            })
        end
    end
end

local family = {
    package_group = "aqara-fp400",
    profile = "sensors-aqara-fp400", magic_packet = false, initial_custom_state_query = false,
    query_on_announce = false, zcl_clusters = mappings, capability_commands = contract.capability_commands,
    component_to_endpoint = function(_, part) return contract.endpoint(part) end,
    endpoint_to_component = function(_, ep) return contract.component(ep) end,
    zigbee_message_handler = function(device, rx)
        edge.run(device, "message", function() return edge.message(device, rx) end)
    end,
    runtime_start = edge.start,
    configure = edge.configure,
    parent_refresh = edge.refresh,
    announce_handler = function(device)
        -- Refresh reported state; do not clear local policy or assume device settings.
        edge.refresh(device)
        return true
    end,
}
register(family, {device_helpers.create_fingerprint("Aqara", "lumi.models.4447_8295")})

return {id = "zcl.sensors.aqara_fp400", registrations = definitions,}
