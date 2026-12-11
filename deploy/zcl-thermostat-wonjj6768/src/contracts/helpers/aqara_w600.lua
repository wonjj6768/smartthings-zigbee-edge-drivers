local g,o,aI,s,aB,aV,ab,M,h,aA,l,ae,aa,w,af=require"contracts.helpers.aqara_w600_codec",require"st.capabilities",require"runtime.capability_binding",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"protocol.zcl",require"log",{},"aqara_w600_",64704,513,25,4447,{persist=true},{persist=false}


local function ax(value)
if type(value)=="table"and value.value~=nil then return value.value end
return value
end
M.scalar=ax
local function n(a)
local value=a:get_field(h.."runtime")if not value then
value={actual={},external={requests={}},suppression=0}a:set_field(h.."runtime",value,af)end
return value
end
local function e(a,suffix,value)
if value~=nil then aI.emit_state(a,"main","aqaraW600"..suffix,value)end
end
M.publish=e
local function aR(a,tx)
a:send(tx:to_endpoint(1))return true
end
local function D(a,x,d,av,value,p,R)
local tx
if p then
tx=aB.write_manufacturer_specific_attribute(a,x,d,p,av,value)else
tx=aB.write_attribute(a,s.ClusterId(x),s.AttributeId(d),av(value))end
aR(a,tx)if R~=false then aV.read_attribute(a,x,d,1,p)end
return true
end
M.write=D
local function E(a,d,value,av,R)
return D(a,aA,d,av or s.Uint8,value,aa,R)
end
local function z(a,x,r,u,m,aO)
local tx=aB.build_manufacturer_specific_command(a,x,r,aa,u)local f=tx.body.zcl_header
f.frame_ctrl:unset_mfg_specific()f.mfg_code=nil
f.frame_ctrl:set_direction()f.frame_ctrl:set_disable_default_response()if aO then f.frame_ctrl:unset_frame_type()end
if m~=nil then f.seqno=s.Uint8(m)end
return aR(a,tx)
end
M.frame=z
local function bd(a,operation,aM)
local ok,ak=pcall(aM)if not ok then ab.warn("W600 "..operation.." failed: "..tostring(ak));return false end
if ak==false then ab.warn("W600 "..operation.." rejected")end
return ak~=false
end
M.run=bd
function M.clear_external(a)
local c=n(a)c.external={requests={}}
end
local function L(a)
local aq=a:get_field(h.."binding_counter")or 18
a:set_field(h.."binding_counter",(aq+1)&255,w)return aq
end
local function I(a,aT)
local ar=a.zigbee_eui
local ba=assert(type(ar)=="string"and #ar==8 and ar or g.ieee(ar),"W600 device IEEE unavailable")for _,B in ipairs{"temperature","availability"}do
E(a,65522,g.binding(L(a),B,ba,os.time(),aT),s.OctetString,false)end
end
local function am(a,B,value)
return E(a,65522,g.sample(L(a),B,value),s.OctetString,false)
end
function M.set_source(a,value)
if value~="internal"and value~="external"then return false end
M.clear_external(a)if value=="internal"then
E(a,640,0)I(a,true)else
I(a,false)E(a,640,1)n(a).external.armed=true
end
return true
end
function M.set_external(a,value)
if not g.number(value,-40,125,0.01)then return false end
local c=n(a)if not c.external.armed then
if c.actual.sensor~=1 then return false end
M.set_source(a,"external")end
local j=c.external
am(a,"temperature",math.floor(value*100+0.5))j.sample={value=math.floor(value*100+0.5),time=os.time()}if not j.availability_sent then
am(a,"availability",j.sample.value)j.availability_sent=true
end
a:set_field(h.."external_input",value,w)e(a,"ExternalTemperature",value)return true
end
local function Q(a)
local i=n(a).actual
local mode=i.heating==0 and"off"or i.heating==1
and(i.schedule==1 and"auto"or i.schedule==0 and"heat"or nil)or nil
if mode then a:emit_event(o.thermostatMode.thermostatMode(mode))end
end
function M.set_mode(a,mode)
if mode~="off"and mode~="heat"and mode~="auto"then return false end
n(a).suppression=0
E(a,625,mode=="off"and 0 or 1)E(a,637,mode=="auto"and 1 or 0)D(a,l,35,s.Enum8,0)return true
end
function M.set_setpoint(a,value)
if not g.number(value,5,30,0.5)then return false end
local c=n(a)local aU=c.actual.heating==0
if aU then M.set_mode(a,"heat")end
D(a,l,18,s.Int16,math.floor(value*100+0.5))if not aU and c.actual.schedule~=0 then D(a,l,35,s.Enum8,1)end
c.suppression=os.time()+15
return true
end
function M.set_schedule(a,value)
if value~="ON"and value~="OFF"then return false end
if value=="OFF"then
n(a).suppression=0
D(a,l,35,s.Enum8,0)end
return E(a,637,value=="ON"and 1 or 0)
end
function M.set_preset(a,value)
local c=n(a)if value~="none"and not g.preset_id(value)then return false end
if value=="none"then c.suppression=os.time()+15
else c.suppression=0;E(a,785,g.preset_id(value))end
if c.actual.schedule~=0 then D(a,l,35,s.Enum8,1)end
return true
end
function M.set_preset_temperature(a,ai,value)
if not g.number(value,5,30,0.5)then return false end
local c=n(a)if c.preset_write_pending then return false end
local G={}for ah,W in pairs(c.presets or{})do G[ah]=W end
G[ai]=math.floor(value*100+0.5)local u,err=g.encode_presets(G)if not u then ab.warn("W600 presets: "..err);aV.read_attribute(a,aA,791,1,aa);return false end
E(a,791,u,s.OctetString,false)c.preset_write_pending=true
a:set_field(h.."preset_write_pending",true,w)aV.read_attribute(a,aA,791,1,aa)return true
end
local K={home="HomeTemperature",away="AwayTemperature",sleep="SleepTemperature",vacation="VacationTemperature",wind_down="WindDownTemperature"}
function M.observe(a,x,d,ar,Z)
local value,c=ax(ar),n(a)local i=c.actual
if x==l then
if d==35 and(value==0 or value==1)then
i.hold=value
e(a,"OverrideActive",value==1 and"active"or"inactive")if value==0 then c.suppression=0 end
end
if c.suppression>os.time()and(d==18 or d==35 and value==1)then
e(a,"Preset","none")end
return
end
if d==625 and(value==0 or value==1)then
i.heating=value
if value==0 then
c.suppression=0
e(a,"Schedule","OFF")e(a,"OverrideActive","inactive")a:emit_event(o.thermostatOperatingState.thermostatOperatingState"idle")if i.schedule~=0 then
E(a,637,0)D(a,l,35,s.Enum8,0)end
end
Q(a)elseif d==637 and(value==0 or value==1)then
i.schedule=value
e(a,"Schedule",i.heating==0 and"OFF"or value==1 and"ON"or"OFF")Q(a)elseif d==785 and g.preset_name(value)then
if value==255 then c.suppression=os.time()+15 end
e(a,"Preset",c.suppression>os.time()and"none"or g.preset_name(value))elseif d==791 then
local y=g.decode_presets(value)if y then
c.presets=y
c.preset_write_pending=nil
a:set_field(h.."preset_write_pending",nil,w)for ai,W in pairs(y)do
if g.number(W,500,3000,50)then e(a,K[ai],W/100)end
end
end
elseif d==640 and(value==0 or value==1)then
i.sensor=value
e(a,"SensorSource",value==1 and"external"or"internal")if value==0 then M.clear_external(a)end
elseif d==638 and type(value)=="number"then
e(a,"ExternalProblem",value==2 and"problem"or"normal")elseif d==65522 then
local j,J,B=c.external,os.time(),g.request_channel(value)local T=j.sample
if B and j.armed and T and J>=T.time and J-T.time<=60 then
local f=Z and Z.zb_rx and Z.zb_rx.body.zcl_header
local ag=tostring(f and f.seqno.value)..":"..value
for ah,aw in pairs(j.requests)do if J-aw>60 then j.requests[ah]=nil end end
if not j.requests[ag]then
j.requests[ag]=J
local N,Y,oldest_time=0,nil,math.huge
for ah,aw in pairs(j.requests)do
N=N+1
if aw<oldest_time then Y,oldest_time=ah,aw end
end
if N>256 then j.requests[Y]=nil end
am(a,B,T.value)end
end
elseif d==864 and g.number(value,0,100)then
e(a,"ValvePosition",math.floor(value*100+0.5)/100)a:emit_event(o.thermostatOperatingState.thermostatOperatingState(value>0 and"heating"or"idle"))elseif d==247 then
local C=g.heartbeat(value)if not C then return end
if type(C[24])=="number"then
a:emit_event(o.battery.battery(math.max(0,math.min(100,C[24]))))end
if type(C[23])=="number"and C[23]>0 then
a:emit_event(o.voltageMeasurement.voltage{value=C[23]/1000,unit="V"})end
local aF,aQ=g.heartbeat_alerts(C[156])if aF~=nil then e(a,"ValveAlarm",aF and"alarm"or"clear")end
if aQ~=nil then e(a,"WindowOpen",aQ and"open"or"closed")end
end
end
local function k(a,status,reason)
a:set_field(h.."upload_status",status,w)e(a,"ScheduleUploadStatus",status)if reason then ab.warn("W600 schedule "..status..": "..reason)else ab.info("W600 schedule "..status)end
end
local function q(a)
local c=n(a)if c.upload_timer and a.thread then a.thread:cancel_timer(c.upload_timer)end
c.upload_timer=nil
end
local function t(a,reason)
q(a)n(a).stage=nil
k(a,"failed",reason)
end
local function P(a)
q(a)local c=n(a)if a.thread then
local A=c.stage
c.upload_timer=a.thread:call_with_delay(300,function()
if c.stage==A then t(a,"OTA transfer timed out")end
end,"W600 schedule upload")
end
end
function M.set_day(a,day,value)
local v,normalized=g.parse_day(value)if not v then ab.warn("W600 "..day..": "..normalized);return false end
local draft,at=a:get_field(h.."draft")or{},{}for ah,aE in pairs(draft)do at[ah]=aE end
at[day]=normalized
local bc,err=g.week(at)if not bc then ab.warn("W600 "..err);return false end
a:set_field(h.."draft",at,w)e(a,"WeeklySchedule"..day:sub(1,1):upper()..day:sub(2),normalized)return true
end
function M.save(a,aX)
local c=n(a)if c.stage then return false end
local v,draft=g.week(aX and{}or a:get_field(h.."draft")or{})if not v then ab.warn("W600 schedule: "..draft);return false end
local aY=assert(g.image(v))a:set_field(h.."draft",draft,w)c.stage={image=aY,time=os.time()}k(a,"staged")P(a)local ok,err=pcall(z,a,ae,0,string.char(0,48))if not ok then t(a,tostring(err));return false end
for _,day in ipairs(g.days)do
e(a,"WeeklySchedule"..day:sub(1,1):upper()..day:sub(2),draft[day])end
return true
end
local function u(rx)
local as=rx.body.zcl_body
if type(as.body_bytes)=="string"then return as.body_bytes end
if type(as._serialize)=="function"then return as:_serialize()end
end
M.payload=u
function M.ota_rx(a,rx)
local f=rx.body.zcl_header
if rx.address_header.src_endpoint.value~=1 or not f.frame_ctrl:is_cluster_specific_set()or f.frame_ctrl:is_direction_set()or f.frame_ctrl:is_mfg_specific_set()then return end
local c,J=n(a),os.time()local A=c.stage
if not A then return end
if J<A.time or J-A.time>300 then t(a,"OTA stage expired");return end
local H=u(rx)if type(H)~="string"then return end
local r,m=f.cmd.value,f.seqno.value
local aJ=r==3 and 14 or 9
if #H<aJ then return end
local status_or_control,p,au,aL=string.unpack("<BI2I2I4",H)local aC=p==aa and au==5120 and(r==1 or aL==256)if not aC then
if r==1 then z(a,ae,2,string.char(152),m)elseif r==3 then z(a,ae,5,string.char(150),m)end
return
end
if r==1 then
k(a,"in_progress")z(a,ae,2,string.pack("<BI2I2I4I4",0,aa,5120,256,#A.image),m)elseif r==3 then
local X,N=string.unpack("<I4B",H,10)if N==0 or X>=#A.image then
t(a,"Invalid OTA block request")z(a,ae,5,string.char(149),m)return
end
if a:get_field(h.."upload_status")~="in_progress"then k(a,"in_progress")end
local chunk=A.image:sub(X+1,X+N)z(a,ae,5,string.pack("<BI2I2I4I4B",0,aa,5120,256,X,#chunk)..chunk,m)elseif r==6 then
if status_or_control~=0 then t(a,"Device OTA status "..status_or_control);return end
z(a,ae,7,string.pack("<I2I2I4I4I4",aa,5120,256,0,0),m)q(a)c.stage=nil
k(a,"success")return
else return end
A.time=J
P(a)
end
function M.message(a,rx)
local f=rx.body and rx.body.zcl_header
if not f or rx.address_header.cluster.value~=10 or rx.address_header.src_endpoint.value~=1
or f.cmd.value~=0 or f.frame_ctrl:is_cluster_specific_set()or f.frame_ctrl:is_mfg_specific_set()or f.frame_ctrl:is_direction_set()then return end
local H=u(rx)if not H or #H%2~=0 then return end
local J=os.time()local U,ao=os.date("*t",J),os.date("!*t",J)ao.isdst=U.isdst
local aK,v=J-946684800+os.difftime(os.time(U),os.time(ao)),{}for aD=1,#H,2 do
local d=string.unpack("<I2",H,aD)v[#v+1]=d==0 and string.pack("<I2BBI4",d,0,226,aK)or string.pack("<I2B",d,134)end
z(a,10,1,table.concat(v),f.seqno.value,true)
end
function M.start(a)
local aP=a:get_field(h.."upload_status")q(a)local i,mode={},a:get_latest_state("main","thermostatMode","thermostatMode")if mode=="off"then i.heating=0
elseif mode=="heat"or mode=="auto"then
i.heating,i.schedule=1,mode=="auto"and 1 or 0
end
local S=a:get_latest_state("main","concertmirror08464.aqaraW600Schedule","schedule")if S=="ON"or S=="OFF"then i.schedule=S=="ON"and 1 or 0 end
local an=a:get_latest_state("main","concertmirror08464.aqaraW600SensorSource","sensorSource")if an=="internal"or an=="external"then i.sensor=an=="external"and 1 or 0 end
local c={actual=i,external={requests={}},suppression=0,preset_write_pending=a:get_field(h.."preset_write_pending")}if not c.preset_write_pending then
local y={}for ai,suffix in pairs(K)do
local d="preset"..suffix
local value=a:get_latest_state("main","concertmirror08464.aqaraW600"..suffix,d)if g.number(value,5,30,0.5)then y[ai]=math.floor(value*100+0.5)end
end
if g.encode_presets(y)then c.presets=y end
end
a:set_field(h.."runtime",c,af)if aP=="staged"or aP=="in_progress"then k(a,"failed","Driver restarted during transfer")else e(a,"ScheduleUploadStatus",aP or"idle")end
for day,aE in pairs(a:get_field(h.."draft")or{})do
e(a,"WeeklySchedule"..day:sub(1,1):upper()..day:sub(2),aE)end
local aH=a:get_field(h.."external_input")if aH~=nil then e(a,"ExternalTemperature",aH)end
end
return M
