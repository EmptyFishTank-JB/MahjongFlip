extends "silk_landscape.gd"
## The landscape set's misty peaks behind the writing, and its four seasons.
## 95 x 125 with the middle at (0, 0).

var kind := 18
const SNOW := Color("f6f4ee")
const SLATE := Color("7f9db0")


func _draw() -> void:
	_luck.seed = 300 + kind * 13
	_n.seed = kind
	if kind >= 38:
		[_spring, _summer, _autumn, _winter][kind - 38].call()
	elif kind < 33:
		_peaks()


func _peaks() -> void:
	var count := _luck.randi_range(2, 4)
	var spots := []
	for i in count:
		spots.append(-32 + 64.0 * (i + _luck.randf_range(0.15, 0.85)) / count)
	for i in count:  # far ones first, melting into mist
		var x: float = spots[(i * 2 + 1) % count] if count % 2 else spots[i]
		var high: Color = [MALACHITE, AZURITE, MOSS][_luck.randi() % 3]
		_crag(Vector2(x, _luck.randf_range(-14, 22)), minf(_luck.randf_range(11, 20), x + 39), minf(_luck.randf_range(11, 20), 39 - x), _luck.randf_range(50, 57), high.lerp(Color("eef0dc"), 0.45), EARTH.lerp(Color("fbf3dc"), 0.55), _luck.randi_range(2, 4), 0.42, 0.62)
	if _luck.randf() < 0.6:
		_geese(Vector2(_luck.randf_range(-6, 20), _luck.randf_range(-28, -20)), _luck.randi_range(2, 4), 0.8)


## A tree in leaf or blossom: a crooked trunk under loose dabs of colour.
func _tree(foot: Vector2, big: float, colors: Array, bare := false) -> void:
	var lean := _luck.randf_range(-3, 3) * big
	var trunk := [foot, foot + Vector2(lean, -8 * big), foot + Vector2(lean * 0.3, -16 * big)]
	_strip(trunk, [3.0 * big, 2.0 * big, 0.8 * big], Color("7d5a3a"))
	_line(trunk, 0.8, INK)
	for k in 6:
		var from := foot + Vector2(lean * 0.6, -(7 + k * 1.6) * big)
		var side := -1.0 if k % 2 else 1.0
		var twig := [from, from + Vector2(side * _luck.randf_range(3, 6), -_luck.randf_range(2, 4)) * big, from + Vector2(side * _luck.randf_range(6, 11), -_luck.randf_range(4, 9)) * big]
		_line(twig, 0.8 * big, INK)
		if bare:
			_strip(_moved(twig, Vector2(0, -0.8)), [0.6, 1.8, 0.6], SNOW)
	if bare:
		return
	for i in 90:
		var way := Vector2.from_angle(_luck.randf() * TAU) * sqrt(_luck.randf()) * Vector2(11, 7.5) * big
		var tone: Color = colors[_luck.randi() % colors.size()]
		_oval(foot + Vector2(lean * 0.4, -17 * big) + way, Vector2(1.7, 1.1) * big * _luck.randf_range(0.7, 1.3), _luck.randf() * PI, tone.darkened(clampf(way.y * 0.03, 0, 0.25)))
	for i in 14:
		var way := Vector2.from_angle(_luck.randf() * TAU) * _luck.randf_range(0.5, 1.05) * Vector2(11, 7.5) * big
		var at := foot + Vector2(lean * 0.4, -17 * big) + way
		_line([at, at + Vector2(_luck.randf_range(0.6, 1.8), -0.7), at + Vector2(_luck.randf_range(1.4, 3), 0.3)], 0.45, (colors[0] as Color).darkened(0.55))


func _spring() -> void:
	_crag(Vector2(14, -20), 20, 22, 30, MALACHITE.lerp(Color("dcecc0"), 0.25), Color("e6dcae"), 4, 0.7, 0.9)
	_crag(Vector2(-19, -6), 18, 18, 32, Color("a9c47a"), Color("ecdcae"), 3, 0.7, 0.9)
	_water(Rect2(-36, 30, 66, 22), 9)
	_boat(Vector2(14, 36), 1.0)
	_shore(Vector2(-18, 43), 42)
	_tree(Vector2(-27, 43), 0.95, [Color("ee8fae"), Color("f7bccb"), Color("fbdde2"), Color("dd6a90")])
	_tree(Vector2(-8, 44), 0.7, [Color("f7bccb"), Color("f4a5bb"), Color("fdeaea")])
	_geese(Vector2(-16, -20), 3, 0.8)


func _summer() -> void:
	_crag(Vector2(-14, -28), 20, 24, 38, MALACHITE, MOSS, 5)
	_crag(Vector2(20, -8), 18, 18, 38, AZURITE.lerp(MALACHITE, 0.4), MOSS, 4)
	_shore(Vector2(2, 28), 60)
	_hall(Vector2(-2, 27), 0.95, 1)
	_bush(Vector2(-22, 28), 5.5)
	_water(Rect2(-36, 36, 60, 16), 7)
	for pad: Vector3 in [Vector3(-26, 44, 7), Vector3(-10, 49, 8.5), Vector3(8, 43, 6), Vector3(-33, 51, 5)]:  # lotus on the water
		_oval(Vector2(pad.x, pad.y), Vector2(pad.z, pad.z * 0.36), _luck.randf_range(-0.1, 0.1), Color("4f9a6c").lerp(Color("8cba6a"), _luck.randf() * 0.6))
		_line([Vector2(pad.x - pad.z, pad.y), Vector2(pad.x, pad.y + pad.z * 0.36), Vector2(pad.x + pad.z, pad.y)], 0.6, NEEDLE)
	for bloom: Vector2 in [Vector2(-18, 42), Vector2(3, 46)]:
		for k in 5:
			var way := -PI * (0.12 + 0.19 * k)
			_strip([bloom, bloom + Vector2.from_angle(way) * 3.4, bloom + Vector2.from_angle(way) * 6], [0.8, 2.8, 0.3], Color("f29ab2").lerp(Color("fbd7dd"), _luck.randf()))
			_line([bloom, bloom + Vector2.from_angle(way) * 6], 0.4, Color("a83a5a"))


func _autumn() -> void:
	_dot(Vector2(17, -17), 10, Color("fbe7a4"))
	_crag(Vector2(-15, -24), 20, 22, 36, Color("c98a4a"), Color("ecd09a"), 4)
	_crag(Vector2(16, 4), 17, 21, 40, Color("b3643a"), EARTH, 4)
	_geese(Vector2(8, -20), 4, 0.8)
	_shore(Vector2(-6, 44), 60)
	var fire := [Color("d2452a"), Color("e58a2a"), Color("f0b84a"), Color("a8242a")]
	_tree(Vector2(-25, 44), 1.0, fire)
	_tree(Vector2(-5, 46), 0.78, [fire[1], fire[2], Color("e8a03a")])
	_tree(Vector2(13, 43), 0.66, [fire[0], fire[3], fire[1]])


func _winter() -> void:
	_crag(Vector2(8, -28), 24, 24, 38, SNOW, SLATE, 5)
	_crag(Vector2(-22, -8), 15, 19, 40, Color("e4ebf0"), SLATE, 4)
	_shore(Vector2(0, 42), 66)
	for bank: Array in [[Vector2(-36, 45), Vector2(-14, 40), Vector2(8, 43), Vector2(22, 41)]]:
		_strip(bank, [2, 7, 6, 2], SNOW)
	_hall(Vector2(3, 40), 0.9, 1)
	_strip([Vector2(-10, 27.4), Vector2(3, 25), Vector2(17, 25.6)], [2.0, 4.6, 2.0], SNOW)  # snow on the roof
	_line([Vector2(-10, 26.4), Vector2(3, 22.8), Vector2(17, 24.4)], 0.6, SLATE.darkened(0.4))
	_tree(Vector2(-24, 45), 1.05, [], true)
	for k in 34:
		var at := Vector2(_luck.randf_range(-39, 39), _luck.randf_range(-30, 53))
		_dot(at, _luck.randf_range(0.5, 1.3), Color("ffffff") if at.y > -4 else Color("a9bccb"))
