local O,o,S,u,G,F=require"contracts.helpers.family",require"protocol.zcl",require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"st.capabilities"local v,T=O.definition_registry()local N,EM,SE=6,2820,1794
local function n(a,h)
local B=a:get_endpoint(h)if B and a:supports_server_cluster(h,B)then return B end
for _,U in pairs(a.zigbee_endpoints or{})do
if a:supports_server_cluster(h,U.id)then return U.id end
end
end
local function j(a,d)
return n(a,d.cluster_id)
end
local function ae(k)
return k==nil or k=="main"
end
local function z(a,id,Z,k)
local B=n(a,N)if not B or not ae(k)then return false end
return o.send_raw_cluster_command(a,N,id,Z,B)~=false
end
local function C(a,_,b,c)
if type(b)~="boolean"then return false end
if not n(a,N)then return true end
return z(a,b and 1 or 0,"",c.component_id)
end
local function X(a,M,J,e)
local function Q(i)
if type(i)~="number"or i~=i or i<0 or i>6553.4 then return end
local W=math.floor(i*10+0.5)if W<=65534 then return W end
end
local L,q=Q(M),Q(J)if not L or not q then return false end
return z(a,66,string.pack("<BI2I2",0,L,q),e.component)
end
local function t(a,d,b,c)
local B=n(a,N)if not B or not ae(c.component_id)then return false end
local f=d.to_device(b)if f==nil then return false end
local tx=G.write_attribute(a,u.ClusterId(N),u.AttributeId(d.attribute_id),d.data_type(f))if a:send(tx:to_endpoint(B))==false then return false end
o.read_mapping(a,d,c)return true
end
local function K(b)
if b==true or b==1 then return true end
if b==false or b==0 then return false end
end
local aa,H,ah={off=0,on=1,toggle=2,previous=255},{[0]="off",[1]="on",[2]="toggle",[255]="previous"},{ON=true,OFF=false}
local function E(p,ab)
return{endpoint=j,component="main",read_only=true,read_on_configure=true,scale=1,use_reported_unity_scaler=true,poll_interval=0,minimum_interval=10,maximum_interval=65000,physical_reportable_change=ab,metering_kind=p}
end
local x={o.switch{endpoint=j,component="main",data_type=u.Boolean,minimum_interval=0,maximum_interval=65000,reportable_change=1,read_on_configure=true,suppress_optimistic_state=true,sender=C,from_device=K},o.cluster_attribute(N,16387,{name="mpl_power_on_behavior",endpoint=j,component="main",data_type=u.Enum8,emit=S.mplPowerOnBehavior(),read_on_configure=true,suppress_optimistic_state=true,sender=t,
from_device=function(f)return H[f]end,
to_device=function(b)return aa[b]end
}),o.cluster_attribute(N,32784,{name="mpl_child_safety_lock",endpoint=j,component="main",data_type=u.Boolean,emit=S.mplChildLock(),read_on_configure=true,suppress_optimistic_state=true,sender=t,
from_device=function(f)
local V=K(f)if V~=nil then return V and"ON"or"OFF"end
end,
to_device=function(b)return ah[b]end
}),o.power(E("power",5)),o.current(E("current",0.05)),o.voltage(E("voltage",5)),o.energy(E("energy",0.1)),o.cluster_attribute(SE,1024,{name="mpl_demand",endpoint=j,component="main",read_only=true,read_on_configure=false,read_on_refresh=false,data_type=u.Int24,emit=S.power()})}x[4].poll_interval=nil
local function D(a,c,l)
local rx=c.zb_rx
if not rx then return true end
local y,R=rx.address_header,rx.body
local r=R and R.zcl_header
if not r or y.profile.value~=260 or y.cluster.value~=l.cluster_id
or y.src_endpoint.value~=n(a,l.cluster_id)or c.mfg_code~=nil or r.frame_ctrl:is_mfg_specific_set()or not r.frame_ctrl:is_direction_set()or r.frame_ctrl:get_frame_type()~=0 then return false end
local ac=r.cmd.value
if ac~=10 and ac~=1 then return false end
local A=false
for _,s in ipairs(R.zcl_body.attr_records or{})do
if s.attr_id.value==l.attribute_id then
local I=s.status and s.status.value
if A or(ac==1 and I~=0)or(I~=nil and I~=0)or not s.data_type or s.data_type.value~=l.data_type.ID then return false end
A=true
end
end
return A
end
local function w(a,p,c,af)
local f=c.raw_value
if type(f)~="number"or f%1~=0 then return end
if p=="power"then
if f<=-32768 or f>32767 then return end
elseif p=="energy"then
if f<0 or f>=0xffffffffffff then return end
elseif p=="demand"then
if f<=-8388608 or f>8388607 then return end
elseif f<0 or f>=65535 then return end
local function P(ai)
local ag=p=="demand"and"energy"or p
return a:get_field(string.format("_zcl_metering:%s:%s:%d",ag,ai,c.endpoint))
end
local g,m=P"multiplier",P"divisor"if not g or not m or g==0 or m==0 then return f end
if g<0 or m<0 then return end
if p=="energy"then return f*(g/m)end
if p=="demand"then return f*(g/m)*1000 end
return af
end
for _,d in ipairs(x)do
local l=o.mapping_meta(d,false)local Y=l.from_device
d.from_device=function(b,a,c)
if not D(a,c,l)then return end
if l.name=="mpl_demand"then return w(a,"demand",c,b)end
if l.metering_kind then return w(a,l.metering_kind,c,b)end
return Y(b)
end
end
T({profile="plugs-easyiot-zb-mpl01",zcl_clusters=x,capability_commands={{capability_id="statelessPowerToggleButton",command_name="setButton",mapping_name="mpl_toggle",argument_name="button"},{capability_id="concertmirror08464.mplTimedOn",command_name="turnOnFor",mapping_name="mpl_timed_on",argument_name="onTime"},{capability_id="concertmirror08464.mplTimedOn",command_name="waitAfterOff",mapping_name="mpl_off_wait",argument_name="offWaitTime"}},protocol_writers={
mpl_toggle=function(a,b,e)
return b=="powerToggle"and z(a,2,"",e.component)
end,
mpl_timed_on=function(a,b,e)
local wait=e.args and e.args.offWaitTime
return X(a,b,wait==nil and 0 or wait,e)
end,
mpl_off_wait=function(a,b,e)
return X(a,0,b,e)
end
},
runtime_start=function(a)
a:emit_component_event({id="main"},F.statelessPowerToggleButton.availablePowerToggleButtons{"powerToggle"})return true
end,
configure=function(ad,a)
for _,h in ipairs{N,EM,SE}do
local B=n(a,h)if B then o.bind_cluster(a,h,ad.environment_info.hub_zigbee_eui,B)end
end
end
},{O.create_fingerprint("easyiot","ZB-MPL01")})o.attach_reporting_capabilities(v,{{1,"rpt-zcs"}})return{id="zcl.plugs.easyiot_zb_mpl01",registrations=v}
