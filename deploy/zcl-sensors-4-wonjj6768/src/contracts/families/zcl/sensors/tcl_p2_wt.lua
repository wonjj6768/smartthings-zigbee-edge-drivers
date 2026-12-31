local b,k,s,t,w,y,c,e,G,g,E=require"st.capabilities",require"st.zigbee.constants",require"st.zigbee.device_management",require"st.zigbee.data_types",require"contracts.helpers.family",require"protocol.zcl",1,1,1280,33,32

local function v(F,a)
local H=F.environment_info.hub_zigbee_eui
s.configure_ias_zone(a,k.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,H)y.bind_cluster(a,e,H,c)y.configure_reporting(a,{cluster=e,attribute=g,data_type=t.Uint8,minimum_interval=3600,maximum_interval=65000,reportable_change=10},c,{auto_endpoint=true})y.read_attribute(a,e,g,c)
end
local function D(a)
y.read_attribute(a,e,g,c)y.read_attribute(a,e,E,c)
end
local function l(a,p)
local B,x,q=b.waterSensor.water,b.tamperAlert.tamper,b.batteryLevel.battery


a:emit_event((p&1)~=0 and B.wet()or B.dry())a:emit_event((p&4)~=0 and x.detected()or x.clear())a:emit_event((p&8)~=0 and q.critical()or q.normal())
end
local function C(a,I)
local f,o=I.address_header,I.body.zcl_header
if not o or f.profile.value~=k.HA_PROFILE_ID or f.src_endpoint.value~=c
or f.src_addr.value~=a:get_short_address()then return end
local r,i=o.frame_ctrl,o.cmd.value
if r:is_mfg_specific_set()or not r:is_direction_set()then return end
local d,z=f.cluster.value,I.body.zcl_body
if r:is_cluster_specific_set()then
if d==G and i==0 and z.zone_status then
l(a,z.zone_status.value)end
return
end
if(i~=10 and i~=1)or(d~=G and d~=e)then return end
for _,h in ipairs(z.attr_records or{})do
if h.data then
local j,n,u=h.attr_id.value,h.data_type.value,h.data.value
if d==G and j==2 and n==t.Bitmap16.ID then
l(a,u)elseif d==e and j==g and n==t.Uint8.ID and u<=200 then
a:emit_event(b.battery.battery(math.floor(u/2+0.5)))end
end
end
end
local m,A=w.definition_registry()A({profile="safety-water-tcl-p2-wt",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,configure=v,parent_refresh=D,zigbee_message_handler=C},{w.create_fingerprint("TCL","P2-WT")})return{id="zcl.sensors.tcl_p2_wt",registrations=m}
