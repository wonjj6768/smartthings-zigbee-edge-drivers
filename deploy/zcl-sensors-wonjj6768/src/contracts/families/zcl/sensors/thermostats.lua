local j,t=require"protocol.zcl",require"contracts.helpers.family"local m,h,z=t.create_fingerprint,require"st.capabilities",require"st.zigbee.data_types"
local p,g=t.definition_registry()
local function b(C,e)
e=e or{}
local function d()
return{endpoint=e.endpoint,component=e.component}
end
local c={e.temperature_measurement==true and j.temperature(d())or j.local_temperature(d()),j.heating_setpoint(d()),e.operating_state or j.thermostat_operating_state(d())}if e.system_mode~=false then
c[#c+1]=j.system_mode(d())end
if e.cooling==true then
c[#c+1]=j.cooling_setpoint(d())end
if e.fan==true then
c[#c+1]=j.fan_mode(d())end
if e.battery==true then
c[#c+1]=j.battery{endpoint=e.endpoint,component=e.component,scale=e.battery_scale}end
if e.battery_voltage==true then
c[#c+1]=j.battery_voltage(d())end
if e.humidity==true then
c[#c+1]=j.humidity(d())end
if e.power==true then
c[#c+1]=j.power()end
if e.energy==true then
c[#c+1]=j.energy()end
if e.current==true then
c[#c+1]=j.current()end
return{profile=C,zcl_clusters=c}
end
local B=b"thermostats-thermostat"
local function k()
return j.cluster_attribute(513,8,{name="thermostat_operating_state",data_type=z.Uint8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,reportable_change=1,
from_device=function(r)return r>=10 and"heating"or"idle"end,
emit=function(_,r)return h.thermostatOperatingState.thermostatOperatingState(r)end
})
end
local x=b("thermostats-thermostat-battery",{battery=true,operating_state=k()})
local function l(o)return o:get_endpoint(513)end
local w=b("thermostats-thermostat-battery",{battery=true,endpoint=l,component="main",operating_state=j.cluster_attribute(513,16656,{name="thermostat_operating_state",endpoint=l,component="main",mfg_code=4678,data_type=z.Enum8,read_only=true,read_on_configure=true,minimum_interval=1,maximum_interval=300,
from_device=function(r)return r==1 and"heating"or"idle"end,
emit=function(_,r)return h.thermostatOperatingState.thermostatOperatingState(r)end
})})
w.component_to_endpoint=function(o,v)
if v=="main"then return l(o)end
end
local f=b("thermostats-centralite-thermostat",{battery=true,cooling=true,fan=true})for _,y in ipairs(f.zcl_clusters)do
if y.name=="fan_mode"then
y.emit=function(_,r)
return h.airConditionerFanMode.fanMode(r)
end
end
end
f.capability_commands={{capability_id="airConditionerFanMode",command_name="setFanMode",mapping_name="fan_mode",argument_name="fanMode"}}
f.runtime_start=function(o)
o:emit_component_event({id="main"},h.airConditionerFanMode.supportedAcFanModes({"auto","on"},{visibility={displayed=false}}))
end local q=b("thermostats-schneider-room-thermostat-pending",{
battery=true,battery_scale=1,battery_voltage=true,humidity=true,system_mode=false,temperature_measurement=true})local a=b("thermostats-ecozy-thermostat",{battery=true,endpoint=3})a.thermostat_supported_modes={"off","auto","heat"}a.heating_setpoint_range={minimum=7,maximum=30,step=1,unit="C"}
a.runtime_start=function(o)
o:emit_component_event({id="main"},h.thermostatMode.supportedThermostatModes(a.thermostat_supported_modes,{visibility={displayed=false}}))o:emit_component_event({id="main"},h.thermostatHeatingSetpoint.heatingSetpointRange{value={minimum=a.heating_setpoint_range.minimum,maximum=a.heating_setpoint_range.maximum,step=a.heating_setpoint_range.step},unit=a.heating_setpoint_range.unit})
end
a.zcl_clusters[#a.zcl_clusters+1]=j.local_temperature_calibration{endpoint=3}a.zcl_clusters[#a.zcl_clusters+1]=j.pi_heating_demand{endpoint=3}local s,n,u,i=b("thermostats-thermostat-humidity-power-energy-current",{humidity=true,power=true,energy=true,current=true}),{profile="thermostats-schneider-heating-power-energy-pending",zcl_clusters={j.local_temperature{endpoint=1},j.heating_setpoint{endpoint=1},j.thermostat_operating_state{endpoint=1},j.system_mode{endpoint=1},j.power{endpoint=2},j.energy{endpoint=2}}},b("thermostats-fcu-thermostat",{endpoint=9,component="main",fan=true}),{profile="thermostats-hive-dual-thermostat-pending",zcl_clusters={}}for _,A in ipairs{5,6}do
local v=A==5 and"main"or"water"for _,y in ipairs(b("unused",{endpoint=A,component=v}).zcl_clusters)do
i.zcl_clusters[#i.zcl_clusters+1]=y
end
end
g(x,{m("Eurotronic","SPZB0001")})g(w,{m("Danfoss","0x0042"),m("Danfoss","0x0200"),m("Danfoss","0x0210"),m("Danfoss","0x0211"),m("Danfoss","0x8020"),m("Danfoss","0x8021"),m("Danfoss","0x8030"),m("Danfoss","0x8031"),m("Danfoss","0x8034"),m("Danfoss","0x8035"),m("Danfoss","0x8040"),m("Danfoss","0x8041")})g(f,{m("Centralite","3157100"),m("Centralite","3157100-E")})g(B,{m("Danfoss","devi_f"),m("devi","devi_f"),m("computime","PUMM01102")})g(q,{m("Schneider Electric","Thermostat")})g(a,{m("eCozy","Thermostat")})g(n,{m("Schneider Electric","CCTFR6700"),m("Schneider Electric","CCTFR6710")})g(s,{m("Namron","4566702"),m("Namron","4566703"),m("Namron","4512783"),m("Namron","4512784")})g(i,{m("Hive","SLR2d")})g(u,{m("Salus Controls","FC600NH")})g(b("thermostats-thermostat",{operating_state=k()}),{m("Sinopé","TH1320ZB-04")})j.attach_reporting_capabilities(p,{{1,"rpt-sxbj"},{2,"rpt-zyl"},{3,"rpt-zjoj"},{4,"rpt-dsh"},{5,"rpt-tza"},{6,"rpt-tpd"},{7,"rpt-cfc"},{8,"rpt-zdh"},{9,"rpt-suw",{zr020100005="LocalTemp",zr020100006="LocalTempTwo",zr020100125="HeatSet",zr020100126="HeatSetTwo",zr0201001c5="Mode",zr0201001c6="ModeTwo",zr020100295="State",zr020100296="StateTwo"}},{10,"rpt-fsr"},{11,"rpt-tvw"}})return{id="zcl.sensors.thermostats",registrations=p}
