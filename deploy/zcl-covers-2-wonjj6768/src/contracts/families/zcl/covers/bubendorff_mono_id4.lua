local k,i=require"contracts.helpers.family",require"protocol.zcl"local d,l=k.definition_registry()local b=258
local function c(e)
return e:get_endpoint(b)
end
local function a(f)
if type(f)=="number"and f>=0 and f<=100 then
return 100-f
end
end
local function j(f)
local m=a(f)if m~=nil then
return m==0 and"closed"or"open"end
end
local h={converter={from=a,to=a},minimum_interval=1,maximum_interval=65000,reportable_change=1}l({profile="covers-bubendorff-mono-id4",magic_packet=false,initial_custom_state_query=false,component_to_endpoint=c,
parent_refresh=function(e)
local g=c(e)i.read_attribute(e,b,8,g)i.read_attribute(e,b,9,g)
end,
zcl_clusters={i.cover_position(h),i.cover_tilt(h),i.window_shade_state{converter={from=j},configure_reporting=false,read_on_configure=false},i.cover_state()}},{k.create_fingerprint("Bubendorff","Roller Shutter with RU motor")})i.attach_reporting_capabilities(d,{{1,"rpt-rvx"}})return{id="zcl.covers.bubendorff_mono_id4",registrations=d}
