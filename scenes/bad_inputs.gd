extends Node2D


var bad_inputs: int = 0
@onready var max_bad_inputs = $/root/World.max_bad_inputs


func _ready():
	Events.mid_room_change.connect(reset)
	Events.bad_input.connect(increment)
	reset()


func increment():
	bad_inputs += 1
	print_debug("bad input ", bad_inputs)
	match bad_inputs:
		1:
			$BadInput1.text = "X"
			$BadInput1.remove_theme_color_override("font_color")
			$BadInput1.add_theme_color_override("font_color", Color("e33a37"))
			$BadInput1.add_theme_color_override("font_shadow_color", Color("e33a37e1"))
			$BadInput1.add_theme_color_override("font_outline_color", Color("8f1809"))
			$BadInput1/AnimationPlayer.play("pulse")
		2:
			$BadInput2.text = "X"
			$BadInput2.remove_theme_color_override("font_color")
			$BadInput2.add_theme_color_override("font_color", Color("e33a37"))
			$BadInput2.add_theme_color_override("font_shadow_color", Color("e33a37e1"))
			$BadInput2.add_theme_color_override("font_outline_color", Color("8f1809"))
			$BadInput2/AnimationPlayer.play("pulse")
			Events.game_over.emit()

func reset():
	bad_inputs = 0
	$BadInput1.text = "O"
	$BadInput1.remove_theme_color_override("font_color")
	$BadInput1.add_theme_color_override("font_color", Color("3970e3"))
	$BadInput1.remove_theme_color_override("font_shadow_color")
	$BadInput1.remove_theme_color_override("font_outline_color")
	$BadInput1/AnimationPlayer.play("pulse")
	$BadInput2.text = "O"
	$BadInput2.remove_theme_color_override("font_color")
	$BadInput2.add_theme_color_override("font_color", Color("3970e3"))
	$BadInput2.remove_theme_color_override("font_shadow_color")
	$BadInput2.remove_theme_color_override("font_outline_color")
	$BadInput2/AnimationPlayer.play("pulse")
