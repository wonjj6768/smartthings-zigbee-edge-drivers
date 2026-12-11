local a,H={},{"on","off","toggle","previous","s","startupMired","startup_mired","dimToWarm","dim_to_warm","powerBehavior","power_behavior","aqt1fFadeOff","fadeOff","aqt1fFadeOn","fadeOn","aqt1fSensitivity","sensitivity","aqt1fStartupMired","aqt2dStartupMired","aqt2sStartupMired","aqt1fDimToWarm","aqt1fMusicEffect","musicEffect","stretch","pulse","dash","flash","aqt1fMusicSync","musicSync","aqt1fPowerBehavior","aqt2dDimToWarm","aqt2dPowerBehavior","aqt2sDimToWarm","aqt2sPowerBehavior","lastPowerResponseTime"}
local function b(g)
if type(g)=="number"then return H[g]end
return g
end
local function p(g)local suffix=b(g);if suffix==nil then return nil end;return"concertmirror08464."..suffix end
local t={}
local function q(k)
if type(k)~="number"then return{}end
local x=t[k]if x~=nil then return x end
local n={}t[k]=n
return n
end
local function s(D,k)
if type(D)~="table"then return nil end
local n=q(k)for A,g in ipairs(D)do n[A]=b(g)end
return n
end
local function i(g,E)
if g==nil then return E end
if g==0 then return nil end
return b(g)
end
local function m(attribute_name)
if type(attribute_name)~="string"or attribute_name==""then return nil end
return"set"..attribute_name:sub(1,1):upper()..attribute_name:sub(2)
end
local function J(g)
if type(g)~="table"then return nil end
local n=q(g[6])n.minimum=g[1]n.maximum=g[2]n.step=g[3]n.unit=b(g[4])n.allowed_values=s(g[5],g[7])return n
end
local function w(j,k)
if j==nil and k==nil then return nil end
local n=q(k)n.allowed_values=j
return n
end
local function G(f)
local attribute_name=b(f[4])return{kind="numeric",emit_name=b(f[1]),range_key=b(f[2]),capability_id=p(f[3]),attribute_name=attribute_name,range_attribute_name=b(f[5]),command_name=i(f[6],m(attribute_name)),argument_name=i(f[7],attribute_name),mapping_name=b(f[8]),label=b(f[9]),default_range=J(f[10]),event_minimum=f[11],event_maximum=f[12],event_unit=b(f[13])}
end
local function K(f)
local attribute_name,u,r=b(f[4]),s(f[10],f[12]),s(f[11],f[14])local d=w(r,f[13])return{kind="enum",emit_name=b(f[1]),range_key=b(f[2]),capability_id=p(f[3]),attribute_name=attribute_name,supported_attribute_name=b(f[5]),command_name=i(f[6],m(attribute_name)),argument_name=i(f[7],attribute_name),mapping_name=b(f[8]),label=b(f[9]),supported_values=u,default_range=d}
end
local function M(f)
local attribute_name=b(f[3])return{kind="text",emit_name=b(f[1]),capability_id=p(f[2]),attribute_name=attribute_name,command_name=i(f[4],m(attribute_name)),argument_name=i(f[5],attribute_name),mapping_name=b(f[6]),label=b(f[7]),maximum_length=f[8]}
end
local function z(L,F)
local n={}for _,f in ipairs(L)do n[#n+1]=F(f)end
return n
end
a.numeric=z({{12,nil,12,13,nil,nil,nil,13,"Aqt1f Fade Off",{0,10,0.5,5,nil,1},0,10,5},{14,nil,14,15,nil,nil,nil,15,"Aqt1f Fade On",{0,10,0.5,5,nil,2},0,10,5},{16,nil,16,17,nil,nil,nil,17,"Aqt1f Sensitivity",{0,100,1,"%",nil,3},0,100,"%"},{18,nil,18,6,nil,nil,nil,7,"Aqt1f Startup Mired",{111,500,1,nil,nil,4},111,65535},{19,nil,19,6,nil,nil,nil,7,"Aqt2d Startup Mired",{111,500,1,nil,nil,5},111,65535},{20,nil,20,6,nil,nil,nil,7,"Aqt2s Startup Mired",{111,500,1,nil,nil,6},111,65535}},G)a.enum=z({{21,nil,21,8,nil,nil,nil,9,"Aqt1f Dim To Warm",{1,2},{1,2},7,8,7},{22,nil,22,23,nil,nil,nil,23,"Aqt1f Music Effect",{24,25,26,27},{24,25,26,27},9,10,9},{28,nil,28,29,nil,nil,nil,29,"Aqt1f Music Sync",{1,2},{1,2},11,12,11},{30,nil,30,10,nil,nil,nil,11,"Aqt1f Power Behavior",{2,1,3,4},{2,1,3,4},13,14,13},{31,nil,31,8,nil,nil,nil,9,"Aqt2d Dim To Warm",{1,2},{1,2},15,16,15},{32,nil,32,10,nil,nil,nil,11,"Aqt2d Power Behavior",{2,1,3,4},{2,1,3,4},17,18,17},{33,nil,33,8,nil,nil,nil,9,"Aqt2s Dim To Warm",{1,2},{1,2},19,20,19},{34,nil,34,10,nil,nil,nil,11,"Aqt2s Power Behavior",{2,1,3,4},{2,1,3,4},21,22,21}},K)a.text=z({{"last_power_response_time",35,35,0,0,nil,"Last power response time",64}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
local function o(y)
for _,e in ipairs(y)do
a.by_emit_name[e.emit_name]=e
if type(e.capability_id)=="string"and e.capability_id~=""then a.by_capability_id[e.capability_id]=e end
if type(e.range_key)=="string"and e.range_key~=""then a.by_range_key[e.range_key]=e end
end
end
o(a.numeric)o(a.enum)o(a.text)a.by_emit_name[a.driver_message.emit_name]=a.driver_message
a.by_capability_id[a.driver_message.capability_id]=a.driver_message
local function l(j)
if type(j)~="table"then return nil end
local B={}for A,g in ipairs(j)do B[A]=g end
return B
end
function a.resolve_range(v,e)
if type(e)~="table"then return nil end
local d,C=type(e.default_range)=="table"and e.default_range or nil,type(v)=="table"and v.presence_capability_ranges or nil

local h=type(C)=="table"and C[e.range_key]or nil
if type(h)~="table"then h=d end
if type(h)~="table"then return nil end
return{minimum=type(h.minimum)=="number"and h.minimum or(d and d.minimum or nil),maximum=type(h.maximum)=="number"and h.maximum or(d and d.maximum or nil),step=type(h.step)=="number"and h.step or(d and d.step or nil),unit=type(h.unit)=="string"and h.unit or(d and d.unit or nil),allowed_values=type(h.allowed_values)=="table"and l(h.allowed_values)or l(d and d.allowed_values or nil)}
end
return a
