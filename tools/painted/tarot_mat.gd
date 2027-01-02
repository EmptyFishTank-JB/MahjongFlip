extends "tarot_faces.gd"
## The mat for the tarot set: the sun asleep in the middle of a chart of the night sky.
## Drawn 200 x 246, or 246 x 200 for a mat lying sideways.

var room := Vector2(200, 246.3)


func _draw() -> void:
	_luck.seed = 41
	var wide := room.x > room.y
	var heart := room / 2.0
	for i in 16:  # the milky way, corner to corner
		var t := i / 15.0
		_drift(Vector2(lerpf(-10, room.x + 10, t), lerpf(room.y * 0.86, room.y * 0.12, t) + _luck.randf_range(-16, 16)), _luck.randf_range(60, 110), _luck.randf_range(20, 44), _luck.randf_range(0.10, 0.22), [Color("8fa4f0"), Color("b48ae0"), Color("e9d9b0")][i % 3])
	for i in 330:
		var at := Vector2(_luck.randf(), _luck.randf()) * room
		if at.distance_to(heart) > 78 or i % 3 == 0:
			if i % 9 == 0:
				_twinkle(at, _luck.randf_range(1.8, 4.2), SILVER if i % 2 else PALE)
			else:
				draw_circle(at, _luck.randf_range(0.22, 0.6), SILVER if i % 2 else PALE)
	draw_circle(heart, 77, NIGHT)
	_boss(heart, 76, Color("24307c"), Color("1a2264"), Color("151a4e"))
	for ring: Array in [[77.0, 1.6], [74.6, 0.5], [57.5, 1.1], [55.6, 0.4]]:
		_circle_line(heart, ring[0], ring[1])
	for i in 72:  # a scale, as on an old instrument
		var way := Vector2.from_angle(TAU * i / 72)
		_g([heart + way * (72.6 if i % 6 else 71.0), heart + way * 74.4], 0.5, BRIGHT)
	for i in 12:  # the moon through its month
		var turn := TAU * i / 12 - PI / 2
		var at := heart + Vector2.from_angle(turn) * 65.0
		draw_circle(at, 6.1, NIGHT)
		var phase := i / 12.0
		if i == 0:
			_circle_line(at, 5.2, 0.9, STEEL)
		elif i == 6:
			_boss(at, 5.5, Color.WHITE, SILVER, STEEL)
		else:
			var full := 1.0 - absf(phase * 2.0 - 1.0)
			_crescent(at, 5.5, PI if i < 6 else 0.0, lerpf(0.22, 1.35, full), SILVER, STEEL)
		_twinkle(heart + Vector2.from_angle(turn + TAU / 24) * 65.0, 2.6)
	_sun_and_moon(heart, 52.0)
	_constellations(wide)
	for corner: Array in [[Vector2.ZERO, 0], [Vector2(room.x, 0), 1], [room, 0], [Vector2(0, room.y), 1]]:
		_corner(corner[0], corner[1] == 0)


## Star pictures of our own: a fish, a cup, a tile, a crane and a few more.
func _constellations(wide: bool) -> void:
	var places := [Vector2(123, 24), Vector2(44, 66), Vector2(203, 66), Vector2(44, 138), Vector2(203, 138), Vector2(123, 184)] if wide else [Vector2(58, 32), Vector2(142, 32), Vector2(58, 214), Vector2(142, 214), Vector2(100, 24), Vector2(100, 224)]
	var figures := [
		[[Vector2(-13, 0), Vector2(-5, -6), Vector2(5, -5), Vector2(11, 0), Vector2(17, -6), Vector2(17, 6), Vector2(5, 5), Vector2(-5, 6)], [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 3], [3, 6], [6, 7], [7, 0]]],
		[[Vector2(-10, -10), Vector2(10, -10), Vector2(7, 0), Vector2(0, 4), Vector2(-7, 0), Vector2(0, 11), Vector2(-7, 14), Vector2(7, 14)], [[0, 1], [1, 2], [2, 3], [3, 4], [4, 0], [3, 5], [5, 6], [5, 7]]],
		[[Vector2(-16, 4), Vector2(-9, 0), Vector2(-1, 2), Vector2(6, -3), Vector2(-3, -11), Vector2(13, -11), Vector2(14, 6)], [[0, 1], [1, 2], [2, 3], [2, 4], [3, 5], [3, 6]]],
		[[Vector2(-8, -11), Vector2(8, -11), Vector2(8, 11), Vector2(-8, 11), Vector2(0, -3), Vector2(0, 5)], [[0, 1], [1, 2], [2, 3], [3, 0], [4, 5]]],
		[[Vector2(-15, 3), Vector2(-8, -4), Vector2(0, 1), Vector2(8, -6), Vector2(15, -1)], [[0, 1], [1, 2], [2, 3], [3, 4]]],
		[[Vector2(-15, -2), Vector2(-7, 4), Vector2(1, -2), Vector2(8, 4), Vector2(16, 1)], [[0, 1], [1, 2], [2, 3], [3, 4]]],
	]
	for i in 6:
		var turn := _luck.randf_range(-0.25, 0.25)
		var spots: Array = figures[i][0].map(func(p: Vector2) -> Vector2: return places[i] + p.rotated(turn) * (1.15 if i < 4 else 0.9))
		for link: Array in figures[i][1]:
			var a: Vector2 = spots[link[0]]
			var b: Vector2 = spots[link[1]]
			var gap := (b - a).normalized() * 2.6
			_g([a + gap, a.lerp(b, 0.5), b - gap], 0.5, BRIGHT)
		for k in spots.size():
			if k % 3 == 0:
				_facets(spots[k], 3.0, 8, 0.36, SILVER, STEEL)
			else:
				_boss(spots[k], 1.25, SILVER, PALE, BRIGHT)


## A quarter of the sun or the moon looks in from each corner.
func _corner(at: Vector2, sun: bool) -> void:
	if sun:
		_rays(at, 23, 37, 48, 1.5)
		draw_circle(at, 24, NIGHT)
		_circle_line(at, 23.2, 1.1)
		_boss(at, 20, Color("ffeeb0"), Color("ffcf5c"), Color("e79a35"))
	else:
		for ring: float in [34.0, 29.0]:
			_circle_line(at, ring, 0.7, STEEL)
		for i in 24:
			_twinkle(at + Vector2.from_angle(TAU * i / 24) * 31.5, 2.0, SILVER)
		draw_circle(at, 25, NIGHT)
		_boss(at, 23, Color.WHITE, SILVER, STEEL)
		for sea: Array in [[0.25, 12, 5.0, 2.6], [0.62, 16, 4.2, 2.2], [0.95, 9, 3.6, 2.4], [1.25, 17, 4.8, 2.0], [0.45, 20, 2.2, 1.3], [1.05, 20, 1.8, 1.2]]:
			for quarter in 4:
				var way := Vector2.from_angle(sea[0] + quarter * PI / 2)
				for k in 4:
					_oval(at + way * float(sea[1]), Vector2(sea[2], sea[3]) * (1.0 - k * 0.2), way.angle() + 0.9, Color("b9c4e6", 1.0) if k == 0 else Color("aebbe2"))
