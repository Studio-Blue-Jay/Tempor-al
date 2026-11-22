extends Node
class_name DialogueModule

const DIALOGUE: Registry = preload("res://assets/dialogue/dialogue_registry.tres")
var test_bank = []
var currIndex = 0

# returns looping dummy dialogue for now

func retrieve_lines_from_registry(scene_id):
	var scene_dialogue := DIALOGUE.filter(&"scene_id", scene_id)
	for res_id in scene_dialogue:
		test_bank.append(DIALOGUE.load_entry(res_id))

func empty_lines():
	test_bank = []
	currIndex = 0

func get_next_dialogue_text() -> String:
	return test_bank[currIndex].line_text

func get_next_dialogue_duration() -> float:
	return test_bank[currIndex]._get_line_length()

func get_next_dialogue_audio() -> AudioStream:
	return test_bank[currIndex].audio_resource

func get_next_dialogue_trigger() -> DialogueLine.Trigger:
	return test_bank[currIndex].trigger

func advance_dialogue():
	currIndex = (currIndex + 1) % len(test_bank)
