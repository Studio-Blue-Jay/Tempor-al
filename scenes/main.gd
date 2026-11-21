extends Node2D

var bad_inputs: int = 0
var input_paused: bool = false
var dialogue_module = DialogueModule.new()

@export var max_bad_inputs: int = 10 ## max incorrect key presses before hand of god triggers
@export var scene_id = 0

func _ready() -> void:
	dialogue_module.retrieve_lines_from_registry(scene_id)
	Events.end_text.connect(_dialogue_played)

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
	input_paused = true
	Events.start_text.emit(dialogue_module.get_next_dialogue_text(), 
							dialogue_module.get_next_dialogue_duration())
	Events.start_audio.emit(dialogue_module.get_next_dialogue_audio())
	dialogue_module.advance_dialogue()
	
func _dialogue_played():
	input_paused = false

# transition scene (change music)
