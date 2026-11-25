extends CanvasLayer
var grow_anim_name = "grow_transition"
var shrink_anim_name = "shrink_transition"

func _ready() -> void:
	Events.start_room_change_anim.connect(_transition_in)
	Events.end_room_change_anim.connect(_transition_out)

func _transition_in():
	%TransitionPlayer.play(grow_anim_name)

func _transition_out():
	%TransitionPlayer.play(shrink_anim_name)
