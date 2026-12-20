extends Node3D
class_name TickInterpolation3D

@export var object_updating: Node3D
@export var multiplayer_synchronizer: MultiplayerSynchronizer #using this to update when a new packet arrives
@export var interpolation_delay: float = 100.0 #in milliseconds

var world_state_buffer: Array[Dictionary] #stores packet data, such as when it arrived, position and rotation


func _ready() -> void:
	#check if player is multiplayer authority and stop if they are (only want to update the movement from OTHER players)
	#and if they are simply stop the code from running for them since it'll already be smooth for em
	if object_updating == null:
		object_updating = get_parent()
	multiplayer_synchronizer.synchronized.connect(synchronizer_updated)
	if not object_updating.is_multiplayer_authority():
		top_level = true

func synchronizer_updated():
	#take a snap of the current data (aka transform) and saves it to the buffer array
	var current_transform := object_updating.global_transform
	
	if "current_platform" in object_updating and is_instance_valid(object_updating.current_platform):
		current_transform.origin = object_updating.synced_pos
		current_transform.basis = object_updating.current_platform.global_basis.inverse() * object_updating.global_basis

	var data_snapshot: Dictionary = {
		"time": Time.get_ticks_msec(),
		"transform": current_transform
	}
	world_state_buffer.append(data_snapshot)

func _process(_delta: float) -> void:
	#mesh will automatically follow its parent and wont proceed if the player is the multiplayer authority
	top_level = not object_updating.is_multiplayer_authority()
	if object_updating.is_multiplayer_authority():
		return
	
	#calculates the render time and gets rid of old dictionaries
	var render_time: float = Time.get_ticks_msec() - interpolation_delay
	if world_state_buffer.size() > 1:
		while world_state_buffer.size() > 2 and render_time > world_state_buffer[1]["time"]:
			world_state_buffer.remove_at(0)
		
		#calculate how long the interpolation will have to be
		var interpolation_factor: float = (render_time - world_state_buffer[0]["time"]) / \
		(world_state_buffer[1]["time"] - world_state_buffer[0]["time"])
		
		#clamp because you can only use 0 to 1 to interpolate, anything after that is extrapolate
		interpolation_factor = clampf(interpolation_factor, 0.0, 1.0)
		var interpolated_transform: Transform3D = world_state_buffer[0]["transform"].interpolate_with(world_state_buffer[1]["transform"], interpolation_factor)
		
		if "current_platform" in object_updating and is_instance_valid(object_updating.current_platform):
			global_transform = object_updating.current_platform.global_transform * interpolated_transform
		else:
			global_transform = interpolated_transform
