local zcl = require "protocol.zcl"

local function climate()
  local definition = {
    profile = "sonoff-snzb02-classic-temp-humidity", magic_packet = false,
    zcl_clusters = {
      zcl.temperature({endpoint = 1, minimum_interval = 30, maximum_interval = 3600, reportable_change = 20,
        read_on_configure = false, read_only = true,
        from_device = function(value) if type(value) == "number" and value > -33 and value < 100 then return value end end}),
      zcl.humidity({endpoint = 1, minimum_interval = 30, maximum_interval = 3600, reportable_change = 100,
        read_on_configure = false, read_only = true,
        from_device = function(value) if type(value) == "number" and value >= 0 and value <= 100 then return value end end}),
      zcl.battery({endpoint = 1, minimum_interval = 3600, maximum_interval = 65000, reportable_change = 0,
        read_only = true, from_device = function(value) if type(value) == "number" and value >= 0 and value < 127.5 then return value end end}),
      zcl.battery_voltage({endpoint = 1, minimum_interval = 3600, maximum_interval = 65000, reportable_change = 0,
        read_only = true, from_device = function(value) if type(value) == "number" and value >= 0 and value < 25.5 then return value end end}),
    },
    parent_refresh = function(device, preset) return zcl.read_configured_attributes(device, preset.zcl_clusters) end,
  }
  -- Reuse the existing complete SNZB-02 reporting contract, including writers.
  zcl.attach_reporting_capabilities({definition}, {{1, "rpt-sxh"}})
  return definition
end

return { create = climate }
