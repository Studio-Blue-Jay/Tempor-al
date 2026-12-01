extends Node

# handles showing text when new dialogue line is triggered
@export var textSpeed : float = 0.1
var currentTween = null

func _ready() -> void:
	Events.start_text.connect(_on_start_text)
	Events.mid_room_change.connect(_clear_text)
	Events.skip_text.connect(_on_skip_text)

func _on_start_text(text: String, _duration: float) -> void:
	%NarratorText.visible_ratio = 0.0
	%NarratorText.text = text
	currentTween = get_tree().create_tween()
	currentTween.tween_property(%NarratorText, "visible_ratio", 1.0, min(5.0, len(text)*textSpeed))
	currentTween.tween_callback(Events.end_text.emit)

func _clear_text():
	%NarratorText.text = ""

func _on_skip_text():
	currentTween.pause()
	currentTween.custom_step(1000)
