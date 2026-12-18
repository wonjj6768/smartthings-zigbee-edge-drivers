local M={}
function M.scalar(d)
if type(d)=="table"and d.value~=nil then return d.value end
return d
end
function M.integer(d,o,C)
d=M.scalar(d)if type(d)~="number"or d~=d or d%1~=0 or
d<o or d>C then return nil end
return d
end
function M.boolean(d)
d=M.scalar(d)if d==true or d==1 then return true end
if d==false or d==0 then return false end
end
function M.enum_from(d,D)
d=M.scalar(d)for R,T in pairs(D)do
if T==d then return R end
end
end
function M.enum_to(d,D)
if type(d)=="string"then return D[d]end
end
function M.half_seconds(d,o,C)
if type(d)~="number"or d~=d or d<o or d>C or
(d*2)%1~=0 then return nil end
return math.floor(d*2)
end
function M.firmware_at_least(d,o)
if type(d)~="string"then return false end
local a,b,c=d:match"^(%d+)%.(%d+)%.(%d+)$"if not a then return false end
local E={tonumber(a),tonumber(b),tonumber(c)}for i=1,3 do
if E[i]~=o[i]then return E[i]>o[i]end
end
return true
end
function M.inching(d,w)
if type(d)~="table"or(w~=1 and w~=2)then return nil end
if d.control~="ENABLE"and d.control~="DISABLE"then return nil end
local I=d.mode or"ON"if I~="ON"and I~="OFF"then return nil end
local H=M.half_seconds(d.seconds,0.5,3599.5)if not H then return nil end
local O=(d.control=="ENABLE"and 128 or 0)|(I=="ON"and 1 or 0)local p,v={1,23,7,128,O,w-1,H&255,(H>>8)&255,0,0},0
for _,A in ipairs(p)do v=v~A end
p[11]=v
return string.char(table.unpack(p))
end
local function h(d,Q)
return type(d[Q])=="boolean"
end
function M.sequence(d,u)
if type(d)~="table"or not M.integer(u,1,4)or
not h(d,"enabled")or not h(d,"doublePress")or
not M.integer(d.outlet,1,2)or not M.integer(d.intervalMs,0,32767)or
type(d.steps)~="table"or #d.steps~=4 then return nil end
local p={1,9,1,(d.enabled and 128 or 0)|(u-1),d.outlet-1,(d.doublePress and 128 or 0)|((d.intervalMs>>8)&127),d.intervalMs&255}for i=1,4 do
local q=d.steps[i]if type(q)~="table"or not h(q,"enabled")or
not h(q,"relayOne")or not h(q,"relayTwo")then return nil end
p[7+i]=(q.enabled and 128 or 0)|(q.relayOne and 1 or 0)|(q.relayTwo and 2 or 0)end
return string.char(table.unpack(p))
end
function M.sequence_array_record(d,u)
local payload=M.sequence(d,u)if not payload then return nil end
return string.pack("<I2I1I1I2",34,72,32,#payload)..payload
end
function M.received_array(B)
if type(B)~="table"or type(B.elements)~="table"or
M.scalar(B.array_data_type)~=32 or
M.scalar(B.num_elements)~=#B.elements then return nil end
local g={}for i,m in ipairs(B.elements)do
if type(m)~="table"or m.ID~=32 then return nil end
local n=M.integer(m,0,255)if not n then return nil end
g[i]=n
end
return g
end
function M.sequence_reports(p)
if type(p)~="table"or p[1]~=1 then return nil end
local l=M.integer(p[3],1,4)if not l or #p~=3+8*l or p[2]~=1+8*l then return nil end
local L={}for i=0,l-1 do
local offset=4+i*8
local n=(p[offset]&127)+1
if n>4 or L[n]or p[offset+1]>1 then return nil end
local d={enabled=(p[offset]&128)~=0,outlet=p[offset+1]+1,doublePress=(p[offset+2]&128)~=0,intervalMs=((p[offset+2]&127)<<8)|p[offset+3],steps={}}for j=0,3 do
local A=p[offset+4+j]if(A&124)~=0 then return nil end
d.steps[j+1]={enabled=(A&128)~=0,relayOne=(A&1)~=0,relayTwo=(A&2)~=0}end
L[n]=d
end
return L
end
local function x(g,offset,f)
local k
if f==0 then k=0
elseif f>=8 and f<=15 then k=f-7
elseif f==16 or f==48 then k=1
elseif f>=24 and f<=31 then k=f-23
elseif f>=32 and f<=39 then k=f-31
elseif f>=40 and f<=47 then k=f-39
elseif f==49 or f==56 or f==232 or f==233 then k=2
elseif f==57 or f==224 or f==225 or f==226 or f==234 then k=4
elseif f==58 or f==240 then k=8
elseif f==241 then k=16
elseif f==65 or f==66 then
local s=g:byte(offset)if s==nil or s==255 then return nil end
k=s+1
elseif f==67 or f==68 then
if offset+1>#g then return nil end
local s=string.unpack("<I2",g,offset)if s==65535 then return nil end
k=s+2
else return nil end
if offset+k-1>#g then return nil end
if f==16 and g:byte(offset)>1 then return nil end
return offset+k
end
function M.raw_sequence_report(g)
if type(g)~="string"or #g<9 then return nil end
local P=g:byte(1)if(P&239)~=8 or g:byte(3)~=10 then return nil end
local offset,t,y=4,nil,{}while offset<=#g do
if offset+2>#g then return nil end
local r,f
r,f,offset=string.unpack("<I2B",g,offset)if y[r]then return nil end
y[r]=true
if r==34 then
if t or f~=72 or offset+2>#g then return nil end
local m,l
m,l,offset=string.unpack("<BI2",g,offset)if m~=32 or l<11 or l>35 or(l-3)%8~=0 or
offset+l-1>#g then return nil end
local N={g:byte(offset,offset+l-1)}t=M.sequence_reports(N)if not t then return nil end
offset=offset+l
else
offset=x(g,offset,f)if not offset then return nil end
end
end
if offset~=#g+1 then return nil end
return t
end
function M.summary(d)
local K={}for i,q in ipairs(d.steps)do
K[i]=string.format("%d:%s/%s/%s",i,q.enabled and"enabled"or"disabled",q.relayOne and"on"or"off",q.relayTwo and"on"or"off")end
return string.format("%s; trigger outlet %d; double press %s %d ms; %s",d.enabled and"enabled"or"disabled",d.outlet,d.doublePress and"enabled"or"disabled",d.intervalMs,table.concat(K,"; "))
end
return M
