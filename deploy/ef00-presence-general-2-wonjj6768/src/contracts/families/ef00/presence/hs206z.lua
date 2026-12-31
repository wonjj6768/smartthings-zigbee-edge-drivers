local h,m,g,d,j=require"protocol.tuya",require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00_presence"local e=h.converter
local b,c=j.isolated_definition_registry(d.definition_registry)
local function a(i,f)
return j.register_presence_definition(c,i,f)
end
local l={profile="safety-presence-hs206z",package_group="presence-general-2",magic_packet=true,mcu_version_request_on_configure=false,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,time_start="off",zcl_clusters={m.motion{endpoint=1,emit=g.presence(),read_only=true,read_on_configure=false},m.battery{endpoint=1,read_only=true,read_on_configure=true,minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(n,_,k)
if k.raw_value~=255 then return n end
end
}},datapoints={h.dp_presence(1,{read_only=true,emit=g.presence(),converter=e.true_false0()}),h.dp_numeric(3,{name="hs206z_battery_state",read_only=true,receive_datatypes={2,4},emit=g.hs208zBatteryState(),converter=e.lookup_from_to{low=0,middle=1,high=2}}),h.dp_battery(4,{read_only=true,emit=g.battery()}),h.dp_numeric(9,{name="hs208z_pir_sensitivity",receive_datatypes={2,4},emit=g.hs208zPirSensitivity(),converter=e.lookup_from_to{low=0,middle=1,high=2}}),h.dp_numeric(12,{name="hs208z_pir_delay",emit=g.hs208zPirDelay()})}}a(l,{d.create_fingerprint("_TZD200_rdbronta","TS0202")})m.attach_reporting_capabilities(b,{{1,"rpt-tox"}})return{id="ef00.presence.hs206z",registrations=b}
