local bz=require"protocol.zcl"
local function bj()local d,e,b=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family"
local j=d.converter
local I,c=b.definition_registry()
local function aF(f)
local n=tonumber(f)if n==nil then return nil end
if n<0 then return 0 end
if n>100 then return 100 end
return math.floor(n+0.5)
end
local aw=j.from_to(
function(f)
if f==0 then return"low"end
if f==1 then return"medium"end
if f==2 then return"high"end
return nil
end,
function(f)
if f=="low"then return 0 end
if f=="medium"then return 1 end
if f=="high"or f=="on"then return 2 end
return nil
end
)local at=j.from_to(
function(f)
local n=tonumber(f)or 0
if n<=0 then return"low"end
if n==1 then return"low"end
if n==2 then return"medium"end
return"high"
end,
function(f)
if f=="low"then return 1 end
if f=="medium"then return 2 end
if f=="high"or f=="on"then return 4 end
return nil
end
)local aQ=j.from_to(
function(f)
if f<=300 then return 20 end
if f<=410 then return 40 end
if f<=520 then return 60 end
if f<=650 then return 80 end
return 100
end,
function(f)
local W=aF(f)if W==nil then return nil end
if W<=20 then return 300 end
if W<=40 then return 410 end
if W<=60 then return 520 end
if W<=80 then return 650 end
return 1000
end
)local aA=j.from_to(
function(f)
if f<=300 then return 10 end
if f<=410 then return 30 end
if f<=520 then return 50 end
if f<=650 then return 70 end
return 100
end,
function(f)
local W=aF(f)if W==nil then return nil end
if W<=10 then return 300 end
if W<=30 then return 410 end
if W<=50 then return 520 end
if W<=70 then return 650 end
return 1000
end
)local aj,U=j.from_to(aF,aF),{profile="fans-fan-light-switch",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_fan_mode(101,{component="main",emit=e.fan_mode(),converter=aw}),d.dp_power_on_behavior(11,{emit=e.fanLightHmqzPowerOnBehavior()}),d.dp_on_off(5,{name="switch",component="light",emit=e.switch()})}local V=j.from_to(
function(f)
local n=tonumber(f)if n==nil then return nil end
return n+1
end,
function(f)
local n=tonumber(f)if n==nil then return nil end
if n<1 then n=1 end
if n>5 then n=5 end
return n-1
end
)local aC={profile="fans-switch-fan-speed-r32ctezx",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_countdown(2,{name="countdown",emit=e.fanSwitchR32Countdown()}),d.dp_enum(3,{name="fan_speed",emit=e.fanSwitchR32FanSpeed(),converter=V}),d.dp_power_on_behavior(11,{emit=e.fanSwitchR32PowerOnBehavior()})}c(aC,b.create_fingerprints("TS0601",{"_TZE200_r32ctezx","_TZE204_r32ctezx","_TZE28C1000000_z5jz7wpo"}))c(U,b.create_fingerprints("TS0601",{"_TZE200_hmqzfqml","_TZE200_qanl25yu"}))c(U,{b.create_fingerprint("Liwokit","Fan+Light-01"),b.create_fingerprint("Lerlink","T2-Z67/T2-W67")})local Z={profile="fans-fan-speed-light-switch-lawxy9e2",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_enum(3,{name="fan_speed",emit=e.fanLightLawxFanSpeed(),converter=V}),d.dp_enum(11,{name="power_on_behavior",emit=e.fanLightHmqzPowerOnBehavior(),converter=j.lookup_from_to{off=0,on=1}}),d.dp_on_off(5,{name="switch",component="light",emit=e.switch()})}c(Z,b.create_fingerprints("TS0601",{"_TZE200_lawxy9e2","_TZE204_lawxy9e2"}))local D={profile="fans-fan-level-light-switch",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_numeric(4,{name="brightness",component="main",emit=e.level(),converter=aj}),d.dp_on_off(5,{name="switch",component="light",emit=e.switch()}),d.dp_power_on_behavior(11,{emit=e.fanDimmerBqlPowerOnBehavior()}),d.dp_indicator_mode(12,{name="indicator_mode",emit=e.fanDimmerBqlIndicator(),converter=j.lookup_from_to{off=0,off_on=1,on=2}}),d.dp_on_off(13,{name="backlight",emit=e.fanDimmerBqlBacklight(),converter=j.lookup_from_to{off=false,on=true}}),d.dp_child_lock(104,{name="child_lock",emit=e.fanDimmerBqlChildLock(),converter=j.lookup_from_to{off=false,on=true}}),d.dp_numeric(105,{name="minimum_speed",emit=e.fanDimmerBqlMinimumSpeed(),converter=aj})}c(D,b.create_fingerprints("TS0601",{"_TZE204_bql5khqx","_TZE204_2jnoy8dj"}))c(D,{b.create_fingerprint("Coswall","X99-G-kbFan-1g-ZG-LN-11"),b.create_fingerprint("Zemismart","ZN2S-RS1E-FL / ZN2S-US1U-FL")})local Q={profile="fans-fan-level-light-dimmer",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_numeric(6,{name="brightness",component="main",emit=e.level(),converter=aQ}),d.dp_on_off(104,{name="switch",component="light",emit=e.switch()}),d.dp_numeric(105,{name="brightness",component="light",emit=e.level(),converter=aA})}c(Q,b.create_fingerprints("TS0601",{"_TZE284_ikul00sx"}))local ak=j.from_to(
function(f)
local ar=tonumber(f)if ar==nil then return nil end
return math.floor(ar/3600*100+0.5)/100
end,
function(f)
local bo=tonumber(f)if bo==nil then return nil end
local ar=math.floor(bo*3600+0.5)if ar>43200 then return 43200 end
return ar
end
)local aB={profile="fans-switch-fan-mode-ceiling-z5jz7wpo",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_countdown(2,{name="countdown_hours",emit=e.fanCeilingZ5jzCountdownHours(),converter=ak}),d.dp_fan_mode(3,{component="main",emit=e.fan_mode(),converter=at}),d.dp_power_on_behavior(11,{emit=e.fanCeilingZ5jzPowerOnBehavior(),converter=j.power_outage_memory()}),d.dp_enum(12,{name="light_mode",emit=e.fanCeilingZ5jzLightMode(),converter=j.lookup_from_to{none=0,relay=1,pos=2}})}c(aB,b.create_fingerprints("TS0601",{"_TZE284_z5jz7wpo"}))
return I end
local function aX()
local az,d,e,b,aH=require"st.capabilities",require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family",require"st.zigbee.device_management"local I,c=b.definition_registry()local j,H,v,u,y=d.converter,"oa1odmga_color_hue","oa1odmga_color_saturation","oa1odmga_color_brightness",{minimum=2000,maximum=6536}

local function am(f,bd,bb)
if f<bd then return bd end
if f>bb then return bb end
return f
end
local function aG(f)
return math.floor(f+0.5)
end
local function ab(f,bk)
if type(f)~="string"or #f<12 then
return nil
end
return tonumber(f:sub(bk,bk+3),16)
end
local function ai(f,g)
local aZ=ab(f,1)if aZ==nil then return nil end
local ax=am(aZ/3.6,0,100)g:set_field(H,ax,{persist=false})return ax
end
local function S(f,g)
local bF=ab(f,5)if bF==nil then return nil end
local q=am(bF/10,0,100)g:set_field(v,q,{persist=false})return q
end
local function ah()
return j.from_to(
function(f,g)
local E=am((tonumber(f)or 0)*100/1000,0,100)g:set_field(u,E,{persist=false})return E
end,
function(f,g)
local E=am(tonumber(f)or 0,0,100)g:set_field(u,E,{persist=false})return aG(E*1000/100)
end
)
end
local function R()
return j.from_to(
function(f)
local av=tonumber(f)if av==nil or av<=0 then return nil end
return aG(1000000/av)
end,
function(f)
local aS=tonumber(f)if aS==nil or aS<=0 then return nil end
return am(aG(1000000/aS),153,500)
end
)
end
local function X(g,bB,aO,aK,bl)
local f=g:get_field(bB)if f==nil and type(g.get_latest_state)=="function"then
f=g:get_latest_state("main",aO,aK)end
return tonumber(f)or bl
end
local function ap(g,ax,q)
ax=am(tonumber(ax)or 0,0,100)q=am(tonumber(q)or 0,0,100)local E=am(X(g,u,"switchLevel","level",100),0,100)g:set_field(H,ax,{persist=false})g:set_field(v,q,{persist=false})return string.format("%04x%04x%04x",aG(ax*3.6),aG(q*10),aG(E*10))
end
local function F(g,f)
if type(f)~="table"then return nil end
local ax,q=f.hue,f.saturation

if ax==nil or q==nil then return nil end
return{{dp=2,datatype=d.DP_TYPE_ENUM,value=1},{dp=5,datatype=d.DP_TYPE_STRING,value=ap(g,ax,q)}}
end
local function aD(g,f)
local q=X(g,v,"colorControl","saturation",100)return F(g,{hue=f,saturation=q})
end
local function af(g,f)
local ax=X(g,H,"colorControl","hue",0)return F(g,{hue=ax,saturation=f})
end
local t=R()
local function O(_,f)
local ba=t.to(f)if ba==nil then return nil end
return{{dp=2,datatype=d.DP_TYPE_ENUM,value=0},{dp=4,datatype=d.DP_TYPE_VALUE,value=ba}}
end
local an,aa,ad,aU,ay=d.dp_on_off(1,{name="switch",emit=e.switch()}),d.dp_numeric(3,{name="brightness",emit=e.level(),converter=ah()}),d.dp_numeric(4,{name="oa1odmga_color_temperature_report",read_only=true,emit=e.color_temperature(),converter=j.from_only(t.from)}),d.dp_string(5,{name="oa1odmga_color_hue_report",read_only=true,emit=e.color_hue(),converter=j.from_only(ai)}),d.dp_string(5,{name="oa1odmga_color_saturation_report",read_only=true,emit=e.color_saturation(),converter=j.from_only(S)})local au={profile="lights-color-temperature-color",color_temperature_range=y,named_mapping={named_mappings={switch=an,brightness=aa,color_temperature=O,color=F,color_hue=aD,color_saturation=af}},datapoints={an,d.dp_enum(2,{name="oa1odmga_work_mode",read_only=true}),aa,ad,aU,ay},
runtime_start=function(g)
g:emit_component_event({id="main"},az.colorTemperature.colorTemperatureRange{value=y,unit="K"})return true
end
}c(au,b.create_fingerprints("TS0601",{"_TZE284_oa1odmga"}))local l,J=j.scale_pair(0,1000,0,100),j.lookup_from_to{toggle=0,state=1,momentary=2}local r=j.from_to(
function(f)return math.floor(f*254/1000+0.5)end,
function(f)return math.floor(f*1000/254+0.5)end
)
local function m(s,ac)
s.magic_packet=true
s.mcu_version_request_on_configure=true
s.query_on_configure=false
s.query_on_announce=false
s.initial_custom_state_query=false
s.refresh_state_query=false
s.time_start="off"
s.parent_refresh=function()end
s.zcl_clusters={bz.switch{name="knob_switch",read_only=true,read_on_configure=false,configure_reporting=ac,maximum_interval=ac and 0 or nil},bz.level{name="knob_level",read_only=true,read_on_configure=false,configure_reporting=ac,maximum_interval=ac and 0 or nil}}
s.configure=ac and function(bs,g)
for _,bp in ipairs{6,8}do
g:send(aH.build_bind_request(g,bp,bs.environment_info.hub_zigbee_eui,1))end
end or nil
end
local B={profile="lights-dimmer-options-ts0601-la2c2uo9",minimum_brightness_capability="la2DimmerMinBrightness",d.dp_on_off(1,{name="switch",emit=e.switch(),skip=d.skip.state_on_and_brightness_present()}),d.dp_brightness(2,{name="brightness",emit=e.level()}),d.dp_min_brightness(3,{name="la2_dimmer_min_brightness",value_max=1000,emit=e.la2DimmerMinBrightness()}),d.dp_light_type(4,{datatype=d.DP_TYPE_VALUE,name="la2_dimmer_light_type",emit=e.la2DimmerLightType()}),d.dp_countdown(6,{name="la2_dimmer_countdown",emit=e.la2DimmerCountdown()}),d.dp_power_on_behavior(14,{name="la2_dimmer_power_on_behavior",datatype=d.DP_TYPE_VALUE,emit=e.la2DimmerPowerOnBehavior()}),d.dp_backlight_mode(21,{name="la2_dimmer_backlight_mode",emit=e.la2DimmerBacklightMode()})}m(B,false)c(B,b.create_fingerprints("TS0601",{"_TZE200_la2c2uo9"}))local A={profile="lights-dimmer-options-ts0601-dfxkcots",minimum_brightness_capability="dfxDimmerMinBrightness",d.dp_on_off(1,{name="switch",emit=e.switch(),skip=d.skip.state_on_and_brightness_present()}),d.dp_brightness(2,{name="brightness",emit=e.level()}),d.dp_min_brightness(3,{name="dfx_dimmer_min_brightness",value_max=1000,emit=e.dfxDimmerMinBrightness()}),d.dp_light_type(4,{datatype=d.DP_TYPE_VALUE,name="dfx_dimmer_light_type",emit=e.dfxDimmerLightType()}),d.dp_countdown(6,{name="dfx_dimmer_countdown",emit=e.dfxDimmerCountdown()}),d.dp_power_on_behavior(14,{name="dfx_dimmer_power_on_behavior",datatype=d.DP_TYPE_VALUE,emit=e.dfxDimmerPowerOnBehavior()})}m(A,false)c(A,b.create_fingerprints("TS0601",{"_TZE200_dfxkcots"}))local k={profile="lights-dimmer-options-ts0601",minimum_brightness_capability="tsd1MinimumBrightness",d.dp_on_off(1,{name="switch",emit=e.switch(),skip=d.skip.state_on_and_brightness_present()}),d.dp_brightness(2,{name="brightness",emit=e.level()}),d.dp_min_brightness(3,{name="tsd1_min_brightness",converter=r,emit=e.tsd1MinimumBrightness()}),d.dp_light_type(4,{datatype=d.DP_TYPE_VALUE,name="tsd1_light_type",emit=e.tsd1LightType()}),d.dp_max_brightness(5,{name="tsd1_max_brightness",converter=r,emit=e.tsd1MaximumBrightness()}),d.dp_countdown(6,{name="tsd1_countdown",emit=e.tsd1Countdown()}),d.dp_power_on_behavior(14,{name="tsd1_power_on_behavior",datatype=d.DP_TYPE_VALUE,emit=e.tsd1PowerOnBehavior()}),d.dp_backlight_mode(21,{name="tsd1_backlight_mode",emit=e.tsd1BacklightMode()})}m(k,false)c(k,b.create_fingerprints("TS0601",{"_TZE200_ip2akl4w","_TZE200_1agwnems","_TZE200_579lguh2","_TZE200_vucankjx","_TZE204_hlx9tnzb","_TZE204_n9ctkb6j","_TZE204_9qhuzgo0","_TZE200_9cxuhakf","_TZE200_a0syesf5","_TZE200_3p5ydos3","_TZE200_swaamsoy","_TZE200_ojzhk75b","_TZE200_w4cryh2i","_TZE204_68utemio","_TZE200_9i9dt8is","_TZE200_ctq0k47x","_TZE200_ebwgzdqq","_TZE204_vevc4c6g","_TZE200_0nauxa0p","_TZE284_m1cvyneb","_TZE284_68utemio","_TZE28C1000000_68utemio","_TZE284_xc7dve2g"}))m(k,true)c(k,{b.create_fingerprint("Lerlink","X706U"),b.create_fingerprint("Moes","ZS-EUD_1gang"),b.create_fingerprint("Larkkey","ZSTY-SM-1DMZG-EU"),b.create_fingerprint("Earda","EDM-1ZAA-EU"),b.create_fingerprint("Earda","EDM-1ZAB-EU"),b.create_fingerprint("Earda","EDM-1ZBA-EU"),b.create_fingerprint("Mercator Ikuü","SSWD01"),b.create_fingerprint("Moes","ZS-USD"),b.create_fingerprint("Lonsonho","EDM-1ZBB-EU"),b.create_fingerprint("Moes","EDM-1ZBB-EU"),b.create_fingerprint("Moes","ZS-SR-EUD-1"),b.create_fingerprint("Moes","MS-105Z"),b.create_fingerprint("Mercator Ikuü","SSWM-DIMZ"),b.create_fingerprint("Zemismart","ZN2S-US1-SD"),b.create_fingerprint("Mercator Ikuü","SSWRM-ZB")})local ae={profile="lights-dimmer-ion",minimum_brightness_capability="ionDimmerMin",d.dp_on_off(1,{name="switch",emit=e.switch(),skip=d.skip.state_on_and_brightness_present()}),d.dp_brightness(2,{name="brightness",emit=e.level()}),d.dp_min_brightness(3,{name="ion_min_brightness",converter=r,emit=e.ionDimmerMin()}),d.dp_max_brightness(5,{name="ion_max_brightness",converter=r,emit=e.ionDimmerMax()}),d.dp_countdown(6,{name="ion_countdown",emit=e.ionDimmerCountdown()}),d.dp_power_on_behavior(14,{datatype=d.DP_TYPE_VALUE,name="ion_power_on",emit=e.ionDimmerPowerOn()})}m(ae,true)c(ae,{b.create_fingerprint("_TZE200_4mh6tyyo","TS0601"),b.create_fingerprint("_TZE200_ykgar0ow","TS0601"),b.create_fingerprint("ION Industries","ID200W-ZIGB"),b.create_fingerprint("ION Industries","90.500.090"),b.create_fingerprint("ION Industries","90.500.040")})m(ae,false)c(ae,{b.create_fingerprint("_TZE200_0hb4rdnp","TS0601"),b.create_fingerprint("_TZE200_gne0e6mk","TS0601"),b.create_fingerprint("_TZE200_itp8dt7f","TS0601")})local aI={profile="lights-dimmer-zdms16-1",d.dp_on_off(1,{name="switch",emit=e.switch()}),d.dp_numeric(2,{name="brightness",emit=e.level(),converter=l}),d.dp_numeric(3,{name="zdms161_minimum_brightness",emit=e.zdmsOneMinimumBrightness(),converter=l}),d.dp_enum(4,{name="zdms161_switch_type",emit=e.zdmsOneSwitchType(),converter=J}),d.dp_numeric(5,{name="zdms161_maximum_brightness",emit=e.zdmsOneMaximumBrightness(),converter=l}),d.dp_countdown(6,{name="zdms161_countdown",emit=e.zdmsOneCountdown()}),d.dp_power_on_behavior(14,{name="zdms161_power_on_behavior",emit=e.zdmsOnePowerOnBehavior()})}c(aI,b.create_fingerprints("TS0601",{"_TZE204_2cyb66xl","_TZE204_5cuocqty","_TZE204_huu3td85","_TZE204_nqqylykc","_TZE204_tgdnh7pw","_TZE284_huu3td85","_TZE284_nqqylykc"}))local al={profile="lights-dimmer-2-zdms16-2",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_numeric(2,{name="brightness",component="main",emit=e.level(),converter=l}),d.dp_numeric(3,{name="zdms162_minimum_brightness",component="main",emit=e.zdmsTwoMinimumBrightness(),converter=l}),d.dp_enum(4,{name="zdms162_switch_type",component="main",emit=e.zdmsTwoSwitchType(),converter=J}),d.dp_numeric(5,{name="zdms162_maximum_brightness",component="main",emit=e.zdmsTwoMaximumBrightness(),converter=l}),d.dp_countdown(6,{name="zdms162_countdown",component="main",emit=e.zdmsTwoCountdown()}),d.dp_on_off(7,{name="switch",component="switch2",emit=e.switch()}),d.dp_numeric(8,{name="brightness",component="switch2",emit=e.level(),converter=l}),d.dp_numeric(9,{name="zdms162_minimum_brightness",component="switch2",emit=e.zdmsTwoMinimumBrightness(),converter=l}),d.dp_enum(10,{name="zdms162_switch_type",component="switch2",emit=e.zdmsTwoSwitchType(),converter=J}),d.dp_numeric(11,{name="zdms162_maximum_brightness",component="switch2",emit=e.zdmsTwoMaximumBrightness(),converter=l}),d.dp_countdown(12,{name="zdms162_countdown",component="switch2",emit=e.zdmsTwoCountdown()}),d.dp_power_on_behavior(14,{name="zdms162_power_on_behavior",emit=e.zdmsTwoPowerOnBehavior()})}do
local o,bq,bn,aJ,aL,aY,bc=al,{[1]=true,[2]=true,[5]=true,[6]=true,[10]=true},{},"zdms162_rx_sequences","zdms162_sw_build","zdms162_app","zdms162_mcu"

local function aT(g)
local M=g:get_field(aL)or(g.data and g.data.firmwareFullVersion)return type(M)=="string"and M~=""and M or nil
end
local function as(g)
local function decode(f)
return string.format("%d.%d.%d",f>>6,(f>>4)&3,f&15)
end
local M,br,bv=aT(g),g:get_field(aY),g:get_field(bc)if not M and br and br>0 and bv and bv>0 then
M="Zigbee module: "..decode(br)..", MCU module: "..decode(bv)end
if M and M~=g:get_field"zdms162_firmware"then
g:set_field("zdms162_firmware",M,{persist=true})end
end
local function aP(g,ao)
for _,aN in ipairs(ao.attr_records or{})do
if(not aN.status or aN.status.value==0)and aN.attr_id and aN.data_type and aN.data then
local id,bt,f=aN.attr_id.value,aN.data_type.value,aN.data.value
if id==16384 and bt==66 and type(f)=="string"and f~=""then
g:set_field(aL,f,{persist=true})elseif id==1 and bt==32 and type(f)=="number"and f>0 and f<=255 then
g:set_field(aY,f,{persist=false})end
end
end
as(g)
end
o.named_datapoints=true
o.component_to_endpoint_map={main=1,switch2=1}o.endpoint_to_component_map={[1]="main"}o.auto_on_before_light_command=false
o.initial_custom_state_query=false
o.post_switch_state_query=false
o.query_on_configure=false
o.query_on_announce=false
o.bind_basic_on_configure=false
o.time_start,o.auto_time,o.force_time_updates="off",false,false
o.refresh_state_query=true
o.magic_packet,o.mcu_version_request_on_configure=false,false
o.auto_connection_status,o.respond_to_mcu_version_response=false,false
o.configure=function(_,g)
d.send_magic_packet(g)
g.thread:call_with_delay(1,function()
if not aT(g)then
d.send_mcu_version_request(g,512)end
end)
end
o.capability_commands={{capability_id="concertmirror08464.zdmsTwoMinimumBrightness",command_name="setMinimumBrightness",argument_name="minimumBrightness",mapping_name="zdms162_minimum_brightness"},{capability_id="concertmirror08464.zdmsTwoMaximumBrightness",command_name="setMaximumBrightness",argument_name="maximumBrightness",mapping_name="zdms162_maximum_brightness"},{capability_id="concertmirror08464.zdmsTwoCountdown",command_name="setCountdown",argument_name="countdown",mapping_name="zdms162_countdown"},{capability_id="concertmirror08464.zdmsTwoSwitchType",command_name="setSwitchType",argument_name="switchType",mapping_name="zdms162_switch_type"},{capability_id="concertmirror08464.zdmsTwoPowerOnBehavior",command_name="setPowerOnBehavior",argument_name="powerOnBehavior",mapping_name="zdms162_power_on_behavior"}}
local function aM(dp)return dp==6 or dp==12 end
local function bw(g,f,bf)
if g:get_endpoint(61184)~=1 then return true end
if bf.datatype==1 then return type(f)~="boolean"end
if bf.datatype==4 then
if bf.dp==14 then return f~="off"and f~="on"and f~="previous"end
return f~="toggle"and f~="state"and f~="momentary"end
return type(f)~="number"or f%1~=0 or f<0
or f>(aM(bf.dp)and 43200 or 100)
end
for _,x in ipairs(o)do
bn[x.dp]=x
x.component=x.component or"main"x.endpoint,x.field=1,nil
x.command_id,x.transaction=0,256
x.suppress_optimistic_state=true
x.skip=bw
end
local function bC(C)
local x=bn[C.dp]if not x or C.datatype~=x.datatype then return false end
if C.datatype==1 then return C.length==1 and type(C.value)=="boolean"end
if C.datatype==4 then return C.length==1 and C.value<=2 end
return C.length==4 and C.value>=0 and C.value<=(aM(C.dp)and 43200 or 1000)
end
local function bm(g,bi)
local bx=bi.seqno and bi.seqno.value
if bx==nil then return false end
local bE,Y=os.time(),g:get_field(aJ)or{}for i=#Y,1,-1 do
if Y[i].expires<=bE then table.remove(Y,i)elseif Y[i].seq==bx then return true end
end
if #Y>=5 then table.remove(Y,1)end
Y[#Y+1]={seq=bx,expires=bE+10}g:set_field(aJ,Y,{persist=false})return false
end
o.message={datapoints=false}
o.zigbee_message_handler=function(g,aq)
local a,h=aq.address_header,aq.body and aq.body.zcl_header
if not a or not h or a.profile.value~=260 or a.src_endpoint.value~=1
or a.dest_endpoint.value~=1 then return end
local aV=g:get_short_address()if type(aV)=="string"then aV=tonumber(aV,16)end
if not aV or a.src_addr.value~=aV then return end
local fc,bh,ao=h.frame_ctrl.value,h.cmd.value,aq.body.zcl_body

if not ao then return end
if a.cluster.value==0 and(fc==8 or fc==24)and(bh==1 or bh==10)then
aP(g,ao)return
end
if a.cluster.value~=61184 or(fc~=9 and fc~=25)then return end
if bh==37 then
if type(ao.body_bytes)=="string"and #ao.body_bytes==2 and g:get_endpoint(61184)==1 then
d.send_connection_status(g,nil,"\1")end
return
end
if bh==17 then
local aR=ao.body_bytes
if not aT(g)and type(aR)=="string"and #aR==3 and aR:byte(3)>0 then
g:set_field(bc,aR:byte(3),{persist=false})as(g)end
return
end
if not bq[bh]then return end
local aE=d.parse_datapoint_report(aq)if not aE or aE.endpoint~=1 or #aE.datapoints==0 or bm(g,h)then return end
local bu={}for _,C in ipairs(aE.datapoints)do bu[C.dp]=C end
for _,C in ipairs(aE.datapoints)do
if C==bu[C.dp]and bC(C)then
d.apply_datapoint_mapping(g,C,o,{frame=aE,endpoint=1})end
end
end
end
c(al,b.create_fingerprints("TS0601",{"_TZE204_fjms2pi9","_TZE204_jtbgusdc","_TZE204_o9gyszw2","_TZE284_fjms2pi9","_TZE284_jtbgusdc","_TZE28C1000000_jtbgusdc","_TZE28C1000000_fjms2pi9"}))local K={profile="lights-dimmer-whpb9yts",d.dp_on_off(1,{name="switch",emit=e.switch()}),d.dp_brightness(3,{name="brightness",emit=e.level()}),d.apply_fixed_send_policy(d.dp_numeric(4,{name="light_type",converter=j.light_type(),emit=e.whpb9ytsLightType()})),d.dp_max_brightness(5,{name="max_brightness",value_max=1000,emit=e.whpb9ytsMaxBrightness()}),d.dp_countdown(6,{name="countdown",emit=e.whpb9ytsCountdown()}),d.apply_fixed_send_policy(d.dp_numeric(14,{name="power_on_behavior",converter=j.power_on_behavior(),emit=e.whpb9ytsPowerOnBehavior()})),d.dp_backlight_mode(21,{name="backlight_mode",emit=e.whpb9ytsBacklightMode()})}c(K,b.create_fingerprints("TS0601",{"_TZE200_whpb9yts"}))local L={profile="lights-dimmer-qzaing2g",mcu_version_request_on_configure=true,time_start="off",d.dp_backlight_mode_off_on(16,{name="backlight_mode",converter=j.lookup_from_to{off=false,on=true},emit=e.qzaing2gBacklightMode()}),d.dp_current(21,{emit=e.current()}),d.dp_power(22,{emit=e.power()}),d.dp_voltage(23,{emit=e.voltage()}),d.dp_child_lock(101,{name="child_lock",emit=e.qzaing2gChildLock(),converter=j.lookup_from_to{unlocked=false,locked=true}}),d.dp_on_off(141,{name="switch",emit=e.switch()}),d.dp_brightness(142,{name="brightness",emit=e.level()})}c(L,b.create_fingerprints("TS0601",{"_TZE200_qzaing2g"}))local p={profile="lights-dimmer-2",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_brightness(2,{name="brightness",component="main",emit=e.level()}),d.dp_min_brightness(3,{name="min_brightness",component="main",value_max=1000,emit=e.dimmer2gMinBrightnessCh1()}),d.dp_light_type(4,{name="light_type",component="main",emit=e.dimmer2gLightTypeCh1()}),d.dp_max_brightness(5,{name="max_brightness",component="main",value_max=1000,emit=e.dimmer2gMaxBrightnessCh1()}),d.dp_countdown(6,{name="countdown",component="main",emit=e.dimmer2gCountdownCh1()}),d.dp_on_off(7,{name="switch",component="switch2",emit=e.switch()}),d.dp_brightness(8,{name="brightness",component="switch2",emit=e.level()}),d.dp_min_brightness(9,{name="min_brightness",component="switch2",value_max=1000,emit=e.dimmer2gMinBrightnessCh2()}),d.dp_light_type(10,{name="light_type",component="switch2",emit=e.dimmer2gLightTypeCh2()}),d.dp_max_brightness(11,{name="max_brightness",component="switch2",value_max=1000,emit=e.dimmer2gMaxBrightnessCh2()}),d.dp_countdown(12,{name="countdown",component="switch2",emit=e.dimmer2gCountdownCh2()}),d.dp_power_on_behavior(14,{emit=e.dimmer2gPowerOnBehavior()})}c(p,b.create_fingerprints("TS0601",{"_TZE200_bxoo2swd","_TZE204_bxoo2swd","_TZE200_tsxpl0d0","_TZE200_fjjbhx9d","_TZE200_e3oitdyu","_TZE200_gwkapsoq","_TZE204_zenj4lxv"}))c(p,b.create_fingerprints("TS110E",{"_TZE200_ubgdwsnr"}))c(p,{b.create_fingerprint("Moes","ZM-105B-M"),b.create_fingerprint("KnockautX","FMD2C018"),b.create_fingerprint("Moes","ZS-EUD_2gang"),b.create_fingerprint("Moes","MS-105B"),b.create_fingerprint("Moes","ZS-SR-EUD-2")})local w={profile="lights-dimmer-3",d.dp_on_off(1,{name="switch",component="main",emit=e.switch()}),d.dp_brightness(2,{name="brightness",component="main",emit=e.level()}),d.dp_min_brightness(3,{name="min_brightness",component="main",value_max=1000,emit=e.dimmer3gMinBrightnessCh1()}),d.dp_light_type(4,{name="light_type",component="main",datatype=d.DP_TYPE_VALUE,emit=e.dimmer3gLightTypeCh1()}),d.dp_max_brightness(5,{name="max_brightness",component="main",value_max=1000,emit=e.dimmer3gMaxBrightnessCh1()}),d.dp_countdown(6,{name="countdown",component="main",emit=e.dimmer3gCountdownCh1()}),d.dp_on_off(7,{name="switch",component="switch2",emit=e.switch()}),d.dp_brightness(8,{name="brightness",component="switch2",emit=e.level()}),d.dp_min_brightness(9,{name="min_brightness",component="switch2",value_max=1000,emit=e.dimmer3gMinBrightnessCh2()}),d.dp_light_type(10,{name="light_type",component="switch2",datatype=d.DP_TYPE_VALUE,emit=e.dimmer3gLightTypeCh2()}),d.dp_max_brightness(11,{name="max_brightness",component="switch2",value_max=1000,emit=e.dimmer3gMaxBrightnessCh2()}),d.dp_countdown(12,{name="countdown",component="switch2",emit=e.dimmer3gCountdownCh2()}),d.dp_power_on_behavior(14,{emit=e.dimmer3gPowerOnBehavior()}),d.dp_on_off(15,{name="switch",component="switch3",emit=e.switch()}),d.dp_brightness(16,{name="brightness",component="switch3",emit=e.level()}),d.dp_min_brightness(17,{name="min_brightness",component="switch3",value_max=1000,emit=e.dimmer3gMinBrightnessCh3()}),d.dp_light_type(18,{name="light_type",component="switch3",datatype=d.DP_TYPE_VALUE,emit=e.dimmer3gLightTypeCh3()}),d.dp_max_brightness(19,{name="max_brightness",component="switch3",value_max=1000,emit=e.dimmer3gMaxBrightnessCh3()}),d.dp_countdown(20,{name="countdown",component="switch3",emit=e.dimmer3gCountdownCh3()}),d.dp_backlight_mode(21,{name="backlight_mode",emit=e.dimmer3gBacklightMode()}),d.dp_enum(101,{name="backlight_color",emit=e.dimmer3gBacklightColor(),converter=j.lookup_from_to{red=0,blue=1,green=2,white=3,yellow=4,magenta=5,cyan=6,warm_white=7}}),d.dp_numeric(103,{name="backlight_brightness",emit=e.dimmer3gBacklightBrightnessV2()})}c(w,b.create_fingerprints("TS0601",{"_TZE200_vm1gyrso","_TZE204_1v1dxkck","_TZE204_znvwzxkq","_TZE284_znvwzxkq","_TZE200_vizxbhco"}))c(w,{b.create_fingerprint("Moes","ZS-EUD_3gang"),b.create_fingerprint("Moes","ZS-SR-EUD-3"),b.create_fingerprint("Zemismart","ZN2S-RS3E-DH")})local z={profile="lights-dimmer-dcnsggvz",d.dp_on_off(1,{name="switch",emit=e.switch()}),d.dp_brightness(2,{name="brightness",emit=e.level()}),d.dp_min_brightness(3,{name="min_brightness",value_max=1000,emit=e.dcnsggvzMinBrightness()}),d.dp_light_type(4,{name="light_type",emit=e.dcnsggvzLightType()}),d.dp_max_brightness(5,{name="max_brightness",value_max=1000,emit=e.dcnsggvzMaxBrightness()}),d.dp_countdown(6,{name="countdown",emit=e.dcnsggvzCountdown()}),d.dp_power_on_behavior(14,{emit=e.dcnsggvzPowerOnBehavior()}),d.dp_switch_type(57,{emit=e.dcnsggvzSwitchType(),converter=j.lookup_from_to{toggle=0,state=1,momentary=2}})}c(z,b.create_fingerprints("TS0601",{"_TZE204_dcnsggvz","_TZE200_dcnsggv","_TZE200_dcnsggvz"}))local P={profile="lights-dimmer-knob-p0gzbqct",mcu_version_request_on_configure=true,time_start="off",d.dp_on_off(1,{name="switch",emit=e.switch()}),d.dp_brightness(2,{name="brightness",emit=e.level()}),d.dp_min_brightness(3,{name="min_brightness",value_max=1000,emit=e.p0gzbqctMinBrightness()}),d.dp_light_type(4,{datatype=d.DP_TYPE_VALUE,name="light_type",emit=e.p0gzbqctLightType()}),d.dp_indicator_mode_none_relay_pos(21,{datatype=d.DP_TYPE_VALUE,name="indicator_mode",emit=e.p0gzbqctIndicatorMode()})}c(P,b.create_fingerprints("TS0601",{"_TZE200_p0gzbqct"}))local G={profile="lights-color-temperature",mcu_version_request_on_configure=true,time_start="off",color_temperature_range={minimum=2703,maximum=6494},
runtime_start=function(g)
g:emit_component_event({id="main"},az.colorTemperature.colorTemperatureRange{value={minimum=2703,maximum=6494},unit="K"})return true
end,
configure=function(_,g)
local ao=require"st.zigbee.generic_body".GenericBody""ao.ID=240
local be=require"st.zigbee.zcl.clusters".Basic:build_cluster_specific_command(g,ao,"server"):to_endpoint(1)be.body.zcl_header.frame_ctrl:set_disable_default_response()g:send(be)return true
end,
d.dp_on_off(102,{name="switch",emit=e.switch()}),d.dp_brightness(103,{name="brightness",emit=e.level(),scale=1000}),d.dp_color_temperature(107,{name="color_temperature",emit=e.color_temperature(),converter=j.from_to(
function(f)
local av=math.floor(154+math.max(0,math.min(1000,f))*216/1000+0.5)return math.floor(1000000/av+0.5)
end,
function(f)
if type(f)~="number"or f<=0 then return nil end
local av=math.max(154,math.min(370,math.floor(1000000/f+0.5)))return math.floor((av-154)*1000/216+0.5)
end
)}),d.dp_enum(105,{name="adjustment_mode"}),d.dp_power_on_behavior(106,{datatype=d.DP_TYPE_VALUE}),d.dp_enum(111,{name="action_1"}),d.dp_enum(112,{name="action_2"}),d.dp_on_off(121,{name="state_l1"}),d.dp_on_off(122,{name="state_l2"}),d.dp_switch_mode(131,{name="switch_mode_l1"}),d.dp_switch_mode(132,{name="switch_mode_l2"}),d.dp_enum(141,{name="mode"})}c(G,b.create_fingerprints("TS0601",{"_TZE200_tgeqdjgk","_TZE284_tgeqdjgk"}))local ag={profile="lights-dimmer-ts0601-light",d.dp_on_off(1,{name="switch",emit=e.switch()}),d.dp_power_on_behavior(2,{datatype=d.DP_TYPE_VALUE,emit=e.ts0601LightPowerOnBehavior()}),d.dp_brightness(3,{name="brightness",emit=e.level()})}c(ag,b.create_fingerprints("TS0601",{"_TZE200_86nbew0j","_TZE200_io0zdqh1","_TZE200_drs6j6m5","_TZE204_drs6j6m5","_TZE200_ywe90lt0","_TZE200_qyss8gjy"}))return I
end
local N={}
local function T(by)
for _,aW in ipairs(by)do
N[#N+1]=aW
end
end
T(bj())T(aX())bz.attach_reporting_capabilities(N,{{13,"rpt-txv"},{14,"rpt-tpf"}})return{id="ef00.lights",registrations=N}
