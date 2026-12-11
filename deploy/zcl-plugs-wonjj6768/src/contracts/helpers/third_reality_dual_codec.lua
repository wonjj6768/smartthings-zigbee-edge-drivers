local c={}
function c.integer(a,j,i)
if type(a)=="number"and a%1==0 and a>=j and a<=i then return a end
end
function c.enum_to_raw(a,f)
if type(a)=="string"then return f[a]end
end
function c.enum_from_raw(a,f)
for k,l in pairs(f)do if l==a then return k end end
end
function c.power_factor(a)
return c.integer(a,-127,127)
end
function c.accept_rx(e,b,g,d,h)
return(h==nil or h==0)and e==g
and b==d
end
return c
