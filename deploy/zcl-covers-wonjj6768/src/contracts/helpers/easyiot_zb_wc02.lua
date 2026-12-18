local d,l,k,m={},{["1200"]=1200,["2400"]=2400,["4800"]=4800,["9600"]=9600,["19200"]=19200,["38400"]=38400,["57600"]=57600,["115200"]=115200,["230400"]=230400,["460800"]=460800,["921600"]=921600},{none=0,even=1,odd=2},{["1"]=0,["1.5"]=1,["2"]=2}
function d.position(a,h)
if type(a)~="number"or a%1~=0 or a<0 or a>100 then return end
if h then return a end
return 100-a
end
function d.action(a)
return({open=0,close=1,stop=2,on=0,off=1})[a]
end
function d.send_hex(f)
if type(f)~="string"or #f<2 or #f>2048 or #f%2~=0 or f:find"[^0-9A-Fa-f]"then
return nil
end
local data=f:gsub("..",function(r)return string.char(tonumber(r,16))end)
return"\0\0"..data
end
function d.receive_hex(e)
if type(e)~="string"or #e<2 or #e>1026 then return nil end
return(e:sub(3):gsub(".",function(p)return string.format("%02x",p:byte())end))
end
local j={baudRate={baudRate=true,parity=true,stopBits=true},parity={parity=true,stopBits=true},stopBits={stopBits=true,baudRate=true}}
function d.serial(i,b)
local g=j[i]if not g or type(b)~="table"or b[i]==nil then return nil end
for q,a in pairs(b)do
if not g[q]or type(a)~="string"then return nil end
end
local c={"\x01\x00"}if b.baudRate then
local n=l[b.baudRate]if not n then return nil end
c[#c+1]="\x01\x02\x04\x23"..string.pack("<I4",n)end
if b.parity then
local n=k[b.parity]if n==nil then return nil end
c[#c+1]="\x05\x02\x01\x30"..string.char(n)end
if b.stopBits then
local n=m[b.stopBits]if n==nil then return nil end
c[#c+1]="\x09\x02\x01\x30"..string.char(n)end
return table.concat(c)
end
return d
