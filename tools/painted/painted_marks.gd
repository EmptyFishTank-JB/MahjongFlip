extends "res://tools/tile_art.gd"
## Only the corner marks, laid over a painted face.

const Base := preload("res://tools/tile_art.gd")

var on_dark := false  # for the black set


func _init() -> void:
	fit = 1.0


func _draw() -> void:
	var red := Color("ea4433") if on_dark else Base.RED
	var ink := Color("f7f1e4") if on_dark else Base.INK
	var pink := Color("e9bc55") if on_dark else Base.PINK
	if kind < 27:
		_mark(str(kind % 9 + 1), false, red)
	elif kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, red)
	elif kind < 34:
		_mark(DRAGON_LABELS[kind - 31], false, red)
	elif kind < 38:
		_glyph(FLOWERS[kind - 34], Vector2(-23, -35.5), roundi(FLOWER_NAME), pink, 1)
		_mark(str(kind - 33), true, red)
	else:
		_mark(str(kind - 37), false, ink)
		_mark(SEASON_LABELS[kind - 38], true, red)
