local e,l,h,a,b=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.zcl",require"st.zigbee.device_management"local c,j=h.definition_registry()
local function f(k,g)
for i=1,2 do
g:send(b.build_bind_request(g,e.CLUSTER_ON_OFF,k.environment_info.hub_zigbee_eui,i))end
end
local d={profile="switches-ekaza-ts0002",zcl_clusters=e.multi_switch(2)}a.append_clusters(d.zcl_clusters,e.tuya_magic_packet())a.append_clusters(d.zcl_clusters,e.countdown_timer{endpoint=1,component="main",name="nfzb2_countdown_one",emit=l.nfzbTwoCountdownOne()},e.countdown_timer{endpoint=2,component="switch2",name="nfzb2_countdown_two",emit=l.nfzbTwoCountdownTwo()})d.configure=f
j(d,{h.create_fingerprint("_TZ3000_hznzbl0x","TS0002")})e.attach_reporting_capabilities(c,{{1,"rpt-tpk",{zr000600001="Switch",zr000600002="SwitchTwo"}}})return{id="zcl.switches.ekaza_ts0002",registrations=c}
