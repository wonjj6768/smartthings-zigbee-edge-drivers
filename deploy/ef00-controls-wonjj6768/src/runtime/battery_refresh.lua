local c,i,b,f,g,e,d="function",require"st.capabilities",{},24*60*60,"__battery_refresh_last_report_at","__battery_refresh_last_request_at","__battery_refresh_timer"
local j
local h
local function x()
return os.time()
end
local function l(a)
local p=a:get_field(d)if p~=nil and type(p.cancel)==c then
pcall(function()
a.thread:cancel_timer(p)
end)
end
a:set_field(d,nil,{persist=false})
end
function b.set_requester(v,w)
j=v
h=w
end
local function k(a)
if type(j)~=c then
return false
end
if type(h)==c then
return h(a)==true
end
return true
end
function b.has_battery(a)
if type(a)~="table"then
return false
end
if type(a.supports_capability_by_id)==c and a:supports_capability_by_id(i.battery.ID,"main")then
return true
end
local r=a.profile and a.profile.components or nil
if type(r)~="table"then
return false
end
for m,_ in pairs(r)do
if type(m)=="string"and type(a.supports_capability_by_id)==c
and a:supports_capability_by_id(i.battery.ID,m)then
return true
end
end
return false
end
function b.note_report(a)
if type(a)=="table"and type(a.set_field)==c then
a:set_field(g,x(),{persist=true})end
end
function b.should_request(a)
if not k(a)or not b.has_battery(a)then
return false
end
local u,q=x(),a:get_field(g)if type(q)=="number"and u-q<f then
return false
end
local n=a:get_field(e)if type(n)=="number"and u-n<f then
return false
end
return true
end
function b.request_if_due(a)
if not b.should_request(a)then
return false
end
a:set_field(e,x(),{persist=true})return j(a)
end
function b.schedule_after_button(a)
if type(a)~="table"or a.thread==nil or type(a.thread.call_with_delay)~=c then
return false
end
if not b.should_request(a)then
return false
end
a:set_field(e,x(),{persist=true})
a.thread:call_with_delay(1,function()
if k(a)and b.has_battery(a)then
j(a)end
end,"battery read after button")
return true
end
function b.maybe_schedule_after_event(a,o)
local t,s=o and o.capability and o.capability.ID or nil,o and o.attribute and o.attribute.NAME or nil

if t==i.button.ID and s=="button"then
return b.schedule_after_button(a)end
return false
end
function b.start_daily(a)
if type(a)~="table"or a.thread==nil or type(a.thread.call_on_schedule)~=c then
return false
end
if not b.has_battery(a)or not k(a)then
l(a)return false
end
l(a)
local p=a.thread:call_on_schedule(f,function()
b.request_if_due(a)
end,"battery voltage daily read")
a:set_field(d,p,{persist=false})return p~=nil
end
return b
