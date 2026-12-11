local M={}M.power_behavior={on=0,previous=1,off=2,inverted=3}M.on_off={ON=1,OFF=0}M.child_lock={LOCK=1,UNLOCK=0}M.multi_click={enabled=2,disabled=1}M.actions={[0]="held",[1]="pushed",[2]="double",[255]="up"}
function M.action(a)
return M.actions[a]
end
function M.finite(v)
return type(v)=="number"and v==v and v>-math.huge and v<math.huge
end
function M.number(v,w,u,q)
if not M.finite(v)or(w and v<w)or(u and v>u)then return nil end
if q and v%1~=0 then return nil end
return v
end
function M.enum_from(v,l)
if type(v)=="boolean"then v=v and 1 or 0 end
for t,y in pairs(l)do if y==v then return t end end
end
function M.enum_to(v,l)
if type(v)=="string"then return l[v]end
end
function M.switch(v)
return M.enum_from(v,{on=1,off=0})
end
function M.power(v)
return M.number(v,-32767,32767,true)
end
function M.overload(v,r)
return M.number(v,100,r,false)
end
function M.outages(v)
v=M.number(v,nil,nil,true)if v then return v-1 end
end
local function o(e,f,b)
local d,signed
if b==16 or b==32 or b==48 then d=1
elseif b>=33 and b<=39 then d=b-31
elseif b>=40 and b<=47 then d,signed=b-39,true
elseif b==57 then
if f+3>#e then return nil end
return string.unpack("<f",e,f)elseif b==58 then
if f+7>#e then return nil end
return string.unpack("<d",e,f)elseif b>=8 and b<=15 then d=b-7
elseif b>=24 and b<=31 then d=b-23
elseif b==49 then d=2
elseif b==65 or b==66 then
local n=e:byte(f)if not n or n==255 or f+n>#e then return nil end
return e:sub(f+1,f+n),f+n+1
else return nil end
if f+d-1>#e then return nil end
if d>6 then
return false,f+d
end
local a=0
for i=d-1,0,-1 do a=a*256+e:byte(f+i)end
if signed and a>=2 ^(d*8-1)then a=a-2 ^(d*8)end
return a,f+d
end
function M.heartbeat(e)
if type(e)~="string"then return nil,"not octets"end
local p,f={},1
while f<=#e do
local m,b=e:byte(f,f+1)if not b then return nil,"truncated tag"end
local a,k=o(e,f+2,b)if a==nil or not k then return nil,"unknown or truncated type"end
if a~=false then p[m]=a end
f=k
end
return p
end
function M.telemetry(m,a)
if m==5 then return"outageCount",M.outages(a)elseif m==100 then return"switch",M.switch(a)elseif m==149 then return"energy",M.number(a,0)elseif m==151 then
a=M.number(a,0)if a then return"current",a*0.001 end
elseif m==152 then return"power",M.number(a)end
end
function M.accept_rx(g,c)
return c and c.profile==260 and c.cluster==g.cluster
and c.endpoint==g.endpoint
and(c.manufacturer==g.manufacturer
or(g.allow_unflagged_manufacturer==true and c.manufacturer==nil))and c.frame_type==0 and c.server_to_client==true
and(c.command==10 or c.command==1)and(c.status==nil or c.status==0)and(g.datatype==nil or g.datatype==c.datatype)
end
return M
