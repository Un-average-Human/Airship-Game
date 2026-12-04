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
@export var mass: float
## Minimum lift force the airship can apply. This should be lower than the amount necessary to stabilise it
## to allow the airship to go down when the gas is lowered. The lower this number, the faster the airship
## will sink,
@export var min_lift_force: float
## Maximum lift force the airship can apply. This should be higher than the amount necessary to stabilise it
## to allow the airship to go up when the gas is increased. The higher this number the faster the airship 
## will go up.
@export var max_lift_force: float
#endregion
