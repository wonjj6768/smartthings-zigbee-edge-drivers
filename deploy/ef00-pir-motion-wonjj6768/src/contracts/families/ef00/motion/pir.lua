local c,e,V,ab=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"contracts.helpers.ef00"local g=c.converter
local l,o,x,B,s,r,K,z,w,A=g.lookup_from_to{low=0,medium=1,high=2},g.lookup_from_to{["10"]=0,["30"]=1,["60"]=2,["120"]=3},g.lookup_from_to{high=0,low=1},g.lookup_from_to{arm=0,silent=1,disarm=2},g.lookup_from_to{speed_priority=0,normal_priority=1,accuracy_priority=2},g.lookup_from_to{sensitive=0,normal=1,cautious=2},g.lookup_from_to{general_model=0,temporaty_stay=1,basic_detection=2,sensor_test=3},g.lookup_from_to{ON=0,OFF=1},g.lookup_from_to{low=0,middle=1,high=2},g.from_only(g.lookup_value{[0]="presence",[1]="none",[2]="presence_5min",[3]="presence_30min",[4]="none_5min",[5]="none_30min"})local R,a=V.definition_registry()
local function aa(m)
local k={}if type(m)=="table"then
for as,f in pairs(m)do
k[as]=f
end
end
return k
end
local function S(m,aq,au)
local k=aa(m)k.name=k.name or aq
k.emit=k.emit or au
return k
end
local function C(m)
return m.converter~=nil or m.from_device~=nil or m.to_device~=nil or m.lookup~=nil
end
local function E(am,aq,T,F)
return function(dp,m)
local k=S(m,aq,T())if F~=nil and not C(k)then
k.converter=F
end
return am(dp,k)
end
end
local M,Q=E(c.dp_numeric,"presence_delay",e.presence_delay),E(c.dp_numeric,"presence_time",e.presence_time)
local function H(aw,av,aJ,ar)
local at={minimum=aw,maximum=av,step=aJ}if type(ar)=="string"and ar~=""then
at.unit=ar
end
return at
end
local d,aM=ab.ts0601_fingerprints,{profile="safety-motion-pir-illuminance-battery",datapoints={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_battery(4,{emit=e.battery(),read_only=true}),c.dp_illuminance(101,{emit=e.illuminance(),read_only=true})},query_on_configure=false,respond_to_mcu_version_response=true}
local t=d{"_TZE200_f1pvdgoh","_TZE200_me6wtiqs"}t[#t+1]={manufacturer="_TZE200_f1pvdgoh",model=string.char(0).."B"}a(aM,t)local W={profile="safety-motion-pir-illuminance",datapoints={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_illuminance(101,{emit=e.illuminance(),read_only=true})},query_on_configure=false,respond_to_mcu_version_response=true}a(W,d{"_TZE200_ghynnvos"})
local function L(h,aB)
h.capability_commands={{capability_id="concertmirror08464.zg204zlSensitivity",command_name="setSensitivity",argument_name="sensitivity",mapping_name="sensitivity"},{capability_id="concertmirror08464.zg204zlKeepTime",command_name="setKeepTime",argument_name="keepTime",mapping_name="keep_time"},{capability_id="concertmirror08464.zg204zlIlluminanceInterval",command_name="setIlluminanceInterval",argument_name="illuminanceInterval",mapping_name="illuminance_interval"}}
local function aI(b,f,ap,ae)
if ae.component_id and ae.component_id~="main"then return true end
if not b:get_endpoint(61184)then return true end
if ap.dp==9 then return f~="low"and f~="medium"and f~="high"end
if ap.dp==10 then return f~="10"and f~="30"and f~="60"and f~="120"end
if ap.dp==102 then
return type(f)~="number"or f<1 or f>720 or f%1~=0
end
return true
end
for _,G in ipairs(h.datapoints)do
G.component="main"if not G.read_only then
G.command_id,G.transaction=0,256
G.skip,G.suppress_optimistic_state=aI,true
end
end
local function aE(q)
local dp,f=q.dp,q.value
if q.datatype==1 then
return dp==1 and q.length==1 and type(f)=="boolean"end
if type(f)~="number"or f<0 then return false end
local N,ao=q.datatype==2 and q.length==4,q.datatype==4 and q.length==1

if dp==1 then return(ao or N)and f<=1 end
if dp==9 then return(ao or N)and f<=2 end
if dp==10 then return(ao or N)and f<=3 end
if dp==4 then return N and f<=100 end
if dp==aB then return N and f<=100000 end
return dp==102 and N and f>=1 and f<=720
end
local function ak(b,ep,aC)
if aC==nil then return false end
local as="zg204zl_rx_"..ep
local aH,u=os.time(),b:get_field(as)or{}for i=#u,1,-1 do
if u[i].expires<=aH then table.remove(u,i)elseif u[i].tsn==aC then return true end
end
if #u>=5 then table.remove(u,1)end
u[#u+1]={tsn=aC,expires=aH+10}b:set_field(as,u,{persist=false})return false
end
local function J(b)
local v=b:get_field"zg204zl_sw_build"or(b.data and b.data.firmwareFullVersion)if type(v)=="string"and v~=""then return v end
end
local function version(v)
return string.format("%d.%d.%d",v>>6,(v>>4)&3,v&15)
end
local function y(b)
local ai=J(b)if not ai then
local aF,aG=b:get_field"zg204zl_app",b:get_field"zg204zl_mcu"if not aF or not aG then return end
ai="Zigbee module: "..version(aF)..", MCU module: "..version(aG)end
if ai~=b:get_field"zg204zl_firmware"then
b:set_field("zg204zl_firmware",ai,{persist=true})end
end
local function aD(b,Z)
for _,X in ipairs(Z.attr_records or{})do
if(not X.status or X.status.value==0)and X.attr_id and X.data_type and X.data then
local id,az,v=X.attr_id.value,X.data_type.value,X.data.value
if id==1 and az==32 and type(v)=="number"and v>0 and v<=255 then
b:set_field("zg204zl_app",v,{persist=false})elseif id==16384 and az==66 and type(v)=="string"and v~=""and v~=b:get_field"zg204zl_sw_build"then
b:set_field("zg204zl_sw_build",v,{persist=true})end
end
end
y(b)
end
h.magic_packet,h.bind_basic_on_configure=false,false
h.mcu_version_request_on_configure,h.respond_to_mcu_version_response=false,false
h.query_on_configure,h.query_on_announce,h.initial_custom_state_query=false,false,false
h.time_start,h.auto_time,h.force_time_updates="off",false,false
h.refresh_state_query=true
h.configure=function(_,b)
c.send_magic_packet(b)if J(b)then
y(b)elseif b:get_endpoint(61184)then
c.send_mcu_version_request(b,512)end
end
h.message={datapoints=false}h.auto_connection_status=false
local ay={[1]=true,[2]=true,[5]=true,[6]=true,[10]=true}
h.zigbee_message_handler=function(b,U)
local p,I,Z=U and U.address_header,U and U.body and U.body.zcl_header,U and U.body and U.body.zcl_body


if not p or not I or not Z or not p.profile or p.profile.value~=260
or not p.src_addr or not p.cluster or not p.src_endpoint then return end
local ac=b:get_short_address()if type(ac)=="string"then ac=tonumber(ac,16)end
local ad,ep=p.cluster.value,p.src_endpoint.value
if not ac or p.src_addr.value~=ac or not ep or ep<1 or ep>240 then return end
local Y,aj=I.frame_ctrl and I.frame_ctrl.value,I.cmd and I.cmd.value

if ad==0 and ep==b:get_endpoint(0)and(Y==8 or Y==24)and(aj==1 or aj==10)then
aD(b,Z)return
end
if ad~=61184 or ep~=b:get_endpoint(61184)or(Y~=9 and Y~=25)then return end
local P=Z.body_bytes
if type(P)~="string"then return end
if aj==37 and #P==2 then
c.send_connection_status(b)elseif aj==17 and #P==3 and not J(b)and P:byte(3)>0 then
b:set_field("zg204zl_mcu",P:byte(3),{persist=false})y(b)elseif ay[aj]then
local O=c.parse_datapoint_report(U)if not O or O.endpoint~=ep or #O.datapoints==0 then return end
if ak(b,ep,I.seqno and I.seqno.value)then return end
local aA={}for _,q in ipairs(O.datapoints)do aA[q.dp]=q end
for _,q in ipairs(O.datapoints)do
if aA[q.dp]==q and aE(q)then
c.apply_datapoint_mapping(b,q,h.datapoints,{frame=O,endpoint=ep,component_id="main"})end
end
end
end
end
local D={profile="safety-motion-zg204zl-keep-illuminance-battery",datapoints={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_battery(4,{emit=e.battery(),read_only=true}),c.dp_enum(9,{name="sensitivity",emit=e.zg204zlSensitivity(),converter=l}),c.dp_enum(10,{name="keep_time",emit=e.zg204zlKeepTime(),converter=o}),c.dp_illuminance(12,{emit=e.illuminance(),read_only=true}),c.dp_numeric(102,{name="illuminance_interval",emit=e.zg204zlIlluminanceInterval()})},query_on_configure=false}L(D,12)a(D,d{"_TZE200_3towulqd","_TZE200_1ibpyhdc","_TZE200_bh3n6gk8","_TZE200_ttcovulf","_TZE200_gjldowol","_TZE200_jxyhl4eq","_TZE200_qxyh4r7g","_TZE200_na5qlzow","_TZD200_gfng0whq"})local j={profile="safety-motion-zg204zl-keep-illuminance-battery",datapoints={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_battery(4,{emit=e.battery(),read_only=true}),c.dp_enum(9,{name="sensitivity",emit=e.zg204zlSensitivity(),converter=l}),c.dp_enum(10,{name="keep_time",emit=e.zg204zlKeepTime(),converter=o}),c.dp_illuminance(101,{emit=e.illuminance(),read_only=true}),c.dp_numeric(102,{name="illuminance_interval",emit=e.zg204zlIlluminanceInterval()})},query_on_configure=false}L(j,101)a(j,d{"_TZE200_s6hzw8g2"})local n={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_battery(4,{emit=e.battery(),read_only=true}),c.dp_illuminance(101,{emit=e.illuminance(),read_only=true})}a({profile="safety-motion-zpir10-illuminance-battery",datapoints=n,query_on_configure=false},d{"_TZE200_ppuj1vem"})a({profile="safety-motion-zpir10-illuminance-battery",datapoints=n,query_on_configure=false,respond_to_mcu_version_response=true},d{"_TZE200_oc7xqqbs"})local al={profile="safety-motion-pir-solar-battery",datapoints={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_battery(4,{emit=e.battery(),read_only=true}),c.dp_numeric(9,{name="pir_sensitivity",emit=e.tre6haifPirSensitivity(),converter=x}),c.dp_numeric(101,{name="alarm_time",emit=e.tre6haifAlarmTime()}),c.dp_enum(102,{name="alarm_mode",emit=e.tre6haifAlarmMode(),converter=B})},query_on_configure=false}a(al,d{"_TZE284_tre6haif"})local ah={profile="safety-motion-legacy-illuminance",datapoints={c.dp_occupancy(1,{emit=e.motion(),converter=g.true_false1(),read_only=true}),c.dp_enum(101,{name="v_sensitivity",emit=e.auin8mzrVSensitivity(),converter=s}),c.dp_enum(102,{name="o_sensitivity",emit=e.auin8mzrOSensitivity(),converter=r}),c.dp_numeric(103,{name="vacancy_delay",emit=e.auin8mzrVacancyDelay()}),c.dp_enum(104,{name="mode",emit=e.auin8mzrMode(),converter=K}),c.dp_numeric(105,{name="vacant_confirm_time",emit=e.auin8mzrVacantConfirmTime(),read_only=true}),c.dp_numeric(106,{name="reference_luminance",emit=e.auin8mzrReferenceLuminance(),read_only=true}),c.dp_numeric(107,{name="light_on_luminance_prefer",emit=e.auin8mzrLightOnLuminance()}),c.dp_numeric(108,{name="light_off_luminance_prefer",emit=e.auin8mzrLightOffLuminance()}),c.dp_numeric(109,{name="luminance_level",emit=e.auin8mzrLuminanceLevel(),read_only=true}),c.dp_enum(110,{name="led_status",emit=e.auin8mzrLedStatus(),converter=z})},magic_packet=false,query_on_configure=false}a(ah,d{"_TZE200_auin8mzr"})local ax={profile="safety-motion-bed-time-illuminance-battery",datapoints={c.dp_occupancy(1,{emit=e.motion(),read_only=true}),c.dp_battery(4,{emit=e.battery(),read_only=true}),c.dp_enum(9,{name="sensitivity",emit=e.seq9cm6uSensitivity(),converter=w}),c.dp_illuminance(12,{emit=e.illuminance(),read_only=true}),c.dp_numeric(101,{name="interval_time",emit=e.seq9cm6uIntervalTime()}),M(102),Q(103),c.dp_enum(104,{name="work_state",emit=e.seq9cm6uWorkState(),converter=A,read_only=true})},presence_capability_ranges={presence_delay=H(0,3600,1,"s"),presence_time=H(0,3600,1,"s")},query_on_configure=false}a(ax,d{"_TZE200_seq9cm6u"})return{id="ef00.motion.pir",registrations=R}
