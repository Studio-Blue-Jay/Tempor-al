extends Node2D


var text: String = "": set = set_text


func set_text(new_text: String):
	text = new_text
	$Room1.text = text
	$Room2.text = text
	$Room3.text = text
