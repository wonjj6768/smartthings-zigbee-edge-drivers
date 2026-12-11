local r,f,h,b,c=require"protocol.zcl",require"contracts.helpers.family",require"contracts.helpers.aqara_fp400_edge",require"contracts.helpers.aqara_fp400_contract",require"st.zigbee.data_types"local k,m=f.definition_registry()local d,l={},{Enum8=c.Enum8,Uint8=c.Uint8,Uint16=c.Uint16,Boolean=c.Boolean,Bitmap8=c.Bitmap8,["OctetString length40"]=c.OctetString,["ARRAY of STRUCT"]=c.Array,["ARRAY(Uint8)"]=c.Array,["STRUCT(Uint16,Uint16,Uint16)"]=c.Structure}for _,route in ipairs(b.routes)do
if route.cluster and route.attribute_id then
for _,p in ipairs(route.endpoints)do
local part=b.component(p)d[#d+1]=r.cluster_attribute(route.cluster,route.attribute_id,{name="observed_"..route.key.."_"..part,endpoint=p,component=part,read_only=true,read_on_configure=false,read_on_refresh=false,data_type=l[route.wire_type],mfg_code=route.cluster>=64522 and 4447 or nil,
handler=function()end
})end
end
if route.command then
local j=route
for _,part in ipairs(route.components)do
local g=part
d[#d+1]=r.cluster_attribute(route.key=="identify"and 3 or route.cluster or 64524,nil,{name=route.mapping_name,component=g,endpoint=b.endpoint(g),write_only=true,suppress_optimistic_state=true,read_on_configure=false,read_on_refresh=false,
sender=function(e,_,q,n)
return h.execute(e,j.key,n,q)
end
})end
end
end
local o={package_group="aqara-fp400",profile="sensors-aqara-fp400",magic_packet=false,initial_custom_state_query=false,query_on_announce=false,zcl_clusters=d,capability_commands=b.capability_commands,
component_to_endpoint=function(_,part)return b.endpoint(part)end,
endpoint_to_component=function(_,p)return b.component(p)end,
zigbee_message_handler=function(e,t)
h.run(e,"message",function()return h.message(e,t)end)
end,
runtime_start=h.start,configure=h.configure,parent_refresh=h.refresh,
announce_handler=function(e)
h.refresh(e)return true
end
}m(o,{f.create_fingerprint("Aqara","lumi.models.4447_8295")})return{id="zcl.sensors.aqara_fp400",registrations=k}
