extends Area3D

@export var airship: Airship
@export var trapeze_marker: Marker3D
@export var plane_scene: PackedScene
@export var release_cooldown_time: float = 2.5

var docked_plane: Airplane
var release_cooldown: float = 0.0

var in_progress: bool = false

func _ready() -> void:
	var plane: Airplane = plane_scene.instantiate() as Airplane
	var target_rot := Vector3(trapeze_marker.global_rotation.x, trapeze_marker.global_rotation.y, trapeze_marker.global_rotation.z)
	plane.rotation = target_rot
	plane.position = trapeze_marker.global_position - (plane.basis * plane.hook_point.position)

	get_tree().current_scene.add_child.call_deferred(plane)
	await plane.ready
	_attach_plane(plane.get_path())

func _attach_plane(plane_path: NodePath) -> void:
	docked_plane = get_node_or_null(plane_path)
	
	docked_plane.freeze = true
	
	#var airship_rot: Vector3 = airship.global_rotation
	var trapeze_rot: Vector3 = trapeze_marker.global_rotation
	var target_rot: Vector3 = Vector3(trapeze_rot.x, trapeze_rot.y, trapeze_rot.z)
	
	var hook_offset: Vector3 = docked_plane.to_local(docked_plane.hook_point.global_position)
	var target_pos: Vector3 = trapeze_marker.global_position - (docked_plane.global_basis * hook_offset)
	
	docked_plane.global_position = target_pos
	docked_plane.global_rotation = target_rot
