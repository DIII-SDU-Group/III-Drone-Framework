# How and when a stored overview (powerline, or one pylon endpoint) was
# captured. Overviews are stored in WGS84 (AMSL altitude) and projected into
# the current world frame on every read. They are only as accurate as the
# GNSS frame they were captured in: with RTK, an overview is only valid for
# the RTK base session it was captured in (recapture after any base move or
# re-survey, and at the start of every session).
uint32 format_version            # persistence format (3)
string profile                   # runtime profile it was captured under
builtin_interfaces/Time captured_at   # UTC wall clock
string flight_id                 # flight-data flight id, empty when unknown
string source                    # live_mapper_store, operator_capture, external_world_input
iii_drone_interfaces/LocalFrameOrigin capture_origin   # EKF origin at capture
uint8 gnss_fix_type              # px4_msgs SensorGps fix_type (6 = RTK fixed)
float32 gnss_eph                 # receiver horizontal accuracy [m]
float32 gnss_epv                 # receiver vertical accuracy [m]
float32 position_eph             # fused (EKF) horizontal accuracy [m]
float32 position_epv             # fused (EKF) vertical accuracy [m]
bool dead_reckoning              # fused position was dead reckoning
uint32 item_count                # powerline: line count; pylon: 1
