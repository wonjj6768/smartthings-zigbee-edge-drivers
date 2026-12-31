local d,c,j=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family"local e=d.converter
local Q,r=j.definition_registry()
local function g(p,G)
if type(p)=="table"then
local ab={}for ay,k in pairs(p)do
ab[ay]=k
end
if ab.query_on_configure==nil then
ab.query_on_configure=true
end
r(ab,G)return
end
r({datapoints=p,query_on_configure=true},G)
end
local R={profile="sensors-liquid-level-872wz",force_time_updates=true,time_start="1970",datapoints={d.dp_enum(1,{name="liquid_state",emit=c.liquid_state(),read_only=true,converter=e.from_only(e.lookup_value{[0]="normal",[1]="low",[2]="high"})}),d.dp_numeric(2,{name="liquid_depth",emit=c.wls872LiquidDepth(),read_only=true,converter=e.divide_by_pair(100)}),d.dp_numeric(7,{name="max_set",emit=c.wls872MaximumPercent()}),d.dp_numeric(8,{name="min_set",emit=c.wls872MinimumPercent()}),d.dp_binary(9,{name="silent_mode",emit=c.wls872SilentMode(),converter=e.lookup_from_to{on=true,off=false}}),d.dp_numeric(19,{name="installation_height",emit=c.wls872InstallationHeight(),converter=e.divide_by_pair(100)}),d.dp_numeric(21,{name="liquid_depth_max",emit=c.wls872MaximumDepth(),converter=e.divide_by_pair(100)}),d.dp_numeric(22,{name="liquid_level_percent",emit=c.liquid_level_percent(),read_only=true}),d.dp_numeric(27,{name="alarm_time",emit=c.wls872AlarmDuration()})},query_on_configure=true}g(R,{j.create_fingerprint("_TZE204_7yyuo8sr","TS0601")})local t,V,H,o,ad="__me201wz_pending_state",2,{persist=false},{persist=true},{[0]="normal",[1]="low",[2]="high"}

local function v(f)
if f.datatype==V then
return f.signed_value
end
return f.value
end
local function m(b,s)
local ak=s.frame
if ak.me201wz==nil then
ak.me201wz={state={liquid_depth=b:get_field"liquid_depth",liquid_level_percent=b:get_field"liquid_level_percent",liquid_state=b:get_field"liquid_state",installation_height=b:get_field"installation_height",liquid_depth_max=b:get_field"liquid_depth_max",min_set=b:get_field"min_set",max_set=b:get_field"max_set"}}end
return ak.me201wz
end
local function af(b,a,W)
local T,ai,aq,ap=a.liquid_depth,a.liquid_level_percent,W.installation_height,false


if T~=nil then
if T<0 or(aq~=nil and T>aq)then
ap=true
end
end
if ap then
a.liquid_depth,a.liquid_level_percent,a.liquid_state=nil,nil,nil
return a
end
local aa,Y,J=W.min_set,W.max_set,ai

if J==nil then J=W.liquid_level_percent end
if aa==nil or Y==nil or J==nil then return a end
local function ah(k)
return(k=="low"and J<=aa+1)or(k=="high"and J>=Y-1)or(k=="normal"and J>=aa-1 and J<=Y+1)
end
if a.liquid_state~=nil and not ah(a.liquid_state)then
b:set_field(t,a.liquid_state,H)a.liquid_state=nil
elseif a.liquid_state==nil and ai~=nil then
local U=b:get_field(t)if U~=nil and U~=W.liquid_state and ah(U)then
a.liquid_state=U
end
end
if a.liquid_state~=nil then
b:set_field(t,nil,H)end
return a
end
local function h(_,b,_,s)
local I=m(b,s)if I.result==nil then
local z={}for _,f in ipairs(s.frame.datapoints)do
if f.dp==1 or f.dp==2 or f.dp==21 or f.dp==22
or f.dp==114 or f.dp==116 then
z[f.dp]=v(f)end
end
local a={}if z[1]~=nil then a.liquid_state=ad[z[1]]end
local T=z[2]or z[114]if T~=nil then a.liquid_depth=T/100 end
if b:get_manufacturer()=="_TZE284_mxujdmxo"then
local S=z[21]or z[116]local P=S and S/100 or I.state.liquid_depth_max
if a.liquid_depth~=nil and type(P)=="number"and P>0 then
a.liquid_level_percent=math.max(0,math.min(100,math.floor(a.liquid_depth/P*100+0.5)))end
elseif z[22]~=nil then
a.liquid_level_percent=z[22]end
I.result=af(b,a,I.state)end
return I.result
end
local function A(am,aj,ag)
return function(b,a,_,s)
local I=m(b,s)if I.emitted then return end
I.emitted=true
local B={}if a.liquid_state~=nil then
b:set_field("liquid_state",a.liquid_state,o)B[#B+1]=am(b,a.liquid_state)end
if a.liquid_depth~=nil then
b:set_field("liquid_depth",a.liquid_depth,o)B[#B+1]=aj(b,a.liquid_depth)end
if a.liquid_level_percent~=nil then
b:set_field("liquid_level_percent",a.liquid_level_percent,o)B[#B+1]=ag(b,a.liquid_level_percent)end
if #B>0 then return B end
end
end
local function i(dp,al,y,at,Z,ac)
local function ao(k)
if type(k)~="number"or k~=k or k<at or k>Z then return end
if ac==1 and k%1~=0 then return end
local ar=k*ac
local u=math.floor(ar+0.5)if math.abs(ar-u)>0.0000001 then return end
return u
end
return d.dp_numeric(dp,{name=al,emit=y,persist=true,
from_device=function(_,b,f,s)
m(b,s)return v(f)/ac
end,
to_device=ao,
optimistic_value=function(k,b)
local u=ao(k)if u==nil then return end
local an=u/ac
b:set_field(al,an,o)return an
end
})
end
local function l(dp,ae,al,y,Z)
local X=i(dp,al,y,0.1,Z,100)X.read_only=true
local function av(b,k)
local u=X.to_device(k)if u==nil then return false end
local ax=d.send_datapoint(b,ae,d.DP_TYPE_VALUE,u,d.SET_DATA,false,256)if ax==nil then return false end
return d.send_datapoint(b,dp,d.DP_TYPE_VALUE,u,d.SET_DATA,false,256)~=nil
end
return X,av
end
local function C(_,_,f)
return v(f)/10
end
local function n(dp,au,y)
return d.dp_numeric(dp,{field=au,emit=y,read_only=true,persist=true,
from_device=function(_,b,f,s)
m(b,s)return v(f)/100
end
})
end
local q,w=A(c.me201LiquidState(),c.me201DepthV2(),c.me201LevelPercent()),A(c.me202LiquidState(),c.me202DepthV2(),c.me202LevelPercent())local D,x=
l(19,115,"installation_height",c.me201InstallationHeightV2(),5)local N,E=
l(21,116,"liquid_depth_max",c.me201MaximumDepthV2(),5)local K={profile="sensors-liquid-level-me201wz",force_time_updates=true,time_start="off",protocol_writers={installation_height=x,liquid_depth_max=E},datapoints={d.dp_enum(1,{name="liquid_state",field=false,emit=q,read_only=true,from_device=h}),d.dp_numeric(2,{name="liquid_depth",field=false,emit=q,read_only=true,from_device=h}),d.dp_numeric(114,{name="liquid_depth",field=false,emit=q,read_only=true,from_device=h}),d.dp_numeric(5,{name="voltage",emit=c.voltage(),read_only=true,from_device=C}),i(7,"max_set",c.me201MaximumPercentV2(),0,100,1),i(8,"min_set",c.me201MinimumPercentV2(),0,100,1),D,N,n(115,"installation_height",c.me201InstallationHeightV2()),n(116,"liquid_depth_max",c.me201MaximumDepthV2()),d.dp_numeric(22,{name="liquid_level_percent",field=false,emit=q,read_only=true,from_device=h}),d.dp_binary(24,{name="relay_switch",emit=c.me201RelaySwitch(),converter=e.lookup_from_to{on=true,off=false}}),d.dp_binary(101,{name="pump_mode",emit=c.me201PumpMode(),converter=e.lookup_from_to{supply=true,drainage=false}}),d.dp_binary(102,{name="pump_control",emit=c.me201PumpControl(),converter=e.lookup_from_to{auto=true,manual=false}}),d.dp_string(103,{name="version",emit=c.me201Version(),read_only=true})},query_on_configure=true}g(K,{j.create_fingerprint("_TZE284_kyyu8rbj","TS0601"),j.create_fingerprint("_TZE2841000000_kyyu8rbj","TS0601"),j.create_fingerprint("_TZE2841000000_7uqwvoua","TS0601")})local M={profile="sensors-liquid-level-tlc2206",force_time_updates=true,time_start="1970",datapoints={d.dp_enum(1,{name="liquid_state",emit=c.liquid_state(),read_only=true,converter=e.from_only(e.lookup_value{[0]="normal",[1]="low",[2]="high"})}),d.dp_numeric(2,{name="liquid_depth",emit=c.tlc2206LiquidDepth(),read_only=true,converter=e.divide_by_pair(100)}),d.dp_numeric(7,{name="max_set",emit=c.tlc2206MaximumPercent()}),d.dp_numeric(8,{name="min_set",emit=c.tlc2206MinimumPercent()}),d.dp_numeric(19,{name="installation_height",emit=c.tlc2206InstallationHeight(),converter=e.divide_by_pair(1000)}),d.dp_numeric(21,{name="liquid_depth_max",emit=c.tlc2206MaximumDepth(),converter=e.divide_by_pair(1000)}),d.dp_numeric(22,{name="liquid_level_percent",emit=c.liquid_level_percent(),read_only=true})},query_on_configure=true}g(M,{j.create_fingerprint("_TZE200_lvkk0hdg","TS0601")})local O,F=
l(21,116,"liquid_depth_max",c.me202MaximumDepthV2(),10)local L={profile="sensors-liquid-level-me202wz",force_time_updates=true,time_start="off",protocol_writers={liquid_depth_max=F},datapoints={d.dp_enum(1,{name="liquid_state",field=false,emit=w,read_only=true,from_device=h}),d.dp_numeric(2,{name="liquid_depth",field=false,emit=w,read_only=true,from_device=h}),d.dp_numeric(5,{name="voltage",emit=c.voltage(),read_only=true,from_device=C}),i(7,"max_set",c.me202MaximumPercentV2(),0,100,1),i(8,"min_set",c.me202MinimumPercentV2(),0,100,1),O,n(116,"liquid_depth_max",c.me202MaximumDepthV2()),d.dp_numeric(114,{name="liquid_depth",field=false,emit=w,read_only=true,from_device=h}),d.dp_binary(24,{name="relay_switch",emit=c.me202RelaySwitch(),converter=e.lookup_from_to{on=true,off=false}}),d.dp_binary(101,{name="pump_mode",emit=c.me202PumpMode(),converter=e.lookup_from_to{supply=true,drainage=false}}),d.dp_binary(102,{name="pump_control",emit=c.me202PumpControl(),converter=e.lookup_from_to{auto=true,manual=false}}),d.dp_string(103,{name="version",emit=c.me202Version(),read_only=true})},query_on_configure=true}g(L,{j.create_fingerprint("_TZE284_mxujdmxo","TS0601")})return{id="ef00.sensors.liquid_level",registrations=Q}
