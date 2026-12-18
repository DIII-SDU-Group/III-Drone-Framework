# Stable, machine-readable reason codes for maneuver goal refusals and failures.
#
# The one definition of the codes. Every maneuver action result
# (`reason_code`), every ManeuverGoalRejection, the CustomOperation result
# (`error_code`) and the Runtime API's operation result carry one of these
# next to the operator-readable message, which may change wording at any time.
# Clients decide on the code, never on the message. The ROS-free mirror is
# `iii_drone_contracts.maneuver_reasons` (a test keeps the two equal).
#
# Versioning: VERSION increases when a code is added. A code is never renamed,
# reused or removed. A client that receives a code it does not know treats it
# as MANEUVER_FAILED (a failure) or GOAL_REFUSED (a refusal at admission) and
# shows the message. An empty code means none was given (a success, or a
# result from a head older than version 1).
uint16 VERSION=1

string NONE=""

# -- Refusals at goal admission ---------------------------------------------
# A refusal with no more specific code (the scheduler cannot schedule the goal).
string GOAL_REFUSED="GOAL_REFUSED"
# The goal's parameters are invalid (generic): wrong maneuver type, an invalid
# tolerance, duration, frame, velocity, request identity.
string INVALID_PARAMETERS="INVALID_PARAMETERS"
# The vehicle is not in the state the maneuver needs: not armed, not in flight,
# no valid position, PX4 odometry incomplete, not on the cable it must be on.
string VEHICLE_NOT_READY="VEHICLE_NOT_READY"
# The stack is not in control: PX4 is not in the offboard / external mode
# that applies Core's references (also mid-maneuver: the operator switched).
string NOT_IN_CONTROL="NOT_IN_CONTROL"
# The charger/gripper does not allow the maneuver (not armed for a landing,
# release not confirmed for a take-off).
string GRIPPER_NOT_READY="GRIPPER_NOT_READY"
# The target is unknown or unusable: no target, the wrong target type, its
# transform is unavailable, it is outside the allowed geometry (alignment,
# distance, stand-off, frame).
string TARGET_INVALID="TARGET_INVALID"
# Cable-aware target rule: a cable-aware target must lie at least the cable
# clearance + the arrival tolerance + 1 mm from every conductor.
string TARGET_TOO_CLOSE_TO_CONDUCTOR="TARGET_TOO_CLOSE_TO_CONDUCTOR"
# A cable-aware maneuver needs a stored powerline overview and there is none.
string NO_POWERLINE_OVERVIEW="NO_POWERLINE_OVERVIEW"
# Straight-path conductor guard: a straight leg (FlyToPosition, a waypoint
# path's entry leg) passes a stored conductor too closely.
string STRAIGHT_PATH_CONDUCTOR_GUARD="STRAIGHT_PATH_CONDUCTOR_GUARD"
# A target is below minimum_target_altitude above the ground estimate.
string BELOW_MINIMUM_ALTITUDE="BELOW_MINIMUM_ALTITUDE"
# The maneuver server or controller is not running, not started, or marked
# unavailable; no server answered.
string SERVER_UNAVAILABLE="SERVER_UNAVAILABLE"
# The maneuver server or the operation is busy: another execution holds it,
# the reference callback token could not be taken, another operation runs.
string MANEUVER_BUSY="MANEUVER_BUSY"

# -- Failures of an accepted goal --------------------------------------------
# The cable-aware planner ran past its planning time limit.
string PLANNING_TIME_LIMIT="PLANNING_TIME_LIMIT"
# The cable-aware planner found no cable-safe path (A* and every detour).
string PLANNER_NO_PATH="PLANNER_NO_PATH"
# The planner failed otherwise (its trajectory failed validation, no answer).
string PLANNER_FAILED="PLANNER_FAILED"
# In-transit following-error guard: the vehicle stopped following its
# reference (held by an obstacle, wind, thrust).
string TRANSIT_FOLLOWING_ERROR="TRANSIT_FOLLOWING_ERROR"
# Terminal hold: the measured cable clearance is exhausted, or shrank below
# the active correction path.
string TERMINAL_CLEARANCE_EXHAUSTED="TERMINAL_CLEARANCE_EXHAUSTED"
# Terminal hold failed otherwise: correction authority exhausted, no
# convergence, stale or discontinuous odometry, an estimator reset.
string TERMINAL_TRACKING_FAILED="TERMINAL_TRACKING_FAILED"
# An object approach or object hover tracking session failed.
string OBJECT_TRACKING_FAILED="OBJECT_TRACKING_FAILED"
# The consumer rejected a reference that broke its continuity envelope and
# stopped; the maneuver could not be rebased.
string CONTINUITY_REJECT="CONTINUITY_REJECT"
# The consumer lost the reference (delivery deadline, invalid reference) and
# stopped; the maneuver could not be rebased.
string REFERENCE_LOSS="REFERENCE_LOSS"
# The consumer released control (Mission Exit, new run, mode deactivated,
# handoff to PX4).
string CONSUMER_RELEASED="CONSUMER_RELEASED"
# The client cancelled the goal.
string CANCELLED="CANCELLED"
# The scheduler dropped the goal before or while it ran (a queue clear, a
# failed predecessor, the controller stopped).
string MANEUVER_REMOVED="MANEUVER_REMOVED"
# The client could not keep or hand over reference ownership at the end
# (CustomOperation).
string REFERENCE_OWNERSHIP_LOST="REFERENCE_OWNERSHIP_LOST"
# A failure with no more specific code (see the message).
string MANEUVER_FAILED="MANEUVER_FAILED"

# A reason code (one of the constants above).
string code
