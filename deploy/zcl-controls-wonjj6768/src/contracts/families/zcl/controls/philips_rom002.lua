local H,D,x,m,e,y,V=require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.hue_wired_codec",require"st.capabilities",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"log"local B,K=D.definition_registry()local C,E="concertmirror08464.hueRomDeviceMode","concertmirror08464.hueRomAction"
local function n(a,S,F,g,d,R)
if g==nil then return end
a:emit_component_event({id=d or"main"},m.get_capability_definition(S,1)[F](g,R))
end
local function w(a)return H.read_attribute(a,0,52,1,4107)end
local function t(a,_,g,_,p)
local T=x.mode_to(g)if T==nil then return false end
local o=y.write_attribute(a,e.ClusterId(0),e.AttributeId(52),e.Enum8(T)):to_endpoint(1)o.body.zcl_header.frame_ctrl:set_mfg_specific()o.body.zcl_header.mfg_code=e.Uint16(4107)if p then o.body.zcl_header.frame_ctrl:set_disable_default_response()end
local U=a:send(o)if U==false then V.warn"ROM002 device_mode send rejected";return false end
w(a)return true
end
local function c(g)return type(g)=="table"and g.value or g end
local function v(Q,a)
local I,j,N,r,k=c(Q.address_header.src_endpoint),c(Q.address_header.cluster),c(Q.address_header.profile),Q.body.zcl_header,Q.body.zcl_body
local h,f=c(r.cmd),c(r.mfg_code)if I~=1 or N~=260 then return end
local u=c(r.frame_ctrl)if type(u)=="number"and(u&3~=1 or j==64512 and u&8==0)then return end
local i,d,button
if j==64512 and h==0 and f==4107 then
local s,A=c(k.button),c(k.type)if s~=nil and A~=nil then
i,d,button=x.notification(s,A)else
i,d,button=x.notification_payload(k.body_bytes)end
elseif f==nil and j==6 and h==2 then i="toggle"elseif f==nil and j==8 and(h==1 or h==5)then
local z=c(k.move_mode or k.movemode)if z==nil and type(k.body_bytes)=="string"and(#k.body_bytes==2 or #k.body_bytes==4)then
z=k.body_bytes:byte(1)end
if z==0 or z==1 then i=z==1 and"brightness_move_down"or"brightness_move_up"end
elseif f==nil and j==8 and(h==3 or h==7)then i="brightness_stop"end
if i==nil then return end
local q=c(r.seqno)if q~=nil then
local P,b=os.time(),a:get_field"hue_rom_transactions"or{}for _,L in ipairs(b)do if L.sequence==q and L.expiry>P then return end end
for M=#b,1,-1 do if b[M].expiry<=P then table.remove(b,M)end end
if #b>4 then table.remove(b,1)end
b[#b+1]={sequence=q,expiry=P+10}a:set_field("hue_rom_transactions",b)end
n(a,E,"action",i,"main",{state_change=true})if d then n(a,"button","button",button,d,{state_change=true})end
end
local l={profile="buttons-philips-rom002",component_to_endpoint_map={main=1,left=1,right=1},endpoint_to_component_map={[1]="main"},initial_custom_state_query=false,capability_commands={{capability_id=C,command_name="setDeviceMode",mapping_name="hue_rom_device_mode",argument_name="deviceMode"}},zcl_clusters={H.cluster_attribute(0,52,{name="hue_rom_device_mode",endpoint=1,component="main",mfg_code=4107,data_type=e.Enum8,suppress_optimistic_state=true,sender=t,
from_device=x.mode_from,emit=function(a,g)return m.get_capability_definition(C,1).deviceMode(g)end})
},
configure=function(G,a)
H.bind_cluster(a,6,G.environment_info.hub_zigbee_eui,1)H.bind_cluster(a,64512,G.environment_info.hub_zigbee_eui,1)t(a,nil,"single_rocker",nil,true)
end,
runtime_start=function(a)
for _,S in ipairs{"left","right"}do
n(a,"button","supportedButtonValues",{"pushed","held"},S)n(a,"button","numberOfButtons",1,S)end
return true
end,
parent_refresh=function(a)w(a);return true end
}for _,J in ipairs{{64512,0,4107},{6,2},{8,1},{8,5},{8,3},{8,7}}do
l.zcl_clusters[#l.zcl_clusters+1]=H.cluster_attribute(J[1],nil,{name="hue_rom_action",endpoint=1,mfg_code=J[3],command_id=J[2],read_only=true,command_extractor=v})end
K(l,{D.create_fingerprint("Signify Netherlands B.V.","ROM002")})return{id="zcl.controls.philips_rom002",registrations=B}
