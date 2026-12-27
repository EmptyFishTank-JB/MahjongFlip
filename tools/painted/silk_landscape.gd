extends "wet_paint.gd"
## Green and blue peaks over a lake, on old silk, after the Chinese blue-and-green
## landscapes. Drawn 190 x 250. Our own scene.

const INK := Color("35281c")
const MALACHITE := Color("6d9a78")
const MOSS := Color("959a5c")
const AZURITE := Color("2f74a8")
const EARTH := Color("d8ab6c")
const NEEDLE := Color("27402f")


var wide_view := false  # for a mat lying sideways, 246 x 200


func _draw() -> void:
	_luck.seed = 11
	if wide_view:
		_sideways()
		return
	_far()
	_near()


func _far() -> void:
	_crag(Vector2(52, 62), 20, 24, 116, Color("a3b5ab"), Color("c5c49e"), 3, 0.25, 0.6)
	_crag(Vector2(160, 40), 18, 26, 110, Color("93a9a6"), Color("c5c49e"), 3, 0.25, 0.6)
	_crag(Vector2(112, 14), 25, 31, 130, MALACHITE, EARTH, 6)
	_crag(Vector2(152, 44), 22, 40, 142, MOSS, EARTH, 6)
	_fall()
	_grove(Vector2(86, 62), 3, 0.66)
	_crag(Vector2(86, 58), 18, 22, 140, MALACHITE, MOSS, 5)
	_crag(Vector2(58, 86), 14, 18, 138, MOSS, EARTH, 4)
	_grove(Vector2(178, 87), 3, 0.6)
	_crag(Vector2(178, 82), 22, 24, 144, MALACHITE, EARTH, 5)
	_shelf(Vector2(153, 117), 24)
	_hall(Vector2(155, 115), 0.6, 1)
	if steady:
		_shore(Vector2(137, 121), 26)
	_grove(Vector2(137, 118), 3, 0.55)
	_crag(Vector2(108, 98), 32, 26, 148, AZURITE.lerp(MALACHITE, 0.4), MOSS, 6)
	_crag(Vector2(28, 108), 34, 28, 144, MOSS, EARTH, 5)
	_crag(Vector2(160, 121), 28, 40, 154, MOSS.lerp(MALACHITE, 0.5), EARTH, 6)
	_crag(Vector2(70, 122), 22, 24, 149, MALACHITE, EARTH, 5)


func _near() -> void:
	_water(Rect2(0, 150, 190, 95), 30)
	_geese(Vector2(62, 32), 5, 1.0)
	_boat(Vector2(80, 163), 1.0)
	_crag(Vector2(172, 150), 30, 30, 190, MALACHITE, EARTH, 5)
	_shore(Vector2(146, 184), 46)
	_hall(Vector2(147, 180), 0.92, 2)
	for spot: Vector2 in [Vector2(124, 184), Vector2(166, 184), Vector2(172, 182)]:
		_bush(spot, 5.0)
	if steady:
		_shore(Vector2(110, 188), 30)
	_willow(Vector2(110, 187), 0.92)
	_crag(Vector2(12, 158), 20, 20, 192, AZURITE, MOSS, 4)
	_shore(Vector2(26, 190), 34)
	_willow(Vector2(28, 190), 1.06)
	if steady:
		_shore(Vector2(84, 243), 106)
	_terrace()
	_hall(Vector2(80, 218), 1.16, 1)
	for spot: Vector2 in [Vector2(50, 218), Vector2(56, 220), Vector2(112, 216)]:
		_bush(spot, 5.5)
	_crag(Vector2(162, 188), 24, 40, 256, AZURITE, AZURITE.lerp(MOSS, 0.6), 6)
	_crag(Vector2(126, 226), 20, 24, 256, AZURITE.lerp(MALACHITE, 0.3), EARTH, 4)
	_crag(Vector2(16, 216), 26, 26, 256, AZURITE, MALACHITE, 5)
	_crag(Vector2(50, 238), 16, 18, 256, EARTH, MOSS, 3)
	_old_pine()


func _sideways() -> void:
	_crag(Vector2(16, 80), 24, 30, 126, Color("a3b5ab"), Color("c5c49e"), 3, 0.25, 0.6)
	draw_set_transform(Vector2(52, -7))
	_far()
	draw_set_transform(Vector2.ZERO)
	_crag(Vector2(44, 84), 34, 30, 132, MOSS, EARTH, 5)
	_water(Rect2(0, 132, 246, 68), 24)
	_geese(Vector2(76, 30), 5, 1.0)
	_boat(Vector2(96, 143), 1.0)
	_crag(Vector2(232, 120), 30, 30, 158, MALACHITE, EARTH, 5)
	_shore(Vector2(204, 153), 50)
	_hall(Vector2(205, 149), 0.92, 2)
	for spot: Vector2 in [Vector2(181, 153), Vector2(224, 153), Vector2(230, 151)]:
		_bush(spot, 5.0)
	_shore(Vector2(163, 156), 34)
	_willow(Vector2(162, 155), 0.92)
	_crag(Vector2(10, 122), 20, 20, 158, AZURITE, MOSS, 4)
	_shore(Vector2(32, 157), 40)
	_willow(Vector2(34, 157), 1.06)
	draw_set_transform(Vector2(26, -46))
	_shore(Vector2(84, 243), 106)
	_terrace()
	_hall(Vector2(80, 218), 1.16, 1)
	for spot: Vector2 in [Vector2(50, 218), Vector2(56, 220), Vector2(112, 216)]:
		_bush(spot, 5.5)
	draw_set_transform(Vector2.ZERO)
	_crag(Vector2(218, 156), 24, 40, 220, AZURITE, AZURITE.lerp(MOSS, 0.6), 6)
	_crag(Vector2(182, 184), 20, 24, 220, AZURITE.lerp(MALACHITE, 0.3), EARTH, 4)
	_crag(Vector2(16, 172), 26, 30, 220, AZURITE, MALACHITE, 5)
	draw_set_transform(Vector2(56, -48))
	_old_pine()
	draw_set_transform(Vector2.ZERO)


## A mesh of coloured points; `spot` and `paint` take how far across and down.
func _mesh(columns: int, rows: int, spot: Callable, paint: Callable) -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for j in rows + 1:
		for i in columns + 1:
			var u := i / float(columns)
			var t := j / float(rows)
			var at: Vector2 = spot.call(u, t)
			var color: Color = paint.call(u, t, at)
			points.append(at)
			colors.append(Color(1, 1, 1, color.a) if ink_layer else color)
			if i > 0 and j > 0:
				var n := points.size() - 1
				var row := columns + 1
				indices.append_array([n, n - 1, n - row, n - 1, n - row - 1, n - row])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)


## A rock or peak: folds running down from the top, shaded on one side, washed from
## `high` to `low`, its foot lost in mist unless it stands on the lower edge.
func _crag(peak: Vector2, left: float, right: float, base: float, high: Color, low: Color, folds: int, ink := 1.0, solid := 1.0) -> void:
	_settle(peak)
	var tall := base - peak.y
	var salt := _luck.randf() * 500.0
	var misty := base < 200.0
	var starts := []
	for i in folds:
		starts.append(clampf((i + 0.5 + _luck.randf_range(-0.36, 0.36)) / folds, 0.05, 0.95))
	var edge := func(t: float, side: float) -> float:
		var steps := _n.get_noise_2d(t * tall * 0.55, salt + side * 70.0) * 0.62 + _n.get_noise_2d(t * tall * 1.9, salt + side * 90.0) * 0.16
		return (0.12 * smoothstep(0.0, 0.03, t) + 0.88 * pow(t, 0.72)) * (1.0 + steps * smoothstep(0.0, 0.15, t))
	var spot := func(u: float, t: float) -> Vector2:
		return Vector2(lerpf(peak.x - left * edge.call(t, -1.0), peak.x + right * edge.call(t, 1.0), u), peak.y + t * tall + absf(u - 0.45) * 2.0 * (1.0 - t))
	var fold_at := func(i: int, t: float) -> float:
		return clampf(starts[i] + _n.get_noise_2d(t * tall * 0.5, salt + i * 40.0) * 1.6 / folds * t, 0.02, 0.98)
	_mesh(56, 90, spot, func(u: float, t: float, at: Vector2) -> Color:
		var from_fold := 1.0
		for i in folds:
			var line: float = fold_at.call(i, t)
			if u >= line:
				from_fold = minf(from_fold, clampf((u - line) * folds * 0.9, 0.0, 1.0))
		var patch := _n.get_noise_2d(at.x * 1.4 + salt, at.y * 1.4)
		var color := high.lerp(low, clampf(smoothstep(0.12, 0.95, t + patch * 0.45), 0.0, 1.0))
		color = color.lerp(Color("ecd09a"), 0.55 * smoothstep(0.3, 0.95, from_fold) * (1.0 - 0.3 * t))
		color = color.darkened(0.34 * (1.0 - smoothstep(0.0, 0.5, from_fold)) * (0.7 + patch))
		color.a = solid * (1.0 - (smoothstep(0.62, 0.98, t + patch * 0.12) if misty else 0.0))
		return color)
	var fade := func(t: float) -> float: return ink * (1.0 - (smoothstep(0.55, 0.9, t) if misty else 0.0))
	for side: float in [0.0, 1.0]:
		for pass_ in 2:
			_run(func(t: float) -> Vector2: return spot.call(side, t) + Vector2(_n.get_noise_2d(t * 60.0, salt + pass_ * 33.0) * 0.9, 0), 0.0, 1.0, 0.8 - pass_ * 0.4, fade)
	_line([spot.call(0.0, 0.004), spot.call(0.5, 0.0), spot.call(1.0, 0.004)], 0.9 * ink, INK)
	for i in folds:
		_run(func(t: float) -> Vector2: return spot.call(fold_at.call(i, t), t), _luck.randf_range(0.02, 0.32), _luck.randf_range(0.6, 0.98), 0.75, fade)
	if not ink_layer:
		return
	for i in int(tall * (left + right) / 15.0):  # long "hemp fibre" strokes beside the folds
		var t := _luck.randf_range(0.05, 0.9)
		var f := _luck.randi() % folds
		var off := absf(_luck.randfn(0.0, 0.35)) / folds
		var length := _luck.randf_range(3.0, 9.0) / tall
		var before: Vector2 = spot.call(clampf(fold_at.call(f, t) + off, 0, 1), t)
		for k in range(1, 5):
			var s := minf(t + length * k / 4.0, 1.0)
			var at: Vector2 = spot.call(clampf(fold_at.call(f, s) + off * (1.0 + k * 0.06), 0, 1), s)
			draw_line(before, at, Color(INK, 0.5 * float(fade.call(s)) * sin(PI * (k - 0.3) / 4.6)), 0.3, true)
			before = at
	for i in int(tall * 0.42):  # moss, dabbed on in little groups
		var t := pow(_luck.randf(), 1.3) * 0.85
		var u := float(_luck.randi() % 2)
		if _luck.randf() < 0.55:
			u = fold_at.call(_luck.randi() % folds, t)
		var at: Vector2 = spot.call(u, t)
		for k in _luck.randi_range(1, 4):
			var dab := at + Vector2(_luck.randf_range(-1.6, 1.6), _luck.randf_range(-1.0, 0.6))
			var dark := Color(Color("20301f"), float(fade.call(t)) * 0.85)
			if steady:  # little sideways touches of the brush tip
				var way := Vector2.from_angle(_luck.randf_range(-0.9, 0.7)) * _luck.randf_range(0.15, 0.5)
				_stroke(PackedVector2Array([dab - way, dab, dab + way]), [0.25, _luck.randf_range(0.5, 1.0), 0.2], dark)
			else:
				draw_circle(dab, _luck.randf_range(0.22, 0.6), dark)


func _run(where: Callable, from: float, to: float, wide: float, fade: Callable) -> void:
	if not ink_layer:
		return
	var salt := (_quiver if steady else _luck).randf() * 900.0
	var before: Vector2 = where.call(from)
	for i in range(1, 91):
		var t := lerpf(from, to, i / 90.0)
		var at: Vector2 = where.call(t)
		var force := 0.62 + _n.get_noise_2d(i * (0.9 if steady else 2.2), salt) * (1.0 if steady else 1.3)
		if force > 0.08:
			draw_line(before, at, Color(INK, clampf(force + 0.2, 0.2, 1.0) * float(fade.call(t))), wide * clampf(force, 0.25, 1.3), true)
		before = at


## A waterfall: bare silk between dark wet rocks.
func _fall() -> void:
	var path := _flow([Vector2(123, 62), Vector2(122, 72), Vector2(124, 77), Vector2(122.6, 92), Vector2(125, 97), Vector2(124, 118)])
	for side: float in [-1.0, 1.0]:
		var rocks := []
		for i in range(0, path.size(), 6):
			rocks.append(path[i] + Vector2(side * _luck.randf_range(2.2, 3.4), 0))
		_strip(rocks, [1.0, 4.0, 5.0, 4.0, 1.0], Color("6b5b3f", 0.45))
		_line(rocks, 1.0, INK)
	_strip(Array(path), [1.6, 2.6, 3.0, 3.6, 5.0], Color("fbf3da"))
	for i in 7:
		var thread := []
		var shift := _luck.randf_range(-1.1, 1.1)
		var start := _luck.randi() % 12
		for k in range(start, mini(start + _luck.randi_range(14, 30), path.size()), 4):
			thread.append(path[k] + Vector2(shift * (0.6 + k * 0.02), 0))
		if thread.size() > 2:
			_line(thread, 0.4, Color("7b8a83"))
	for i in 9:
		_oval(Vector2(124 + _luck.randf_range(-6, 6), 118 + _luck.randf_range(-3, 3)), Vector2(5, 2.4), 0.0, Color("f6ead0", 0.35))


## Tall pines on a ledge; draw them before the rock so it hides their feet.
func _grove(at: Vector2, count: int, big: float) -> void:
	_settle(at)
	for i in count:
		var off := i - (count - 1) / 2.0
		var foot := at + Vector2(off * 8.0 + _luck.randf_range(-1, 1), absf(off) * 2.6 + 3.0) * big
		var tall := (25.0 - absf(off) * 4.0 + _luck.randf_range(-2, 2)) * big
		var lean := _luck.randf_range(-2.5, 2.5) * big
		var trunk := [foot, foot + Vector2(lean, -tall * 0.45), foot + Vector2(lean * 0.3, -tall)]
		_strip(trunk, [2.0 * big, 1.3 * big, 0.6 * big], Color("7d5a3a"))
		_line(trunk, 0.7 * big, INK)
		for k in 5:
			var side := -1.0 if k % 2 == 0 else 1.0
			var tuft := foot + Vector2(lean * 0.5 + side * (4.4 - k * 0.8) * big, -tall * (0.50 + k * 0.125))
			_line([tuft + Vector2(-side * 3.0 * big, 1.4 * big), tuft], 0.6 * big, INK)
			_needles(tuft, (4.8 - k * 0.45) * big)


## A cloud of pine needles: many quick strokes fanned out over a breath of green.
func _needles(at: Vector2, big: float) -> void:
	if steady and big > 6.0:
		_bough(at, big * 1.12)
		return
	for i in 3:
		_oval(at + Vector2(_luck.randf_range(-0.45, 0.45), _luck.randf_range(-0.42, -0.1)) * big, Vector2(big * 0.62, big * 0.3), _luck.randf_range(-0.2, 0.2), Color(Color("4d7a5a").lerp(Color("2d5a55"), _luck.randf()), 0.72))
	for fan in 4:
		var root := at + Vector2((fan - 1.5) * 0.42 + _luck.randf_range(-0.1, 0.1), _luck.randf_range(-0.05, 0.22)) * big
		for i in 11:
			var way := Vector2.from_angle(-PI * (0.04 + 0.92 * i / 10.0) + _luck.randf_range(-0.12, 0.12)) * big * _luck.randf_range(0.5, 0.85)
			_line([root, root + way * 0.55 + Vector2(0, -0.04 * big), root + way], maxf(0.34, big * 0.055), NEEDLE)


## The same, close up: tufts of needles heaped along a twig, darker below, with no
## outline of their own.
func _bough(at: Vector2, big: float) -> void:
	_settle(at)
	_line([at + Vector2(-0.9, 0.15) * big, at + Vector2(-0.2, 0.02) * big, at + Vector2(0.85, 0.12) * big], 0.9, INK)
	for i in 34:
		var x := _luck.randf_range(-1.0, 1.0)
		var up := -0.52 * sqrt(1.0 - x * x) * _luck.randf_range(0.0, 1.0)
		_oval(at + Vector2(x * 0.95, up + 0.02) * big, Vector2(_luck.randf_range(0.10, 0.24), _luck.randf_range(0.05, 0.11)) * big, _luck.randf_range(-0.5, 0.5), Color(Color("6d9560").lerp(Color("2f5f52"), clampf(0.6 + up + _luck.randf_range(-0.3, 0.4), 0, 1)), 0.6))
	for tuft in 13:
		var x := _luck.randf_range(-0.95, 0.95)
		var root := at + Vector2(x, 0.08 - 0.34 * sqrt(1.0 - x * x) * _luck.randf()) * big
		var lean := x * 0.5
		for i in 13:
			var way := Vector2.from_angle(-PI / 2 + lean + (i - 6) * 0.2 + _luck.randf_range(-0.1, 0.1)) * big * _luck.randf_range(0.22, 0.38)
			if ink_layer:
				_stroke(PackedVector2Array([root, root + way * 0.6, root + way]), [0.34, 0.26, 0.05], Color(NEEDLE.lerp(Color("3f6a45"), _luck.randf() * 0.8), 0.9))


## Low ground at the water's edge, dabbed with grass, melting away below.
func _shore(at: Vector2, wide: float) -> void:
	_settle(at)
	var salt := _luck.randf() * 400.0
	var top := func(u: float) -> float: return -3.4 * sin(PI * u) + _n.get_noise_2d(u * 40.0, salt) * 3.0
	_mesh(40, 8, func(u: float, t: float) -> Vector2: return at + Vector2((u - 0.5) * wide * (1.0 - 0.12 * t), lerpf(top.call(u), 5.5 + _n.get_noise_2d(u * 60.0, salt + 50.0) * 4.0, t)),
		func(u: float, t: float, _at: Vector2) -> Color:
			var color := MOSS.lerp(EARTH, clampf(0.35 + t * 0.7 + _n.get_noise_2d(u * 90.0, salt + 9.0), 0, 1))
			color.a = (1.0 - smoothstep(0.35, 1.0, t)) * smoothstep(0.0, 0.14, u) * smoothstep(1.0, 0.86, u)
			return color)
	var ridge := []
	for i in 9:
		ridge.append(at + Vector2((i / 8.0 - 0.5) * wide * 0.92, top.call(i / 8.0)))
	_line(ridge, 0.7, INK)
	for i in int(wide * 1.1):  # grass, in tufts
		var u := _luck.randf_range(0.08, 0.92)
		var foot := at + Vector2((u - 0.5) * wide, float(top.call(u)) + _luck.randf_range(0, 2.5))
		_line([foot, foot + Vector2(_luck.randf_range(-0.8, 0.8), -1.4), foot + Vector2(_luck.randf_range(-2.0, 2.0), -_luck.randf_range(2.0, 3.6))], 0.42, Color("3f5a34"))
	for i in 5:  # stones, half in the water
		var stone := at + Vector2(_luck.randf_range(-0.45, 0.45) * wide, _luck.randf_range(3.2, 6.0))
		var r := _luck.randf_range(0.9, 2.2)
		_oval(stone, Vector2(r * 1.3, r * 0.7), 0.0, Color("b9a377"))
		_line([stone + Vector2(-r * 1.3, 0.2), stone + Vector2(-r * 0.3, -r * 0.75), stone + Vector2(r * 1.25, 0.1)], 0.5, INK)
	for i in 4:
		var ripple := at + Vector2(_luck.randf_range(-0.6, 0.35) * wide, _luck.randf_range(5.5, 11))
		var far := _luck.randf_range(3, 13)
		_line([ripple, ripple + Vector2(far * _luck.randf_range(0.2, 0.7), _luck.randf_range(-0.9, 0.7)), ripple + Vector2(far, _luck.randf_range(-0.5, 0.5))], _luck.randf_range(0.2, 0.45), Color("8a7a58"))


func _shelf(at: Vector2, wide: float) -> void:
	_mesh(24, 6, func(u: float, t: float) -> Vector2: return at + Vector2((u - 0.5) * wide, lerpf(-1.5 + _n.get_noise_2d(u * 50.0, 7.0) * 2.0, 9.0, t)),
		func(u: float, t: float, _at: Vector2) -> Color: return Color(MOSS.lerp(EARTH, t), (1.0 - t) * smoothstep(0.0, 0.2, u) * smoothstep(1.0, 0.8, u)))


## An old willow: roots gripping the bank, a leaning trunk, and hanging threads.
func _willow(foot: Vector2, big: float) -> void:
	_settle(foot)
	var bark := Color("8a6a48")
	for i in 26:  # a breath of green first
		var start := foot + Vector2(_luck.randf_range(-16, 18), _luck.randf_range(-35, -22)) * big
		_strip([start, start + Vector2(_luck.randf_range(-1.5, 1.5), 7) * big, start + Vector2(0, 14) * big], [1.0, 5.0 * big, 0.5], Color(Color("9caf5e").lerp(Color("6f9168"), _luck.randf()), 0.3))
	for root: Array in [[-6.5, 1.8], [-3.0, 2.6], [4.0, 2.2], [7.0, 1.2]]:  # spreading into the ground
		var way := [foot + Vector2(root[0] * 0.18, -5.0) * big, foot + Vector2(root[0] * 0.45, -1.2) * big, foot + Vector2(root[0], root[1]) * big]
		_strip(way, [2.8 * big, 1.7 * big, 0.2], bark)
		_line(way, 0.7, INK)
	var trunk := [foot + Vector2(0.4, 0.4) * big, foot + Vector2(-2.4, -9) * big, foot + Vector2(1.2, -19) * big, foot + Vector2(-2.5, -31) * big]
	_strip(trunk, [5.2 * big, 3.4 * big, 2.8 * big, 1.2 * big], bark)
	_strip(_moved(trunk, Vector2(0.9, 0) * big), [2.2 * big, 1.5 * big, 1.0 * big, 0.3], Color("5b4327", 0.7))
	for side: float in [-1.0, 1.0]:
		_line(_moved(trunk, Vector2(side * 1.6, 0) * big), 0.85, INK)
	for i in 14:  # bark
		var t := _luck.randf_range(0.05, 0.8)
		var at: Vector2 = _flow(trunk)[int(t * 29)]
		_line([at + Vector2(-1.2, -0.8) * big, at + Vector2(0.2, 0.4) * big, at + Vector2(1.0, -0.5) * big], 0.4, INK)
	var limbs := [[Vector2(1, -18), Vector2(8, -27), Vector2(15, -30)], [Vector2(-1, -24), Vector2(-8, -31), Vector2(-14, -31)], [Vector2(-2, -29), Vector2(2, -36), Vector2(8, -37)]]
	for limb: Array in limbs:
		var line := limb.map(func(p: Vector2) -> Vector2: return foot + p * big)
		_strip(line, [2.0 * big, 1.2 * big, 0.3], bark)
		_line(line, 0.7, INK)
	for i in 120:
		var limb: Array = limbs[i % 3]
		var from: Vector2 = foot + (limb[1] as Vector2).lerp(limb[2], _luck.randf_range(-0.5, 1.15)) * big + Vector2(_luck.randf_range(-3, 3), _luck.randf_range(-2.5, 1.0)) * big
		var drop := _luck.randf_range(8, 25) * big
		var out := signf(from.x - foot.x) * _luck.randf_range(0.5, 4.5) * big
		var hang := [from, from + Vector2(out, drop * 0.25), from + Vector2(out * 1.3 + _luck.randf_range(-1, 1), drop)]
		_line(hang, 0.42, Color("4c6632").lerp(Color("7f8f45"), _luck.randf()))
		var flow := _flow(hang)
		if ink_layer:
			for k in range(3, flow.size(), 2):  # narrow leaves
				var leaf := Color(Color("4c6632").lerp(Color("8a9a48"), _luck.randf()), 0.85)
				var tip := Vector2(_luck.randf_range(-1.1, 1.1), 1.5) * big
				if steady:
					_stroke(PackedVector2Array([flow[k], flow[k] + tip * 0.6 + Vector2(0, 0.1), flow[k] + tip * 1.3]), [0.12, 0.5, 0.04], leaf)
				else:
					draw_line(flow[k], flow[k] + tip, leaf, 0.42, true)


func _bush(at: Vector2, big: float) -> void:
	_settle(at)
	for i in 60:
		var way := Vector2.from_angle(-PI * _luck.randf()) * sqrt(_luck.randf()) * Vector2(1.25, 0.9) * big
		_oval(at + way, Vector2(1.1, 0.6) * big / 5.0, _luck.randf() * PI, Color("3b5a39").lerp(Color("9fae66"), clampf(-way.y / big + _luck.randf_range(-0.35, 0.35), 0, 1)))
	for i in 16:
		var way := Vector2.from_angle(-PI * _luck.randf()) * _luck.randf_range(0.4, 1.05) * big
		_line([at + way, at + way + Vector2(_luck.randf_range(-1, 1), -1.0)], 0.6, NEEDLE)
	for i in 5:
		var way := Vector2.from_angle(-PI * _luck.randf_range(0.1, 0.9)) * big * _luck.randf_range(0.4, 0.95)
		_dot(at + way, 0.75 * big / 5.0, Color("d8604e"))


## A tiled roof seen from a little above and to the left: the front slope and one hip,
## both sagging, with every row of tiles pulled down by hand.
func _roof(left: Vector2, right: Vector2, deep: Vector2, high: float) -> void:
	var wide := left.distance_to(right)
	var ridge_a := left + deep * 0.5 + Vector2(wide * 0.17, -high)
	var ridge_b := right + deep * 0.5 + Vector2(-wide * 0.10, -high)
	var back := right + deep
	var lift := high * 0.20
	var front := func(u: float, t: float) -> Vector2:
		var up := ridge_a.lerp(ridge_b, u) + Vector2(0, sin(PI * u) * high * 0.05)
		var down := left.lerp(right, u) - Vector2(0, lift * pow(absf(u * 2.0 - 1.0), 3.0))
		return up.lerp(down, t) + Vector2(0, sin(PI * t) * high * 0.13)
	var hip := func(u: float, t: float) -> Vector2:
		var down := right.lerp(back, u) - Vector2(0, lift * pow(absf(u * 2.0 - 1.0), 3.0))
		return ridge_b.lerp(down, t) + Vector2(0, sin(PI * t) * high * 0.13)
	var tone := func(u: float, t: float, at: Vector2) -> Color:
		return Color("b7a583").lerp(Color("6f6350"), clampf(0.25 + t * 0.55 + _n.get_noise_2d(at.x * 5.0, at.y * 5.0) * 0.7, 0, 1))
	_mesh(20, 8, hip, func(u: float, t: float, at: Vector2) -> Color: return (tone.call(u, t, at) as Color).darkened(0.22))
	_mesh(30, 10, front, tone)
	var ribs := int(wide / 1.5)
	for i in ribs + 1:
		var u := (i + _luck.randf_range(-0.15, 0.15)) / float(ribs)
		_line([front.call(u, 0.02), front.call(u, 0.35), front.call(u, 0.7), front.call(u, 0.99)], 0.42, INK)
	for i in int(ribs * 0.4) + 1:
		var u := i / (ribs * 0.4)
		_line([hip.call(u, 0.05), hip.call(u, 0.5), hip.call(u, 0.98)], 0.4, INK)
	for shift: float in [0.0, 0.7]:  # the eaves, doubled
		_line(range(9).map(func(i: int) -> Vector2: return front.call(i / 8.0, 1.0) + Vector2(0, shift)), 0.95 - shift * 0.5, INK)
		_line(range(5).map(func(i: int) -> Vector2: return hip.call(i / 4.0, 1.0) + Vector2(0, shift)), 0.8 - shift * 0.5, INK)
	for edge: Array in [[ridge_a, front.call(0.0, 0.5), front.call(0.0, 1.0) + Vector2(-0.8, -0.5)], [ridge_b, hip.call(0.0, 0.5), front.call(1.0, 1.0) + Vector2(0.8, -0.5)], [ridge_b, hip.call(1.0, 0.5), hip.call(1.0, 1.0) + Vector2(0.6, -0.4)]]:
		_strip(edge, [1.5, 1.2, 0.9], Color("8b7b60"))
		_line(edge, 1.0, INK)
	var top := [ridge_a + Vector2(-0.8, -1.5), ridge_a + Vector2(0.8, -0.4), ridge_a.lerp(ridge_b, 0.5) + Vector2(0, high * 0.05 - 0.3), ridge_b + Vector2(-0.8, -0.4), ridge_b + Vector2(0.8, -1.5)]
	_strip(top, [1.6, 1.9, 1.6, 1.9, 1.6], Color("7a6b52"))
	_line(_moved(top, Vector2(0, -0.7)), 1.0, INK)
	_line(_moved(top, Vector2(0, 0.7)), 0.6, INK)


## An open hall with red posts, or with two `floors` a tower. `foot` is the middle of
## the front step.
func _hall(foot: Vector2, big: float, floors: int) -> void:
	_settle(foot)
	var tilt := Vector2(1.0, -0.07)
	for level in floors:
		var w := (13.0 - level * 3.2) * big
		var tall := 8.6 * big
		var deep := Vector2(7.0, -4.2) * big * (1.0 - level * 0.18)
		var at := foot + Vector2(level * 1.0, -level * 14.0) * big
		var a := at - tilt * w
		var b := at + tilt * w
		if level == 0:  # a stone base with a step
			_mesh(12, 3, func(u: float, t: float) -> Vector2: return (a + Vector2(-1.6, 0)).lerp(b + Vector2(1.2, 0), u) + Vector2(0, t * 2.4 * big), func(u: float, t: float, _p: Vector2) -> Color: return Color("cdb88a").darkened(t * 0.25 + 0.1 * _n.get_noise_1d(u * 80.0)))
			_mesh(6, 3, func(u: float, t: float) -> Vector2: return (b + Vector2(1.2, 0)).lerp(b + deep + Vector2(1.2, 0), u) + Vector2(0, t * 2.4 * big), func(_u: float, t: float, _p: Vector2) -> Color: return Color("a8946a").darkened(t * 0.2))
			_line([a + Vector2(-1.6, 2.4 * big), at + Vector2(0, 2.5 * big), b + Vector2(1.2, 2.4 * big), b + deep + Vector2(1.2, 2.4 * big)], 0.7, INK)
			_line([a + Vector2(-1.6, 0), at, b + Vector2(1.2, 0), b + deep + Vector2(1.2, 0)], 0.5, INK)
		_mesh(16, 6, func(u: float, t: float) -> Vector2: return a.lerp(b, u) + Vector2(0, -tall * (1.0 - t)), func(u: float, t: float, _p: Vector2) -> Color: return Color("f0dfb2").lerp(Color("8f7450"), clampf(smoothstep(0.5, 0.0, t) * 0.75 + _n.get_noise_2d(u * 60.0, t * 20.0) * 0.3, 0, 1)))
		_mesh(6, 6, func(u: float, t: float) -> Vector2: return b.lerp(b + deep, u) + Vector2(0, -tall * (1.0 - t)), func(_u: float, t: float, _p: Vector2) -> Color: return Color("cdb383").lerp(Color("7d6343"), smoothstep(0.7, 0.0, t)))
		var red := Color("b04327")
		for i in 5:
			var post := a.lerp(b, i / 4.0)
			_strip([post, post + Vector2(0.1, -tall)], [1.15 * big, 1.0 * big], red.darkened(_luck.randf_range(0, 0.2)))
			_line([post + Vector2(0.55 * big, 0), post + Vector2(0.55 * big, -tall)], 0.4, INK)
		_strip([b + deep, b + deep + Vector2(0, -tall)], [0.9 * big, 0.9 * big], red.darkened(0.2))
		for i in 4:  # lattice, a doorway left open
			if level == 0 and i == 1:
				_strip([a.lerp(b, 0.375) + Vector2(0, -0.2), a.lerp(b, 0.375) + Vector2(0, -tall * 0.72)], [4.4 * big, 4.4 * big], Color("6e5438"))
				continue
			for k in 4:
				var x := a.lerp(b, (i + 0.2 + k * 0.2) / 4.0)
				_line([x + Vector2(0, -tall * 0.3), x + Vector2(0, -tall * 0.86)], 0.36, INK)
			for k: float in [0.32, 0.58, 0.84]:
				_line([a.lerp(b, (i + 0.12) / 4.0) + Vector2(0, -tall * k), a.lerp(b, (i + 0.88) / 4.0) + Vector2(0, -tall * k)], 0.32, INK)
			_strip([a.lerp(b, (i + 0.08) / 4.0) + Vector2(0, -tall * 0.15), a.lerp(b, (i + 0.92) / 4.0) + Vector2(0, -tall * 0.15)], [1.8 * big, 1.8 * big], red.lerp(EARTH, 0.35))
		var over := Vector2(2.8, 0) * big
		_roof(a - over + Vector2(0, -tall + 0.8 * big), b + over * 0.8 + Vector2(0, -tall + 0.8 * big), deep + Vector2(1.6, -0.8) * big, (7.4 - level * 0.6) * big)


func _water(area: Rect2, count: int) -> void:
	for i in count:
		var at := area.position + Vector2(_luck.randf(), pow(_luck.randf(), 0.8)) * area.size
		var line := [at]
		for bend in _luck.randi_range(2, 6):
			line.append(line[-1] + Vector2(_luck.randf_range(1.2, 5.5), _luck.randf_range(-0.9, 0.9)))
		_line(line, _luck.randf_range(0.18, 0.5), Color(Color("9a865c"), _luck.randf_range(0.5, 1.0)))
	for i in 9:
		var at := area.position + Vector2(_luck.randf(), _luck.randf()) * area.size
		_strip([at, at + Vector2(18, -1), at + Vector2(40, 0.5)], [0.3, 4.0, 0.3], Color("8fae9f", 0.22))


func _geese(at: Vector2, count: int, big: float) -> void:
	for i in count:
		var bird := at + Vector2(i * 7.5, absf(i - count / 2) * 3.2 + _luck.randf_range(-1, 1)) * big
		var s := big * _luck.randf_range(0.8, 1.1)
		_line([bird + Vector2(-4, -1.2) * s, bird + Vector2(-1.8, -2.2) * s, bird], 1.0 * big, INK)
		_line([bird, bird + Vector2(1.6, -2.5) * s, bird + Vector2(3.8, -1.7) * s], 1.0 * big, INK)
		_line([bird + Vector2(-1.4, 0.5) * s, bird, bird + Vector2(2.0, 0.1) * s], 0.9 * big, INK)


func _boat(at: Vector2, big: float) -> void:
	_strip([at + Vector2(-13, 3.0) * big, at + Vector2(0, 3.8) * big, at + Vector2(13, 3.0) * big], [0.3, 3.0 * big, 0.3], Color("7f8f7a", 0.4))
	var hull := [at + Vector2(-11, -2.0) * big, at + Vector2(-5, 0.7) * big, at + Vector2(4, 0.9) * big, at + Vector2(11.5, -2.8) * big]
	_strip(hull, [0.4, 2.8 * big, 3.0 * big, 0.5], Color("8a6238"))
	_line(_moved(hull, Vector2(0, 1.2) * big), 0.9 * big, INK)
	_line(_moved(hull, Vector2(0, -1.1) * big), 0.6 * big, INK)
	var hut := _flow([at + Vector2(-5, -0.4) * big, at + Vector2(-4.4, -4.6) * big, at + Vector2(0.4, -5.6) * big, at + Vector2(3.6, -4.2) * big, at + Vector2(4, -0.4) * big], false, 6)
	_poly(hut, Color("bf9c5a"))
	_line(Array(hut).filter(func(_p: Vector2) -> bool: return true), 0.8 * big, INK)
	for k in 5:
		_line([at + Vector2(-3.6 + k * 1.7, -0.8) * big, at + Vector2(-3.2 + k * 1.6, -3.0) * big, at + Vector2(-2.8 + k * 1.5, -4.6) * big], 0.35 * big, INK)
	_strip([at + Vector2(7.6, -0.6) * big, at + Vector2(7.2, -4) * big, at + Vector2(6.6, -7) * big], [3.0 * big, 2.6 * big, 1.6 * big], Color("a8412b"))
	_line([at + Vector2(8.6, -1.0) * big, at + Vector2(8.4, -4) * big, at + Vector2(7.2, -7) * big], 0.6 * big, INK)
	_dot(at + Vector2(6.6, -8.0) * big, 1.15 * big, Color("d9a77c") if steady else Color("ecd3a6"))
	_poly(_flow([at + Vector2(3.6, -8.2) * big, at + Vector2(6.5, -10.8) * big, at + Vector2(9.6, -8.3) * big, at + Vector2(6.6, -8.7) * big], true, 5), Color("a98548"))
	_line([at + Vector2(3.6, -8.2) * big, at + Vector2(6.5, -10.8) * big, at + Vector2(9.6, -8.3) * big], 0.7 * big, INK)
	_line([at + Vector2(9.0, -11) * big, at + Vector2(10.6, -4) * big, at + Vector2(13, 4) * big], 0.7 * big, INK)


## The garden terrace: paving, a loose balustrade, and a wall of crackled stone.
func _terrace() -> void:
	_settle(Vector2(38, 213))
	var a := Vector2(38, 213)
	var b := Vector2(128, 207)
	var c := Vector2(136, 226)
	var d := Vector2(32, 231)
	_mesh(20, 8, func(u: float, t: float) -> Vector2: return a.lerp(b, u).lerp(d.lerp(c, u), t), func(u: float, t: float, at: Vector2) -> Color: return Color("e6d3a0").lerp(Color("c6ab74"), clampf(0.4 + _n.get_noise_2d(at.x * 3.0, at.y * 5.0), 0, 1)))
	for i in range(1, 6):
		_line([a.lerp(d, i / 6.0), a.lerp(d, i / 6.0).lerp(b.lerp(c, i / 6.0), 0.5), b.lerp(c, i / 6.0)], 0.24, Color("8a7550"))
	for i in range(1, 14):
		_line([a.lerp(b, i / 14.0), d.lerp(c, i / 14.0)], 0.2, Color("8a7550"))
	var foot := Vector2(1.0, 13.0)
	_mesh(30, 6, func(u: float, t: float) -> Vector2: return d.lerp(c, u) + foot * t, func(u: float, t: float, at: Vector2) -> Color: return Color("cf9350").lerp(Color("9a5f33"), clampf(0.35 + t * 0.3 + _n.get_noise_2d(at.x * 6.0, at.y * 6.0) * 1.2, 0, 1)))
	for row in 3:  # rough stones, each outlined by itself
		var x := -_luck.randf() * 0.04
		while x < 1.0:
			var wide := _luck.randf_range(0.035, 0.085)
			var corners := []
			for spot: Vector2 in [Vector2(0.08, 0.2), Vector2(0.5, 0.05), Vector2(0.95, 0.15), Vector2(1.0, 0.6), Vector2(0.85, 0.95), Vector2(0.4, 0.98), Vector2(0.02, 0.8)]:
				var u := clampf(x + wide * (spot.x + _luck.randf_range(-0.07, 0.07)), 0.002, 0.998)
				corners.append(d.lerp(c, u) + foot * (row + 0.04 + 0.92 * clampf(spot.y + _luck.randf_range(-0.08, 0.08), 0, 1)) / 3.0)
			if x + wide > 0.02 and not (steady and x + wide / 2 > 0.985):
				_oval(d.lerp(c, clampf(x + wide / 2, 0, 1)) + foot * (row + 0.5) / 3.0, Vector2(minf(wide * 48, 104.0 * minf(x + wide / 2, 1.0 - x - wide / 2)) if steady else wide * 48, 1.9), 0.0, Color("d69c5a").lerp(Color("a3683a"), _luck.randf()))
				corners.append(corners[0])
				corners.append(corners[1])
				_line(corners, 0.5, INK)
			x += wide
	_line([a, d, d + foot], 0.7, INK)
	_line([d + foot, d.lerp(c, 0.5) + foot, c + foot], 0.9, INK)
	for rail: float in [-6.4, -4.0, -0.6]:
		var line := [d + Vector2(0, rail), d.lerp(c, 0.5) + Vector2(0, rail + 0.2), c + Vector2(0, rail)]
		_strip(line, [1.3, 1.3, 1.3], Color("f3e7c2"))
		_line(_moved(line, Vector2(0, 0.6)), 0.45, INK)
		_line(_moved(line, Vector2(0, -0.6)), 0.32, INK)
	for i in 14:
		var post := d.lerp(c, i / 13.0)
		_strip([post + Vector2(0, 0.6), post + Vector2(0.1, -8.0)], [1.7, 1.5], Color("f3e7c2"))
		_line([post + Vector2(-0.8, 0.6), post + Vector2(-0.7, -8.0)], 0.45, INK)
		_line([post + Vector2(0.9, 0.6), post + Vector2(0.8, -8.0)], 0.6, INK)
		_dot(post + Vector2(0.05, -8.8), 1.0, Color("e6d5a6"))
		_line([post + Vector2(-0.9, -8.6), post + Vector2(0, -9.9), post + Vector2(1.0, -8.6)], 0.5, INK)


func _old_pine() -> void:
	var bark := Color("b06a3f")
	var trunk := [Vector2(192, 262), Vector2(174, 243), Vector2(161, 238), Vector2(151, 223), Vector2(137, 217), Vector2(125, 205)]
	var limbs := [[Vector2(161, 238), Vector2(148, 241), Vector2(132, 238)], [Vector2(151, 223), Vector2(157, 211), Vector2(170, 204)], [Vector2(171, 241), Vector2(179, 227), Vector2(188, 220)]]
	for limb: Array in limbs:
		_strip(limb, [3.6, 2.4, 0.7], bark)
		_line(_moved(limb, Vector2(0, 1.2)), 0.9, INK)
		_line(_moved(limb, Vector2(0, -1.0)), 0.7, INK)
	_strip(trunk, [10.0, 7.4, 5.6, 4.6, 3.2, 1.0], bark)
	_strip(_moved(trunk, Vector2(1.2, 1.6)), [5, 3.4, 2.4, 2.0, 1.2, 0.3], Color("6e3d22", 0.6))
	_line(_moved(trunk, Vector2(2.4, 3.0)), 1.3, INK)
	_line(_moved(trunk, Vector2(-1.8, -2.4)), 1.1, INK)
	var line := _flow(trunk)
	for i in 46:  # scales of bark
		var t := _luck.randf_range(0.02, 0.8)
		var at := line[int(t * (line.size() - 1))] + Vector2(_luck.randf_range(-1, 1), _luck.randf_range(-1, 1)) * 2.6 * (1.0 - t)
		var r := _luck.randf_range(0.6, 1.3)
		_line([at + Vector2(-r, 0), at + Vector2(0, -r * 0.7), at + Vector2(r, 0), at + Vector2(0, r * 0.7)], 0.4, INK)
	for tuft: Vector3 in [Vector3(124, 204, 10), Vector3(136, 210, 9), Vector3(113, 210, 8), Vector3(146, 215, 8), Vector3(168, 203, 10), Vector3(156, 208, 7.5), Vector3(180, 209, 8.5), Vector3(132, 238, 9), Vector3(146, 238, 8), Vector3(120, 242, 7.5), Vector3(185, 219, 9), Vector3(173, 227, 7), Vector3(160, 232, 6.5)]:
		_needles(Vector2(tuft.x, tuft.y), tuft.z)
