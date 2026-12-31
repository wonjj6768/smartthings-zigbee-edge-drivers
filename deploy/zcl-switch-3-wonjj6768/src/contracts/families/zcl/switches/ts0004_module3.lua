local F,S,E,H,J,A=require"base64",require"st.json",require"st.zigbee.data_types",require"contracts.helpers.family",require"capabilities.events.all",require"protocol.zcl"local B,L=H.definition_registry()local w,D,e,G,p,o,i,s,f=6,57344,{"main","switch2","switch3","switch4"},{main=1,switch2=2,switch3=3,switch4=4},"ts0004_module3_observed_inching","ts0004_module3_submitted_inching",{},{},{}

local function k(a,P,O)
return type(a)=="number"and a>=P and a<=O and a%1==0
end
for channel=1,#e do
i[channel]="inching_control_"..channel
s[channel]="inching_time_"..channel
f[i[channel]]=function(a)return a=="ENABLE"or a=="DISABLE"end
f[s[channel]]=function(a)return k(a,1,65535)end
end
local function h(c,M,N,Q,j)
return A.send_raw_cluster_command(c,M,N,Q,j,nil,nil,true)
end
local function r(a,c)
if type(a)~="string"or #a==0 or #a>16 or #a%4~=0
or a:find"[^A-Za-z0-9+/]"then return end
local n,l=F.decode(a),{}for U=1,#n,3 do
local v,g=string.unpack(">BI2",n,U)local channel=(v>>1)+1
if channel>#e or l[i[channel]]~=nil then return end
l[i[channel]]=v&1==1 and"ENABLE"or"DISABLE"l[s[channel]]=g
end
c:set_field(p,l)return S.encode(l)
end
local function y(c,_,a)
if type(a)~="string"then return false end
local V,z=pcall(S.decode,a)if not V or type(z)~="table"or next(z)==nil then return false end
local m,K={},c:get_field(o)or c:get_field(p)or{}for I,q in pairs(K)do m[I]=q end
for I,q in pairs(z)do
if not f[I]or not f[I](q)then return false end
m[I]=q
end
local n={}for channel=1,#e do
local T,g=m[i[channel]],m[s[channel]]if not f[i[channel]](T)or not f[s[channel]](g)then return false end
local v=((channel-1)<<1)|(T=="ENABLE"and 1 or 0)n[channel]=string.pack(">BI2",v,g)end
if h(c,D,251,F.encode(table.concat(n)),1)==false then return false end
c:set_field(o,m)return true
end
local d=A.multi_switch(4,{index_offset=1,configure_reporting=false,suppress_optimistic_state=true,
sender=function(c,t,a)
return h(c,w,a and 1 or 0,"",t.endpoint)
end
})d[#d+1]=A.tuya_magic_packet{endpoint=1}local C,x={[0]="off",[1]="on",[2]="previous"},{off=0,on=1,previous=2}for j,u in ipairs(e)do
d[#d+1]=A.countdown_timer{name="ts0004_module3_countdown",endpoint=j,component=u,emit=J.ts0004Module3Countdown(),suppress_optimistic_state=true,
sender=function(c,t,g)
if not k(g,0,43200)then return false end
return h(c,w,66,string.pack("<BI2I2",0,g,g),t.endpoint)
end
}d[#d+1]=A.cluster_attribute(57345,53264,{name="ts0004_module3_power_on_behavior",endpoint=j,component=u,emit=J.ts0004Module3PowerOnBehavior(),data_type=E.Enum8,write_type=E.Enum8,read_on_configure=true,
from_device=function(a)return C[a]end,
to_device=function(a)return x[a]end
})end
d[#d+1]=A.cluster_attribute(D,53251,{name="ts0004_module3_inching",endpoint=1,component="main",emit=J.ts0004Module3Inching(),data_type=E.CharString,read_on_configure=false,from_device=r,sender=y,suppress_optimistic_state=true})L({profile="switches-ts0004-module3",component_to_endpoint_map=G,endpoint_to_component_map=e,zcl_clusters=d,
configure=function(R,c)
for j=1,#e do
A.bind_cluster(c,w,R.environment_info.hub_zigbee_eui,j)end
end
},{H.create_fingerprint("_TZ3000_uz6ibhib","TS0004")})return{id="zcl.switches.ts0004_module3",registrations=B}
