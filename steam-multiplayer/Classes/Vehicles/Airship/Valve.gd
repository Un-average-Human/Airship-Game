@icon("res://addons/at-icons/node3d/wheel.svg")
extends StaticBody3D
class_name Valve

@export_group("Nodes")
@export var hand_pos: Marker3D
@export var valve_mesh: Node3D

@export_group("Stats")
@export_subgroup("Basics")
@export var min_rotation: float = -720
@export var max_rotation: float = 720
@export var starting_rotation: float
@export var crank_sensitivity: float = 5.0

@export_subgroup("Valve Type")
@export var is_vent: bool = false
@export var is_snap: bool = false

@export_subgroup("Snap")
@export var snap_steps: int = 9

var raw_value: float
var value: float
var sensitivity_multiplier: float = 0.00001

var is_grabbed: bool = false
var player: Player
var virtual_mouse_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	valve_mesh.rotation.z = deg_to_rad(starting_rotation)
	if is_vent:
		raw_value = 1.0
		value = _snap(raw_value)

func execute(player_interacting: Player) -> void:
	if player != null:
		return
	_multiplayer_manager.rpc(true, player_interacting.get_path())

@rpc("any_peer", "call_local", "reliable")
func _multiplayer_manager(grabbed: bool, player_interacting: NodePath) -> void:
	is_grabbed = grabbed
	
	if grabbed:
		player = get_node(player_interacting)
		var id = int(player.name)
		
		set_multiplayer_authority(id)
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
		
		var rot_range: float = deg_to_rad(max_rotation - min_rotation)
		var delta_val = (change * (crank_sensitivity * sensitivity_multiplier)) / rot_range
		
		if is_vent:
			raw_value = clamp(min(raw_value, raw_value + delta_val), 0.0, 1.0)
		else:
			raw_value = clamp(raw_value + delta_val, 0.0, 1.0)
		
		value = _snap(raw_value)
		valve_mesh.rotation.z = deg_to_rad(min_rotation) + (value * (deg_to_rad(max_rotation) - deg_to_rad(min_rotation)))
		
		_sync_valve.rpc(valve_mesh.rotation.z, value)
	
	if Input.is_action_just_released("interact"):
		_multiplayer_manager.rpc(false, "")

@rpc("any_peer", "call_local", "unreliable_ordered")
func _sync_valve(rot_z: float, new_val: float) -> void:
	valve_mesh.rotation.z = rot_z
	value = new_val

func _snap(val: float) -> float:
	if not is_snap:
		return val
	else:
		var snapped_val: float = snappedf(val, 1.0 / snap_steps)
		return snapped_val
