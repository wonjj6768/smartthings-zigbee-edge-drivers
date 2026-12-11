local U,I,l,P,x,s,Q,ah,w,B,M,L,N,O,C,o=require"contracts.helpers.aqara_fp400_runtime",require"contracts.helpers.aqara_fp400_contract",require"st.capabilities",require"runtime.capability_binding",require"st.zigbee.messages",require"st.zigbee.constants",require"st.zigbee.generic_body",require"protocol.zcl",require"st.json",require"log",{},"aqara_fp400_runtime","aqara_fp400_local_policy","aqara_fp400_poll",{__jsontype="array"},{[1024]=true,[1030]=true,[128]=true,[64522]=true,[64523]=true,[64524]=true}
local function v(a)
return a:get_manufacturer()=="Aqara"and a:get_model()=="lumi.models.4447_8295"
end
local function E()
local Z=require"cosock.socket"return Z.gettime()*1000
end
local function A(a)
return{now_ms=E,
log=function(ac,operation,X)
local ab=ac=="warn"and B.warn or B.trace
ab("FP400 "..operation..": "..tostring(X))
end,
encode_json=w.encode,
array=function(d)return setmetatable(d,w.array_mt or C)end,
decode_json=function(J)
if type(J)~="string"then return nil,"JSON string required"end
local ok,d,y,S=pcall(w.decode,J)if not ok or d==nil then return nil,S or d or"invalid JSON"end
if type(y)=="number"and J:sub(y):find"%S"then
return nil,"trailing JSON data"end
return d
end,
persist=function(g)
local h={}for u,j in pairs(g.reported or{})do h[tostring(u)]=j end
a:set_field(N,w.encode{tracking=g.tracking,rectangles=g.rectangles,reported=h},{persist=true})
end,
bind=function(u,m)
B.warn"FP400 bind requires the real family configure driver context"return false
end,
send=function(tx)
if tx.peer~=tostring(a:get_short_address())then return false end
local R=x.ZigbeeMessageTx{address_header=x.AddressHeader(s.HUB.ADDR,s.HUB.ENDPOINT,a:get_short_address(),tx.endpoint,tx.profile,tx.cluster),body=Q.GenericBody(tx.zcl)}a:send(R)return true
end,
publish=function(k,e,d,W)
if not a:supports_capability_by_id(k.capability_id,e)then return false end
local payload,K={value=d},k.key=="illuminance"and"lux"or k.value_contract and k.value_contract.unit
if K then payload.unit=K end
local t
if k.capability_id=="occupancySensor"then
t=l.occupancySensor.occupancy(payload)elseif k.capability_id=="illuminanceMeasurement"then
t=l.illuminanceMeasurement.illuminance(payload)else
return P.emit_state(a,e,k.capability_id,d,{unit=K,state_change=W==true})end
if e=="main"then a:emit_event(t)else a:emit_component_event({id=e},t)end
return true
end
}
end
local function q(a)
if not v(a)then return nil end
local D,b=tostring(a:get_short_address()),a:get_field(L)if not b or b.peer~=D then
local g=a:get_field(N)if type(g)=="string"then
g=w.decode(g)local h={}for u,j in pairs(g.reported or{})do h[tonumber(u)]=j end
g.reported=h
end
b=U.new(D,A(a),g)a:set_field(L,b,{persist=false})end
return b
end
function M.run(a,operation,V)
local ok,d=pcall(V)if not ok then B.warn("FP400 "..operation.." failed: "..tostring(d));return false end
if d==false then B.warn("FP400 "..operation.." rejected")end
return d~=false
end
function M.execute(a,af,f,d)
local b=q(a)if not b then return false end
local e=f and f.component_id
if not e then return false end
local u=I.endpoint(e)if not u then return false end
if f.endpoint and f.endpoint~=u then return false end
return M.run(a,af,function()return b:execute(af,e,d)end)
end
function M.receive_raw(a,D,u,m,T,r,p)
local b=q(a)if not b then return false end
return M.run(a,"raw receive",function()
return b:receive({manufacturer=a:get_manufacturer(),model=a:get_model(),peer=tostring(D),expected_peer=b.peer,endpoint=u,cluster=m,profile=T},r,p)
end)
end
function M.message(a,rx)
local c,i=rx.address_header,rx.body
if not c or not i or not v(a)then return false end
if not o[c.cluster.value]then return true end
if not i.zcl_header and type(i.body_bytes)=="string"then
if c.profile.value~=260 or c.src_endpoint.value~=1
or(c.cluster.value~=64522 and c.cluster.value~=64523)or not rx.body_length or rx.body_length.value~=#i.body_bytes then return false end
return M.receive_raw(a,c.src_addr.value,c.src_endpoint.value,c.cluster.value,c.profile.value,i.body_bytes,"SDK_ENVELOPE_GENERIC_FALLBACK")end
if not i.zcl_header or not i.zcl_body then return false end
local d=i.zcl_body
for _,G in ipairs(d.attr_records or{})do
if G.data_type and G.data_type.value==72 then
B.warn"FP400 unexpected typed ARRAY retained; refusing to serialize it as original FP400 wire"return false
end
end
local payload,p=d.body_bytes or d:_serialize(),type(d.body_bytes)=="string"and"SDK_OPAQUE_BODY"or"SDK_NATIVE_SCALAR"return M.receive_raw(a,c.src_addr.value,c.src_endpoint.value,c.cluster.value,c.profile.value,i.zcl_header:_serialize()..payload,p)
end
function M.start(a)
local b=q(a)if not b then return end
b:publish_local()b:subscribe(E())local z=a:get_field(O)if z then a.thread:cancel_timer(z)end
local ae=a.thread:call_on_schedule(60,function()
M.run(a,"60s poll",function()return q(a):tick()end)
end,"FP400 poll")
a:set_field(O,ae,{persist=false})
end
function M.refresh(a)
local b=q(a)
return b and M.run(a,"refresh",function()return b:refresh()end)or false
end
function M.configure(Y,a)
local b=q(a)if not b then return false end
b.env.bind=function(u,m)
return ah.bind_cluster(a,m,Y.environment_info.hub_zigbee_eui,u)
end
return M.run(a,"configure",function()return b:configure()end)
end
return M
