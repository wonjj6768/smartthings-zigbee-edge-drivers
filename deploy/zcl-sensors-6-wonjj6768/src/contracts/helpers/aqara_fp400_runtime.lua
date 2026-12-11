local o,B,v,M,e=require"contracts.helpers.aqara_fp400_codec",require"contracts.helpers.aqara_fp400_policy",require"contracts.helpers.aqara_fp400_contract",{},{}e.__index=e
local E={tracking=true,rectangles=true,reported=true}
local function q(J,b)
for _,V in ipairs(J or{})do if V==b then return true end end
return false
end
local function K(w)
return v.component(w)
end
local function w(Q)
return v.endpoint(Q)
end
local function ar(g)
return assert(o.to_hex(g))
end
function e:log(ak,A,ac)
self.env.log(ak,A,ac)
end
function e:save()
local l={}for j in pairs(E)do l[j]=self[j]end
self.env.persist(l)
end
function e:context(p,ep)
return{manufacturer="Aqara",model="lumi.models.4447_8295",peer=self.peer,expected_peer=self.peer,endpoint=ep,profile=260,cluster=p}
end
function e:sequence()
for _=1,256 do
local b=self.counter
self.counter=(b+1)%256
if not self.reporting_pending[b]and not(self.zone_pending and self.zone_pending.tx.sequence==b)then
return b
end
end
return nil
end
function e:send(C,A)
if not C then return false end
local ok=self.env.send(C)if ok==false then self:log("warn",A,"send rejected")end
return ok~=false
end
function e:publish(route,k,b,change)
if b==nil or not route or not route.attribute then return false end
return self.env.publish(route,k,b,change==true)
end
function e:json(b,aj)
return self.env.encode_json(aj and self.env.array(b)or b)
end
function e:read(p,am,ep)
local d=self:sequence()if d==nil then return false end
local C,err=o.encode_read(self:context(p,ep),{am},d)if not C then self:log("warn","read encode",err.code);return false end
return self:send(C,"read")
end
function e:read_zones(ah)
self:log("debug","zone list read",ah)return self:read(64522,16,1)
end
function e:refresh(k)
local s=k and w(k)or nil
if k and not s then return false end
local ai={}for _,route in ipairs(v.routes)do
if route.cluster and route.attribute_id and route.key~="native_zones"then
for _,ep in ipairs(route.endpoints)do
if not s or s==ep then
local j=ep..":"..route.cluster..":"..route.attribute_id
if not ai[j]then self:read(route.cluster,route.attribute_id,ep);ai[j]=true end
end
end
end
end
if not s or s==1 then self:read_zones"explicit refresh"end
return true
end
function e:subscribe(z)
if not self.tracking and #self.rectangles==0 then return end
if self.last_subscription and z>=self.last_subscription and z-self.last_subscription<60000 then return end
local d=self:sequence()if d==nil then return end
local C,err=o.encode_command(self:context(64524,1),0,180,d)if not C then self:log("warn","subscription encode",err.code);return end
if self:send(C,"subscription")then self.last_subscription=z end
end
function e:publish_local()
self:publish(self.by_key.tracking_enabled,"main",self.tracking and"on"or"off")self:publish(self.by_key.software_rectangles,"main",self:json(self.rectangles,true))
end
function e:configure_reporting(ep,U)
local p,al,d=ep==2 and 1024 or 1030,ep==2 and 33 or 24,self:sequence()
if d==nil then return false end
local Z=ep==2 and 10 or 0
local payload=string.pack("<BI2BI2I2",0,0,al,Z,U)..(al==33 and string.pack("<I2",5)or"")local C={peer=self.peer,profile=260,endpoint=ep,cluster=p,sequence=d,command=6,zcl=string.char(0,d,6)..payload}if self:send(C,"ConfigureReporting")then
self.reporting_pending[d]={endpoint=ep,cluster=p,maximum=U,time=self.env.now_ms()}return true
end
return false
end
function e:allocate_reporting()
if not self.configuring then return end
local x={}for ep,u in pairs(self.reported)do if u then x[ep]=true end end
for _,f in pairs(self.reporting_pending)do
if f.maximum~=65535 then x[f.endpoint]=true end
end
local F=0
for _ in pairs(x)do F=F+1 end
local I={1,2}for _,ep in ipairs(self.active_endpoints or{})do I[#I+1]=ep end
for _,ep in ipairs(I)do
if F<5 and not x[ep]and not self.report_attempted[ep]then
self.report_attempted[ep]=true
self.env.bind(ep,ep==2 and 1024 or 1030)if self:configure_reporting(ep,3600)then F=F+1 end
end
end
end
function e:configure()
self.configuring,self.report_attempted=true,{}local d=self:sequence()if d then
self:send({peer=self.peer,profile=260,endpoint=1,cluster=64704,sequence=d,command=2,zcl=string.char(4,95,17,d,2).."\160\0\32\1"},"pairing initialization")end
self:allocate_reporting()self:refresh()
end
function e:expire(z)
if self.zone_pending and z-self.zone_pending.time>=30000 then
self:log("warn","zone command","local 30s response deadline expired; no append or success assumed")self.zone_pending=nil
end
for d,f in pairs(self.reporting_pending)do
if z-f.time>=30000 then
self:log("warn","ConfigureReporting","local response deadline expired; endpoint remains polled")self.reporting_pending[d]=nil
end
end
end
function e:tick()
local z=self.env.now_ms()self:expire(z)self:subscribe(z)self:read(64523,2,1)self:read(64524,7,1)self:read(64523,0,1)if not self.reported[1]then self:read(1030,0,1)end
if not self.reported[2]then self:read(1024,0,2)end
for ep=3,10 do
self:read(64523,1,ep)self:read(64523,2,ep)if not self.reported[ep]then self:read(1030,0,ep)end
end
end
function e:association(J)
local y={}for ep=3,10 do if q(J,ep)then y[#y+1]=ep end end
local L=table.concat(y,",")if self.membership_signature~=L then
self.membership_signature=L
local at=self.active_endpoints
self.active_endpoints=y
if self.configuring then
for ep=3,10 do
if self.reported[ep]and not q(y,ep)then self:configure_reporting(ep,65535)end
if not q(at,ep)then self.report_attempted[ep]=nil end
end
self:allocate_reporting()end
self:read_zones"first active endpoint list or membership change"end
end
function e:report_reply(r,g)
if #g<4 or(g:byte(1)&239)~=8 or g:byte(3)~=7 then return false end
local f=self.reporting_pending[g:byte(2)]if not f or f.cluster~=r.cluster or f.endpoint~=r.endpoint then return false end
local S=g:byte(4)if S==0 then
if #g~=4 then return false end
else
if #g~=7 or g:byte(5)~=0 or g:byte(6)~=0 or g:byte(7)~=0 then return false end
end
self.reporting_pending[g:byte(2)]=nil
if S==0 then
self.reported[r.endpoint]=f.maximum~=65535 or nil
self:save()if f.maximum~=65535 and r.endpoint>=3 and self.active_endpoints
and not q(self.active_endpoints,r.endpoint)then
self:configure_reporting(r.endpoint,65535)end
else self:log("warn","ConfigureReporting status",string.format("EP%d raw=%02x",r.endpoint,S))end
self:allocate_reporting()return true
end
function e:observed(route,decoded,b)
local k=K(decoded.endpoint)if route.kind=="occupancy"then
self:publish(route,k,(b&1)==1 and"occupied"or"unoccupied")elseif route.kind=="illuminance"then
self:publish(self.by_key.illuminance_raw,"light",b)local ad,err=o.illuminance_lux(b)if ad and ad<=100000 then self:publish(route,"light",ad)else self:log("warn","illuminance",err and err.code or"above official schema range; raw retained")end
elseif route.key=="child_endpoint_list"then
self:association(b)self:publish(route,k,self:json(b,true))elseif route.key=="zone_id"then
self.zone_ids[decoded.endpoint]=b
self:publish(route,k,b)elseif route.key=="native_zones"then
local Y={}for i,n in ipairs(b)do
Y[i]={zone_id=n.zone_id,zone_type=n.zone_type,mask_hex=n.mask_hex,enabled=n.enabled,supported_type=n.supported_type}end
self:publish(route,k,self:json(Y,true))elseif route.kind=="json"then self:publish(route,k,self:json(b,false))elseif route.decode_enum then
local N=route.decode_enum[tostring(b)]if N then self:publish(route,k,N)else self:log("warn",route.key,"unknown raw enum "..tostring(b))end
elseif route.kind=="numeric"then
local G=route.schema or{}if type(b)~="number"or b~=b or b%1~=0
or G.minimum and b<G.minimum or G.maximum and b>G.maximum then
self:log("warn",route.key,"out-of-contract raw number "..tostring(b))return
end
self:publish(route,k,b)else self:publish(route,k,b)end
end
function e:positions(decoded)
local z=self.env.now_ms()if self.tracking and B.publish_targets(self.policy,decoded,z)then
self:publish(self.by_key.targets,"main",self:json({targets=self.env.array(decoded.targets),partial=decoded.partial,declaredCount=decoded.declared_count},false))end
if #self.rectangles>0 and not decoded.partial then
local P=assert(B.evaluate(self.policy,decoded))if P.changed then
local R,W={},{}for i,n in ipairs(P.zones)do
R[i],W[i]={index=i,occupied=n.occupancy},{index=i,count=n.count}end
self:publish(self.by_key.software_zone_occupancy,"main",self:json(R,true))self:publish(self.by_key.software_zone_count,"main",self:json(W,true))end
end
end
function e:zone_response(decoded)
local f=self.zone_pending
local D,err=o.zone_outcome(decoded,f and f.tx)self:publish(self.by_key.zone_reply_raw,"main",self:json({command=decoded.header.command,sequence=decoded.header.sequence,status=decoded.status,matched=D~=nil},false),true)if not D then self:log("warn","unmatched zone response",err.code);return end
self.zone_pending=nil
if D=="append"then
self:zone_command(4,f.zone)elseif D=="accepted"then self:read_zones"matched zone command status0"else self:log("warn","zone response raw status",tostring(decoded.status))end
end
function e:receive(r,g,H)
if r.peer~=self.peer or r.expected_peer~=self.peer or r.profile~=260
or r.manufacturer~="Aqara"or r.model~="lumi.models.4447_8295"or type(g)~="string"then return false end
self:expire(self.env.now_ms())if self:report_reply(r,g)then return true end
if H=="SDK_ENVELOPE_GENERIC_FALLBACK"then
self.accounting.sdkEnvelopeFallback=self.accounting.sdkEnvelopeFallback+1
elseif H=="SDK_OPAQUE_BODY"then
self.accounting.sdkOpaqueBody=self.accounting.sdkOpaqueBody+1
end
local decoded,err=o.decode_rx(r,g)if not decoded then
self:log("debug","raw receive "..err.code,ar(g))return false
end
if H=="SDK_ENVELOPE_GENERIC_FALLBACK"then
if decoded.kind~="attributes"or(decoded.values.zones==nil and decoded.values.childEndpointList==nil)then
self:log("warn","GenericBody fallback","not a complete native ARRAY record")return false
end
self.accounting.familyRawArrayDecode=self.accounting.familyRawArrayDecode+1
end
if decoded.kind=="targets"then self:positions(decoded)elseif decoded.kind=="movement"then
self:publish(self.by_key.movement,K(decoded.endpoint),decoded.movement,true)elseif decoded.kind=="zone_response"then self:zone_response(decoded)elseif decoded.kind=="attributes"then
self.actual[decoded.endpoint]=self.actual[decoded.endpoint]or{}for _,record in ipairs(decoded.records)do
if record.value~=nil then
self.actual[decoded.endpoint][record.name]=record.value
local j=decoded.cluster..":"..record.id ..":"..decoded.endpoint
for _,route in ipairs(self.observers[j]or{})do self:observed(route,decoded,record.value)end
elseif record.status then self:log("warn","attribute raw status",record.name ..":"..record.status)end
end
end
return true
end
function e:zone_command(T,b)
self:expire(self.env.now_ms())if self.zone_pending then self:log("warn","zone command","another transaction pending");return false end
local d=self:sequence()if d==nil then return false end
local C,err=o.encode_command(self:context(64522,1),T,b,d)if not C then self:log("warn","zone command encode",err.code);return false end
if not self:send(C,"zone command")then return false end
self.zone_pending={tx=C,zone=T~=8 and b or nil,time=self.env.now_ms()}return true
end
function e:execute(j,k,b)
local route,ep=self.by_key[j],w(k)if not route or not q(route.components,k)or not ep then return false end
if j=="tracking_enabled"then
if b~="off"and b~="on"then return false end
self.tracking=b=="on"self:save();self:publish_local();self:subscribe(self.env.now_ms())return true
elseif j=="software_rectangles"then
if type(b)~="string"or not b:match"^%s*%["then return false end
local J,err=self.env.decode_json(b)if not J then self:log("warn",j,tostring(err));return false end
local X,aa=B.set_rectangles(self.policy,J)if not X then self:log("warn",j,aa.code);return false end
self.rectangles=X
self:save();self:publish_local();self:subscribe(self.env.now_ms())return true
elseif j=="native_zone_set"then
if type(b)~="string"or not b:match"^%s*{"then return false end
local n,err=self.env.decode_json(b)if type(n)~="table"then self:log("warn",j,tostring(err));return false end
for Q in pairs(n)do
if Q~="zone_id"and Q~="mask_hex"and Q~="enabled"then return false end
end
return self:zone_command(6,n)elseif j=="native_zone_remove"then return self:zone_command(8,b)elseif j=="spatial_learning"then
local d=self:sequence()if d==nil then return false end
return self:send(o.encode_command(self:context(64522,1),3,nil,d),j)elseif j=="identify"then
local d=self:sequence()if d==nil then return false end
return self:send({peer=self.peer,profile=260,endpoint=1,cluster=3,sequence=d,command=0,zcl=string.char(1,d,0,3,0)},j)elseif route.access~="RW"then return false end
if route.decode_enum then
local ag
for ae,N in pairs(route.decode_enum)do if N==b then ag=tonumber(ae)end end
if ag==nil then return false end
b=ag
end
local d=self:sequence()if d==nil then return false end
local C,err=o.encode_write(self:context(route.cluster,ep),route.attribute_id,b,d)if not C then self:log("warn",j,err.code);return false end
if not self:send(C,j)then return false end
self:read(route.cluster,route.attribute_id,ep)return true
end
function M.new(af,aq,l)
local self=setmetatable({peer=af,env=aq,counter=0,reporting_pending={},actual={},zone_ids={},report_attempted={},by_key={},reported={},tracking=false,rectangles={},observers={},accounting={sdkEnvelopeFallback=0,sdkOpaqueBody=0,familyRawArrayDecode=0,sdkTypedArraySuccess=0}},e)for _,route in ipairs(v.routes)do
self.by_key[route.key]=route
if route.cluster and route.attribute_id then
for _,ep in ipairs(route.endpoints)do
local j=route.cluster..":"..route.attribute_id ..":"..ep
self.observers[j]=self.observers[j]or{}self.observers[j][#self.observers[j]+1]=route
end
end
end
self.policy=assert(B.new(af))l=l or{}self.tracking=l.tracking==true
if type(l.rectangles)=="table"then
local O=B.set_rectangles(self.policy,l.rectangles)if O then self.rectangles=O else self:log("warn","restore policy","invalid rectangles")end
end
if type(l.reported)=="table"then
for ep,u in pairs(l.reported)do
if type(ep)=="number"and ep>=1 and ep<=10 and u==true then self.reported[ep]=true end
end
end
return self
end
return M
