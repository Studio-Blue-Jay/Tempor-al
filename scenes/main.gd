extends Node2D

var input_paused: bool = false
var transitioning_scenes: bool = false
var dialogue_module = DialogueModule.new()
@export var max_bad_inputs: int = 2 ## max incorrect key presses before game over, counter resets per sequence

var room_groups = [
	"Room1",
	"Room2",
	"Room3",
]
var room_audio = [
	load("res://assets/audio/Phases_MainTheme_Runes.mp3"),
	load("res://assets/audio/Phases - Main Theme - Dark Jazz.wav"),
	load("res://assets/audio/Phases - Main Theme - SyFy.wav"),
	load("res://assets/audio/Phases - Main Theme - Bossa Nova.wav"),
]
@export_range(0, 2) var scene_id: int = 0 ## must be < room_groups size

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

var press_key_tween: Tween = null
@onready var pointer_pos = %PlayerHand/Pointer.position
var key_positions: PackedVector2Array = [
	Vector2(139, 411), # Q
	Vector2(179, 411), # W
	Vector2(219, 411), # E
	Vector2(259, 411), # R
	Vector2(299, 411), # T
	Vector2(339, 411), # Y
	Vector2(379, 411), # U
	Vector2(419, 411), # I
	Vector2(459, 411), # O
	Vector2(499, 411), # P
	Vector2(152, 447), # A
	Vector2(192, 447), # S
	Vector2(232, 447), # D
	Vector2(272, 447), # F
	Vector2(312, 447), # G
	Vector2(352, 447), # H
	Vector2(392, 447), # J
	Vector2(432, 447), # K
	Vector2(472, 447), # L
	Vector2(170, 490), # Z
	Vector2(210, 490), # X
	Vector2(250, 490), # C
	Vector2(290, 490), # V
	Vector2(330, 490), # B
	Vector2(370, 490), # N
	Vector2(410, 490), # M
	Vector2(111, 490), # L_SHIFT
	Vector2(602, 490), # R_SHIFT
	# TODO: add mouse buttons and additional keys
]
var highlight_positions = {
	"Q": Vector2(139, 411), # Q
	"W": Vector2(179, 411), # W
	"E": Vector2(219, 411), # E
	"R": Vector2(259, 411), # R
	"T": Vector2(299, 411), # T
	"Y": Vector2(339, 411), # Y
	"U": Vector2(379, 411), # U
	"I": Vector2(419, 411), # I
	"O": Vector2(459, 411), # O
	"P": Vector2(499, 411), # P
	"A": Vector2(152, 447), # A
	"S": Vector2(192, 447), # S
	"D": Vector2(232, 447), # D
	"F": Vector2(272, 447), # F
	"G": Vector2(312, 447), # G
	"H": Vector2(352, 447), # H
	"J": Vector2(392, 447), # J
	"K": Vector2(432, 447), # K
	"L": Vector2(472, 447), # L
	"Z": Vector2(170, 490), # Z
	"X": Vector2(210, 490), # X
	"C": Vector2(250, 490), # C
	"V": Vector2(290, 490), # V
	"B": Vector2(330, 490), # B
	"N": Vector2(370, 490), # N
	"M": Vector2(410, 490), # M
	"shift": Vector2(111, 490), # L_SHIFT
	# TODO: add mouse buttons and additional keys
}
@onready var left_shift_index = len(key_positions) - 2
@onready var right_shift_index = len(key_positions) - 1


func _ready() -> void:
	dialogue_module.retrieve_lines_from_registry(scene_id)
	# TODO: this is only intended for testing! makes random sequences the same every run
	rng.seed = test_seed
	init_input_event_queue()

	Events.end_text.connect(_dialogue_played)
	Events.next_room.connect(_next_room)
	Events.game_over.connect(_game_over)
	Events.victory.connect(_victory)
	_start_game()

func _start_game(): # title screen will call this to start the game
	# set room 1 nodes visible, others invisible
	for group in room_groups:
		for node in get_tree().get_nodes_in_group(group):
			node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[scene_id]):
		node.set_visible(true)
	Events.start_audio.emit(room_audio[scene_id])


func _unhandled_input(event: InputEvent):
	# InputMap has "shift": Shift (latin equivalent)
	#   triggers main player action
	if input_paused || transitioning_scenes: return
	if event is InputEventKey:
		if is_next_input_in_queue(event):
			if input_event_queue.size() > 1:
				input_event_queue.pop_back()
				%KeyLabel.text = input_event_queue.back()
				%Highlight.set_position(highlight_positions[input_event_queue.back()]) 
			else:
				# we know input was (correct) shift in this branch
				advance_dialogue()
				%KeyLabel.text = ""
			press_key(get_key_index(event))
		elif event.is_action_pressed("ui_cancel"):
			$Menu.open()
		elif event.is_pressed() && !event.is_echo():
			Events.bad_input.emit()
			press_key(get_key_index(event))
	elif event is InputEventMouseButton && event.is_pressed() && !event.is_echo():
		Events.bad_input.emit()
		press_key(-1)


func is_next_input_in_queue(event: InputEvent) -> bool:
	# print_debug("keycode string: ", OS.get_keycode_string(event.keycode))
	if input_event_queue.back() == "shift" && OS.get_keycode_string(event.keycode) == "Shift":
		return true
	return event is InputEventKey && event.is_pressed() && !event.is_echo() \
			&& OS.get_keycode_string(event.keycode) == input_event_queue.back()

func get_key_index(event: InputEventKey) -> int:
	if OS.get_keycode_string(event.keycode) == "Shift":
		return left_shift_index \
				if event.as_text_location() == "left" \
				else right_shift_index
	return alphas.find(OS.get_keycode_string(event.keycode))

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
	%Highlight.set_position(highlight_positions[input_event_queue.back()]) 
	
	%DeathTimer.start(sequence_time)

func press_key(key_index: int):
	%PlayerHand/AnimationPlayer.stop()
	%PlayerHand/AnimationPlayer.play("press_key")
	# TODO: sync audio cue in press_key_animation

	if key_index < 0: return

	var anim_duration = %PlayerHand/AnimationPlayer.current_animation_length
	var to_key_duration = anim_duration * 0.3
	var hold_duration = anim_duration * 0.6
	var from_key_duration = anim_duration * 0.1
	var key_pos = key_positions[key_index]

	if press_key_tween != null: press_key_tween.kill()
	press_key_tween = get_tree().create_tween()
	press_key_tween.tween_property(%PlayerHand/Pointer, "position", key_pos, to_key_duration)
	press_key_tween.tween_interval(hold_duration)
	press_key_tween.tween_property(%PlayerHand/Pointer, "position", pointer_pos, from_key_duration)

func advance_dialogue():
	input_paused = true
	Events.start_text.emit(dialogue_module.get_next_dialogue_text(),
							dialogue_module.get_next_dialogue_duration())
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
	%DeathTimer.pause()
	%KeyLabel.set_visible(false)
	# print_debug("next room")
	
	Events.end_audio.emit()
	Events.start_room_change.emit()
	await Events.mid_room_change

	scene_id += 1
	Events.start_audio.emit(room_audio[scene_id])
	if scene_id >= room_groups.size():
		Events.victory.emit()
		return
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

	await Events.end_room_change
	%DeathTimer.resume()
	%KeyLabel.set_visible(true)
	transitioning_scenes = false

func _game_over():
	transitioning_scenes = true

	Events.start_room_change.emit()
	await Events.mid_room_change

	$GameOver.open()
	scene_id = scene_id-1

	await Events.end_room_change
	transitioning_scenes = false

func _victory():
	transitioning_scenes = true

	Events.start_room_change.emit()
	await Events.mid_room_change

	$Victory.open()
	scene_id = -1

	await Events.end_room_change
	transitioning_scenes = false
