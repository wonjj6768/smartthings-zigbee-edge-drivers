local p,g,n,k=require"contracts.helpers.family",require"contracts.helpers.ias_motion_settings",require"protocol.zcl",require"st.capabilities"local b,s=p.definition_registry()local r="concertmirror08464."
local function m(suffix,c,d,t)
local v=r .."zp01"..suffix
local i=t(function(_,u)
local o=k.get_capability_definition(v,1)return o[c](u)
end,d)
i.suppress_optimistic_state=true
i.read_on_refresh=false
return i,{capability_id=v,command_name="set"..suffix,attribute_name=c,argument_name=c,mapping_name=d}
end
local l,h=m("Sensitivity","sensitivity","zp01_sensitivity",g.sensitivity)local q,j=m("KeepTime","keepTime","zp01_keep_time",g.keep_time)local e=g.passive(n.battery_low{endpoint=1})s({profile="sensors-tuya-zp01",magic_packet=false,capability_commands={h,j},zcl_clusters={g.passive(n.motion{endpoint=1}),g.passive(n.tamper{endpoint=1}),e,g.battery_alarm(e.emit),g.battery(true),g.voltage(),l,q},
parent_refresh=function(f,a)
a.zcl_refresh_before_read_all(f,a)g.refresh(f)n.read_named_attribute(f,a.zcl_clusters,"battery",{endpoint=1})n.read_named_attribute(f,a.zcl_clusters,"battery_voltage",{endpoint=1})
end
},{p.create_fingerprint("_TZ3040_o4mkahkc","TS0202")})n.attach_reporting_capabilities(b,{{1,"rpt-tlm"}})return{id="zcl.sensors.zp01",registrations=b}
