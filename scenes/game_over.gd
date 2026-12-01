extends CanvasLayer

var dialogue_module = null 
@export var text_label : Label = null 

func _ready():
	close()
	Events.mid_room_change.connect(close)

func _input(event: InputEvent):
	if $/root/World.gamestate == Main.GameState.TRANSITION: return
	if event is InputEventKey or (event is InputEventMouseButton && event.is_pressed() && !event.is_echo()):
		Events.next_room.emit()
	$/root.set_input_as_handled() # input won't propagate to main

func set_dialogue_module(dm):
	dialogue_module = dm

func open():
	set_visible(true)
	set_process_input(true)
	if dialogue_module != null:
		text_label.text = dialogue_module.get_next_failure_text()
		dialogue_module.advance_failure_dialogue()
	print_debug("game over")

func close():
	set_visible(false)
	set_process_input(false)
	print_debug("trying again")
