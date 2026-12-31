local i,d=require"protocol.zcl",require"contracts.helpers.family"local f,e=d.definition_registry()
local function h(j,c)
local b={i.tuya_magic_packet{endpoint=1}}for a,g in ipairs(c)do
b[#b+1]=i.switch{endpoint=a,component=g,configure_reporting=false,read_on_configure=true}end
return{profile=j,zcl_clusters=b,
configure=function(l,k)
for a in ipairs(c)do
i.bind_cluster(k,i.CLUSTER_ON_OFF,l.environment_info.hub_zigbee_eui,a)end
end
}
end
e(h("switches-switch-1",{"main"}),{d.create_fingerprint("_TZ3000_sqtauiry","TS0011")})e(h("switches-switch-2",{"main","switch2"}),{d.create_fingerprint("_TZ3000_5sssic9d","TS0012")})return{id="zcl.switches.ts0011_ts0012_on_off",registrations=f}
