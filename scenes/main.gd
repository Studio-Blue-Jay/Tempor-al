extends Node2D

var bad_inputs: int = 0
var input_paused: bool = false
var transitioning_scenes: bool = false
var dialogue_module = DialogueModule.new()
@export var max_bad_inputs: int = 10 ## max incorrect key presses before hand of god triggers

var room_groups = [
	"Room1",
	"Room2",
	"Room3",
]
@export_range(0, 2) var scene_id: int = 0 ## must be < room_groups size
var keys_removed: bool = false

var input_event_queue: Array = ["shift"]
var sequence_time
@export var sequence_time_1: float = 120 ## time to complete input sequence, in seconds
@export var sequence_length_1: int = 9 ## number of random keys to input before shift
@export var sequence_time_2: float = 60 ## time to complete input sequence, in seconds
@export var sequence_length_2: int = 12 ## number of random keys to input before shift
@export var sequence_time_3: float = 30 ## time to complete input sequence, in seconds
@export var sequence_length_3: int = 18 ## number of random keys to input before shift

var test_seed = 0x6A3E0FF
var rng = RandomNumberGenerator.new()
var alphas = "QWERTYUIOPASDFGHJKLZXCVBNM"


func _ready() -> void:
	dialogue_module.retrieve_lines_from_registry(scene_id)
	# TODO: this is only intended for testing! makes random sequences the same every run
	rng.seed = test_seed
	init_input_event_queue()

	Events.end_text.connect(_dialogue_played)
	Events.next_room.connect(_next_room)

	# set room 1 nodes visible, others invisible
	for group in room_groups:
		for node in get_tree().get_nodes_in_group(group):
			node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[scene_id]):
		node.set_visible(true)

	# keyboard starting state is intact
	%Keyboard/Intact.set_visible(!keys_removed)
	%Keyboard/KeysRemoved.set_visible(keys_removed)

func _unhandled_input(event: InputEvent):
	# InputMap has "shift": Shift (latin equivalent)
	#   triggers main player action
	if event is InputEventKey:
		if is_next_input_in_queue(event):
			if !input_paused && !transitioning_scenes:
				if input_event_queue.size() > 1:
					input_event_queue.pop_back()
					%KeyLabel.text = input_event_queue.back()
				else:
					print_debug("this is when shift got hit")
					advance_dialogue()
					%KeyLabel.text = ""
			press_key()
		elif event.is_action_pressed("ui_cancel"):
			$Menu.open()
		elif event.is_pressed() && !event.is_echo():
			bad_input()
	elif event is InputEventMouseButton && event.is_pressed() && !event.is_echo():
		bad_input()

func is_next_input_in_queue(event: InputEvent) -> bool:
	# print_debug("keycode string: ", OS.get_keycode_string(event.keycode))
	if event.is_action_pressed("shift") && OS.get_keycode_string(event.keycode) == "Shift":
		return true
	return event is InputEventKey && event.is_pressed() && !event.is_echo() \
			&& OS.get_keycode_string(event.keycode) == input_event_queue.back()

func init_input_event_queue():
	while input_event_queue.size() > 1:
		input_event_queue.pop_back()
	var sequence_length = 0
	match scene_id:
		0:
			sequence_time = sequence_time_1
			sequence_length = sequence_length_1
		1:
			sequence_time = sequence_time_2
			sequence_length = sequence_length_2
		2:
			sequence_time = sequence_time_3
			sequence_length = sequence_length_3
	for key in range(0, sequence_length):
		var i = rng.randi_range(0, len(alphas) - 1)
		input_event_queue.append(alphas[i])
	# TODO: all spots with KeyLabel.text should use a prettier method to indicate which key to press
	%KeyLabel.text = input_event_queue.back()

func press_key():
	%PlayerHand/AnimationPlayer.play("press_key")
	# TODO: audio cue

func bad_input():
	press_key()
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
	tween_trigger_next_room(dialogue_module.get_next_dialogue_trigger())
	dialogue_module.advance_dialogue()

func tween_trigger_next_room(trigger: DialogueLine.Trigger):
	if trigger == DialogueLine.Trigger.NONE:
		pass
	else:
		var tween = get_tree().create_tween()
		if trigger == DialogueLine.Trigger.AFTER:
			tween.tween_await(Events.end_text)
		# else BEFORE
		tween.tween_callback(Events.next_room.emit)

func _dialogue_played():
	init_input_event_queue()
	input_paused = false

func _next_room():
	transitioning_scenes = true
	print_debug("next room")

	Events.start_room_change_anim.emit()
	await get_tree().create_timer(2.0).timeout # wait for animation to cover screen

	scene_id += 1
	if scene_id >= room_groups.size():
		return # TODO: end game
	dialogue_module.empty_lines()
	dialogue_module.retrieve_lines_from_registry(scene_id)
	for node in get_tree().get_nodes_in_group(room_groups[scene_id - 1]):
		if node.has_method("_on_room_exit"):
			node._on_room_exit()
		else:
			node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[scene_id]):
		if node.has_method("_on_room_enter"):
			node._on_room_enter()
		else:
			node.set_visible(true)

	init_input_event_queue()

	await get_tree().create_timer(3.0).timeout # wait for animation to cover screen
	transitioning_scenes = false
