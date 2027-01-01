extends Area3D

@export var airship: Airship
@export var trapeze_marker: Marker3D
@export var plane_scene: PackedScene
@export var release_cooldown_time: float = 2.5

var docked_plane: Airplane
var release_cooldown: float = 0.0

var in_progress: bool = false

func _ready() -> void:
	var plane: Airplane = plane_scene.instantiate()

func _attach_plane(plane_path: NodePath) -> void:
	docked_plane = get_node(plane_path)
	var airship_rot: Vector3 = airship.global_rotation
	var trapeze_rot: Vector3 = trapeze_marker.global_rotation
	var target_rot: Vector3 = Vector3(airship_rot.x, trapeze_rot.y, trapeze_rot.z)
	
	var hook_offset: Vector3 = docked_plane.to_local(docked_plane.hook_point.global_position)
	global_position = trapeze_marker.global_position - (docked_plane.global_basis * hook_offset)
