local j,H,o,av,L,an,M,S,D=require"contracts.helpers.aqara_h2_codec",require"protocol.zcl",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.capabilities",require"log",{},4447,64704
local ag={[16]=o.Boolean,[32]=o.Uint8,[33]=o.Uint16,[41]=o.Int16,[35]=o.Uint32,[57]=o.SinglePrecisionFloat,[65]=o.OctetString}
local function ao(v)
if type(v)=="table"and v.value~=nil then return v.value end
return v
end
local function e(b,Z,id,c,n,aq,ad)
if n==nil then return end
local ai,V=aq and{value=n,unit=aq}or n,L.get_capability_definition(id,1)
b:emit_component_event({id=Z},V[c](ai,ad))
end
local function T(i,c)
local rx=i and i.zb_rx
if not rx then return nil end
local h=rx.body.zcl_header
for _,B in ipairs(rx.body.zcl_body.attr_records or{})do
if B.attr_id.value==c then
return{profile=rx.address_header.profile.value,cluster=rx.address_header.cluster.value,endpoint=rx.address_header.src_endpoint.value,manufacturer=h.frame_ctrl:is_mfg_specific_set()and h.mfg_code.value or nil,frame_type=h.frame_ctrl:get_frame_type(),server_to_client=h.frame_ctrl:is_direction_set(),command=h.cmd.value,datatype=B.data_type and B.data_type.value,status=B.status and B.status.value}end
end
end
local function at(b,f,c,t,n)
local Y
if t.ID==57 then
Y=t.deserialize(require"st.buf".Reader(string.pack("<f",n)))else Y=t(n)end
local tx=av.write_manufacturer_specific_attribute(b,D,c,S,t,Y)b:send(tx:to_endpoint(f))
end
function M.build(u)
local P=u.model=="WP-P09D"local s,l,E,X,y=P and{1,2,3}or{1},P and{[1]="main",[2]="socketTwo",[3]="usb"}or{[1]="main"},{},{},{}
local function au(k,c,name,f,t,g)
g=g or{}g.name,g.endpoint,g.component=name,f,l[f]g.data_type=t and ag[t]or nil
g.read_on_configure,g.read_on_refresh,g.configure_reporting=false,false,false
g.suppress_optimistic_state=true
local C=H.cluster_attribute(k,c,g)E[#E+1]=C
return C
end
local function p(k,c,name,f,t,m,fn,ae)
local r=k==D and m==S
local ac={cluster=k,endpoint=f,datatype=t,manufacturer=m,allow_unflagged_manufacturer=r}local C=au(k,c,name,f,t,{read_only=true,mfg_code=not r and m or nil,
handler=function(b,I,i)
if j.accept_rx(ac,T(i,c))then fn(b,ao(I),i)end
end
})if ae then X[#X+1]={k,c,f,m}end
return C
end
local function R(name,f,k,fn)
return au(k,nil,name,f,nil,{write_only=true,
sender=function(b,_,n,i)
local K=fn(b,n,i)if K==false then an.warn(u.model.." "..name .." rejected")else an.info(u.model.." "..name .." queued; awaiting device report")end
return K
end
})
end
for _,q in ipairs(s)do
local as=p(6,0,"observed_switch",q,16,nil,function(d,v)
e(d,l[q],"switch","switch",j.switch(v))
end,true)
as.reporting_defaults={minimum_interval=0,maximum_interval=65000,reportable_change=1}
R("switch",q,6,function(d,v)
if type(v)~="boolean"then return false end
H.send_raw_cluster_command(d,6,v and 1 or 0,"",q,nil,nil,false)H.read_attribute(d,6,0,q)return true
end)
y[#y+1]={cluster=6,attribute=0,data_type=o.Boolean,minimum_interval=0,maximum_interval=65000,reportable_change=1,endpoint=q}local ap=P and({[1]="main",[2]="socketOneUsbPower",[3]="socketTwo"})[q]or"main"
local ar=p(2820,1291,"observed_power",q,41,nil,function(d,v)
e(d,ap,"powerMeter","power",j.power(v),"W")
end,not P)
if not P then
ar.reporting_defaults={minimum_interval=10,maximum_interval=65000,reportable_change=5}end
end
if not P then
y[#y+1]={cluster=2820,attribute=1291,data_type=o.Int16,minimum_interval=10,maximum_interval=65000,reportable_change=5,endpoint=1}end
for _,setting in ipairs(u.settings)do
local O=setting.global and s or{setting.endpoint}
local function am(v)
if setting.lookup then return j.enum_from(v,setting.lookup)end
return j.overload(v,setting.maximum)
end
for _,q in ipairs(O)do
p(D,setting.attribute,"observed_"..setting.mapping,q,setting.datatype,S,function(d,v)
e(d,setting.component,setting.capability,setting.state,am(v),setting.unit)
end,setting.readable)
end
R(setting.mapping,setting.endpoint,D,function(d,v)
local I
if setting.lookup then I=j.enum_to(v,setting.lookup)else I=j.overload(v,setting.maximum)end
if I==nil then return false end
if setting.datatype==16 then I=I==1 end
at(d,setting.endpoint,setting.attribute,ag[setting.datatype],I)if setting.readable then H.read_attribute(d,D,setting.attribute,setting.endpoint,S)end
return true
end)
end
local function J(b,q,tag,n)
if tag==240 then
for _,setting in ipairs(u.settings)do
if setting.attribute==240 then
e(b,setting.component,setting.capability,setting.state,j.enum_from(n,setting.lookup),setting.unit)end
end
return
end
local G,x=j.telemetry(tag,n)if G=="energy"then e(b,"main",u.energy_capability,"energy",x,"kWh")elseif G=="current"then e(b,"main","currentMeasurement","current",x,"A")elseif G=="power"then e(b,"main","powerMeter","power",x,"W")elseif G=="outageCount"then
e(b,"main",u.outage_capability,"outageCount",x)elseif G=="switch"and not P then e(b,l[q],"switch","switch",x)end
end
for _,q in ipairs(s)do
for _,tag in ipairs{5,100,149,151,152}do
local af=tag==5 and"outage_count"or tag==149 and"lumi_energy"or"lumi_tag_"..tag
p(D,tag,af,q,nil,S,function(d,v,i)
local w=T(i,tag)if w.datatype and(w.datatype==16 or
(w.datatype>=32 and w.datatype<=45)or w.datatype==57 or w.datatype==58)then
J(d,q,tag,v)end
end,false)
end
p(D,247,"lumi_heartbeat",q,65,S,function(d,v)
local Q,failure=j.heartbeat(v)if not Q then an.warn(u.model.." heartbeat rejected: "..failure);return end
for _,tag in ipairs{5,100,149,151,152,240}do
if Q[tag]~=nil then J(d,q,tag,Q[tag])end
end
end,false)
end
if P then
for q=1,2 do
p(18,85,"button_action",q,33,nil,function(d,v)
e(d,l[q],"button","button",j.action(v),nil,{state_change=true})
end,false)
end
end
R("identify",1,3,function(d,v)
v=j.number(v,1,30,true)if not v then return false end
H.send_raw_cluster_command(d,3,0,string.pack("<I2",v),1,nil,nil,false)return true
end)
local function U(b)
for _,ah in ipairs(X)do H.read_attribute(b,ah[1],ah[2],ah[3],ah[4])end
end
local z={main=1}if P then z={main=1,socketTwo=2,usb=3,socketOneUsbPower=2}end
return{profile=u.profile,package_group="zcl-plugs",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,component_to_endpoint_map=z,endpoint_to_component_map=l,zcl_clusters=E,capability_commands=u.commands,parent_refresh=U,
runtime_start=function(b)
if P then
for _,al in ipairs{"main","socketTwo"}do
e(b,al,"button","supportedButtonValues",{"pushed","double","held","up"})e(b,al,"button","numberOfButtons",1)end
end
end,
configure=function(aa,b)
for _,q in ipairs(s)do H.bind_cluster(b,6,aa.environment_info.hub_zigbee_eui,q)end
if not P then H.bind_cluster(b,2820,aa.environment_info.hub_zigbee_eui,1)end
for _,ab in ipairs(y)do H.configure_reporting(b,ab,ab.endpoint)end
U(b)
end,
announce_handler=function()return true end
}
end
return M
