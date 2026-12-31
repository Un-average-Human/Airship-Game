extends Area3D

@export var airship: Airship
@export var trapeze_marker: Marker3D
@export var plane_scene: PackedScene
@export var release_cooldown_time: float = 2.5

var docked_plane: Airplane
var release_cooldown: float = 0.0

var in_progress: bool = false
