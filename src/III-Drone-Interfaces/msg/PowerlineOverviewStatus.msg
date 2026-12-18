builtin_interfaces/Time stamp
bool valid
uint32 line_count
bool overview_in_frame
bool overview_gnss_only
string overview_source
bool persistence_file_present
string degraded_reason
iii_drone_interfaces/Powerline overview
# The runtime profile whose overview store this is, the PX4 EKF origin the
# overview above is projected into, and how the overview was captured
# (capture.captured_at is zero when nothing is stored).
string profile
iii_drone_interfaces/LocalFrameOrigin world_origin
iii_drone_interfaces/OverviewCaptureMetadata capture
