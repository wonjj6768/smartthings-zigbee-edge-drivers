-- Independent pinned family contract; validation evidence is kept in analysis.
local codec = require "contracts.helpers.ikea_bilresa_codec"
local zcl = require "protocol.zcl"
local caps = require "st.capabilities"
local types = require "st.zigbee.data_types"
local log = require "log"
local M = {}

-- Resolve custom SDK builders when the device emits, not during catalog loading.
function M.event(identifier, attribute)
    return function(...)
        local capability = caps.get_capability_definition(identifier, 1)
        return capability[attribute](...)
    end
end

local function publish(device, builder, value, component, unit, repeated)
    if builder==nil or value==nil then return end
    local data=unit and {value=value,unit=unit} or value
    -- SDK attribute/enum builders can be tables with __call. No function-only filter.
    local event=builder(data,repeated and {state_change=true} or nil)
    if event then
        if component and component~="main" then device:emit_component_event({id=component},event)
        else device:emit_event(event) end
    end
end

function M.start(device, contract)
    for _,component in ipairs({"button1","button2"}) do
        publish(device,caps.button.supportedButtonValues,contract.button_values,component)
    end
    if contract.model=="09BA" then publish(device,caps.knob.supportedAttributes,{"rotateAmount"}) end
end

function M.receive(device, contract, meta, bytes, now)
    if device:get_manufacturer()~="IKEA of Sweden" or device:get_model()~=contract.model
        or meta.manufacturer~="IKEA of Sweden" or meta.model~=contract.model then return false end
    local events,reason=codec.decode(meta,bytes)
    if events==nil then return false,reason end
    local field="__bilresa_"..contract.model
    local state=device:get_field(field) or {}
    for _,event in ipairs(events) do
        if codec.accept(state,event,now) then
            if event.kind=="battery" then
                publish(device,contract.builders.battery_percent,event.value,nil,"%")
                publish(device,caps.battery.battery,math.floor(event.value+0.5))
            elseif event.kind=="voltage" then publish(device,caps.voltageMeasurement.voltage,event.value,nil,"V")
            else
                for _,key in ipairs({"action","group","level","transition","rate","step"}) do
                    publish(device,contract.builders[key],event[key],nil,key=="transition" and "s" or nil,true)
                end
                local component,value
                if event.action=="on" then component,value="button1","pushed"
                elseif event.action=="off" then component,value="button2","pushed"
                elseif event.action=="on_double" then component,value="button1","double"
                elseif event.action=="off_double" then component,value="button2","double"
                elseif contract.model=="09B9" and event.action=="brightness_move_up" then component,value="button1","held"
                elseif contract.model=="09B9" and event.action=="brightness_move_down" then component,value="button2","held" end
                if component then publish(device,caps.button.button,value,component,nil,true) end
                if contract.model=="09BA" then
                    local delta=codec.knob_delta(state,event)
                    publish(device,caps.knob.rotateAmount,delta,nil,"%",true)
                end
                log.info("BILRESA "..contract.model.." received "..event.action)
            end
        end
    end
    device:set_field(field,state,{persist=false})
    return true
end

function M.message(device, contract, rx)
    local a,b=rx.address_header,rx.body
    if not a or not b then return false end
    local bytes=b.body_bytes
    if type(bytes)~="string" then
        if not b.zcl_header or not b.zcl_body then return false end
        bytes=b.zcl_body.body_bytes or b.zcl_body:_serialize()
        bytes=b.zcl_header:_serialize()..bytes
    end
    return M.receive(device,contract,{manufacturer=device:get_manufacturer(),model=device:get_model(),
        peer=tostring(a.src_addr.value),expected_peer=tostring(device:get_short_address()),
        endpoint=a.src_endpoint.value,profile=a.profile.value,cluster=a.cluster.value,
        group=a.dest_addr and a.dest_addr.value or nil},bytes,require("cosock.socket").gettime())
end

function M.refresh(device)
    -- Separate native GETs, as pinned battery.convertGet. No fake defaults/readback.
    zcl.read_attribute(device,1,0x21,1)
    zcl.read_attribute(device,1,0x20,1)
end

function M.configure(driver,device)
    local hub=driver.environment_info.hub_zigbee_eui
    zcl.bind_cluster(device,1,hub,1)
    zcl.configure_reporting(device,{cluster=1,attribute=0x21,data_type=types.Uint8,
        minimum_interval=3600,maximum_interval=65000,reportable_change=10},1)
    zcl.read_attribute(device,1,0x21,1)
    for _,cluster in ipairs({6,8}) do zcl.bind_cluster(device,cluster,hub,1) end
    -- No battery-voltage reporting, Scenes bind, polling, or PollControl writes in pinned extends.
end

function M.identify(device,value)
    local payload=codec.identify_payload(value)
    if not payload then return false end
    local ok=zcl.send_raw_cluster_command(device,3,0,payload,1)
    if ok==false then log.warn("BILRESA identify send failed") end
    return ok -- Queue acceptance is not a device state; this command has no state.
end

function M.mappings(prefix)
    local maps={}
    for _,attr in ipairs({0x21,0x20}) do
        maps[#maps+1]=zcl.cluster_attribute(1,attr,{name=prefix.."_observed_"..attr,
            endpoint=1,component="main",data_type=types.Uint8,read_only=true,
            configure_reporting=false,read_on_configure=false,read_on_refresh=false,
            handler=function() end}) -- one RX emitter: family full/raw ZCL hook
    end
    maps[1].reporting_defaults={minimum_interval=3600,maximum_interval=65000,reportable_change=10}
    maps[#maps+1]=zcl.cluster_attribute(3,nil,{name=prefix.."_identify",endpoint=1,component="main",
        write_only=true,suppress_optimistic_state=true,read_on_configure=false,read_on_refresh=false,
        sender=function(device,_,value,context)
            local component=context and (context.component_id or
                (type(context.component)=="table" and context.component.id) or context.component)
            if component and component~="main" then return false end
            return M.identify(device,value)
        end})
    return maps
end

return M
