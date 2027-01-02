extends "lacquer_faces.gd"
## The mat for the black set: cranes over a gold sea, on dark red silk.
## Drawn 200 x 246, or 246 x 200 for a mat lying sideways.

var room := Vector2(200, 246.3)


func _draw() -> void:
	_luck.seed = 77
	var wide := room.x > room.y
	var moon := Vector2(168, 52) if wide else Vector2(132, 58)
	for k in 5:  # a breath of gold around the moon
		_dust(moon, 44 - k * 2.0, 0.0, 0.10)
	draw_circle(moon, 33, BRIGHT)
	_dust(moon, 33, 0.0, 0.9, DEEP)
	for i in 9:
		_oval(moon + Vector2(_luck.randf_range(-17, 17), _luck.randf_range(-17, 17)), Vector2(_luck.randf_range(4, 9), _luck.randf_range(2, 5)), _luck.randf(), Color(DEEP, 0.5))
	for i in 9:
		_drift(Vector2(_luck.randf_range(20, room.x - 20), _luck.randf_range(0.06, 0.66) * room.y), _luck.randf_range(70, 130), _luck.randf_range(8, 20), _luck.randf_range(0.25, 0.6))
	_sea(room.y * 0.74)
	_pine_bough()
	if wide:
		_crane(Vector2(146, 62), 1.25, 0.05, 1.0, 0.0)
		_crane(Vector2(66, 104), 1.0, -0.12, 1.0, 16.0)
		_crane(Vector2(216, 112), 0.74, 0.1, -1.0, 7.0)
	else:
		_crane(Vector2(112, 72), 1.3, 0.05, 1.0, 0.0)
		_crane(Vector2(54, 138), 1.0, -0.12, 1.0, 16.0)
		_crane(Vector2(158, 146), 0.78, 0.1, -1.0, 7.0)
	for spot: Array in ([[24, 184, 13, 1], [44, 190, 8, 0], [226, 186, 12, 0], [207, 192, 8, 1]] if wide else [[22, 230, 14, 1], [44, 237, 8.5, 0], [182, 231, 13, 0], [161, 238, 8, 1]]):
		for k in 4:
			var way := Vector2.from_angle(-PI * (0.1 + 0.27 * k) + _luck.randf_range(-0.15, 0.15)) * float(spot[2]) * 1.45
			_petal(Vector2(spot[0], spot[1]), way, spot[2] * 0.3, DEEP, BRIGHT, Color(BLACK, 0.9))
		_big_mum(Vector2(spot[0], spot[1]), spot[2], spot[3] == 0)


## Swells of every size up to the lower edge, some breaking white.
func _sea(from: float) -> void:
	var shore := PackedVector2Array([Vector2(room.x + 9, room.y + 9), Vector2(-9, room.y + 9)])
	for k in 41:  # black water under it all, so nothing shows between the swells
		shore.append(Vector2(lerpf(-9, room.x + 9, k / 40.0), from + 3.0 + _n.get_noise_1d(k * 9.0) * 5.0))
	draw_colored_polygon(shore, BLACK)
	_mesh(40, 10, func(u: float, t: float) -> Vector2: return Vector2(u * room.x, lerpf(from + 8.0, room.y, t)), func(u: float, t: float, _p: Vector2) -> Color: return Color(BRIGHT, 0.10 + 0.12 * absf(_n.get_noise_2d(u * 90.0, t * 50.0)) * 2.0))
	var y := from
	while y < room.y + 8.0:
		var x := -_luck.randf() * 20.0
		while x < room.x + 10.0:
			_swell(Vector2(x, y + _luck.randf_range(-5, 5)), _luck.randf_range(7, 20), _luck.randf_range(0.5, 0.95))
			x += _luck.randf_range(10, 23)
		y += _luck.randf_range(5.5, 8.5)


## A pine bough reaching in from the top left.
func _pine_bough() -> void:
	for limb: Array in [[[Vector2(-6, 14), Vector2(18, 20), Vector2(38, 14), Vector2(62, 24)], 7.0], [[Vector2(20, 20), Vector2(30, 34), Vector2(48, 41)], 4.0], [[Vector2(-4, 26), Vector2(10, 42), Vector2(14, 60)], 4.4]]:
		_strip(limb[0], [limb[1] * 1.3, limb[1] * 1.1, limb[1] * 0.8, 1.2], BLACK)
		_bough(limb[0], limb[1])
	for tuft: Vector3 in [Vector3(62, 23, 13), Vector3(44, 14, 12), Vector3(27, 15, 11), Vector3(49, 41, 12), Vector3(32, 34, 10), Vector3(14, 60, 12), Vector3(8, 42, 11), Vector3(4, 15, 12)]:
		for fan in 3:
			var root := Vector2(tuft.x, tuft.y) + Vector2(_luck.randf_range(-0.5, 0.5), _luck.randf_range(-0.2, 0.3)) * tuft.z
			for i in 19:
				var way := Vector2.from_angle(-PI * (-0.06 + 1.12 * i / 18.0) + _luck.randf_range(-0.07, 0.07)) * tuft.z * _luck.randf_range(0.6, 0.85)
				_g([root, root + way * 0.5, root + way], 0.95, BRIGHT.lerp(DEEP if i % 3 else PALE, _luck.randf()))
			draw_circle(root, 1.3, RED)
