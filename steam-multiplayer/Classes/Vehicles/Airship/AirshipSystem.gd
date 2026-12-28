@icon("uid://dkaeqim7alm7m")

extends AnimatableBody3D
class_name Airship

@export_group("Physical Parts")
#region Airship Parts
@export_subgroup("Airship Parts")
## Throttle lever speeds up or slows down the airship. There is no fine control over it as it is split
## into 9 set speeds.
@export var throttle: Valve

## The gas valve allows the player to control the airship's ascension, but it'll be a slow process.
@export var gas_valve: Valve
## The vent valve only allows the player to decrease, and once gas is vented you cannot get it back.
@export var vent_valve: Valve

## The helm allows the player to steer the airship.
@export var helm: Helm
## The helm angle dictates how far the helm can rotate left and right before being locked.
@export var helm_angle: float = 360
#endregion



@export_group("Stats")
#region Lift Stats
@export_subgroup("Lift")
## Minimum lift force the airship can apply. This should be lower than the amount necessary to stabilise it
## to allow the airship to go down when the gas is lowered. The lower this number, the faster the airship
## will sink.
@export var min_lift_force: float = 9700
## Maximum lift force the airship can apply. This should be higher than the amount necessary to stabilise it
## to allow the airship to go up when the gas is increased. The higher this number the faster the airship 
## will go up.
@export var max_lift_force: float = 9996
#endregion
#region Capacity Stats
@export_subgroup("Capacity")
## Maximum capacity in kilograms the airship can lift.
@export var max_capacity: float = 500
## The extra lift allows for the airship to lift when the current capacity matches the maximum capacity, since
## by then the airship velocity won't be enough to overcome gravity.
@export var lift_grace: float = 50
#endregion
#region Speed Stats
## Speed when the telegraph goes into the OVERDRIVE wedge. Consumes more fuel and (Still in progress, wont
## be finished for a while).
@export var overdrive_speed: float = 100.0
## Full speed in kilometers per hour. This will be applied for reverse as well.
@export var full_speed: float = 80.0
## Half speed is calculated by using a multiplier to get a percentage off of the max speed.
@export var half_speed: float = 42.5
## Slow speed is calculated by using a multiplier to get a percentage off of the max speed.
@export var slow_speed: float = 10.0

var speed_dict: Dictionary[int, float] = {
	1 : -full_speed,
	2 : -half_speed,
	3 : -slow_speed,
	4 : 0.0,
	5 : slow_speed,
	6 : half_speed,
	7 : full_speed,
	8 : overdrive_speed}

#endregion



@export_group("Physics")
#region Physics
##Airship's mass in kilograms.
@export var mass: float = 1000
##Air resistance prevents the airship from just shooting into the sky.
@export var air_resistance: float = 0.5
#endregion
#region Non-export Variables
@export var velocity: Vector3 = Vector3.ZERO
var gravity_force: Vector3 = Vector3.ZERO
var speed_force: float = 0.0

var adjustable_lift: float = 0.0
var current_adjustable_lift: float = 0
var current_lift: float = min_lift_force
var max_upwards_thrust: float = 0

var current_capacity: float



const KPH_TO_MS_MULTI: float = 3.6
const GRAVITY: float = 9.8
#endregion



func _ready() -> void:
	max_upwards_thrust = (max_lift_force - (mass * 9.8)) / 9.8
	adjustable_lift = max_lift_force - min_lift_force
	print(max_upwards_thrust)

func _physics_process(delta: float) -> void:
	_speed_manager(delta)
	_lift_manager()
	_physics_manager(delta)

func _physics_manager(delta: float) -> void:
	velocity += (gravity_force / mass) * delta
	velocity.z = -speed_force
	velocity *= max(0.0, 1.0 - air_resistance * delta)
	
	#deals with movement and collisions
	var collision := move_and_collide(velocity * delta)
	if collision:
		velocity = velocity.slide(collision.get_normal())



func _lift_manager() -> void:
	current_adjustable_lift = vent_valve.value * adjustable_lift
	current_lift = min_lift_force + (gas_valve.value * current_adjustable_lift)
	
	var weight_multi: float = max_upwards_thrust / max_capacity
	var cargo_force: float = (current_capacity * weight_multi) * GRAVITY
	
	var total_lift = current_lift - cargo_force + lift_grace \
	if current_capacity <= max_capacity \
	else current_lift - cargo_force
	
	gravity_force = Vector3.DOWN * ((mass * GRAVITY) - total_lift)

func _speed_manager(delta: float):
	#gets wat notch the telegraph is currently sitting on and sets the speed based on said notch
	var notch: int = roundi(throttle.value * (throttle.snap_steps - 1)) + 1
	var target_speed_kmh: float = speed_dict.get(notch)
	
	speed_force = lerp(speed_force, target_speed_kmh / KPH_TO_MS_MULTI, delta / 2)
