extends Node

# handles showing text when new dialogue line is triggered
# TODO: start_text should match the speed of the voice acted line

func _ready() -> void:
	Events.start_text.connect(_on_start_text)

func _on_start_text(text: String) -> void:
	%NarratorText.visible_ratio = 0.0
	%NarratorText.text = text
	var tween = get_tree().create_tween()
	tween.tween_property(%NarratorText, "visible_ratio", 1.0, .5)
	await tween.finished
	Events.end_text.emit()
	
