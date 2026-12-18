uint8 DRONE_LOCATION_UNKNOWN = 0
uint8 DRONE_LOCATION_ON_GROUND = 1
uint8 DRONE_LOCATION_IN_FLIGHT = 2
uint8 DRONE_LOCATION_ON_CABLE = 3

iii_drone_interfaces/State state

bool armed
bool offboard

bool has_target
iii_drone_interfaces/Target target
bool target_position_known

uint8 drone_location

int32 on_cable_id

float32 ground_altitude_estimate
float32 ground_altitude_estimate_amsl

bool gripper_open

# Gripper evidence from the charger/gripper board, which reports its status
# at 1 Hz. gripper_latched: the board reported CLOSED (latched on a conductor)
# in a frame received at most 2.5 s ago. A missing or older status is unknown
# and never latched. gripper_open keeps the last reported state (open when
# none) for the maneuvers that only need it.
bool gripper_latched
# Age of the last board gripper status frame at publication; -1 when none.
float32 gripper_status_age_s

# Normalized thrust the vehicle hovers at, measured in steady free flight
# (HoverThrustMeter); NaN until measured.
float32 measured_hover_thrust
