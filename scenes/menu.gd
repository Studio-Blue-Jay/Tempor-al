extends CanvasLayer


func _ready():
	close()
	var bus_idx = AudioServer.get_bus_index("Master")
	%MasterVol.value = AudioServer.get_bus_volume_linear(bus_idx)
	bus_idx = AudioServer.get_bus_index("Music")
	%MusicVol.value = AudioServer.get_bus_volume_linear(bus_idx)
	bus_idx = AudioServer.get_bus_index("Narrator")
	%NarratorVol.value = AudioServer.get_bus_volume_linear(bus_idx)

func _input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		close()
		$/root.set_input_as_handled() # input won't propagate to main
	if event.is_action_pressed("shift"):
		$/root.set_input_as_handled() # input won't propagate to main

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

func _on_narrator_vol_drag_ended(value_changed: bool) -> void:
	if !value_changed: pass
	var bus_idx = AudioServer.get_bus_index("Narrator")
	var volume_linear = %NarratorVol.value
	AudioServer.set_bus_volume_linear(bus_idx, volume_linear)
	print_debug("set narrator bus [", bus_idx, "] volume to ", volume_linear)

func _on_back_to_game_pressed() -> void:
	close()


func open():
	set_visible(true)
	set_process_input(true)
	print_debug("menu open")

func close():
	set_visible(false)
	set_process_input(false)
	print_debug("menu close")
