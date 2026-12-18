local c,k={},{[0]="absence",[1]="presence",[2]="sensor_close"}
local function j(a)
return type(a)=="number"and a==a and a>-math.huge and a<math.huge
end
function c.delay_to_value(a)
if not j(a)or a%1~=0 or a<0 or a>1800 then return nil end
return a
end
function c.distance_to_raw(a)
if not j(a)or a<0 or a>7 then return nil end
local d=math.floor(a/0.7+0.5)if math.abs(a/0.7-d)>1e-8 then return nil end
return string.rep("\1",d)..string.rep("\0",10-d)
end
function c.distance_from_raw(b)
if type(b)~="string"or #b~=10 then return nil end
local d,l=0,false
for i=1,10 do
local a=b:byte(i)if a==0 then
l=true
elseif a==1 and not l then
d=d+1
else
return nil
end
end
return d*7/10
end
function c.decode(m,f,b)
if type(b)~="string"then return nil end
if m==1 and f==4 and #b==1 then
return k[b:byte(1)]elseif m==106 and f==2 and #b==4 then
return c.delay_to_value(string.unpack(">I4",b))elseif m==117 and f==0 then
return c.distance_from_raw(b)end
return nil
end
function c.encode_delay(a)
local g=c.delay_to_value(a)if g==nil then return nil end
return string.pack(">I4",g)
end
function c.presence_flags(h)
if h=="absence"then return false,false end
if h=="presence"or h=="sensor_close"then return true,true end
return nil,nil
end
return c
