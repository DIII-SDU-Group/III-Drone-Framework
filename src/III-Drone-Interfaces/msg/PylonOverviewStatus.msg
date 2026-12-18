builtin_interfaces/Time stamp
bool valid
uint32 pylon_count
int32[] pylon_ids
bool overview_in_frame
bool overview_gnss_only
string overview_source
bool persistence_file_present
string degraded_reason
iii_drone_interfaces/PylonOverview overview
# The runtime profile whose overview store this is, and how each endpoint
# was captured (in the order of overview.pylons).
string profile
iii_drone_interfaces/OverviewCaptureMetadata[] captures
