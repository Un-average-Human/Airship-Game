extends SpringArm3D

@export_group("Third Person")
@export var zoom_increment: float
@export var min_zoom_dist: float = 4.5
@export var max_zoom_dist: float = 10.0

@export var snap_cam_target: Marker3D
@export var main_cam_target: Marker3D
@export var plane_cam: Camera3D
@export var switch_duration: float = 0.5

var current_cam_target: Marker3D
var target_zoom: float
var cam_tween: Tween
var switch_progress: float = 1.0

func _ready() -> void:
	current_cam_target = main_cam_target
	target_zoom = spring_length

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("change_camera"):
		if current_cam_target == main_cam_target:
			current_cam_target = snap_cam_target
			
		elif current_cam_target == snap_cam_target:
			current_cam_target = main_cam_target
		
		if cam_tween:
			cam_tween.kill()
		switch_progress = 0.0
		cam_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		cam_tween.tween_property(self, "switch_progress", 1.0, switch_duration)
	
	if current_cam_target == snap_cam_target:
		if event is InputEventMouseMotion:
			rotation.y -= event.relative.x * 0.005
			rotation.x -= event.relative.y * 0.005
			rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))
		
		if Input.is_action_just_pressed("plane_zoom_in"):
			target_zoom = clamp(target_zoom - 1, min_zoom_dist, max_zoom_dist)
		elif Input.is_action_just_pressed("plane_zoom_out"):
			target_zoom = clamp(target_zoom + 1, min_zoom_dist, max_zoom_dist)

func _process(delta: float) -> void:
	spring_length = target_zoom
	
	if switch_progress < 1.0:
		spring_length = target_zoom
		plane_cam.global_transform = plane_cam.global_transform.interpolate_with(
			current_cam_target.global_transform,
			switch_progress
		)
	elif switch_progress >= 1.0:
		plane_cam.global_transform = current_cam_target.global_transform
