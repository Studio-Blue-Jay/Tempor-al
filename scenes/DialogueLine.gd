extends Resource
class_name DialogueLine

@export_multiline var line_text: String = ""
@export var audio_resource: AudioStream = null
enum Trigger {
	NONE,
	BEFORE,
	AFTER,
	SEQUENCE_START,
}
@export var trigger: Trigger = Trigger.NONE
@export var scene_id: int = 0
@export var line_id: int = 0
@export var is_failure_line: bool = false

func _get_line_length():
	if audio_resource != null:
		return audio_resource.get_length()
	else:
		return 5.0
