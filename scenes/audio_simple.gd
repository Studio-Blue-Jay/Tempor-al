extends AudioStreamPlayer2D

@export var fade_time: float = 0.8

func _ready() -> void:
	Events.start_audio.connect(_on_start_audio)
	Events.end_audio.connect(_on_end_audio)
	 
	
func _on_start_audio(audio_clip: AudioStream) -> void:
	self.volume_db = 0
	stream = audio_clip
	play()

func _on_end_audio() -> void:
	var audio_fade = get_tree().create_tween()
	audio_fade.tween_property(self, "volume_db", -80.0, fade_time)
