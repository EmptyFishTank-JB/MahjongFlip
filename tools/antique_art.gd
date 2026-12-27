extends "res://tools/carved_art.gd"
## The "Antique bone" faces: thin black engraving, like sets of a century ago.

const BLACK := Color("1b1a1c")


func _draw() -> void:
	seed(kind * 7 + 3)
	draw_rect(Rect2(-SIZE / 2.0, SIZE), IVORY)
	if kind < 9:
		_coins()
	elif kind == 9:
		draw_set_transform(Vector2(0, 1), 0.0, Vector2(0.93, 0.93))  # clear of the rounded edge
		_sparrow()
		draw_set_transform(Vector2.ZERO)
	elif kind < 18:
		for stalk: Array in STALKS[kind - 9]:
			_stick(Vector2(stalk[0], stalk[1]), stalk[2], stalk[4])
	elif kind < 27:
		_glyph(NUMERALS[kind - 18], Vector2(5, -23), 50, BLACK, 0)
		_glyph("萬", Vector2(0, 29), 60, BLACK, 0)
	elif kind < 31:
		_glyph(WINDS[kind - 27], Vector2(3, 12), 76, BLACK, 0)
	elif kind == 31:
		_glyph("中", Vector2(3, 10), 82, BLACK, 0)
	elif kind == 32:
		_glyph("發", Vector2(2, 13), 76, BLACK, 0)
	elif kind == 33:
		_frame()
	elif kind < 38:
		_glyph(FLOWERS[kind - 34], Vector2(-25, -41), roundi(FLOWER_NAME / fit), BLACK, 0)
		[_plum, _orchid, _chrysanthemum, _bamboo][kind - 34].call()
	else:
		[_spring, _summer, _autumn, _winter][kind - 38].call()
	_put()
	if kind < 27:
		_mark(str(kind % 9 + 1), false, BLACK)
	elif kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, BLACK)
	elif kind < 34:
		_mark(DRAGON_LABELS[kind - 31], false, BLACK)
	elif kind < 38:
		_mark(str(kind - 33), true, BLACK)
	else:
		_mark(str(kind - 37), false, BLACK)
		_mark(SEASON_LABELS[kind - 38], true, BLACK)


func _coins() -> void:
	if kind == 0:
		var c := Vector2(0, 13)
		_ring(c, 38, 3.4, BLACK)
		_ring(c, 33, 1.2, BLACK)
		_ring(c, 15, 1.7, BLACK)
		for i in 12:
			var way := Vector2.from_angle(TAU * i / 12.0 + 0.13)
			_cut(PackedVector2Array([c + way * 16, c + way * 25, c + way * 33]), 1.3, BLACK)
			var next := Vector2.from_angle(TAU * (i + 1) / 12.0 + 0.13)
			var middle := Vector2.from_angle(TAU * (i + 0.5) / 12.0 + 0.13)
			_cut(PackedVector2Array([c + way * 32, c + middle * 28.5, c + next * 32]), 1.7, BLACK)
		for i in 6:
			var way := Vector2.from_angle(TAU * i / 6.0)
			_cut(PackedVector2Array([c + way.rotated(-0.35) * 13.5, c + way * 9, c + way.rotated(0.35) * 13.5]), 1.9, BLACK)
		draw_circle(c, 2.3, BLACK)
		return
	for dot: Array in DOTS[kind]:
		var c := Vector2(dot[0], dot[1])
		var r: float = dot[2]
		var heavy := kind == 1
		_ring(c, r * 0.93, r * (0.16 if heavy else 0.12), BLACK)
		_ring(c, r * 0.63, r * (0.17 if heavy else 0.085), BLACK)
		if heavy:
			_ring(c, r * 0.36, r * 0.15, BLACK)
		draw_circle(c, r * 0.17, BLACK)


## A length of bamboo in outline, with a joint and a few scratches of shade.
func _stick(center: Vector2, tall: float, lean: float) -> void:
	var line := func(points: Array, wide: float) -> void:
		var moved := PackedVector2Array()
		for p: Vector2 in points:
			moved.append(center + p.rotated(lean))
		_cut(moved, wide, BLACK, false, 0.6)
	var h := tall / 2.0
	for side: float in [-1.0, 1.0]:
		for half: float in [-1.0, 1.0]:
			line.call([Vector2(side * 5.4, half * 1.6), Vector2(side * 3.7, half * h * 0.3), Vector2(side * 3.7, half * h * 0.72), Vector2(side * 5.4, half * h)], 1.7)
	for y: float in [-h, 0.0, h]:
		line.call([Vector2(-5.8, y), Vector2(0, y + 0.5), Vector2(5.8, y)], 2.6)
	for half: float in [-1.0, 1.0]:
		line.call([Vector2(1.2, half * h * 0.26), Vector2(1.4, half * h * 0.74)], 1.2)


func _frame() -> void:
	for inset: Array in [[0.0, 3.2], [6.5, 1.5]]:
		var r := Rect2(-25, -30, 60, 84).grow(-inset[0])
		var p := r.position
		var e := r.end
		for side: Array in [[p, Vector2(e.x, p.y)], [Vector2(e.x, p.y), e], [e, Vector2(p.x, e.y)], [Vector2(p.x, e.y), p]]:
			_cut(PackedVector2Array([side[0], side[0].lerp(side[1], 0.5), side[1]]), inset[1], BLACK, false, 0.9)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			_put(Vector2(5, 12) + Vector2(x * 23.5, y * 35.5), 1.0, x > 0)
			_cut("0,%f 7,%f 7,%f 3,%f" % [-y * 9, -y * 9, -y * 3, -y * 3], 1.5, BLACK)


func _sparrow() -> void:
	# a branch of bamboo
	_cut("-42,50 -20,47 6,48 42,42", 3.0, BLACK, false, 0.7)
	_cut("-19,43 -18,51", 2.0, BLACK)
	_cut("16,42 17,50", 2.0, BLACK)
	for leaf: String in ["24,45 34,50 44,60 32,56 24,45", "28,44 36,38 46,34 40,42 28,44", "-30,48 -34,54 -42,61 -31,58 -30,48"]:
		_cut(leaf, 1.4, BLACK)
	# legs, then the bird
	_cut("-4,38 -6,46 -10,48", 1.7, BLACK)
	_cut("4,38 3,46 -1,48", 1.7, BLACK)
	_fill("-22,-14 -12,-22 0,-18 8,-4 24,12 42,28 38,34 20,26 10,36 -4,40 -18,32 -24,14 -21,0", BLACK, 0.07)
	_cut("-24,-9 -20,-18 -11,-22 -1,-18 5,-7 16,5 28,15 44,29", 2.3, BLACK)
	_cut("-24,-9 -21,2 -24,14 -19,30 -5,40 9,36 20,26 36,35", 2.3, BLACK)
	_cut("44,29 41,33 36,35", 1.8, BLACK)
	_cut("-24,-11 -34,-6 -23,-4", 2.1, BLACK)
	_cut("-20,-17 -12,-14 -2,-15", 1.5, BLACK)
	_cut("-21,-4 -14,-3 -10,-8 -11,-13", 1.4, BLACK)
	_spot("-17,-10", 1.9, BLACK)
	_cut("-8,-3 -15,5", 3.0, BLACK)
	# wing and tail feathers, speckled breast
	_cut("-4,2 -9,12 -4,23 10,25 28,21", 2.1, BLACK)
	for feather: String in ["-3,8 6,12 18,12", "-4,13 6,17 21,16", "-2,19 8,21 24,19", "26,18 34,25 40,31", "22,22 30,28 37,33"]:
		_cut(feather, 1.4, BLACK)
	for tick: String in ["-18,8 -17,11", "-14,14 -13,17", "-19,18 -18,21", "-13,24 -11,26", "-7,30 -5,32", "-16,27 -14,29", "1,32 4,33"]:
		_cut(tick, 1.4, BLACK)


func _blossom(center: Vector2, r: float, petals := 5) -> void:
	for i in petals:
		var way := Vector2.from_angle(TAU * i / petals - PI / 2 + 0.2)
		var side := way.orthogonal()
		var petal := PackedVector2Array([center + way * r * 0.25, center + (way * 0.65 + side * 0.42) * r, center + way * r * 1.02, center + (way * 0.65 - side * 0.42) * r])
		_fill(petal, BLACK, 0.05)
		_cut(petal, r * 0.13, BLACK, true)
		_cut(PackedVector2Array([center, center + way * r * 0.5]), r * 0.09, BLACK)
		draw_circle(center + way * r * 0.52, r * 0.07, BLACK)
	draw_circle(center, r * 0.13, BLACK)


func _plum() -> void:
	_cut("-42,58 -26,42 -8,34 8,16 20,-4 38,-22", 4.4, BLACK, false, 0.5)
	_cut("-26,42 -30,22 -24,4 -27,-10", 2.8, BLACK)
	_cut("-4,31 14,40 38,38", 2.6, BLACK)
	_cut("8,16 24,14 38,4", 2.0, BLACK)
	for mark: String in ["-34,49 -31,49", "-16,37 -13,39", "0,25 3,27", "13,9 16,10"]:
		_cut(mark, 1.6, IVORY)
	for spot: Vector3 in [Vector3(4, 12, 15), Vector3(-27, 12, 10), Vector3(28, -10, 10), Vector3(18, 45, 9.5)]:
		_blossom(Vector2(spot.x, spot.y), spot.z)
	for bud: Vector2 in [Vector2(-27, -13), Vector2(40, 37), Vector2(40, 2), Vector2(-39, 30)]:
		_ring(bud, 3.0, 1.6, BLACK)
	_cut("-28,32 -39,30", 1.7, BLACK)


func _orchid() -> void:
	for blade: String in ["-4,59 -12,30 -30,12 -43,22", "0,59 2,26 20,4 43,14", "-6,59 -20,38 -34,36 -44,50", "4,59 16,38 32,34 44,48", "-1,59 -8,26 -16,4 -14,-18", "2,59 10,40 24,20 30,24"]:
		_cut(blade, 3.0, BLACK, false, 0.1)
	_cut("0,58 4,34 6,14 4,-6", 1.6, BLACK)
	for at: Vector3 in [Vector3(4, -8, 17), Vector3(24, -2, 0)]:
		if at.z == 0.0:
			continue
		for tip: Vector2 in [Vector2(0, -19), Vector2(-17, -9), Vector2(17, -8), Vector2(-10, 11), Vector2(11, 11)]:
			var c := Vector2(at.x, at.y)
			var side := tip.orthogonal() * 0.24
			var petal := PackedVector2Array([c, c + tip * 0.5 + side, c + tip, c + tip * 0.5 - side])
			_fill(petal, BLACK, 0.05)
			_cut(petal, 1.7, BLACK, true)
			_cut(PackedVector2Array([c + tip * 0.2, c + tip * 0.75]), 1.0, BLACK)
		draw_circle(Vector2(at.x, at.y), 2.6, BLACK)


func _chrysanthemum() -> void:
	_cut("4,22 2,42 -4,60", 2.8, BLACK)
	for leaf: String in ["1,46 -10,36 -24,38 -36,46 -24,50 -14,54 1,46", "2,40 14,34 26,38 40,34 34,46 18,50 2,40"]:
		_fill(leaf, BLACK, 0.12)
		_cut(leaf, 1.7, BLACK)
	_cut("0,46 -16,44 -30,46", 1.1, BLACK)
	_cut("4,41 20,42 34,38", 1.1, BLACK)
	var c := Vector2(4, 4)
	for layer: Array in [[16, 29.0, 0.115], [12, 21.0, 0.15], [8, 12.5, 0.2]]:
		for i in layer[0]:
			var way := Vector2.from_angle(TAU * i / layer[0] + layer[1])
			var side: Vector2 = way.orthogonal() * layer[1] * layer[2]
			var petal := PackedVector2Array([c, c + way * layer[1] * 0.6 + side, c + way * layer[1], c + way * layer[1] * 0.6 - side])
			_fill(petal, BLACK, 0.03)
			_cut(petal, 1.25, BLACK, true)
	_ring(c, 3.6, 1.6, BLACK)
	draw_circle(c, 1.5, BLACK)


func _bamboo() -> void:
	for stalk: Array in [[-12.0, -14.0, 5.0], [14.0, -30.0, 4.2]]:
		var x: float = stalk[0]
		var w: float = stalk[2]
		var y := 60.0
		while y > stalk[1] + 8:
			var top := maxf(y - 21, stalk[1])
			for side: float in [-1.0, 1.0]:
				_cut(PackedVector2Array([Vector2(x + side * w, y), Vector2(x + side * w * 0.8, (y + top) / 2), Vector2(x + side * w, top)]), 1.8, BLACK, false, 0.8)
			_cut(PackedVector2Array([Vector2(x - w * 1.2, top), Vector2(x, top + 1), Vector2(x + w * 1.2, top)]), 2.6, BLACK)
			y = top - 0.5
	for leaf: Array in [[-16, 18, -40, 32], [-16, 18, -42, 16], [-16, 18, -34, 44], [18, -10, 42, -4], [18, -10, 40, 10], [18, -10, 30, 20], [18, 32, 43, 28], [18, 32, 40, 44], [-14, -14, -34, -8], [-14, -14, -30, 4]]:
		_leaf(Vector2(leaf[0], leaf[1]), Vector2(leaf[2], leaf[3]), 3.3, BLACK)


func _hills() -> void:
	_cut("-44,20 -30,4 -20,12 -6,-4 8,14 18,8 30,18 44,16", 1.7, BLACK)
	for shade: String in ["-30,6 -28,14", "-6,-1 -3,9", "-4,2 1,12", "-32,8 -34,14"]:
		_cut(shade, 1.1, BLACK)


## In flight, seen from the side: swept wings and a long forked tail.
func _swallow(center: Vector2, size: float, turn: float, flip := false) -> void:
	_put()
	for part: Array in [
		["-15,-1 -11,-4 -4,-4 6,0 12,3 4,4 -6,4 -12,2", 0.0],
		["-6,-3 -2,-13 8,-22 20,-26 12,-17 6,-8 3,-1", 0.0],
		["-6,2 -7,10 -3,19 5,26 3,17 3,9 2,3", 0.0],
	]:
		var shape := PackedVector2Array()
		for at in _smooth(_at(part[0]), true).slice(0, -1):
			shape.append(center + (at * Vector2(-size if flip else size, size)).rotated(turn))
		draw_colored_polygon(shape, BLACK)
	for tail: String in ["8,1 18,0 29,-5", "8,3 18,7 27,13"]:
		var line := PackedVector2Array()
		for at in _at(tail):
			line.append(center + (at * Vector2(-size if flip else size, size)).rotated(turn))
		_cut(line, 2.6 * size, BLACK, false, 0.15)
	var beak := PackedVector2Array()
	for at in _at("-14,-1 -19,0"):
		beak.append(center + (at * Vector2(-size if flip else size, size)).rotated(turn))
	_cut(beak, 1.6 * size, BLACK, false, 0.3)
	draw_circle(center + (Vector2(-10.5, -1.2) * Vector2(-size if flip else size, size)).rotated(turn), 0.9 * size, IVORY)


func _spring() -> void:
	# swallows and a willow
	_cut("42,-24 30,-20 20,-24 6,-20", 3.2, BLACK)
	for branch: String in ["36,-22 40,4 34,30 38,54", "28,-21 28,6 22,28 26,46", "18,-23 14,-4 16,14", "8,-20 2,-8 3,2"]:
		_cut(branch, 1.3, BLACK)
	for spot: Array in [[39, -4], [39, 8], [36, 20], [35, 32], [37, 44], [28, -4], [27, 10], [24, 22], [23, 34], [15, -8], [15, 4], [3, -8]]:
		for side: float in [-1.0, 1.0]:
			_leaf(Vector2(spot[0], spot[1]), Vector2(spot[0] + side * 6, spot[1] + 8), 1.3, BLACK)
	_swallow(Vector2(-20, 4), 0.86, 0.25)
	_swallow(Vector2(-10, 40), 0.66, -0.2, true)
	_cut("-42,58 -26,55 -10,58 8,55 20,58", 1.3, BLACK)


func _summer() -> void:
	# a lotus, its leaf and the pond
	_cut("4,8 2,30 6,50", 2.4, BLACK)
	for petal: String in ["4,10 -20,4 -31,-10 -16,-10 0,2", "6,10 28,4 39,-10 24,-10 10,2", "4,10 -13,-4 -16,-22 -4,-14 4,0", "6,10 21,-4 24,-22 12,-14 6,0", "5,11 -3,-6 5,-28 13,-6"]:
		_fill(petal, BLACK, 0.05)
		_cut(petal, 1.8, BLACK, true)
	for vein: String in ["5,-18 5,2", "-11,-12 -3,2", "20,-12 13,2"]:
		_cut(vein, 1.0, BLACK)
	_fill("-42,38 -30,28 -12,28 -2,38 -12,46 -30,46", BLACK, 0.12)
	_cut("-42,38 -30,28 -12,28 -2,38 -12,46 -30,46", 2.0, BLACK, true)
	for vein: String in ["-22,37 -36,36", "-22,37 -28,31", "-22,37 -13,31", "-22,37 -8,38", "-22,37 -16,44", "-22,37 -29,44"]:
		_cut(vein, 1.1, BLACK)
	for wave: String in ["12,46 22,43 32,46 42,43", "-40,54 -28,51 -14,54 -2,52", "10,56 22,53 34,56 42,54"]:
		_cut(wave, 1.5, BLACK)


func _autumn() -> void:
	# wild geese under a full moon
	_ring(Vector2(14, 0), 17, 2.0, BLACK)
	_cut("-6,6 6,4 18,7 34,4", 1.4, BLACK)
	_cut("2,11 14,9 26,12", 1.2, BLACK)
	for goose: Vector3 in [Vector3(-26, -8, 1.0), Vector3(-34, 6, 0.8), Vector3(-14, -20, 0.8), Vector3(-38, 19, 0.65)]:
		_put(Vector2(goose.x, goose.y), goose.z)
		_cut("-9,-3 -4,-5 0,0 5,-6 10,-5", 2.6, BLACK, false, 0.2)
		_cut("-3,3 0,0 4,1", 2.4, BLACK)
	_put()
	_cut("-44,44 -28,32 -14,40 4,26 22,40 44,32", 2.0, BLACK)
	for shade: String in ["4,28 8,38", "7,30 13,39", "-28,34 -25,41", "-24,36 -20,42", "36,36 40,41"]:
		_cut(shade, 1.2, BLACK)
	for reed: String in ["-38,61 -37,48 -40,36", "-32,61 -32,50 -28,39", "-27,61 -25,53 -20,46", "32,61 32,48 28,38", "38,61 38,50 41,40"]:
		_cut(reed, 1.6, BLACK, false, 0.5)
		var top := _at(reed)[2]
		var way := (top - _at(reed)[1]).normalized()
		_leaf(top - way * 1.0, top + way * 9.0, 1.9, BLACK)
	_cut("-16,52 0,50 16,53", 1.3, BLACK)
	_cut("-12,59 4,57 18,60", 1.3, BLACK)


func _winter() -> void:
	# a pine in the snow, with a little house
	_cut("26,58 22,40 28,22 18,4 22,-16", 4.4, BLACK, false, 0.5)
	_cut("24,30 8,24 -4,26", 2.4, BLACK)
	_cut("20,6 36,0 42,-6", 2.2, BLACK)
	for tuft: Vector3 in [Vector3(20, -14, 14), Vector3(36, 0, 10), Vector3(4, 22, 12), Vector3(38, 26, 9)]:
		var c := Vector2(tuft.x, tuft.y)
		for i in 11:
			_cut(PackedVector2Array([c, c + Vector2.from_angle(-PI - 0.15 + i * (PI + 0.3) / 10.0) * tuft.z]), 1.4, BLACK, false, 0.4)
		_cut(PackedVector2Array([c + Vector2(-tuft.z, 1.5), c + Vector2(0, 3), c + Vector2(tuft.z, 1.5)]), 1.7, BLACK)
	_cut("-42,40 -26,28 -8,40", 3.0, BLACK)
	_cut("-36,39 -36,54", 1.7, BLACK)
	_cut("-14,39 -14,54", 1.7, BLACK)
	_cut("-28,54 -28,45 -22,45 -22,54", 1.4, BLACK)
	_cut("-44,56 -24,54 0,57 22,58 44,56", 2.0, BLACK)
	for flake: Vector2 in [Vector2(-34, 12), Vector2(-16, 4), Vector2(-30, -8), Vector2(-6, -10), Vector2(-20, 18), Vector2(-40, 0), Vector2(6, 42), Vector2(-4, -24)]:
		for i in 3:
			var way := Vector2.from_angle(PI * i / 3.0) * 2.7
			_cut(PackedVector2Array([flake - way, flake + way]), 1.0, BLACK)
