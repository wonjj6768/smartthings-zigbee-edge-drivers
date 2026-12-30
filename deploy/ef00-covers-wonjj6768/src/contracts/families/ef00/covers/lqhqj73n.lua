local d,e,j=require"protocol.tuya",require"capabilities.events.all",require"contracts.helpers.family"local c=d.converter
local i,k=j.definition_registry()
local function h(a)
if a>=0 and a<=100 then return 100-a end
end
local f=c.from_only(function(a)
return({[0]="open",[1]="partially open",[2]="closed",[3]="partially open"})[tonumber(a)]
end)
local g=c.from_to(function(a)
if type(a)=="string"then
return a=="back"and"reversed"or"normal"end
return({[0]="normal",[1]="reversed"})[a]
end,function(a)
return({normal=0,reversed=1})[a]
end)
local b=d.dp_enum(5,{name="lqhqj73n_motor_direction",field=false,converter=g,emit=e.lqhqj73nMotorDirection and e.lqhqj73nMotorDirection()})b.receive_datatypes={d.DP_TYPE_ENUM,d.DP_TYPE_STRING}k({profile="covers-tuya-lqhqj73n",package_group="cover",magic_packet=true,query_on_configure=false,query_on_announce=false,initial_custom_state_query=false,time_start="off",datapoints={d.dp_enum(1,{name="cover_state",converter=c.lookup_from_to{open=0,stop=1,close=2},write_only=true}),d.dp_enum(1,{name="cover_action_state",converter=f,emit=e.shade_state(),read_only=true}),d.dp_cover_position_inverted(2,{emit=e.shade_level()}),d.dp_numeric(3,{name="cover_position_report",read_only=true,field=false,from_device=h,emit=e.shade_level()}),b,d.dp_enum(7,{name="lqhqj73n_motor_state",read_only=true,field=false,converter=c.from_only(c.lookup_value{[0]="opening",[1]="closing"}),emit=e.lqhqj73nMotorState and e.lqhqj73nMotorState()}),d.dp_bitmap(12,{name="lqhqj73n_motor_fault",read_only=true,field=false,receive_datatypes={d.DP_TYPE_BITMAP},
from_device=function(a)return(a&1)==1 and"fault"or"normal"end,
emit=e.lqhqj73nMotorFault and e.lqhqj73nMotorFault()}),d.dp_battery(13,{read_only=true,emit=e.battery()}),d.dp_enum(104,{name="lqhqj73n_obstacle_sensitivity",field=false,converter=c.lookup_from_to{off=0,high=1,medium=2,low=3},emit=e.lqhqj73nObstacleSensitivity and e.lqhqj73nObstacleSensitivity()})}},j.create_fingerprints("TS0601",{"_TZE284_lqhqj73n"}))return{id="ef00.covers.lqhqj73n",registrations=i}
