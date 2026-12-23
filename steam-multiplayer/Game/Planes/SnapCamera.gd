extends SpringArm3D

@export_group("Third Person")
@export var zoom_increment: float
@export var min_zoom_dist: float = 5.0
@export var max_zoom_dist: float = 10.0

@export var snap_cam_target: Marker3D
@export var main_cam_target: Marker3D
@export var plane_cam: Camera3D

var current_cam_target: Marker3D
var target_zoom: float

func _ready() -> void:
	current_cam_target = main_cam_target
	target_zoom = spring_length

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("change_camera"):
		if current_cam_target == main_cam_target:
			current_cam_target = snap_cam_target
			
		elif current_cam_target == snap_cam_target:
			current_cam_target = main_cam_target
	
	if current_cam_target == snap_cam_target:
		if event is InputEventMouseMotion:
			rotation.y -= event.relative.x * 0.005
			rotation.x -= event.relative.y * 0.005
			rotation.x = clamp(rotation.x, deg_to_rad(-70), deg_to_rad(70))
		
		if Input.is_action_just_pressed("plane_zoom_in"):
			target_zoom = clamp(target_zoom - 1, min_zoom_dist, max_zoom_dist)
		elif Input.is_action_just_pressed("plane_zoom_out"):
			target_zoom = clamp(target_zoom + 1, min_zoom_dist, max_zoom_dist)

func _process(delta: float) -> void:
	spring_length = target_zoom
	plane_cam.global_transform = current_cam_target.global_transform
	#move_toward(plane_cam.global_position, current_cam_target.global_position, delta * 20)
