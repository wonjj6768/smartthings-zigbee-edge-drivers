local aN,bU,M,cg,bQ,bG,e=require"protocol.zcl",require"capabilities.events.all",require"contracts.helpers.family",require"st.capabilities",require"st.zigbee.device_management",require"st.zigbee.cluster_base",require"st.zigbee.data_types"local bL,o=M.definition_registry()local J,g,G,H,bi,p,Q,i,A,k,F,aO,bp,T,aq,bF,ae,at,V,Y,Z,as,D,C,z,O,u,t,N,bv,aC,ai,af,ah,P,aQ,aP,aG,au,ag,bn,bo,aZ,ba,aR,be,bf,aF,cq,aU="concertmirror08464.",5423,0,2,3,6,18,258,2821,64719,13,18,0,16387,4316,85,8,23,4098,4099,8193,8194,8195,8196,8197,8198,8199,8200,8201,12289,12290,12305,12306,12307,12308,16385,16386,16387,16640,16641,0,4097,4098,4099,4100,4101,4102,4097,4098,4099
















































local function cE(capability_id)
return assert(bU[capability_id],"missing Wave14 Sber emitter: "..capability_id)()
end
local function n(r,m)
if m.read_only==nil then m.read_only=false end
r[#r+1]=m
return m
end
local function bk(bt)
local bI={}for cA,f in pairs(bt or{})do bI[cA]=f end
return bI
end
local function bx(v)
local bI={}for cA,f in pairs(v or{})do
if cA~="mapping"then bI[cA]=f end
end
return bI
end
local function E(r,ci,cl,cD,ca)
for bg=ci,cl do
local m=r[bg]m.sber_dynamic_branch=cD
local bA=m.emit
if type(bA)=="function"then
m.emit=function(a,f,v,aK)
if not ca(a)then return nil end
return bA(a,f,v,aK)
end
end
local bl=m.handler
if type(bl)=="function"then
m.handler=function(a,f,v,aK)
if not ca(a)then return nil end
return bl(a,f,v,aK)
end
end
if m.read_only~=true then
local bT=bk(m)local cd={bT}
m.sender=function(a,_,f,v)
if not ca(a)then
return bT.name=="switch"end
return aN.send_named_command(a,cd,bT.name,f,bx(v))
end
end
end
end
local function w(al,R,cb,capability_id,bm,bt)
local aJ=bk(bt)aJ.name=cb
aJ.emit=cE(capability_id)aJ.data_type=bm
aJ.write_type=aJ.write_type or bm
return aN.cluster_attribute(al,R,aJ)
end
local function y(R,cb,capability_id,bm,bt)
local aJ=bk(bt)aJ.mfg_code=g
return w(k,R,cb,capability_id,bm,aJ)
end
local function ax(f)
return(f==true or f==1)and"ON"or"OFF"
end
local function aA(f)
return f==true or f=="ON"or f=="on"
end
local function co(f)
f=math.max(0,math.min(65535,math.floor(tonumber(f)or 0)))return string.char(f%256,math.floor(f/256)%256)
end
local function W(a,m,f,v)
local aS=f
if type(m.to_device)=="function"then
aS=m.to_device(f,a,v,m)end
if type(aS)=="number"then aS=math.floor(aS+0.5)end
if aS==nil then return false end
local bh
if m.mfg_code~=nil then
bh=bG.write_manufacturer_specific_attribute(a,m.cluster_id,m.attribute_id,m.mfg_code,m.write_type,aS)else
bh=bG.write_attribute(a,e.ClusterId(m.cluster_id),e.AttributeId(m.attribute_id),m.write_type(aS))end
if v.endpoint~=nil and type(bh.to_endpoint)=="function"then
bh=bh:to_endpoint(v.endpoint)end
a:send(bh)return true
end
local function bY(aL)
return function(a,_,_,v)
return aN.send_raw_cluster_command(a,bi,0,co(aL),v.endpoint,nil,nil,false)
end
end
local function bK(a,_,f,v)
local bX=({open=0,close=1,stop=2})[f]if bX==nil then return false end
return aN.send_raw_cluster_command(a,i,bX,"",v.endpoint,nil,nil,false)
end
local function bs(a,_,f,v)
local ct=math.max(0,math.min(100,math.floor(tonumber(f)+0.5)))local bZ=100-ct
return aN.send_raw_cluster_command(a,i,5,string.char(bZ),v.endpoint,nil,nil,false)
end
local function bw()
return function(_,f)
local bj=({[0]="held",[1]="pushed",[2]="double"})[f]if bj==nil then return nil end
local cz=cg.button.button(bj)cz.state_change=true
return cz
end
end
local function bq(a,q,l,cr)
for _,al in ipairs(cr)do
a:send(bQ.build_bind_request(a,al,q,l))end
end
local function aT(a,l,al,R,bW)
aN.read_attribute(a,al,R,l,bW)
end
local function x(a,l,al,ck,bW)
for _,R in ipairs(ck)do
aT(a,l,al,R,bW)end
end
local cj={{Z,"LedOnEnabled","led_on_enabled",e.Boolean,ax,aA,0,1,nil},{as,"LedOnHue","led_on_hue",e.Uint16,nil,nil,0,359,"°"},{D,"LedOnSaturation","led_on_saturation",e.Uint8,nil,nil,0,254,nil},{C,"LedOnBrightness","led_on_brightness",e.Uint8,nil,nil,1,254,nil},{z,"LedOffEnabled","led_off_enabled",e.Boolean,ax,aA,0,1,nil},{O,"LedOffHue","led_off_hue",e.Uint16,nil,nil,0,359,"°"},{u,"LedOffSaturation","led_off_saturation",e.Uint8,nil,nil,0,254,nil},{t,"LedOffBrightness","led_off_brightness",e.Uint8,nil,nil,1,254,nil}}
local function ak(r,c,capability_prefix,l,j,cs)
for bg,field in ipairs(cj)do
if not cs or bg>=5 then
n(r,y(field[1],c.."_"..field[3],capability_prefix..field[2],field[4],{endpoint=l,component=j,from_device=field[5],to_device=field[6],numeric_range=field[7]and{minimum=field[7],maximum=field[8],step=1,unit=field[9]}or nil}))end
end
end
local function aD(r,c,capability_prefix,l,j)
n(r,y(V,c.."_allow_double_click",capability_prefix.."AllowDoubleClick",e.Boolean,{endpoint=l,component=j,from_device=ax,to_device=aA}))
end
local function aj(r,c,capability_prefix,l,j)
n(r,w(p,T,c.."_power_on_behavior",capability_prefix.."PowerOnBehavior",e.Enum8,{endpoint=l,component=j,
from_device=function(f)
return({[0]="off",[1]="on",[2]="toggle",[255]="previous"})[f]
end,
to_device=function(f)
return({off=0,on=1,toggle=2,previous=255})[f]
end
}))
end
local function br(r,c,capability_prefix,l,j)
n(r,w(p,aq,c.."_relay_mode",capability_prefix.."RelayMode",e.Boolean,{endpoint=l,component=j,mfg_code=g,
from_device=function(f)return(f==true or f==1)and"decoupled"or"control_relay"end,
to_device=function(f)return f=="decoupled"end
}))
end
local function aH(r,I,c,capability_prefix,l,j,aL)
local bM=c.."_identify"n(r,aN.cluster_attribute(bi,nil,{name=bM,endpoint=l,component=j,write_only=true,sender=bY(aL)}))I[#I+1]={capability_id=J ..capability_prefix.."Identify",command_name="identify",value=true,mapping_name=bM}
end
local function bb(r,l,j)
n(r,aN.cluster_attribute(Q,bF,{name="button_action",endpoint=l,component=j,read_only=true,data_type=e.SinglePrecisionFloat,emit=bw()}))
end
local bP={{bn,"ResetsCount","resets_count",e.Uint16,false},{bo,"Uptime","uptime",e.Uint32,true},{aZ,"ButtonClicksOne","button_clicks_one",e.Uint32,true},{ba,"ButtonClicksTwo","button_clicks_two",e.Uint32,true},{aR,"ButtonClicksThree","button_clicks_three",e.Uint32,true},{be,"RelaySwitchesOne","relay_switches_one",e.Uint32,true},{bf,"RelaySwitchesTwo","relay_switches_two",e.Uint32,true}}
local function U(r,c,capability_prefix,l,j,cB,cF,B)
n(r,y(Y,c.."_child_lock",capability_prefix.."ChildLock",e.Boolean,{endpoint=l,component=j,from_device=ax,to_device=aA}))n(r,w(G,F,c.."_serial_number",capability_prefix.."SerialNumber",e.CharString,{endpoint=l,component=j,read_only=true,
from_device=function(f)return tostring(f)end
}))for bg,field in ipairs(bP)do
local cC=bg<=2 or(bg>=3 and bg<=2+cB)or
(bg>=6 and bg<=5+cF)if cC then
n(r,w(A,field[1],c.."_"..field[3],capability_prefix..field[2],field[4],{endpoint=l,component=j,read_only=true,mfg_code=field[5]and g or nil}))end
end
if B then
n(r,y(ag,c.."_neutral_presence",capability_prefix.."NeutralPresence",e.Enum8,{endpoint=l,component=j,read_only=true,
from_device=function(f)return f==1 and"YES"or"NO"end
}))n(r,y(au,c.."_power_profile",capability_prefix.."PowerProfile",e.Enum8,{endpoint=l,component=j,
from_device=function(f)
return({[0]="quick",[1]="af_250",[2]="af_500",[3]="af_750",[4]="af_1000",[5]="af_1250",[6]="af_1750",[7]="af_2000",[254]="af_fallback"})[f]
end,
to_device=function(f)
return({quick=0,af_250=1,af_500=2,af_750=3,af_1000=4,af_1250=5,af_1750=6,af_2000=7,af_fallback=254})[f]
end
}))n(r,y(N,c.."_led_indication_type",capability_prefix.."LedIndicationType",e.Enum8,{endpoint=l,component=j,
from_device=function(f)return({[0]="continuous",[1]="flashes"})[f]end,
to_device=function(f)return({continuous=0,flashes=1})[f]end
}))end
end
local function bS(model,B)
return function(ap,a)
x(a,1,p,{bp,T})aT(a,1,p,aq,g)aT(a,1,G,F)x(a,1,k,{Z,as,D,C,z,O,u,t},g)aT(a,1,k,V,g)aT(a,1,k,Y,g)if B then
x(a,1,k,{ag,au,N},g)end
bq(a,ap.environment_info.hub_zigbee_eui,1,{p,Q})bq(a,ap.environment_info.hub_zigbee_eui,1,{A})
end
end
local function bd(model,bN,B)
local c,capability_prefix,d,I="sber_"..model,"sber"..model,{},{}

n(d,aN.switch{endpoint=1,component="main",configure_reporting=false,read_on_configure=false})aD(d,c,capability_prefix,1,"main")ak(d,c,capability_prefix,1,"main",false)aH(d,I,c,capability_prefix,1,"main",3)aj(d,c,capability_prefix,1,"main")br(d,c,capability_prefix,1,"main")bb(d,1,"main")U(d,c,capability_prefix,1,"main",2,1,B)return{profile=bN,package_group="wave14-switch",zcl_clusters=d,capability_commands=I,button_actions={"pushed","held","double"},configure=bS(model,B)}
end
local function ar(a,h,B)
local l=h and 3 or 1
if h then
aT(a,3,G,F)x(a,3,i,{ae,at})x(a,3,i,{aF,aU},g)x(a,3,k,{z,O,u,t},g)aT(a,3,k,Y,g)else
aT(a,1,G,F)for ad=1,2 do
x(a,ad,p,{bp,T})aT(a,ad,p,aq,g)x(a,ad,k,{V,Z,as,D,C,z,O,u,t},g)end
aT(a,1,k,Y,g)end
if B then
x(a,l,k,{ag,au,N},g)end
end
local function bC(a,q,h)
if q==nil then return end
if h then
bq(a,q,3,{i})bq(a,q,3,{k})bq(a,q,3,{A})return
end
for ad=1,2 do
bq(a,q,ad,{p,Q})end
bq(a,q,1,{k})bq(a,q,1,{A})
end
local function S(a,q,h,B)
ar(a,h,B)bC(a,q,h)
end
local function aV(model,bN,B)
local c,capability_prefix,aB,ao,aa,s,aE,aX,ab,L,d,I="sber_"..model,"sber"..model,bN,bN .."-cover","__wave14_sber_"..model.."_cover_enabled","__wave14_sber_"..model.."_mode_pending","__wave14_sber_"..model.."_mode_timer","__wave14_sber_"..model.."_hub_eui","__wave14_sber_"..model.."_probe_action","__wave14_sber_"..model.."_profile_reconfigure",{},{}



local function ac(a,h)
local am=a.profile and a.profile.components
if type(am)~="table"or am.main==nil then return false end
for cb in pairs(am)do
if cb~="main"and cb~=(h and"cover"or"switch2")then return false end
end
local aw=a.supports_capability_by_id
if h then
return am.cover~=nil and am.switch2==nil and
aw(a,"refresh","main")and aw(a,"windowShade","cover")and
aw(a,"windowShadeLevel","cover")and
aw(a,J ..capability_prefix.."CoverMode","cover")end
return am.switch2~=nil and am.cover==nil and
aw(a,"switch","main")and aw(a,"switch","switch2")and
aw(a,J ..capability_prefix.."OneRelayMode","main")and
aw(a,J ..capability_prefix.."TwoRelayMode","switch2")
end
local function ay(a,h)
return a:get_field(s)~=true and
a:get_field(aa)==h and
ac(a,h)
end
local function av(a,h,cH,by)
local cp=h and ao or aB
if cH or not ac(a,h)then
if by then
a:set_field(L,cp)end
a:try_update_metadata{profile=cp}return true
end
return false
end
local function bc(a)
local bO=a:get_field(aE)if bO~=nil and a.thread~=nil and type(a.thread.cancel_timer)=="function"then
a.thread:cancel_timer(bO)end
a:set_field(aE,nil)
end
local bz=#d+1
for az=1,2 do
local word,j=az==1 and"One"or"Two",az==1 and"main"or"switch2"local aW,aI=c.."_"..string.lower(word),capability_prefix..word
n(d,aN.switch{endpoint=az,component=j,configure_reporting=false,read_on_configure=false})aj(d,aW,aI,az,j)br(d,aW,aI,az,j)aD(d,aW,aI,az,j)aH(d,I,aW,aI,az,j,30)ak(d,aW,aI,az,j,false)bb(d,az,j)end
E(d,bz,#d,"switch",
function(a)return ay(a,false)end
)local bD=#d+1
n(d,aN.cluster_attribute(i,ae,{name="cover_position",endpoint=3,component="cover",data_type=e.Uint8,
from_device=function(f)return 100-f end,
emit=bU.shade_level(),sender=bs}))n(d,aN.cluster_attribute(i,ae,{name=c.."_cover_state_rx",endpoint=3,component="cover",read_only=true,data_type=e.Uint8,
from_device=function(f)return f==100 and"closed"or"open"end,
emit=bU.shade_state()}))n(d,aN.cluster_attribute(i,nil,{name="cover_state",endpoint=3,component="cover",write_only=true,sender=bK}))n(d,w(i,at,c.."_cover_mode",capability_prefix.."CoverMode",e.Bitmap8,{endpoint=3,component="cover",sender=W,
from_device=function(f)if type(f)=="table"then f=f.value end return f%2==1 and"reversed"or"normal"end,
to_device=function(f)return f=="reversed"and 1 or 0 end
}))n(d,w(i,aF,c.."_calibration_time",capability_prefix.."CalibrationTime",e.Uint16,{endpoint=3,component="cover",mfg_code=g,sender=W,
from_device=function(f)return f*0.1 end,
to_device=function(f)return f*10 end,
numeric_range={minimum=0,maximum=3600,step=0.1,unit="s"}}))n(d,w(i,aU,c.."_motor_timeout",capability_prefix.."MotorTimeout",e.Uint16,{endpoint=3,component="cover",mfg_code=g,sender=W,numeric_range={minimum=0,maximum=3600,step=1,unit="s"}}))aH(d,I,c.."_cover",capability_prefix.."Cover",3,"cover",30)ak(d,c.."_cover",capability_prefix.."Cover",3,"cover",true)E(d,bD,#d,"cover",
function(a)return ay(a,true)end
)local bE=#d+1
U(d,c,capability_prefix,1,"main",3,2,B)E(d,bE,#d,"switch",
function(a)return ay(a,false)end
)local bJ=#d+1
U(d,c,capability_prefix,3,"cover",3,2,B)E(d,bJ,#d,"cover",
function(a)return ay(a,true)end
)
local function ch(a,f)
local ce,bj,h=a:get_field(aa),a:get_field(ab)or"configure",f==true or f==1
a:set_field(aa,h,{persist=true})a:set_field(ab,nil)bc(a)local aM=av(a,h,false,true)if aM then
a:set_field(s,true)return
end
a:set_field(s,false)if bj=="refresh"and ce==h then
ar(a,h,B)else
S(a,a:get_field(aX),h,B)end
end
n(d,aN.cluster_attribute(G,aO,{name=c.."_window_covering_enabled",endpoint=3,component="cover",read_only=true,data_type=e.Boolean,handler=ch}))
local function aY(a,q,bj)
if q~=nil then a:set_field(aX,q)end
a:set_field(s,true)a:set_field(ab,bj)bc(a)aT(a,3,G,aO)if a.thread~=nil and type(a.thread.call_with_delay)=="function"then
local bO
bO=a.thread:call_with_delay(3,function()
if a:get_field(s)==true and a:get_field(aE)==bO then
local X=a:get_field(aa)if type(X)~="boolean"then
X=false
a:set_field(aa,X,{persist=true})end
a:set_field(aE,nil)a:set_field(ab,nil)local aM=av(a,X,false,true)if aM then
a:set_field(s,true)return
end
a:set_field(s,false)if bj=="refresh"then
ar(a,X,B)else
S(a,q,X,B)end
end
end,"wave14 Sber mode fallback "..model)
a:set_field(aE,bO)end
end
local function bH(ap,a)
local expected_profile=a:get_field(L)if expected_profile~=nil and ac(a,expected_profile==ao)then
a:set_field(L,nil)local bB=a:get_field(aa)if type(bB)=="boolean"then
a:set_field(s,false)local q=ap.environment_info.hub_zigbee_eui
if q~=nil then a:set_field(aX,q)end
S(a,q or a:get_field(aX),bB,B)end
return
end
aY(a,ap.environment_info.hub_zigbee_eui,"configure")
end
local function cc(a,_,ap)
local q=ap~=nil and ap.environment_info~=nil and
ap.environment_info.hub_zigbee_eui or a:get_field(aX)aY(a,q,"refresh")
end
local function cf(a)
local bu=a:get_field(aa)if type(bu)=="boolean"then
if av(a,bu,false,true)then
a:set_field(s,true)end
end
end
return{profile=aB,auxiliary_profiles={ao},sber_switch_profile=aB,sber_cover_profile=ao,sber_mode_field=aa,sber_pending_field=s,valid_parent_profiles={[aB]=true,[ao]=true},
parent_profile_matches=function(a)
return ac(a,false)or ac(a,true)
end,
package_group="wave14-switch",zcl_clusters=d,capability_commands=I,button_actions={"pushed","held","double"},component_to_endpoint_map={main=1,switch2=2,cover=3},endpoint_to_component_map={[1]="main",[2]="switch2",[3]="cover"},runtime_start=cf,configure=bH,parent_refresh=cc}
end
local function bR()
local c,capability_prefix,d,I="sber_202","sber202",{},{}n(d,aN.switch{endpoint=1,component="main",configure_reporting=false,read_on_configure=false})aH(d,I,c,capability_prefix,1,"main",3)aj(d,c,capability_prefix,1,"main")U(d,c,capability_prefix,1,"main",1,1,false)ak(d,c,capability_prefix,1,"main",false)for _,item in ipairs{{"EmergencyOvervoltage","emergency_overvoltage",1},{"EmergencyUndervoltage","emergency_undervoltage",2},{"EmergencyOvercurrent","emergency_overcurrent",4},{"EmergencyOverheat","emergency_overheat",8}}do
n(d,y(bv,c.."_"..item[2],capability_prefix..item[1],e.Bitmap16,{endpoint=1,component="main",read_only=true,
from_device=function(f)return((f)&(item[3]))~=0 and"active"or"clear"end
}))end
n(d,aN.cluster_attribute(H,0,{name="device_temperature",endpoint=1,component="main",read_only=true,data_type=e.Int16,emit=bU.temperature"C"}))n(d,aN.cluster_attribute(k,aQ,{name="voltage",endpoint=1,component="main",read_only=true,mfg_code=g,data_type=e.Uint32,
from_device=function(f)return f*0.001 end,emit=bU.voltage()
}))n(d,aN.cluster_attribute(k,aP,{name="current",endpoint=1,component="main",read_only=true,mfg_code=g,data_type=e.Uint32,
from_device=function(f)return f*0.001 end,emit=bU.current()
}))n(d,aN.cluster_attribute(k,aG,{name="power",endpoint=1,component="main",read_only=true,mfg_code=g,data_type=e.Int32,
from_device=function(f)return f*0.001 end,emit=bU.power()
}))n(d,y(aC,c.."_emergency_recovery",capability_prefix.."EmergencyRecovery",e.Bitmap16,{endpoint=1,component="main",
from_device=function(f)return({[0]="disabled",[1]="voltage_is_good"})[f]end,
to_device=function(f)return({disabled=0,voltage_is_good=1})[f]end
}))local cn={{ai,"UpperVoltageThreshold","upper_voltage_threshold",e.Uint32,230000,260000,1000,"mV"},{af,"LowerVoltageThreshold","lower_voltage_threshold",e.Uint32,100000,230000,1000,"mV"},{ah,"UpperCurrentThreshold","upper_current_threshold",e.Uint32,100,16000,100,"mA"},{P,"TemperatureThreshold","temperature_threshold",e.Int16,10,100,1,"°C"}}for _,field in ipairs(cn)do
n(d,y(field[1],c.."_"..field[3],capability_prefix..field[2],field[4],{endpoint=1,component="main",numeric_range={minimum=field[5],maximum=field[6],step=field[7],unit=field[8]}}))end
local function bH(ap,a)
aT(a,1,G,F)aT(a,1,H,0)x(a,1,p,{bp,T})x(a,1,k,{Y,aC,aQ,aP,aG},g)x(a,1,k,{Z,as,D,C,z,O,u,t},g)x(a,1,k,{ai,af,ah,P},g)bq(a,ap.environment_info.hub_zigbee_eui,1,{p,H,k})bq(a,ap.environment_info.hub_zigbee_eui,1,{A})
end
return{profile="switches-wave14-sber-sbdv-00202",package_group="wave14-switch",zcl_clusters=d,capability_commands=I,configure=bH}
end
local cu,cv,cw,cx,cy=bd("196","switches-wave14-sber-sbdv-00196",false),bd("197","switches-wave14-sber-sbdv-00197",true),aV("199","switches-wave14-sber-sbdv-00199",false),aV("200","switches-wave14-sber-sbdv-00200",true),bR()o(cu,{M.create_fingerprint("SDevices","SBDV-00196")})o(cv,{M.create_fingerprint("SDevices","SBDV-00197")})o(cw,{M.create_fingerprint("SDevices","SBDV-00199")})o(cx,{M.create_fingerprint("SDevices","SBDV-00200")})o(cy,{M.create_fingerprint("SDevices","SBDV-00202")})return{id="wave14.sber.zcl_switches",registrations=bL}
