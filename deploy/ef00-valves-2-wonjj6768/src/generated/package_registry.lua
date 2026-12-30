local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for k in next,d do
assert(k=="id"or k=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(k))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local f=require"contracts.families.ef00.valves.z2m_absorption"for _,c in ipairs(b(f,"ef00.valves.z2m_absorption","contracts.families.ef00.valves.z2m_absorption"))do
a[#a+1]=c
end
local g=require"contracts.families.ef00.valves.neo_nas_wv03b2"for _,c in ipairs(b(g,"neo.nas_wv03b2","contracts.families.ef00.valves.neo_nas_wv03b2"))do
a[#a+1]=c
end
local h=require"contracts.families.ef00.valves.qoto_qt05m"for _,c in ipairs(b(h,"qoto.qt_05m","contracts.families.ef00.valves.qoto_qt05m"))do
a[#a+1]=c
end
local i=require"contracts.families.ef00.valves.wave19"for _,c in ipairs(b(i,"ef00.valves.wave19","contracts.families.ef00.valves.wave19"))do
a[#a+1]=c
end
local j=require"contracts.families.ef00.valves.hs308z"for _,c in ipairs(b(j,"ef00.valves.hs308z","contracts.families.ef00.valves.hs308z"))do
a[#a+1]=c
end
return a
