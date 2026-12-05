@icon("uid://dkaeqim7alm7m")

extends AnimatableBody3D
class_name Airship

@export_group("Physical Parts")
#region Airship Parts
@export_subgroup("Airship Parts")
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
@export var min_lift_force: float
## Maximum lift force the airship can apply. This should be higher than the amount necessary to stabilise it
## to allow the airship to go up when the gas is increased. The higher this number the faster the airship 
## will go up.
@export var max_lift_force: float

var current_lift
#endregion
#region Capacity Stats
@export_subgroup("Capacity")
##Maximum capacity in kilograms the airship can lift.
@export var max_capacity: float
##The extra lift allows for the airship to lift when the current capacity matches the maximum capacity, since
##by then the airship velocity won't be enough to overcome gravity.
@export var lift_grace: float
#endregion
#region Speed Stats

#endregion



@export_group("Physics")
##Airship's mass in kilograms.
@export var mass: float = 1000
##Air resistance prevents the airship from just shooting into the sky.
@export var air_resistance: float = 0.1



#region Physics Variables
var velocity: Vector3 = Vector3.ZERO
var gravity_force: Vector3 = Vector3.ZERO
#endregion



func _physics_process(delta: float) -> void:
	_physics_manager(delta)

func _physics_manager(delta: float) -> void:
	gravity_force = Vector3.DOWN * (mass * 9.8)
	
	velocity += (gravity_force / mass) * delta
	
	#deals with movement and collisions
	move_and_collide(velocity * delta)
