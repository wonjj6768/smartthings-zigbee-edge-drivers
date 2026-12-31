local d,a,t,D,k=require"protocol.zcl",require"contracts.helpers.family",require"st.capabilities",require"capabilities.events.all",require"st.zigbee.data_types"local q,b=a.definition_registry()local f={profile="lights-dimmer",zcl_clusters={d.switch(),d.level()}}local A={profile="controllers-nordtronic-98426061",magic_packet=false,advanced_remote=true,unprefixed_remote_actions=true,remote_action_emit_name="nordtronic98426061Action",zcl_clusters={d.cluster_attribute(1,33,{name="battery",endpoint=1,data_type=k.Uint8,read_only=true,read_on_configure=true,scale=2,minimum_interval=3600,maximum_interval=65000,reportable_change=10,
from_device=function(value)if value>=0 and value<=100 then return value end end,
emit=function(_,value)return t.battery.battery(math.floor(value+0.5))end
})},
configure=function(O,c)
local U=require"st.zigbee.device_management"for _,B in ipairs{6,8,768}do
c:send(U.build_bind_request(c,B,O.environment_info.hub_zigbee_eui,1))end
end
}local p={profile="lights-color-temperature",zcl_clusters={d.switch(),d.level(),d.color_temperature()}}
local function j(z,y,H)
H=H or{}local o={profile="lights-color-temperature",zcl_clusters={d.switch(),d.level(),d.color_temperature()}}if H.tuya_magic==true then
table.insert(o.zcl_clusters,1,d.tuya_magic_packet())end
o.color_temperature_range={minimum=math.floor((1000000/y)+0.5),maximum=math.floor((1000000/z)+0.5)}
o.runtime_start=function(c)
c:emit_component_event({id="main"},t.colorTemperature.colorTemperatureRange{value=o.color_temperature_range,unit="K"})return true
end
return o
end
local function E(z,y,H)
local o=j(z,y,H)o.profile="lights-color-temperature-color"o.zcl_clusters[#o.zcl_clusters+1]=d.color_hue()o.zcl_clusters[#o.zcl_clusters+1]=d.color_saturation()o.zcl_clusters[#o.zcl_clusters+1]=d.color()return o
end
local K,I,Q,J,s,g=j(158,495),j(153,370),j(153,500,{tuya_magic=true}),E(153,500),{profile="lights-color",zcl_clusters={d.switch(),d.level(),d.color_hue(),d.color_saturation(),d.color()}},{profile="lights-color-temperature-color",zcl_clusters={d.switch(),d.level(),d.color_temperature(),d.color_hue(),d.color_saturation(),d.color()}}
local function l(c,G,value,n)
local F,payload,B=nil,nil,768
if G.name:match"_do_not_disturb$"then
F,payload=250,string.char(value=="enabled"and 1 or 0)elseif G.name:match"_color_power_on_behavior$"then
local Y=({initial=0,previous=1,customized=2})[value]if Y==nil then return false end
F,payload=249,string.char(0,Y)..string.rep(string.char(0),10)elseif value=="colorloop"or value=="stop_colorloop"then
F,payload=1,string.char(value=="colorloop"and 1 or 0,value=="colorloop"and 17 or 1,0,0)else
local N=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[value]if N==nil then return false end
B,F,payload=3,64,string.char(N,0)end
local Z=d.send_raw_cluster_command(c,B,F,payload,n.endpoint)if Z~=false then
c:emit_component_event({id=n.component_id or"main"},G.emit(c,value))if value=="stop_colorloop"then
c.thread:call_with_delay(0.1,function()
d.read_mapping(c,d.cluster_attribute(768,0,{endpoint=n.endpoint}))d.read_mapping(c,d.cluster_attribute(768,8,{endpoint=n.endpoint}))
end,"ts0505b colorloop stopped")
end
end
return Z
end
local function h(c,G,value,n)
local w,r,P=n.endpoint or 1,c:get_field"livarno_led_brightness"or 100,G.name


if P=="color_temperature"then
local W=math.max(153,math.min(500,math.floor(1000000/value+0.5)))local R=c:get_manufacturer()=="_TZ3210_iystcadi"and W
or math.floor((500-W)*254/346+0.5)d.send_raw_cluster_command(c,768,240,string.char(0),w)d.send_raw_cluster_command(c,768,10,string.char(R%256,math.floor(R/256),0,0,0,0),w)d.send_raw_cluster_command(c,8,0,string.char(r,0,0,0,0),w)c:set_field("livarno_led_rgb_mode",false)return true
end
if P=="brightness"then
r=math.floor(math.max(0,math.min(100,value))*254/100+0.5)if c:get_field"livarno_led_rgb_mode"==false then
d.send_raw_cluster_command(c,8,0,string.char(r,0,0,0,0),w)c:set_field("livarno_led_brightness",r)return true
end
end
local S,saturation=c:get_latest_state("main","colorControl","hue"),c:get_latest_state("main","colorControl","saturation")if P=="color"then S,saturation=value.hue,value.saturation
elseif P=="color_hue"then S=value
elseif P=="color_saturation"then saturation=value end
S=S~=nil and math.floor(math.max(0,math.min(100,S))*254/100+0.5)or 100
saturation=saturation~=nil and math.floor(math.max(0,math.min(100,saturation))*254/100+0.5)or 100
d.send_raw_cluster_command(c,768,240,string.char(1),w)d.send_raw_cluster_command(c,768,6,string.char(S,saturation,0,0,r),w)c:set_field("livarno_led_brightness",r)c:set_field("livarno_led_rgb_mode",true)return true
end
local function L(value,c)
c:set_field("livarno_led_rgb_mode",value==1)return nil
end
local i={profile="lights-lidl-livarno-rgbcct",auto_on_before_light_command=false,color_temperature_range={minimum=2000,maximum=6536},zcl_clusters={d.switch{endpoint=1,configure_reporting=false},d.level{endpoint=1,configure_reporting=false,sender=h},d.color_temperature{endpoint=1,configure_reporting=false,sender=h},d.color_hue{endpoint=1,configure_reporting=false,sender=h},d.color_saturation{endpoint=1,configure_reporting=false,sender=h},d.color{endpoint=1,sender=h},d.cluster_attribute(768,61440,{name="livarno_rgb_mode",endpoint=1,data_type=k.Uint8,read_only=true,from_device=L}),d.cluster_attribute(768,61441,{name="livarno_rgb_brightness",endpoint=1,data_type=k.Uint8,read_only=true,emit=D.level(),
from_device=function(value)return math.floor(value*100/254+0.5)end
}),d.cluster_attribute(8,61440,{name="livarno_tuya_brightness",endpoint=1,data_type=k.Uint16,read_only=true,emit=D.level(),
from_device=function(value)return math.floor(value/10+0.5)end
}),d.cluster_attribute(3,65535,{name="livarno_effect",endpoint=1,write_only=true,emit=D.livarnoEffect(),sender=l}),d.cluster_attribute(768,65534,{name="livarno_do_not_disturb",endpoint=1,write_only=true,emit=D.livarnoDoNotDisturb(),sender=l}),d.cluster_attribute(768,65533,{name="livarno_color_power_on_behavior",endpoint=1,write_only=true,emit=D.livarnoColorPowerBehavior(),sender=l})},
configure=function(_,c)
d.read_mapping(c,d.cluster_attribute(768,16394,{endpoint=1}))d.read_mapping(c,d.cluster_attribute(768,16395,{endpoint=1}))d.read_mapping(c,d.cluster_attribute(768,16396,{endpoint=1}))
end,
runtime_start=function(c)
c:emit_component_event({id="main"},t.colorTemperature.colorTemperatureRange{value={minimum=2000,maximum=6536},unit="K"})return true
end
}local v=require"contracts.helpers.ts0505b_two"local M={profile="lights-tuya-ts0505b-two",component_to_endpoint_map={main=1},auto_on_before_light_command=false,initial_custom_state_query=false,color_temperature_range={minimum=2000,maximum=6536},zcl_clusters={d.switch{endpoint=1,configure_reporting=false,suppress_optimistic_state=true,sender=v.send,from_device=v.receive},d.level{endpoint=1,configure_reporting=false,suppress_optimistic_state=true,sender=v.send,from_device=v.receive},d.color_temperature{endpoint=1,configure_reporting=false,suppress_optimistic_state=true,sender=v.send,from_device=v.receive},d.color_hue{endpoint=1,configure_reporting=false,suppress_optimistic_state=true,sender=v.send,from_device=v.receive},d.color_saturation{endpoint=1,configure_reporting=false,suppress_optimistic_state=true,sender=v.send,from_device=v.receive},d.color{endpoint=1,suppress_optimistic_state=true,sender=v.send},d.cluster_attribute(8,61440,{name="ts0505b_two_tuya_brightness",endpoint=1,data_type=k.Uint16,read_only=true,emit=D.level(),from_device=v.receive}),d.cluster_attribute(768,8,{name="ts0505b_two_color_mode",endpoint=1,data_type=k.Enum8,read_only=true,from_device=v.receive}),d.cluster_attribute(8,15,{name="ts0505b_two_dim_to_warm",endpoint=1,data_type=k.Bitmap8,emit=D.ts0505bTwoDimToWarm(),from_device=v.receive,suppress_optimistic_state=true,sender=v.send}),d.cluster_attribute(3,65535,{name="ts0505b_two_effect",endpoint=1,write_only=true,suppress_optimistic_state=true,sender=v.send}),d.cluster_attribute(768,65534,{name="ts0505b_two_do_not_disturb",endpoint=1,write_only=true,suppress_optimistic_state=true,sender=v.send}),d.cluster_attribute(768,65533,{name="ts0505b_two_color_power_on_behavior",endpoint=1,write_only=true,suppress_optimistic_state=true,sender=v.send})},configure=v.configure,
runtime_start=function(c)
c:emit_component_event({id="main"},t.colorTemperature.colorTemperatureRange{value={minimum=2000,maximum=6536},unit="K"})return true
end
}b(f,a.create_fingerprints("TS0501A",{"_TZ3000_j2w1dw29","_TZ3000_nosnx7im","_TZ3000_7dcddnye","_TZ3000_nbnmw9nc"}))b(f,a.create_fingerprints("TS0501B",{"_TZ3210_dxroobu3","_TZ3210_dbilpfqk","_TZ3000_juq7i1fr","_TZ3210_yluvwhjc","_TZ3000_4whigl8i","_TZ3210_9q49basr","_TZ3210_4zinq6io","_TZ3210_e5t9bfdv","_TZ3210_i680rtja","_TZ3210_agjx0pxt","_TZ3210_d062rv7j","_TZ3210_syh4kuef"}))b(f,a.create_fingerprints("TS0501B",{"_TZB210_g01ie5wu"}))b(f,a.create_fingerprints("TS0052",{"_TZ3000_mgusv51k"}))b(p,a.create_fingerprints("TS0501B",{"_TZB210_rkgngb5o"}))b(p,a.create_fingerprints("TS0502A",{"_TZ3000_oborybow","_TZ3000_el5kt5im","_TZ3000_49qchf10","_TZ3000_rylaozuc","_TZ3000_5fkufhn1","_TZ3000_8uaoilu9","_TZ3000_9evm3otq","_TZ3000_oh7jddmx"}))b(p,a.create_fingerprints("TS0502B",{"_TZ3000_zw7wr5uo","_TZ3000_g1glzzfk","_TZ3000_bumeauzp","_TZ3210_frm6149r","_TZ3210_jtifm80b","_TZ3210_xwqng7ol","_TZB210_ue01a0s2","_TZB210_ayx58ft5","_TZB210_eiwanbeb","_TZB210_0bkzabht","_TZ3210_c2iwpxf1","_TZ3210_09hzmirw","_TZ3000_6dwfra5l","_TZ3210_claeh5ds","_TZ3210_rnj5wxxg","_TZ3210_3632cjza"}))b(p,{a.create_fingerprint("Aqara","lumi.dimmer.acn004"),a.create_fingerprint("Aqara","lumi.light.acn003"),a.create_fingerprint("Aqara","lumi.light.acn006"),a.create_fingerprint("Aqara","lumi.light.acn026"),a.create_fingerprint("Aqara","lumi.light.acn040"),a.create_fingerprint("Aqara","lumi.light.acn128"),a.create_fingerprint("LUMI","lumi.dimmer.acn003"),a.create_fingerprint("LUMI","lumi.dimmer.acn004"),a.create_fingerprint("LUMI","lumi.dimmer.acn005"),a.create_fingerprint("LUMI","lumi.light.acn004"),a.create_fingerprint("LUMI","lumi.light.acn006"),a.create_fingerprint("LUMI","lumi.light.acn003"),a.create_fingerprint("LUMI","lumi.light.acn014"),a.create_fingerprint("LUMI","lumi.light.acn023"),a.create_fingerprint("LUMI","lumi.light.acn024"),a.create_fingerprint("LUMI","lumi.light.acn025"),a.create_fingerprint("LUMI","lumi.light.acn026"),a.create_fingerprint("LUMI","lumi.light.acn040"),a.create_fingerprint("LUMI","lumi.light.acn128"),a.create_fingerprint("LUMI","lumi.light.aqcn02"),a.create_fingerprint("LUMI","lumi.light.cwac02"),a.create_fingerprint("LUMI","lumi.light.cwacn1"),a.create_fingerprint("LUMI","lumi.light.cwjwcn01"),a.create_fingerprint("LUMI","lumi.light.cwjwcn02"),a.create_fingerprint("LUMI","lumi.light.cwopcn01"),a.create_fingerprint("LUMI","lumi.light.cwopcn02"),a.create_fingerprint("LUMI","lumi.light.cwopcn03")})b(K,{a.create_fingerprint("DOMRAEM","CCT")})b(I,{a.create_fingerprint("Paulmann Licht GmbH","CCT-I")})b(Q,a.create_fingerprints("TS0502B",{"_TZ3218_op6ztaju"}))b(f,{{manufacturer="Megaman"..string.char(0),model="ZLL-DimmableLight"}})b(f,{a.create_fingerprint("LUMI","lumi.light.cbacn1")})b(p,{a.create_fingerprint("_TZB210_lmqquxus","TS0503B"),a.create_fingerprint("_TZ3210_pz9zmxjj","TS0503B")})b(s,a.create_fingerprints("TS0503A",{"_TZ3000_obacbukl"}))b(s,a.create_fingerprints("TS0503B",{"_TZB210_zdvrsts8"}))b(g,a.create_fingerprints("TS0505A",{"_TZ3000_odygigth","_TZ3000_kdpxju99","_TZ3000_dbou1ap4","_TZ3000_9cpuaca6","_TZ3000_gek6snaj","_TZ3000_evag0pvn","_TZ3000_riwp3k79","_TZ3000_keabpigv"}))b(g,{a.create_fingerprint("Aqara","lumi.light.acn132"),a.create_fingerprint("LUMI","lumi.light.acn132"),a.create_fingerprint("LUMI","lumi.light.rgbac1")})b(g,a.create_fingerprints("TS0505B",{"_TZB210_3zfp8mki","_TZB210_gj0ccsar","_TZ3210_jaap6jeb","_TZ3210_bfwvfyx1"}))b(i,{a.create_fingerprint("_TZ3210_iystcadi","TS0505B")})b(M,{a.create_fingerprint("_TZ3210_it1u8ahz","TS0505B"),a.create_fingerprint("_TZB210_azjhlyvy","TS0505B")})b(J,a.create_fingerprints("TS0505B",{"_TZ3210_8etggm4u","_TZ3210_cqqb61yo","_TZ3210_htdm5hvw","_TZ3210_o4vasvef","_TZ3210_r3wubmyh"}))b(g,a.create_fingerprints("TS0505B",{"_TZ3000_7hcgjxpc","_TZ3000_bwlvyjwk","_TZ3000_gb5gaeca","_TZ3000_iivsrikg","_TZ3000_j0gtlepx","_TZ3000_q50zhdsc","_TZ3000_qd7hej8u","_TZ3000_quqaeew6","_TZ3000_taspddvq","_TZ3000_th6zqqy6","_TZ3000_v1srfw9x","_TZ3000_wr6g6olr","_TZ3210_b3kiq1i0","_TZ3210_b8jdosxo","_TZ3210_c0s1xloa","_TZ3210_cieijuw1","_TZ3210_dkul5xix","_TZ3210_dn5higyl","_TZ3210_dwzfzfjc","_TZ3210_hicxa0rh","_TZ3210_hxtfthp5","_TZ3210_ifga63rg","_TZ3210_iw0zkcu8","_TZ3210_jd3z4yig","_TZ3210_jicmoite","_TZ3210_jjqdqxfq","_TZ3210_ljoasixl","_TZ3210_mja6r5ix","_TZ3210_p9ao60da","_TZ3210_qigbovcq","_TZ3210_r0xgkft5","_TZ3210_r5afgmkl","_TZ3210_rcggc0ys","_TZ3210_s9lumfhn","_TZ3210_sln7ah6r","_TZ3210_sw9uxoea","_TZ3210_umi6vbsz","_TZ3210_wbsgmojq","_TZ3210_wxa85bwk","_TZ3210_x13bu7za","_TZ3210_z1vlyufu","_TZ3210_zbabx9wh","_TZ3210_zrvxvydd","_TZB210_417ikxay","_TZB210_6eed09b9","_TZB210_endmggws","_TZB210_lnnkh3f9","_TZB210_rs0ufzwg","_TZB210_rwy5hexp","_TZB210_u3ri0968","_TZB210_uoiqhjqe","_TZB210_w9hcix2r","_TZB210_wxazcmsh","_TZB210_wy1pyu1q","_TZB210_yatkpuha","_TZB210_zmppwawa","_TZ3000_lxw3zcdk","_TZ3000_xr5m6kfg","_TZ3210_hzy4rjz3","_TZ3210_klsm24op","_TZ3210_mcm6m1ma","_TZ3210_mntza0sw","_TZ3210_pdqu9pot","_TZ3210_pwauw3g2","_TZ3210_r0vzq1oj"}))b(f,{a.create_fingerprint("Candeo","Candeo Zigbee Dimmer"),a.create_fingerprint("Candeo","HK-DIM-A"),a.create_fingerprint("Candeo","Dimmer-Switch-ZB3.0"),a.create_fingerprint("HZC","Dimmer-Switch-ZB3.0"),a.create_fingerprint("Heatit Controls AB","Dimmer-Switch-ZB3.0"),a.create_fingerprint("Hilux","Dimmer-Switch-ZB3.0"),a.create_fingerprint("Light Solutions","Dimmer-Switch-ZB3.0"),a.create_fingerprint("Samotech","Dimmer-Switch-ZB3.0"),a.create_fingerprint("Shyugj","Dimmer-Switch-ZB3.0"),a.create_fingerprint("Smart Dim","Dimmer-Switch-ZB3.0"),a.create_fingerprint("idinio","Dimmer-Switch-ZB3.0")})b(f,{a.create_fingerprint("Samotech","HK_DIM_A"),a.create_fingerprint("Shyugj","HK_DIM_A")})b(f,{a.create_fingerprint("DOMRAEM","DIMMER"),a.create_fingerprint("NorLum Dim OP","DIMMER")})b(f,{a.create_fingerprint("Iluminize","DIM Lighting"),a.create_fingerprint("Namron As","DIM Lighting"),a.create_fingerprint("Sunricher","DIM Lighting")})b(A,{a.create_fingerprint("Nordtronic","98426061"),a.create_fingerprint("Nordtronic A/S","98426061")})b(A,{a.create_fingerprint("Nordtronic","WSZ 98426061"),a.create_fingerprint("Nordtronic A/S","WSZ 98426061")})b(f,{a.create_fingerprint("Candeo","C-ZB-DM204"),a.create_fingerprint("Candeo","C-ZB-LC20-Dim"),a.create_fingerprint("Candeo","C-ZB-LC20v2-Dim"),a.create_fingerprint("Candeo","C-ZB-RD1"),a.create_fingerprint("Candeo","C-ZB-RD1P-DIM")})b(p,{a.create_fingerprint("Astuta/ZB-CCT","CCT Light"),a.create_fingerprint("Paulmann lamp","CCT Light"),a.create_fingerprint("ZB/Ajax Online","CCT Light"),a.create_fingerprint("ZigBee/CCT","CCT Light")})b(p,{a.create_fingerprint("Candeo","C-ZB-LC20-CCT"),a.create_fingerprint("Candeo","C-ZB-LC20v2-CCT")})b(s,{a.create_fingerprint("DOMRAEM","RGB"),a.create_fingerprint("Paulmann Licht GmbH","RGB")})b(s,{a.create_fingerprint("DOMRAEM","RGBW"),a.create_fingerprint("Paulmann Licht","RGBW"),a.create_fingerprint("Paulmann Licht GmbH","RGBW")})b(g,a.create_fingerprints("TS0504B",{"_TZ3210_sroezl0s","_TZ3210_ttkgurpb"}))b(s,{a.create_fingerprint("Candeo","C-ZB-LC20-RGB"),a.create_fingerprint("Candeo","C-ZB-LC20v2-RGB")})b(g,{a.create_fingerprint("_TZ3210_f0byevky","TS0503B"),a.create_fingerprint("KURVIA","ZB-CL01"),a.create_fingerprint("YSRSAI","ZB-CL01"),a.create_fingerprint("YSRSAI","ZB-CL03"),a.create_fingerprint("eWeLi"..string.char(1,16),"ZB-CL01"),a.create_fingerprint("eWeLight","ZB-CL01"),a.create_fingerprint("eWeLink","ZB-CL01")})b(g,{a.create_fingerprint("Candeo","C-ZB-LC20-RGBCCT"),a.create_fingerprint("Candeo","C-ZB-LC20v2-RGBCCT"),a.create_fingerprint("Candeo","C-ZB-LC20-RGBW"),a.create_fingerprint("Candeo","C-ZB-LC20v2-RGBW")})local C={profile="lights-color-temperature-color",auto_on_before_light_command=false,color_temperature_range=i.color_temperature_range,runtime_start=i.runtime_start,zcl_clusters={}}for V=1,8 do
C.zcl_clusters[V]=i.zcl_clusters[V]end
b(C,{a.create_fingerprint("_TZ3000_sosdczdl","TS0505A")})local m=j(153,500)m.profile="lights-luumr-g9"m.auto_on_before_light_command=false
m.zcl_clusters={d.tuya_magic_packet{endpoint=1},d.switch{endpoint=1,minimum_interval=0,maximum_interval=65000},d.level{endpoint=1,minimum_interval=5,maximum_interval=65000,reportable_change=1},d.color_temperature{endpoint=1,minimum_interval=10,maximum_interval=65000,reportable_change=1,
to_device=function(value)return math.max(153,math.min(500,math.floor(1000000/value+0.5)))end
},d.cluster_attribute(8,61440,{name="ecodo_magtrac_tuya_brightness",endpoint=1,data_type=k.Uint16,read_only=true,read_on_configure=false,read_on_refresh=false,emit=D.level(),
from_device=function(value)return math.floor(value/10+0.5)end
}),d.cluster_attribute(768,65534,{name="luumr_g9_do_not_disturb",endpoint=1,write_only=true,emit=D.luumrG9DoNotDisturb(),
sender=function(c,_,value,n)
return d.send_raw_cluster_command(c,768,250,string.char(value=="enabled"and 1 or 0),n.endpoint)
end
}),d.cluster_attribute(3,65535,{name="luumr_g9_effect",endpoint=1,write_only=true,suppress_optimistic_state=true,emit=D.luumrG9Effect(),
sender=function(c,_,value,n)
local N=({blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255})[value]return d.send_raw_cluster_command(c,3,64,string.char(N,0),n.endpoint)
end
})}
m.configure=function(O,c)
for _,B in ipairs{6,8,768}do
d.bind_cluster(c,B,O.environment_info.hub_zigbee_eui,1)end
end
b(m,{a.create_fingerprint("_TZ3210_tlwlmwm6","TS0502B")})d.attach_reporting_capabilities(q,{{1,"rpt-tmf"},{2,"rpt-tmf"},{3,"rpt-tmf"},{4,"rpt-tmf"},{5,"rpt-txx"},{6,"rpt-txx"},{7,"rpt-txx"},{8,"rpt-txx"},{9,"rpt-txx"},{10,"rpt-txx"},{11,"rpt-txx"},{12,"rpt-tmf"},{13,"rpt-tmf"},{14,"rpt-txx"},{15,"rpt-tot"},{16,"rpt-tot"},{17,"rpt-tkj"},{18,"rpt-tkj"},{19,"rpt-tkj"},{22,"rpt-tkj"},{23,"rpt-tkj"},{24,"rpt-tmf"},{25,"rpt-tmf"},{26,"rpt-tmf"},{27,"rpt-tmf"},{28,"rpt-zwl"},{29,"rpt-zwl"},{30,"rpt-tmf"},{31,"rpt-txx"},{32,"rpt-txx"},{33,"rpt-tot"},{34,"rpt-tot"},{35,"rpt-tkj"},{36,"rpt-tot"},{37,"rpt-tkj"},{38,"rpt-tkj"},{40,"rpt-tcn"}})for _,T in ipairs(q)do
for _,x in ipairs(T.fingerprints)do
if x.manufacturer=="_TZB210_3zfp8mki"and x.model=="TS0505B"then
T.device_variants={{manufacturer=x.manufacturer,model=x.model,endpoint=1,server_clusters={768},absent_server_clusters={},definition=require"contracts.helpers.wz5_led".create(T)}}end
end
end
return{id="zcl.lights.lights",registrations=q}
