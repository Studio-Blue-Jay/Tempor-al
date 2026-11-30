class_name KeyPositions
extends Node


var room_2_positions = {
	"Q": Vector2(139, 411),
	"W": Vector2(179, 411),
	"E": Vector2(219, 411),
	"R": Vector2(259, 411),
	"T": Vector2(299, 411),
	"Y": Vector2(339, 411),
	"U": Vector2(379, 411),
	"I": Vector2(419, 411),
	"O": Vector2(459, 411),
	"P": Vector2(499, 411),
	"A": Vector2(152, 447),
	"S": Vector2(192, 447),
	"D": Vector2(232, 447),
	"F": Vector2(272, 447),
	"G": Vector2(312, 447),
	"H": Vector2(352, 447),
	"J": Vector2(392, 447),
	"K": Vector2(432, 447),
	"L": Vector2(472, 447),
	"Z": Vector2(170, 490),
	"X": Vector2(210, 490),
	"C": Vector2(250, 490),
	"V": Vector2(290, 490),
	"B": Vector2(330, 490),
	"N": Vector2(370, 490),
	"M": Vector2(410, 490),
	"L_SHIFT": Vector2(111, 490),
	"R_SHIFT": Vector2(602, 490),
	# TODO: add mouse buttons and additional keys
}


func get_position(key_str: String, scene_id: int) -> Vector2:
	match scene_id:
		0:
			return $"../%PlayerHand/Room1Position".position
		1:
			if room_2_positions.has(key_str):
				return room_2_positions[key_str]
			return $"../%PlayerHand/Room2Position".position
		2:
			return $"../%PlayerHand/Room3Position".position
	return %Vector2.ZERO # should never be hit
