extends CanvasLayer

var tween: Tween = null
@export var transition_in_time = 0.8
@export var transition_out_time = 0.8


func _ready() -> void:
	Events.start_room_change.connect(_transition_in)
	Events.mid_room_change.connect(_transition_out)

func _transition_in():
	# if tween != null: tween.kill()
	tween = get_tree().create_tween()
	tween.tween_property(%Panel, "custom_minimum_size", Vector2(1400, 1400), transition_in_time)
	tween.tween_callback(Events.mid_room_change.emit)

func _transition_out():
	# if tween != null: tween.kill()
	tween = get_tree().create_tween()
	tween.tween_property(%Panel, "custom_minimum_size", Vector2(0, 0), transition_out_time)
	tween.tween_callback(Events.end_room_change.emit)
