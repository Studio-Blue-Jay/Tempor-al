extends CanvasLayer
var gametween = null
var click = load("res://assets/audio/Computer-Mouse-Computer-Mouse-Enter-Key-Click_GEN-HD3-33882.wav")

func _ready() -> void:
	Events.return_main_menu.connect(_reset_main_menu)

func _on_start_game() -> void:
	if gametween == null:
		Events.play_sfx.emit(click)
		gametween = get_tree().create_tween()
		gametween.tween_callback(func(): Events.start_game.emit())
		gametween.tween_property(%MenuPanel, "modulate", Color(0, 0, 0, 0), 2.0)
		gametween.tween_callback(func(): self.visible = false)

func _reset_main_menu():
	%MenuPanel.modulate = Color(1, 1, 1, 1)
	self.visible = true
	gametween = null

func _on_quit_game_pressed() -> void:
	if gametween == null:
		Events.play_sfx.emit(click)
		get_tree().quit()
