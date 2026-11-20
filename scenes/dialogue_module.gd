extends Node
class_name DialogueModule

var test_bank = ["first line of text.", 
	"second line of text.", 
	"third line of text."]
var currIndex = 0

# returns dummy dialogue for now
# TODO: make this script load in a dialogue / audio bank

func get_next_dialogue_text() -> String:
	var next_line = test_bank[currIndex]
	currIndex = (currIndex + 1) % len(test_bank)
	return next_line
	
func get_next_dialogue_audio() -> AudioStream:
	return null
