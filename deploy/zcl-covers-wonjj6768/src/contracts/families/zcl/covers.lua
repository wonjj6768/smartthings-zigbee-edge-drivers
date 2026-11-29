local e,m,b,n=require"protocol.zcl",require"contracts.helpers.versioned_battery",require"contracts.helpers.family",require"contracts.helpers.nous_b4z"local i,a=b.definition_registry()
local function d()
return{
from=function(g)
if type(g)~="number"or g<0 or g>100 then
return nil
end
return 100-g
end,
to=function(g)
if type(g)~="number"then
return g
end
return 100-math.max(0,math.min(100,g))
end
}
end
local function c()
return{
from=function(g)
if type(g)~="number"or g<0 or g>100 then
return nil
end
if g<=0 then
return"open"end
if g>=100 then
return"closed"end
return"partially open"
end
}
end
local h={profile="covers-cover",zcl_clusters={e.tuya_magic_packet(),e.cover_position(),e.window_shade_state(),e.cover_state()}}n.apply(h)local l,f={profile="covers-cover-2",zcl_clusters={e.tuya_magic_packet(),e.cover_position{endpoint=1,component="main"},e.window_shade_state{endpoint=1,component="main"},e.cover_state{endpoint=1,component="main"},e.cover_position{endpoint=2,component="shade2"},e.window_shade_state{endpoint=2,component="shade2"},e.cover_state{endpoint=2,component="shade2"}}},{profile="covers-cover-battery",zcl_clusters={e.cover_position{converter=d()},e.window_shade_state{converter=c()},e.cover_state(),e.battery()}}a(h,b.create_fingerprints("TS130F",{"_TZ3000_bs93npae","_TZ3000_dojqjapa","_TZ3000_8h7wgocw","_TZ3000_e3vhyirx","_TZ3000_femsaaua","_TZ3000_5iixzdo7","_TZ3000_yruungrl","_TZ3000_jwv3cwak","_TZ3000_74hsp7qy","_TZ3210_dwytrmda","_TZ3210_jrhczaaa","_TZ3000_vw8pawxa","_TZ3210_xbpt8ewc","_TZ3000_egq7y6pr","_TZ3000_fccpjz5z","_TZ3000_vd43bbfq","_TZ3000_zirycpws","_TZ3210_ol1uhvza"}))a(h,{b.create_fingerprint("Aqara","lumi.curtain.acn04"),b.create_fingerprint("LUMI","lumi.curtain.acn04"),b.create_fingerprint("LUMI","lumi.curtain.acn018")})a(h,b.create_fingerprints("TS130F",{"_TZ3000_1dd0d5yi"}))a(l,b.create_fingerprints("TS130F",{"_TZ3000_bmhwnl7s","_TZ3000_esynmmox","_TZ3000_j1xl73iw","_TZ3000_kmsbwdol","_TZ3000_l6iqph4f","_TZ3000_wvedmwyp","_TZ3000_xdo0hj1k"}))a(f,b.create_fingerprints("TS0301",{"_TZE200_9caxna4s"}))a(f,b.create_fingerprints("TS030F",{"_TZB000_42ha4rsc"}))local j={profile=f.profile,zcl_clusters={e.cover_position{converter=d()},e.window_shade_state{converter=c()},e.cover_state(),e.battery()}}m.apply(j,"ikea_blind")a(j,{b.create_fingerprint("IKEA of Sweden","FYRTUR block-out roller blind"),b.create_fingerprint("IKEA of Sweden","KADRILJ roller blind"),b.create_fingerprint("IKEA of Sweden","PRAKTLYSING cellular blind"),b.create_fingerprint("IKEA of Sweden","TREDANSEN block-out cellul blind")})local o,k={profile="covers-cover",zcl_clusters={e.cover_position(),e.window_shade_state(),e.cover_state()}},{profile="covers-cover-battery",zcl_clusters={e.cover_position{converter=d()},e.window_shade_state{converter=c()},e.cover_state(),e.battery()}}a({profile="covers-cover-battery",zcl_clusters={e.cover_position(),e.window_shade_state(),e.cover_state(),e.battery()}},{b.create_fingerprint("eWeLink","AM25C-1-25-ES-E-Z"),b.create_fingerprint("eWeLink","CK-MG22-Z310EE07DOOYA-01(7015)"),b.create_fingerprint("eWeLink","MYDY25Z-1"),b.create_fingerprint("eWeLink","ZM25-EAZ")})a(o,{b.create_fingerprint("Sunricher","HK-ZCC-A")})a(k,{b.create_fingerprint("Third Reality, Inc","TRZB3")})a(k,{b.create_fingerprint("Third Reality, Inc","3RSB015BZ"),b.create_fingerprint("Third Reality, Inc","3RSB02015Z")})e.attach_reporting_capabilities(i,{{1,"rpt-tci"},{2,"rpt-tci"},{3,"rpt-tci"},{4,"rpt-tuv",{zr010200081="Position",zr010200082="PositionTwo"}},{5,"rpt-txq"},{6,"rpt-txq"},{7,"rpt-txq"},{8,"rpt-txq"},{9,"rpt-tci"},{10,"rpt-txq"},{11,"rpt-txq"}})return{id="zcl.covers",registrations=i}
