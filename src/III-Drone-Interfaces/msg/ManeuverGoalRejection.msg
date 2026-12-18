# A maneuver goal the maneuver controller refused or failed, and why. Published once per
# refused goal so a client (the CustomOperation mode) can tell its operator the
# reason; a refused ROS action goal carries none.
builtin_interfaces/Time stamp
# Action name of the maneuver server, e.g. fly_to_position.
string endpoint
# request_identity of the refused goal.
string request_identity
# Operator-readable reason.
string reason
# Stable machine-readable code of the refusal or failure (ManeuverReasonCode).
# Clients decide on this code, never on `reason`'s wording.
string reason_code
# True when the maneuver controller refused the goal at admission (the action
# goal was rejected); false when an accepted goal failed while it ran (the
# action result follows with the same code).
bool admission
