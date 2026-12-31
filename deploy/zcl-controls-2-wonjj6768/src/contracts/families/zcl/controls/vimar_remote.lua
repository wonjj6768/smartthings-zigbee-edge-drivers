local j,m=require"contracts.helpers.family",require"protocol.zcl"local f,k=j.definition_registry()local c,e,b={[0]="off",[1]="on",[2]="toggle",[64]="off"},{[0]="open",[1]="close",[2]="stop"},{[6]=true,[8]=true,[258]=true}
local function d(o,a,h)
local l=o.body.zcl_header.frame_ctrl
if l:is_direction_set()or l:is_mfg_specific_set()then
return nil,nil,true
end
if a==m.CLUSTER_ON_OFF then
return c[h],"main",true
elseif a==m.CLUSTER_WINDOW_COVERING then
return e[h],"main",true
end
return nil,"main",a~=m.CLUSTER_LEVEL_CONTROL
end
k({profile="controls-vimar-remote",magic_packet=false,initial_custom_state_query=false,advanced_remote=true,zcl_clusters={},unprefixed_remote_actions=true,remote_action_emit_name="vimarRemoteAction",standard_action_metadata_emit_names={action_group="vimarRemoteActionGroup",action_level="vimarRemoteActionLevel",action_transition_time="vimarRemoteActionTransition",action_rate="vimarRemoteActionRate",action_step_size="vimarRemoteActionStepSize"},standard_command_action_resolver=d,
configure=function(n,i)
for _,g in pairs(i.zigbee_endpoints)do
for _,a in ipairs(g.client_clusters or{})do
if b[a]then
m.bind_cluster(i,a,n.environment_info.hub_zigbee_eui,g.id)end
end
end
end
},{j.create_fingerprint("Vimar","RemoteControl_v1.0")})return{id="zcl.controls.vimar_remote",registrations=f}
