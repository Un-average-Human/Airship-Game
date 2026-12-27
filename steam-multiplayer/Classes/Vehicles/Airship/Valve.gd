@icon("res://addons/at-icons/node3d/wheel.svg")
extends StaticBody3D
class_name Valve

@export_group("Nodes")
@export var hand_pos: Marker3D
@export var valve_mesh: Node3D

@export_group("Stats")
@export var min_rotation: float = -720.0
@export var max_rotation: float = 720.0
@export var starting_rotation: float = 0.0
@export var crank_sensitivity: float = 5.0
@export var smoothing: float = 12.0
@export var is_vent: bool = false

var value: float
var target_rotation: float
var current_speed: float
var sensitivity_multiplier: float = 0.00001

var is_grabbed: bool = false
var player: Player
var virtual_mouse_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	valve_mesh.rotation.z = deg_to_rad(starting_rotation)
	target_rotation = valve_mesh.rotation.z
	if is_vent:
		value = 1.0
	else:
		value = clamp(remap(target_rotation, deg_to_rad(min_rotation), deg_to_rad(max_rotation), 0.0, 1.0), 0.0, 1.0)

func _process(delta: float) -> void:
	var target_speed = (target_rotation - valve_mesh.rotation.z) * smoothing
	current_speed = lerpf(current_speed, target_speed, delta * smoothing)
	valve_mesh.rotation.z += current_speed * delta

func execute(player_interacting: Player) -> void:
	if player != null:
		return
	_multiplayer_manager.rpc(true, player_interacting.get_path())

@rpc("any_peer", "call_local", "reliable")
func _multiplayer_manager(grabbed: bool, player_interacting: NodePath) -> void:
	is_grabbed = grabbed
	
	if grabbed:
		player = get_node(player_interacting)
		set_multiplayer_authority(int(player.name))
		if is_multiplayer_authority():
			player.is_camera_locked = true
			player.can_move = false
			virtual_mouse_pos = Vector2(100, 0)
	else:
		if is_multiplayer_authority() and player != null:
			player.can_move = true
			player.is_camera_locked = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		player = null
		set_multiplayer_authority(1)

func _unhandled_input(event: InputEvent) -> void:
	if not is_grabbed or not is_multiplayer_authority():
		return
		
	#tracks the movement fromm da hand
	if event is InputEventMouseMotion:
		#update the fake cursor with the real movement
		virtual_mouse_pos += event.relative
		
		#instead of using atan2, this lets me make the turning smoother without any snapping as well as only
		#accepting mouse movement that goes around the valve, not straight down or across
		var change = (virtual_mouse_pos.x * event.relative.y) - (virtual_mouse_pos.y * event.relative.x)
		
		#clamping the fake cursor so it wont mess with the sensitivity
		if virtual_mouse_pos.length() > 150.0:
			virtual_mouse_pos = virtual_mouse_pos.normalized() * 150.0
		elif virtual_mouse_pos.length() < 50.0:
			virtual_mouse_pos = virtual_mouse_pos.normalized() * 50.0
		
		target_rotation = clamp(target_rotation + (change * crank_sensitivity * sensitivity_multiplier), deg_to_rad(min_rotation), deg_to_rad(max_rotation))
		_update_value()
		_sync_valve.rpc(target_rotation, value)
	
	if Input.is_action_just_released("interact"):
		_multiplayer_manager.rpc(false, "")

func _update_value() -> void:
	if is_vent:
		var current_frame_value = clamp(remap(target_rotation, deg_to_rad(max_rotation), deg_to_rad(min_rotation), 1.0, 0.0), 0.0, 1.0)
		value = min(value, current_frame_value)
		#print(value)
	else:
		value = clamp(remap(target_rotation, deg_to_rad(min_rotation), deg_to_rad(max_rotation), 0.0, 1.0), 0.0, 1.0)

@rpc("any_peer", "call_local", "unreliable_ordered")
func _sync_valve(rot_z: float, new_val: float) -> void:
	target_rotation = rot_z
	value = new_val
