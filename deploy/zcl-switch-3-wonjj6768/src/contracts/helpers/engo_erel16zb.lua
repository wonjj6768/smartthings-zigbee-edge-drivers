local M,c={},{switch_type={[0]="toggle",[1]="state",[2]="momentary"},power_on={[0]="off",[1]="on",[2]="previous"},indicator={[0]="off",[1]="off/on",[2]="on/off",[3]="on"}}
function M.enum_from(f,a)return c[f]and c[f][a]end
function M.enum_to(f,a)
for k,j in pairs(c[f]or{})do if a==j then return k end end
end
function M.countdown_to(a)
if type(a)~="number"or a%1~=0 or a<0 or a>43200 then return nil end
return string.pack("<BI2I2",0,a,a)
end
function M.countdown_from(a)
if type(a)=="number"and a%1==0 and a>=0 and a<=65535 then return a end
end
function M.state_command(a)return({off=0,on=1,toggle=2})[a]end
function M.state_countdown_text(a)
if type(a)~="string"then return nil end
local i,g=a:match"^%s*([a-z]+)%s*,%s*(%d+)%s*$"local d,e=M.state_command(i),M.countdown_to(tonumber(g))if d==nil or e==nil then return nil end
return d,e
end
function M.gateway_reply(b)
if type(b)=="string"and #b==2 then return"\1\0\1"end
end
function M.mcu_version(b)
if type(b)~="string"or #b~=3 or b:byte(3)==0 then return nil end
return b:byte(3)
end
function M.version(a)
if type(a)~="number"or a%1~=0 or a<1 or a>255 then return nil end
return string.format("%d.%d.%d",a>>6,(a&48)>>4,a&15)
end
return M
