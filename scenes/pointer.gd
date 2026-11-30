@tool
extends Node2D


@export_range(0, 2) var scene_id: int = 0 ## only use to preview RoomNPosition placement
@export var positions: PackedVector2Array = [
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
]


func _process(_delta: float):
	if Engine.is_editor_hint():
		positions[0] = $"../Room1Position".global_position
		positions[1] = $"../Room2Position".global_position
		positions[2] = $"../Room3Position".global_position
		position = positions[scene_id]

