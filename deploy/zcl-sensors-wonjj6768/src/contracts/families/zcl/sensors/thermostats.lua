local j,n,z="Danfoss",require"protocol.zcl",require"contracts.helpers.family"local s,g,r=z.create_fingerprint,require"st.capabilities",require"st.zigbee.data_types"
local t,k=z.definition_registry()
local function c(N,f)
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
return{profile=N,zcl_clusters=d}
end
local L=c"thermostats-thermostat"
local function p()
return n.cluster_attribute(513,8,{name="thermostat_operating_state",data_type=r.Uint8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,reportable_change=1,
from_device=function(i)return i>=10 and"heating"or"idle"end,
emit=function(_,i)return g.thermostatOperatingState.thermostatOperatingState(i)end
})
end
local l=c("thermostats-thermostat-battery",{battery=true,operating_state=p()})
local function q(b)return b:get_endpoint(513)end
local C=c("thermostats-thermostat-battery",{battery=true,endpoint=q,component="main",operating_state=n.cluster_attribute(513,16656,{name="thermostat_operating_state",endpoint=q,component="main",mfg_code=4678,data_type=r.Enum8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,
from_device=function(i)return i==1 and"heating"or"idle"end,
emit=function(_,i)return g.thermostatOperatingState.thermostatOperatingState(i)end
})})
C.component_to_endpoint=function(b,B)
if B=="main"then return q(b)end
end
local h=c("thermostats-centralite-thermostat",{battery=true,cooling=true,fan=true})for _,D in ipairs(h.zcl_clusters)do
if D.name=="fan_mode"then
D.emit=function(_,i)
return g.airConditionerFanMode.fanMode(i)
end
end
end
h.capability_commands={{capability_id="airConditionerFanMode",command_name="setFanMode",mapping_name="fan_mode",argument_name="fanMode"}}
h.runtime_start=function(b)
b:emit_component_event({id="main"},g.airConditionerFanMode.supportedAcFanModes({"auto","on"},{visibility={displayed=false}}))
end local u=c("thermostats-schneider-room-thermostat-pending",{
battery=true,battery_scale=1,battery_voltage=true,humidity=true,system_mode=false,temperature_measurement=true})local a=c("thermostats-ecozy-thermostat",{battery=true,endpoint=3})a.thermostat_supported_modes={"off","auto","heat"}a.heating_setpoint_range={minimum=7,maximum=30,step=1,unit="C"}
a.runtime_start=function(b)
b:emit_component_event({id="main"},g.thermostatMode.supportedThermostatModes(a.thermostat_supported_modes,{visibility={displayed=false}}))b:emit_component_event({id="main"},g.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=a.heating_setpoint_range.minimum,maximum=a.heating_setpoint_range.maximum,step=a.heating_setpoint_range.step},unit=a.heating_setpoint_range.unit})
end
a.zcl_clusters[#a.zcl_clusters+1]=n.local_temperature_calibration{endpoint=3}a.zcl_clusters[#a.zcl_clusters+1]=n.pi_heating_demand{endpoint=3}local y,m=c("thermostats-thermostat-humidity-power-energy-current",{humidity=true,power=true,energy=true,current=true}),{profile="thermostats-schneider-heating-power-energy-pending",zcl_clusters={n.local_temperature{endpoint=1},n.heating_setpoint{endpoint=1},n.thermostat_operating_state{endpoint=1},n.system_mode{endpoint=1},n.power{endpoint=2},n.energy{endpoint=2}}}do
local G=m.zcl_clusters[5]G.cluster_id=1794
G.attribute_id=1024
G.data_type=r.Int24
G.ignore_reported_scaler=true
G.from_device=function(i,b,M)
return n.scale_mapping_value(b,nil,i,{metering_kind="demand"},M)
end
end
local A,o=c("thermostats-fcu-thermostat",{endpoint=9,component="main",fan=true}),{profile="thermostats-hive-dual-thermostat-pending",zcl_clusters={}}for _,J in ipairs{5,6}do
local B=J==5 and"main"or"water"for _,D in ipairs(c("unused",{endpoint=J,component=B}).zcl_clusters)do
o.zcl_clusters[#o.zcl_clusters+1]=D
end
end
local F,v,H='eurotronic:host_flags','eurotronic:pending_mode',require'st.zigbee.cluster_base'
local function w(b)
return b:send(H.read_manufacturer_specific_attribute(b,513,16392,4151))~=false
end
local function x(b,E,I)
local i=(I&130)|1|(E=='off'and 32 or 16)if b:send(H.write_manufacturer_specific_attribute(b,513,16392,4151,r.Uint24,i))==false then return false end
w(b)return true
end
l.zcl_clusters[4]=n.cluster_attribute(513,16392,{name='system_mode',data_type=r.Uint24,mfg_code=4151,read_on_configure=true,configure_reporting=false,suppress_optimistic_state=true,
from_device=function(i,b)
b:set_field(F,i)local K=b:get_field(v)if K and x(b,K,i)then b:set_field(v,nil)end
return(i&48)~=0 and'off'or'heat'
end,
sender=function(b,_,E)
if E~='off'and E~='heat'and E~='auto'then return false end
local I=b:get_field(F)if I==nil then
b:set_field(v,E)return w(b)end
return x(b,E,I)
end,
emit=function(_,i)return g.thermostatMode.thermostatMode(i)end
})l.thermostat_supported_modes={'off','heat'}
l.runtime_start=function(b)
b:emit_component_event({id='main'},g.thermostatMode.supportedThermostatModes{'off','heat'})
end
k(l,{s("Eurotronic","SPZB0001")})k(C,{s(j,"0x0042"),s(j,"0x0200"),s(j,"0x0210"),s(j,"0x0211"),s(j,"0x8020"),s(j,"0x8021"),s(j,"0x8030"),s(j,"0x8031"),s(j,"0x8034"),s(j,"0x8035"),s(j,"0x8040"),s(j,"0x8041")})k(h,{s("Centralite","3157100"),s("Centralite","3157100-E")})k(L,{s(j,"devi_f"),s("devi","devi_f"),s("computime","PUMM01102")})k(u,{s("Schneider Electric","Thermostat")})k(a,{s("eCozy","Thermostat")})k(m,{s("Schneider Electric","CCTFR6700"),s("Schneider Electric","CCTFR6710")})k(y,{s("Namron","4566702"),s("Namron","4566703"),s("Namron","4512783"),s("Namron","4512784")})k(o,{s("Hive","SLR2d")})k(A,{s("Salus Controls","FC600NH")})k(c("thermostats-thermostat",{operating_state=p()}),{s("Sinopé","TH1320ZB-04")})n.attach_reporting_capabilities(t,{{1,"rpt-sxb"},{2,"rpt-zyl"},{3,"rpt-zjoj"},{4,"rpt-dsh"},{5,"rpt-tza"},{6,"rpt-tpd"},{7,"rpt-cfcx"},{8,"rpt-zdh"},{9,"rpt-suw",{zr020100005="LocalTemp",zr020100006="LocalTempTwo",zr020100125="HeatSet",zr020100126="HeatSetTwo",zr0201001c5="Mode",zr0201001c6="ModeTwo",zr020100295="State",zr020100296="StateTwo"}},{10,"rpt-fsr"},{11,"rpt-tvw"}})return{id="zcl.sensors.thermostats",registrations=t}
