local f,c,g,E,I=require"st.capabilities",require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00"local u,D=E.definition_registry()
local function b(y,k,o,F,p,i)
return{name=y,emit=i,signed=k<0,
from_device=function(a)
local q=a/p
if i==nil or(q>=k and q<=o
and(a-k*p)%(F*p)==0)then
return q
end
end,
to_device=function(a)
if type(a)~="number"or not(a>=k and a<=o)then return nil end
local C=a*p
local r=math.floor(C+0.5)if math.abs(C-r)>1e-8 or(r-k*p)%(F*p)~=0 then
return nil
end
return r
end
}
end
local function m(a)
if a>=0x80000000 then return a-4294967296 end
return a
end
local function n(a)
return(a:gsub("[\128-\255]",function(H)
return utf8.char(H:byte())
end))
end
local function t(a)
return a/10
end
local function h(y,v,i,B)
return{name=y,read_only=true,
from_device=function(a,_,s)
if a==nil or s.datatype~=v then return nil end
if v~=c.DP_TYPE_STRING and s.length>4 then return nil end
if B then return B(a)end
return a
end,
emit=i}
end
local z=b("current_heating_setpoint",5,35,0.5,10)
z.emit=function(w,a)
return g.heating_setpoint"C"(w,a)
end
local function l(k,o,i)
return function(w,a)
if a>=k and a<=o then return i(w,a)end
end
end
local function j(J,y,A,x,i)
return c.dp_binary(J,{name=y,emit=i,
from_device=function(_,_,s)
if s.datatype~=c.DP_TYPE_BOOL then return nil end
if s.value_bytes=="\1"then return A end
if s.value_bytes=="\0"then return x end
end,
to_device=function(a)
if a==A then return true end
if a==x then return false end
end
})
end
D({profile="thermostats-sv60-tvr",package_group="trv-2",magic_packet=true,query_on_configure=false,time_start="off",capability_commands={{capability_id="concertmirror08464.sv60Mode",command_name="setMode",argument_name="mode",mapping_name="mode"},{capability_id="concertmirror08464.sv60ChildLock",command_name="setChildLock",argument_name="childLock",mapping_name="child_lock"},{capability_id="concertmirror08464.sv60WindowDetection",command_name="setWindowDetection",argument_name="windowDetection",mapping_name="window_check"},{capability_id="concertmirror08464.sv60UpperTemperature",command_name="setUpperTemperature",argument_name="upperTemperature",mapping_name="upper_temp"},{capability_id="concertmirror08464.sv60LowerTemperature",command_name="setLowerTemperature",argument_name="lowerTemperature",mapping_name="lower_temp"},{capability_id="concertmirror08464.sv60TemperatureCorrection",command_name="setTemperatureCorrection",argument_name="temperatureCorrection",mapping_name="temp_correction"},{capability_id="concertmirror08464.sv60Brightness",command_name="setBrightness",argument_name="brightness",mapping_name="brightness"},{capability_id="concertmirror08464.sv60ScreenOrientation",command_name="setScreenOrientation",argument_name="screenOrientation",mapping_name="screen_orientation"},{capability_id="concertmirror08464.sv60VacationDuration",command_name="setVacationDuration",argument_name="vacationDuration",mapping_name="vacation_duration"},{capability_id="concertmirror08464.sv60BoostDuration",command_name="setBoostDuration",argument_name="boostDuration",mapping_name="boost_duration"},{capability_id="concertmirror08464.sv60ComfortTemperature",command_name="setComfortTemperature",argument_name="comfortTemperature",mapping_name="comfort_set_temp"},{capability_id="concertmirror08464.sv60EcoTemperature",command_name="setEcoTemperature",argument_name="ecoTemperature",mapping_name="eco_set_temp"},{capability_id="concertmirror08464.sv60AntifreezeTemperature",command_name="setAntifreezeTemperature",argument_name="antifreezeTemperature",mapping_name="antifreeze_set_temp"},{capability_id="concertmirror08464.sv60AntifreezeEnabled",command_name="setAntifreezeEnabled",argument_name="antifreezeEnabled",mapping_name="antifreeze_enabled"}},c.dp_enum(2,{name="mode",emit=g.sv60Mode(),lookup={Standby=0,Anti_forst=1,eco=2,Comfort=3,auto=4,on=5}}),c.dp_enum(3,{name="valve_work_state_raw",read_only=true,emit=l(0,1,g.sv60ValveWorkCode())}),c.dp_current_heating_setpoint(4,z),c.dp_local_temperature(5,{scale=10,read_only=true,emit=g.temperature"C"}),c.dp_battery(6,{read_only=true,emit=g.battery()}),j(7,"child_lock","locked","unlocked",g.sv60ChildLock()),c.dp_numeric(9,b("upper_temp",20,35,0.5,10,g.sv60UpperTemperature())),c.dp_numeric(10,b("lower_temp",5,15,0.5,10,g.sv60LowerTemperature())),j(14,"window_check","on","off",g.sv60WindowDetection()),c.dp_enum(15,{name="window_state_raw",read_only=true,emit=l(0,1,g.sv60WindowStateCode())}),c.dp_local_temperature_calibration(47,b("temp_correction",-10,10,0.1,10,g.sv60TemperatureCorrection())),
c.dp_string(109,h("mfg_model",c.DP_TYPE_STRING,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60MfgModel",1)return d.mfgModel{value=a}
end,n)),
c.dp_enum(110,{name="motor_thrust_raw",read_only=true,emit=g.sv60MotorThrustCode()}),c.dp_enum(111,{name="brightness",emit=g.sv60Brightness(),lookup={high=0,mid=1,low=2}}),
c.dp_numeric(112,h("app_command_timestamp",c.DP_TYPE_VALUE,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60AppTimestampRaw",1)return d.appTimestampRaw{value=a}
end)),
c.dp_enum(113,{name="screen_orientation",emit=g.sv60ScreenOrientation(),lookup={up=0,down=1,left=2,right=3}}),c.dp_numeric(114,{name="valve_open_degree",scale=10,read_only=true,emit=l(0,100,g.sv60ValveOpening())}),
c.dp_numeric(115,h("switch_wrap",c.DP_TYPE_VALUE,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60SwitchWrap",1)return d.switchWrap{value=a}
end,t)),
c.dp_string(116,h("motor_data",c.DP_TYPE_STRING,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60MotorData",1)return d.motorData{value=a}
end,n)),
c.dp_numeric(117,b("vacation_duration",0,364,1,1,g.sv60VacationDuration())),c.dp_numeric(118,b("boost_duration",0,120,1,1,g.sv60BoostDuration())),c.dp_comfort_temperature(119,b("comfort_set_temp",5,35,0.5,10,g.sv60ComfortTemperature())),c.dp_eco_temperature(120,b("eco_set_temp",5,35,0.5,10,g.sv60EcoTemperature())),c.dp_numeric(121,b("antifreeze_set_temp",0.5,35,0.5,10,g.sv60AntifreezeTemperature())),j(122,"antifreeze_enabled","on","off",g.sv60AntifreezeEnabled()),
c.dp_numeric(124,h("temporary_start_time",c.DP_TYPE_VALUE,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60TemporaryStartRaw",1)return d.temporaryStartRaw{value=a}
end)),
c.dp_bitmap(125,h("support_features",c.DP_TYPE_BITMAP,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60SupportFeatureMask",1)return d.supportFeatureMask{value=a}
end,m)),
c.dp_bitmap(126,h("app_features",c.DP_TYPE_BITMAP,function(_,a)
local d=f.get_capability_definition("concertmirror08464.sv60AppFeatureMask",1)return d.appFeatureMask{value=a}
end,m)),
c.dp_enum(127,{name="system_mode_raw",read_only=true,emit=g.sv60SystemModeCode()})},I.ts0601_fingerprints{"_TZE204_wo2axd51"})return{id="ef00.thermostats.sv60_tvr",registrations=u}
