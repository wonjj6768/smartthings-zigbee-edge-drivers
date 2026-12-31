local p,ab,L,aj,az=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.device_management",require"st.zigbee.zcl.clusters"local o=p.converter
local ag,B=L.definition_registry()
local function H(capability_id)
return assert(ab[capability_id],"missing Wave19 valve emitter: "..capability_id)()
end
local function q(ap,aP)
ap.datapoints[#ap.datapoints+1]=aP
end
local function C(dp,ac,capability_id,N)
return p.dp_numeric(dp,{name=ac,emit=H(capability_id),read_only=N==true,transaction=1})
end
local function aG(dp,ac,capability_id,aU,N,aK,R)
return p.dp_enum(dp,{name=ac,emit=H(capability_id),converter=o.lookup_from_to(aU),read_only=N==true,write_only=aK==true,suppress_optimistic_state=R==true,transaction=1})
end
local function Z(dp,ac,capability_id,N)
return p.dp_binary(dp,{name=ac,emit=H(capability_id),converter=o.lookup_from_to{ON=true,OFF=false},read_only=N==true,transaction=1})
end
local d={profile="valves-wave19-frankever-fk-bv05",package_group="wave19-valve",magic_packet=true,query_on_configure=false,time_start="off",datapoints={}}q(d,p.dp_on_off(1,{name="switch",emit=ab.switch(),transaction=1}))q(d,C(2,"frank_bv_five_threshold","frankBvFiveThreshold",false))q(d,C(3,"frank_bv_five_position","frankBvFivePosition",true))q(d,p.dp_numeric(5,{name="frank_bv_last_volume",emit=ab.frankBvLastVolume"L",
converter=o.from_only(function(b)return b/10 end),
read_only=true,transaction=1}))q(d,p.dp_bitmap(4,{name="frank_bv_fault",emit=ab.frankBvFault(),read_only=true,
converter=o.from_only(function(b)return b==0 and"clear"or"detected"end)
}))q(d,p.dp_binary(114,{name="frank_bv_temp_alarm",emit=ab.frankBvTempAlarm(),read_only=true,converter=o.lookup_from_to{clear=false,detected=true}}))q(d,p.dp_binary(115,{name="frank_bv_water_alarm",emit=ab.frankBvWaterAlarm(),read_only=true,converter=o.lookup_from_to{clear=false,detected=true}}))q(d,C(6,"frank_bv_five_water_total","frankBvFiveWaterTotal",true))q(d,aG(10,"frank_bv_five_weather_delay","frankBvFiveWeatherDelay",{cancel=0,["24h"]=1,["48h"]=2,["72h"]=3},false))q(d,C(11,"frank_bv_five_countdown","frankBvFiveCountdown",false))q(d,p.dp_numeric(22,{name="water_temperature",emit=ab.temperature"C",read_only=true,transaction=1}))q(d,aG(101,"frank_bv_five_leak_state","frankBvFiveLeakState",{water_leakage_yes=0,water_leakage_no=1},true))q(d,Z(102,"frank_bv_five_single_limit_enabled","frankBvFiveSingleLimitEnabled",false))q(d,C(103,"frank_bv_five_single_limit_volume","frankBvFiveSingleLimitVolume",false))q(d,Z(104,"frank_bv_five_daily_limit_enabled","frankBvFiveDailyLimitEnabled",false))q(d,C(105,"frank_bv_five_daily_limit_volume","frankBvFiveDailyLimitVolume",false))q(d,Z(106,"frank_bv_five_volume_alarm_enabled","frankBvFiveVolumeAlarmEnabled",false))q(d,C(107,"frank_bv_five_volume_alarm","frankBvFiveVolumeAlarm",false))q(d,Z(108,"frank_bv_five_temp_alarm_enabled","frankBvFiveTempAlarmEnabled",false))q(d,C(109,"frank_bv_five_temp_alarm_max","frankBvFiveTempAlarmMax",false))q(d,aG(110,"frank_bv_five_power_off_state","frankBvFivePowerOffState",{off=0,on=1,maintain=2},false))q(d,Z(112,"frank_bv_five_creep_enabled","frankBvFiveCreepEnabled",false))q(d,C(113,"frank_bv_five_temp_alarm_min","frankBvFiveTempAlarmMin",false))B(d,{L.create_fingerprint("_TZE200_nbqnmkee","TS0601")})
local function ak(a)
if type(a)~="table"then return nil end
a.__wave19_lidl_fields=a.__wave19_lidl_fields or{}return a.__wave19_lidl_fields
end
local function c(a,aL,b,aQ)
if type(a)=="table"and type(a.set_field)=="function"then
a:set_field(aL,b,{persist=aQ==true})else
local ah=ak(a)if ah~=nil then ah[aL]=b end
end
end
local function f(a,aL)
if type(a)=="table"and type(a.get_field)=="function"then
return a:get_field(aL)end
local ah=ak(a)return ah~=nil and ah[aL]or nil
end
local function w(b,X)
if type(b)=="string"then return string.byte(b,X)end
if type(b)=="table"then
local am=b[X]if type(am)=="table"and am.value~=nil then am=am.value end
return tonumber(am)end
return nil
end
local function ao(b,aF,aE)
b=tonumber(b)if b==nil then return nil end
if b<aF then return aF end
if b>aE then return aE end
return b
end
local T,k,m,v,j,i,A="__wave19_lidl_state","__wave19_lidl_time_left","__wave19_lidl_schedule_mode","__wave19_lidl_schedule_periodic","__wave19_lidl_schedule_timer","__wave19_lidl_active_slot","__wave19_lidl_initial_frost_reset_scheduled"
local function E(day)
return"__wave19_lidl_weekday_"..day
end
local function e(l,aH)
return string.format("__wave19_lidl_slot_%d_%s",l,aH)
end
local W,day_capability_suffix,slot_words={"monday","tuesday","wednesday","thursday","friday","saturday","sunday"},{"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"},{"One","Two","Three","Four","Five","Six"}
local function P(a)
local s=f(a,j)if s~=nil then a.thread:cancel_timer(s)end
c(a,j,nil,false)
end
local function aa(a,b)
if type(a)~="table"or type(a.emit_event)~="function"then return end
local aO=H"lidlPsbzsTimeLeft"(a,b)if aO~=nil then a:emit_event(aO)end
end
local function V(a,S)
P(a)if type(a)~="table"or type(a.thread)~="table"or type(a.thread.call_with_delay)~="function"or S<=1 then return end
local O=S
local function aT()
O=O-1
if O<=0 then
c(a,k,0,false)c(a,j,nil,false)return
end
c(a,k,O,false)aa(a,O)local s=a.thread:call_with_delay(60,aT,"Lidl watering schedule time left")c(a,j,s,false)
end
local s=a.thread:call_with_delay(60,aT,"Lidl watering schedule time left")c(a,j,s,false)
end
local function ai(a)
if f(a,m)=="OFF"then
c(a,i,nil,false)return nil
end
local an=f(a,i)if an~=nil then
if os.time()<an.ends_at and f(a,e(an.slot,"enabled"))=="ON"then
return an.slot
end
c(a,i,nil,false)end
local aV=os.date"*t"for l=1,6 do
if f(a,e(l,"enabled"))=="ON"and f(a,e(l,"start_hour"))==aV.hour
and f(a,e(l,"start_minute"))==aV.min then
local s,D,iterations=f(a,e(l,"timer"))or 1,f(a,e(l,"pause"))or 0,f(a,e(l,"iterations"))or 1


c(a,i,{slot=l,ends_at=os.time()+(s*iterations+D*(iterations-1))*60},false)return l
end
end
return nil
end
local ay,K=ab.switch(),H"lidlPsbzsTimeLeft"
local function af(a,b,at,as)
local y,aN=b==true or tonumber(b)==1,f(a,T)
c(a,T,y,false)local M,al={},ay(a,y,at,as)if al~=nil then M[#M+1]=al end
if not y then
P(a)c(a,k,0,false)local aw=K(a,0,at,as)if aw~=nil then M[#M+1]=aw end
elseif aN~=true then
local Y=f(a,k)if Y~=nil and Y>0 then
c(a,i,nil,false)elseif Y==nil or Y==0 then
local l=ai(a)if l~=nil then
local S=f(a,e(l,"timer"))or 1
c(a,k,S,false)local aw=K(a,S,at,as)if aw~=nil then M[#M+1]=aw end
V(a,S)end
end
end
return M[1]~=nil and M or nil
end
local F={profile="valves-wave19-lidl-psbzs-a-one",package_group="wave19-valve",magic_packet=true,query_on_configure=false,force_time_updates=true,time_start="1970",datapoints={}}q(F,p.dp_binary(1,{name="switch",emit=af,suppress_optimistic_state=true,transaction=1,
to_device=function(b,a)
if b=="off"or b==false then
c(a,i,nil,false)end
return b=="on"or b==true
end
}))q(F,C(5,"lidl_psbzs_timer","lidlPsbzsTimer",false))q(F,p.dp_numeric(6,{name="lidl_psbzs_time_left",read_only=true,transaction=1,
converter=o.from_only(function(b,a)
local g=tonumber(b)if g~=nil then c(a,k,g,false)end
return g
end),
emit=K}))q(F,p.dp_numeric(11,{name="battery",read_only=true,transaction=1,emit=ab.battery()}))q(F,Z(108,"lidl_psbzs_frost_lock","lidlPsbzsFrostLock",true))q(F,aG(109,"lidl_psbzs_reset_frost_lock","lidlPsbzsResetFrostLock",{RESET=0},false,true,true))q(F,p.dp_binary(108,{name="lidl_psbzs_frost_reset_internal",write_only=true,converter=o.lookup_from_to{OFF=false},transaction=1}))
local function I(b,a)
local aI,z=w(b,1),w(b,2)if aI==nil or z==nil then return nil end
local Q=aI==0
local ae=z==0 and"OFF"or(Q and"WEEKDAY"or"PERIODIC")c(a,m,ae,true)c(a,v,Q and 0 or z,true)for X,day in ipairs(W)do
local y=Q and((z)&(2 ^(X-1)))~=0
c(a,E(day),y and"ON"or"OFF",true)end
return{mode=ae,periodic=Q and 0 or z}
end
q(F,p.dp_raw(107,{name="lidl_psbzs_schedule_mode",read_only=true,
converter=o.from_only(function(b,a)
local x=I(b,a)return x~=nil and x.mode or nil
end),
emit=H"lidlPsbzsScheduleMode"}))q(F,p.dp_raw(107,{name="lidl_psbzs_schedule_periodic",
converter=o.from_only(function(b,a)
local x=I(b,a)return x~=nil and x.periodic or nil
end),
emit=H"lidlPsbzsSchedulePeriodic"}))for X,day in ipairs(W)do
local current_day,capability_id=day,"lidlPsbzs"..day_capability_suffix[X]
q(F,p.dp_raw(107,{name="lidl_psbzs_"..current_day,
converter=o.from_only(function(b,a)
if I(b,a)==nil then return nil end
return f(a,E(current_day))
end),
emit=H(capability_id)}))end
local aq={{field="enabled",capability="Enabled",kind="enum"},{field="start_hour",capability="StartHour",kind="numeric"},{field="start_minute",capability="StartMinute",kind="numeric"},{field="timer",capability="Timer",kind="numeric"},{field="pause",capability="Pause",kind="numeric"},{field="iterations",capability="Iterations",kind="numeric"}}
local function aB(b,a,l)
if w(b,10)==nil then return nil end
local x={enabled=w(b,1)==1 and"ON"or"OFF",start_hour=ao(w(b,2),0,23),start_minute=ao(w(b,3),0,59),timer=ao((w(b,4)or 0)*60+(w(b,5)or 0),1,599),pause=ao((w(b,7)or 0)*60+(w(b,8)or 0),0,599),iterations=ao(w(b,10),1,9)}for aH,am in pairs(x)do c(a,e(l,aH),am,true)end
return x
end
for l=1,6 do
for _,spec in ipairs(aq)do
local G,ad=l,spec.field

local ax,capability_id=string.format("lidl_psbzs_slot_%s_%s",string.lower(slot_words[G]),ad),"lidlPsbzsSlot"..slot_words[G]..spec.capability
q(F,p.dp_raw(100+G,{name=ax,
converter=o.from_only(function(b,a)
local x=aB(b,a,G)return x~=nil and x[ad]or nil
end),
emit=H(capability_id)}))end
end
local function U(a,b)
local g=tonumber(b)if g==nil or g<0 or g>7 then return nil end
g=math.floor(g)local aI=g>0 and 1 or 0
c(a,v,g,true)c(a,m,g>0 and"PERIODIC"or"OFF",true)return{{dp=107,datatype=p.DP_TYPE_RAW,value=string.char(aI,g)}}
end
local function au(day)
return function(a,b)
if b~="ON"and b~="OFF"then return nil end
c(a,E(day),b,true)local mask=0
for X,ac in ipairs(W)do
if f(a,E(ac))=="ON"then mask=mask+2 ^(X-1)end
end
c(a,m,mask==0 and"OFF"or"WEEKDAY",true)return{{dp=107,datatype=p.DP_TYPE_RAW,value=string.char(0,mask)}}
end
end
local function aC(l,t)
return function(a,b)
local y,u,start_minute,s,D,iterations=f(a,e(l,"enabled"))or"OFF",f(a,e(l,"start_hour"))or 23,f(a,e(l,"start_minute"))or 59,f(a,e(l,"timer"))or 1,f(a,e(l,"pause"))or 0,f(a,e(l,"iterations"))or 1




if t=="enabled"then y=b
elseif t=="start_hour"then u=tonumber(b)elseif t=="start_minute"then start_minute=tonumber(b)elseif t=="timer"then s=tonumber(b)elseif t=="pause"then D=tonumber(b)elseif t=="iterations"then iterations=tonumber(b)end
if(y~="ON"and y~="OFF")or u==nil or u<0 or u>23
or start_minute==nil or start_minute<0 or start_minute>59
or s==nil or s<1 or s>599
or D==nil or D<0 or D>599
or iterations==nil or iterations<1 or iterations>9
or(iterations>1 and D==0)then return nil end
u,start_minute=math.floor(u),math.floor(start_minute)s,D,iterations=math.floor(s),math.floor(D),math.floor(iterations)c(a,e(l,"enabled"),y,true)c(a,e(l,"start_hour"),u,true)c(a,e(l,"start_minute"),start_minute,true)c(a,e(l,"timer"),s,true)c(a,e(l,"pause"),D,true)c(a,e(l,"iterations"),iterations,true)return{{dp=100+l,datatype=p.DP_TYPE_RAW,value=string.char(y=="ON"and 1 or 0,u,start_minute,math.floor(s/60),s%60,0,math.floor(D/60),D%60,0,iterations)}}
end
end
local J=p.build_named_map(F.datapoints,"name")J.lidl_psbzs_schedule_periodic=U
for _,day in ipairs(W)do J["lidl_psbzs_"..day]=au(day)end
for l=1,6 do
for _,spec in ipairs(aq)do
local ac=string.format("lidl_psbzs_slot_%s_%s",string.lower(slot_words[l]),spec.field)J[ac]=aC(l,spec.field)end
end
F.named_mapping={named_mappings=J}
F.configure=function(aS,a)
a:send(aj.build_bind_request(a,6,aS.environment_info.hub_zigbee_eui,1))a:send(az.OnOff.attributes.OnOff:configure_reporting(a,0,65535):to_endpoint(1))if not f(a,A)and type(a.thread)=="table"and type(a.thread.call_with_delay)=="function"then
c(a,A,true,true)
a.thread:call_with_delay(10,function()
p.send_datapoint(a,109,p.DP_TYPE_BOOL,false,p.SET_DATA,false,1)p.send_named_mapping(a,J,"lidl_psbzs_frost_reset_internal","OFF")
end,"Lidl frost state initialization")
end
end
B(F,{L.create_fingerprint("_TZE200_htnnfasr","TS0601")})return{id="ef00.valves.wave19",registrations=ag}
