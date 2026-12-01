extends CanvasLayer
var click = load("res://assets/audio/Computer-Mouse-Computer-Mouse-Enter-Key-Click_GEN-HD3-33882.wav")

func _ready():
	set_visible(false)
	set_process_input(false)
	var bus_idx = AudioServer.get_bus_index("Master")
	%MasterVol.value = AudioServer.get_bus_volume_linear(bus_idx)
	bus_idx = AudioServer.get_bus_index("Music")
	%MusicVol.value = AudioServer.get_bus_volume_linear(bus_idx)
	bus_idx = AudioServer.get_bus_index("SFX")
	%SFXVol.value = AudioServer.get_bus_volume_linear(bus_idx)

func _input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		close()
	if event is InputEventKey:
		$/root.set_input_as_handled() # blocks input keys from handled by game

func _on_master_vol_drag_ended(value_changed: bool) -> void:
	if !value_changed: pass
	var bus_idx = AudioServer.get_bus_index("Master")
	var volume_linear = %MasterVol.value
	AudioServer.set_bus_volume_linear(bus_idx, volume_linear)
	print_debug("set master bus [", bus_idx, "] volume to ", volume_linear)

func _on_music_vol_drag_ended(value_changed: bool) -> void:
	if !value_changed: pass
	var bus_idx = AudioServer.get_bus_index("Music")
	var volume_linear = %MusicVol.value
	AudioServer.set_bus_volume_linear(bus_idx, volume_linear)
	print_debug("set music bus [", bus_idx, "] volume to ", volume_linear)

func _on_sfx_vol_drag_ended(value_changed: bool) -> void:
	if !value_changed: pass
	var bus_idx = AudioServer.get_bus_index("SFX")
	var volume_linear = %SFXVol.value
	AudioServer.set_bus_volume_linear(bus_idx, volume_linear)
	print_debug("set sfx bus [", bus_idx, "] volume to ", volume_linear)

func _on_back_to_game_pressed() -> void:
	close()


func open():
	set_visible(true)
	set_process_input(true)
	print_debug("menu open")

func close():
	set_visible(false)
	set_process_input(false)
	Events.play_sfx.emit(click)
	print_debug("menu close")


func _on_easy_mode_pressed() -> void:
	Events.play_sfx.emit(click)
	Events.toggle_easy_mode.emit()

func _on_quit_game_pressed() -> void:
	Events.play_sfx.emit(click)
	get_tree().quit()
