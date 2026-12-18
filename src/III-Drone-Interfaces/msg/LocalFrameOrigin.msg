# The PX4 EKF origin (vehicle_local_position ref_*) the III world frame is
# derived from: world x = local north, y = -local east (west), z = altitude
# AMSL - ref_alt (up). PX4 maps between WGS84 and its local frame with an
# azimuthal equidistant projection about (ref_lat, ref_lon), Earth radius
# 6371000 m.
#
# The identity of the frame is the whole tuple: PX4 moves the origin on its
# first GNSS fix, after a flight-controller reboot, and on
# SET_GPS_GLOBAL_ORIGIN. World coordinates from two different origins are not
# comparable. valid is false when PX4 has no global origin (xy_global or
# z_global false, ref_timestamp 0) or the PX4 sample is missing or stale.
bool valid
uint64 ref_timestamp    # PX4 time the origin was set [us since PX4 boot]
float64 ref_lat         # [deg]
float64 ref_lon         # [deg]
float32 ref_alt         # AMSL [m]
