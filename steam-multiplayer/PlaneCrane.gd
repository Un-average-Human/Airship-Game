extends Area3D
class_name Trapeze

@export var airship: Airship
@export var trapeze_marker: Marker3D
@export var plane_scene: PackedScene
@export var animation_player: AnimationPlayer

var docked_plane: Airplane
var trapeze_lowered: bool = false
var in_progress: bool = false

func _ready() -> void:
	var plane: Airplane = plane_scene.instantiate() as Airplane
	var target_rot := Vector3(trapeze_marker.global_rotation.x, trapeze_marker.global_rotation.y, trapeze_marker.global_rotation.z)
	plane.rotation = target_rot
	plane.position = trapeze_marker.global_position - (plane.basis * plane.hook_point.position)

	get_tree().current_scene.add_child.call_deferred(plane)
	await plane.ready
	attach_plane(plane.get_path())

func attach_plane(plane_path: NodePath) -> void:
	docked_plane = get_node_or_null(plane_path)
	
	docked_plane.freeze = true
	docked_plane.trapeze = self

func detach_plane() -> void:
	if not docked_plane or not trapeze_lowered:
		return
	
	var plane: Airplane = docked_plane
	docked_plane = null
	
	plane.trapeze = null
	plane.hook_armed = false
	
	plane.freeze = false
	
	if plane.is_multiplayer_authority():
		var airship_vel: Vector3
		if airship:
			airship_vel = airship.linear_velocity
		else:
			airship_vel = Vector3.ZERO
		plane.linear_velocity = airship_vel - (global_basis.y * 2.0)



func lower_crane() -> void:
	if animation_player.is_playing():
		return
	
	if trapeze_lowered:
		trapeze_lowered = false
		animation_player.play_backwards("test_crane")
		await animation_player.animation_finished
	else:
		animation_player.play("test_crane")
		await animation_player.animation_finished
		trapeze_lowered = true



func _physics_process(delta: float) -> void:
	for body: Airplane in get_overlapping_bodies():
		if body.hook_armed:
			attach_plane(body.get_path())
	
	if not docked_plane:
		return
	
	var airship_rot: Vector3 = airship.global_rotation
	var trapeze_rot: Vector3 = trapeze_marker.global_rotation
	var target_rot: Vector3 = Vector3(airship_rot.x, trapeze_rot.y, trapeze_rot.z)
	
	var hook_offset: Vector3 = docked_plane.to_local(docked_plane.hook_point.global_position)
	var target_pos: Vector3 = trapeze_marker.global_position - (docked_plane.global_basis * hook_offset)
	
	docked_plane.global_position = target_pos
	docked_plane.global_rotation = target_rot

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("toggle_crane"):
		lower_crane()
