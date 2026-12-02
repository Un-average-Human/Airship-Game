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
		print(body.name)



func _enter_ghost_room(body: Node3D):
	if body is Package and not packages_in_area.has(body):
		packages_in_area.append(body)
	elif body is Player and not players_in_area.has(body):
		players_in_area.append(body)

func _exit_ghost_room(body: Node3D):
	if body is Package and packages_in_area.has(body):
		pass
	elif body is Player and players_in_area.has(body):
		pass
