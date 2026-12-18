from pathlib import Path
import re


PACKAGE_ROOT = Path(__file__).resolve().parents[1]


def _extract_list(name: str) -> list[str]:
    content = (PACKAGE_ROOT / "CMakeLists.txt").read_text()
    match = re.search(rf"set\({name}\s+(.*?)\)", content, re.DOTALL)
    assert match, f"Could not find CMake list {name}"
    entries = []
    for line in match.group(1).splitlines():
      line = line.strip()
      if line:
          entries.append(line)
    return entries


def test_all_interface_files_are_declared():
    declared = set(_extract_list("msgs") + _extract_list("actions") + _extract_list("srvs"))
    on_disk = {
        str(path.relative_to(PACKAGE_ROOT))
        for path in PACKAGE_ROOT.glob("msg/*.msg")
    } | {
        str(path.relative_to(PACKAGE_ROOT))
        for path in PACKAGE_ROOT.glob("action/*.action")
    } | {
        str(path.relative_to(PACKAGE_ROOT))
        for path in PACKAGE_ROOT.glob("srv/*.srv")
    }

    assert declared == on_disk


def test_package_exports_rosidl_interface_group():
    package_xml = (PACKAGE_ROOT / "package.xml").read_text()
    assert "<member_of_group>rosidl_interface_packages</member_of_group>" in package_xml


def test_interface_package_declares_generation_dependencies():
    package_xml = (PACKAGE_ROOT / "package.xml").read_text()

    for dependency in [
        "<build_depend>rosidl_default_generators</build_depend>",
        "<exec_depend>rosidl_default_runtime</exec_depend>",
        "<test_depend>ament_cmake_pytest</test_depend>",
    ]:
        assert dependency in package_xml


def test_interface_manifest_has_messages_and_services():
    message_files = sorted(path.name for path in (PACKAGE_ROOT / "msg").glob("*.msg"))
    service_files = sorted(path.name for path in (PACKAGE_ROOT / "srv").glob("*.srv"))

    assert "CombinedDroneAwareness.msg" in message_files
    assert "SystemHealthStatus.msg" in message_files
    assert "MissionModeStatus.msg" in message_files
    assert "MissionModeRegistryEntry.msg" in message_files
    assert "CustomOperationModeStatus.msg" in message_files
    assert "SubsystemHealthStatus.msg" in message_files
    assert "ReferenceTrajectory.msg" in message_files
    assert "SystemCommand.srv" in service_files
    assert "UpdatePowerlineOverview.srv" in service_files
    assert "GetMissionCatalog.srv" in service_files
    assert "SelectMissionCatalogEntry.srv" in service_files
    assert "ApplyConfigurationTransaction.srv" in service_files
    assert "GetConfigurationSession.srv" in service_files
    assert "GetConfigurationJournal.srv" in service_files
    assert "GetParameterFile.srv" in service_files
    assert len(message_files) >= 10
    assert len(service_files) >= 10


def test_configuration_transaction_services_are_versioned_json_envelopes():
    apply_contract = (PACKAGE_ROOT / "srv" / "ApplyConfigurationTransaction.srv").read_text()
    status_contract = (PACKAGE_ROOT / "srv" / "GetConfigurationSession.srv").read_text()

    for field in ("string request_json", "bool success", "string message", "string result_json"):
        assert field in apply_contract
    for field in ("bool success", "string message", "string session_json"):
        assert field in status_contract

    journal_contract = (
        PACKAGE_ROOT / "srv" / "GetConfigurationJournal.srv"
    ).read_text()
    file_contract = (PACKAGE_ROOT / "srv" / "GetParameterFile.srv").read_text()
    for field in ("string request_json", "string journal_json"):
        assert field in journal_contract
    for field in ("string file", "string parameter_yaml", "string content_sha256"):
        assert field in file_contract


def test_simulation_ground_truth_interfaces_encode_required_alignment_and_classes():
    required = {
        "SimulatorDroneState.msg": [
            "std_msgs/Header header", "string source_link_name",
            "geometry_msgs/Pose pose_world", "geometry_msgs/Twist twist_world",
        ],
        "RadarPointSource.msg": [
            "uint8 VALID_PHYSICAL_CONDUCTOR=1", "uint8 PHANTOM=2",
            "uint8 CLUTTER_NO_PHYSICAL_SOURCE=3", "uint32 source_point_index",
            "string physical_conductor_id", "geometry_msgs/Point ideal_generating_point_world",
            "geometry_msgs/Point nearest_physical_point_world",
        ],
        "RadarScanGroundTruth.msg": ["uint64 scan_sequence", "RadarPointSource[] points"],
        "CameraFrameGroundTruth.msg": [
            "uint64 frame_sequence", "uint32 image_width", "uint32 image_height",
            "CameraConductorVisibility[] conductors",
        ],
        "StaticConductorGeometry.msg": ["ConductorGeometry[] conductors"],
    }
    for filename, fragments in required.items():
        content = (PACKAGE_ROOT / "msg" / filename).read_text()
        for fragment in fragments:
            assert fragment in content


def test_gui_v2_health_messages_cover_required_status_fields():
    required_fields = {
        "SystemHealthStatus.msg": [
            "bool daemon_ready",
            "bool runtime_booted",
            "bool system_active",
            "string[] degraded_reasons",
            "iii_drone_interfaces/SubsystemHealthStatus[] subsystems",
        ],
        "MissionModeStatus.msg": [
            "string active_catalog_id",
            "string catalog_hash",
            "string active_entry_hash",
            "string default_catalog_id",
            "string configuration_profile",
            "bool temporary_override",
            "bool catalog_ready",
            "bool required_modes_registered",
            "iii_drone_interfaces/MissionModeRegistryEntry[] modes",
            "string owned_mode",
            "string control_owner",
        ],
        "MissionModeRegistryEntry.msg": [
            "string mode_key",
            "string display_name",
            "uint8 mode_id",
            "bool mode_id_valid",
            "bool tree_running",
            "bool tree_finished",
            "bool tree_success_valid",
            "string degraded_reason",
        ],
        "CustomOperationModeStatus.msg": [
            "bool custom_operation_modes_registered",
            "string active_operation",
            "string owned_mode",
            "string control_owner",
        ],
        "SubsystemHealthStatus.msg": [
            "builtin_interfaces/Time source_stamp",
            "bool ready",
            "bool degraded",
            "string[] degraded_reasons",
        ],
    }

    for filename, fields in required_fields.items():
        content = (PACKAGE_ROOT / "msg" / filename).read_text()
        for field in fields:
            assert field in content


def test_maneuver_reference_stream_contract_is_explicit():
    required_fields = {
        "ManeuverReferenceStream.msg": [
            "string stream_id",
            "uint64 sequence",
            "builtin_interfaces/Time produced_at",
            "builtin_interfaces/Time valid_until",
            "float64 trajectory_time_s",
            "uint8 state",
            "bool is_valid",
            "iii_drone_interfaces/Reference reference",
        ],
        "ManeuverReferenceAck.msg": [
            "string stream_id",
            "uint64 last_applied_sequence",
            "builtin_interfaces/Time applied_at",
            "iii_drone_interfaces/State vehicle_state",
            "uint8 consumer_status",
        ],
    }
    for filename, fields in required_fields.items():
        content = (PACKAGE_ROOT / "msg" / filename).read_text()
        for field in fields:
            assert field in content

    for filename in [
        "PauseReferenceStream.srv",
        "RebaseReferenceStream.srv",
        "CommitReferenceStream.srv",
    ]:
        assert (PACKAGE_ROOT / "srv" / filename).exists()

    commit_contract = (PACKAGE_ROOT / "srv" / "CommitReferenceStream.srv").read_text()
    assert "string stream_id" in commit_contract
    assert "uint64 prepared_sequence" in commit_contract


def test_mission_exit_contract_is_explicit():
    release = (PACKAGE_ROOT / "srv" / "ReleaseConsumerControl.srv").read_text()
    for fragment in [
        "string producer_epoch",
        "uint64 last_request_counter",
        "uint8 reason",
        "uint8 px4_nav_state",
        # Every release names its real cause and the real PX4 state (or says
        # it is unknown): a Custom Operation deactivation or a Land handoff
        # is not a Mission Exit, and nav_state 0 is Manual, not "unknown".
        "uint8 REASON_FRESH_RUN=4",
        "uint8 REASON_MODE_DEACTIVATED=5",
        "uint8 REASON_PX4_HANDOFF=6",
        "uint8 REASON_CABLE_LATCH_LOST=7",
        "uint8 NAV_STATE_UNKNOWN=255",
        "bool accepted",
        "uint32 cleared_queued_count",
        "uint32 released_active_count",
        "uint32 retired_owner_count",
    ]:
        assert fragment in release

    status = (PACKAGE_ROOT / "msg" / "MissionModeStatus.msg").read_text()
    for fragment in [
        "string exit_reason",
        "uint8 exit_px4_nav_state",
        "builtin_interfaces/Time exit_stamp",
        # The persisted mission selection (drone state).
        "string selection_source",
        "string selection_note",
        "bool selection_persisted",
        "string selection_store",
        "string last_selection_refusal",
        "builtin_interfaces/Time last_selection_refusal_stamp",
    ]:
        assert fragment in status


def test_arming_authority_contract():
    """The arming authority's hold service and status (docs/runtime-launch-and-node-graph.md)."""
    hold = (PACKAGE_ROOT / "srv" / "SetArmingHold.srv").read_text()
    request, response = hold.split("---")
    for field in ("uint8 OP_HOLD = 0", "uint8 OP_RELEASE = 1", "uint8 op", "string owner", "string reason",
                  "float64 ttl_s"):
        assert field in request
    for field in ("bool accepted", "string message", "float64 ttl_s", "bool px4_registered"):
        assert field in response
    status = (PACKAGE_ROOT / "msg" / "ArmingAuthorityStatus.msg").read_text()
    for field in ("bool px4_registered", "uint32 px4_requests", "bool arming_denied",
                  "iii_drone_interfaces/ArmingHold[] holds"):
        assert field in status
    entry = (PACKAGE_ROOT / "msg" / "ArmingHold.msg").read_text()
    for field in ("string owner", "string reason", "float64 expires_in_s", "bool reported_to_px4"):
        assert field in entry
