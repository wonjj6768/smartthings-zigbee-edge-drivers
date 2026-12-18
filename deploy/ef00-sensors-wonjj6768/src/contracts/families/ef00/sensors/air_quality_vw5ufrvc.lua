local e,t,h,l,s=require"protocol.tuya",require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"log"local i,m=l.definition_registry()local k=e.converter
local function b(d)
return t.normalize_endpoint(d:get_endpoint_for_component_id"main")
end
local function c(n,q,o)
local j=k.signed_number_pair(n)
return function(f,d,a)
if a.datatype~=e.DP_TYPE_VALUE or a.length~=4 or type(f)~="number"then
s.info(string.format("vw5ufrvc: ignored DP%d datatype/width outside numeric contract",a.dp))return nil
end
f=j.from(f,d,a)if f<q or f>o then
s.info(string.format("vw5ufrvc: ignored DP%d outside official event schema",a.dp))return nil
end
return f
end
end
t.register_cluster_command_handler(61184,10,function(d,r,p)
if d:get_manufacturer()~="_TZE204_vw5ufrvc"or d:get_model()~="TS0601"then
return false
end
local g=e.parse_datapoint_report(p)if g==nil then return false end
for _,a in ipairs(g.datapoints)do
e.apply_datapoint_mapping(d,a,r.datapoints,{frame=g,endpoint=a.endpoint or g.endpoint})end
return true
end)
m({profile="sensors-tuya-air-vw5ufrvc",magic_packet=true,query_on_configure=true,mcu_version_request_on_configure=true,query_on_announce=true,time_start="off",zcl_clusters={},zcl_configure=false,datapoints={e.dp_co2(2,{endpoint=b,read_only=true,from_device=c(1,0,1000000),emit=h.co2()}),e.dp_temperature(18,{endpoint=b,read_only=true,signed=true,from_device=c(10,-460,10000),emit=h.temperature"C"}),e.dp_humidity(19,{endpoint=b,read_only=true,from_device=c(1,0,100),emit=h.humidity()}),e.dp_voc(21,{endpoint=b,read_only=true,from_device=c(1,0,1000000),emit=h.voc"ppb"}),e.dp_formaldehyde(22,{name="formaldehyd",endpoint=b,read_only=true,from_device=c(1000,0,1000000),emit=h.formaldehyde"mg/m^3"})}},{l.create_fingerprint("_TZE204_vw5ufrvc","TS0601")})return{id="ef00.sensors.air_quality_vw5ufrvc",registrations=i}
