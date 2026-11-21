extends Resource
class_name DialogueLine

@export var line_text: String = ""
@export var audio_resource: AudioStream = null
@export var scene_id: int = 0
@export var line_id: int = 0

func _get_line_length():
	return audio_resource.get_length()
