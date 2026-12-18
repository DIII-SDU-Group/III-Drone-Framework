# III-Drone Documentation

Reference documentation for the III-Drone stack. Start with the
[repository README](../README.md) for the overview, the hardware and the
quick start; each package also has its own README under `src/` or `tools/`.

## Build, development and testing

- [Build and environments](build-and-environments.md): the devcontainer,
  environment profiles, builds and the ARM64 cross-build.
- [Development commands and the III CLI](host-development-commands.md):
  `./iii-dev` and everyday `iii` commands for SIM and HIL.
- [Testing](testing.md): the III test suite (FAST and FULL), targeted package
  tests, frontend tests and the SIM/HIL endurance and rehearsal runs.
- [Logging conventions](logging-conventions.md): what III logs at which level
  and rate, and the logging lint.

## Runtime

- [Runtime launch and node graph](runtime-launch-and-node-graph.md): the
  supervised ROS graph per profile, boot-level entities and the arming
  authority.
- [Supervision and process management](supervision-and-process-management.md):
  the system daemon, lifecycle orchestration, services, auto-boot and
  recovery.
- [Configuration system](configuration-system.md): the parameter server,
  schema, tracked parameter sets, runtime profiles and parameter writes.
- [Flight data](flight-data.md): per-flight records (rosbag, III logs, PX4
  logs) and `iii flight-data`.
- [Live visualization](live-visualization.md): `iii viz`, RViz views of live
  topics and replay of pulled flights.

## Autonomy

- [Core control and perception](core-control-perception.md): the radar
  power-line mapper, line direction, trajectory generation and maneuvers.
- [Maneuver action lifecycle](maneuver-action-lifecycle-contract.md): the
  maneuver states, terminal holds, conductor guards, cable-aware planning and
  reason codes.
- [Mission and behavior layer](mission-and-behavior-layer.md): the mission
  executor, PX4 external modes, behavior trees, routes and the mission catalog.
- [Interfaces reference](interfaces-reference.md): the ROS messages, services
  and actions.
- [Charger/gripper safety](charger-gripper-safety.md): how the stack keeps a
  perched aircraft on the cable, the operator and bench overrides and the
  bench test.

## Simulation and PX4

- [Simulation and PX4 integration](simulation-and-px4-integration.md): Gazebo,
  PX4 SITL and the HIL topology.
- [PX4 HIL Ethernet baseline](px4-hil-ethernet-baseline.md): the one-time
  physical-PX4 HIL transport setup.
- [PX4 parameter baselines](px4-parameter-baselines.md): per-profile PX4
  parameters, `iii px4 param-baseline` and adopting the flight controller's
  values.

## Aircraft and ground computer

- [Host provisioning](host-provisioning.md): preparing the Pi, `iii host
  provision` and `iii deploy dev`.
- [Pi, PX4, and HIL links](deployment-hardware-roles.md): network links and the
  stack ROS domain.
- [OptiTrack profile](opti-track-profile.md): indoor flight on motion capture.
- [Ground computer installation](ground-computer-installation.md): installing
  the GUI, the CLI and QGroundControl, host routing and local operation
  records.
- [Ground control and operator tools](ground-control-and-operator-tools.md):
  the GUI and the operator commands.

Deployment is developer-first: ordinary SSH, rsync, an editable Pi workspace,
a cached ARM64 cross-build on the development computer and normal systemd
services. Deployment never arms the vehicle or writes PX4 firmware or
parameters.
