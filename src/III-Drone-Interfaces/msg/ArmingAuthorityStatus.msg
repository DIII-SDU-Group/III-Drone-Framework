# III's arming authority: its PX4 external arming check and the active holds
# (docs/runtime-launch-and-node-graph.md, "Arming authority"). Published
# reliable and transient local on /arming_authority/status about once a
# second, after every change and after every reply to PX4.

builtin_interfaces/Time stamp

# The external arming check is registered with PX4 and PX4 still asks it
# (PX4 asks every 3 s; registration counts as lost after 10 s of silence).
bool px4_registered
string px4_detail                 # e.g. "registered with PX4" or "waiting for PX4 on the DDS agent"
float64 last_px4_request_age_s    # -1: PX4 has not asked since this registration
uint32 px4_requests               # PX4 arming check requests answered since the authority started

# Holds are active and PX4 was told to deny arming for at least one of them.
bool arming_denied
float64 max_ttl_s                 # the longest ttl the authority grants

iii_drone_interfaces/ArmingHold[] holds
