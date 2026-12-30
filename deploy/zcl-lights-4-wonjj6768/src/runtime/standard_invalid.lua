local i={}
local function n(b,a)
return(b>=1024 and b<=1035 and a==0)or(b==1027 and a==16)or(b==1 and(a==32 or a==33 or a==64 or a==65))or((b==2 or b==513)and a==0)or(b==1794 and(a<4 or a==1024 or(a>=256 and a<512)))or(b==2820 and((a>=256 and a<=265)or(a>=768 and a<=775)or(a>=1280 and a<=1303)or(a>=2304 and a<=2327)or(a>=2560 and a<=2583)))
end
function i.value(g,f,e,l)
if type(g)~="number"or g>=64512 then return false end
if not n(g,f)then return false end
if type(l)~="number"or type(e)~="number"then return false end
if not((e>=32 and e<=37)or(e>=40 and e<=45))then return false end
local b=require"st.zigbee.zcl.clusters".get_cluster_from_id(g)local a=b and b:get_attribute_by_id(f)local m=a and a.base_type and a.base_type.ID
or(g==1794 and f>=1 and f<=3 and 37)or(g==1032 and f==0 and 33)if m~=e then return false end
if e<40 then return l==2 ^((e-31)*8)-1 end
return l==-(2 ^((e-39)*8-1))
end
function i.filter(c)
c.__standard_invalid=nil
local h,k=c.body and c.body.zcl_header,c.body and c.body.zcl_body

if not h or not k or not k.attr_records then return end
if(h.frame_ctrl.value or 0)&3~=0 or h.frame_ctrl:is_mfg_specific_set()then return end
if h.cmd.value~=10 and h.cmd.value~=1 then return end
local b,j=c.address_header.cluster.value,{}
for _,d in ipairs(k.attr_records)do
if(d.status and d.status.value~=0)or not d.data or not d.data_type
or not i.value(b,d.attr_id.value,d.data_type.value,d.data.value)then
j[#j+1]=d
if c.__standard_invalid and d.data and(not d.status or d.status.value==0)then
c.__standard_invalid[d.attr_id.value]=nil
end
else
c.__standard_invalid=c.__standard_invalid or{}c.__standard_invalid[d.attr_id.value]=true
end
end
k.attr_records=j
end
return i
