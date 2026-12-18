local f,B,t,g=require"protocol.tuya",require"protocol.zcl",require"contracts.helpers.family",require"st.capabilities"local o,x=t.definition_registry()
local function c(identifier,v,y)
return function(b,a)
local u=g.get_capability_definition("concertmirror08464."..identifier,1)b:emit_event(u[v](y and{value=a,unit=y}or a))
end
end
local function d(q,p)
return function(a,_,e)
if not e or e.datatype~=f.DP_TYPE_VALUE or e.length~=4 then return nil end
if type(a)~="number"or a%1~=0 or a<q or a>p then return nil end
return a
end
end
local function l(q,p)
return function(a)
if type(a)~="number"or a%1~=0 or a<q or a>p then return nil end
return a
end
end
local function w(z)
return function(a,_,e)
if not e or e.datatype~=f.DP_TYPE_ENUM or e.length~=1 then return nil end
return z[a]
end
end
local function m(n,b)
local k=b:get_manufacturer()if b:get_model()~="TS0601"or(k~="_TZE2841000000_yfttaycl"and
k~="_TZE284_yfttaycl")then return nil end
local h,j=n.address_header,n.body and n.body.zcl_header

if not h or not j or h.profile.value~=260 or h.cluster.value~=61184 or
h.src_endpoint.value~=1 or j.cmd.value~=10 or
j.frame_ctrl:get_frame_type()~=1 or not j.frame_ctrl:is_direction_set()or
j.frame_ctrl:is_mfg_specific_set()then return nil end
local i=b:get_short_address()if type(i)=="string"then i=tonumber(i,16)end
if h.src_addr.value~=i then return nil end
local s=f.parse_datapoint_report(n)if s==nil then return nil end
for _,r in ipairs(s.datapoints)do
f.apply_datapoint_mapping(b,r,o[1].datapoints,{frame=s,endpoint=r.endpoint or s.endpoint})end
return nil
end
x({profile="sensors-lincukoo-n02-z10t",zcl_configure=false,zcl_clusters={B.cluster_attribute(61184,nil,{name="n02_report_alt",endpoint=1,command_id=10,read_only=true,configure_reporting=false,read_on_configure=false,read_on_refresh=false,command_extractor=m})},magic_packet=true,mcu_version_request_on_configure=true,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,time_start="off",capability_commands={{capability_id="concertmirror08464.n02ReportThreshold",command_name="setNoiseReportThreshold",argument_name="noiseReportThreshold",mapping_name="n02_noise_report_threshold"},{capability_id="concertmirror08464.n02ChangeThreshold",command_name="setNoiseChangeThreshold",argument_name="noiseChangeThreshold",mapping_name="n02_noise_change_threshold"},{capability_id="concertmirror08464.n02HoldTime",command_name="setNoiseHoldTime",argument_name="noiseHoldTime",mapping_name="n02_noise_hold_time"},{capability_id="concertmirror08464.n02Indicator",command_name="setIndicator",argument_name="indicator",mapping_name="n02_indicator"}},datapoints={f.dp_numeric(1,{name="n02_sound_value",endpoint=1,read_only=true,from_device=d(60,130),
emit=function(b,a)
b:emit_event(g.soundPressureLevel.soundPressureLevel{value=a,unit="dB"})
end
}),f.dp_enum(8,{name="n02_noise_status",endpoint=1,read_only=true,from_device=w{[0]="low",[1]="high"},emit=c("n02NoiseStatus","noiseStatus")}),f.dp_numeric(12,{name="battery",endpoint=1,read_only=true,from_device=d(0,100),
emit=function(b,a)b:emit_event(g.battery.battery(a))end
}),f.dp_numeric(14,{name="n02_noise_report_threshold",endpoint=1,suppress_optimistic_state=true,from_device=d(80,130),to_device=l(80,130),emit=c("n02ReportThreshold","noiseReportThreshold","dB")}),f.dp_numeric(21,{name="n02_noise_change_threshold",endpoint=1,suppress_optimistic_state=true,from_device=d(5,20),to_device=l(5,20),emit=c("n02ChangeThreshold","noiseChangeThreshold","dB")}),f.dp_numeric(22,{name="n02_noise_hold_time",endpoint=1,suppress_optimistic_state=true,from_device=d(10,300),to_device=l(10,300),emit=c("n02HoldTime","noiseHoldTime","s")}),f.dp_binary(23,{name="n02_indicator",endpoint=1,suppress_optimistic_state=true,
from_device=function(a,_,e)
if not e or e.datatype~=f.DP_TYPE_BOOL or e.length~=1 then return nil end
if e.value_bytes=="\1"then return"ON"end
if e.value_bytes=="\0"then return"OFF"end
end,
to_device=function(a)if a=="ON"then return true elseif a=="OFF"then return false end end,
emit=c("n02Indicator","indicator")})}},{t.create_fingerprint("_TZE2841000000_yfttaycl","TS0601"),t.create_fingerprint("_TZE284_yfttaycl","TS0601")})return{id="ef00.sensors.lincukoo_n02",registrations=o}
