extends CanvasLayer
var grow_anim_name = "grow_transition"

func _ready() -> void:
	Events.start_room_change_anim.connect(_transition_in)

func _transition_in():
	%TransitionPlayer.play(grow_anim_name)
