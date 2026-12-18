# One active hold of III's arming authority: PX4 denies arming while any hold
# is active (docs/runtime-launch-and-node-graph.md, "Arming authority").

string owner           # who placed it, e.g. "system_daemon/px4_log_download"
string reason          # why arming is denied, e.g. "PX4 log download running"
float64 age_s          # seconds since the owner placed it (refreshes keep the age)
float64 ttl_s          # the ttl of the last hold or refresh (bounded by the authority)
float64 expires_in_s   # seconds until it expires unless the owner refreshes it
bool reported_to_px4   # PX4 has been told to deny arming for it (a reply to PX4's arming check request since it was placed)
