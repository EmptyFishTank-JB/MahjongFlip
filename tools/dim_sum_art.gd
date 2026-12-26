extends "res://tools/picture_art.gd"
## The "Dim sum" faces: dumplings, peach buns and skewers, then teapots, three bowls,
## desserts and a treat for each season.

const CRUST := Color("a8601f")
const DOUGH := Color("f5cd7c")
const WOOD := Color("b07c3e")
const STEAM := Color("8fb8c9")
const PORCELAIN := Color("dce9f4")


func _draw_pip(suit: int, at: Vector2, r: float, row: int) -> void:
	match suit:
		0:
			if r > 30.0:
				_steamer()
			else:
				_dumpling(at, r)
		1: _peach_bun(at, r)
		2: _skewer(at, r, [Color("d0482c"), Color("4a9a50"), Color("e59a24")][row % 3])


func _steam(xs: Array, y: float) -> void:
	for x: float in xs:
		var wave := PackedVector2Array()
		for i in 21:
			wave.append(Vector2(x + sin(i * 0.5) * 0.07, y - i * 0.024))
		for i in 20:  # thinning out as it rises
			draw_line(wave[i], wave[i + 1], STEAM.lerp(IVORY, i / 28.0), 0.085 * (1.0 - i / 30.0))


## A pan-fried dumpling with a pleated edge and a crisp bottom.
func _dumpling(at: Vector2, r: float) -> void:
	_at(at, r)
	_blob([Vector2(-1.0, 0.32), Vector2(-0.80, -0.24), Vector2(-0.36, -0.62), Vector2(0.36, -0.62), Vector2(0.80, -0.24), Vector2(1.0, 0.32), Vector2(0.55, 0.62), Vector2(-0.55, 0.62)], Color("dd9f45"))
	_blob([Vector2(-0.90, 0.24), Vector2(-0.68, -0.10), Vector2(-0.30, -0.36), Vector2(0.30, -0.36), Vector2(0.68, -0.10), Vector2(0.90, 0.24), Vector2(0.46, 0.44), Vector2(-0.46, 0.44)], DOUGH)
	for i in 7:  # pleats
		var way := Vector2.from_angle(deg_to_rad(-162 + i * 24))
		_leaf(way * Vector2(0.88, 0.60) + Vector2(0, 0.06), way * Vector2(0.44, 0.20) + Vector2(0, 0.06), 0.055, CRUST)
	_blob([Vector2(-0.84, 0.36), Vector2(-0.4, 0.44), Vector2(0.4, 0.44), Vector2(0.84, 0.36), Vector2(0.50, 0.62), Vector2(-0.50, 0.62)], CRUST)
	_shine(Vector2(-0.30, -0.10), Vector2(0.24, 0.08), -0.35, 0.7)


## One big dumpling in a bamboo steamer.
func _steamer() -> void:
	_at(MIDDLE + Vector2(0, 11), 41)
	_steam([-0.36, 0.0, 0.36], -0.62)
	_blob([Vector2(-1.0, 0.10), Vector2(-0.98, 0.50), Vector2(-0.80, 0.80), Vector2(0, 0.94), Vector2(0.80, 0.80), Vector2(0.98, 0.50), Vector2(1.0, 0.10), Vector2(0, 0.20)], WOOD)
	for i in 23:  # woven strips
		var x := -0.94 + i * 0.0855
		var drop := 0.17 * sqrt(1.0 - x * x * 0.98)
		draw_line(Vector2(x, 0.30 + drop), Vector2(x, 0.62 + drop * 0.9), WOOD.darkened(0.28 if i % 2 == 0 else 0.10), 0.032)
	for band: Array in [[0.24, WOOD.lightened(0.25)], [0.66, WOOD.lightened(0.18)]]:
		var curve := PackedVector2Array()
		for i in 25:
			var x := -0.98 + i * 0.0817
			curve.append(Vector2(x, band[0] + 0.19 * sqrt(maxf(0.0, 1.0 - x * x))))
		draw_polyline(curve, WOOD.darkened(0.5), 0.13)
		draw_polyline(curve, band[1], 0.085)
	_ellipse(Vector2(0, 0.10), Vector2(1.0, 0.36), 0.0, WOOD.lightened(0.3))
	_ellipse(Vector2(0, 0.11), Vector2(0.88, 0.28), 0.0, Color("6d451f"))
	for x: float in [-0.6, -0.3, 0.0, 0.3, 0.6]:
		draw_line(Vector2(x, 0.11 - 0.26 * sqrt(1.0 - x * x)), Vector2(x, 0.11 + 0.26 * sqrt(1.0 - x * x)), Color("9c6c34"), 0.05)
	_leaf(Vector2(-0.80, 0.16), Vector2(0.80, 0.16), 0.20, Color("4f9a45"), Color("a8d48a"))
	_dumpling(MIDDLE + Vector2(0, 5), 28)


## A steamed bun shaped like a peach, for good luck.
func _peach_bun(at: Vector2, r: float) -> void:
	_at(at, r)
	for side: float in [-1.0, 1.0]:
		_leaf(Vector2(0, 0.66), Vector2(side * 1.0, 0.42), 0.21, Color("2f8a4c"), Color("a5dba0") if r > 12 else Color.TRANSPARENT)
	var outline := [Vector2(0.02, -0.95), Vector2(0.30, -0.58), Vector2(0.76, -0.12), Vector2(0.64, 0.48), Vector2(0, 0.74), Vector2(-0.64, 0.48), Vector2(-0.76, -0.12), Vector2(-0.30, -0.58)]
	_blob(outline, Color("d8486c"))
	for i in 7:  # blushing at the tip, pale below
		var s := 0.93 - i * 0.085
		draw_colored_polygon(_smooth(outline.map(func(p: Vector2) -> Vector2: return p * s + Vector2(-0.02, 0.66 * (1.0 - s)))), Color("e4648a").lerp(Color("fff0ea"), pow((i + 1) / 7.0, 0.8)))
	draw_polyline(_smooth([Vector2(0.03, -0.90), Vector2(0.17, -0.40), Vector2(0.18, 0.10), Vector2(0.06, 0.52)]).slice(0, 25), Color("d8486c"), 0.06)
	_shine(Vector2(-0.34, -0.06), Vector2(0.10, 0.20), 0.45, 0.8)


func _skewer(at: Vector2, r: float, color: Color) -> void:
	_at(at, r, 0.32)
	_line([Vector2(0, -1.02), Vector2(0, 1.02)], 0.12, WOOD.darkened(0.15))
	draw_line(Vector2(-0.025, -1.0), Vector2(-0.025, 1.0), WOOD.lightened(0.35), 0.035)
	for y: float in [0.54, -0.01, -0.56]:
		_dot(Vector2(0, y), 0.35, color)
		if r > 18.0:  # grill marks
			for x: float in [-0.12, 0.06]:
				_arc(Vector2(x + 0.12, y + 0.02), 0.22, 110, 230, 0.05, Color(color.darkened(0.55), 0.6))
		_shine(Vector2(-0.12, y - 0.15), Vector2(0.13, 0.075), -0.6, 1.0)
	if r > 30.0:
		for seed in 16:
			var spot := Vector2(_chance.randf_range(-0.2, 0.24), [-0.56, -0.01, 0.54][seed % 3] + _chance.randf_range(-0.2, 0.22))
			_ellipse(spot, Vector2(0.035, 0.02), _chance.randf() * 3.0, Color("fff0c8"))


func _draw_special(which: int) -> void:
	match which:
		27: _teapot(Color("b04a2e"), Color("6e2417"), GOLD, 0)
		28: _teapot(PORCELAIN, Color("24569c"), Color("24569c"), 1)
		29: _teapot(Color("6fb58c"), Color("2a6a4a"), Color("f3f8ee"), 2)
		30: _teapot(Color("4a4f5c"), Color("23262e"), Color("d9a94e"), 3)
		31: _bowl(Color("cf342b"), Color("7d1713"), 0)
		32: _bowl(Color("2f9052"), Color("15502b"), 1)
		33: _bowl(Color("2c66b0"), Color("17386a"), 2)
		34: _egg_tart()
		35: _sesame_balls()
		36: _mango_pudding()
		37: _pineapple_bun()
		38: _spring_rolls()
		39: _shaved_ice()
		40: _mooncake()
		41: _hot_pot()


## Four pots: round clay, blue and white, tall jade and squat iron.
func _teapot(body: Color, line: Color, pattern: Color, shape: int) -> void:
	var tall: float = [1.0, 0.95, 1.16, 0.84][shape]
	_at(MIDDLE + Vector2(0, [9, 5, 5, 11][shape]), 42)
	if shape in [0, 3]:  # a handle over the top
		draw_arc(Vector2(0, -0.30 * tall), 0.56, PI * 1.05, PI * 1.95, 32, line, 0.12)
		draw_arc(Vector2(0, -0.30 * tall), 0.575, PI * 1.1, PI * 1.7, 28, line.lightened(0.35), 0.035)
	else:
		draw_arc(Vector2(0.72, 0.10), 0.30, -PI * 0.6, PI * 0.55, 28, line, 0.13)
		draw_arc(Vector2(0.72, 0.10), 0.31, -PI * 0.5, PI * 0.2, 24, body.lightened(0.1), 0.05)
	_blob([Vector2(-0.50, 0.36), Vector2(-0.78, 0.06), Vector2(-1.04, -0.34), Vector2(-0.84, -0.38), Vector2(-0.62, -0.12), Vector2(-0.42, -0.06)], line)
	_blob([Vector2(-0.50, 0.28), Vector2(-0.75, 0.02), Vector2(-0.96, -0.31), Vector2(-0.86, -0.33), Vector2(-0.62, -0.05), Vector2(-0.42, 0.0)], body)
	var side := [Vector2(0, -0.42), Vector2(0.50, -0.28), Vector2(0.80, 0.18), Vector2(0.56, 0.64), Vector2(0, 0.74), Vector2(-0.56, 0.64), Vector2(-0.80, 0.18), Vector2(-0.50, -0.28)]
	if shape == 2:
		side = [Vector2(0, -0.44), Vector2(0.40, -0.34), Vector2(0.56, 0.02), Vector2(0.74, 0.40), Vector2(0.52, 0.68), Vector2(0, 0.74), Vector2(-0.52, 0.68), Vector2(-0.74, 0.40), Vector2(-0.56, 0.02), Vector2(-0.40, -0.34)]
	side = side.map(func(p: Vector2) -> Vector2: return Vector2(p.x, (p.y - 0.74) * tall + 0.74))
	var up := (-0.36 - 0.74) * tall + 0.74
	_blob(side, line)
	_blob(side.map(func(p: Vector2) -> Vector2: return p * 0.92 + Vector2(0, 0.015)), body)
	if shape == 3:  # rows of iron beads
		for row in 5:
			for i in 9:
				var spot := Vector2(-0.56 + i * 0.14 + (row % 2) * 0.07, 0.02 + row * 0.115)
				if absf(spot.x) < 0.66 - absf(row - 2) * 0.05:
					draw_circle(spot, 0.042, body.darkened(0.4))
					draw_circle(spot + Vector2(-0.01, -0.012), 0.028, body.lightened(0.3))
		_line([Vector2(-0.56, -0.10), Vector2(0, -0.04), Vector2(0.56, -0.10)], 0.045, pattern)
	elif shape == 2:  # carved leaves
		for x: float in [-0.42, -0.21, 0.0, 0.21, 0.42]:
			_leaf(Vector2(x * 1.2, 0.66), Vector2(x * 0.8, 0.02), 0.095, body.darkened(0.16), pattern)
	else:  # a blossom on its side
		for i in 5:
			_dot(Vector2(0, 0.20) + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 0.17, 0.125, pattern)
		for i in 5:
			draw_line(Vector2(0, 0.20), Vector2(0, 0.20) + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 0.20, body, 0.025)
		draw_circle(Vector2(0, 0.20), 0.065, body.lightened(0.4))
		for s: float in [-1.0, 1.0]:
			_leaf(Vector2(s * 0.27, 0.28), Vector2(s * 0.58, 0.10), 0.08, pattern, body)
			_leaf(Vector2(s * 0.24, 0.36), Vector2(s * 0.46, 0.44), 0.06, pattern)
		_line([Vector2(-0.44, 0.56), Vector2(0, 0.63), Vector2(0.44, 0.56)], 0.035, pattern)
	_ellipse(Vector2(0, up + 0.04), Vector2(0.42, 0.14), 0.0, line)
	_ellipse(Vector2(0, up), Vector2(0.36, 0.11), 0.0, body)
	_dot(Vector2(0, up - 0.15), 0.105, line)
	_shine(Vector2(-0.03, up - 0.19), Vector2(0.04, 0.025), 0.0, 0.8)
	_shine(Vector2(-0.42, 0.0), Vector2(0.09, 0.22), 0.5, 0.65 if shape != 3 else 0.35)
	_blob([Vector2(-0.38, 0.72), Vector2(0.38, 0.72), Vector2(0.42, 0.83), Vector2(-0.42, 0.83)], line)


## Chilli sauce, spring onions or white rice.
func _bowl(color: Color, line: Color, filling: int) -> void:
	_at(MIDDLE + Vector2(0, 6), 42)
	if filling == 2:
		_steam([-0.30, 0.0, 0.30], -0.74)
		_blob([Vector2(-0.82, -0.08), Vector2(-0.54, -0.50), Vector2(0, -0.72), Vector2(0.54, -0.50), Vector2(0.82, -0.08)], Color("a9bccb"))
		_blob([Vector2(-0.76, -0.08), Vector2(-0.50, -0.46), Vector2(0, -0.66), Vector2(0.50, -0.46), Vector2(0.76, -0.08)], Color("fffdf6"))
		for i in 46:
			var spot := Vector2(_chance.randf_range(-0.62, 0.62), _chance.randf_range(-0.56, -0.08))
			if spot.y > -0.60 + 0.9 * spot.x * spot.x:
				var turn := _chance.randf() * PI
				_ellipse(spot + Vector2(0.012, 0.018), Vector2(0.062, 0.030), turn, Color("a9bccb"))
				_ellipse(spot, Vector2(0.058, 0.026), turn, Color.WHITE)
	var side := [Vector2(-0.96, -0.12), Vector2(0, -0.02), Vector2(0.96, -0.12), Vector2(0.82, 0.36), Vector2(0.42, 0.74), Vector2(-0.42, 0.74), Vector2(-0.82, 0.36)]
	_blob([Vector2(-0.38, 0.70), Vector2(0.38, 0.70), Vector2(0.44, 0.90), Vector2(-0.44, 0.90)], line)
	_blob(side, line)
	_blob(side.map(func(p: Vector2) -> Vector2: return p * 0.92 + Vector2(0, 0.03)), color)
	var trim := GOLD if filling < 2 else Color("fffdf6")
	for x: float in [-0.58, -0.29, 0.0, 0.29, 0.58]:  # square swirls around the bowl
		var y := 0.30 - x * x * 0.22
		var s := 0.10 - absf(x) * 0.03
		draw_polyline(PackedVector2Array([Vector2(x + s, y + s), Vector2(x + s, y - s), Vector2(x - s, y - s), Vector2(x - s, y + s), Vector2(x + s * 0.3, y + s), Vector2(x + s * 0.3, y), Vector2(x - s * 0.3, y)]), trim, 0.032)
	for edge: float in [0.10, 0.48]:
		var curve := PackedVector2Array()
		var wide := 0.84 if edge < 0.3 else 0.62
		for i in 13:
			var t := i / 6.0 - 1.0
			curve.append(Vector2(t * wide, edge + 0.07 * (1.0 - t * t)))
		draw_polyline(curve, trim, 0.032)
	_shine(Vector2(-0.62, 0.24), Vector2(0.07, 0.18), 0.45, 0.6)
	if filling == 2:
		return
	_ellipse(Vector2(0, -0.12), Vector2(0.96, 0.25), 0.0, line)
	_ellipse(Vector2(0, -0.13), Vector2(0.90, 0.21), 0.0, color.lightened(0.25))
	_ellipse(Vector2(0, -0.11), Vector2(0.82, 0.17), 0.0, Color("dd4a1a") if filling == 0 else Color("f2e2a8"))
	if filling == 0:
		_shine(Vector2(-0.40, -0.16), Vector2(0.24, 0.045), -0.1, 0.6)
		for i in 22:
			var spot := Vector2.from_angle(_chance.randf() * TAU) * Vector2(0.72, 0.12) * sqrt(_chance.randf()) + Vector2(0, -0.10)
			_ellipse(spot, Vector2(0.035, 0.022), _chance.randf() * 3.0, GOLD if i % 3 else Color("8a1a10"))
		_blob([Vector2(-0.38, -0.10), Vector2(-0.08, -0.38), Vector2(0.28, -0.64), Vector2(0.44, -0.58), Vector2(0.30, -0.28), Vector2(-0.02, -0.08)], Color("d3221c"))
		_shine(Vector2(0.06, -0.38), Vector2(0.24, 0.035), -0.68, 1.0)
		_blob([Vector2(0.28, -0.66), Vector2(0.42, -0.72), Vector2(0.48, -0.56), Vector2(0.38, -0.52)], GREEN)
		draw_polyline(_smooth([Vector2(0.40, -0.66), Vector2(0.50, -0.78), Vector2(0.62, -0.80)]).slice(0, 17), GREEN, 0.07)
	else:
		for ring: Vector3 in [Vector3(-0.56, -0.14, 0.12), Vector3(-0.34, -0.26, 0.13), Vector3(-0.28, -0.06, 0.11), Vector3(0.02, -0.20, 0.15), Vector3(0.10, -0.02, 0.10), Vector3(0.32, -0.28, 0.13), Vector3(0.38, -0.06, 0.12), Vector3(0.62, -0.16, 0.12), Vector3(-0.12, -0.42, 0.14), Vector3(0.16, -0.46, 0.12)]:
			var at := Vector2(ring.x, ring.y)
			_ellipse(at + Vector2(0.02, 0.05), Vector2(ring.z, ring.z * 0.92), 0.0, Color("1a6a38"))
			_ellipse(at, Vector2(ring.z, ring.z * 0.9), 0.0, Color("4fae4a"))
			_ellipse(at, Vector2(ring.z, ring.z * 0.9) * 0.68, 0.0, Color("d8f0a8"))
			_ellipse(at, Vector2(ring.z, ring.z * 0.9) * 0.34, 0.0, Color("3d8f45"))


func _egg_tart() -> void:
	_at(MIDDLE + Vector2(0, 5), 41)
	_blob([Vector2(-0.98, -0.18), Vector2(0, -0.10), Vector2(0.98, -0.18), Vector2(0.70, 0.62), Vector2(0.40, 0.80), Vector2(0, 0.84), Vector2(-0.40, 0.80), Vector2(-0.70, 0.62)], Color("b56a24"))
	for i in 11:
		var x := (i - 5) / 5.0
		_leaf(Vector2(x * 0.94, 0.0), Vector2(x * 0.60, 0.80 - x * x * 0.14), 0.075, Color("eaae58"))
	for i in 26:  # flaky rim
		var way := Vector2.from_angle(TAU * i / 26.0)
		_dot(way * Vector2(0.92, 0.42) + Vector2(0, -0.18), 0.12, Color("e2a04a") if i % 2 == 0 else Color("cf8834"))
	_ellipse(Vector2(0, -0.18), Vector2(0.90, 0.40), 0.0, Color("e8ac58"))
	_ellipse(Vector2(0, -0.17), Vector2(0.78, 0.32), 0.0, Color("9c5a1a"))
	_ellipse(Vector2(0, -0.14), Vector2(0.75, 0.29), 0.0, Color("fdc82e"))
	for spot: Array in [[Vector2(0.34, -0.08), Vector2(0.15, 0.06), 0.2], [Vector2(-0.12, 0.04), Vector2(0.10, 0.035), 0.0], [Vector2(0.14, -0.26), Vector2(0.08, 0.03), 0.0]]:
		_ellipse(spot[0], spot[1], spot[2], Color("d98a1e"))
	_shine(Vector2(-0.30, -0.23), Vector2(0.28, 0.085), -0.12, 1.0)


func _sesame_balls() -> void:
	for ball: Vector3 in [Vector3(1, -2, 23), Vector3(-20, 34, 22.5), Vector3(20, 35, 22.5)]:
		_at(Vector2(ball.x, ball.y), ball.z)
		_chance.seed = int(ball.x) + 30
		_dot(Vector2.ZERO, 1.0, Color("dd9434"))
		for i in 42:
			var far := sqrt((i + 0.5) / 42.0) * 0.90
			var spot := Vector2.from_angle(i * 2.4) * far
			var turn := _chance.randf() * PI
			var size := Vector2(0.105, 0.062) * (1.0 - far * 0.35)
			_ellipse(spot + Vector2(0.02, 0.035), size, turn, Color("8a4d16"))
			_ellipse(spot, size, turn, Color("fff1cb").darkened(maxf(0.0, spot.dot(Vector2(0.5, 0.87))) * 0.25))
		_shine(Vector2(-0.34, -0.42), Vector2(0.30, 0.17), -0.7, 0.55)


func _mango_pudding() -> void:
	_at(MIDDLE + Vector2(0, 8), 42)
	_ellipse(Vector2(0, 0.58), Vector2(1.0, 0.30), 0.0, Color("24569c"))
	_ellipse(Vector2(0, 0.54), Vector2(0.95, 0.26), 0.0, PORCELAIN)
	_blob([Vector2(-0.80, 0.42), Vector2(-0.70, 0.02), Vector2(-0.54, -0.36), Vector2(0, -0.46), Vector2(0.54, -0.36), Vector2(0.70, 0.02), Vector2(0.80, 0.42), Vector2(0.40, 0.62), Vector2(0, 0.66), Vector2(-0.40, 0.62)], Color("f9a51c"))
	for i in 7:  # fluted sides
		var x := (i - 3) / 3.0
		_leaf(Vector2(x * 0.52, -0.28 + x * x * 0.02), Vector2(x * 0.76, 0.56 - x * x * 0.10), 0.06, Color("ffc04a"))
	_ellipse(Vector2(0, -0.34), Vector2(0.55, 0.17), 0.0, Color("ffc552"))
	_blob([Vector2(-0.50, -0.36), Vector2(0, -0.50), Vector2(0.50, -0.36), Vector2(0.42, -0.12), Vector2(0.26, -0.20), Vector2(0.10, 0.02), Vector2(-0.08, -0.18), Vector2(-0.28, -0.04), Vector2(-0.42, -0.20)], Color("fff6e0"))  # cream
	for cube: Vector2 in [Vector2(-0.20, -0.48), Vector2(0.10, -0.54), Vector2(0.26, -0.40)]:
		_shape([cube + Vector2(-0.12, -0.08), cube + Vector2(0.10, -0.12), cube + Vector2(0.14, 0.09), cube + Vector2(-0.08, 0.13)], Color("f58a12"))
	_leaf(Vector2(0, -0.58), Vector2(-0.30, -0.80), 0.10, GREEN, Color("a5dba0"))
	_leaf(Vector2(0, -0.58), Vector2(0.24, -0.86), 0.10, Color("3f9d55"), Color("a5dba0"))
	_shine(Vector2(-0.56, 0.12), Vector2(0.06, 0.20), 0.25, 0.9)


## A soft bun with a cracked sugar crust.
func _pineapple_bun() -> void:
	_at(MIDDLE + Vector2(0, 4), 43)
	_blob([Vector2(-0.94, 0.26), Vector2(-0.84, -0.20), Vector2(-0.46, -0.58), Vector2(0, -0.68), Vector2(0.46, -0.58), Vector2(0.84, -0.20), Vector2(0.94, 0.26), Vector2(0.66, 0.62), Vector2(0, 0.72), Vector2(-0.66, 0.62)], Color("d58a34"))
	_blob([Vector2(-0.70, 0.50), Vector2(0, 0.58), Vector2(0.70, 0.50), Vector2(0.40, 0.68), Vector2(-0.40, 0.68)], Color("f3cf92"))
	var crust := [Vector2(-0.90, 0.14), Vector2(-0.78, -0.24), Vector2(-0.42, -0.58), Vector2(0, -0.68), Vector2(0.42, -0.58), Vector2(0.78, -0.24), Vector2(0.90, 0.14), Vector2(0.64, 0.30), Vector2(0.36, 0.22), Vector2(0, 0.36), Vector2(-0.36, 0.24), Vector2(-0.64, 0.32)]
	_blob(crust, Color("f2b43a"))
	var inside := _smooth(crust.map(func(p: Vector2) -> Vector2: return p * 0.95))
	for lean: float in [-1.0, 1.0]:  # cracks, curving over the top
		for i in 7:
			var curve := PackedVector2Array()
			for step in 17:
				var t := step / 8.0 - 1.0
				curve.append(Vector2((i - 3) * 0.30 + lean * t * 0.42, t * 0.55 - 0.16 + 0.10 * absf(i - 3) * 0.6))
			for part: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(curve, inside):
				draw_polyline(part, Color("a8601a"), 0.048)
				draw_polyline(part * Transform2D(0.0, Vector2(0.018, 0.022)), Color("ffe08a"), 0.022)
	_shine(Vector2(-0.34, -0.38), Vector2(0.26, 0.10), -0.5, 0.8)


func _spring_rolls() -> void:
	_at(MIDDLE + Vector2(0, 24), 42)
	_ellipse(Vector2(0, 0.10), Vector2(1.0, 0.36), 0.0, Color("24569c"))
	_ellipse(Vector2(0, 0.06), Vector2(0.94, 0.30), 0.0, PORCELAIN)
	_leaf(Vector2(0.30, 0.10), Vector2(0.92, 0.0), 0.12, GREEN, Color("a5dba0"))
	for roll: Array in [[-3, 20, -0.10], [3, 2, 0.12], [-2, -14, -0.16]]:
		_at(MIDDLE + Vector2(roll[0], roll[1]), 1.0, roll[2])
		_chance.seed = int(roll[1]) + 40
		_blob([Vector2(-25, -9), Vector2(0, -9.6), Vector2(26, -8.6), Vector2(31, 0), Vector2(26, 8.6), Vector2(0, 9.6), Vector2(-25, 9)], Color("e09a3c"))
		for i in 26:  # crisp, blistered skin
			var spot := Vector2(_chance.randf_range(-18, 25), _chance.randf_range(-6.5, 7))
			draw_circle(spot, _chance.randf_range(0.5, 1.2), Color("b8702a") if i % 3 == 0 else Color("f6cd84"))
		for x: float in [-6.0, 11.0]:
			draw_line(Vector2(x - 5, 8.4), Vector2(x + 6, -8.4), Color("a8601f"), 1.3)
			draw_line(Vector2(x - 3.6, 8.4), Vector2(x + 7.4, -8.4), Color("fbdc9c"), 0.9)
		_shine(Vector2(2, -5), Vector2(20, 1.8), 0.0, 0.9)
		_ellipse(Vector2(-25, 0), Vector2(6.4, 9.6), 0.0, Color("a8601f"))
		_ellipse(Vector2(-25, 0), Vector2(5.2, 8.0), 0.0, Color("f6e6b8"))
		for bit: Array in [[-26, -4.5, GREEN], [-23.5, -2.6, ORANGE], [-26.5, -0.6, RED], [-23.6, 1.6, GREEN], [-26, 3.6, ORANGE], [-24, 5.4, GREEN]]:
			_ellipse(Vector2(bit[0], bit[1]), Vector2(1.9, 1.2), bit[1], bit[2])


func _shaved_ice() -> void:
	_at(MIDDLE + Vector2(0, 7), 41)
	var glass := Color("8cc6dd")
	_blob([Vector2(-0.12, 0.60), Vector2(0.12, 0.60), Vector2(0.10, 0.82), Vector2(0.44, 0.96), Vector2(-0.44, 0.96), Vector2(-0.10, 0.82)], glass.darkened(0.15))
	_blob([Vector2(-0.80, 0.02), Vector2(-0.78, -0.34), Vector2(-0.50, -0.62), Vector2(-0.22, -0.92), Vector2(0.10, -0.98), Vector2(0.46, -0.72), Vector2(0.76, -0.36), Vector2(0.80, 0.02)], Color("d3e8f2"), 0.05)
	_blob([Vector2(-0.66, -0.34), Vector2(-0.22, -0.90), Vector2(0.10, -0.96), Vector2(0.44, -0.70), Vector2(0.70, -0.32), Vector2(0.56, -0.12), Vector2(0.40, -0.34), Vector2(0.20, -0.06), Vector2(0, -0.32), Vector2(-0.24, -0.04), Vector2(-0.42, -0.30)], Color("ee4a5c"))  # syrup
	for i in 60:
		var spot := Vector2(_chance.randf_range(-0.66, 0.66), _chance.randf_range(-0.84, -0.04))
		if absf(spot.x) < (spot.y + 1.0) * 0.85:
			draw_circle(spot, 0.018, Color(1, 1, 1, 0.75))
	_blob([Vector2(-0.90, -0.02), Vector2(0, 0.10), Vector2(0.90, -0.02), Vector2(0.72, 0.40), Vector2(0.30, 0.64), Vector2(-0.30, 0.64), Vector2(-0.72, 0.40)], glass)
	for x: float in [-0.60, -0.36, -0.12, 0.12, 0.36, 0.60]:
		_leaf(Vector2(x * 1.25, 0.10), Vector2(x * 0.55, 0.58), 0.055, Color("cdeaf4"))
	_line([Vector2(-0.88, 0.0), Vector2(-0.45, 0.08), Vector2(0, 0.105), Vector2(0.45, 0.08), Vector2(0.88, 0.0)], 0.06, Color("e4f5fa"))
	# a slice of watermelon and a cherry
	_at(MIDDLE + Vector2(21, -21), 17, 0.5)
	_blob([Vector2(-1.0, 0.50), Vector2(0, 0.86), Vector2(1.0, 0.50), Vector2(0, -0.9)], Color("2f8a4c"))
	_blob([Vector2(-0.84, 0.36), Vector2(0, 0.66), Vector2(0.84, 0.36), Vector2(0, -0.85)], Color("eef6c8"))
	_blob([Vector2(-0.74, 0.26), Vector2(0, 0.52), Vector2(0.74, 0.26), Vector2(0, -0.8)], Color("ee3f4e"))
	for seed: Vector2 in [Vector2(-0.30, 0.18), Vector2(0.06, 0.26), Vector2(0.36, 0.14), Vector2(-0.10, -0.14), Vector2(0.14, -0.10)]:
		_ellipse(seed, Vector2(0.06, 0.10), 0.0, INK)
	_at(MIDDLE + Vector2(-6, -36), 7)
	draw_polyline(_smooth([Vector2(0, -0.6), Vector2(0.4, -1.3), Vector2(1.1, -1.6)]).slice(0, 17), GREEN, 0.25)
	_dot(Vector2.ZERO, 1.0, Color("d31f30"))
	_shine(Vector2(-0.3, -0.35), Vector2(0.3, 0.2), -0.5, 1.0)


func _mooncake() -> void:
	_at(MIDDLE + Vector2(0, 3), 41)
	var golden := Color("d58c38")
	for i in 16:  # scalloped side, then top
		var way := Vector2.from_angle(TAU * i / 16.0)
		_dot(way * 0.80 + Vector2(0, 0.13), 0.20, golden.darkened(0.35))
	for i in 16:
		var way := Vector2.from_angle(TAU * i / 16.0)
		_dot(way * 0.78, 0.20, golden)
	_dot(Vector2.ZERO, 0.86, golden)
	_arc(Vector2(0.015, 0.02), 0.74, 0, 360, 0.05, Color("f7cf86"))
	_arc(Vector2.ZERO, 0.74, 0, 360, 0.045, Color("8a4d16"))
	for i in 24:  # a pressed key pattern
		var way := Vector2.from_angle(TAU * i / 24.0)
		draw_line(way * 0.60, way * 0.69, Color("8a4d16"), 0.04)
	_arc(Vector2.ZERO, 0.56, 0, 360, 0.035, Color("8a4d16"))
	for i in 8:  # a lotus
		var way := Vector2.from_angle(TAU * i / 8.0)
		_leaf(way * 0.12, way * 0.52, 0.13, Color("eeb362"), Color("8a4d16"))
	for i in 8:
		var way := Vector2.from_angle(TAU * (i + 0.5) / 8.0)
		_leaf(way * 0.10, way * 0.36, 0.09, Color("f7cf86"), Color("a8601f"))
	_dot(Vector2.ZERO, 0.13, Color("a8601f"))
	for i in 5:
		draw_circle(Vector2.from_angle(TAU * i / 5.0) * 0.065, 0.024, Color("f7cf86"))
	_shine(Vector2(-0.42, -0.52), Vector2(0.26, 0.09), -0.75, 0.7)


func _hot_pot() -> void:
	_at(MIDDLE + Vector2(0, 5), 41)
	_steam([-0.40, 0.0, 0.40], -0.46)
	for x: float in [-0.44, -0.22, 0.0, 0.22, 0.44]:  # the fire under it
		var tall := 0.30 - absf(x) * 0.14
		_blob([Vector2(x - 0.13, 1.02), Vector2(x - 0.10, 0.86), Vector2(x + 0.02, 1.0 - tall * 1.5), Vector2(x + 0.10, 0.86), Vector2(x + 0.13, 1.02)], Color("dd3a1a"))
		_blob([Vector2(x - 0.06, 1.02), Vector2(x, 1.0 - tall * 0.7), Vector2(x + 0.06, 1.02)], Color("fcc42e"))
	for side: float in [-1.0, 1.0]:
		draw_arc(Vector2(side * 0.92, 0.10), 0.15, 0, TAU, 24, Color("7a4a16"), 0.10)
		draw_arc(Vector2(side * 0.92, 0.10), 0.16, PI, TAU, 14, Color("d9a040"), 0.035)
	var side := [Vector2(-0.92, -0.10), Vector2(0, 0.04), Vector2(0.92, -0.10), Vector2(0.84, 0.40), Vector2(0.50, 0.68), Vector2(-0.50, 0.68), Vector2(-0.84, 0.40)]
	_blob(side, Color("7a4a16"))
	_blob(side.map(func(p: Vector2) -> Vector2: return p * 0.93 + Vector2(0, 0.02)), Color("cf9030"))
	for i in 26:  # hammered metal
		var spot := Vector2(_chance.randf_range(-0.68, 0.68), _chance.randf_range(0.20, 0.54))
		_arc(spot, 0.05, 200, 330, 0.022, Color("f0c468"))
	_shine(Vector2(-0.55, 0.26), Vector2(0.07, 0.17), 0.5, 0.8)
	_ellipse(Vector2(0, -0.10), Vector2(0.94, 0.31), 0.0, Color("7a4a16"))
	_ellipse(Vector2(0, -0.11), Vector2(0.89, 0.27), 0.0, Color("e2ac4c"))
	_ellipse(Vector2(0, -0.09), Vector2(0.82, 0.23), 0.0, Color("cf3a1c"))
	_ellipse(Vector2(0.30, -0.06), Vector2(0.38, 0.11), 0.1, Color("e8622a"))
	_leaf(Vector2(-0.74, -0.12), Vector2(-0.20, -0.24), 0.11, Color("3f9d55"), Color("c8efb0"))
	_leaf(Vector2(-0.64, -0.02), Vector2(-0.24, -0.08), 0.08, GREEN, Color("a8d48a"))
	for ball: Vector2 in [Vector2(0.04, -0.20), Vector2(0.27, -0.24), Vector2(0.52, -0.14)]:
		_dot(ball, 0.125, Color("f6e3c0"))
		_shine(ball + Vector2(-0.04, -0.05), Vector2(0.04, 0.025), -0.5, 1.0)
	_blob([Vector2(-0.22, 0.02), Vector2(-0.12, -0.08), Vector2(0.06, -0.06), Vector2(0.10, 0.04), Vector2(0.0, 0.0), Vector2(-0.10, 0.02)], Color("f58a4a"))  # a prawn
	for spot: Vector2 in [Vector2(0.26, 0.02), Vector2(0.40, 0.04), Vector2(-0.38, 0.06)]:
		draw_circle(spot, 0.035, GOLD)
