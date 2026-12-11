local M,ar,aU,aM,aP,aK={},"Aqara","lumi.models.4447_8295",4447,{[16]=1,[24]=1,[32]=1,[33]=2,[40]=1,[41]=2,[48]=1},{"enter","leave","left_in","right_out","right_in","left_out","approach","away"}

local function d(Y,aT)
error({code=Y,offset=aT},0)
end
local function z(fn)
return function(...)
local ok,b,aR=pcall(fn,...)if ok then return b,aR end
if type(b)=="table"and b.code then return nil,b end
error(b,0)
end
end
local function D(b,bb,aX,Y)
if type(b)~="number"or b~=b or b%1~=0 or b<bb or b>aX then
d(Y or"integer_range")end
return b
end
local function ap(b,Y)
if type(b)~="table"then d(Y)end
local n=#b
for k in pairs(b)do
if type(k)~="number"or k%1~=0 or k<1 or k>n then d(Y)end
end
for i=1,n do if b[i]==nil then d(Y)end end
return n
end
local function ai(a,at,m)
if at+m-1>#a then d("truncated",at)end
end
local function u8(a,at)
ai(a,at,1)return a:byte(at),at+1
end
local function U(a,at)
ai(a,at,2)return a:byte(at)+256*a:byte(at+1),at+2
end
local function pack16(b)
return string.char(b%256,math.floor(b/256))
end
local function aw(ak)
if type(ak)~="string"or #ak%2~=0 or ak:find"[^0-9a-fA-F]"then d"hex"end
return(ak:gsub("..",function(aY)return string.char(tonumber(aY,16))end))
end
local function aH(a)
if type(a)~="string"then d"bytes"end
return(a:gsub(".",function(c)return string.format("%02x",c:byte())end))
end
local function mask_encode(ak)
if type(ak)~="string"or #ak~=80 then d"mask_length"end
return aw(ak)
end
local function E(a)
if type(a)~="string"or #a~=40 then d"mask_length"end
return aH(a)
end
local function az(a,at,u)
local Z=aP[u]if not Z then d("unsupported_type",at)end
ai(a,at,Z)local b=a:byte(at)if Z==2 then b=b+a:byte(at+1)*256 end
if u==40 and b>=128 then b=b-256 end
if u==41 and b>=32768 then b=b-65536 end
return b,at+Z
end
local function aN(a,at)
local u
u,at=u8(a,at)local b
if u==65 then
local m
m,at=u8(a,at)if m==255 then d("null_octet_string",at-1)end
ai(a,at,m)b,at=a:sub(at,at+m-1),at+m
else
b,at=az(a,at,u)end
return{type=u,value=b},at
end
local function V(a,at)
local l
l,at=U(a,at)if l<4 then d("zone_fields",at-2)end
local p={}for i=1,l do p[i],at=aN(a,at)end
if p[1].type~=32 or p[2].type~=48 or p[3].type~=65
or p[4].type~=16 then d("zone_field_types",at)end
local A=p[4].value
if A~=0 and A~=1 then d("zone_boolean",at-1)end
return{zone_id=p[1].value,zone_type=p[2].value,mask_hex=E(p[3].value),enabled=A==1,supported_type=p[2].value==0,fields=p},at
end
local function I(H)
if type(H)~="table"then d"zone"end
local id=D(H.zone_id,1,8,"zone_id")if H.zone_type~=nil and H.zone_type~=0 then d"zone_type_pending"end
if H.fields~=nil and #H.fields~=4 then d"zone_extensions_pending"end
local A=H.enabled
if A==nil then A=true end
if type(A)~="boolean"then d"zone_boolean"end
return"\4\0\32"..string.char(id).."\48\0\65\40"..mask_encode(H.mask_hex).."\16"..string.char(A and 1 or 0)
end
local function W(a,at)
local u,l
u,at=u8(a,at)if u~=76 then d("zone_array_type",at-1)end
l,at=U(a,at)local ac={}for i=1,l do ac[i],at=V(a,at)end
return ac,at
end
local function ag(a,at)
local u,l
u,at=u8(a,at)if u~=32 then d("endpoint_array_type",at-1)end
l,at=U(a,at)ai(a,at,l)local aj={}for i=1,l do aj[i],at=u8(a,at)end
return aj,at
end
local function al(a,at)
local l
l,at=U(a,at)if l~=3 then d("bounds_fields",at-2)end
local t={}for i=1,3 do
local aJ
aJ,at=aN(a,at)if aJ.type~=33 then d("bounds_type",at)end
t[i]=aJ.value
end
return{minimum=t[1],maximum=t[2],default=t[3]},at
end
local function j(ah,u,S,aL,aQ)
return{name=ah,type=u,scope=S,writable=aL,maximum=aQ}
end
local ao,aA={[64522]={[0]=j("installationMode",48,"room",true,2),[2]=j("sideInstallation",48,"room",true,3),[4]=j("installationHeight",33,"room",true,65535),[5]=j("installationHeightMin",33,"room"),[6]=j("installationHeightMax",33,"room"),[7]=j("installationStatus",48,"room"),[8]=j("installationAngle",32,"room"),[16]=j("zones",72,"room"),[18]=j("entryExitRegion",65,"room",true),[19]=j("interferenceRegion",65,"room",true),[20]=j("monitoringRegion",65,"room",true),[35]=j("humanCountEnabled",16,"room",true,1),[41]=j("aiHighPrecision",16,"room",true,1),[42]=j("aiAdaptiveSensitivity",16,"room",true,1),[43]=j("aiEntryExitRecognition",16,"room",true,1),[44]=j("aiInterferenceRecognition",16,"room",true,1),[45]=j("coordinateReverse",48,"room",true,2),[46]=j("detectionDirection",48,"room",true,1),[47]=j("proximityDistance",48,"room",true,2)},[64523]={[0]=j("childEndpointList",72,"room"),[1]=j("zoneId",32,"zone"),[2]=j("humanCount",33,"presence")},[64524]={[7]=j("activityState",48,"room")},[128]={[0]=j("presenceSensitivity",32,"presence",true,2)},[1030]={[0]=j("occupancy",24,"presence"),[3]=j("absenceTimeout",33,"presence",true,300),[4]=j("absenceTimeoutBounds",76,"room")},[1024]={[0]=j("measuredValue",33,"light")}},{[1030]=0,[1024]=0,[64523]=2,[64524]=7}
local function K(S,F)
local H=F>=3 and F<=10
return S=="room"and F==1 or S=="light"and F==2
or S=="zone"and H or S=="presence"and(F==1 or H)
end
local function J(ctx)
if type(ctx)~="table"or ctx.manufacturer~=ar or ctx.model~=aU then d"identity"end
if type(ctx.peer)~="string"or ctx.peer==""or ctx.peer~=ctx.expected_peer then d"peer"end
if ctx.profile~=260 then d"profile"end
D(ctx.endpoint,1,240,"endpoint")if not ao[ctx.cluster]then d"cluster"end
end
local function aS(a)
if type(a)~="string"then d"bytes"end
local C,at=u8(a,1)local aa=C&3
if aa>1 or(C&224)~=0 then d("frame_control",1)end
local r
if(C&4)~=0 then r,at=U(a,at)end
local o,q
o,at=u8(a,at)q,at=u8(a,at)return{frame_type=aa,manufacturer_code=r,sequence=o,command=q,server_to_client=(C&8)~=0,disable_default_response=(C&16)~=0,payload_offset=at}
end
local function L(h,aC,aE)
local aI=(aE or aC>=64522 and aC<=64524)and aM or nil
if h.manufacturer_code~=aI then d"manufacturer"end
end
local function T(ctx,h,a)
local at=h.payload_offset
if at>#a then d("empty_attributes",at)end
local f={kind="attributes",values={},records={}}while at<=#a do
local id,G,u
id,at=U(a,at)local s=ao[ctx.cluster][id]if not s or h.command==138 and aA[ctx.cluster]~=id then d("attribute",at-2)end
if not K(s.scope,ctx.endpoint)then d"endpoint"end
if h.command==1 then G,at=u8(a,at)end
local ax={id=id,name=s.name,status=G}if G==nil or G==0 then
u,at=u8(a,at)if u~=s.type then d("attribute_type",at-1)end
local b
if s.name=="zones"then b,at=W(a,at)elseif s.name=="childEndpointList"then b,at=ag(a,at)elseif s.name=="absenceTimeoutBounds"then b,at=al(a,at)elseif u==65 then
local m
m,at=u8(a,at)if m~=40 then d("mask_length",at-1)end
ai(a,at,m)b,at=E(a:sub(at,at+m-1)),at+m
else b,at=az(a,at,u)end
ax.type,ax.value=u,b
f.values[s.name]=b
end
f.records[#f.records+1]=ax
end
return f
end
local function ae(a,at)
local aq,u,l
aq,at=U(a,at)u,at=u8(a,at)l,at=U(a,at)if aq~=0 or u~=76 then d"target_event"end
local f,N={kind="targets",targets={},declared_count=l,partial=false},0
for _=1,l do
if at+1>#a then f.partial=true;break end
local p
p,at=U(a,at)if p<3 then d("target_fields",at-2)end
local t={}for _=1,p do
if at>#a then break end
local ft=a:byte(at)local Z=aP[ft]if not Z then d("unsupported_target_type",at)end
if at+Z>#a then break end
local b
b,at=az(a,at+1,ft)t[#t+1]=b
end
if #t>=3 then
f.targets[#f.targets+1]={id=t[1],x=t[2],y=t[3],zone=t[9]}end
if #t<p then f.partial=true;break end
N=N+1
end
if N<l then f.partial=true end
if not f.partial and at<=#a then d("target_trailing",at)end
return f
end
local function av(ctx,a,at)
if ctx.cluster==64524 then
if ctx.endpoint~=1 then d"endpoint"end
return ae(a,at)end
if ctx.cluster~=64523 or not K("presence",ctx.endpoint)then d"event_route"end
local aq,aW=U(a,at)local m=#a-aW+1
if aq~=0 or m<1 or m>2 then d"movement_event"end
local P=a:byte(#a)local ah=aK[P+1]if not ah then d"movement_value"end
return{kind="movement",movement=ah,raw_value=P,tag=m==2 and a:byte(aW)or nil,action=ctx.endpoint==1 and ah or ah .."_"..ctx.endpoint,evidence=(P==0 or P==1 or P==6 or P==7)and"captured"or"upstream_matter_enum"}
end
local Q={[4]=5,[6]=7,[8]=9}
local function aG(ctx,a)
J(ctx)local h=aS(a)if not h.server_to_client then d"direction"end
local aE=h.frame_type==0 and(h.command==138 or h.command==139)L(h,ctx.cluster,aE)local f
if h.frame_type==0 and(h.command==1 or h.command==10 or h.command==138)then
if h.command==138 and not aA[ctx.cluster]then d"sync_cluster"end
f=T(ctx,h,a)elseif h.frame_type==0 and h.command==139 then f=av(ctx,a,h.payload_offset)elseif h.frame_type==1 and ctx.cluster==64522
and(h.command==5 or h.command==7 or h.command==9)then
if ctx.endpoint~=1 then d"endpoint"end
if #a~=h.payload_offset then d("status_length",h.payload_offset)end
local G=a:byte(h.payload_offset)f={kind="zone_response",status=G,accepted=G==0}else d"unsupported_carrier"end
f.header,f.endpoint,f.cluster=h,ctx.endpoint,ctx.cluster
f.peer,f.profile=ctx.peer,ctx.profile
f.carrier=aE and"manufacturer_global_raw"or"native_zcl"return f
end
local function tx(ctx,o,q,payload,X)
J(ctx)D(o,0,255,"sequence")local r=ctx.cluster>=64522 and ctx.cluster<=64524
local C=(X and 1 or 0)+(r and 4 or 0)local a=string.char(C)..(r and pack16(aM)or"")..string.char(o,q)..payload
return{zcl=a,peer=ctx.peer,endpoint=ctx.endpoint,profile=ctx.profile,cluster=ctx.cluster,manufacturer_code=r and aM or nil,sequence=o,command=q,response_command=Q[q]}
end
local function af(ctx,q,b,o)
J(ctx)if ctx.endpoint~=1 then d"endpoint"end
local payload
if ctx.cluster==64522 and(q==4 or q==6)then payload=I(b)elseif ctx.cluster==64522 and q==8 then
payload=string.char(D(b,1,8,"zone_id"))elseif ctx.cluster==64522 and q==3 then
if b~=nil then d"empty_command"end
payload=""elseif ctx.cluster==64524 and q==0 then
if b~=180 then d"subscription_timeout_pending"end
payload=pack16(b)else d"command"end
return tx(ctx,o,q,payload,true)
end
M.from_hex,M.to_hex=z(aw),z(aH)M.decode_rx=z(aG)M.encode_mask,M.decode_mask=z(mask_encode),z(E)M.encode_zone_struct=z(I)
M.decode_zone_struct=z(function(a)
if type(a)~="string"then d"bytes"end
local b,at=V(a,1)if at~=#a+1 then d("trailing",at)end
return b
end)
M.decode_zone_array=z(function(a)
if type(a)~="string"then d"bytes"end
local b,at=W(a,1)if at~=#a+1 then d("trailing",at)end
return b
end)
M.encode_zone_array=z(function(ac)
local l,ab=ap(ac,"zones"),{}D(l,0,65535,"array_count")for i=1,l do ab[i]=I(ac[i])end
return"\76"..pack16(l)..table.concat(ab)
end)
M.mask_to_cells=z(function(a)
E(a)local R={}for ay=0,19 do
R[ay+1]={}for au=0,15 do
local as=a:byte(ay*2+math.floor(au/8)+1)R[ay+1][au+1]=(as&(1<<(7-au%8)))~=0
end
end
return R
end)
M.cells_to_mask=z(function(R)
if ap(R,"mask_rows")~=20 then d"mask_rows"end
local ab={}for ay=1,20 do
if ap(R[ay],"mask_columns")~=16 then d"mask_columns"end
for aD=1,16,8 do
local as=0
for au=aD,aD+7 do
if type(R[ay][au])~="boolean"then d"mask_boolean"end
if R[ay][au]then as=as|(1<<(7-(au-aD)))end
end
ab[#ab+1]=string.char(as)end
end
return table.concat(ab)
end)
M.encode_command=z(af)
M.encode_read=z(function(ctx,aV,o)
J(ctx)local l,ab=ap(aV,"attribute_ids"),{}if l==0 then d"attribute_ids"end
for i,id in ipairs(aV)do
local s=ao[ctx.cluster][id]if not s or not K(s.scope,ctx.endpoint)then d"attribute_route"end
ab[i]=pack16(id)end
local f=tx(ctx,o,0,table.concat(ab),false)f.response_command=1
return f
end)
M.encode_write=z(function(ctx,id,b,o)
J(ctx)local s=ao[ctx.cluster][id]if not s or not s.writable then d"readonly_attribute"end
if not K(s.scope,ctx.endpoint)then d"endpoint"end
local payload
if s.type==65 then payload="\40"..mask_encode(b)else
if s.type==16 and type(b)=="boolean"then b=b and 1 or 0 end
D(b,0,s.maximum,"attribute_value")payload=s.type==33 and pack16(b)or string.char(b)end
local f=tx(ctx,o,2,pack16(id)..string.char(s.type)..payload,false)f.response_command=4
return f
end)
M.zone_outcome=z(function(B,w)
if type(B)~="table"or B.kind~="zone_response"or type(w)~="table"or type(B.header)~="table"or not Q[w.command]or B.header.command~=Q[w.command]or B.header.sequence~=w.sequence or B.peer~=w.peer
or B.endpoint~=w.endpoint or B.cluster~=w.cluster
or B.profile~=w.profile or B.header.manufacturer_code~=aM then d"response_mismatch"end
if B.status==0 then return"accepted"end
return w.command==6 and"append"or"rejected"
end)
M.illuminance_lux=z(function(P)
D(P,0,65535)if P==65535 then d"invalid_illuminance"end
return P==0 and 0 or 10 ^((P-1)/10000)
end)
return M
