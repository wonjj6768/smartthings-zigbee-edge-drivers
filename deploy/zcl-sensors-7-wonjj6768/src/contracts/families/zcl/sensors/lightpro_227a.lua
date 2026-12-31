local j,g,l,i,a,h=require"protocol.zcl",require"contracts.helpers.family",require"capabilities.events.all",require"st.zigbee.data_types",require"contracts.helpers.ias_motion_settings",require"st.capabilities"local c,e=g.definition_registry()
local function b(_,o)
return o and h.batteryLevel.battery.critical()or h.batteryLevel.battery.normal()
end
local function f()
local m,k={[0]="high",[1]="medium",[2]="low"},{high=0,medium=1,low=2}return j.cluster_attribute(1280,19,{name="ih_rt_two_sensitivity",endpoint=1,data_type=i.Uint8,write_type=i.Uint8,emit=l.ihRtTwoSensitivity(),read_on_configure=false,
from_device=function(p)return m[p]end,
to_device=function(n)return k[n]end
})
end
local d={profile="safety-motion-tamper-battery-low-battery-voltage-ih012-pending",magic_packet=false,parent_refresh=a.refresh,zcl_clusters={f(),a.keep_time(l.ihRtTwoKeepTime(),"ih_rt_two_keep_time"),a.passive(j.motion{endpoint=1}),a.passive(j.tamper{endpoint=1}),a.passive(j.battery_low{endpoint=1,read_only=true,emit=b}),a.battery_alarm(b),a.battery(true),a.voltage()}}e(d,{g.create_fingerprint("_TZ3000_qdnrzbd3","TS0202")})j.attach_reporting_capabilities(c,{{1,"rpt-thv"}})return{id="zcl.sensors.lightpro_227a",registrations=c}
