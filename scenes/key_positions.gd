class_name KeyPositions
extends Node


@onready var alphas = get_parent().alphas

var room_1_positions = [
	Vector2(174, 438), # alphas % 5 (0)
	Vector2(300, 324), # alphas % 5 (1)
	Vector2(662, 317), # alphas % 5 (2)
	Vector2(784, 431), # alphas % 5 (3)
	Vector2(867, 539), # alphas % 5 (4)
	Vector2(467, 513), # OTHER
	Vector2(480, 301), # SHIFT
]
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
var room_3_positions = {
	"QWEASDZXC": Vector2(188, 510), # LEFT
	"RTYUFGHV": Vector2(593, 261), # MID
	"IOPJKLBNM": Vector2(829, 518), # RIGHT
	"SHIFT": Vector2(1037, 509), # SHIFT
	"MID_ALT": Vector2(397, 271), # MID ALT
}


func get_position(key_str: String, scene_id: int) -> Vector2:
	key_str = key_str.to_upper()
	# print_debug("getting key position for string ", key_str)
	match scene_id:
		0:
			if key_str.contains("SHIFT"):
				return room_1_positions[len(room_1_positions) - 1]
			elif alphas.contains(key_str):
				return room_1_positions[alphas.find(key_str) % 5]
			else:
				return room_1_positions[len(room_1_positions) - 2]
		1:
			if key_str == "SHIFT":
				return room_2_positions["R_SHIFT"]
			if room_2_positions.has(key_str) || key_str.contains("SHIFT"):
				return room_2_positions[key_str]
			return $"../%PlayerHand/Room2Position".position
		2:
			if key_str.contains("SHIFT"):
				return room_3_positions["SHIFT"]
			elif len(key_str) == 1:
				for key in room_3_positions.keys():
					if key.contains(key_str):
						if key == "RTYUFGHV":
							var rng = RandomNumberGenerator.new()
							rng.randomize()
							key = key if rng.randi_range(0, 1) == 1 else "MID_ALT"
						return room_3_positions[key]
			return $"../%PlayerHand/Room3Position".position
	return %Vector2.ZERO # should never be hit
