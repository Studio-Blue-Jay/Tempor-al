extends Node2D


var bad_inputs: int = 0
@export var max_bad_inputs: int = 10 ## max incorrect key presses before hand of god triggers
var input_paused: bool = false


# func _ready():
#     pass

func _unhandled_input(event: InputEvent):
	# InputMap has "shift": Shift (latin equivalent)
	#   triggers main player action
	if event is InputEventKey:
		if event.is_action_pressed("shift"):
			if !input_paused: advance_dialogue()
			press_key()
		elif !event.is_action("shift") && !event.is_echo():
			bad_input()
	elif event is InputEventMouseButton && !event.is_echo():
		bad_input()


func press_key():
	$PlayerHand/AnimationPlayer.play("press_key")
	# TODO: audio cue

func bad_input():
	bad_inputs += 1
	print_debug("bad input ", bad_inputs)
	if bad_inputs > max_bad_inputs:
		hand_of_god()

func hand_of_god():
	print_debug("hand of god triggered!")

func advance_dialogue():
	# %NarratorText.text = next dialogue block
	%NarratorText.visible_ratio = 0.0
	input_paused = true
	var tween = get_tree().create_tween()
	tween.tween_property(%NarratorText, "visible_ratio", 1.0, 2.0)
	tween.tween_property(self, "input_paused", false, 0.0)

# transition scene (change music)
