extends AnimatableBody3D

@export var entry_inner_area: Area3D
@export var entry_outer_area: Area3D

@export var exit_area: Area3D

@onready var ghost_room: StaticBody3D = $"../StaticBody3D"

var players_in_area: Array[CharacterBody3D]
var packages_in_area: Array[Package]

func _ready() -> void:
	exit_area.body_entered.connect(_exit_ghost_room)

func _physics_process(delta: float) -> void:
	for body in entry_inner_area.get_overlapping_bodies():
		if not entry_outer_area.overlaps_body(body):
			_enter_ghost_room(body)
	
	for body in players_in_area + packages_in_area:
		if "visuals" in body and body.is_in_group("InGhostRoom"):
			var visuals = body.visuals
			var local_pos = ghost_room.to_local(body.global_position)
			visuals.global_position = to_global(local_pos)
			visuals.global_basis = global_basis * body.global_basis



func _enter_ghost_room(body: Node3D):
	if body.is_in_group("InGhostRoom"):
		return
	
	print("entered ghost room")
	
	if body is Package and not packages_in_area.has(body):
		packages_in_area.append(body)
	elif body is Player and not players_in_area.has(body):
		players_in_area.append(body)
	else: return

	if "visuals" in body:
		#manage the player position
		var local_pos: Vector3 = to_local(body.global_position)
		var ghost_world_pos: Vector3 = ghost_room.to_global(local_pos)
		if body is Player:
			body.global_position = ghost_world_pos
		elif body is Package:
			body._manage_position(ghost_world_pos)

		#manage visuals
		var visuals: Node3D = body.visuals
		visuals.set_as_top_level(true)
		body.add_to_group("InGhostRoom")

func _exit_ghost_room(body: Node3D) -> void:
	if not body.is_in_group("InGhostRoom"):
		return

	print("exited ghost room")

	if body is Package and packages_in_area.has(body):
		packages_in_area.erase(body)
	elif body is Player and players_in_area.has(body):
		players_in_area.erase(body)
	else: return

	if "visuals" in body:
		var visuals: Node3D = body.visuals
		visuals.set_as_top_level(false)
		body.remove_from_group("InGhostRoom")
		
		var local_pos: Vector3 = ghost_room.to_local(body.global_position)
		visuals.transform = Transform3D.IDENTITY
		
		if body is Player:
			body.global_position = to_global(local_pos)
		elif body is Package:
			body._manage_position(to_global(local_pos))
