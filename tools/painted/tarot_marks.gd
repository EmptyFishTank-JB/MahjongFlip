extends "res://tools/tile_art.gd"
## Only the corner marks of the tarot set: gold and silver, in the clear letters.


func _init() -> void:
	fit = 1.0
	clear_numbers = true


func _draw() -> void:
	var gold := Color("f3cd6e")
	var silver := Color("f3f5ff")
	if kind < 27:
		_mark(str(kind % 9 + 1), false, gold)
	elif kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, silver)
	elif kind < 34:
		_mark(DRAGON_LABELS[kind - 31], false, gold)
	elif kind < 38:  # a blossom, as any two flowers make a pair
		var spot := Vector2(-MARK_EDGE + 8, MARK_Y + 1)
		for i in 5:
			draw_circle(spot + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 5.0, 3.8, Color("f0879a"))
		draw_circle(spot, 2.7, gold)
		_mark(str(kind - 33), true, gold)
	elif kind < 42:
		_mark(str(kind - 37), false, silver)
		_mark(SEASON_LABELS[kind - 38], true, gold)
