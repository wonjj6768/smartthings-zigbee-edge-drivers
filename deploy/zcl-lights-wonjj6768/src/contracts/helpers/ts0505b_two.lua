local V,F,A,S,M,I,g,o=require"protocol.zcl",require"st.zigbee.data_types",require"st.zigbee.cluster_base",require"log",{},1,768,"ts0505b_two_"
local function i(n)return math.floor(n+0.5)end
local function p(v,X,W)
return type(v)=="number"and v>=X and v<=W
end
local function j(v,X,W)
return p(v,X,W)and v%1==0
end
local function m(b,d,G)
return V.read_attribute(b,d,G,I)
end
local function e(b,key,c)
b:set_field(o..key,c,{persist=false})
end
function M.configure(_,b)
for _,id in ipairs{16394,16395,16396}do m(b,g,id)end
e(b,"color_capabilities",29)m(b,8,15)
end
local function C(b,f,d,attr,H)
if not f or f.endpoint~=I or f.mfg_code~=nil then return false end
local Q=f.zb_rx
if not Q then return false end
local a,h,B=Q.address_header,Q.body.zcl_header,b:get_short_address()
if type(B)=="string"then B=tonumber(B,16)end
if not B or a.src_addr.value~=B or a.profile.value~=260
or a.cluster.value~=d or a.src_endpoint.value~=I or a.dest_endpoint.value~=I
or(h.frame_ctrl.value~=8 and h.frame_ctrl.value~=24)or(h.cmd.value~=10 and h.cmd.value~=1)then return false end
for _,r in ipairs(Q.body.zcl_body.attr_records or{})do
if r.attr_id.value==attr and r.data~=nil and r.data==f.typed_value then
return r.data_type~=nil and r.data_type.value==H
and(h.cmd.value==10 or(r.status~=nil and r.status.value==0))end
end
return false
end
local u={[6]={[0]=16},[8]={[0]=32,[61440]=33,[15]=24},[g]={[0]=32,[1]=32,[7]=33,[8]=48}}
function M.receive(v,b,f,s)
local d,attr=s.cluster_id,s.attribute_id
local O=u[d]and u[d][attr]if not O or not C(b,f,d,attr,O)then return end
if type(v)=="table"then v=v.value end
if d==6 then
if v==0 or v==false then return false end
if v==1 or v==true then return true end
elseif d==8 then
if attr==15 and j(v,0,255)then
e(b,"options",v)return(v&2)~=0 and"on"or"off"elseif attr==0 and j(v,0,254)then
e(b,"level",v)return i(v*100/254)elseif attr==61440 and j(v,0,1000)then
e(b,"level",i(v*255/1000))return i(v/10)end
elseif attr==8 then
e(b,"mode",j(v,0,2)and v or nil)return nil
elseif attr==7 and j(v,153,500)then
e(b,"mired",v)return i(1000000/v)elseif(attr==0 or attr==1)and j(v,0,254)then
e(b,attr==0 and"hue"or"saturation",v)return i(v*100/254)end
end
local E,t={blink=0,breathe=1,okay=2,channel_change=11,finish_effect=254,stop_effect=255},{initial=0,previous=1,customized=2}
local function z(b,P)
if P~=2 then return string.char(0,P)..string.rep("\0",10)end
local x,w,R,U,ct=b:get_field(o.."level"),b:get_field(o.."mode"),b:get_field(o.."hue"),b:get_field(o.."saturation"),b:get_field(o.."mired")if x and w==0 and R and U then
local v=math.max(10,math.min(1000,i(x/254*1000)))return string.pack(">BBI2I2I2I2I2",0,2,i(R*360/254),i(U*100/254)*10,v,0,0)elseif x and w==2 and ct then
local v=math.max(10,math.min(1000,i(x/254*1000)))return string.pack(">BBI2I2I2I2I2",0,2,0,0,0,v,i((500-ct)/347*1000))end
if not x then m(b,8,0)end
m(b,g,8)for _,attr in ipairs{0,1,7}do m(b,g,attr)end
S.info"TS0505B_2 customized startup withheld until HS or CT and level are reported"
end
local function D(b,c)
if c~="on"and c~="off"then return false end
local T=b:get_field(o.."options")if T==nil then
m(b,8,15)S.info"TS0505B_2 requires observed Level Options before write"return false
end
local ac=(T&253)|(c=="on"and 2 or 0)local J=A.write_attribute(b,F.ClusterId(8),F.AttributeId(15),F.Bitmap8(ac)):to_endpoint(I)if b:send(J)==false then return false end
e(b,"options",nil)m(b,8,15)return true
end
local function L(b,l,c,N)
if l=="switch"and type(c)=="boolean"then
return 6,c and 1 or 0,""elseif l=="brightness"and p(c,0,100)and j(N,0,65535)then
return 8,4,string.pack("<BI2BB",i(c*254/100),N,0,0)elseif l=="color_temperature"and j(c,2000,6536)then
return g,10,string.pack("<I2I2BB",i(1000000/c),0,0,0)elseif l=="color_hue"and p(c,0,100)then
return g,0,string.pack("<BBI2BB",i(c*254/100),0,0,0,0)elseif l=="color_saturation"and p(c,0,100)then
return g,3,string.pack("<BI2BB",i(c*254/100),0,0,0)elseif l=="color"and type(c)=="table"and p(c.hue,0,100)and p(c.saturation,0,100)then
return g,6,string.pack("<BBI2BB",i(c.hue*254/100),i(c.saturation*254/100),0,0,0)elseif l=="ts0505b_two_effect"then
if E[c]then return 3,64,string.char(E[c],0)end
if c=="colorloop"then return g,1,string.char(1,17,0,0)end
if c=="stop_colorloop"then return g,1,string.char(0,1,0,0)end
elseif l=="ts0505b_two_do_not_disturb"and(c=="enabled"or c=="disabled")then
return g,250,string.char(c=="enabled"and 1 or 0)elseif l=="ts0505b_two_color_power_on_behavior"and t[c]then
return g,249,z(b,t[c])end
end
function M.send(b,s,c,f)
if f.endpoint~=I or(f.component_id and f.component_id~="main")then return false end
local l=s.name
if l=="ts0505b_two_dim_to_warm"then return D(b,c)end
local d,y,K=L(b,l,c,f.transition_time or 0)if not K or V.send_raw_cluster_command(b,d,y,K,I)==false then return false end
if d==6 then
m(b,6,0)elseif d==8 then
e(b,"level",nil)m(b,8,0)elseif d==g and y==1 then
e(b,"hue",nil)e(b,"mode",nil)if c=="stop_colorloop"then
b.thread:call_with_delay(0.1,function()
m(b,g,0)m(b,g,8)
end,"TS0505B_2 colorloop stopped")
end
elseif d==g and y<240 then
e(b,"mode",nil)if y==0 or y==6 then e(b,"hue",nil)end
if y==3 or y==6 then e(b,"saturation",nil)end
if y==10 then e(b,"mired",nil)end
m(b,g,8)end
return true
end
return M
