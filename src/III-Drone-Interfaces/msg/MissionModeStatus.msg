builtin_interfaces/Time stamp

uint8 MISSION_STATE_UNKNOWN = 0
uint8 MISSION_STATE_IDLE = 1
uint8 MISSION_STATE_READY = 2
uint8 MISSION_STATE_ACTIVE = 3
uint8 MISSION_STATE_PAUSED = 4
uint8 MISSION_STATE_COMPLETED = 5
uint8 MISSION_STATE_DEGRADED = 6
uint8 MISSION_STATE_ERROR = 7

uint8 mission_state
string mission_state_label
string active_catalog_id
string catalog_hash
string active_entry_hash
string active_specification_asset_id
string[] active_behavior_tree_asset_ids
string default_catalog_id
string configuration_profile
string classification
string[] compatible_profiles
bool temporary_override

# The mission selection is drone state, persisted on the vehicle
# (docs/mission-and-behavior-layer.md, "Mission selection"). The executor keeps
# the selected entry (catalog ID and entry hash) in its state file and restores
# it at every start while that entry is installed with the same entry hash.
# selection_source:
#   "default"  the profile default; no selection is stored
#   "selected" an operator selected it since this executor started
#   "restored" restored from the state file at start
#   "fallback" the stored selection could not be restored: the profile
#              default runs and selection_note says why
string selection_source
string selection_note             # why it fell back, or why a selection was not stored; empty otherwise
bool selection_persisted          # the state file holds the active selection (true for the default when nothing is stored)
string selection_store            # the state file (for operators and logs)
# The last selection the executor refused, and why (empty: none since it started).
string last_selection_refusal
builtin_interfaces/Time last_selection_refusal_stamp
bool experimental
string experimental_warning
bool catalog_ready
string catalog_error
bool mission_active

bool required_modes_registered
string[] required_modes
string[] registered_modes
iii_drone_interfaces/MissionModeRegistryEntry[] modes
iii_drone_interfaces/MissionIntentStatus[] intents
iii_drone_interfaces/InspectionStartEligibility inspection_start_eligibility
string owned_mode
string control_owner

# Capabilities beyond flight control the selected mission needs (payload,
# perception, overview) and those of them that are not active now. While one
# is missing the executor refuses to select or start the mission (Runtime,
# III Mission on the RC switch, a QGC mode selection); capability_reason says
# which provider nodes are down. Empty lists for a flight-basics mission.
string[] required_capabilities
string[] missing_capabilities
string capability_reason

# Last Mission Exit: PX4 took command authority away from the mission
# executor (operator mode change, stick override or failsafe). Empty when no
# run of this mission process has exited that way. exit_px4_nav_state is 255
# when the executor had not seen PX4's navigation state yet.
string exit_reason
uint8 exit_px4_nav_state
builtin_interfaces/Time exit_stamp

# Last cancelled mission start: PX4 left III Mission (the RC switch's Mission
# position) during its 1 s hold, before the selected mission started (the
# pilot flicked the switch back). Zero start_cancelled_stamp when none in this
# mission process; start_cancelled_px4_nav_state is PX4's mode after it left
# (255 when not known).
string start_cancelled_mission_id
float32 start_cancelled_elapsed_s
uint8 start_cancelled_px4_nav_state
builtin_interfaces/Time start_cancelled_stamp

bool ready
bool degraded
string degraded_reason
string[] degraded_reasons
