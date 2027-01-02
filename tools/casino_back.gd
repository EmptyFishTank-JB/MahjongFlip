extends "res://tools/printed_mat.gd"
## The print on the "Casino felt" tile back: the same either way up. Drawn 95 x 125.


const Cloth := preload("res://assets/backs/felt.png")


func _draw() -> void:
	room = Vector2(95, 125)
	draw_texture_rect(Cloth, Rect2(0, 0, 125, 125), false)
	draw_set_transform(room * 0.045, 0.0, Vector2.ONE * 0.91)  # clear of the resin's edge
	_frame()
	var at := room / 2.0
	var r := 29.0
	draw_circle(at, r, GOLD)
	for i in 20:
		var slice := PackedVector2Array()
		for k in 5:
			slice.append(at + Vector2.from_angle(TAU * (i + k / 4.0) / 20) * r * 0.94)
		for k in 5:
			slice.append(at + Vector2.from_angle(TAU * (i + 1 - k / 4.0) / 20) * r * 0.72)
		draw_colored_polygon(slice, RED if i % 2 == 0 else BLACK)
		var way := Vector2.from_angle(TAU * i / 20)
		draw_line(at + way * r * 0.70, at + way * r * 0.96, GOLD, 0.7)
	draw_circle(at, r * 0.67, DEEP)
	draw_arc(at, r * 0.61, 0, TAU, 90, GOLD, 0.6)
	for i in 4:
		var turn := i * PI / 2
		_suit(0 if i % 2 == 0 else 1, at + Vector2(0, -r * 0.37).rotated(turn), r * 0.19, CREAM if i % 2 == 0 else Color("d8404a"), turn)
	_star(at, r * 0.16, GOLD, 8)
	for side: float in [-1.0, 1.0]:
		_star(at + Vector2(0, side * 42), 3.4, GOLD, 4)
		for x: float in [-1.0, 1.0]:
			_suit(3, at + Vector2(x * 11, side * 42), 2.6, Color("d8404a"))
			draw_line(at + Vector2(x * 16, side * 42), at + Vector2(x * 27, side * 42), GOLD, 0.7)
