local M,t={},{["09B9"]={on=true,off=true,on_double=true,off_double=true,brightness_move_up=true,brightness_move_down=true,brightness_stop=true},["09BA"]={on=true,off=true,on_double=true,off_double=true,brightness_move_to_level=true}}
function M.integer(v,V,T)
return type(v)=="number"and v==v and v%1==0 and v>=V and v<=T
end
function M.identity(u,S)
return u=="IKEA of Sweden"and t[S]~=nil
end
function M.identify_payload(x)
if M.integer(x,1,30)then return string.pack("<I2",x)end
end
local function d(a,N,m)
return #a==N or m and #a==N+2
end
local function I(o,id,p)
if o==6 then
local P=({[0]="off",[1]="on",[2]="toggle",[64]="off"})[id]if P and #p==(id==64 and 2 or 0)then return{action=P}end
elseif o==8 then
local h=id<4
if(id==0 or id==4)and d(p,3,h)then
return{action="brightness_move_to_level",level=p:byte(1),transition=string.unpack("<I2",p,2)/10}elseif(id==1 or id==5)and d(p,2,h)and p:byte(1)<=1 then
return{action=p:byte(1)==1 and"brightness_move_down"or"brightness_move_up",rate=p:byte(2)}elseif(id==2 or id==6)and d(p,4,h)and p:byte(1)<=1 then
return{action=p:byte(1)==1 and"brightness_step_down"or"brightness_step_up",step=p:byte(2),transition=string.unpack("<I2",p,3)/10}elseif(id==3 or id==7)and d(p,0,h)then
return{action="brightness_stop"}end
elseif o==5 and id==7 and #p==4 then
local H,R=string.unpack("<I2I2",p)return{action=H==257 and"off_double"or"on_double",scene_value=H,scene_value_two=R}end
end
local w={[16]=1,[24]=1,[25]=2,[27]=4,[32]=1,[33]=2,[35]=4,[40]=1,[41]=2,[43]=4,[48]=1,[49]=2,[57]=4}
local function z(a,J)
local i,f=1,{}while i<=#a do
if i+1>#a then return nil,"truncated attribute id"end
local L=string.unpack("<I2",a,i);i=i+2
local y=true
if J then
if i>#a then return nil,"missing read status"end
y=a:byte(i)==0;i=i+1
end
if y then
if i>#a then return nil,"missing attribute datatype"end
local E=a:byte(i);i=i+1
local D=w[E]if not D or i+D-1>#a then return nil,"unsupported or truncated attribute"end
local G=a:byte(i)if E==32 then
if L==33 and G<=200 then f[#f+1]={kind="battery",value=G/2}end
if L==32 and G<255 then f[#f+1]={kind="voltage",value=G/10}end
end
i=i+D
end
end
return f
end
function M.decode(e,s)
if not M.identity(e.manufacturer,e.model)or e.peer~=e.expected_peer
or e.endpoint~=1 or e.profile~=260 then return nil,"identity/peer/endpoint/profile"end
if type(s)~="string"or #s<3 then return nil,"short ZCL header"end
local A,W,id=s:byte(1,3)if A&228~=0 then return nil,"manufacturer/reserved frame bits"end
local l,r,p=A&3,(A>>3)&1,s:sub(4)
if l==1 and r==0 then
local b=I(e.cluster,id,p)if not b then return nil,"unsupported command/payload"end
b.kind,b.sequence,b.endpoint="action",W,1
b.declared=t[e.model][b.action]==true
if e.cluster~=5 and M.integer(e.group,1,65527)then b.group=e.group end
return{b}elseif l==0 and r==1 and e.cluster==1 and(id==10 or id==1)then
return z(p,id==1)end
return nil,"unhandled frame"
end
function M.accept(n,b,Q)
if b.kind~="action"then return true end
local c,C,expiry={},nil,math.huge
for _,g in ipairs(n.transactions or{})do
if g[1]==b.sequence and g[2]>Q then return false end
if g[2]>Q then
c[#c+1]=g
if g[2]<expiry then C,expiry=#c,g[2]end
end
end
if #c>4 then table.remove(c,C)end
c[#c+1]={b.sequence,Q+10}n.transactions=c
return true
end
function M.knob_delta(n,b)
if b.action~="brightness_move_to_level"or not M.integer(b.level,0,254)then return nil end
local q,k=math.floor(b.level*100/254+0.5),n.level_percent
n.level_percent=q
if k~=nil and q~=k then return q-k end
end
M.commands={{6,0},{6,1},{6,2},{6,64},{8,0},{8,1},{8,2},{8,3},{8,4},{8,5},{8,6},{8,7},{5,7}}return M
