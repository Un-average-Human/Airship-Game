@icon("uid://1c868vq5xjgb")
extends RigidBody3D
class_name Package

@export var stats_resource: PackageStats
@export var multiplayer_synchronizer: MultiplayerSynchronizer

var buy_price: float
var sell_price: float

var weight: float
var package_mesh: Mesh

@export_subgroup("To Be Synced")
@export var is_grabbed: bool = false
@export var holder: NodePath = ""
@export var visuals: Node3D

#position stuff
var target_pos: Vector3
var is_teleporting: bool = false

func _ready() -> void:
	sell_price = stats_resource.sell_price
	buy_price = stats_resource.buy_price
	weight = stats_resource.weight
	package_mesh = stats_resource.package_mesh
	mass = weight

func _manage_position(new_target_pos: Vector3) -> void:
	target_pos = new_target_pos
	is_teleporting = true

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if is_teleporting:
		is_teleporting = false
		state.transform = Transform3D(state.transform.basis, target_pos)
