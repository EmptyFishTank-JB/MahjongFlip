extends "res://tools/picture_art.gd"
## The "Animals" faces: paw prints, fish and birds, then big cats, bears, baby
## animals and an animal for each season.

const BROWN := Color("8a5230")
const DARK := Color("2b2523")
const CREAM := Color("fdeccd")
const BLUSH := Color(0.95, 0.45, 0.45, 0.5)
const HAZEL := Color("7a4420")


func _draw_pip(suit: int, at: Vector2, r: float, row: int) -> void:
	match suit:
		0: _paw(at, r)
		1:
			if r > 30.0:
				_koi()
			else:
				_fish(at, r, Color("2560a8") if row % 2 == 0 else Color("e2701c"))
		2:
			if r > 30.0:
				_hummingbird()
			else:
				_small_bird(at, r, Color("1f8a5b") if row % 2 == 0 else Color("cf3a34"))


func _paw(at: Vector2, r: float) -> void:
	_at(at, r)
	var toes := [[-0.70, -0.06, -0.45], [-0.27, -0.55, -0.12], [0.27, -0.55, 0.12], [0.70, -0.06, 0.45]]
	var pad := [Vector2(0, -0.10), Vector2(0.42, 0.20), Vector2(0.60, 0.60), Vector2(0.28, 0.80), Vector2(0, 0.72), Vector2(-0.28, 0.80), Vector2(-0.60, 0.60), Vector2(-0.42, 0.20)]
	var big := r > 30.0
	_blob(pad, BROWN, 0.05 if big else 0.0)
	for toe: Array in toes:
		_ellipse(Vector2(toe[0], toe[1]), Vector2(0.20, 0.29), toe[2], BROWN)
	if not big:
		return
	_fur(Vector2(0, 0.38), Vector2(0.42, 0.34), Vector2(0, 0.4), BROWN, 90)
	_blob(pad.map(func(p: Vector2) -> Vector2: return p * 0.66 + Vector2(0, 0.15)), Color("ef9d92"))
	_shine(Vector2(-0.12, 0.22), Vector2(0.15, 0.06), -0.4)
	for toe: Array in toes:
		_ellipse(Vector2(toe[0], toe[1] + 0.03), Vector2(0.115, 0.17), toe[2], Color("ef9d92"))
		_shine(Vector2(toe[0] - 0.03, toe[1] - 0.05), Vector2(0.045, 0.03), toe[2])


func _fish(at: Vector2, r: float, color: Color) -> void:
	_at(at, r)
	var fin := color.darkened(0.18)
	_blob([Vector2(0.42, 0), Vector2(0.98, -0.54), Vector2(0.82, 0), Vector2(0.98, 0.54)], fin)
	_blob([Vector2(-0.25, -0.42), Vector2(0.10, -0.76), Vector2(0.34, -0.30), Vector2(0, -0.2)], fin)
	_blob([Vector2(-0.12, 0.34), Vector2(0.12, 0.66), Vector2(0.24, 0.28)], fin)
	_blob([Vector2(-0.98, 0.02), Vector2(-0.55, -0.44), Vector2(0.05, -0.44), Vector2(0.60, 0), Vector2(0.05, 0.44), Vector2(-0.55, 0.44)], color)
	_blob([Vector2(-0.90, 0.10), Vector2(-0.45, 0.20), Vector2(0.28, 0.16), Vector2(0.02, 0.38), Vector2(-0.52, 0.38)], color.lightened(0.55))
	_arc(Vector2(-0.80, 0), 0.42, -62, 62, 0.08, color.darkened(0.35))
	for x: float in [0.02, 0.28]:
		_arc(Vector2(x - 0.24, -0.04), 0.24, -60, 60, 0.07, color.lightened(0.5))
	draw_circle(Vector2(-0.68, -0.12), 0.15, Color.WHITE)
	draw_circle(Vector2(-0.70, -0.12), 0.085, INK)


## The 1 of fish: a plump koi with trailing fins.
func _koi() -> void:
	var white := Color("fbf4ea")
	var red := Color("e2461c")
	var fin := Color("f6b08a")
	_at(MIDDLE + Vector2(0, 2), 43, -0.42)
	for i in 7:  # tail, like silk
		var way := Vector2.from_angle(-0.95 + i * 0.32)
		_leaf(Vector2(0.52, 0.02), Vector2(0.52, 0.02) + way * (0.58 - 0.10 * absf(cos(i * PI / 6.0 + PI / 2)) + (0.10 if i in [0, 1, 5, 6] else 0.0)), 0.13, fin if i % 2 else red.lightened(0.25), white)
	for i in 5:  # back fin
		_leaf(Vector2(-0.22 + i * 0.12, -0.28), Vector2(-0.02 + i * 0.13, -0.66 + i * 0.06), 0.095, fin if i % 2 else red.lightened(0.2), white)
	for i in 4:  # belly fin
		_leaf(Vector2(0.10, 0.24), Vector2(0.16 + i * 0.11, 0.60 - i * 0.05), 0.075, fin, white)
	_blob([Vector2(-0.98, 0.02), Vector2(-0.80, -0.24), Vector2(-0.40, -0.40), Vector2(0.10, -0.34), Vector2(0.48, -0.12), Vector2(0.64, 0.0), Vector2(0.48, 0.14), Vector2(0.08, 0.34), Vector2(-0.42, 0.40), Vector2(-0.80, 0.26)], white)
	_blob([Vector2(-0.86, -0.17), Vector2(-0.62, -0.32), Vector2(-0.50, -0.20), Vector2(-0.58, 0.0), Vector2(-0.76, 0.0)], red)
	_blob([Vector2(-0.36, -0.385), Vector2(-0.02, -0.355), Vector2(0.14, -0.20), Vector2(0.06, 0.06), Vector2(-0.14, 0.12), Vector2(-0.26, -0.04), Vector2(-0.38, -0.14)], red)
	_blob([Vector2(0.24, -0.25), Vector2(0.46, -0.12), Vector2(0.52, 0.02), Vector2(0.34, 0.06), Vector2(0.24, -0.08)], red)
	for row in 5:  # scales
		for i in 8:
			var spot := Vector2(-0.36 + i * 0.115 + (row % 2) * 0.057, -0.24 + row * 0.115)
			if absf(spot.y) < 0.30 - maxf(0.0, spot.x) * 0.45:
				_arc(spot, 0.062, -70, 70, 0.018, Color(0.55, 0.20, 0.10, 0.45))
	_arc(Vector2(-0.70, 0.02), 0.27, -62, 62, 0.035, Color("c98f78"))
	for i in 4:  # side fin
		_leaf(Vector2(-0.38, 0.14), Vector2(-0.22 + i * 0.09, 0.58 - i * 0.10), 0.085, fin if i % 2 else red.lightened(0.25), white)
	_eye(Vector2(-0.74, -0.04), 0.075, Color("4a2c1a"))
	_line([Vector2(-0.94, 0.10), Vector2(-0.86, 0.13)], 0.03, Color("b0503a"))
	for whisker: Vector2 in [Vector2(-1.06, 0.26), Vector2(-0.94, 0.34)]:
		draw_line(Vector2(-0.90, 0.13), whisker, Color("d08a70"), 0.028)
	draw_set_transform(MIDDLE)
	for bubble: Vector3 in [Vector3(-34, -6, 4.0), Vector3(-26, -17, 2.8), Vector3(-36, -20, 2.0)]:
		draw_arc(Vector2(bubble.x, bubble.y), bubble.z, 0, TAU, 24, Color("5fa3cc"), 1.3)


func _small_bird(at: Vector2, r: float, color: Color) -> void:
	_at(at, r)
	_shape([Vector2(0.30, 0.02), Vector2(1.0, -0.44), Vector2(0.90, -0.08), Vector2(0.45, 0.42)], color.darkened(0.25))
	for x: float in [-0.14, 0.12]:
		_line([Vector2(x, 0.5), Vector2(x - 0.04, 0.90)], 0.08, Color("b8641a"))
	_blob([Vector2(-0.52, -0.74), Vector2(-0.12, -0.56), Vector2(0.18, -0.12), Vector2(0.56, 0.14), Vector2(0.30, 0.56), Vector2(-0.24, 0.62), Vector2(-0.66, 0.22), Vector2(-0.82, -0.38)], color)
	_blob([Vector2(-0.64, -0.06), Vector2(-0.30, 0.10), Vector2(-0.10, 0.52), Vector2(-0.42, 0.52), Vector2(-0.64, 0.24)], CREAM)
	_shape([Vector2(-0.76, -0.52), Vector2(-1.06, -0.30), Vector2(-0.74, -0.24)], Color("f0951f"))
	_leaf(Vector2(-0.16, -0.02), Vector2(0.62, 0.24), 0.20, color.darkened(0.15))
	_leaf(Vector2(-0.12, 0.0), Vector2(0.44, 0.14), 0.13, color.lightened(0.45))
	draw_circle(Vector2(-0.52, -0.42), 0.14, Color.WHITE)
	draw_circle(Vector2(-0.54, -0.42), 0.085, INK)


## The 1 of birds: a hummingbird sipping from a trumpet flower.
func _hummingbird() -> void:
	var teal := Color("12806f")
	var lime := Color("4bb34a")
	_at(MIDDLE, 43)
	# the flower
	_line([Vector2(-0.98, 0.98), Vector2(-0.96, 0.62), Vector2(-0.84, 0.40)], 0.06, GREEN)
	_leaf(Vector2(-0.98, 0.90), Vector2(-0.52, 0.72), 0.10, GREEN, Color("8fcf9c"))
	_blob([Vector2(-0.90, 0.46), Vector2(-0.78, 0.38), Vector2(-0.56, 0.02), Vector2(-0.80, -0.10), Vector2(-0.98, 0.08), Vector2(-0.94, 0.34)], Color("e0457b"))
	for petal: float in [-2.9, -2.2, -1.4, -0.6, 0.1]:
		_leaf(Vector2(-0.76, -0.02), Vector2(-0.76, -0.02) + Vector2.from_angle(petal) * 0.27, 0.10, Color("f07ba3"))
	draw_circle(Vector2(-0.76, -0.03), 0.07, GOLD)
	# far wing, raised
	for i in 6:
		_leaf(Vector2(0.16, -0.10), Vector2(0.10, -0.18) + Vector2.from_angle(-1.95 + i * 0.15) * (0.82 - i * 0.05), 0.10, teal.darkened(0.25).lerp(Color("2a4f9e"), i / 7.0))
	# tail
	for i in 5:
		_leaf(Vector2(0.40, 0.46), Vector2(0.42, 0.44) + Vector2.from_angle(0.55 + i * 0.22) * (0.56 - absf(i - 2) * 0.04), 0.085, [Color("1d3f86"), Color("2560a8"), teal, Color("2560a8"), Color("1d3f86")][i])
	# body
	_blob([Vector2(-0.24, -0.52), Vector2(0.02, -0.44), Vector2(0.20, -0.16), Vector2(0.46, 0.20), Vector2(0.52, 0.52), Vector2(0.22, 0.46), Vector2(-0.10, 0.24), Vector2(-0.24, -0.06), Vector2(-0.42, -0.26), Vector2(-0.40, -0.44)], teal)
	_blob([Vector2(-0.18, -0.02), Vector2(0.02, 0.10), Vector2(0.24, 0.38), Vector2(0.14, 0.38), Vector2(-0.08, 0.22)], CREAM)
	for row in 4:  # little scales, green turning to teal
		for i in 5 - row / 2:
			var spot := Vector2(-0.10 + i * 0.115 + row * 0.035, -0.36 + i * 0.13 + row * 0.055)
			_arc(spot, 0.055, 10, 120, 0.022, lime.lerp(Color("8fe0c8"), row / 4.0))
	# throat
	_blob([Vector2(-0.44, -0.30), Vector2(-0.24, -0.22), Vector2(-0.10, -0.06), Vector2(-0.18, 0.04), Vector2(-0.32, -0.08)], Color("d42a6a"))
	for spot: Vector2 in [Vector2(-0.33, -0.20), Vector2(-0.23, -0.13), Vector2(-0.20, -0.02)]:
		_arc(spot, 0.045, 10, 130, 0.022, Color("ff9ac0"))
	# beak and eye
	_shape([Vector2(-0.42, -0.42), Vector2(-0.80, -0.08), Vector2(-0.38, -0.33)], Color("2b2523"))
	_eye(Vector2(-0.27, -0.38), 0.075, Color("4a2c1a"))
	_arc(Vector2(-0.27, -0.38), 0.10, 200, 330, 0.025, Color.WHITE)
	# near wing, spread wide
	for i in 8:
		_leaf(Vector2(0.10, -0.12), Vector2(0.12, -0.10) + Vector2.from_angle(-1.25 + i * 0.135) * (1.08 - i * 0.065), 0.105, Color("2560a8").lerp(teal, i / 6.0), Color("9fd8e8"))
	for i in 5:
		_leaf(Vector2(0.06, -0.12), Vector2(0.10, -0.10) + Vector2.from_angle(-1.15 + i * 0.20) * 0.50, 0.095, lime.lerp(teal, i / 5.0), Color("c8efb0"))


func _draw_special(which: int) -> void:
	match which:
		27: _lion()
		28: _tiger()
		29: _panther()
		30: _snow_leopard()
		31: _red_panda()
		32: _panda()
		33: _polar_bear()
		34: _chick()
		35: _bunny()
		36: _kitten()
		37: _puppy()
		38: _butterfly()
		39: _turtle()
		40: _fox()
		41: _penguin()


func _cat_ears(color: Color, inside: Color, out := 0.48, up := -0.50) -> void:
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * (out - 0.22), up + 0.16), Vector2(side * (out - 0.12), up - 0.17), Vector2(side * (out + 0.12), up - 0.16), Vector2(side * (out + 0.22), up + 0.08), Vector2(side * out, up + 0.24)], color, 0.02)
		_ellipse(Vector2(side * (out - 0.01), up + 0.01), Vector2(0.12, 0.13), side * 0.4, inside)
		_fur(Vector2(side * (out - 0.03), up + 0.06), Vector2(0.08, 0.08), Vector2(side * out, up + 0.3), CREAM, 14, 0.13)


## Eyes, muzzle, nose and whiskers, the same on every cat.
func _cat_features(eyes: Color, muzzle: Color, nose: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var at := Vector2(side * 0.31, -0.10)
		draw_colored_polygon(_smooth([at + Vector2(side * -0.20, 0.10), at + Vector2(side * -0.06, -0.11), at + Vector2(side * 0.14, -0.13), at + Vector2(side * 0.18, 0.02), at + Vector2(side * 0.02, 0.13)]), DARK)
		draw_colored_polygon(_smooth([at + Vector2(side * -0.14, 0.07), at + Vector2(side * -0.04, -0.07), at + Vector2(side * 0.11, -0.09), at + Vector2(side * 0.14, 0.01), at + Vector2(side * 0.02, 0.09)]), eyes)
		draw_colored_polygon(_smooth([at + Vector2(side * -0.12, 0.05), at + Vector2(side * 0.12, 0.03), at + Vector2(side * 0.02, 0.09)]), eyes.lightened(0.45))
		draw_circle(at + Vector2(side * 0.005, -0.005), 0.062, DARK)
		draw_circle(at + Vector2(-0.03, -0.035), 0.028, Color.WHITE)
	_ellipse(Vector2(0, 0.52), Vector2(0.19, 0.12), 0.0, muzzle.darkened(0.06))
	for side: float in [-1.0, 1.0]:
		_ellipse(Vector2(side * 0.155, 0.37), Vector2(0.21, 0.165), side * -0.1, muzzle)
		for y: float in [0.33, 0.39, 0.45]:
			draw_circle(Vector2(side * (0.20 + (y - 0.33) * 0.4), y), 0.018, DARK)
			draw_polyline(PackedVector2Array([Vector2(side * 0.24, y), Vector2(side * 0.52, y - 0.02 + (y - 0.38) * 0.8), Vector2(side * 0.80, y + 0.02 + (y - 0.39) * 2.4)]), Color(1, 1, 1, 0.9), 0.018)
		_arc(Vector2(side * 0.10, 0.36), 0.10, 15, 165, 0.035, DARK)
	_line([Vector2(0, 0.26), Vector2(0, 0.40)], 0.035, DARK)
	_blob([Vector2(-0.15, 0.17), Vector2(0, 0.15), Vector2(0.15, 0.17), Vector2(0.05, 0.29), Vector2(-0.05, 0.29)], nose)
	_shine(Vector2(-0.04, 0.19), Vector2(0.05, 0.02), 0.0)


func _head(color: Color) -> void:
	_blob([Vector2(0, -0.60), Vector2(0.44, -0.50), Vector2(0.66, -0.06), Vector2(0.60, 0.30), Vector2(0.30, 0.60), Vector2(0, 0.66), Vector2(-0.30, 0.60), Vector2(-0.60, 0.30), Vector2(-0.66, -0.06), Vector2(-0.44, -0.50)], color, 0.03)
	_fur(Vector2(0, -0.02), Vector2(0.56, 0.50), Vector2(0, 0.15), color, 150)


func _lion() -> void:
	_at(MIDDLE, 42)
	for ring: Array in [[26, 1.03, 0.13, Color("6e3210"), 0.0], [24, 0.96, 0.13, Color("99491a"), 0.5], [22, 0.86, 0.13, Color("c26a22"), 0.2], [20, 0.76, 0.12, Color("dc8a30"), 0.7]]:
		for i: int in ring[0]:
			var way := Vector2.from_angle(TAU * (i + ring[4]) / ring[0])
			_leaf(way * 0.3, way * ring[1] + way.orthogonal() * 0.08, ring[2], ring[3], ring[3].lightened(0.25))
	_at(MIDDLE + Vector2(0, 1), 41)
	_cat_ears(Color("eaaa3e"), Color("8a4a24"), 0.50, -0.46)
	_blob([Vector2(0, -0.60), Vector2(0.44, -0.50), Vector2(0.62, -0.06), Vector2(0.56, 0.30), Vector2(0.30, 0.60), Vector2(0, 0.66), Vector2(-0.30, 0.60), Vector2(-0.56, 0.30), Vector2(-0.62, -0.06), Vector2(-0.44, -0.50)], Color("fcc65a"), 0.02)
	_fur(Vector2(0, -0.20), Vector2(0.44, 0.26), Vector2(0, 0.15), Color("f2b648"), 60)
	_blob([Vector2(-0.10, -0.50), Vector2(0.10, -0.50), Vector2(0.11, -0.05), Vector2(0.17, 0.22), Vector2(-0.17, 0.22), Vector2(-0.11, -0.05)], Color("f9d68c"))
	_blob([Vector2(-0.18, 0.60), Vector2(0.18, 0.60), Vector2(0.10, 0.78), Vector2(0, 0.88), Vector2(-0.10, 0.78)], Color("99491a"), 0.03)
	_cat_features(Color("d99a1e"), CREAM, Color("7d3a2c"))


func _tiger() -> void:
	_at(MIDDLE + Vector2(0, 3), 57)
	_cat_ears(DARK, CREAM)
	_head(Color("ef8420"))
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.66, 0.06), Vector2(side * 0.36, 0.20), Vector2(side * 0.30, 0.54), Vector2(side * 0.52, 0.44)], CREAM, 0.03)
		_ellipse(Vector2(side * 0.31, -0.27), Vector2(0.15, 0.075), side * 0.2, CREAM)
		for stripe: Array in [[0.69, -0.14, 0.44, -0.04], [0.69, 0.04, 0.47, 0.10], [0.66, 0.22, 0.46, 0.24], [0.56, 0.42, 0.40, 0.38], [0.50, -0.46, 0.30, -0.36]]:
			_leaf(Vector2(side * stripe[0], stripe[1]), Vector2(side * stripe[2], stripe[3]), 0.042, DARK)
		_leaf(Vector2(side * 0.24, -0.60), Vector2(side * 0.11, -0.40), 0.045, DARK)
		_leaf(Vector2(side * 0.07, -0.30), Vector2(side * 0.24, -0.38), 0.030, DARK)
	_leaf(Vector2(0, -0.64), Vector2(0, -0.22), 0.05, DARK)
	_cat_features(Color("f0cf3c"), CREAM, Color("d3736b"))


func _panther() -> void:
	var coat := Color("3a3d4d")
	_at(MIDDLE + Vector2(0, 3), 57)
	_cat_ears(coat, Color("8a6470"))
	_head(coat)
	for spot: Vector2 in [Vector2(-0.12, -0.46), Vector2(0.12, -0.46), Vector2(0, -0.36), Vector2(-0.50, 0.12), Vector2(0.50, 0.12), Vector2(-0.44, 0.30), Vector2(0.44, 0.30), Vector2(-0.28, -0.40), Vector2(0.28, -0.40)]:
		var turn := _chance.randf() * 360.0
		_arc(spot, 0.052, turn, turn + 280, 0.03, coat.darkened(0.45))
	_shine(Vector2(-0.24, -0.38), Vector2(0.20, 0.07), -0.4, 0.3)
	_cat_features(Color("7fd45a"), Color("5b5f73"), Color("1d1c22"))


func _snow_leopard() -> void:
	var coat := Color("c3ccd6")
	_at(MIDDLE + Vector2(0, 3), 57)
	_cat_ears(Color("77828f"), Color("f0d5d2"))
	_head(coat)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.66, 0.10), Vector2(side * 0.38, 0.20), Vector2(side * 0.32, 0.54), Vector2(side * 0.52, 0.44)], Color("f4f6f8"), 0.03)
		for spot: Vector3 in [Vector3(0.10, -0.50, 0.050), Vector3(0.27, -0.46, 0.055), Vector3(0.13, -0.34, 0.045), Vector3(0.43, -0.34, 0.055), Vector3(0.56, -0.16, 0.055), Vector3(0.55, 0.04, 0.050), Vector3(0.47, 0.20, 0.045), Vector3(0.40, 0.42, 0.035)]:
			var turn := _chance.randf() * 360.0
			_arc(Vector2(side * spot.x, spot.y), spot.z, turn, turn + 290, 0.035, Color("4a5260"))
			draw_circle(Vector2(side * spot.x, spot.y), spot.z * 0.35, Color("8d97a4"))
	_cat_features(Color("7cc6e8"), Color("fbfcfd"), Color("d98f92"))


func _bear_features(nose_y: float, muzzle: Color) -> void:
	_ellipse(Vector2(0, nose_y + 0.10), Vector2(0.28, 0.22), 0.0, muzzle)
	_blob([Vector2(-0.14, nose_y - 0.05), Vector2(0, nose_y - 0.08), Vector2(0.14, nose_y - 0.05), Vector2(0.05, nose_y + 0.07), Vector2(-0.05, nose_y + 0.07)], DARK)
	_shine(Vector2(-0.03, nose_y - 0.04), Vector2(0.06, 0.022), 0.0, 0.8)
	_line([Vector2(0, nose_y + 0.06), Vector2(0, nose_y + 0.13)], 0.03, DARK)
	for side: float in [-1.0, 1.0]:
		_arc(Vector2(side * 0.085, nose_y + 0.11), 0.085, 15, 165, 0.035, DARK)


func _red_panda() -> void:
	var rust := Color("c94f20")
	_at(MIDDLE + Vector2(0, 4), 57)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.26, -0.44), Vector2(side * 0.56, -0.80), Vector2(side * 0.70, -0.46), Vector2(side * 0.62, -0.16)], rust, 0.03)
		_blob([Vector2(side * 0.42, -0.44), Vector2(side * 0.56, -0.66), Vector2(side * 0.62, -0.42), Vector2(side * 0.55, -0.26)], CREAM, 0.02)
		_fur(Vector2(side * 0.52, -0.40), Vector2(0.06, 0.12), Vector2(side * 0.4, -0.1), Color("8a4a30"), 14, 0.12)
	_blob([Vector2(0, -0.54), Vector2(0.44, -0.44), Vector2(0.68, -0.06), Vector2(0.74, 0.18), Vector2(0.44, 0.50), Vector2(0, 0.62), Vector2(-0.44, 0.50), Vector2(-0.74, 0.18), Vector2(-0.68, -0.06), Vector2(-0.44, -0.44)], rust, 0.035)
	_fur(Vector2(0, -0.12), Vector2(0.60, 0.40), Vector2(0, 0.15), rust, 150)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.70, 0.04), Vector2(side * 0.44, 0.02), Vector2(side * 0.34, 0.34), Vector2(side * 0.48, 0.44)], CREAM, 0.03)
		_ellipse(Vector2(side * 0.27, -0.25), Vector2(0.13, 0.08), side * -0.3, CREAM)
		_blob([Vector2(side * 0.22, 0.02), Vector2(side * 0.40, 0.10), Vector2(side * 0.34, 0.48), Vector2(side * 0.20, 0.38)], rust.darkened(0.35))
		_eye(Vector2(side * 0.28, -0.03), 0.115, HAZEL)
	_bear_features(0.20, CREAM)


func _panda() -> void:
	var white := Color("fbf8ee")
	_at(MIDDLE + Vector2(0, -2), 53)
	for side: float in [-1.0, 1.0]:
		_dot(Vector2(side * 0.50, -0.48), 0.23, DARK)
		_ellipse(Vector2(side * 0.50, -0.46), Vector2(0.11, 0.11), 0.0, Color("5b4c4c"))
	_ellipse(Vector2(0, 0.0), Vector2(0.76, 0.66), 0.0, Color("8d8578"))
	_blob([Vector2(0, -0.61), Vector2(0.50, -0.45), Vector2(0.72, 0.0), Vector2(0.52, 0.45), Vector2(0, 0.62), Vector2(-0.52, 0.45), Vector2(-0.72, 0.0), Vector2(-0.50, -0.45)], white, 0.02)
	_fur(Vector2(0, -0.05), Vector2(0.62, 0.50), Vector2(0, 0.1), Color("d9d2c2"), 110)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.18, -0.14), Vector2(side * 0.34, -0.22), Vector2(side * 0.48, 0.02), Vector2(side * 0.42, 0.20), Vector2(side * 0.24, 0.14)], DARK, 0.015)
		_eye(Vector2(side * 0.29, -0.03), 0.095, HAZEL)
		_ellipse(Vector2(side * 0.50, 0.26), Vector2(0.10, 0.06), 0.0, Color("f6c4bd"))
	_bear_features(0.18, Color("f3ecdc"))
	# munching bamboo
	_at(MIDDLE + Vector2(0, 34), 1.0, -0.16)
	for x: float in [-26.0, 0.0, 26.0]:
		draw_line(Vector2(x - 12, 0), Vector2(x + 12, 0), Color("3f8433"), 9.5)
		draw_line(Vector2(x - 12, -0.8), Vector2(x + 12, -0.8), Color("5cae45"), 6.5)
		draw_line(Vector2(x - 11, -2.2), Vector2(x + 11, -2.2), Color("b9e39a"), 1.6)
		draw_line(Vector2(x + 12.5, -5.2), Vector2(x + 12.5, 5.2), Color("2f6a28"), 1.8)
	for leaf: Vector2 in [Vector2(40, -17), Vector2(26, -25), Vector2(41, -7)]:
		_leaf(Vector2(20, -4), leaf, 4.6, Color("2b8a4c"), Color("a5dba0"))
	for x: float in [-15.0, 9.0]:  # paws
		_ellipse(Vector2(x, 3), Vector2(8.5, 9.5), 0.0, DARK)
		for claw: float in [-4.0, 0.0, 4.0]:
			draw_line(Vector2(x + claw, 6), Vector2(x + claw, 10), Color("6b5f5f"), 1.2)


func _polar_bear() -> void:
	var fur := Color("d5e4f0")
	_at(MIDDLE + Vector2(0, 2), 57)
	for side: float in [-1.0, 1.0]:
		_dot(Vector2(side * 0.44, -0.50), 0.20, BLUE.lightened(0.1))
		_dot(Vector2(side * 0.44, -0.50), 0.165, fur)
		_ellipse(Vector2(side * 0.44, -0.48), Vector2(0.09, 0.10), 0.0, Color("7fa6cc"))
	var outline := [Vector2(0, -0.62), Vector2(0.46, -0.44), Vector2(0.64, 0.06), Vector2(0.60, 0.38), Vector2(0.30, 0.62), Vector2(0, 0.68), Vector2(-0.30, 0.62), Vector2(-0.60, 0.38), Vector2(-0.64, 0.06), Vector2(-0.46, -0.44)]
	_blob(outline, BLUE.lightened(0.1), 0.02)
	_blob(outline.map(func(p: Vector2) -> Vector2: return p * 0.94), fur, 0.02)
	_fur(Vector2(0, 0.0), Vector2(0.52, 0.50), Vector2(0, 0.2), Color("a9c6e0"), 130)
	for side: float in [-1.0, 1.0]:
		_eye(Vector2(side * 0.26, -0.08), 0.085, Color("3b2a22"))
		_ellipse(Vector2(side * 0.42, 0.16), Vector2(0.10, 0.06), 0.0, Color("efb3bf"))
	_ellipse(Vector2(0, 0.28), Vector2(0.31, 0.25), 0.0, Color("9dbdd9"))
	_bear_features(0.18, Color("fbfcfd"))


func _chick() -> void:
	var down := Color("fbcf3c")
	_at(MIDDLE + Vector2(0, 5), 38)
	# half an eggshell to sit in
	for tip: Vector2 in [Vector2(-0.20, -1.12), Vector2(0.02, -1.22), Vector2(0.22, -1.08)]:
		_leaf(Vector2(0, -0.78), tip, 0.07, Color("eeaa1c"))
	_blob([Vector2(0, -0.88), Vector2(0.50, -0.68), Vector2(0.66, -0.20), Vector2(0.80, 0.30), Vector2(0.50, 0.80), Vector2(0, 0.90), Vector2(-0.50, 0.80), Vector2(-0.80, 0.30), Vector2(-0.66, -0.20), Vector2(-0.50, -0.68)], down, 0.05)
	_fur(Vector2(0, -0.15), Vector2(0.58, 0.60), Vector2(0, 0.1), down.darkened(0.08), 130, 0.13)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.60, 0.0), Vector2(side * 0.92, 0.04), Vector2(side * 1.02, -0.18), Vector2(side * 0.98, 0.24), Vector2(side * 0.68, 0.34)], Color("f3b52a"), 0.03)
		_eye(Vector2(side * 0.27, -0.34), 0.125, Color("4a2c1a"))
		_ellipse(Vector2(side * 0.46, -0.12), Vector2(0.11, 0.065), 0.0, Color("f7a071"))
	_blob([Vector2(-0.17, -0.20), Vector2(0, -0.27), Vector2(0.17, -0.20), Vector2(0, -0.02)], Color("ee7a1c"))
	_line([Vector2(-0.13, -0.17), Vector2(0, -0.14), Vector2(0.13, -0.17)], 0.03, Color("a8480f"))
	var shell: Array = [Vector2(-0.96, 0.34)]
	for i in 8:
		shell.append(Vector2(-0.80 + i * 0.23, 0.50 if i % 2 == 0 else 0.26))
	shell.append_array([Vector2(0.96, 0.34), Vector2(0.84, 0.82), Vector2(0.46, 1.12), Vector2(0, 1.20), Vector2(-0.46, 1.12), Vector2(-0.84, 0.82)])
	_shape(shell, Color("9fd0dd"))
	for spot: Vector3 in [Vector3(-0.50, 0.74, 0.07), Vector3(-0.14, 0.94, 0.09), Vector3(0.24, 0.70, 0.06), Vector3(0.52, 0.86, 0.08), Vector3(-0.22, 0.62, 0.05)]:
		draw_circle(Vector2(spot.x, spot.y), spot.z, Color("6ea9ba"))
	_shine(Vector2(-0.52, 0.62), Vector2(0.16, 0.07), -0.9, 0.5)


func _bunny() -> void:
	var fur := Color("d9a680")
	_at(MIDDLE + Vector2(0, 13), 45)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.12, -0.34), Vector2(side * 0.10, -0.90), Vector2(side * 0.28, -1.24), Vector2(side * 0.46, -0.92), Vector2(side * 0.40, -0.30)], fur, 0.02)
		_blob([Vector2(side * 0.20, -0.40), Vector2(side * 0.19, -0.86), Vector2(side * 0.28, -1.08), Vector2(side * 0.37, -0.86), Vector2(side * 0.32, -0.38)], Color("f2a2ab"))
	_blob([Vector2(0, -0.48), Vector2(0.46, -0.34), Vector2(0.70, 0.08), Vector2(0.66, 0.50), Vector2(0.32, 0.78), Vector2(0, 0.84), Vector2(-0.32, 0.78), Vector2(-0.66, 0.50), Vector2(-0.70, 0.08), Vector2(-0.46, -0.34)], fur, 0.035)
	_fur(Vector2(0, 0.10), Vector2(0.58, 0.55), Vector2(0, 0.3), fur, 150)
	for side: float in [-1.0, 1.0]:
		_ellipse(Vector2(side * 0.44, 0.46), Vector2(0.20, 0.18), 0.0, Color("f0cbb0"))
		_ellipse(Vector2(side * 0.52, 0.38), Vector2(0.11, 0.07), 0.0, Color("f29c9c"))
		_eye(Vector2(side * 0.32, 0.08), 0.135, Color("5e3518"))
	draw_colored_polygon(PackedVector2Array([Vector2(-0.09, 0.50), Vector2(0.09, 0.50), Vector2(0.08, 0.66), Vector2(-0.08, 0.66)]), Color.WHITE)
	draw_line(Vector2(0, 0.52), Vector2(0, 0.66), Color("b89a88"), 0.02)
	for side: float in [-1.0, 1.0]:
		_ellipse(Vector2(side * 0.13, 0.42), Vector2(0.18, 0.13), 0.0, CREAM)
		_arc(Vector2(side * 0.09, 0.41), 0.09, 20, 165, 0.032, DARK)
		for y: float in [0.40, 0.46]:
			draw_line(Vector2(side * 0.24, y), Vector2(side * 0.72, y - 0.06 + (y - 0.40) * 3.0), Color(1, 1, 1, 0.85), 0.018)
	_blob([Vector2(-0.10, 0.26), Vector2(0, 0.24), Vector2(0.10, 0.26), Vector2(0, 0.37)], PINK)


func _kitten() -> void:
	var coat := Color("9aa3b0")
	_at(MIDDLE + Vector2(0, 6), 55)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.18, -0.46), Vector2(side * 0.52, -0.86), Vector2(side * 0.62, -0.50), Vector2(side * 0.60, -0.16)], coat, 0.02)
		_blob([Vector2(side * 0.32, -0.46), Vector2(side * 0.51, -0.70), Vector2(side * 0.56, -0.46), Vector2(side * 0.50, -0.28)], Color("f0aab0"))
	_blob([Vector2(0, -0.54), Vector2(0.42, -0.44), Vector2(0.68, 0.02), Vector2(0.56, 0.42), Vector2(0.26, 0.60), Vector2(0, 0.63), Vector2(-0.26, 0.60), Vector2(-0.56, 0.42), Vector2(-0.68, 0.02), Vector2(-0.42, -0.44)], coat, 0.03)
	_fur(Vector2(0, -0.02), Vector2(0.56, 0.48), Vector2(0, 0.2), coat, 140)
	for side: float in [-1.0, 1.0]:
		for stripe: Array in [[0.70, 0.02, 0.48, 0.06], [0.66, 0.20, 0.46, 0.20]]:
			_leaf(Vector2(side * stripe[0], stripe[1]), Vector2(side * stripe[2], stripe[3]), 0.035, Color("59616e"))
		_leaf(Vector2(side * 0.15, -0.54), Vector2(side * 0.10, -0.28), 0.045, Color("59616e"))
		_eye(Vector2(side * 0.29, -0.02), 0.155, Color("5aa7dc"))
		_ellipse(Vector2(side * 0.13, 0.32), Vector2(0.18, 0.13), 0.0, Color("fbfaf6"))
		_ellipse(Vector2(side * 0.46, 0.26), Vector2(0.09, 0.055), 0.0, Color("f2a6a8"))
	_leaf(Vector2(0, -0.57), Vector2(0, -0.26), 0.045, Color("59616e"))
	for side: float in [-1.0, 1.0]:
		_arc(Vector2(side * 0.08, 0.32), 0.08, 20, 165, 0.032, DARK)
		for y: float in [0.30, 0.36]:
			draw_line(Vector2(side * 0.24, y), Vector2(side * 0.80, y - 0.05 + (y - 0.30) * 3.0), Color(1, 1, 1, 0.9), 0.018)
	_blob([Vector2(-0.08, 0.20), Vector2(0.08, 0.20), Vector2(0, 0.28)], Color("e88794"))
	# a bell on a ribbon
	_line([Vector2(-0.34, 0.60), Vector2(0, 0.70), Vector2(0.34, 0.60)], 0.09, RED)
	_dot(Vector2(0, 0.74), 0.095, Color("f2bd2e"))
	draw_circle(Vector2(0, 0.77), 0.022, DARK)


func _puppy() -> void:
	var coat := Color("e3a95c")
	var ear := Color("8f5526")
	_at(MIDDLE + Vector2(0, 0), 56)
	_blob([Vector2(0, -0.62), Vector2(0.44, -0.50), Vector2(0.60, 0.0), Vector2(0.48, 0.42), Vector2(0.24, 0.66), Vector2(0, 0.70), Vector2(-0.24, 0.66), Vector2(-0.48, 0.42), Vector2(-0.60, 0.0), Vector2(-0.44, -0.50)], coat, 0.02)
	_blob([Vector2(0, -0.60), Vector2(0.12, -0.40), Vector2(0.14, 0.0), Vector2(0.28, 0.24), Vector2(-0.28, 0.24), Vector2(-0.14, 0.0), Vector2(-0.12, -0.40)], CREAM)
	_fur(Vector2(0, -0.05), Vector2(0.50, 0.48), Vector2(0, 0.2), coat, 110)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.30, -0.54), Vector2(side * 0.60, -0.54), Vector2(side * 0.76, -0.10), Vector2(side * 0.70, 0.34), Vector2(side * 0.54, 0.30), Vector2(side * 0.48, -0.14)], ear, 0.02)
		_fur(Vector2(side * 0.62, -0.06), Vector2(0.08, 0.30), Vector2(side * 0.4, -0.8), ear, 40)
		_eye(Vector2(side * 0.25, -0.08), 0.12, Color("5e3518"))
		draw_line(Vector2(side * 0.16, -0.29), Vector2(side * 0.32, -0.27), ear, 0.035)
	_blob([Vector2(-0.12, 0.44), Vector2(0.12, 0.44), Vector2(0.13, 0.66), Vector2(0, 0.76), Vector2(-0.13, 0.66)], Color("ee7a86"))
	draw_line(Vector2(0, 0.48), Vector2(0, 0.68), Color("c9505f"), 0.025)
	for side: float in [-1.0, 1.0]:
		_ellipse(Vector2(side * 0.15, 0.34), Vector2(0.20, 0.16), 0.0, CREAM)
		_arc(Vector2(side * 0.115, 0.34), 0.115, 20, 165, 0.035, DARK)
		for spot: Vector2 in [Vector2(0.20, 0.31), Vector2(0.25, 0.37), Vector2(0.17, 0.38)]:
			draw_circle(Vector2(side * spot.x, spot.y), 0.015, ear)
	_blob([Vector2(-0.15, 0.14), Vector2(0, 0.10), Vector2(0.15, 0.14), Vector2(0.06, 0.28), Vector2(-0.06, 0.28)], DARK)
	_shine(Vector2(-0.04, 0.15), Vector2(0.06, 0.025), 0.0, 0.9)


func _butterfly() -> void:
	_at(MIDDLE + Vector2(0, 2), 41)
	for side: float in [-1.0, 1.0]:
		var top := Vector2(side * 0.52, -0.36)
		var low := Vector2(side * 0.42, 0.42)
		for layer: Array in [[1.0, Color("4a1f78")], [0.86, Color("9a4fd0")], [0.62, Color("d08cf0")]]:
			var s: float = layer[0]
			_blob([low + Vector2(side * -0.36, -0.30) * s, low + Vector2(side * 0.24, -0.26) * s, low + Vector2(side * 0.36, 0.16) * s, low + Vector2(side * 0.10, 0.48) * s, low + Vector2(side * -0.22, 0.20) * s], layer[1].lerp(Color("e0559a"), 0.35))
		for layer: Array in [[1.0, Color("4a1f78")], [0.86, Color("9a4fd0")], [0.62, Color("d08cf0")]]:
			var s: float = layer[0]
			_blob([Vector2(side * 0.52, -0.42) + Vector2(side * -0.48, 0.38) * s, top + Vector2(side * -0.18, -0.38) * s, top + Vector2(side * 0.44, -0.46) * s, top + Vector2(side * 0.46, 0.08) * s, top + Vector2(side * 0.06, 0.40) * s], layer[1])
		for vein: Vector2 in [Vector2(0.44, -0.80), Vector2(0.78, -0.72), Vector2(0.90, -0.36), Vector2(0.66, -0.06)]:
			draw_line(Vector2(side * 0.08, -0.06), Vector2(side * vein.x, vein.y), Color("4a1f78"), 0.022)
		for vein: Vector2 in [Vector2(0.68, 0.36), Vector2(0.56, 0.74), Vector2(0.30, 0.68)]:
			draw_line(Vector2(side * 0.08, 0.14), Vector2(side * vein.x, vein.y), Color("4a1f78"), 0.022)
		_dot(Vector2(side * 0.68, -0.50), 0.14, GOLD)
		draw_circle(Vector2(side * 0.68, -0.50), 0.075, Color("d9501c"))
		draw_circle(Vector2(side * 0.66, -0.53), 0.025, Color.WHITE)
		_dot(Vector2(side * 0.52, 0.50), 0.10, Color("ffd0e4"))
		for spot: Vector2 in [Vector2(0.93, -0.66), Vector2(0.95, -0.48), Vector2(0.90, -0.80), Vector2(0.76, 0.48), Vector2(0.70, 0.66)]:
			draw_circle(Vector2(side * spot.x, spot.y), 0.028, Color.WHITE)
		draw_polyline(_smooth([Vector2(0, -0.44), Vector2(side * 0.14, -0.74), Vector2(side * 0.32, -0.90)]).slice(0, 17), DARK, 0.035)
		draw_circle(Vector2(side * 0.32, -0.90), 0.05, DARK)
	_ellipse(Vector2(0, 0.10), Vector2(0.085, 0.50), 0.0, Color("4b3a35"))
	for y: float in [0.08, 0.22, 0.36, 0.48]:
		draw_line(Vector2(-0.06, y), Vector2(0.06, y), Color("8f7468"), 0.022)
	_dot(Vector2(0, -0.42), 0.12, Color("4b3a35"))


func _turtle() -> void:
	var skin := Color("6fb35a")
	var shell := Color("8a6a2c")
	_at(MIDDLE + Vector2(0, 2), 42)
	for leg: Array in [[Vector2(-0.72, -0.40), -0.7], [Vector2(0.72, -0.40), 0.7], [Vector2(-0.64, 0.58), -2.3], [Vector2(0.64, 0.58), 2.3]]:
		var way := Vector2.UP.rotated(leg[1])
		_blob([leg[0] - way * 0.24 + way.orthogonal() * 0.13, leg[0] + way * 0.14 + way.orthogonal() * 0.18, leg[0] + way * 0.30, leg[0] + way * 0.14 - way.orthogonal() * 0.18, leg[0] - way * 0.24 - way.orthogonal() * 0.13], skin)
		for i in 5:
			draw_circle(leg[0] + Vector2.from_angle(i * 1.3) * 0.08, 0.026, skin.darkened(0.3))
	_leaf(Vector2(0, 0.78), Vector2(0.05, 1.08), 0.07, skin)
	_blob([Vector2(-0.18, -0.56), Vector2(-0.22, -0.88), Vector2(0, -1.04), Vector2(0.22, -0.88), Vector2(0.18, -0.56)], skin)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * 0.13, -0.88), 0.055, DARK)
		draw_circle(Vector2(side * 0.13 - 0.015, -0.90), 0.02, Color.WHITE)
	_ellipse(Vector2(0, 0.10), Vector2(0.78, 0.80), 0.0, shell.darkened(0.25))
	_ellipse(Vector2(0, 0.08), Vector2(0.70, 0.72), 0.0, shell.lightened(0.15))
	for ring in 7:  # the shell's plates
		var at := Vector2(0, 0.08) if ring == 6 else Vector2(0, 0.08) + Vector2.from_angle(TAU * ring / 6.0 + PI / 6) * 0.44
		var plate: Array = []
		for i in 6:
			plate.append(at + Vector2.from_angle(TAU * i / 6.0) * 0.225)
		_shape(plate, Color("4f8f43") if ring < 6 else Color("6cab4c"))
		_shape(plate.map(func(p: Vector2) -> Vector2: return at + (p - at) * 0.55), Color("9ccc6a"))
	_shine(Vector2(-0.28, -0.24), Vector2(0.20, 0.08), -0.7, 0.45)


func _fox() -> void:
	var coat := Color("e06a1c")
	_at(MIDDLE + Vector2(0, 7), 56)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.16, -0.44), Vector2(side * 0.50, -0.92), Vector2(side * 0.62, -0.50), Vector2(side * 0.58, -0.14)], coat, 0.02)
		_blob([Vector2(side * 0.42, -0.70), Vector2(side * 0.50, -0.92), Vector2(side * 0.57, -0.66)], DARK)
		_blob([Vector2(side * 0.32, -0.42), Vector2(side * 0.48, -0.68), Vector2(side * 0.53, -0.44), Vector2(side * 0.48, -0.26)], Color("f6d9bd"))
	_blob([Vector2(0, -0.50), Vector2(0.40, -0.40), Vector2(0.62, -0.06), Vector2(0.76, 0.24), Vector2(0.42, 0.42), Vector2(0.14, 0.66), Vector2(0, 0.71), Vector2(-0.14, 0.66), Vector2(-0.42, 0.42), Vector2(-0.76, 0.24), Vector2(-0.62, -0.06), Vector2(-0.40, -0.40)], coat, 0.03)
	_fur(Vector2(0, -0.12), Vector2(0.52, 0.34), Vector2(0, 0.3), coat, 130)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.74, 0.22), Vector2(side * 0.42, 0.08), Vector2(side * 0.12, 0.22), Vector2(side * 0.08, 0.58), Vector2(side * 0.18, 0.60), Vector2(side * 0.42, 0.38)], CREAM, 0.03)
		_eye(Vector2(side * 0.28, -0.04), 0.105, Color("a8641c"))
		draw_line(Vector2(side * 0.36, -0.12), Vector2(side * 0.44, -0.15), DARK, 0.035)
	_blob([Vector2(-0.13, 0.50), Vector2(0, 0.45), Vector2(0.13, 0.50), Vector2(0, 0.65)], DARK)
	_shine(Vector2(-0.03, 0.51), Vector2(0.05, 0.02), 0.0, 0.9)
	# an autumn leaf on its head
	_leaf(Vector2(-0.06, -0.46), Vector2(0.20, -0.66), 0.085, Color("c8321c"), Color("f5b06a"))
	_leaf(Vector2(-0.06, -0.46), Vector2(-0.02, -0.76), 0.075, Color("d9481c"), Color("f5b06a"))
	_leaf(Vector2(-0.06, -0.46), Vector2(0.24, -0.44), 0.065, Color("d9481c"), Color("f5b06a"))


func _penguin() -> void:
	var coat := Color("2f4263")
	var white := Color("f3f6f8")
	_at(MIDDLE + Vector2(0, 2), 41)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.10, 0.96), Vector2(side * 0.30, 0.86), Vector2(side * 0.56, 0.98), Vector2(side * 0.46, 1.08), Vector2(side * 0.18, 1.08)], Color("ee8a1c"))
		_blob([Vector2(side * 0.48, -0.20), Vector2(side * 0.80, 0.10), Vector2(side * 0.96, 0.54), Vector2(side * 0.76, 0.52), Vector2(side * 0.54, 0.30)], coat.darkened(0.12))
	_blob([Vector2(0, -1.02), Vector2(0.46, -0.80), Vector2(0.56, -0.30), Vector2(0.70, 0.36), Vector2(0.46, 0.88), Vector2(0, 0.98), Vector2(-0.46, 0.88), Vector2(-0.70, 0.36), Vector2(-0.56, -0.30), Vector2(-0.46, -0.80)], coat)
	_shine(Vector2(-0.24, -0.84), Vector2(0.17, 0.07), -0.5, 0.35)
	_blob([Vector2(0, -0.12), Vector2(0.38, 0.0), Vector2(0.52, 0.40), Vector2(0.32, 0.80), Vector2(0, 0.88), Vector2(-0.32, 0.80), Vector2(-0.52, 0.40), Vector2(-0.38, 0.0)], white)
	_fur(Vector2(0, 0.42), Vector2(0.38, 0.36), Vector2(0, 0), Color("c5d2dc"), 60)
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 0.02, -0.36), Vector2(side * 0.04, -0.68), Vector2(side * 0.24, -0.78), Vector2(side * 0.42, -0.58), Vector2(side * 0.34, -0.32)], white)
		_eye(Vector2(side * 0.21, -0.54), 0.105, Color("3b2a22"))
		_ellipse(Vector2(side * 0.32, -0.36), Vector2(0.075, 0.045), 0.0, Color("f4aab0"))
	_blob([Vector2(-0.13, -0.42), Vector2(0, -0.47), Vector2(0.13, -0.42), Vector2(0, -0.24)], Color("ee8a1c"))
	# a knitted scarf
	_blob([Vector2(0.14, -0.08), Vector2(0.38, -0.10), Vector2(0.48, 0.40), Vector2(0.24, 0.44)], RED)
	_blob([Vector2(-0.56, -0.22), Vector2(0, -0.10), Vector2(0.56, -0.22), Vector2(0.54, -0.02), Vector2(0, 0.10), Vector2(-0.54, -0.02)], RED)
	for x: float in [-0.42, -0.21, 0.0, 0.21, 0.42]:
		draw_line(Vector2(x, -0.15 - absf(x) * 0.15), Vector2(x + 0.03, 0.05 - absf(x) * 0.15), Color("f7b6a8"), 0.045)
	for y: float in [0.16, 0.28]:
		draw_line(Vector2(0.21, y + 0.02), Vector2(0.42, y - 0.01), Color("f7b6a8"), 0.05)
	for x: float in [0.26, 0.34, 0.42]:
		draw_line(Vector2(x, 0.40), Vector2(x + 0.02, 0.52), RED.darkened(0.2), 0.035)
