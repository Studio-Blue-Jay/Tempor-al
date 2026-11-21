extends AudioStreamPlayer2D

func _ready() -> void:
	Events.start_audio.connect(_on_start_audio)
	
func _on_start_audio(audio_clip: AudioStream) -> void:
	stream = audio_clip
	play()
