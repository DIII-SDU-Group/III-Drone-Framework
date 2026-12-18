uint8 STATUS_APPLIED=0
uint8 STATUS_PAUSING=1
uint8 STATUS_STOPPED=2
uint8 STATUS_ACTION_ABORT_READY=3
uint8 STATUS_OBJECT_STOP_REQUESTED=4

string stream_id
string consumer_identity
uint64 last_applied_sequence
builtin_interfaces/Time applied_at
iii_drone_interfaces/State vehicle_state
uint8 consumer_status
string detail
# With STATUS_PAUSING / STATUS_ACTION_ABORT_READY: the stable code of the
# consumer's fault (ManeuverReasonCode CONTINUITY_REJECT or REFERENCE_LOSS),
# which Core gives the maneuver if it must abort it. Empty otherwise.
string reason_code
