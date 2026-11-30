extends Node

# handles showing text when new dialogue line is triggered
@export var textSpeed : float = .9

func _ready() -> void:
	Events.start_text.connect(_on_start_text)
	Events.mid_room_change.connect(_clear_text)

func _on_start_text(text: String, duration: float) -> void:
	%NarratorText.visible_ratio = 0.0
	%NarratorText.text = text
	var tween = get_tree().create_tween()
	tween.tween_property(%NarratorText, "visible_ratio", 1.0, duration * textSpeed)
	tween.tween_callback(Events.end_text.emit)

func _clear_text():
	# await get_tree().create_timer(2.0).timeout # wait for animation to cover screen
	%NarratorText.text = ""
