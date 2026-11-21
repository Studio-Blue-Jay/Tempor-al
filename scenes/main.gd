extends Node2D

var bad_inputs: int = 0
@export var max_bad_inputs: int = 10 ## max incorrect key presses before hand of god triggers
var input_paused: bool = false
var dialogue_module = DialogueModule.new()

func _ready() -> void:
	Events.end_text.connect(_dialogue_played)

func _unhandled_input(event: InputEvent):
	# InputMap has "shift": Shift (latin equivalent)
	#   triggers main player action
	if event is InputEventKey:
		if event.is_action_pressed("shift"):
			if !input_paused: advance_dialogue()
			press_key()
		elif event.is_action_pressed("ui_cancel"):
			$Menu.open()
		elif event.is_pressed() && !event.is_echo():
			bad_input()
	elif event is InputEventMouseButton && event.is_pressed() && !event.is_echo():
		bad_input()

func press_key():
	%PlayerHand/AnimationPlayer.play("press_key")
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
	Events.start_text.emit(dialogue_module.get_next_dialogue_text())

func _dialogue_played():
	input_paused = false

# transition scene (change music)
