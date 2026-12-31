local function b(d,e,module_name)
assert(type(d)=="table","Canonical catalog must return a table: "..module_name)for l in next,d do
assert(l=="id"or l=="registrations","Canonical catalog has extra key: "..module_name ..":"..tostring(l))end
assert(d.id==e,"Canonical catalog id mismatch: "..module_name)assert(type(d.registrations)=="table","Canonical catalog registrations missing: "..module_name)return d.registrations
end
local a={}local f=require"contracts.families.ef00.covers.z2m_absorption"for _,c in ipairs(b(f,"ef00.covers.z2m_absorption","contracts.families.ef00.covers.z2m_absorption"))do
a[#a+1]=c
end
local g=require"contracts.families.ef00.covers.wave10"for _,c in ipairs(b(g,"ef00.covers.wave10","contracts.families.ef00.covers.wave10"))do
a[#a+1]=c
end
local h=require"contracts.families.ef00.covers.wave15"for _,c in ipairs(b(h,"ef00.covers.wave15","contracts.families.ef00.covers.wave15"))do
a[#a+1]=c
end
local i=require"contracts.families.ef00.covers.wave19_legacy"for _,c in ipairs(b(i,"ef00.covers.wave19_legacy","contracts.families.ef00.covers.wave19_legacy"))do
a[#a+1]=c
end
local j=require"contracts.families.ef00.covers.sygonix_sy6872860"for _,c in ipairs(b(j,"ef00.covers.sygonix_sy6872860","contracts.families.ef00.covers.sygonix_sy6872860"))do
a[#a+1]=c
end
local k=require"contracts.families.ef00.covers.moes_zc301"for _,c in ipairs(b(k,"ef00.covers.moes_zc301","contracts.families.ef00.covers.moes_zc301"))do
a[#a+1]=c
end
return a
