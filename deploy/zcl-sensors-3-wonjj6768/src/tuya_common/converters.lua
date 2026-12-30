local function aC(aO,F)
local bi,m,p,h,d,ae,x,ao,D,U,Q=F.utils,F.log,F.math_floor,F.type_check,F.tonumber_check,F.raw_bytes,F.string_byte,F.string_char,F.string_len,F.table_concat,{}










local function aQ(c)
return c
end
local function i(aX,g,e)
if h(aX)=="function"then
return aX(g,e)end
return aX
end
local function f(aX,g,e)
local I=i(aX,g,e)if I==nil then
return nil
end
return d(I)
end
local function M(O)
local ai={}for bm,bb in pairs(O)do
ai[bb]=bm
end
return ai
end
local function z(O,g,e)
local I=i(O,g,e)if I==nil then
return Q
end
if h(I)~="table"then
m.warn(string.format("Tuya lookup expects table map, got %s",h(I)))return Q
end
return I
end
local function aa(n,j,k)
if h(n)~="string"then
return nil
end
local ay=j or 1
local aT=k or(D(n)-ay+1)if ay<1 or aT<1 or(ay+aT-1)>D(n)then
return nil
end
local c=0
for au=ay,ay+aT-1 do
c=(c*256)+x(n,au)end
return c
end
local function ak(n,W,g,e)
local R,s=D(n),h(W)=="table"and W or Q
local k=f(s.bytes or s.length,g,e)if k==nil then
k=R
end
k=p(k)if k<1 or k>R then
m.warn"Tuya raw_uint_be requires valid byte count"return nil,nil
end
local j=f(s.start,g,e)if j==nil then
local ad=f(s.offset,g,e)if ad~=nil then
j=p(ad)+1
end
end
if j==nil then
local aZ=i(s.from_tail,g,e)if aZ==true then
j=R-k+1
else
j=1
end
end
j=p(j)if j<1 or(j+k-1)>R then
m.warn"Tuya raw_uint_be slice is out of range"return nil,nil
end
return j,k
end
local function aj(n)
local aV={}for au=1,D(n)do
aV[#aV+1]=string.format("%02X",x(n,au))end
return U(aV)
end
local function P(O)
local aU={}for bm,_ in pairs(O or Q)do
local am=d(bm)if am~=nil then
aU[#aU+1]=p(am)end
end
table.sort(aU)return aU
end
local a=aO.converter
function a.pipe(...)
local az={...}if #az==1 and h(az[1])=="table"then
az=az[1]end
return function(c,g,e)
local aA=c
for _,bg in ipairs(az)do
aA=bg(aA,g,e)end
return aA
end
end
function a.raw()
return aQ
end
function a.from_to(w,L)
local bf={}if h(w)=="function"then
bf.from=w
end
if h(L)=="function"then
bf.to=L
end
return bf
end
function a.from_only(w)
return a.from_to(w,nil)
end
function a.to_only(L)
return a.from_to(nil,L)
end
function a.to_bool(u,E)
return function(c)
if h(c)=="boolean"then
return c
end
if c==u then
return true
end
if c==E then
return false
end
m.warn(string.format("Tuya to_bool expected %s or %s, got %s",tostring(u),tostring(E),tostring(c)))return nil
end
end
function a.bool_pair(u,E)
return a.from_to(a.to_bool(u,E),
function(c)
if c==true then
return u
end
if c==false then
return E
end
m.warn(string.format("Tuya bool_pair expected boolean, got %s",h(c)))return nil
end
)
end
function a.constant(aN)
return function()
return aN
end
end
function a.field_value(ar,t)
return function(c,g,e)
if h(c)~="table"then
m.warn(string.format("Tuya field expects table, got %s",h(c)))return nil
end
local al=c[ar]if al~=nil then
return al
end
local y=i(t,g,e)if y~=nil then
return y
end
m.warn(string.format("Tuya field missing key: %s",tostring(ar)))return nil
end
end
function a.invert_bool_pair()
return a.from_to(a.invert_bool(),a.invert_bool())
end
function a.lookup_from_to(O,t)
local q=h(O)=="table"and O or nil
local aE=q and M(q)or nil
return a.from_to(
function(c,g,e)
local r=q or z(O,g,e)local ai=aE or M(r)local ac=ai[c]if ac~=nil then
return ac
end
local y=i(t,g,e)if y~=nil then
return y
end
m.warn(string.format("Tuya lookup_from_to missing value: %s",tostring(c)))return nil
end,
a.lookup_value(O,t))
end
function a.lookup_value(O,t)
local q=h(O)=="table"and O or nil
return function(c,g,e)
local r=q or z(O,g,e)local ac=r[c]if ac~=nil then
return ac
end
local y=i(t,g,e)if y~=nil then
return y
end
m.warn(string.format("Tuya lookup missing key: %s",tostring(c)))return nil
end
end
function a.raw_uint_be(l,W)
local aD=h(W)=="table"and W or nil
return a.from_only(function(c,g,e)
local n=ae(c)if n==nil then
m.warn(string.format("Tuya raw_uint_be expects bytes, got %s",h(c)))return nil
end
local j,k=ak(n,aD,g,e)if j==nil then
return nil
end
local bc=aa(n,j,k)if bc==nil then
m.warn"Tuya raw_uint_be failed to parse payload"return nil
end
local aF=f(l,g,e)if aF==nil then
aF=1
end
if aF==0 then
m.warn"Tuya raw_uint_be divisor cannot be zero"return nil
end
return bc/aF
end)
end
function a.raw_identifier()
return a.from_only(function(c)
local n=ae(c)if n==nil then
return c
end
local R,aJ,aG=D(n),{},true
for au=1,R do
local S=x(n,au)if S~=0 then
if S<32 or S>126 then
aG=false
end
aJ[#aJ+1]=ao(S)end
end
if aG and #aJ>0 then
return U(aJ)end
if R<=4 then
return aa(n,1,R)end
return aj(n)
end)
end
function a.bitmap_flags(O,aP,bd)
local q=h(O)=="table"and O or nil
local aR=q and P(q)or nil
return a.from_only(function(c,g,e)
local Z=d(c)if Z==nil then
m.warn(string.format("Tuya bitmap_flags expects number, got %s",h(c)))return nil
end
local r=q or z(O,g,e)local aI,av,aH=aR or P(r),{},p(Z)for _,bk in ipairs(aI)do
if p(aH/bk)%2==1 then
local bh=r[bk]or r[tostring(bk)]if bh~=nil then
av[#av+1]=bh
end
end
end
if #av==0 then
return i(aP,g,e)end
local A=i(bd,g,e)if h(A)~="string"then
A=","end
return U(av,A)
end)
end
function a.battery_state()
return a.lookup_from_to{normal=0,low=1}
end
function a.battery_state_low_medium_high()
return a.lookup_from_to{low=0,medium=1,high=2}
end
function a.true_false0()
return a.bool_pair(0,1)
end
function a.true_false1()
return a.bool_pair(1,0)
end
function a.self_test_result()
return a.lookup_from_to{checking=0,success=1,failure=2,others=3}
end
function a.self_test_state()
return a.lookup_from_to{checking=0,check_success=1,check_failure=2}
end
function a.alarm_volume()
return a.lookup_from_to{low=0,medium=1,high=2,mute=3}
end
function a.alarm_ringtone_melody_five()
return a.lookup_from_to{melody_1=0,melody_2=1,melody_3=2,melody_4=3,melody_5=4}
end
function a.gas_fault_status()
return a.lookup_from_to{none=0,fault=1,serious_fault=2,sensor_fault=3,probe_fault=4,power_fault=5}
end
function a.pir_sensitivity_low_medium_high()
return a.lookup_from_to{low=0,medium=1,high=2}
end
function a.pir_keep_time_ten_thirty_sixty_one_twenty()
return a.lookup_from_to{["10"]=0,["30"]=1,["60"]=2,["120"]=3}
end
function a.alarm_state_lower_upper_cancel()
return a.lookup_from_to{lower_alarm=0,upper_alarm=1,cancel=2}
end
function a.temperature_unit()
return a.lookup_from_to{celsius=0,fahrenheit=1}
end
function a.power_on_behavior()
return a.lookup_from_to{off=0,on=1,previous=2}
end
function a.power_outage_memory()
return a.lookup_from_to{off=0,on=1,restore=2}
end
function a.report_period_hours()
return a.lookup_from_to{["1h"]=0,["2h"]=1,["3h"]=2,["4h"]=3,["6h"]=4,["8h"]=5,["12h"]=6,["24h"]=7,["48h"]=8,["72h"]=9}
end
function a.water_meter_faults()
return a.bitmap_flags({[1]="battery_alarm",[2]="magnetism_alarm",[4]="cover_alarm",[8]="credit_alarm",[16]="switch_gaps_alarm",[32]="meter_body_alarm",[64]="abnormal_water_alarm",[128]="arrearage_alarm",[256]="overflow_alarm",[512]="revflow_alarm",[1024]="over_pre_alarm",[2048]="empty_pipe_alarm",[4096]="transducer_alarm"},"no_alarm",",")
end
function a.valve_state_closed_open()
return a.lookup_from_to{close=0,open=1}
end
function a.valve_state_unknown_open_closed()
return a.lookup_from_to{unknown=0,open=1,close=2}
end
function a.temperature_sensor_select_in_al_ou()
return a.lookup_from_to{IN=0,AL=1,OU=2}
end
function a.temperature_sensor_select_internal_external_both()
return a.lookup_from_to{internal=0,external=1,both=2}
end
function a.switch_type()
return a.lookup_from_to{momentary=0,toggle=1,state=2}
end
function a.switch_type_curtain()
return a.lookup_from_to{["flip-switch"]=0,["sync-switch"]=1,["button-switch"]=2,["button2-switch"]=3}
end
function a.switch_type_button()
return a.lookup_from_to{release=0,press=1}
end
function a.switch_mode()
return a.lookup_from_to{switch=0,scene=1}
end
function a.backlight_mode_off_normal_inverted()
return a.lookup_from_to{off=0,normal=1,inverted=2}
end
function a.backlight_mode_low_medium_high()
return a.lookup_from_to{low=0,medium=1,high=2}
end
function a.indicator_mode()
return a.lookup_from_to{off=0,["off/on"]=1,["on/off"]=2,on=3}
end
function a.indicator_mode_none_relay_pos()
return a.lookup_from_to{none=0,relay=1,pos=2}
end
function a.motion_state()
return a.lookup_from_to{none=0,large=1,small=2,static=3}
end
function a.motion_detection_mode()
return a.lookup_from_to{pir_and_radar=0,pir_or_radar=1,only_radar=2}
end
function a.water_warning()
return a.lookup_from_to{none=0,alarm=1}
end
function a.soil_fertility_warning()
return a.lookup_from_to{none=0,alarm=1}
end
function a.true_false(u)
return a.from_only(function(c,g,e)
local be=i(u,g,e)return c==be
end)
end
function a.divide_by_from_only(l)
return a.from_only(a.divide_by(l))
end
function a.divide_by_with_limits(l,K,J)
local w,L=a.pipe(a.divide_by(l),a.clamp(K,J)),a.pipe(a.clamp(K,J),a.multiply_by(l))return a.from_to(w,L)
end
function a.power()
return a.from_only(function(c)
local b=d(c)if b==nil then
m.warn(string.format("Tuya power expects number, got %s",h(c)))return nil
end
if b>268435455 then
return(429496732-b)*-1
end
return b
end)
end
function a.scale(at,as,ah,ag)
return function(c)
local b,V,ab,Y,aw=d(c),d(at),d(as),d(ah),d(ag)if b==nil then
m.warn(string.format("Tuya scale expects number, got %s",h(c)))return nil
end
if V==nil or ab==nil or Y==nil or aw==nil then
m.warn"Tuya scale expects numeric ranges"return nil
end
if ab==V then
m.warn"Tuya scale input range cannot be zero"return nil
end
return((b-V)*(aw-Y)/(ab-V))+Y
end
end
function a.scale_pair(at,as,ah,ag)
return a.from_to(a.scale(at,as,ah,ag),a.scale(ah,ag,at,as))
end
function a.divide_by(l)
return function(c,g,e)
local b,aF=d(c),f(l,g,e)if b==nil or aF==nil then
m.warn"Tuya divide_by expects numeric input and divisor"return nil
end
if aF==0 then
m.warn"Tuya divide_by divisor cannot be zero"return nil
end
return b/aF
end
end
function a.divide_by_pair(l)
return a.from_to(a.divide_by(l),a.multiply_by(l))
end
function a.signed_number_pair(aK)
return a.from_to(
function(c,g,aB,e)
local o
if h(aB)=="table"and d(aB.signed_value)~=nil then
o=d(aB.signed_value)else
o=d(c)if o~=nil and o>0x7FFFFFFF then
o=o-4294967296
end
end
if o==nil then
m.warn(string.format("Tuya signed_number_pair expects number, got %s",h(c)))return nil
end
local l=f(aK,g,e)if l==nil then
l=1
end
if l==0 then
m.warn"Tuya signed_number_pair scale cannot be zero"return nil
end
return o/l
end,
function(c,g,e)
local b=d(c)if b==nil then
m.warn(string.format("Tuya signed_number_pair expects number, got %s",h(c)))return nil
end
local C=f(aK,g,e)if C==nil then
C=1
end
if C==0 then
m.warn"Tuya signed_number_pair scale cannot be zero"return nil
end
return b*C
end
)
end
function a.multiply_by(C)
return function(c,g,e)
local b,aY=d(c),f(C,g,e)if b==nil or aY==nil then
m.warn"Tuya multiply_by expects numeric input and multiplier"return nil
end
return b*aY
end
end
function a.plus_one_pair()
return a.from_to(
function(c)
local b=d(c)if b==nil then
m.warn(string.format("Tuya plus_one_pair expects number, got %s",h(c)))return nil
end
return b+1
end,
function(c)
local b=d(c)if b==nil then
m.warn(string.format("Tuya plus_one_pair expects number, got %s",h(c)))return nil
end
return b-1
end
)
end
function a.wrap_signed(aS,bl)
return a.from_to(
function(c,g,e)
local b,B,ap=d(c),f(aS,g,e),f(bl,g,e)if b==nil or B==nil or ap==nil then
m.warn"Tuya wrapped_signed expects numeric input, modulus, and cutoff"return nil
end
if b>ap then
return b-B
end
return b
end,
function(c,g,e)
local b,B=d(c),f(aS,g,e)if b==nil or B==nil then
m.warn"Tuya wrapped_signed expects numeric input and modulus"return nil
end
if b<0 then
return B+b
end
return b
end
)
end
function a.clamp(K,J)
return function(c,g,e)
local b=d(c)if b==nil then
m.warn(string.format("Tuya clamp expects number, got %s",h(c)))return nil
end
local aL,aq=f(K,g,e),f(J,g,e)if aL~=nil and b<aL then
b=aL
end
if aq~=nil and b>aq then
b=aq
end
return b
end
end
function a.round_to_step(bg)
return function(c,g,e)
local b,T=d(c),f(bg,g,e)if b==nil or T==nil then
m.warn"Tuya round_to_step expects numeric input and step"return nil
end
if T==0 then
m.warn"Tuya round_to_step step cannot be zero"return nil
end
return p(b/T+0.5)*T
end
end
function a.invert_bool()
return function(c)
if h(c)=="boolean"then
return not c
end
m.warn(string.format("Tuya invert_bool expects boolean, got %s",h(c)))return nil
end
end
function a.convert_temperature_unit(ba,bj)
return function(c,g,e)
local b,G,H=d(c),i(ba,g,e),i(bj,g,e)if b==nil then
m.warn(string.format("Tuya convert_temperature_unit expects number, got %s",h(c)))return nil
end
if G==nil or H==nil or G==H then
return b
end
if G=="C"and H=="F"then
return bi.c_to_f(b)end
if G=="F"and H=="C"then
return bi.f_to_c(b)end
m.warn(string.format("Unsupported temperature unit conversion: %s -> %s",tostring(G),tostring(H)))return b
end
end
function a.signed_offset(ad,K,J)
return function(c,g,e)
local b,N=d(c),f(ad,g,e)if N==nil and ad~=nil then
m.warn"Tuya signed_offset expects numeric input and offset"return nil
end
if b==nil then
m.warn"Tuya signed_offset expects numeric input and offset"return nil
end
N=N or 0
local af,aL,aq=b+N,f(K,g,e),f(J,g,e)
if aL~=nil and af<aL then
af=aL
end
if aq~=nil and af>aq then
af=aq
end
return af
end
end
function a.phase_variant1_parser(ax)
return function(c)
return aO.parse_phase_variant1(c,ax)
end
end
function a.phase_variant2_parser(ax,aM)
return function(c)
return aO.parse_phase_variant2(c,ax,aM)
end
end
function a.phase_variant3_parser(ax)
return function(c)
return aO.parse_phase_variant3(c,ax)
end
end
function a.threshold_parser()
return function(c)
return aO.parse_threshold(c)
end
end
function a.inching_switch()
return a.from_to(
function(c)
local an=ae(c)if an==nil or D(an)<3 then
m.warn"Tuya inching_switch expects at least 3 bytes"return nil
end
local aW,X=x(an,1),x(an,2)*256+x(an,3)return{state=(aW~=0),duration=X}
end,
function(c)
if h(c)~="table"then
m.warn"Tuya inching_switch expects table {state, duration}"return nil
end
local aW,X=c.state and 1 or 0,d(c.duration)or 0

return ao(aW,p(X/256)%256,X%256)
end
)
end
function a.cover_position_inverted()
return a.from_to(
function(c)
local b=d(c)if b==nil then
m.warn"Tuya cover_position_inverted expects number"return nil
end
return 100-b
end,
function(c)
local b=d(c)if b==nil then
m.warn"Tuya cover_position_inverted expects number"return nil
end
return 100-b
end
)
end
function a.light_type()
return a.lookup_from_to{led=0,incandescent=1,halogen=2}
end
function a.light_mode()
return a.lookup_from_to{normal=0,on=1,off=2,flash=3}
end
function a.motor_direction()
return a.lookup_from_to{normal=0,reversed=1}
end
function a.error_or_battery_low()
return a.from_only(function(c)
local b=d(c)if b==nil or b%1~=0 or b<0 or b>0xFFFFFFFF then
return nil
end
return{error=b,battery_low=b==1 and"low"or"normal"}
end)
end
function a.switch_mode_curtain()
return a.lookup_from_to{switch=0,curtain=1}
end
function a.color_power_on_behavior()
return a.lookup_from_to{initial=0,previous=1,customized=2}
end
function a.tuya_unsigned_temp(aK)
local l=aK or 10
return a.from_to(
function(c)
if c==nil then return nil end
local v=c
if v>8192 then
v=v-65535
end
return v/l
end,
function(c)
if c==nil then return nil end
local an=p(c*l+0.5)if an<0 then
an=an+65535
end
return an
end
)
end
end
return aC
