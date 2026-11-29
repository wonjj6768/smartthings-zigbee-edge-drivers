local c,e,h="function",{},"__zcl_pending_on_off"
function e.get(b,d)
if type(b.get_field)~=c then return nil end
local a=b:get_field(h)return a and a[d]or nil
end
function e.clear(b,d)
if d==nil or type(b.get_field)~=c then return end
local a=b:get_field(h)if a~=nil then
a[d]=nil
b:set_field(h,next(a)and a or nil,{persist=false})end
end
function e.remember(b,k,i,j)
if type(b.get_field)~=c or type(b.set_field)~=c then return end
local g=i and i.mapping
if g==nil or g.name~="switch"or g.write_only==true or g.mfg_code~=nil then return end
local f=j.address_header
local d=f and f.dest_endpoint and f.dest_endpoint.value or i.endpoint
if d==nil then return end
local a=b:get_field(h)or{}a[d]={mapping=g,command=k and 1 or 0,profile=f and f.profile and f.profile.value}b:set_field(h,a,{persist=false})
end
return e
