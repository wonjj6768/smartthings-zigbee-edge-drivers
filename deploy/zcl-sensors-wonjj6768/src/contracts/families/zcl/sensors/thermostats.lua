local i,n,z="Danfoss",require"protocol.zcl",require"contracts.helpers.family"local q,g,t=z.create_fingerprint,require"st.capabilities",require"st.zigbee.data_types"
local s,j=z.definition_registry()
local function b(L,f)
f=f or{}
local function e()
return{endpoint=f.endpoint,component=f.component}
end
local d={f.temperature_measurement==true and n.temperature(e())or n.local_temperature(e()),n.heating_setpoint(e()),f.operating_state or n.thermostat_operating_state(e())}if f.system_mode~=false then
d[#d+1]=n.system_mode(e())end
if f.cooling==true then
d[#d+1]=n.cooling_setpoint(e())end
if f.fan==true then
d[#d+1]=n.fan_mode(e())end
if f.battery==true then
d[#d+1]=n.battery{endpoint=f.endpoint,component=f.component,scale=f.battery_scale}end
if f.battery_voltage==true then
d[#d+1]=n.battery_voltage(e())end
if f.humidity==true then
d[#d+1]=n.humidity(e())end
if f.power==true then
d[#d+1]=n.power()end
if f.energy==true then
d[#d+1]=n.energy()end
if f.current==true then
d[#d+1]=n.current()end
return{profile=L,zcl_clusters=d}
end
local K=b"thermostats-thermostat"
local function o()
return n.cluster_attribute(513,8,{name="thermostat_operating_state",data_type=t.Uint8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,reportable_change=1,
from_device=function(l)return l>=10 and"heating"or"idle"end,
emit=function(_,l)return g.thermostatOperatingState.thermostatOperatingState(l)end
})
end
local k=b("thermostats-thermostat-battery",{battery=true,operating_state=o()})
local function p(c)return c:get_endpoint(513)end
local C=b("thermostats-thermostat-battery",{battery=true,endpoint=p,component="main",operating_state=n.cluster_attribute(513,16656,{name="thermostat_operating_state",endpoint=p,component="main",mfg_code=4678,data_type=t.Enum8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,
from_device=function(l)return l==1 and"heating"or"idle"end,
emit=function(_,l)return g.thermostatOperatingState.thermostatOperatingState(l)end
})})
C.component_to_endpoint=function(c,B)
if B=="main"then return p(c)end
end
local h=b("thermostats-centralite-thermostat",{battery=true,cooling=true,fan=true})for _,D in ipairs(h.zcl_clusters)do
if D.name=="fan_mode"then
D.emit=function(_,l)
return g.airConditionerFanMode.fanMode(l)
end
end
end
h.capability_commands={{capability_id="airConditionerFanMode",command_name="setFanMode",mapping_name="fan_mode",argument_name="fanMode"}}
h.runtime_start=function(c)
c:emit_component_event({id="main"},g.airConditionerFanMode.supportedAcFanModes({"auto","on"},{visibility={displayed=false}}))
end local u=b("thermostats-schneider-room-thermostat-pending",{
battery=true,battery_scale=1,battery_voltage=true,humidity=true,system_mode=false,temperature_measurement=true})local a=b("thermostats-ecozy-thermostat",{battery=true,endpoint=3})a.thermostat_supported_modes={"off","auto","heat"}a.heating_setpoint_range={minimum=7,maximum=30,step=1,unit="C"}
a.runtime_start=function(c)
c:emit_component_event({id="main"},g.thermostatMode.supportedThermostatModes(a.thermostat_supported_modes,{visibility={displayed=false}}))c:emit_component_event({id="main"},g.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=a.heating_setpoint_range.minimum,maximum=a.heating_setpoint_range.maximum,step=a.heating_setpoint_range.step},unit=a.heating_setpoint_range.unit})
end
a.zcl_clusters[#a.zcl_clusters+1]=n.local_temperature_calibration{endpoint=3}a.zcl_clusters[#a.zcl_clusters+1]=n.pi_heating_demand{endpoint=3}local y,r,A,m=b("thermostats-thermostat-humidity-power-energy-current",{humidity=true,power=true,energy=true,current=true}),{profile="thermostats-schneider-heating-power-energy-pending",zcl_clusters={n.local_temperature{endpoint=1},n.heating_setpoint{endpoint=1},n.thermostat_operating_state{endpoint=1},n.system_mode{endpoint=1},n.power{endpoint=2},n.energy{endpoint=2}}},b("thermostats-fcu-thermostat",{endpoint=9,component="main",fan=true}),{profile="thermostats-hive-dual-thermostat-pending",zcl_clusters={}}for _,I in ipairs{5,6}do
local B=I==5 and"main"or"water"for _,D in ipairs(b("unused",{endpoint=I,component=B}).zcl_clusters)do
m.zcl_clusters[#m.zcl_clusters+1]=D
end
end
local F,v,G='eurotronic:host_flags','eurotronic:pending_mode',require'st.zigbee.cluster_base'
local function w(c)
return c:send(G.read_manufacturer_specific_attribute(c,513,16392,4151))~=false
end
local function x(c,E,H)
local l=(H&130)|1|(E=='off'and 32 or 16)if c:send(G.write_manufacturer_specific_attribute(c,513,16392,4151,t.Uint24,l))==false then return false end
w(c)return true
end
k.zcl_clusters[4]=n.cluster_attribute(513,16392,{name='system_mode',data_type=t.Uint24,mfg_code=4151,read_on_configure=true,configure_reporting=false,suppress_optimistic_state=true,
from_device=function(l,c)
c:set_field(F,l)local J=c:get_field(v)if J and x(c,J,l)then c:set_field(v,nil)end
return(l&48)~=0 and'off'or'heat'
end,
sender=function(c,_,E)
if E~='off'and E~='heat'and E~='auto'then return false end
local H=c:get_field(F)if H==nil then
c:set_field(v,E)return w(c)end
return x(c,E,H)
end,
emit=function(_,l)return g.thermostatMode.thermostatMode(l)end
})k.thermostat_supported_modes={'off','heat'}
k.runtime_start=function(c)
c:emit_component_event({id='main'},g.thermostatMode.supportedThermostatModes{'off','heat'})
end
j(k,{q("Eurotronic","SPZB0001")})j(C,{q(i,"0x0042"),q(i,"0x0200"),q(i,"0x0210"),q(i,"0x0211"),q(i,"0x8020"),q(i,"0x8021"),q(i,"0x8030"),q(i,"0x8031"),q(i,"0x8034"),q(i,"0x8035"),q(i,"0x8040"),q(i,"0x8041")})j(h,{q("Centralite","3157100"),q("Centralite","3157100-E")})j(K,{q(i,"devi_f"),q("devi","devi_f"),q("computime","PUMM01102")})j(u,{q("Schneider Electric","Thermostat")})j(a,{q("eCozy","Thermostat")})j(r,{q("Schneider Electric","CCTFR6700"),q("Schneider Electric","CCTFR6710")})j(y,{q("Namron","4566702"),q("Namron","4566703"),q("Namron","4512783"),q("Namron","4512784")})j(m,{q("Hive","SLR2d")})j(A,{q("Salus Controls","FC600NH")})j(b("thermostats-thermostat",{operating_state=o()}),{q("Sinopé","TH1320ZB-04")})n.attach_reporting_capabilities(s,{{1,"rpt-sxb"},{2,"rpt-zyl"},{3,"rpt-zjoj"},{4,"rpt-dsh"},{5,"rpt-tza"},{6,"rpt-tpd"},{7,"rpt-cfc"},{8,"rpt-zdh"},{9,"rpt-suw",{zr020100005="LocalTemp",zr020100006="LocalTempTwo",zr020100125="HeatSet",zr020100126="HeatSetTwo",zr0201001c5="Mode",zr0201001c6="ModeTwo",zr020100295="State",zr020100296="StateTwo"}},{10,"rpt-fsr"},{11,"rpt-tvw"}})return{id="zcl.sensors.thermostats",registrations=s}
