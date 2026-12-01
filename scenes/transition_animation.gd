extends CanvasLayer

var tween: Tween = null
@export var transition_in_time = 0.8
@export var transition_out_time = 0.8

var default_background: Texture2D = preload("res://assets/sprites/black_pixel.png")
@export var transition_background_1: Texture2D = default_background
@export var transition_background_2: Texture2D = default_background
@export var transition_background_3: Texture2D = default_background
@export var transition_background_lose: Texture2D = default_background
@export var transition_background_win: Texture2D = default_background
enum Background {
	ROOM_1,
	ROOM_2,
	ROOM_3,
	LOSE,
	WIN,
}


func _ready() -> void:
	Events.start_room_change.connect(_transition_in)
	Events.mid_room_change.connect(_transition_out)
	set_background(0)


func _transition_in(transition_bg_id):
	# if tween != null: tween.kill()
	set_background(transition_bg_id)
	tween = get_tree().create_tween()
	tween.tween_property(%Panel, "custom_minimum_size", Vector2(1400, 1400), transition_in_time)
	tween.tween_callback(Events.mid_room_change.emit)

func _transition_out():
	# if tween != null: tween.kill()
	tween = get_tree().create_tween()
	tween.tween_property(%Panel, "custom_minimum_size", Vector2(0, 0), transition_out_time)
	tween.tween_callback(Events.end_room_change.emit)


func set_background(bg: Background):
	var background = default_background
	match bg:
		Background.ROOM_1: # 0
			background = transition_background_1
		Background.ROOM_2: # 1
			background = transition_background_2
		Background.ROOM_3: # 2
			background = transition_background_3
		Background.LOSE: # lose
			background = transition_background_lose
		Background.WIN: # win
			background = transition_background_win
	%Panel.material.set_shader_parameter("image", background)
