local f,e,i,b,h,j=require"contracts.families.zcl.switches.switches",require"contracts.families.zcl.switches.din_rail",require"contracts.families.zcl.switches.valves",require"contracts.families.zcl.switches.retail_switches",require"contracts.families.zcl.switches.easyiot",require"contracts.families.zcl.switches.ekaza_ts0002"local d,a={f,e,i,b,h,j},{}for _,g in ipairs(d)do
for _,c in ipairs(g.registrations)do
a[#a+1]=c
end
end
return{id="zcl.switches",registrations=a}
