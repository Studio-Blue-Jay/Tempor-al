extends Resource
class_name DialogueLine

@export_multiline var line_text: String = ""
@export var audio_resource: AudioStream = null
enum Trigger {
	NONE,
	BEFORE,
	AFTER,
}
@export var trigger: Trigger = Trigger.NONE
@export var scene_id: int = 0
@export var line_id: int = 0

func _get_line_length():
	return audio_resource.get_length()
