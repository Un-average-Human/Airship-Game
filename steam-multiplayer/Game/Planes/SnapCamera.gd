extends SpringArm3D

@export_group("Third Person")
@export var zoom_increment: float
@export var min_zoom_dist: float = 5.0
@export var max_zoom_dist: float = 7.5

@export var snap_cam_target: Marker3D
@export var main_cam_target: Marker3D
@export var plane_cam: Camera3D

var current_cam_target: Marker3D

func _ready() -> void:
	current_cam_target = main_cam_target

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("change_camera"):
		if current_cam_target == main_cam_target:
			current_cam_target = snap_cam_target
		
		elif current_cam_target == snap_cam_target:
			current_cam_target = main_cam_target

func _process(delta: float) -> void:
	plane_cam.global_transform = current_cam_target.global_transform
