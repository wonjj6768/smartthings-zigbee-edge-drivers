local g,k,u="Danfoss",require"protocol.zcl",require"contracts.helpers.family"local n,i,A=u.create_fingerprint,require"st.capabilities",require"st.zigbee.data_types"
local q,h=u.definition_registry()
local function b(D,e)
e=e or{}
local function d()
return{endpoint=e.endpoint,component=e.component}
end
local c={e.temperature_measurement==true and k.temperature(d())or k.local_temperature(d()),k.heating_setpoint(d()),e.operating_state or k.thermostat_operating_state(d())}if e.system_mode~=false then
c[#c+1]=k.system_mode(d())end
if e.cooling==true then
c[#c+1]=k.cooling_setpoint(d())end
if e.fan==true then
c[#c+1]=k.fan_mode(d())end
if e.battery==true then
c[#c+1]=k.battery{endpoint=e.endpoint,component=e.component,scale=e.battery_scale}end
if e.battery_voltage==true then
c[#c+1]=k.battery_voltage(d())end
if e.humidity==true then
c[#c+1]=k.humidity(d())end
if e.power==true then
c[#c+1]=k.power()end
if e.energy==true then
c[#c+1]=k.energy()end
if e.current==true then
c[#c+1]=k.current()end
return{profile=D,zcl_clusters=c}
end
local C=b"thermostats-thermostat"
local function l()
return k.cluster_attribute(513,8,{name="thermostat_operating_state",data_type=A.Uint8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,reportable_change=1,
from_device=function(s)return s>=10 and"heating"or"idle"end,
emit=function(_,s)return i.thermostatOperatingState.thermostatOperatingState(s)end
})
end
local y=b("thermostats-thermostat-battery",{battery=true,operating_state=l()})
local function m(p)return p:get_endpoint(513)end
local x=b("thermostats-thermostat-battery",{battery=true,endpoint=m,component="main",operating_state=k.cluster_attribute(513,16656,{name="thermostat_operating_state",endpoint=m,component="main",mfg_code=4678,data_type=A.Enum8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,
from_device=function(s)return s==1 and"heating"or"idle"end,
emit=function(_,s)return i.thermostatOperatingState.thermostatOperatingState(s)end
})})
x.component_to_endpoint=function(p,w)
if w=="main"then return m(p)end
end
local f=b("thermostats-centralite-thermostat",{battery=true,cooling=true,fan=true})for _,z in ipairs(f.zcl_clusters)do
if z.name=="fan_mode"then
z.emit=function(_,s)
return i.airConditionerFanMode.fanMode(s)
end
end
end
f.capability_commands={{capability_id="airConditionerFanMode",command_name="setFanMode",mapping_name="fan_mode",argument_name="fanMode"}}
f.runtime_start=function(p)
p:emit_component_event({id="main"},i.airConditionerFanMode.supportedAcFanModes({"auto","on"},{visibility={displayed=false}}))
end local r=b("thermostats-schneider-room-thermostat-pending",{
battery=true,battery_scale=1,battery_voltage=true,humidity=true,system_mode=false,temperature_measurement=true})local a=b("thermostats-ecozy-thermostat",{battery=true,endpoint=3})a.thermostat_supported_modes={"off","auto","heat"}a.heating_setpoint_range={minimum=7,maximum=30,step=1,unit="C"}
a.runtime_start=function(p)
p:emit_component_event({id="main"},i.thermostatMode.supportedThermostatModes(a.thermostat_supported_modes,{visibility={displayed=false}}))p:emit_component_event({id="main"},i.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=a.heating_setpoint_range.minimum,maximum=a.heating_setpoint_range.maximum,step=a.heating_setpoint_range.step},unit=a.heating_setpoint_range.unit})
end
a.zcl_clusters[#a.zcl_clusters+1]=k.local_temperature_calibration{endpoint=3}a.zcl_clusters[#a.zcl_clusters+1]=k.pi_heating_demand{endpoint=3}local t,o,v,j=b("thermostats-thermostat-humidity-power-energy-current",{humidity=true,power=true,energy=true,current=true}),{profile="thermostats-schneider-heating-power-energy-pending",zcl_clusters={k.local_temperature{endpoint=1},k.heating_setpoint{endpoint=1},k.thermostat_operating_state{endpoint=1},k.system_mode{endpoint=1},k.power{endpoint=2},k.energy{endpoint=2}}},b("thermostats-fcu-thermostat",{endpoint=9,component="main",fan=true}),{profile="thermostats-hive-dual-thermostat-pending",zcl_clusters={}}for _,B in ipairs{5,6}do
local w=B==5 and"main"or"water"for _,z in ipairs(b("unused",{endpoint=B,component=w}).zcl_clusters)do
j.zcl_clusters[#j.zcl_clusters+1]=z
end
end
h(y,{n("Eurotronic","SPZB0001")})h(x,{n(g,"0x0042"),n(g,"0x0200"),n(g,"0x0210"),n(g,"0x0211"),n(g,"0x8020"),n(g,"0x8021"),n(g,"0x8030"),n(g,"0x8031"),n(g,"0x8034"),n(g,"0x8035"),n(g,"0x8040"),n(g,"0x8041")})h(f,{n("Centralite","3157100"),n("Centralite","3157100-E")})h(C,{n(g,"devi_f"),n("devi","devi_f"),n("computime","PUMM01102")})h(r,{n("Schneider Electric","Thermostat")})h(a,{n("eCozy","Thermostat")})h(o,{n("Schneider Electric","CCTFR6700"),n("Schneider Electric","CCTFR6710")})h(t,{n("Namron","4566702"),n("Namron","4566703"),n("Namron","4512783"),n("Namron","4512784")})h(j,{n("Hive","SLR2d")})h(v,{n("Salus Controls","FC600NH")})h(b("thermostats-thermostat",{operating_state=l()}),{n("Sinopé","TH1320ZB-04")})k.attach_reporting_capabilities(q,{{1,"rpt-sxbj"},{2,"rpt-zyl"},{3,"rpt-zjoj"},{4,"rpt-dsh"},{5,"rpt-tza"},{6,"rpt-tpd"},{7,"rpt-cfc"},{8,"rpt-zdh"},{9,"rpt-suw",{zr020100005="LocalTemp",zr020100006="LocalTempTwo",zr020100125="HeatSet",zr020100126="HeatSetTwo",zr0201001c5="Mode",zr0201001c6="ModeTwo",zr020100295="State",zr020100296="StateTwo"}},{10,"rpt-fsr"},{11,"rpt-tvw"}})return{id="zcl.sensors.thermostats",registrations=q}
