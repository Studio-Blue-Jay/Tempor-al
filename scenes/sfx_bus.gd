extends AudioStreamPlayer2D

func _ready() -> void:
	Events.play_sfx.connect(_play)
	
func _play(audio_clip: AudioStream) -> void:
	stream = audio_clip
	play()
