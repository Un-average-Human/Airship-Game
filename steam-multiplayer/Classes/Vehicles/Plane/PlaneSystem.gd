@icon("res://addons/at-icons/node3d/airplane.svg")
extends VehicleBody3D
class_name Airplane

@export_category("Plane Parts")

@export_subgroup("Aerodynamic Components")
@export var angle: float = 30
@export var elevators: MeshInstance3D
@export var right_aileron: Array[MeshInstance3D]
@export var left_aileron: Array[MeshInstance3D]
@export var rudder: MeshInstance3D

@export_subgroup("Mechanical Components")
@export var propellers: Array[MeshInstance3D]
@export var tail_wheel: Node3D
@export var guns: Array[MeshInstance3D]

@export var wheels: Array[VehicleWheel3D]
@export var wheel_synchronisers: Array[RemoteTransform3D]

@export_subgroup("Propeller Stats")
@export var max_propeller_rpm: float = 100
@export var min_propeller_rpm: float = 25
@export var propeller_acceleration: float = 2.2
@export var propeller_acceleration_duration: float = 3.0
var current_propeller_speed: float = 0.0
var target_propeller_rpm: float = 0.0



@export_category("Controls")

@export var plane_cam: Camera3D
@export var MAX_STEER: float = 0.5
@export var ENGINE_POWER: float = 8000

@export_subgroup("Speed")
@export var max_speed: float = 40.0
@export var flight_speed_threshold: float = 20.0
@export var throttle_charge_duration: float = 2.0
var throttle: float = 0.0
@export var is_engine_on: bool = false

@export_subgroup("Pitch")
@export var pitch_torque: float = 6000.0
@export var pitch_strength: float = 500.0
var current_pitch_torque: float = 0.0

@export_subgroup("Roll")
@export var roll_torque: float = 10000.0
@export var roll_strength: float = 1000.0
var current_roll_torque: float = 0.0

@export_subgroup("Yaw")
@export var max_yaw_torque: float = 6000.0
@export var min_yaw_torque: float = 1000.0
@export var yaw_strength: float = 500.0
@export var yaw_roll_angle: float = 5.0
var current_yaw_torque: float = 0.0

#drag
const DRAG_FACTOR_TIME: float = 2.5
const DRAG_STRENGTH: float = 10.0
var drag_factor: float = 0.0



#input
@export_subgroup("Input")
@export var throttle_input: float
@export var pitch_input: float
@export var roll_input: float
@export var yaw_input: float
@export var steer_input: float

#grounded state
var is_grounded: bool = true



@export_category("Multiplayer")
@export var multiplayer_synchronizer: MultiplayerSynchronizer
@export var player_id: int
@export var pilot_seat: Marker3D
@export var seat_remote_transform: RemoteTransform3D
@export var pilot: Player



func execute(player: Player):
	get_viewport().set_input_as_handled()
	_manage_authority.rpc(int(player.name))
	if pilot and pilot == player:
		_stop_piloting()
	else:
		pilot = player
		_start_piloting()



@rpc("any_peer", "call_local", "reliable")
func _manage_authority(driver_id: int):
	player_id = driver_id
	
	#update synchroniser so it sends data from the correct player
	set_multiplayer_authority(driver_id)
	multiplayer_synchronizer.set_multiplayer_authority(driver_id)
	
	for synchroniser: RemoteTransform3D in wheel_synchronisers:
		synchroniser.update_rotation = is_multiplayer_authority()



func _start_piloting():
	if player_id == 0:
		return
	if pilot and pilot.has_node("CollisionShape3D"):
		pilot.get_node("CollisionShape3D").disabled = true
	pilot.can_move = false
	pilot.is_camera_locked = true
	seat_remote_transform.remote_path = pilot.get_path()
	plane_cam.make_current()

func _stop_piloting():
	if pilot.has_node("CollisionShape3D"):
		pilot.get_node("CollisionShape3D").disabled = false
		
	seat_remote_transform.remote_path = ""
	pilot.global_rotation = Vector3(0.0, pilot.global_position.y, 0.0)
	pilot.camera.make_current()
	pilot.can_move = true
	pilot.is_camera_locked = false
		
	pilot = null
	player_id = 0



func _unhandled_input(_event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
		
	if Input.is_action_just_pressed("start_engine"):
		is_engine_on = !is_engine_on
	
	if Input.is_action_just_pressed("interact") and player_id != 0 and pilot:
		execute(pilot)



func _physics_process(delta: float) -> void:
	##VISUALS
	elevators.rotation.x = lerp(elevators.rotation.x, pitch_input * deg_to_rad(angle), delta * 5)
	
	for aileron: MeshInstance3D in left_aileron:
		aileron.rotation.x = lerp(aileron.rotation.x, roll_input * deg_to_rad(angle), delta * 5)
		
	for aileron: MeshInstance3D in right_aileron:
		aileron.rotation.x = lerp(aileron.rotation.x, roll_input * deg_to_rad(-angle), delta * 5)
	
	rudder.rotation.y = lerp(rudder.rotation.y, yaw_input * deg_to_rad(-angle), delta * 5)
	
	#using lerp for stopping the propeller because it eases out while im using an easing function with move_toward because its linear
	#cool thingn is dat you can also change how long the duration for the spinning thingmajig takes, really gud
	if is_engine_on:
		target_propeller_rpm = remap(throttle, 0.0, 1.0, min_propeller_rpm, max_propeller_rpm)
		current_propeller_speed = move_toward(current_propeller_speed, target_propeller_rpm, (1.0 / propeller_acceleration_duration) - exp(-delta * propeller_acceleration) * delta)
	else:
		target_propeller_rpm = 0.0
		current_propeller_speed = lerp(current_propeller_speed, target_propeller_rpm, (propeller_acceleration / propeller_acceleration_duration) * delta)
		
		
	for propeller in propellers:
		propeller.rotate_z(current_propeller_speed * delta)
	
	#STEERING
	var speed_factor: float = remap(linear_velocity.length(), 0.0, flight_speed_threshold, 1.0, 0.05)
	steering = lerp(steering, steer_input * (MAX_STEER * speed_factor), delta * 5)
	
	##MULTIPLAYER
	if not player_id or get_multiplayer_authority() != player_id or not is_multiplayer_authority():
		return
	
	##INPUTS
	throttle_input = Input.get_axis("throttle_down", "throttle_up")
	pitch_input = Input.get_axis("pitch_down", "pitch_up")
	roll_input = Input.get_axis("roll_right", "roll_left")
	yaw_input = Input.get_axis("yaw_right", "yaw_left")
	steer_input = Input.get_axis("steer_left", "steer_right")
	
	_ground_state_manager()
	_controls(delta)
	_testing()



func _ground_state_manager():
	var wheels_in_contact: int = 0
	for wheel: VehicleWheel3D in wheels:
		if wheel.is_in_contact():
			var surface_normal = wheel.get_contact_normal()
			if surface_normal.dot(Vector3.UP) > 0.5:
				wheels_in_contact += 1
	
	if wheels_in_contact == 0 or linear_velocity.length() >= flight_speed_threshold and target_propeller_rpm >= max_propeller_rpm:
		is_grounded = false
	
	elif wheels_in_contact >= 2:
		is_grounded = true
		drag_factor = 0.0



func _controls(delta: float) -> void:
	throttle = clamp(throttle + ((delta / throttle_charge_duration) * throttle_input), 0.0, 1.0)
	
	if is_grounded:
		if linear_velocity.length() > max_speed or throttle == 0 or not is_engine_on:
			brake = 50
		else:
			brake = 0
	
	else:
		##PITCH
		current_pitch_torque = move_toward(current_pitch_torque, pitch_torque * pitch_input, pitch_strength)
		apply_torque(global_transform.basis.x * current_pitch_torque)
		
		##ROLL
		current_roll_torque = move_toward(current_roll_torque, roll_torque * roll_input, roll_strength)
		apply_torque(global_transform.basis.z * current_roll_torque)
		
		##YAW
		#turning
		var yaw_torque = remap(linear_velocity.length(), 0.0, max_speed, max_yaw_torque, min_yaw_torque)
		current_yaw_torque = move_toward(current_yaw_torque, yaw_torque * yaw_input, yaw_strength)
		apply_torque(global_transform.basis.y * current_yaw_torque)
		
		#rolling
		if rotation.z > deg_to_rad(-yaw_roll_angle) and yaw_input < 0:
			apply_torque(global_transform.basis.z * current_yaw_torque)
			
		if rotation.z < deg_to_rad(yaw_roll_angle) and yaw_input > 0:
			apply_torque(global_transform.basis.z * current_yaw_torque)
			print(rad_to_deg(rotation.z))

	if is_engine_on:
		#ACCELERATION
		var target_speed = throttle * ENGINE_POWER
		apply_central_force(-global_transform.basis.z * target_speed)
		if linear_velocity.length() > max_speed:
			linear_velocity = linear_velocity.limit_length(max_speed)
		
	#DRAG
	drag_factor = move_toward(drag_factor, DRAG_STRENGTH, (DRAG_STRENGTH / DRAG_FACTOR_TIME) * delta)
	var speed_factor: float = remap(linear_velocity.length(), 0.0, max_speed, 0.0, 1.0)
	var complete_drag_factor: float = mass * drag_factor * speed_factor
	apply_central_force(-global_transform.basis.y * linear_velocity.dot(global_transform.basis.y) * complete_drag_factor)
	apply_central_force(-global_transform.basis.x * linear_velocity.dot(global_transform.basis.x) * complete_drag_factor)



func _testing():
	%ThrottleLabel.text = "Throttle: " + str(floor(throttle * 100)) + "%"
	%EngineLabel.text = "Engine: ON" if is_engine_on else "Engine: OFF"
	%SpeedLabel.text = "Speed: " + str(floor(linear_velocity.length()))
	%GroundedLabel.text = "Grounded: TRUE" if is_grounded else "Grounded: FALSE"
	%DragFactorLabel.text = "Drag Factor: " + str(floor(drag_factor))
	%PropellerRPMLabel.text = "Propeller RPM: " + str(floor(current_propeller_speed))
