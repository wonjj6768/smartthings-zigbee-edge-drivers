local invalid = {}

-- Measurement values only. Control/status bytes and scaler metadata have
-- separate contracts (e.g. Spirit demand 0..255, invalid pressure-scale reset).
local function measured(cluster, attribute)
  return (cluster >= 0x0400 and cluster <= 0x040B and attribute == 0)
    or (cluster == 0x0403 and attribute == 0x0010)
    or (cluster == 1 and (attribute == 0x20 or attribute == 0x21 or attribute == 0x40 or attribute == 0x41))
    or ((cluster == 2 or cluster == 0x0201) and attribute == 0)
    or (cluster == 0x0702 and (attribute < 4 or attribute == 0x0400 or (attribute >= 0x0100 and attribute < 0x0200)))
    or (cluster == 0x0B04 and ((attribute >= 0x0100 and attribute <= 0x0109)
      or (attribute >= 0x0300 and attribute <= 0x0307)
      or (attribute >= 0x0500 and attribute <= 0x0517)
      or (attribute >= 0x0900 and attribute <= 0x0917)
      or (attribute >= 0x0A00 and attribute <= 0x0A17)))
end

function invalid.value(cluster_id, attribute_id, datatype, value)
  if type(cluster_id) ~= "number" or cluster_id >= 0xFC00 then return false end
  if not measured(cluster_id, attribute_id) then return false end
  if type(value) ~= "number" or type(datatype) ~= "number" then return false end
  if not ((datatype >= 0x20 and datatype <= 0x25) or (datatype >= 0x28 and datatype <= 0x2D)) then return false end
  local cluster = require("st.zigbee.zcl.clusters").get_cluster_from_id(cluster_id)
  local attribute = cluster and cluster:get_attribute_by_id(attribute_id)
  -- API16 omits these standard attributes; their wire types are fixed by ZCL.
  local declared = attribute and attribute.base_type and attribute.base_type.ID
    or (cluster_id == 0x0702 and attribute_id >= 1 and attribute_id <= 3 and 0x25)
    or (cluster_id == 0x0408 and attribute_id == 0 and 0x21)
  if declared ~= datatype then return false end
  if datatype < 0x28 then return value == 2 ^ ((datatype - 0x1F) * 8) - 1 end
  return value == -(2 ^ ((datatype - 0x27) * 8 - 1))
end

-- Filter before family preprocessors can cache a sentinel or derive new states.
-- Failed ReadResponse records and nonstandard/mismatched carriers stay intact.
function invalid.filter(message)
  message.__standard_invalid = nil
  local header = message.body and message.body.zcl_header
  local body = message.body and message.body.zcl_body
  if not header or not body or not body.attr_records then return end
  if (header.frame_ctrl.value or 0) & 3 ~= 0 or header.frame_ctrl:is_mfg_specific_set() then return end
  if header.cmd.value ~= 0x0A and header.cmd.value ~= 1 then return end
  local cluster = message.address_header.cluster.value
  local retained = {}
  for _, record in ipairs(body.attr_records) do
    if (record.status and record.status.value ~= 0) or not record.data or not record.data_type
        or not invalid.value(cluster, record.attr_id.value, record.data_type.value, record.data.value) then
      retained[#retained + 1] = record
      if message.__standard_invalid and record.data and (not record.status or record.status.value == 0) then
        message.__standard_invalid[record.attr_id.value] = nil
      end
    else
      -- Frame-local rejection provenance; never retain the invalid numeric value.
      message.__standard_invalid = message.__standard_invalid or {}
      message.__standard_invalid[record.attr_id.value] = true
    end
  end
  body.attr_records = retained
end

return invalid
