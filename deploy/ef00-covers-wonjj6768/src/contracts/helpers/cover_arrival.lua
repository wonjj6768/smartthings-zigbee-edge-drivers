local n,f={},{}for _,j in ipairs{"_TZE200_eegnwoyw","_TZE200_fu14oapz","_TZE200_zah67ekd","_TZE200_icka1clh","_TZE200_5sbebbzs","_TZE200_hsgrhjpf","_TZE200_fctwhugx","_TZE200_zvo63cmo","_TZE204_r0jdjrvi","_TZE200_r0jdjrvi","_TZE200_g5xqosu7","_TZE204_g5xqosu7","_TZE200_fzo2pocs","_TZE284_fzo2pocs","_TZE200_9vpe3fl1","_TZE28C1000000_alh14edn","_TZE200_p2qzzazi","_TZE204_xu4a5rhj","_TZE200_xu4a5rhj","_TZE200_zuz7f94z","_TZE200_3i3exuay","_TZE200_zpzndjez","_TZE200_1vxgqfba","_TZE200_wdfurkoa","_TZE200_sq6affpe","_TZE284_wdfurkoa","_TZE284_6fopvb6v","_TZE200_yenbr4om","_TZE204_bdblidq3","_TZE200_bdblidq3","_TZE200_mlglxwp3","_TZE200_2odrmqwq","_TZE200_hojryzzd","_TZE200_cowvfni3","_TZE200_rddyvrci","_TZE200_wmcdj3aq","_TZE200_xuzcvlku","_TZE200_xaabybja","_TZE200_nogaemzt","_TZE200_fodv6bkr","_TZE200_ax8a8ahx","_TZE204_2rvvqjoa","_TZE200_ergbiejo","_TZE200_dng9fn0k"}do f[j.."\0TS0601"]=true end
for _,pair in ipairs{{"_TZE600_ogyg1y6b","TS0105"},{"Zemismart","ZM16EL-03/33"},{"Zemismart","ZM25EL"},{"Zemismart","ZM85EL-2Z"},{"Hiladuo","B09M3R35GC"},{"Tuya","MYQ-RM25-1.3/25-BZ"},{"Tuya","TS0601_alh14edn"},{"Shaman","25EB-1/30-TYZ"},{"Moes","AM43-0.45/40-ES-EB"}}do f[pair[1].."\0"..pair[2]]=true end
function n.apply(h)
for _,c in ipairs(h)do
local k=false
for _,fingerprint in ipairs(c.fingerprints)do
if f[fingerprint.manufacturer.."\0"..fingerprint.model]then k=true end
end
if k then
local d={}for _,a in ipairs(c.datapoints or{})do
if a.dp==2 and(a.name=="cover_position"or a.name=="window_shade_state")then
local b={}for q,e in pairs(a)do b[q]=e end
b.dp,b.read_only,b.write_only=3,true,nil
b.name=a.name .."_arrival"
b.from_device=function(e,device,g,m)
if not f[device:get_manufacturer().."\0"..device:get_model()]or g.datatype~=2 then return nil end
if a.from_device then return a.from_device(e,device,g,m)end
if a.converter and a.converter.from then return a.converter.from(e,device,g,m)end
return a.scale and e/a.scale or e
end
d[#d+1]=b
end
end
for _,b in ipairs(d)do c.datapoints[#c.datapoints+1]=b end
end
end
end
return n
