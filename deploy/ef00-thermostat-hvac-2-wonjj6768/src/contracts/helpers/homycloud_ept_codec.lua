local c,p={},{"auto","cool","heat","dryair","fanonly"}local j,l={[4]=p,[5]={"low","medium","high","auto"},[103]={"full","low","off"},[104]={"always_on","10s","30s","1min","5min","10min","30min"},[106]={"low","medium","high"},[107]={"ac","fresh_air","floor"},[111]={"AC","HE","AH","NF","AN","NH","AL"}},{[1]=true,[101]=true,[102]=true,[105]=true,[108]=true}
function c.decode(d,h,a)
if type(a)~="string"then return nil end
if d==210 then
if(h==4 and #a==1)or(h==2 and #a==4)or(h==5 and(#a==1 or #a==2 or #a==4))then
if string.unpack(">I"..#a,a)==1 then return"screen_wake"end
end
return nil
end
if j[d]then
if h~=4 or #a~=1 then return nil end
return j[d][a:byte()+1]end
if l[d]then
if h~=1 or(a~="\0"and a~="\1")then return nil end
local q=a=="\1"if d==108 then return q and"heat"or"off"end
if d==102 then return q and"ON"or"OFF"end
return q
end
if(d==2 or d==3 or d==109)and h==2 and #a==4 then
local e=string.unpack(">i4",a)if d==3 then
if e>=-4600 and e<=100000 then return e/10 end
elseif e>=160 and e<=320 and e%5==0 then
return e/10
end
end
end
function c.encode(d,b)
if j[d]then
for n,o in ipairs(j[d])do
if o==b then return n-1 end
end
elseif d==2 or d==109 then
if type(b)=="number"and b>=16 and b<=32 and b%0.5==0 then
return math.floor(b*10)end
elseif d==102 then
if b=="ON"or b=="OFF"then return b=="ON"end
elseif d==108 then
if b=="heat"or b=="off"then return b=="heat"end
elseif d==1 or d==101 or d==105 then
if type(b)=="boolean"then return b end
end
return nil
end
function c.observed_mode(g,f)
if g==false then return"off"end
if g==true and c.encode(4,f)~=nil then return f end
end
function c.mode_writes(_,f,k)
local i=k and k.component_id
if i=="floor"then
local m=c.encode(108,f)if m==nil then return nil end
return{dp=108,datatype=1,command_id=0,transaction=256,value=m}end
if i~="ac"then return nil end
local g={dp=1,datatype=1,command_id=0,transaction=256,value=f~="off"}if f=="off"then return g end
local e=c.encode(4,f)if e==nil then return nil end
return{g,{dp=4,datatype=4,transaction=256,value=e}}
end
return c
