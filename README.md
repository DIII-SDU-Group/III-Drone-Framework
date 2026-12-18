# III-Drone

III-Drone is a ROS 2 Jazzy software stack for an autonomous power-line
inspection and charging drone. The aircraft detects and maps overhead
conductors with an mmWave radar and a cable camera, flies inspection routes
around them, lands on a conductor with a magnetic charger/gripper, charges
from the line, and takes off again. The stack runs onboard a Raspberry Pi 5
next to a PX4 flight controller, and in simulation (Gazebo and PX4 SITL) on a
development computer.

This repository is a monorepo: all III packages live here, and the external
libraries and forks the stack builds on are git submodules.

> **Safety disclaimer.** This is research software for an experimental
> aircraft. It is provided "as is", without warranty of any kind (see
> [LICENSE](LICENSE)). Flying it can damage property and injure people. Fly
> only where it is legal, with a qualified safety pilot holding RC override,
> and verify every change in simulation first. Nothing in this repository
> authorizes a flight; you are responsible for the safe operation of your
> aircraft.

## Architecture

| Domain | Package | Role |
| --- | --- | --- |
| Interfaces | `src/III-Drone-Interfaces` (`iii_drone_interfaces`) | ROS messages, services and actions shared by all packages |
| Contracts | `src/III-Drone-Contracts` (`iii_drone_contracts`) | ROS-free Pydantic contracts for the operator/runtime boundary, with generated TypeScript types |
| Configuration | `src/III-Drone-Configuration` (`iii_drone_configuration`) | Parameter server, schema, tracked default parameter sets and runtime profiles |
| Core | `src/III-Drone-Core` (`iii_drone_core`) | Perception (radar power-line mapper, Hough line direction), trajectory generation, maneuver action servers, flight recorder, OptiTrack pose relay |
| Mission | `src/III-Drone-Mission` (`iii_drone_mission`) | Behavior-tree mission executor, PX4 external modes, mission catalog, stored overviews |
| Supervision | `src/III-Drone-Supervision` (`iii_drone_supervision`) | System daemon: launch graph, lifecycle orchestration, services, flight data, live visualization |
| Runtime | `src/III-Drone-Runtime` (`iii_drone_runtime`) | Runtime API on the aircraft (HTTP), PX4 link, gates for operator commands |
| Ground control | `src/III-Drone-GC` (`iii_drone_gc`) | Operator GUI (React frontend and proxy) |
| Simulation | `src/III-Drone-Simulation` (`iii_drone_simulation`) | Gazebo worlds, drone model, simulated sensors and charger/gripper board, PX4 SITL glue |
| CLI | `tools/III-Drone-CLI` (`iii`) | The operator and developer command line: bringup, deployment, provisioning, PX4 parameters, flight data |

```text
 ground computer                         aircraft (Raspberry Pi 5)                      flight controller
 GUI / iii CLI / QGC  --Wi-Fi/HTTP-->    Runtime API, system daemon                     PX4
                                         Supervision -> Core, Mission,  --Ethernet-->   uXRCE-DDS client,
                                         Configuration, charger/gripper   (DDS, MAVLink) external modes
 QGC <------------------------- telemetry radio ------------------------------------>   PX4
```

The system daemon owns the ROS 2 process graph
(`src/III-Drone-Supervision/iii_drone_supervision/system_spec.py`) and is
driven through the `iii` CLI and the GUI. See
[Runtime launch and node graph](docs/runtime-launch-and-node-graph.md).

### External submodules

Listed with their pinned commits in [`deps/external-repos.txt`](deps/external-repos.txt):
PX4-Autopilot, BehaviorTree.CPP and BehaviorTree.ROS2, px4-ros2-interface-lib,
px4_msgs, Micro-XRCE-DDS-Agent, micro-ROS-Agent, micro_ros_msgs,
dynamic_message_introspection, the IWR6843AOP radar driver, the
[magnetic charger/gripper driver](https://github.com/DIII-SDU-Group/magnetic-charger-gripper-ros2)
and the Gazebo simulation assets.

## Hardware

- Quadrotor (X) airframe with a PX4 flight controller, dual RTK GNSS
  (moving base and rover), RC receiver and telemetry radio.
- Raspberry Pi 5 (Ubuntu 24.04, arm64) as companion computer, connected to the
  flight controller over Ethernet (uXRCE-DDS and MAVLink).
- TI IWR6843AOP mmWave radar for conductor detection, a USB cable camera
  for the conductor's direction, and the magnetic charger/gripper board on USB
  serial.
- A Linux x86_64 ground computer for the GUI, the CLI and QGroundControl.

Device names are bound by udev rules in
[`deployment/hardware/`](deployment/hardware/); the link layout is in
[Pi, PX4, and HIL links](docs/deployment-hardware-roles.md).

## Runtime profiles

| Profile | Where | What |
| --- | --- | --- |
| `sim` | devcontainer on the development computer | Full stack against Gazebo and PX4 SITL, simulated sensors and charger/gripper board |
| `hil` | Pi + development computer | The onboard stack on the Pi against PX4 SITL and Gazebo on the development computer (no propulsion battery) |
| `real` | Pi on the aircraft | Outdoor flight with GNSS, radar, camera and charger/gripper |
| `opti_track` | Pi on the aircraft | Indoor flight on motion capture, reduced graph without payload or perception ([OptiTrack profile](docs/opti-track-profile.md)) |

## Quick start (simulation)

Requirements: Linux x86_64, Docker, and a GPU-capable desktop for Gazebo.

```bash
git clone --recurse-submodules https://github.com/DIII-SDU-Group/III-Drone-Framework.git
cd III-Drone-Framework
python3 scripts/install_gc.py --profile dev
./iii-dev stack start                  # devcontainer, build, SIM, GUI
./iii-dev stack status
iii system attach                      # tmux view of the running stack
./iii-dev stack stop
```

Inside the devcontainer the same runtime is driven with `iii system boot`,
`iii system start`, `iii system status` and `iii system shutdown`. See
[Build and environments](docs/build-and-environments.md) and
[Development commands](docs/host-development-commands.md).

On the aircraft, provision the Pi with `iii host provision` and deploy a
checkout with `iii deploy dev --host <pi> --build --restart`
([Host provisioning](docs/host-provisioning.md)).

## Documentation

The [documentation index](docs/README.md) lists the reference documentation;
each package has its own README.

## Citation

If you use III-Drone in academic work, please cite:

```bibtex
@misc{iii_drone,
  title  = {III-Drone: an autonomous power-line inspection and charging drone stack},
  author = {{Drone Infrastructure Inspection and Interaction Group}},
  year   = {2026},
  note   = {TODO: replace with the publication reference},
  url    = {https://github.com/DIII-SDU-Group/III-Drone-Framework}
}
```

## License

MIT, see [LICENSE](LICENSE). The external submodules keep their own licenses.
