local h,l,b,c,g=require"protocol.tuya",require"protocol.zcl",require"st.zigbee.data_types",require"capabilities.events.all",require"contracts.helpers.family"local f,i=g.definition_registry()
local function e(a,_,k)
if k.datatype==h.DP_TYPE_VALUE and k.length==4 and a>=1 and a<=300 then
return a
end
end
local function d(a,_,k)
if k.datatype==h.DP_TYPE_VALUE and k.length==4 then
return a
end
end
i({profile="safety-presence-ekaza-ts0225-girier",magic_packet=true,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,refresh_state_query=false,time_start="off",datapoints={h.dp_numeric(101,{name="girier_ts0225_presence_delay",endpoint=1,command_id=h.SEND_DATA,transaction=256,field=false,suppress_optimistic_state=true,from_device=e,emit=c.girierTs0225PresenceDelay and c.girierTs0225PresenceDelay()}),h.dp_numeric(104,{name="girier_ts0225_illuminance_raw",endpoint=1,read_only=true,field=false,from_device=d,emit=c.girierTs0225IlluminanceRaw and c.girierTs0225IlluminanceRaw()})},zcl_clusters={l.motion{name="girier_ts0225_presence",endpoint=1,read_only=true,configure_reporting=false,emit=c.presence()},l.cluster_attribute(57346,57355,{name="girier_ts0225_detection_distance",endpoint=1,data_type=b.Uint16,write_type=b.Uint16,read_on_configure=true,suppress_optimistic_state=true,
from_device=function(a,_,j)
if j.typed_value.ID==b.Uint16.ID and a>=1 and a<=6 then
return a
end
end,
emit=c.girierTs0225DetectionDistance and c.girierTs0225DetectionDistance()})}},{g.create_fingerprint("_TZ3210_eep3fewj","TS0225"),g.create_fingerprint("_TZ3210_ekjc2rzh","TS0225")})return{id="zcl.sensors.ekaza_ts0225_girier",registrations=f}
