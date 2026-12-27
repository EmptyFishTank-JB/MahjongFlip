extends "painted_faces.gd"
## What the painted mats have besides the pictures on the tile backs: writing and
## stamps beside the landscape, and a misty garden behind the ladies. Drawn 200 x 246.

var part := "writing"


func _draw() -> void:
	steady = true
	_luck.seed = 40 + part.length()
	match part:
		"writing": _writing()
		"branch": _plum_branch()
		"petals": _petals()
		"garden": _garden()


func _writing() -> void:
	for i in 8:
		draw_set_transform(Vector2(27.0 - (i / 4) * 12.5 + _luck.randf_range(-0.5, 0.5), 18.0 + (i % 4) * 11.5), _luck.randf_range(-0.05, 0.05), Vector2.ONE * 0.2)
		if ink_layer:
			var wide := _font.get_string_size("春夏秋冬梅蘭菊竹"[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x
			draw_string(_font, Vector2(-wide / 2, 19), "春夏秋冬梅蘭菊竹"[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("33261c"), 3, 0, 0, 9.0)
	draw_set_transform(Vector2(14.6, 66), -0.04, Vector2.ONE * 0.25)
	_seal("發", 40.0, 31)
	draw_set_transform(Vector2.ZERO)


## A plum branch reaching in from the top edge.
func _plum_branch() -> void:
	var bough := [Vector2(104, -4), Vector2(98, 9), Vector2(103, 20), Vector2(97, 33), Vector2(101, 44)]
	var twigs := [[Vector2(98, 9), Vector2(88, 15), Vector2(82, 13)], [Vector2(103, 20), Vector2(112, 25), Vector2(116, 34)], [Vector2(97, 33), Vector2(90, 39), Vector2(88, 48)], [Vector2(100, 12), Vector2(110, 9), Vector2(117, 11)]]
	for twig: Array in twigs:
		_strip(twig, [2.2, 1.5, 0.4], Color("76543f"))
		_line(_moved(twig, Vector2(0.3, 0.5)), 0.9)
	_strip(bough, [5.0, 3.8, 3.0, 2.0, 0.6], Color("76543f"))
	_line(_moved(bough, Vector2(1.2, 0)), 1.2)
	_line(_moved(bough, Vector2(-1.2, 0)), 0.8)
	for line: Array in twigs + [bough]:
		var path := _flow(line)
		for i in range(5, path.size(), 6):
			var at: Vector2 = path[i] + Vector2(_luck.randf_range(-3, 3), _luck.randf_range(-3, 2))
			if _luck.randf() < 0.65:
				_flower(at, _luck.randf_range(2.6, 4.6), _luck.randf() * TAU, Color("f3a0b4"), Color("b3123f"))
			else:
				_oval(at, Vector2(1.0, 1.3), _luck.randf() * TAU, Color("d9567a"))


## Orchids and chrysanthemums growing by a stone, for the open middle of the sideways mat.
func _garden() -> void:
	var stone := [Vector2(-17, 12), Vector2(-15, -3), Vector2(-7, -13), Vector2(3, -10), Vector2(12, -3), Vector2(16, 12), Vector2(0, 15)]
	_wash(stone, Color("a9c2be"), Color("5f8890"))
	_line(stone.slice(0, 6), 1.2)
	for fold: Array in [[Vector2(-7, -13), Vector2(-4, -3), Vector2(-8, 9)], [Vector2(3, -10), Vector2(3, 0), Vector2(7, 11)], [Vector2(-13, 0), Vector2(-11, 6), Vector2(-13, 11)]]:
		_line(fold, 0.9)
	for i in 11:
		var foot := Vector2(-20 + _luck.randf_range(-3, 3), 14)
		var lean := _luck.randf_range(-13, 13)
		var tall := _luck.randf_range(13, 24)
		_strip([foot, foot + Vector2(lean * 0.35, -tall * 0.65), foot + Vector2(lean, -tall * 0.85)], [1.0, 1.7, 0.2], Color("4f8a55").lerp(Color("2f6b4c"), _luck.randf()))
	for spot: Vector3 in [Vector3(-25, -12, 4.2), Vector3(-16, -16, 3.6), Vector3(-31, -4, 3.4)]:
		_strip([Vector2(-20, 13), Vector2(spot.x * 0.6 - 8, 2), Vector2(spot.x, spot.y)], [0.8, 0.6, 0.4], Color("4f8a55"))
		_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("b79be8"), Color("6d3fb0"))
	for spot: Vector3 in [Vector3(22, -7, 6.5), Vector3(30, 1, 5.0), Vector3(17, 3, 4.4)]:
		_strip([Vector2(24, 15), Vector2(23, 6), Vector2(spot.x, spot.y)], [0.9, 0.8, 0.6], Color("4f8a55"))
		_bloom(Vector2(spot.x, spot.y), spot.z)
	for i in 7:
		var at := Vector2(24 + _luck.randf_range(-8, 9), 12 + _luck.randf_range(-4, 2))
		_oval(at, Vector2(3.6, 1.5), _luck.randf_range(-0.8, 0.8), Color("3f7d4e"))


func _petals() -> void:
	for i in 34:
		var at := Vector2(_luck.randf_range(60, 140), _luck.randf_range(30, 215))
		at.x += (_luck.randf() - 0.5) * 60.0
		_oval(at, Vector2(1.5, 0.8) * _luck.randf_range(0.7, 1.3), _luck.randf() * TAU, Color(Color("f3a0b4").lerp(Color("d9567a"), _luck.randf()), 0.85))
