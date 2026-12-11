local a,H={},{"OFF","ON","mm","medium","s","unknown","wall","low","high","mask","fp4Angle","fp4Height","fp4HeightMax","fp4HeightMin","fp4LuxRaw","fp4RoomCount","count","fp4RoomTimeout","timeout","fp4ZoneCount","fp4ZoneId","fp4ZoneTimeout","fp4Activity","none","active","still","fp4Adaptation","fp4Counting","fp4Direction","omnidirectional","left_right","fp4EntryAI","fp4Mode","ceiling","fp4Movement","enter","leave","left_in","right_out","right_in","left_out","approach","away","fp4NoiseAI","fp4Orientation","level_facing_up","level_tilted_facing_up","level_reverse_tilted_facing_up","side_facing_forward","side_reverse_facing_forward","top_facing_down","tilted_facing_down","reverse_tilted_facing_down","invalid","fp4Precision","fp4Proximity","near","fp4Reverse","disabled","enabled","auto","fp4RoomSense","sensitivity","fp4Side","left_corner","right_corner","fp4Tracking","fp4ZoneSense","lastPowerResponseTime","fp4EdgeMask","fp4EntryMask","fp4NoiseMask","fp4Rectangles","fp4SoftCount","fp4SoftPresence","fp4Targets","fp4TimeoutBounds","fp4ZoneReply","fp4Zones"}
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
a.numeric=z({{11,nil,11,"angle",nil,0,0,"fp4_installation_angle","Fp4Angle",{0,255,1,"°",nil,1},nil,nil,"°"},{12,nil,12,"height",nil,nil,nil,"fp4_installation_height","Fp4Height",{0,65535,1,3,nil,2},nil,nil,3},{13,nil,13,"heightMaximum",nil,0,0,"fp4_installation_height_max","Fp4Height Max",{0,65535,1,3,nil,3},nil,nil,3},{14,nil,14,"heightMinimum",nil,0,0,"fp4_installation_height_min","Fp4Height Min",{0,65535,1,3,nil,4},nil,nil,3},{15,nil,15,"raw",nil,0,0,"fp4_illuminance_raw","Fp4Lux Raw",{0,65535,1,nil,nil,5}},{16,nil,16,17,nil,0,0,"fp4_room_human_count","Fp4Room Count",{0,65535,1,nil,nil,6}},{18,nil,18,19,nil,nil,nil,"fp4_room_absence_timeout","Fp4Room Timeout",{0,300,1,5,nil,7},nil,nil,5},{20,nil,20,17,nil,0,0,"fp4_zone_human_count","Fp4Zone Count",{0,65535,1,nil,nil,8}},{21,nil,21,"zoneId",nil,0,0,"fp4_zone_id","Fp4Zone Id",{0,255,1,nil,nil,9}},{22,nil,22,19,nil,nil,nil,"fp4_zone_absence_timeout","Fp4Zone Timeout",{0,300,1,5,nil,10},nil,nil,5}},G)a.enum=z({{23,nil,23,"activity",nil,0,0,"fp4_activity_state","Fp4Activity",{24,25,26},{24,25,26},11,12,11},{27,nil,27,"adaptation",nil,nil,nil,"fp4_ai_adaptive_sensitivity","Fp4Adaptation",{1,2},{1,2},13,14,13},{28,nil,28,"counting",nil,nil,nil,"fp4_human_count_enabled","Fp4Counting",{1,2},{1,2},15,16,15},{29,nil,29,"direction",nil,nil,nil,"fp4_detection_direction","Fp4Direction",{30,31},{30,31},17,18,17},{32,nil,32,"entryRecognition",nil,nil,nil,"fp4_ai_entry_exit_recognition","Fp4Entry AI",{1,2},{1,2},19,20,19},{33,nil,33,"mode",nil,nil,nil,"fp4_installation_mode","Fp4Mode",{6,7,34},{6,7,34},21,22,21},{35,nil,35,"movement",nil,0,0,"fp4_movement","Fp4Movement",{36,37,38,39,40,41,42,43},{36,37,38,39,40,41,42,43},23,24,23},{44,nil,44,"interferenceRecognition",nil,nil,nil,"fp4_ai_interference_recognition","Fp4Noise AI",{1,2},{1,2},25,26,25},{45,nil,45,"orientation",nil,0,0,"fp4_installation_status","Fp4Orientation",{46,47,48,49,50,51,52,53,54},{46,47,48,49,50,51,52,53,54},27,28,27},{55,nil,55,"precision",nil,nil,nil,"fp4_ai_high_precision","Fp4Precision",{1,2},{1,2},29,30,29},{56,nil,56,"proximity",nil,nil,nil,"fp4_proximity_distance","Fp4Proximity",{"far",4,57},{"far",4,57},31,32,31},{58,nil,58,"reverse",nil,nil,nil,"fp4_coordinate_reverse","Fp4Reverse",{59,60,61},{59,60,61},33,34,33},{62,nil,62,63,nil,nil,nil,"fp4_room_presence_sensitivity","Fp4Room Sense",{8,4,9},{8,4,9},35,36,35},{64,nil,64,"side",nil,nil,nil,"fp4_side_installation","Fp4Side",{6,7,65,66},{6,7,65,66},37,38,37},{67,nil,67,"tracking",nil,nil,nil,"fp4_tracking_enabled","Fp4Tracking",{"off","on"},{"off","on"},39,40,39},{68,nil,68,63,nil,nil,nil,"fp4_zone_presence_sensitivity","Fp4Zone Sense",{8,4,9},{8,4,9},41,42,41}},K)a.text=z({{"last_power_response_time",69,69,0,0,nil,"Last power response time",64},{70,70,10,nil,nil,"fp4_edge_mask","Fp4Edge Mask",80},{71,71,10,nil,nil,"fp4_entry_exit_mask","Fp4Entry Mask",80},{72,72,10,nil,nil,"fp4_interference_mask","Fp4Noise Mask",80},{73,73,"rectangles",nil,nil,"fp4_software_rectangles","Fp4Rectangles"},{74,74,"counts",0,0,"fp4_software_zone_count","Fp4Soft Count"},{75,75,"presence",0,0,"fp4_software_zone_occupancy","Fp4Soft Presence"},{76,76,"targets",0,0,"fp4_targets","Fp4Targets"},{77,77,"bounds",0,0,"fp4_absence_timeout_bounds","Fp4Timeout Bounds"},{78,78,"reply",0,0,"fp4_zone_reply_raw","Fp4Zone Reply"},{79,79,"zones",0,0,"fp4_native_zones","Fp4Zones"}},M)a.driver_message={attribute_name="driverMessage",capability_id="concertmirror08464.driverMessage",emit_name="driver_message",label="Driver message",maximum_length=512}a.by_range_key={}a.by_emit_name={}a.by_capability_id={}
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
