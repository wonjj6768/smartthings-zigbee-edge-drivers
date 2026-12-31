local tuya = require "protocol.tuya"
local emit = require "capabilities.events.all"
local family = require "contracts.helpers.family"

local converter = tuya.converter
local registrations, register = family.definition_registry()

local function invert_position(value)
  if value >= 0 and value <= 100 then return 100 - value end
end

local cover_action_shade_state = converter.from_only(function(value)
  return ({
    [0] = "open",
    [1] = "partially open",
    [2] = "closed",
    [3] = "partially open",
  })[tonumber(value)]
end)

local tubular_motor_direction = converter.from_to(function(value)
  if type(value) == "string" then
    return value == "back" and "reversed" or "normal"
  end
  return ({ [0] = "normal", [1] = "reversed" })[value]
end, function(value)
  return ({ normal = 0, reversed = 1 })[value]
end)

local motor_direction_mapping = tuya.dp_enum(5, {
  name = "lqhqj73n_motor_direction", field = false,
  converter = tubular_motor_direction,
  emit = emit.lqhqj73nMotorDirection and emit.lqhqj73nMotorDirection(),
})
motor_direction_mapping.receive_datatypes = { tuya.DP_TYPE_ENUM, tuya.DP_TYPE_STRING }

-- ZHC 26.141.0 (3602110), TS0601_lqhqj73n. The first position
-- mapping sends the target; both position DPs can report.
register({
  profile = "covers-tuya-lqhqj73n",
  package_group = "cover",
  magic_packet = true,
  query_on_configure = false,
  query_on_announce = false,
  initial_custom_state_query = false,
  time_start = "off",
  datapoints = {
    tuya.dp_enum(1, {
      name = "cover_state",
      converter = converter.lookup_from_to({ open = 0, stop = 1, close = 2 }),
      write_only = true,
    }),
    tuya.dp_enum(1, {
      name = "cover_action_state",
      converter = cover_action_shade_state,
      emit = emit.shade_state(),
      read_only = true,
    }),
    tuya.dp_cover_position_inverted(2, { emit = emit.shade_level() }),
    tuya.dp_numeric(3, {
      name = "cover_position_report", read_only = true, field = false,
      from_device = invert_position,
      emit = emit.shade_level(),
    }),
    motor_direction_mapping,
    tuya.dp_enum(7, {
      name = "lqhqj73n_motor_state", read_only = true, field = false,
      converter = converter.from_only(converter.lookup_value({ [0] = "opening", [1] = "closing" })),
      emit = emit.lqhqj73nMotorState and emit.lqhqj73nMotorState(),
    }),
    tuya.dp_bitmap(12, {
      name = "lqhqj73n_motor_fault", read_only = true, field = false,
      receive_datatypes = { tuya.DP_TYPE_BITMAP },
      from_device = function(value) return (value & 1) == 1 and "fault" or "normal" end,
      emit = emit.lqhqj73nMotorFault and emit.lqhqj73nMotorFault(),
    }),
    tuya.dp_battery(13, { read_only = true, emit = emit.battery() }),
    tuya.dp_enum(104, {
      name = "lqhqj73n_obstacle_sensitivity", field = false,
      converter = converter.lookup_from_to({ off = 0, high = 1, medium = 2, low = 3 }),
      emit = emit.lqhqj73nObstacleSensitivity and emit.lqhqj73nObstacleSensitivity(),
    }),
  },
}, family.create_fingerprints("TS0601", { "_TZE284_lqhqj73n" }))

return {
  id = "ef00.covers.lqhqj73n",
  registrations = registrations,
}
