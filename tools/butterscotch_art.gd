extends "res://tools/carved_art.gd"
## The "Butterscotch" faces: people, scenery and dragons cut by hand and painted red,
## green, navy and gold, like the resin sets of the 1930s to 1950s.

const RUBY := Color("bf2a22")
const PINE := Color("12604a")
const NAVY := Color("1f2b66")
const OCHRE := Color("9c7a1c")


func _draw() -> void:
	seed(kind * 5 + 1)
	draw_rect(Rect2(-SIZE / 2.0, SIZE), IVORY)
	if kind < 9:
		_coins()
	elif kind == 9:
		_crane()
	elif kind < 18:
		for stalk: Array in STALKS[kind - 9]:
			_stick(Vector2(stalk[0], stalk[1]), stalk[2], stalk[4], RUBY if stalk[3] == RED else PINE)
	elif kind < 27:
		_glyph(NUMERALS[kind - 18], Vector2(5, -23), 52, NAVY, 1)
		_glyph("萬", Vector2(0, 30), 62, RUBY, 1)
	elif kind < 31:
		_glyph(WINDS[kind - 27], Vector2(3, 12), 77, NAVY, 1)
	elif kind == 31:
		draw_set_transform(Vector2(0, 1), 0.0, Vector2(0.93, 0.93))  # clear of the rounded edge
		_dragon(RUBY)
		draw_set_transform(Vector2.ZERO)
	elif kind == 32:
		draw_set_transform(Vector2(0, 1), 0.0, Vector2(0.93, 0.93))  # clear of the rounded edge
		_dragon(PINE)
		draw_set_transform(Vector2.ZERO)
	elif kind == 33:
		_frame()
	elif kind < 38:
		_scholar(kind - 34)
		_put()
		_glyph(FLOWERS[kind - 34], Vector2(-31, -42), 27, PINE, 1)
	else:
		draw_set_transform(Vector2(0, 1), 0.0, Vector2(0.93, 0.93))  # clear of the rounded edge
		[_spring, _summer, _autumn, _winter][kind - 38].call()
		draw_set_transform(Vector2.ZERO)
	_put()
	if kind < 27:
		_mark(str(kind % 9 + 1), false, RUBY)
	elif kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, RUBY)
	elif kind < 34:
		_mark(DRAGON_LABELS[kind - 31], false, [RUBY, PINE, NAVY][kind - 31])
	elif kind < 38:
		_mark(str(kind - 33), true, RUBY)
	else:
		_mark(str(kind - 37), false, NAVY)
		_mark(SEASON_LABELS[kind - 38], true, RUBY)


# --- Suits ---

func _coins() -> void:
	if kind == 0:
		var c := Vector2(0, 13)
		_ring(c, 37, 4.2, PINE)
		_ring(c, 30.5, 1.8, RUBY)
		for i in 8:
			var way := Vector2.from_angle(TAU * i / 8.0)
			var side := way.orthogonal()
			var petal := PackedVector2Array([c + way * 11, c + way * 19 + side * 6.0, c + way * 28, c + way * 19 - side * 6.0])
			_fill(petal, RUBY if i % 2 == 0 else NAVY, 0.22)
			_cut(petal, 2.0, RUBY if i % 2 == 0 else NAVY, true)
			_cut(PackedVector2Array([c + way * 14, c + way * 22]), 1.6, OCHRE)
		_ring(c, 8.5, 2.4, PINE)
		draw_circle(c, 3.6, RUBY)
		return
	for dot: Array in DOTS[kind]:
		var c := Vector2(dot[0], dot[1])
		var r: float = dot[2]
		var color: Color = {RED: RUBY, GREEN: PINE, BLUE: NAVY}[dot[3]]
		_fill(_circle(c, r * 0.9), color, 0.14)
		_ring(c, r * 0.88, r * 0.22, color)
		for i in 6:
			var way := Vector2.from_angle(TAU * i / 6.0 + 0.3)
			_cut(PackedVector2Array([c + way * r * 0.24, c + way * r * 0.6]), r * 0.17, color, false, 0.4)
		draw_circle(c, r * 0.14, color)


func _stick(center: Vector2, tall: float, lean: float, color: Color) -> void:
	var line := func(points: Array, wide: float, ink: Color) -> void:
		var moved := PackedVector2Array()
		for p: Vector2 in points:
			moved.append(center + p.rotated(lean))
		_cut(moved, wide, ink, false, 0.75)
	var h := tall / 2.0
	for half: float in [-1.0, 1.0]:
		line.call([Vector2(0, half * 1.6), Vector2(0, half * h * 0.5), Vector2(0, half * (h - 1))], 7.0, color)
		line.call([Vector2(-0.4, half * h * 0.24), Vector2(-0.6, half * h * 0.76)], 1.5, IVORY)
	for y: float in [-h, 0.0, h]:
		line.call([Vector2(-5.6, y), Vector2(0, y), Vector2(5.6, y)], 3.4, color)


func _frame() -> void:
	for inset: Array in [[0.0, 4.2, NAVY], [8.0, 2.0, NAVY]]:
		var r := Rect2(-25, -30, 60, 84).grow(-inset[0])
		var p := r.position
		var e := r.end
		for side: Array in [[p, Vector2(e.x, p.y)], [Vector2(e.x, p.y), e], [e, Vector2(p.x, e.y)], [Vector2(p.x, e.y), p]]:
			_cut(PackedVector2Array([side[0], side[0].lerp(side[1], 0.5), side[1]]), inset[1], inset[2], false, 0.9)
	for x: float in [-1.0, 1.0]:  # a small cloud in each corner
		for y: float in [-1.0, 1.0]:
			_put(Vector2(5, 12) + Vector2(x * 22, y * 34), 1.0, x > 0)
			_cut("0,%f 9,%f 10,%f 5,%f 6,%f" % [-y * 8, -y * 7, -y * 2, -y * 1, -y * 4], 1.8, NAVY)


func _crane() -> void:
	# bamboo ground, legs
	_cut("-42,56 -18,53 10,56 42,52", 3.0, PINE, false, 0.6)
	for reed: String in ["-32,56 -35,42 -42,34", "-28,56 -28,44 -23,36", "32,54 34,40 41,32", "28,54 26,44 21,38"]:
		_cut(reed, 2.0, PINE, false, 0.15)
	_cut("-1,34 -4,44 -3,55 -9,56", 1.9, RUBY)
	_cut("6,34 9,43 6,54 1,56", 1.9, RUBY)
	# tail, body, neck
	_fill("-10,14 4,8 22,10 34,22 22,32 4,37 -8,30", NAVY, 0.10)
	for feather: String in ["18,14 32,20 42,32", "18,20 30,27 38,38", "14,26 24,33 30,42"]:
		_cut(feather, 4.0, NAVY, false, 0.25)
	_cut("20,10 4,8 -8,14 -11,24 -4,34 8,36 18,31", 2.4, NAVY)
	_cut("-10,20 -20,10 -16,-4 -8,-14 -13,-25", 5.0, NAVY, false, 0.7)
	_cut("-9,18 -17,9 -13,-4 -5,-14 -10,-24", 1.8, IVORY, false, 0.7)
	_cut("-16,-26 -10,-29 -6,-24 -11,-21 -16,-24", 3.0, NAVY)
	_cut("-17,-25 -27,-22 -36,-17", 2.2, OCHRE, false, 0.5)
	_cut("-15,-31 -10,-34 -6,-30", 4.0, RUBY, false, 0.5)
	_spot("-12,-26", 1.1, IVORY)
	# raised wing
	for feather: Array in [["0,12 10,-10 14,-34", PINE], ["4,12 18,-8 26,-30", NAVY], ["8,13 24,-4 36,-20", PINE], ["11,15 28,2 42,-8", NAVY], ["12,18 28,10 42,6", PINE]]:
		_cut(feather[0], 5.0, feather[1], false, 0.3)
		_cut(feather[0], 1.3, IVORY, false, 0.1)
	_cut("-4,14 4,18 14,18 22,14", 2.0, OCHRE)


# --- The dragon ---

func _dragon(color: Color) -> void:
	var spine := _smooth(_at("-13,-17 4,-28 24,-24 30,-6 12,6 -10,8 -26,20 -20,36 0,34 18,28 34,36 30,52 10,57 -10,52"))
	var count := spine.size()
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	var wide := func(t: float) -> float: return lerpf(4.2, 6.2, smoothstep(0.0, 0.25, t)) * (1.0 - 0.86 * smoothstep(0.55, 1.0, t))
	# legs first, so the body covers where they join
	for leg: String in ["22,-8 34,2 42,-2", "8,2 2,-8 -8,-6", "-20,30 -34,34 -38,42", "10,30 14,42 6,46"]:
		_cut(leg, 4.0, color, false, 0.6)
		var points := _at(leg)
		var foot := points[2]
		var way := (points[2] - points[1]).normalized()
		for turn: float in [-0.8, 0.0, 0.8]:
			_cut(PackedVector2Array([foot, foot + way.rotated(turn) * 3.5, foot + way.rotated(turn * 1.5) * 6.0]), 1.7, color, false, 0.4)
	for i in count:
		var t := i / float(count - 1)
		var side := (spine[mini(i + 1, count - 1)] - spine[maxi(i - 1, 0)]).normalized().orthogonal()
		upper.append(spine[i] + side * wide.call(t))
		lower.append(spine[i] - side * wide.call(t))
	for i in count - 1:
		var tint := PackedColorArray([IVORY.lerp(color, 0.13)])
		draw_primitive(PackedVector2Array([upper[i], upper[i + 1], lower[i + 1], lower[i]]), PackedColorArray([tint[0], tint[0], tint[0], tint[0]]), PackedVector2Array())
	_ribbon(upper, 2.0, color, false, 0.8)
	_ribbon(lower, 2.0, color, false, 0.8)
	var step := 7
	for i in range(8, count - 10, step):  # scales, and spikes along the back
		var side := (spine[i + 1] - spine[i - 1]).normalized().orthogonal()
		var along := (spine[i + 1] - spine[i - 1]).normalized()
		var w: float = wide.call(i / float(count - 1))
		_cut(PackedVector2Array([spine[i] + side * w * 0.8, spine[i] + along * 2.2, spine[i] - side * w * 0.8]), 1.2, color, false, 0.7)
		if i % 2 == 0:
			_cut(PackedVector2Array([upper[i], upper[i] + side * 3.2 + along * 1.6]), 1.7, color, false, 0.5)
	_cut("-10,52 -20,48 -28,54 -34,50", 2.6, color, false, 0.2)
	_cut("-12,53 -20,57 -27,60", 2.0, color, false, 0.2)
	# head
	_fill("-10,-28 -20,-28 -30,-20 -38,-16 -34,-10 -24,-11 -16,-8 -8,-12", color, 0.13)
	_cut("-6,-25 -14,-30 -22,-27 -28,-20 -38,-19 -39,-14 -30,-14", 2.3, color)
	_cut("-30,-14 -22,-15 -17,-13", 1.7, color)
	_cut("-30,-8 -22,-8 -14,-7 -8,-12", 2.2, color)
	_cut("-33,-12 -30,-8", 1.5, color)
	_ring(Vector2(-19, -22), 2.3, 1.4, color)
	_spot("-19.4,-22", 1.0, color)
	_cut("-12,-29 -4,-38 6,-40", 2.4, color, false, 0.25)
	_cut("-9,-26 0,-33 9,-34", 2.0, color, false, 0.25)
	for whisker: String in ["-37,-14 -43,-8 -41,0", "-31,-8 -34,0 -29,6", "-22,-7 -22,1 -17,4", "-14,-7 -12,-1 -7,1"]:
		_cut(whisker, 1.5, color, false, 0.2)
	# the pearl it chases
	_ring(Vector2(-30, 14), 4.6, 1.9, color)
	_cut("-31,12 -29,15", 1.3, color)


# --- Flowers: four scholars, each with a flower ---

func _scholar(which: int) -> void:
	# chair
	_put(Vector2(2, 3), 0.96)
	_fill("-18,20 -24,-2 -18,-18 0,-23 18,-18 24,-2 18,20", RUBY, 0.20)
	_cut("-19,22 -25,0 -20,-17 -8,-23 0,-24 8,-23 20,-17 25,0 19,22", 2.8, RUBY)
	_cut("-15,18 -19,0 -14,-13 -8,-17", 1.4, RUBY)
	_cut("15,18 19,0 14,-13 8,-17", 1.4, RUBY)
	for flip: bool in [false, true]:
		_put(Vector2(2, 3), 0.96, flip)
		_cut("17,15 30,13 37,18 33,25 28,21 31,18", 2.6, RUBY)
		_cut("30,25 31,38 29,48", 2.6, RUBY)
	_put(Vector2(2, 3), 0.96)
	# carpet
	_cut("-40,53 -18,57 0,58 18,57 40,53", 3.4, OCHRE)
	_cut("-36,49 -30,51", 2.0, OCHRE)
	_cut("36,49 30,51", 2.0, OCHRE)
	# robe
	_fill("-7,-9 -17,-4 -24,14 -26,30 -31,51 -14,55 0,53 14,55 31,51 26,30 24,14 17,-4 7,-9", PINE, 0.20)
	_cut("-6,-9 -16,-5 -22,8 -27,22", 2.4, PINE)
	_cut("6,-9 16,-5 22,8 27,22", 2.4, PINE)
	_cut("-22,28 -26,40 -31,51 -15,55 0,53 15,55 31,51 26,40 22,28", 2.6, PINE)
	_cut("-6,-9 -1,2 3,10", 2.0, PINE)
	_cut("7,-9 3,1 -2,9", 2.0, PINE)
	# wide sleeves meeting in the lap
	_fill("-27,22 -16,12 -3,14 -3,25 -14,31", PINE, 0.32)
	_fill("27,22 16,12 3,14 3,25 14,31", PINE, 0.32)
	_cut("-27,22 -20,30 -10,31 -3,25 -3,15 -13,12", 2.1, PINE)
	_cut("27,22 20,30 10,31 3,25 3,15 13,12", 2.1, PINE)
	_cut("-19,20 -11,25", 1.3, PINE)
	_cut("19,20 11,25", 1.3, PINE)
	match which:  # folds, and a pattern of his own
		0:
			for fold: String in ["-13,35 -18,50", "-5,34 -7,51", "5,34 7,51", "13,35 18,50"]:
				_cut(fold, 1.7, PINE)
		1:
			_cut("-24,42 -8,45 8,45 24,42", 2.0, RUBY)
			_cut("0,32 0,52", 2.0, PINE)
			for ring: Vector2 in [Vector2(-13, 37), Vector2(13, 37)]:
				_ring(ring + Vector2(2, 3), 2.8, 1.4, PINE)
		2:
			for row in 3:
				for i in 5 - row % 2:
					var x := (i - (4 - row % 2) / 2.0) * 9.5
					_cut("%f,%f %f,%f %f,%f" % [x - 4, 37 + row * 5.5, x, 40.5 + row * 5.5, x + 4, 37 + row * 5.5], 1.4, PINE)
		3:
			_cut("-9,33 -10,52", 1.8, PINE)
			_cut("9,33 10,52", 1.8, PINE)
			_cut("-5,38 0,43 5,38", 1.7, RUBY)
			_cut("-5,45 0,50 5,45", 1.7, RUBY)
	# head: face, eyes, beard
	_fill("-7.5,-20 -7,-11 0,-6 7,-11 7.5,-20 0,-25", OCHRE, 0.10)
	_cut("-8,-22 -7.5,-12 0,-6 7.5,-12 8,-22", 1.9, PINE)
	_cut("-5,-18 -2,-18.5", 1.5, NAVY)
	_cut("2,-18.5 5,-18", 1.5, NAVY)
	_cut("0,-17 0.8,-13.5 -0.6,-13", 1.1, PINE)
	_cut("-2,-11 2,-11", 1.3, RUBY)
	match which:
		0:
			_cut("-1,-9 -2,-2 0,3", 1.6, PINE)
			_cut("2,-9 2,-2 0,3", 1.6, PINE)
			_fill("-10,-23 -8,-32 0,-36 8,-32 10,-23", OCHRE, 0.5)
			_cut("-11,-23 -9,-32 0,-36 9,-32 11,-23 0,-25 -11,-23", 2.1, OCHRE)
			_cut("-11,-25 -20,-28 -24,-25", 2.0, OCHRE)
			_cut("11,-25 20,-28 24,-25", 2.0, OCHRE)
		1:
			_fill("-9,-23 -7,-36 7,-36 9,-23", OCHRE, 0.5, false)
			_cut("-10,-23 -7,-36", 2.1, OCHRE)
			_cut("10,-23 7,-36", 2.1, OCHRE)
			_cut("-9,-36 0,-38 9,-36", 2.4, OCHRE)
			_cut("-11,-23 0,-26 11,-23", 2.2, OCHRE)
			_cut("-4,-12 -8,-7", 1.3, NAVY)
			_cut("4,-12 8,-7", 1.3, NAVY)
		2:
			_cut("-11,-23 0,-26 11,-23", 2.6, OCHRE)
			_cut("-9,-25 -5,-33 0,-28 5,-33 9,-25", 2.2, OCHRE)
			_spot("-5,-35 0,-31 5,-35", 1.8, RUBY)
			_cut("-3,-8 -4,0", 1.4, NAVY)
			_cut("0,-7 0,3", 1.6, NAVY)
			_cut("3,-8 4,0", 1.4, NAVY)
		3:
			_ring(_place + Vector2(0, -31) * _grow, 4.4, 2.2, NAVY)
			_cut("-9,-22 -6,-27 0,-28 6,-27 9,-22", 2.6, NAVY)
			_cut("-9,-30 9,-33", 1.7, OCHRE)
	# the flower in his hands
	match which:
		0:
			_cut("0,22 -8,8 -20,-2 -34,-8", 2.4, OCHRE, false, 0.5)
			_cut("-20,-2 -25,8 -34,12", 1.8, OCHRE)
			for at: Vector3 in [Vector3(-34, -9, 5.4), Vector3(-19, -5, 4.6), Vector3(-34, 12, 4.6)]:
				_flower(Vector2(at.x, at.y), at.z, 5)
		1:
			for blade: String in ["0,20 -10,6 -24,2", "0,20 -4,2 -16,-12", "0,20 6,6 18,4", "0,20 1,8 8,-2"]:
				_cut(blade, 2.0, PINE, false, 0.15)
			_flower(Vector2(-17, -13), 5.6, 5)
			_flower(Vector2(-28, 2), 4.6, 5)
			_fill("-7,18 7,18 5,28 -5,28", NAVY, 0.35, false)
			_cut("-8,18 0,19 8,18", 2.2, NAVY)
			_cut("-7,19 -5,28 5,28 7,19", 2.0, NAVY)
		2:
			_cut("0,24 -10,14 -20,6 -27,0", 2.0, PINE)
			_leaf(_at("-12,12")[0], _at("-14,22")[0], 2.6, PINE)
			_flower(Vector2(-28, -2), 9.0, 11)
		3:
			_cut("16,28 0,18 -20,4 -40,-10", 3.4, PINE, false, 0.9)
			for x: float in [-28.0, -14.0, 2.0]:
				_cut(PackedVector2Array([_place + Vector2(x - 1.6, x * 0.66 + 18.5) * _grow, _place + Vector2(x + 1.6, x * 0.66 + 14.5) * _grow]), 1.7, IVORY)
			for leaf: Array in [["-27,-1", "-40,6"], ["-27,-1", "-33,12"], ["-13,8", "-26,17"], ["-34,-6", "-30,-18"], ["-34,-6", "-42,-18"]]:
				_leaf(_at(leaf[0])[0], _at(leaf[1])[0], 2.5, PINE)
	# hands
	_ring(_place + Vector2(0, 21) * _grow, 3.4, 1.7, PINE)


func _flower(where: Vector2, r: float, petals: int) -> void:
	var c := _place + where * _grow
	for i in petals:
		var way := Vector2.from_angle(TAU * i / petals - PI / 2)
		var side := way.orthogonal() * r * (0.46 if petals < 7 else 0.24)
		var petal := PackedVector2Array([c + way * r * 0.2, c + way * r * 0.7 + side, c + way * r * 1.1, c + way * r * 0.7 - side])
		_fill(petal, RUBY, 0.35)
		_cut(petal, maxf(1.1, r * 0.2), RUBY, true)
	draw_circle(c, r * 0.26, OCHRE)


# --- Seasons: country scenes ---

func _hills(y: float) -> void:
	_put(Vector2(0, y))
	for hill: String in ["-44,8 -36,-2 -30,-6 -24,0 -18,8", "-24,1 -14,-10 -6,-3 0,7", "14,7 22,-6 28,-9 35,-1 43,8"]:
		_cut(hill, 1.9, OCHRE)
	for shade: String in ["-31,-4 -29,3", "-27,-2 -24,5", "-14,-7 -12,1", "-10,-5 -6,3", "27,-6 28,1", "31,-4 34,4"]:
		_cut(shade, 1.2, OCHRE)
	_put()


## Someone in a wide straw hat, about 50 units tall with their feet at `place`.
func _farmer(place: Vector2, grow := 1.0, flip := false) -> void:
	_put(place, grow, flip)
	_fill("-7,-32 7,-32 9,-14 -8,-14", NAVY, 0.28)
	_cut("-6,-33 -9,-22 -9,-13 0,-12 9,-13 8,-24 5,-33", 2.0, NAVY)
	_cut("-6,-12 -8,-5 -9,0 -13,0", 2.8, NAVY)
	_cut("5,-12 8,-6 7,0 3,0", 2.8, NAVY)
	_cut("0,-32 1,-22 0,-14", 1.3, NAVY)
	_cut("-5,-38 -4,-34 0,-32 4,-34 5,-38", 1.7, NAVY)
	_spot("-2.5,-37", 0.8, NAVY)
	_fill("-13,-39 0,-49 13,-39", OCHRE, 0.45, false)
	_cut("-14,-39 0,-49.5 14,-39", 2.0, OCHRE, false, 0.8)
	_cut("-14,-39 0,-37.5 14,-39", 2.0, OCHRE, false, 0.8)
	_cut("0,-47 -5,-39", 1.0, OCHRE)
	_cut("0,-47 5,-39", 1.0, OCHRE)


func _spring() -> void:
	# flying a kite
	_hills(12)
	_fill("22,-30 36,-14 24,-2 8,-16", RUBY, 0.35, false)
	_cut("22,-30 36,-14 24,-2 8,-16 22,-30", 2.3, RUBY)
	_cut("22,-29 24,-3", 1.6, RUBY)
	_cut("9,-16 35,-14", 1.6, RUBY)
	_cut("24,-2 32,6 26,14 34,22", 1.7, RUBY, false, 0.6)
	for bow: String in ["29,3 35,2", "25,14 31,11", "31,21 38,20"]:
		_cut(bow, 2.4, RUBY)
	_farmer(Vector2(-20, 57), 0.92)
	_cut("7,-30 13,-37 17,-43", 2.6, NAVY)
	_cut("-7,-30 -13,-24 -8,-19", 2.6, NAVY)
	_put()
	_cut("-4,17 4,8 21,-14", 1.1, NAVY)
	_cut("-42,58 -20,59 4,57 24,59 42,56", 2.2, PINE)
	for grass: String in ["6,57 5,50", "9,57 11,49", "13,57 16,51", "30,57 29,49", "34,57 36,50", "-38,58 -40,51"]:
		_cut(grass, 1.7, PINE, false, 0.3)
	for spot: Vector2 in [Vector2(22, 48), Vector2(-39, 46)]:
		_cut(PackedVector2Array([spot, Vector2(spot.x, 58)]), 1.3, PINE)
		_flower(spot, 4.0, 5)


func _summer() -> void:
	# a sailing junk
	_hills(-4)
	_ring(Vector2(-28, -21), 5.0, 1.9, RUBY)
	for sail: Array in [["4,-26 18,-20 25,0 22,26 2,26 0,0", [-16, -5, 6, 17]], ["-6,-10 -16,-2 -24,12 -24,26 -4,26 -3,8", [4, 15]]]:
		_fill(sail[0], RUBY, 0.38)
		_cut(sail[0], 2.2, RUBY, true)
	for rib: String in ["2,-16 20,-14", "1,-6 24,-4", "1,5 25,6", "1,16 24,17", "-5,2 -18,3", "-4,14 -24,15"]:
		_cut(rib, 1.6, RUBY)
	_cut("3,-31 1,0 0,32", 2.0, OCHRE)
	_cut("3,-30 11,-32 16,-29", 2.2, NAVY)
	_fill("-34,29 -24,34 24,33 37,26 30,45 -24,45", NAVY, 0.4)
	_cut("-36,28 -26,34 0,35 24,33 38,25", 2.6, NAVY)
	_cut("-35,30 -26,45 30,45 38,26", 2.6, NAVY)
	_cut("-28,39 0,40 32,38", 1.4, NAVY)
	for wave: String in ["-44,47 -36,44 -28,48", "34,47 40,44 44,46", "-38,54 -28,50 -18,54 -8,51", "0,54 10,50 20,54 30,51 40,54", "-26,60 -16,57 -6,60", "8,60 18,57 28,60"]:
		_cut(wave, 2.0, NAVY)
	for gull: String in ["-14,-22 -11,-25 -8,-22 -5,-25 -2,-22", "30,-18 33,-21 36,-18 39,-21"]:
		_cut(gull, 1.4, NAVY)


func _autumn() -> void:
	# sweeping leaves under a maple
	_hills(6)
	_cut("30,56 28,36 32,16 26,-2", 5.0, OCHRE, false, 0.6)
	_cut("31,18 40,6", 2.6, OCHRE)
	_cut("29,8 16,-4", 2.6, OCHRE)
	for clump: Vector3 in [Vector3(28, -14, 9), Vector3(14, -10, 7), Vector3(40, -1, 7), Vector3(24, 1, 6)]:
		var c := Vector2(clump.x, clump.y)
		_fill(_circle(c, clump.z), RUBY, 0.35)
		for i in 7:
			var way := Vector2.from_angle(TAU * i / 7.0 + clump.x)
			_cut(PackedVector2Array([c + way * clump.z * 0.3, c + way * clump.z * 1.05]), 2.6, RUBY, false, 0.45)
	_farmer(Vector2(-22, 57), 0.92)
	_cut("7,-29 14,-22 17,-17", 2.6, NAVY)
	_cut("-7,-30 0,-22 10,-22", 2.6, NAVY)
	_put()
	_cut("-14,28 0,43 8,51", 2.2, OCHRE, false, 0.9)
	for straw: String in ["7,50 8,58", "7,50 13,58", "8,49 18,57", "9,49 21,54"]:
		_cut(straw, 2.1, RUBY, false, 0.7)
	for leaf: Vector2 in [Vector2(4, 16), Vector2(-4, 28), Vector2(14, 28), Vector2(12, 40), Vector2(24, 60), Vector2(38, 57), Vector2(-40, 36), Vector2(42, 34)]:
		_leaf(leaf - Vector2(2.6, 2), leaf + Vector2(2.6, 2), 1.9, RUBY)
	_cut("-42,59 -20,60 6,60", 2.0, PINE)


func _winter() -> void:
	# a pagoda in the snow, and a visitor with an umbrella
	_hills(10)
	var y := 54.0
	for storey: Array in [[15.0, 22.0], [12.5, 18.5], [10.0, 15.5], [7.5, 12.0]]:
		var w: float = storey[0]
		var eave: float = storey[1]
		_put(Vector2(20, y))
		var tall := w * 0.55 + 8.5
		_fill("%f,0 %f,0 %f,%f %f,%f" % [-w * 0.8, w * 0.8, w * 0.75, -tall, -w * 0.75, -tall], RUBY, 0.28, false)
		_cut("%f,0 %f,%f" % [-w * 0.8, -w * 0.75, -tall], 2.2, RUBY, false, 0.9)
		_cut("%f,0 %f,%f" % [w * 0.8, w * 0.75, -tall], 2.2, RUBY, false, 0.9)
		_cut("%f,0 %f,%f %f,%f %f,0" % [-w * 0.24, -w * 0.24, -tall * 0.5, w * 0.24, -tall * 0.5, w * 0.24], 1.5, RUBY)
		_cut("%f,%f %f,%f 0,%f %f,%f %f,%f" % [-eave, -tall - 3.5, -eave * 0.7, -tall + 0.5, -tall, eave * 0.7, -tall + 0.5, eave, -tall - 3.5], 3.2, RUBY, false, 0.4)
		y -= tall + 3.0
	_put()
	_cut("20,%f 20,%f" % [y + 3, y - 9], 2.4, RUBY)
	_spot("20,%f" % (y - 2), 2.2, RUBY)
	_cut("-4,56 14,55 30,56 44,55", 2.4, NAVY)
	# the visitor
	_put(Vector2(-23, 57), 0.92)
	_fill("-7,-28 7,-28 11,-2 -11,-2", NAVY, 0.30)
	_cut("-5,-29 -9,-16 -12,-2 0,-1 12,-2 9,-16 5,-29", 2.1, NAVY)
	_cut("0,-27 1,-14 0,-3", 1.3, NAVY)
	_ring(_place + Vector2(0, -33) * _grow, 4.2, 1.7, NAVY)
	_cut("-4,-36 0,-38 4,-36", 2.6, NAVY)
	_cut("5,-25 10,-22 10,-28", 2.4, NAVY)
	_cut("10,-20 10,-52", 1.6, OCHRE, false, 0.9)
	_fill("-12,-41 -4,-51 10,-55 24,-49 31,-39", OCHRE, 0.4)
	_cut("-13,-41 -4,-51 10,-55 24,-50 32,-40", 2.1, OCHRE)
	_cut("-13,-41 -4,-43 4,-41 12,-43 22,-41 32,-40", 1.9, OCHRE)
	_cut("10,-54 4,-42", 1.2, OCHRE)
	_cut("10,-54 18,-42", 1.2, OCHRE)
	_put()
	_cut("-42,59 -24,60 -4,60 16,61", 2.0, NAVY)
	for flake: Vector2 in [Vector2(-38, -20), Vector2(-20, -24), Vector2(-4, -10), Vector2(-42, 16), Vector2(2, 26), Vector2(-2, 42), Vector2(42, 0), Vector2(43, 28), Vector2(0, 8)]:
		for i in 3:
			var way := Vector2.from_angle(PI * i / 3.0) * 2.6
			_cut(PackedVector2Array([flake - way, flake + way]), 1.1, NAVY)
