local M = {}
local VALUES = {
  switch_type={[0]="toggle",[1]="state",[2]="momentary"},
  power_on={[0]="off",[1]="on",[2]="previous"},
  indicator={[0]="off",[1]="off/on",[2]="on/off",[3]="on"},
}
function M.enum_from(kind, value) return VALUES[kind] and VALUES[kind][value] end
function M.enum_to(kind, value)
  for wire, name in pairs(VALUES[kind] or {}) do if value==name then return wire end end
end
function M.countdown_to(value)
  if type(value)~="number" or value%1~=0 or value<0 or value>43200 then return nil end
  return string.pack("<BI2I2",0,value,value)
end
function M.countdown_from(value)
  if type(value)=="number" and value%1==0 and value>=0 and value<=65535 then return value end
end
function M.state_command(value) return ({off=0,on=1,toggle=2})[value] end
function M.state_countdown_text(value)
  if type(value)~="string" then return nil end
  local state,seconds=value:match("^%s*([a-z]+)%s*,%s*(%d+)%s*$")
  local command,payload=M.state_command(state),M.countdown_to(tonumber(seconds))
  if command==nil or payload==nil then return nil end
  return command,payload
end
function M.gateway_reply(bytes)
  if type(bytes)=="string" and #bytes==2 then return "\1\0\1" end
end
function M.mcu_version(bytes)
  if type(bytes)~="string" or #bytes~=3 or bytes:byte(3)==0 then return nil end
  return bytes:byte(3)
end
function M.version(value)
  if type(value)~="number" or value%1~=0 or value<1 or value>255 then return nil end
  return string.format("%d.%d.%d",value>>6,(value&0x30)>>4,value&15)
end
return M
