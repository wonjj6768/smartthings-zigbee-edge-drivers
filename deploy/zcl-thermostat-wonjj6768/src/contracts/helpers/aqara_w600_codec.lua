local M={}M.presets={"home","away","sleep","vacation","wind_down"}M.preset_ids={home=1,away=2,sleep=3,vacation=5,wind_down=6}M.preset_names={[1]="home",[2]="away",[3]="sleep",[5]="vacation",[6]="wind_down",[255]="none"}
function M.preset_id(value)return M.preset_ids[value]end
function M.preset_name(value)return M.preset_names[value]end
M.days={"sunday","monday","tuesday","wednesday","thursday","friday","saturday"}M.external_ieee=string.char(0,21,141,0,1,157,27,152)M.channels={temperature={slot=20,marker=string.char(0,1,0,85),descriptor=string.char(21,10,1,0,0,1,6,230,184,169,229,186,166,0,0,0,0,0,1,1,7,101)},availability={slot=23,marker=string.char(8,0,7,253),descriptor=string.char(21,10,1,9,232,174,190,229,164,135,229,156,168,0,0,0,0,0,1,1,3,101)}}
function M.number(value,R,Q,N)
if type(value)~="number"or value~=value or value<R or value>Q then return end
if N and math.abs(value/N-math.floor(value/N+0.5))>0.000001 then return end
return value
end
function M.heartbeat(value)
if type(value)~="string"then return end
local h,f={},1
while f+1<=#value do
local Z,l=value:byte(f,f+1)f=f+2
local k,size
if l==16 or l==32 or l==48 then k,size="B",1
elseif l==40 then k,size="b",1
elseif l==33 then k,size="<I2",2
elseif l==41 then k,size="<i2",2
elseif l==35 then k,size="<I4",4
elseif l==43 then k,size="<i4",4
elseif l==65 or l==66 then
if f>#value then break end
size=value:byte(f)f=f+1
if f+size-1>#value then break end
h[Z]=value:sub(f,f+size-1)else break end
if k then
if f+size-1>#value then break end
h[Z]=string.unpack(k,value,f)end
f=f+size
end
return h
end
function M.heartbeat_alerts(value)
if type(value)~="string"or #value<8 then return end
local y=value:byte(5)if y==0 then return false,false end
if y==13 or y==14 then return false,true end
if y==16 then return true,nil end
end
function M.decode_presets(value)
if type(value)~="string"or #value<1 then return end
local h={}for j=0,value:byte(1)-1 do
local D=2+j*5
if D+4>#value then break end
local name=M.preset_names[value:byte(D)]if name and name~="none"then h[name]=string.unpack("<I2",value,D+3)end
end
return next(h)and h or nil
end
function M.encode_presets(V)
local h={string.char(5)}for _,name in ipairs(M.presets)do
local value=V[name]if not M.number(value,500,3000,50)then return nil,"Read all five preset temperatures first"end
h[#h+1]=string.pack("<BBBI2",M.preset_ids[name],0,0,value)end
return table.concat(h)
end
function M.parse_day(value)
if type(value)~="string"then return nil,"Schedule must be text"end
local p=value:gsub("%s","")if p==""then return{},""end
if p:sub(-1)==","or p:sub(1,1)==","or p:find(",,",1,true)then
return nil,"Empty schedule entry"end
local g,T={},{}for Y in p:gmatch"[^,]+"do
local C,minute,t=Y:match"^(%d%d?):(%d%d)/(.+)$"C,minute=tonumber(C),tonumber(minute)t=t and t:lower():gsub("%-+","_")or nil
if not C or C>23 or not minute or minute>59 or not M.preset_ids[t]then
return nil,"Use HH:MM/home, away, sleep, vacation or wind_down"end
local O=C*60+minute
if T[O]then return nil,"Duplicate schedule time"end
T[O]=true
g[#g+1]={minutes=O,preset=t}end
table.sort(g,function(a,b)return a.minutes<b.minutes end)
local i={}for _,n in ipairs(g)do
i[#i+1]=string.format("%02d:%02d/%s",math.floor(n.minutes/60),n.minutes%60,n.preset)end
return g,table.concat(i,", ")
end
function M.week(X)
local g,i={},{}for j,S in ipairs(M.days)do
local u,text=M.parse_day(X[S]or"")if not u then return nil,S..": "..text end
i[S]=text
for _,z in ipairs(u)do
g[#g+1]={mask=1<<(j-1),minutes=z.minutes,preset=M.preset_ids[z.preset]}end
end
if #g>255 then return nil,"Weekly schedule has more than 255 records"end
return g,i
end
local A={}for j=0,255 do
local value=j
for _=1,8 do value=((value&1)==1)and((value>>1)~0xedb88320)or(value>>1)end
A[j]=value
end
function M.crc32(value)
local P=0xffffffff
for j=1,#value do P=A[(P~value:byte(j))&255]~(P>>8)end
return(P~0xffffffff)&0xffffffff
end
function M.image(g)
if #g>255 then return nil,"Weekly schedule has more than 255 records"end
local G={"SCH2",string.char(#g)}for _,n in ipairs(g)do
G[#G+1]=string.pack("<BI2BB",n.mask,n.minutes,1,n.preset)..string.rep("\0",7)end
local sch2=table.concat(G)local sub=string.pack("<I4I4",335,#sch2+21)..string.rep("\0",14)..string.char(1,4,1)..string.rep("\0",9)..string.char(4)..sch2
sub=sub:sub(1,10)..string.pack("<I4",M.crc32(sub))..sub:sub(15)local size,name=56+6+#sub,"ROUTERX-ENCRYPTEDO00"
local r=string.pack("<I4I2I2I2I2I2I4I2",200208670,256,56,0,4447,5120,256,2)..name ..string.rep("\0",32-#name)..string.pack("<I4",size)return r..string.pack("<I2I4",61446,#sub)..sub
end
function M.ieee(value)
if type(value)~="string"then return end
value=value:gsub("^0[xX]",""):gsub(":","")if #value~=16 or value:find"[^%x]"then return end
return(value:gsub("..",function(ab)return string.char(tonumber(ab,16))end))
end
function M.sensor_payload(q,B,payload)
local r,U=string.char(170,113,#payload+3,68,q),0
for j=1,#r do U=U+r:byte(j)end
return r..string.char((512-U)&255,B,65,#payload)..payload
end
function M.binding(q,m,device_ieee,J,K)
local spec=M.channels[m]local aa=string.pack(">I4B",J,spec.slot)..device_ieee
..(K and string.rep("\0",12)or(M.external_ieee ..spec.marker..spec.descriptor))return M.sensor_payload(q,K and 4 or 2,aa)
end
function M.sample(q,m,E)
local value=m=="temperature"and string.pack(">f",E)or string.pack(">I4",1)return M.sensor_payload(q,5,M.external_ieee ..M.channels[m].marker..value)
end
function M.request_channel(value)
if type(value)~="string"or #value~=21 then return end
local a,b,c,d,_,_,B,l,H=value:byte(1,9)if a~=170 or b~=113 or c~=15 or d~=132 or B~=6 or l~=65
or(H~=12 and H~=15)or value:sub(10,17)~=M.external_ieee then return end
local v=0
for j=1,6 do v=v+value:byte(j)end
if v%256~=0 then return end
for m,spec in pairs(M.channels)do if value:sub(18)==spec.marker then return m end end
end
return M
