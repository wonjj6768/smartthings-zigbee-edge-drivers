local f,e,j=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family"local d=f.converter
local H,n=j.definition_registry()
local function g(l,y)
if type(l)=="table"then
local O={}for aj,m in pairs(l)do
O[aj]=m
end
if O.query_on_configure==nil then
O.query_on_configure=true
end
n(O,y)return
end
n({datapoints=l,query_on_configure=true},y)
end
local I={profile="sensors-liquid-level-872wz",force_time_updates=true,time_start="1970",datapoints={f.dp_enum(1,{name="liquid_state",emit=e.liquid_state(),read_only=true,converter=d.from_only(d.lookup_value{[0]="normal",[1]="low",[2]="high"})}),f.dp_numeric(2,{name="liquid_depth",emit=e.wls872LiquidDepth(),read_only=true,converter=d.divide_by_pair(100)}),f.dp_numeric(7,{name="max_set",emit=e.wls872MaximumPercent()}),f.dp_numeric(8,{name="min_set",emit=e.wls872MinimumPercent()}),f.dp_binary(9,{name="silent_mode",emit=e.wls872SilentMode(),converter=d.lookup_from_to{on=true,off=false}}),f.dp_numeric(19,{name="installation_height",emit=e.wls872InstallationHeight(),converter=d.divide_by_pair(100)}),f.dp_numeric(21,{name="liquid_depth_max",emit=e.wls872MaximumDepth(),converter=d.divide_by_pair(100)}),f.dp_numeric(22,{name="liquid_level_percent",emit=e.liquid_level_percent(),read_only=true}),f.dp_numeric(27,{name="alarm_time",emit=e.wls872AlarmDuration()})},query_on_configure=true}g(I,{j.create_fingerprint("_TZE204_7yyuo8sr","TS0601")})local o,K,z,k,Q="__me201wz_pending_state",2,{persist=false},{persist=true},{[0]="normal",[1]="low",[2]="high"}

local function v(i)
if i.datatype==K then
return i.signed_value
end
return i.value
end
local function p(b,s)
local Y=s.frame
if Y.me201wz==nil then
Y.me201wz={state={liquid_depth=b:get_field"liquid_depth",liquid_level_percent=b:get_field"liquid_level_percent",liquid_state=b:get_field"liquid_state",installation_height=b:get_field"installation_height",liquid_depth_max=b:get_field"liquid_depth_max",min_set=b:get_field"min_set",max_set=b:get_field"max_set"}}end
return Y.me201wz
end
local function R(b,a,L)
local V,U,ad,ac=a.liquid_depth,a.liquid_level_percent,L.installation_height,false


if V~=nil then
if V<0 or(ad~=nil and V>ad)then
ac=true
end
end
if ac then
a.liquid_depth,a.liquid_level_percent,a.liquid_state=nil,nil,nil
return a
end
local N,M,C=L.min_set,L.max_set,U

if C==nil then C=L.liquid_level_percent end
if N==nil or M==nil or C==nil then return a end
local function T(m)
return(m=="low"and C<=N+1)or(m=="high"and C>=M-1)or(m=="normal"and C>=N-1 and C<=M+1)
end
if a.liquid_state~=nil and not T(a.liquid_state)then
b:set_field(o,a.liquid_state,z)a.liquid_state=nil
elseif a.liquid_state==nil and U~=nil then
local J=b:get_field(o)if J~=nil and J~=L.liquid_state and T(J)then
a.liquid_state=J
end
end
if a.liquid_state~=nil then
b:set_field(o,nil,z)end
return a
end
local function h(_,b,_,s)
local A=p(b,s)if A.result==nil then
local t={}for _,i in ipairs(s.frame.datapoints)do
if i.dp==1 or i.dp==2 or i.dp==21 or i.dp==22 then
t[i.dp]=v(i)end
end
local a={}if t[1]~=nil then a.liquid_state=Q[t[1]]end
if t[2]~=nil then a.liquid_depth=t[2]/100 end
if t[22]~=nil then a.liquid_level_percent=t[22]end
if b:get_manufacturer()=="_TZE284_mxujdmxo"and a.liquid_depth~=nil then
local G=t[21]~=nil and t[21]/100 or A.state.liquid_depth_max
if type(G)=="number"and G>0 then
a.liquid_level_percent=math.max(0,math.min(100,math.floor(a.liquid_depth/G*100+0.5)))end
end
A.result=R(b,a,A.state)end
return A.result
end
local function u(Z,W,S)
return function(b,a,_,s)
local A=p(b,s)if A.emitted then return end
A.emitted=true
local w={}if a.liquid_state~=nil then
b:set_field("liquid_state",a.liquid_state,k)w[#w+1]=Z(b,a.liquid_state)end
if a.liquid_depth~=nil then
b:set_field("liquid_depth",a.liquid_depth,k)w[#w+1]=W(b,a.liquid_depth)end
if a.liquid_level_percent~=nil then
b:set_field("liquid_level_percent",a.liquid_level_percent,k)w[#w+1]=S(b,a.liquid_level_percent)end
if #w>0 then return w end
end
end
local function c(dp,ah,X,ag,af,P)
local function ab(m)
if type(m)~="number"or m~=m or m<ag or m>af then return end
if P==1 and m%1~=0 then return end
local ae=m*P
local B=math.floor(ae+0.5)if math.abs(ae-B)>0.0000001 then return end
return B
end
return f.dp_numeric(dp,{name=ah,emit=X,persist=true,
from_device=function(_,b,i,s)
p(b,s)return v(i)/P
end,
to_device=ab,
optimistic_value=function(m,b)
local B=ab(m)if B==nil then return end
local aa=B/P
b:set_field(ah,aa,k)return aa
end
})
end
local function x(_,_,i)
return v(i)/10
end
local q,r=u(e.me201LiquidState(),e.me201DepthV2(),e.me201LevelPercent()),u(e.me202LiquidState(),e.me202DepthV2(),e.me202LevelPercent())local D={profile="sensors-liquid-level-me201wz",force_time_updates=true,time_start="off",datapoints={f.dp_enum(1,{name="liquid_state",field=false,emit=q,read_only=true,from_device=h}),f.dp_numeric(2,{name="liquid_depth",field=false,emit=q,read_only=true,from_device=h}),f.dp_numeric(5,{name="voltage",emit=e.voltage(),read_only=true,from_device=x}),c(7,"max_set",e.me201MaximumPercentV2(),0,100,1),c(8,"min_set",e.me201MinimumPercentV2(),0,100,1),c(19,"installation_height",e.me201InstallationHeightV2(),0.1,5,100),c(21,"liquid_depth_max",e.me201MaximumDepthV2(),0.1,5,100),f.dp_numeric(22,{name="liquid_level_percent",field=false,emit=q,read_only=true,from_device=h}),f.dp_binary(24,{name="relay_switch",emit=e.me201RelaySwitch(),converter=d.lookup_from_to{on=true,off=false}}),f.dp_binary(101,{name="pump_mode",emit=e.me201PumpMode(),converter=d.lookup_from_to{supply=true,drainage=false}}),f.dp_binary(102,{name="pump_control",emit=e.me201PumpControl(),converter=d.lookup_from_to{auto=true,manual=false}}),f.dp_string(103,{name="version",emit=e.me201Version(),read_only=true})},query_on_configure=true}g(D,{j.create_fingerprint("_TZE284_kyyu8rbj","TS0601")})local F={profile="sensors-liquid-level-tlc2206",force_time_updates=true,time_start="1970",datapoints={f.dp_enum(1,{name="liquid_state",emit=e.liquid_state(),read_only=true,converter=d.from_only(d.lookup_value{[0]="normal",[1]="low",[2]="high"})}),f.dp_numeric(2,{name="liquid_depth",emit=e.tlc2206LiquidDepth(),read_only=true,converter=d.divide_by_pair(100)}),f.dp_numeric(7,{name="max_set",emit=e.tlc2206MaximumPercent()}),f.dp_numeric(8,{name="min_set",emit=e.tlc2206MinimumPercent()}),f.dp_numeric(19,{name="installation_height",emit=e.tlc2206InstallationHeight(),converter=d.divide_by_pair(1000)}),f.dp_numeric(21,{name="liquid_depth_max",emit=e.tlc2206MaximumDepth(),converter=d.divide_by_pair(1000)}),f.dp_numeric(22,{name="liquid_level_percent",emit=e.liquid_level_percent(),read_only=true})},query_on_configure=true}g(F,{j.create_fingerprint("_TZE200_lvkk0hdg","TS0601")})local E={profile="sensors-liquid-level-me202wz",force_time_updates=true,time_start="off",datapoints={f.dp_enum(1,{name="liquid_state",field=false,emit=r,read_only=true,from_device=h}),f.dp_numeric(2,{name="liquid_depth",field=false,emit=r,read_only=true,from_device=h}),f.dp_numeric(5,{name="voltage",emit=e.voltage(),read_only=true,from_device=x}),c(7,"max_set",e.me202MaximumPercentV2(),0,100,1),c(8,"min_set",e.me202MinimumPercentV2(),0,100,1),c(21,"liquid_depth_max",e.me202MaximumDepthV2(),0.1,10,100),f.dp_numeric(22,{name="liquid_level_percent",field=false,emit=r,read_only=true,from_device=h}),f.dp_binary(24,{name="relay_switch",emit=e.me202RelaySwitch(),converter=d.lookup_from_to{on=true,off=false}}),f.dp_binary(101,{name="pump_mode",emit=e.me202PumpMode(),converter=d.lookup_from_to{supply=true,drainage=false}}),f.dp_binary(102,{name="pump_control",emit=e.me202PumpControl(),converter=d.lookup_from_to{auto=true,manual=false}}),f.dp_string(103,{name="version",emit=e.me202Version(),read_only=true})},query_on_configure=true}g(E,{j.create_fingerprint("_TZE284_mxujdmxo","TS0601")})return{id="ef00.sensors.liquid_level",registrations=H}
