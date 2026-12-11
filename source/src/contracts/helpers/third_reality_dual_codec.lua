local codec = {}

function codec.integer(value, minimum, maximum)
  if type(value) == "number" and value % 1 == 0 and value >= minimum and value <= maximum then return value end
end

function codec.enum_to_raw(value, lookup)
  if type(value) == "string" then return lookup[value] end
end

function codec.enum_from_raw(value, lookup)
  for label, raw in pairs(lookup) do if raw == value then return label end end
end

function codec.power_factor(value)
  -- ZHC exposes raw/100 as a ratio; this capability expresses that same value in percent.
  -- Preserve the valid signed Int8 container. Only -128 is the ZCL invalid sentinel.
  return codec.integer(value, -127, 127)
end

function codec.accept_rx(expected_type, expected_manufacturer, actual_type, actual_manufacturer, status)
  return (status == nil or status == 0) and expected_type == actual_type
    and expected_manufacturer == actual_manufacturer
end

return codec
