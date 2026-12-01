extends Node
class_name DialogueModule

const DIALOGUE: Registry = preload("res://assets/dialogue/dialogue_registry.tres")
var lines = []
var currIndex = 0

var failureLines = []
var currFailureIndex = 0

# returns looping dummy dialogue for now

func retrieve_lines_from_registry(scene_id):
	var scene_dialogue := DIALOGUE.filter(&"scene_id", scene_id)
	for res_id in scene_dialogue:
		var entry = DIALOGUE.load_entry(res_id)
		if !entry.is_failure_line: #is normal
			lines.append(entry)
		else:
			failureLines.append(entry)
	lines.sort_custom(func(a, b): return a.line_id < b.line_id)
	failureLines.sort_custom(func(a, b): return a.line_id < b.line_id)

func empty_lines():
	lines = []
	currIndex = 0
	failureLines = []

func reset_failure_ctr():
	currFailureIndex = 0

func get_next_dialogue_text() -> String:
	return lines[currIndex].line_text

func get_next_dialogue_duration() -> float:
	return lines[currIndex]._get_line_length()

func get_next_dialogue_audio() -> AudioStream:
	return lines[currIndex].audio_resource

func get_next_dialogue_trigger() -> DialogueLine.Trigger:
	return lines[currIndex].trigger

func advance_dialogue():
	currIndex = (currIndex + 1) % len(lines)

func get_next_failure_text() -> String:
	# print(currFailureIndex)
	return failureLines[currFailureIndex].line_text

func advance_failure_dialogue():
	currFailureIndex = (currFailureIndex + 1) % len(failureLines)
