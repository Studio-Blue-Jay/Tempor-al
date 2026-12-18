extends Node2D
class_name Main
@export_group("Input")
var input_paused: bool = false
var transitioning_scenes: bool = false
@export var max_bad_inputs: int = 2 ## max incorrect key presses before game over, counter resets per sequence

var alphas = "QWERTYUIOPASDFGHJKLZXCVBNM"
var input_event_queue: Array = []
var sequence_time
@export var sequence_time_1: float = 120 ## time to complete input sequence, in seconds
@export var sequence_length_1: int = 9 ## number of random keys to input before shift
@export var sequence_time_2: float = 60 ## time to complete input sequence, in seconds
@export var sequence_length_2: int = 12 ## number of random keys to input before shift
@export var sequence_time_3: float = 30 ## time to complete input sequence, in seconds
@export var sequence_length_3: int = 18 ## number of random keys to input before shift

@export_group("Room")
var room_groups = [
	"Room1",
	"Room2",
	"Room3",
]

@export_range(0, 2) var scene_id: int = 0 ## must be < room_groups size, starts game in selected scene

var room_music = [
	load("res://assets/audio/Phases_MainTheme_Runes.mp3"),
	load("res://assets/audio/Phases - Main Theme - Dark Jazz.wav"),
	load("res://assets/audio/Phases - Main Theme - SyFy.wav"),
	load("res://assets/audio/Phases - Main Theme - Bossa Nova.wav"),
]
var room_sfx = [
	load("res://assets/audio/KNIFE-SHEATH_GEN-HDF-16417.wav"),
	load("res://assets/audio/Computer-Mouse-Computer-Mouse-Enter-Key-Click_GEN-HD3-33882.wav"),
	load("res://assets/audio/Elements_Doubles 01.wav"),
]

@onready var pointer_positions = [
	%PlayerHand/Room1Position.position,
	%PlayerHand/Room2Position.position,
	%PlayerHand/Room3Position.position,
]

var test_seed = 0x6A3E0FF
var rng := RandomNumberGenerator.new()
var dialogue_module := DialogueModule.new()
var press_key_tween: Tween = null
var key_positions := KeyPositions.new()
var gamestate := GameState.MENU
var easy_mode = true

enum GameState {
	MENU,
	TRANSITION,
	TRANSITION_WAITINPUT,
	DIALOGUE,
	KEY_INPUT_SEQUENCE,
}

func _toggle_easy_mode():
	easy_mode = !easy_mode
	if easy_mode and gamestate == GameState.KEY_INPUT_SEQUENCE:
		%KeyLabel.set_visible(true)
	else:
		%KeyLabel.set_visible(false)

func _ready() -> void:
	add_child(key_positions)
	dialogue_module.retrieve_lines_from_registry(scene_id)
	# TODO: this is only intended for testing! makes random sequences the same every run
	rng.seed = test_seed

	Events.end_text.connect(_dialogue_played)
	Events.next_room.connect(_next_room)
	Events.game_over.connect(_game_over)
	Events.victory.connect(_victory)
	Events.start_game.connect(_start_room)
	Events.toggle_easy_mode.connect(_toggle_easy_mode)

func _start_room(): # title screen will call this to start the game
	input_event_queue = []
	dialogue_module.empty_lines()
	dialogue_module.retrieve_lines_from_registry(scene_id)
	%PlayerHand/Pointer.position = pointer_positions[scene_id]
	# set room 1 nodes visible, others invisible
	for group in room_groups:
		for node in get_tree().get_nodes_in_group(group):
			node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[scene_id]):
		node.set_visible(true)
	Events.start_audio.emit(room_music[scene_id])
	Events.set_font.emit(scene_id)
	gamestate = GameState.DIALOGUE
	advance_dialogue()


func _transition_state():
	if gamestate == GameState.KEY_INPUT_SEQUENCE:
		if input_event_queue.size() == 0:
			gamestate = GameState.DIALOGUE
			pause_input_sequence()
			advance_dialogue()

	elif gamestate == GameState.DIALOGUE:
		var trigger = dialogue_module.get_next_dialogue_trigger()
		if trigger == DialogueLine.Trigger.SEQUENCE_START:
			var tween = get_tree().create_tween()
			tween.tween_await(Events.end_text)
			tween.tween_callback(init_input_event_queue)
			tween.tween_callback(func(): gamestate = GameState.KEY_INPUT_SEQUENCE)

		elif trigger == DialogueLine.Trigger.AFTER || trigger == DialogueLine.Trigger.BEFORE:
			var tween = get_tree().create_tween()
			if trigger == DialogueLine.Trigger.AFTER and len(dialogue_module.get_next_dialogue_text()) > 0:
				tween.tween_await(Events.end_text)
			# else BEFORE
			tween.tween_callback(Events.next_room.emit)
			tween.tween_callback(dialogue_module.reset_failure_ctr)

	elif gamestate == GameState.TRANSITION || gamestate == GameState.TRANSITION_WAITINPUT || gamestate == GameState.MENU:
		# these states don't change when checked
		pass

func _unhandled_input(event: InputEvent):
	# InputMap has "shift": Shift (latin equivalent)
	# triggers main player action
	if gamestate == GameState.MENU || gamestate == GameState.TRANSITION:
		return
	elif gamestate == GameState.KEY_INPUT_SEQUENCE:
		if event is InputEventKey:
			if is_next_input_in_queue(event):
				%Highlight/AnimationPlayer.play("burst")
				input_event_queue.pop_back()
				if !input_event_queue.is_empty():
					%KeyLabel.set_text(input_event_queue.back())
					%Highlight.set_position(key_positions.get_position(input_event_queue.back(), scene_id))
				else:
					pause_input_sequence()
				press_key(get_key_str(event))
				_transition_state()
			elif event.is_action_pressed("ui_cancel"):
				$Menu.open()
			elif event.is_pressed() && !event.is_echo():
				Events.bad_input.emit()
				press_key(get_key_str(event))
		elif event is InputEventMouseButton && event.is_pressed() && !event.is_echo():
			Events.bad_input.emit()
			press_key("MB") # TODO: haven't added mouse buttons yet
	elif gamestate == GameState.DIALOGUE:
		if !input_paused and (event is InputEventMouseButton && event.is_pressed() && !event.is_echo()):
			advance_dialogue()
		elif input_paused and (event is InputEventMouseButton && event.is_pressed() && !event.is_echo()):
			Events.skip_text.emit()
		elif event.is_action_pressed("ui_cancel"):
			$Menu.open()

func is_next_input_in_queue(event: InputEvent) -> bool:
	# print_debug("keycode string: ", OS.get_keycode_string(event.keycode))
	if input_event_queue.back() == "shift" && OS.get_keycode_string(event.keycode) == "Shift":
		return true
	var pressed_position = key_positions.get_position(
		OS.get_keycode_string(event.keycode),
		scene_id
	)
	var target_position = key_positions.get_position(
		input_event_queue.back(),
		scene_id
	)
	# input valid if matches position - TODO: fix bug in the 3rd act
	#return event is InputEventKey && event.is_pressed() && !event.is_echo() \
	#		&& pressed_position == target_position
	# input valid if matches exact key
	return event is InputEventKey && event.is_pressed() && !event.is_echo() \
	 		&& OS.get_keycode_string(event.keycode) == input_event_queue.back()

func get_key_str(event: InputEventKey) -> String:
	if OS.get_keycode_string(event.keycode) == "Shift":
		return "L_SHIFT" \
				if event.as_text_location() == "left" \
				else "R_SHIFT"
	return OS.get_keycode_string(event.keycode)

func init_input_event_queue():
	input_event_queue.append("Shift")
	set_press_key_audio()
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
	%KeyLabel.set_text(input_event_queue.back())
	if easy_mode:
		%KeyLabel.set_visible(true)
	%Highlight.set_position(key_positions.get_position(input_event_queue.back(), scene_id))

	%DeathTimer.resume()
	%DeathTimer.start(sequence_time)

func pause_input_sequence():
	%KeyLabel.set_text("")
	%KeyLabel.set_visible(false)
	%Highlight.set_position(Vector2(-60, -60)) # offscreen
	%DeathTimer.pause()

func press_key(key_str: String):
	%PlayerHand/AnimationPlayer.stop()
	%PlayerHand/AnimationPlayer.play("press_key")

	var anim_duration = %PlayerHand/AnimationPlayer.current_animation_length
	var to_key_duration = anim_duration * 0.3
	var hold_duration = anim_duration * 0.6
	var from_key_duration = anim_duration * 0.1
	var key_pos = key_positions.get_position(key_str, scene_id)

	if press_key_tween != null: press_key_tween.kill()
	press_key_tween = get_tree().create_tween()
	press_key_tween.tween_property(%PlayerHand/Pointer, "position", key_pos, to_key_duration)
	press_key_tween.tween_interval(hold_duration)
	press_key_tween.tween_property(%PlayerHand/Pointer, "position", pointer_positions[scene_id], from_key_duration)

func set_press_key_audio():
	%PlayerHand/AnimationPlayer.get_animation("press_key").track_set_enabled(4, false)
	%PlayerHand/AnimationPlayer.get_animation("press_key").track_set_enabled(5, false)
	%PlayerHand/AnimationPlayer.get_animation("press_key").track_set_enabled(6, false)
	%PlayerHand/AnimationPlayer.get_animation("press_key").track_set_enabled(4 + scene_id, true)

func advance_dialogue():
	input_paused = true
	Events.start_text.emit(dialogue_module.get_next_dialogue_text(),
							dialogue_module.get_next_dialogue_duration())
	if dialogue_module.get_next_dialogue_audio() != null:
		Events.play_sfx.emit(dialogue_module.get_next_dialogue_audio())
	_transition_state()
	dialogue_module.advance_dialogue()

func _dialogue_played():
	input_paused = false

func _next_room():
	gamestate = GameState.TRANSITION
	%DeathTimer.pause()
	%KeyLabel.set_visible(false)
	Events.end_audio.emit()

	scene_id += 1
	if scene_id == room_groups.size():
		Events.victory.emit()
		return
	if scene_id > room_groups.size():
		Events.start_room_change.emit(4)
		Events.return_main_menu.emit()
		dialogue_module.reset_failure_ctr()
		scene_id = 0
		return
	Events.start_room_change.emit(scene_id)

	await Events.mid_room_change
	%PlayerHand/Pointer.position = pointer_positions[scene_id]
	for group in room_groups:
		for node in get_tree().get_nodes_in_group(group):
			if group == room_groups[scene_id - 1] && node.has_method("_on_room_exit"):
				node._on_room_exit()
			else:
				node.set_visible(false)
	for node in get_tree().get_nodes_in_group(room_groups[scene_id]):
		if node.has_method("_on_room_enter"):
			node._on_room_enter()
		else:
			node.set_visible(true)

	await Events.end_room_change
	_start_room()

func _game_over():
	gamestate = GameState.TRANSITION

	Events.start_room_change.emit(3)
	await Events.mid_room_change

	$GameOver.set_dialogue_module(dialogue_module)
	$GameOver.open()
	scene_id = scene_id-1

	await Events.end_room_change
	gamestate = GameState.TRANSITION_WAITINPUT

func _victory():
	gamestate = GameState.TRANSITION

	Events.start_room_change.emit(4)
	await Events.mid_room_change

	$Victory.open()

	await Events.end_room_change
	gamestate = GameState.TRANSITION_WAITINPUT
