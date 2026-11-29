local g,j,l="table","function","number"
local function q(E)
local A,G,u,F=require"capabilities.events.all",require"st.zigbee.data_types",require"st.zigbee.constants",require"st.utils.safe_xy_to_hsv"
local function o(d,z)
if type(d)~=g then
d={}end
if type(z)~=g then
return d
end
for D,a in pairs(z)do
d[D]=a
end
return d
end
local function e(d,n)
if type(d)~=g or type(n)~=g then
return d
end
for D,a in pairs(n)do
if d[D]==nil then
d[D]=a
end
end
return d
end
local function k(c,w)
local b={}if type(c)=="string"then
b.name=c
else
o(b,c)end
o(b,w)return b
end
local function v(C)
return{
from=function(a)
if type(a)==g then
if C==1 then
if type(a.is_alarm1_set)==j and a:is_alarm1_set()then
return true
end
if type(a.is_alarm2_set)==j and a:is_alarm2_set()then
return true
end
elseif C==4 and type(a.is_tamper_set)==j then
return a:is_tamper_set()elseif a.value~=nil then
a=a.value
else
return a
end
end
if type(a)~=l then
return a
end
return(a&C)~=0
end
}
end
local function f(x)
local h=x and x.body and x.body.zcl_body and x.body.zcl_body.zone_status or nil
if h==nil then
return nil
end
return{raw_value=h.value or h,typed_value=h}
end
local function i(t,s,r)
return{minimum_interval=t,maximum_interval=s,reportable_change=r,read_on_configure=true}
end
local function m(...)
local y={}for _,n in ipairs{...}do
e(y,n)end
return y
end
E.occupancy=function(c,w)
local b=k(c,w)local B,p=b.ias_zone==true,b.configure_reporting

b.ias_zone=nil
b.configure_reporting=nil
if B then
e(b,m({name="occupancy",emit=A.occupancy(),converter=v(1),ias_configure_method=u.IAS_ZONE_CONFIGURE_TYPE.AUTO_ENROLL_RESPONSE,command_id=0,command_extractor=f},i(30,300,nil)))return E.ias_zone(b)end
if p==false then
e(b,{emit=A.occupancy(),
converter={from=function(a)return a==true or(type(a)==l and(a&1)~=0)end},
read_on_configure=true})return E.occupancy_sensing(b)end
e(b,m({emit=A.occupancy(),
converter={from=function(a)return a==true or(type(a)==l and(a&1)~=0)end}
},i(0,300,nil)))return E.occupancy_sensing(b)
end
end
return q
