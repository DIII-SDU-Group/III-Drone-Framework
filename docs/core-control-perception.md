# Core Control And Perception Details

## 1. Package: `iii_drone_core`

`iii_drone_core` provides a shared C++ library (`iii_drone_lib`) plus multiple executable nodes.

## 2. Executable Nodes

1. `hough_transformer`
- Ingests cable camera stream.
- Publishes the angle of the detected line nearest the image centre on
  `cable_yaw_angle`, chosen by the normal-form distance
  `|x0 cos(theta) + y0 sin(theta) - rho|`. A frame with no finite line (or
  that does not convert) publishes nothing.
- Publishes status.
- Exposes start/stop `SystemCommand` service.

2. `pl_dir_computer`
- Consumes hough output and powerline estimates.
- Fuses every finite camera line direction (a Kalman filter on the line
  direction). It does not read the stored overview and does not compare
  directions with a corridor axis. Mission still checks the alignment yaw against
  the corridor (`GetGripperAlignmentYaw`, see
  [the mission layer](mission-and-behavior-layer.md)). A non-finite fused
  direction is dropped, not published.
- Publishes orientation/quaternion and status, and
  `camera_direction_status` once a second while running: `available`, or
  `unavailable: <reason>` when fewer than 3 camera line directions arrived in
  the last 3 s (`no camera line detected in the last 3.0 s (low light, or no
  cable in view)`, or `only N camera line detection(s) ... (3 needed)`).
  While it is unavailable the mission takes no cable yaw
  (`GetGripperAlignmentYaw` holds and the mission status reports it as a
  degraded reason), and the published direction is only predicted from the
  attitude. A loss is expected, not a fault: at cable contact the conductor
  fills the camera image and the Hough transform finds no line for a few
  seconds, and the cable can leave the view on approach or on Leave Cable.
  The node therefore logs the availability at INFO, one line when it is lost
  and one when it returns, at most one loss line per 10 s (a loss that starts
  sooner is logged when it outlasts the 10 s, and shorter losses are counted
  in the next loss line). The WARN belongs to `GetGripperAlignmentYaw`, which
  logs it when it actually holds.
- Exposes `SystemCommand` service.

3. `pl_mapper`
- Fuses mmWave point cloud + direction state into mapped powerline representation.
- Publishes `Powerline` and several debug point clouds.
- Exposes `PLMapperCommand` service (start/stop/pause/freeze behavior).
- Provides internal prediction loop with configurable period.

4. `trajectory_generator`
- Computes reference trajectories by jerk-bounded interpolation
  (`/control/trajectory_interpolator/*`), with the bounded positional mode for
  object tracking, a fixed-target quintic for cable takeoff and the A* + LLS
  planner for cable-aware flights (`/control/trajectory_generator/cable_aware_*`;
  the planner runs on a worker thread with a time limit and an altitude
  floor; the maneuver holds position while it plans).
- Supports different trajectory modes for maneuver contexts.

5. `maneuver_controller`
- Central maneuver action server host.
- Includes action servers for:
  - hover/hover by object/hover on cable
  - fly to position/fly to object
  - cable landing/cable takeoff
- Publishes maneuver queue/current status and references.
- Uses scheduler and combined drone awareness logic.

6. `drone_frame_broadcaster`
- Converts PX4 odometry into frame transform updates.
- Publishes liveness heartbeat topic used by supervision monitoring.

## 3. Shared Library Structure

`iii_drone_lib` contains:
- perception primitives (`Powerline`, `SingleLine`, Hough support)
- control primitives (`State`, `Reference`, trajectory/interpolator)
- maneuver framework (`maneuver_server`, scheduler, queue)
- adapters for ROS/PX4/message conversion
- utility types and timing/history helpers

## 4. Adapter Layer Role

Adapters abstract conversion between:
- internal math/state representations
- ROS2 custom interfaces (`iii_drone_interfaces`)
- PX4 message types (`px4_msgs`)

This adapter layer is heavily used by maneuver and mission logic, reducing direct message-handling noise in algorithm classes.

## 5. Control Stack Character

The control stack is action-centric and scheduler-based:
- maneuvers register, queue, execute, and report status
- reference retrieval is service-driven (`GetReference` path)
- mission layer requests high-level maneuvers; core translates into references/setpoints

## 6. Perception Stack Character

Perception stack is staged:
- image-derived orientation signal
- orientation processing/fusion
- pointcloud-based line mapping with temporal persistence and state transitions

`pl_mapper` state management appears central to mission landing workflows (explicit BT commands to start/pause/freeze/stop mapper).

### 6.1 PL mapper: one radar scan to the tracked lines

`Powerline::UpdateLines` (`src/perception/powerline.cpp`) runs once per radar
scan, on the points that passed the field-of-view gate (`min_point_dist`,
`max_point_dist`, `view_cone_slope`, in the radar frame) and the body
exclusion boxes (§6.2, in the drone frame):

1. Each point is projected onto the plane perpendicular to the power-line
   direction (from `pl_dir_computer`), so a cable is one point in that plane.
2. **Grouping.** Projected points closer than
   `/perception/pl_mapper/point_cluster_radius` to each other, directly or
   through a chain of points (single linkage), are one cable. Each group gives
   one measurement, its centroid. The radar often returns two or more points
   from one conductor in one scan: split detections, a thick conductor, a bundle
   or multipath. The radar profile reports a second object in the same range bin
   at another angle (`multiObjBeamForming`).
3. **Matching.** Each measurement-line pair closer than `matching_line_max_dist`
   is a candidate. Candidates are taken nearest first, one measurement per line
   and one line per measurement. A matched line runs its Kalman update
   (`kf_r`; `kf_q` is added on each 25 ms prediction) and its alive count
   rises by 2.
4. **New lines.** A measurement left over registers a new line, up to
   `max_lines`, unless a line lies closer than
   `/perception/pl_mapper/new_line_exclusion_radius`. In that case the
   measurement is dropped, not added to that line. A leftover measurement lost
   its line to a nearer one in the same scan, so with
   `new_line_exclusion_radius` ≤ `matching_line_max_dist` that line already had
   its one update in that scan. Each line keeps one Kalman update and one
   alive-count step per scan.

A new line starts at alive count (`alive_cnt_low_thresh` +
`alive_cnt_high_thresh`) / 2. Every scan takes 1 off each line inside the
strict field of view (`strict_*`), and a line is removed at
`alive_cnt_low_thresh`. A line is published (`powerline`, `points_est`) from
`alive_cnt_high_thresh` on. Lines outside the field of view keep their place
through the inter-line positions (`use_inter_line_positions`).

Without grouping, the extra returns of one cable each register a new line;
when that happens in every scan, the duplicate is fed, becomes visible and can
be picked as a target conductor. With the defaults below, field recordings
show as many visible lines as separate objects in each scan.

| Parameter | Default (real, sim) | 0 means |
| --- | --- | --- |
| `point_cluster_radius` | 0.6 m | no grouping, every point is a measurement |
| `new_line_exclusion_radius` | 1.0 m | every leftover measurement may register a line |

With both radii at 0 the association is exactly the one before. Both are
runtime-changeable like the other `pl_mapper` parameters and are read on
every scan.

How the defaults were chosen:

- The radar's range resolution is about 4.4 cm (a 3.4 GHz sweep). Its angular
  resolution is coarse (about 29° for the AOP array), so one conductor's
  returns spread across the cable. The angle errors are a few degrees, which at
  5–9 m is 0.4–0.7 m.
- In field recordings, the returns of one object were 0.1–0.8 m apart
  within a scan. Separate objects were 1.45 m apart or more.
  Single linkage at 0.6 m groups the chained returns of one object.
- Bundled sub-conductors, about 0.3–0.5 m apart, **merge into one cable** at
  0.6 m. Each bundle is one line at its centre, which is the intended result.
- Keep `point_cluster_radius` below half the narrowest phase spacing, so that
  one stray point between two phases cannot chain them. Keep
  `new_line_exclusion_radius` below the narrowest phase spacing, minus the
  line-estimate error, and at most `matching_line_max_dist`. On a line whose
  phases are closer than about 1.2 m, lower both. A real neighbouring
  conductor that never appears as a line is the sign that a radius is too
  large.

Grouping comes before matching, and line identities are unchanged.
`SelectTargetLine`, the overview capture's stability gate (the same visible
line ids in consecutive samples) and `CombinedDroneAwarenessHandler` (the
target and on-cable line by id) only see fewer duplicate lines. A duplicate
that already exists gets no more measurements while its cable's group feeds
the nearer line. It ages out in view.

### 6.2 Radar returns from the aircraft itself

The radar sees parts of the aircraft in every scan at fixed positions: the
gripper (0.25–0.30 m from the radar) and the two GNSS antennas with their
masts (0.42–0.47 m), often 30–65 % of all returns. A `min_point_dist` large
enough to remove them (0.5 m) also removes the cable during the last half
metre before the latch.

`/perception/pl_mapper/body_exclusion_boxes` drops them before the mapper
(`FilterRadarScan`, `src/perception/body_exclusion_filter.cpp`): axis-aligned
boxes in the drone frame, which the airframe does not move in, 6 values each,
`[min_x, min_y, min_z, max_x, max_y, max_z]`. The tracked boxes were measured
from flight recordings through the recorded radar mount, with 3–5 cm margins:

| Box | x (m) | y (m) | z (m) |
| --- | --- | --- | --- |
| gripper | −0.12 … 0.12 | −0.07 … 0.10 | 0.03 … 0.25 |
| front GNSS antenna and mast | 0.04 … 0.36 | −0.12 … 0.08 | 0.13 … 0.40 |
| rear GNSS antenna | −0.38 … −0.16 | −0.07 … 0.12 | 0.03 … 0.40 |

During a cable landing the conductor lies across the drone (along y) above
the gripper, and its nearest returns are straight above the radar, at
y ≈ −0.24 m, outside every box. In cable landings the cable's returns come
down to 0.13–0.16 m above the drone's origin, 0.13 m from the radar, until the
latch. So `min_point_dist` is 0.1 m in `real` and
the cable stays visible to the gripper. A change of the airframe (antenna,
gripper or radar position) needs new boxes: record the radar on the ground
with nothing above it, transform the returns closer than 0.6 m into the drone
frame and box their cells. A malformed list (not 6 values per box, a minimum
above its maximum) fails the mapper's configure step; at run time the mapper
keeps the boxes it has and logs the error. An empty list is no box.

`strict_min_point_dist` stays 0.5 m: a line closer than it never ages out.

### 6.3 What the published lines are

`Powerline.estimate` says what the PL mapper's lines are, from its state:

| Mapper state | `estimate` | Lines |
| --- | --- | --- |
| Running, a scan fused within 1 s | `ESTIMATE_MEASURED` | follow the radar |
| Running, no scan for over 1 s | `ESTIMATE_PREDICTED` | moved with the odometry only |
| Paused | `ESTIMATE_PREDICTED` | world-fixed, moved with the odometry |
| Frozen | `ESTIMATE_FROZEN` | fixed relative to the drone; right only on the cable |
| Stopped (Idle) | `ESTIMATE_NONE` | none |

`last_measurement_stamp` is the last radar scan fused into the lines. The
mapper still publishes held lines, because the on-cable manoeuvres need the
frozen line and the cable take-off needs the paused one. Nothing that detects,
selects or captures a conductor takes them as current:
`VerifyPowerlineDetected` and `SelectTargetLine` fail on them, the overview
capture waits for measured samples, the Runtime reports the live lines as
`held (frozen)` or `held (predicted)` (and refuses a capture), the map shows
no live lines.
`CombinedDroneAwarenessHandler` keeps tracking the active target through them
(that is what holding the lines is for). Its on-cable check (a line within
`/control/maneuver_controller/on_cable_max_euc_distance` of the gripper) counts
a frozen line only with a confirmed gripper latch: a frozen line stays next to
the gripper wherever the drone goes, so on its own it is no perch (a frozen
mapper left behind by a finished mission would otherwise report "on cable" on
the ground and refuse the takeoff). Measured and predicted lines
count by their distance. With `use_gripper_status_condition` (true in every
tracked set) a confirmed latch puts the vehicle on the cable by itself.
Publishers that do not set the field,
and recordings made before it existed, read `ESTIMATE_UNSPECIFIED` and are
taken as they come.

Storing an overview only stores it: neither the Runtime nor the overview provider sends the mapper a
command, and the mapper keeps running (or stays as it was).

### 6.4 When perception runs

The mapper (and with it the Hough transformer and the direction computer)
runs only while a mission or the operator needs it:

- a mission that declares the `perception` capability starts it itself
  (`PLMapperCommand start`), and every end of the mission (completion, a mode
  failure, a deactivation, Mission Exit) stops a mapper the mission left
  running, paused or frozen (Idle). The one exception is a mapper frozen while
  the vehicle is perched with a confirmed latch (Core's awareness: on the cable
  and latched): it is kept for the on-cable manoeuvres and stopped as soon as
  the vehicle is no longer perched. The mission executor checks this every
  0.5 s (`SettlePlMapperAtMissionEnd`), but only while nothing else owns
  control (`pl_mapper_end_gate.hpp`): no mission is active, no Custom
  Operation owns control (its mode active, or an operation running), and no
  maneuver that uses the line (fly-to-object, hover-by-object, cable landing,
  cable takeoff, hover on cable) is running or queued. While one does, the
  mapper is theirs: a cable takeoff from a Custom Operation after
  reach-cable-simple-test keeps the held line until it finishes, and the
  mapper is stopped once the operator leaves the Custom Operation. An unknown
  (missing or over 3 s old) Custom Operation or maneuver status leaves the
  mapper alone;
- a mission without it stops a mapper left running when it starts
  (`MissionStartStopsPlMapper`), so no stale mapper feeds it phantom lines;
- the overview capture does not start, stop or freeze it: the operator starts it before storing, and it keeps running
  after the overview is stored;
- an operator starts and stops it from the GUI or CLI (refused during a
  mission).

A mapper command that cannot reach the Hough transformer or the direction
computer is logged; it does not end the mapper process.

## 7. Stored Overviews (Mission Package)

The PL mapper's live powerline estimate is in the `world` frame, PX4's local
frame about its EKF origin (x north, y west, z up). The stored overviews made
from it live in `iii_drone_mission`, in `powerline_overview_provider` and
`pylon_overview_provider`. They store the powerline overview and the pylon
endpoints in WGS84 per runtime profile, and project them into the current PX4
origin's world frame on every read, with PX4's own map projection. The
mission's waypoint providers and VerifyPowerlineDetected check that origin
again at use time. The overview is captured by the operator from the GUI's Perception page (RTK
fixed on the `real` profile), from the mapper's measured lines after a
stability gate (the same visible line ids in consecutive samples); `iii
overview status|clear` shows or removes the stored overviews. See the
[mission layer](mission-and-behavior-layer.md).


## Object maneuver heading under the conductor

Fly-to-object and hover-by-object command the perceived cable axis as their
yaw at every update, at its direction nearest the current heading (a cable
has no direction: at most a quarter turn). The cable direction changes as the
drone gets closer to the line, and the maneuvers keep adjusting to it. Mission
still guards the alignment it hands to these maneuvers: `GetGripperAlignmentYaw`
takes no live cable axis further than
`/behavior/gripper_alignment_corridor_tolerance_rad` from the stored corridor
axis and none while the camera direction is unavailable. The sensing-position
turn folds to the cable axis (at most 90 degrees), and CableLanding keeps its
own line-PID heading control and its maximum initial yaw error check.

## Object targets and their reference frame

A fly-to-object, hover-by-object or cable-landing goal carries a `Target`:
the object (`target_type` 1 is a cable, `target_id` its line id), a
`reference_frame_id` and a `target_transform`, which is the object's pose
relative to that frame at the target. `CombinedDroneAwarenessHandler::
ComposeObjectTargetTransform` turns it into the drone's target pose
(`object_target_frame.hpp`): the frame's fixed offset from the drone is
applied, so the target is a fixed point relative to the object, never a
function of where the drone is.

**Only drone-fixed frames**: the drone frame, or a
frame fixed to it (its TF parent chain reaches the drone frame, e.g.
`cable_gripper`). An empty frame is the drone frame, and every target source
defaults to it: the mission trees' `TargetProvider`, the Mission Custom
Operation node, the GUI Operations page (which offers no frame choice for
object targets). Any other frame is refused with the
reason "object target reference frame '...' is not fixed to the drone":
Core's FlyToObject and HoverByObject goal validation refuses it (a
hover-by-object does not fall back to a hover for it), the Mission Custom
Operation node refuses `world` before dispatching.

**Minimum stand-off.** The stand-off is the length of the `target_transform`
translation. FlyToObject and HoverByObject refuse a goal whose stand-off is
under `/control/maneuver_controller/object_min_standoff_m` (default 0.5 m,
read at every goal): "the target is X m from the object ...: an object target
needs a stand-off of at least ... m". A zero transform would put the aircraft
on the object. The schema keeps the minimum at or below
`/behavior/target_cable_distance` (1.5 m), the trees' own stand-off, so the
trees' object maneuvers always pass it. Every path to the maneuvers passes
this check (the Runtime API, the trees); the Custom Operation result
carries the reason ("fly_to_object rejected: ...").

Position goals (fly-to-position, cable-aware fly-to-position, waypoint paths)
transform a drone-frame target into the world once, when the maneuver starts,
and fly that fixed point.
