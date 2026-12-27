extends "res://tools/tile_art.gd"
## Only the corner marks, laid over a painted face.

func _init() -> void:
	fit = 1.0


func _draw() -> void:
	if kind < 27:
		_mark(str(kind % 9 + 1), false, RED)
	elif kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, RED)
	elif kind < 34:
		_mark(DRAGON_LABELS[kind - 31], false, RED)
	elif kind < 38:
		_glyph(FLOWERS[kind - 34], Vector2(-23, -35.5), roundi(FLOWER_NAME), PINK, 1)
		_mark(str(kind - 33), true, RED)
	else:
		_mark(str(kind - 37), false, INK)
		_mark(SEASON_LABELS[kind - 38], true, RED)
