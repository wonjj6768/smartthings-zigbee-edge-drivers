local c=require"protocol.zcl"
local function d()
local b={profile="sonoff-snzb02-classic-temp-humidity",magic_packet=false,zcl_clusters={c.temperature{endpoint=1,minimum_interval=30,maximum_interval=3600,reportable_change=20,read_on_configure=false,read_only=true,
from_device=function(a)if type(a)=="number"and a>-33 and a<100 then return a end end},
c.humidity{endpoint=1,minimum_interval=30,maximum_interval=3600,reportable_change=100,read_on_configure=false,read_only=true,
from_device=function(a)if type(a)=="number"and a>=0 and a<=100 then return a end end},
c.battery{endpoint=1,minimum_interval=3600,maximum_interval=65000,reportable_change=0,
read_only=true,from_device=function(a)if type(a)=="number"and a>=0 and a<127.5 then return a end end},
c.battery_voltage{endpoint=1,minimum_interval=3600,maximum_interval=65000,reportable_change=0,
read_only=true,from_device=function(a)if type(a)=="number"and a>=0 and a<25.5 then return a end end}
},
parent_refresh=function(e,f)return c.read_configured_attributes(e,f.zcl_clusters)end
}c.attach_reporting_capabilities({b},{{1,"rpt-sxh"}})return b
end
return{create=d}
