extends Node2D

var bad_inputs: int = 0
var input_paused: bool = false
var dialogue_module = DialogueModule.new()
@export var max_bad_inputs: int = 10 ## max incorrect key presses before hand of god triggers
@export var scene_id = 0

var room_idx: int = 0
var room_groups = [
	"Room1",
	"Room2",
	"Room3",
]
var keys_removed: bool = false

func _ready() -> void:
	dialogue_module.retrieve_lines_from_registry(scene_id)
	Events.end_text.connect(_dialogue_played)

	# set room 1 nodes visible, others invisible
	for group in room_groups:
		for node in get_tree().get_nodes_in_group(group):
			node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[0]):
		node.set_visible(true)

	# keyboard starting state is intact
	%Keyboard/Intact.set_visible(!keys_removed)
	%Keyboard/KeysRemoved.set_visible(keys_removed)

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
	if bad_inputs > max_bad_inputs && !keys_removed:
		hand_of_god()

func hand_of_god():
	# TODO:
	print_debug("hand of god triggered!")
	# update keyboard state, (non-shift-) keys removed
	keys_removed = true
	%Keyboard/Intact.set_visible(!keys_removed)
	%Keyboard/KeysRemoved.set_visible(keys_removed)

func advance_dialogue():
	input_paused = true
	Events.start_text.emit(dialogue_module.get_next_dialogue_text(), 
							dialogue_module.get_next_dialogue_duration())
	Events.start_audio.emit(dialogue_module.get_next_dialogue_audio())
	dialogue_module.advance_dialogue()

func _dialogue_played():
	input_paused = false

func next_room():
	room_idx += 1
	if room_idx >= room_groups.size():
		return # TODO: end game
	for node in get_tree().get_nodes_in_group(room_groups[room_idx - 1]):
		if node.has_method("_on_room_exit"):
			node._on_room_exit()
		else:
			node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[room_idx]):
		if node.has_method("_on_room_enter"):
			node._on_room_enter()
		else:
			node.set_visible(true)
