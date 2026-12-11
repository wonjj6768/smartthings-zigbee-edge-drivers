local n,l,k,z,I,M=require"contracts.helpers.ikea_bilresa_codec",require"protocol.zcl",require"st.capabilities",require"st.zigbee.data_types",require"log",{}
function M.event(r,t)
return function(...)
local q=k.get_capability_definition(r,1)return q[t](...)
end
end
local function g(c,o,value,d,E,x)
if o==nil or value==nil then return end
local N=E and{value=value,unit=E}or value
local event=o(N,x and{state_change=true}or nil)if event then
if d and d~="main"then c:emit_component_event({id=d},event)else c:emit_event(event)end
end
end
function M.start(c,contract)
for _,d in ipairs{"button1","button2"}do
g(c,k.button.supportedButtonValues,contract.button_values,d)end
if contract.model=="09BA"then g(c,k.knob.supportedAttributes,{"rotateAmount"})end
end
function M.receive(c,contract,w,bytes,P)
if c:get_manufacturer()~="IKEA of Sweden"or c:get_model()~=contract.model
or w.manufacturer~="IKEA of Sweden"or w.model~=contract.model then return false end
local u,D=n.decode(w,bytes)if u==nil then return false,D end
local y="__bilresa_"..contract.model
local s=c:get_field(y)or{}for _,event in ipairs(u)do
if n.accept(s,event,P)then
if event.kind=="battery"then
g(c,contract.builders.battery_percent,event.value,nil,"%")g(c,k.battery.battery,math.floor(event.value+0.5))elseif event.kind=="voltage"then g(c,k.voltageMeasurement.voltage,event.value,nil,"V")else
for _,key in ipairs{"action","group","level","transition","rate","step"}do
g(c,contract.builders[key],event[key],nil,key=="transition"and"s"or nil,true)end
local d,value
if event.action=="on"then d,value="button1","pushed"elseif event.action=="off"then d,value="button2","pushed"elseif event.action=="on_double"then d,value="button1","double"elseif event.action=="off_double"then d,value="button2","double"elseif contract.model=="09B9"and event.action=="brightness_move_up"then d,value="button1","held"elseif contract.model=="09B9"and event.action=="brightness_move_down"then d,value="button2","held"end
if d then g(c,k.button.button,value,d,nil,true)end
if contract.model=="09BA"then
local F=n.knob_delta(s,event)g(c,k.knob.rotateAmount,F,nil,"%",true)end
I.info("BILRESA "..contract.model.." received "..event.action)end
end
end
c:set_field(y,s,{persist=false})return true
end
function M.message(c,contract,R)
local a,b=R.address_header,R.body
if not a or not b then return false end
local bytes=b.body_bytes
if type(bytes)~="string"then
if not b.zcl_header or not b.zcl_body then return false end
bytes=b.zcl_body.body_bytes or b.zcl_body:_serialize()bytes=b.zcl_header:_serialize()..bytes
end
return M.receive(c,contract,{manufacturer=c:get_manufacturer(),model=c:get_model(),peer=tostring(a.src_addr.value),expected_peer=tostring(c:get_short_address()),endpoint=a.src_endpoint.value,profile=a.profile.value,cluster=a.cluster.value,group=a.dest_addr and a.dest_addr.value or nil},bytes,require"cosock.socket".gettime())
end
function M.refresh(c)
l.read_attribute(c,1,33,1)l.read_attribute(c,1,32,1)
end
function M.configure(C,c)
local G=C.environment_info.hub_zigbee_eui
l.bind_cluster(c,1,G,1)l.configure_reporting(c,{cluster=1,attribute=33,data_type=z.Uint8,minimum_interval=3600,maximum_interval=65000,reportable_change=10},1)l.read_attribute(c,1,33,1)for _,A in ipairs{6,8}do l.bind_cluster(c,A,G,1)end
end
function M.identify(c,value)
local p=n.identify_payload(value)if not p then return false end
local Q=l.send_raw_cluster_command(c,3,0,p,1)if Q==false then I.warn"BILRESA identify send failed"end
return Q
end
function M.mappings(v)
local m={}for _,attr in ipairs{33,32}do
m[#m+1]=l.cluster_attribute(1,attr,{name=v.."_observed_"..attr,endpoint=1,component="main",data_type=z.Uint8,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,
handler=function()end})
end
m[1].reporting_defaults={minimum_interval=3600,maximum_interval=65000,reportable_change=10}m[#m+1]=l.cluster_attribute(3,nil,{name=v.."_identify",endpoint=1,component="main",write_only=true,suppress_optimistic_state=true,read_on_configure=false,read_on_refresh=false,
sender=function(c,_,value,i)
local d=i and(i.component_id or
(type(i.component)=="table"and i.component.id)or i.component)if d and d~="main"then return false end
return M.identify(c,value)
end})
return m
end
return M
