builtin_interfaces/Time stamp
iii_drone_interfaces/SingleLine[] lines
iii_drone_interfaces/ProjectionPlane projection_plane

# What the lines are: the PL mapper's state when it published them. Only
# ESTIMATE_MEASURED lines follow radar returns. A held estimate (PREDICTED,
# FROZEN) is not a current detection: whatever detects, selects or captures a
# conductor (mission conditions, the overview capture, the operator's live
# view) must not take it as one. Tracking an already selected target may use
# it: on the cable (FROZEN) and when leaving it (PREDICTED) the mapper holds
# the lines on purpose.
# Not stated by other publishers (the stored overview, tests, recordings made
# before this field existed).
uint8 ESTIMATE_UNSPECIFIED = 0
# Running: radar returns are fused into the lines.
uint8 ESTIMATE_MEASURED = 1
# Paused: no radar input; world-fixed lines moved with the odometry.
uint8 ESTIMATE_PREDICTED = 2
# Frozen: lines held fixed relative to the drone (valid only on the cable).
uint8 ESTIMATE_FROZEN = 3
# Stopped (Idle): no lines.
uint8 ESTIMATE_NONE = 4
uint8 estimate

# The last radar scan fused into these lines; zero when none since the
# mapper's last reset.
builtin_interfaces/Time last_measurement_stamp
