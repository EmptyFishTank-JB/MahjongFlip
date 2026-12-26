extends "res://tools/tile_art.gd"
## The "Classic" faces: engraved and painted like a real Hong Kong style set, in
## red, green and black, with plain red numbers and letters.

const PAINT := Color("d3212d")
const LEAF := Color("1f5427")
const BLACK := Color("17181b")
const GROOVE := Color("e6e1d3")  # the bare tile inside an engraved shape
const BIG_FIVE := "伍"
const DRAGON_LETTERS := ["C", "F", "P"]
const LABELS := ["SPR", "SUM", "AUT", "WIN"]
## Dots, 2 to 9: groups of [colour, radius, columns, centres]. Dots in a group are joined.
const COINS := [
	[],
	[[BLACK, 21, [Vector2(0, -28)]], [LEAF, 21, [Vector2(0, 22)]]],
	[[BLACK, 15.5, [Vector2(-18, -31)]], [PAINT, 15.5, [Vector2(1, -2)]], [LEAF, 15.5, [Vector2(20, 27)]]],
	[[LEAF, 14.5, [Vector2(-16, -24)]], [BLACK, 14.5, [Vector2(18, -24)]], [BLACK, 14.5, [Vector2(-16, 27)]], [LEAF, 14.5, [Vector2(18, 27)]]],
	[[LEAF, 14, [Vector2(-17, -25)]], [BLACK, 14, [Vector2(18, -25)]], [PAINT, 14, [Vector2(0.5, 2)]], [BLACK, 14, [Vector2(-17, 29)]], [LEAF, 14, [Vector2(18, 29)]]],
	[[LEAF, 13.5, [Vector2(-11, -31), Vector2(16, -31)]], [PAINT, 13.5, [Vector2(-11, 9), Vector2(16, 9), Vector2(-11, 35), Vector2(16, 35)]]],
	[[LEAF, 12.5, [Vector2(-24, -34), Vector2(-2, -26), Vector2(20, -18)]], [PAINT, 12.5, [Vector2(-13, 12), Vector2(11, 12), Vector2(-13, 36), Vector2(11, 36)]]],
	[[BLACK, 12.5, [Vector2(-11, -36), Vector2(14, -36), Vector2(-11, -12), Vector2(14, -12), Vector2(-11, 12), Vector2(14, 12), Vector2(-11, 36), Vector2(14, 36)]]],
	[[BLACK, 12, [Vector2(-20, -22), Vector2(2, -22), Vector2(24, -22)]], [PAINT, 12, [Vector2(-20, 5), Vector2(2, 5), Vector2(24, 5)]], [LEAF, 12, [Vector2(-20, 32), Vector2(2, 32), Vector2(24, 32)]]],
]
## Bamboo, 2 to 9: length, green sticks, red sticks. The 8 is drawn separately.
const STICKS := [
	[],
	[43, [Vector2(1, -25), Vector2(1, 23)], []],
	[43, [Vector2(1, -25), Vector2(-20, 23), Vector2(22, 23)], []],
	[43, [Vector2(-14, -25), Vector2(16, -25), Vector2(-14, 23), Vector2(16, 23)], []],
	[43, [Vector2(-17, -25), Vector2(21, -25), Vector2(-17, 23), Vector2(21, 23)], [Vector2(2, -1)]],
	[43, [Vector2(-17, -24), Vector2(3, -24), Vector2(23, -24), Vector2(-17, 24), Vector2(3, 24), Vector2(23, 24)], []],
	[29, [Vector2(-21, 3), Vector2(1, 3), Vector2(23, 3), Vector2(-21, 36), Vector2(1, 36), Vector2(23, 36)], [Vector2(1, -30)]],
	[],
	[29, [Vector2(-17, -31), Vector2(25, -31), Vector2(-17, 2), Vector2(25, 2), Vector2(-17, 35), Vector2(25, 35)], [Vector2(4, -31), Vector2(4, 2), Vector2(4, 35)]],
]



func _init() -> void:
	fit = 0.92


func _draw() -> void:
	draw_rect(Rect2(-SIZE / 2.0, SIZE), IVORY)
	if kind < 27:
		var number := kind % 9 + 1
		_print(str(number), Vector2(36 if kind in [2, 6] else -37, -47), 25, PAINT)
	if kind == 0:
		_draw_big_coin(Vector2(1, 5), 34)
	elif kind < 9:
		for group: Array in COINS[kind]:
			_draw_coins(group[0], group[1], group[2])
	elif kind == 9:
		_draw_perched_bird()
	elif kind == 16:
		_draw_zigzag([Vector2(-20, -40), Vector2(-20, -10), Vector2(2, -29), Vector2(24, -10), Vector2(24, -40)])
		_draw_zigzag([Vector2(-20, 40), Vector2(-20, 10), Vector2(2, 29), Vector2(24, 10), Vector2(24, 40)])
	elif kind < 18:
		var sticks: Array = STICKS[kind - 9]
		for at: Vector2 in sticks[1]:
			_draw_stick(at, sticks[0], LEAF)
		for at: Vector2 in sticks[2]:
			_draw_stick(at, sticks[0], PAINT)
	elif kind < 27:
		_stretched(BIG_FIVE if kind == 22 else NUMERALS[kind - 18], Vector2(6, -28), 52, Vector2(1.08, 0.8), BLACK)
		_stretched("萬", Vector2(0, 24), 62, Vector2(1.05, 1.0), PAINT)
	elif kind < 31:
		_print(WIND_LETTERS[kind - 27], Vector2(-31 if kind == 29 else -35, -47), 25, PAINT)
		_stretched(WINDS[kind - 27], Vector2(1, 10), 66, Vector2(1.05, 1.12), BLACK)
	elif kind < 34:
		_print(DRAGON_LETTERS[kind - 31], Vector2(-35, -47), 25, PAINT)
		if kind == 31:
			_stretched("中", Vector2(2, 8), 66, Vector2(0.95, 1.38), PAINT)
		elif kind == 32:
			_stretched("發", Vector2(1, 10), 66, Vector2(1.05, 1.15), LEAF)
		else:
			_draw_frame()
	elif kind < 38:
		_glyph(FLOWERS[kind - 34], Vector2(-25, -39), 35, BLACK, 1)
		_print(str(kind - 33), Vector2(36, -47), 25, PAINT)
		[_plum, _orchid, _chrysanthemum, _bamboo][kind - 34].call()
	else:
		_print(str(kind - 37), Vector2(-37, -47), 25, BLACK)
		var label: String = LABELS[kind - 38]
		_print(label, Vector2(43 - ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x / 2, -47), 25, PAINT)
		[_spring, _summer, _autumn, _winter][kind - 38].call()


# --- Lettering ---

## Godot's own plain font (Open Sans), a little bolder.
func _print(text: String, center: Vector2, size: int, color: Color) -> void:
	_glyph(text, center, size, color, 1, ThemeDB.fallback_font)


func _stretched(text: String, center: Vector2, size: int, stretch: Vector2, color: Color) -> void:
	draw_set_transform(center, 0.0, stretch)
	_glyph(text, Vector2.ZERO, size, color, 3)
	draw_set_transform(Vector2.ZERO)


# --- Suits ---

func _draw_coins(color: Color, radius: float, centers: Array) -> void:
	for a: Vector2 in centers:
		for b: Vector2 in centers:
			if a != b and a.distance_to(b) < radius * 2.2:
				draw_line(a, b, color, radius * 1.05, true)
		_dot(a, radius, color)
	for at: Vector2 in centers:
		if radius > 18.0:
			_dot(at, radius * 0.76, GROOVE)
			_dot(at, radius * 0.6, color)
			_dot(at, radius * 0.47, GROOVE)
			_dot(at, radius * 0.32, color)
			_dot(at, radius * 0.19, GROOVE)
		else:
			_dot(at, radius * 0.72, GROOVE)
			_dot(at, radius * 0.46, color)
			_dot(at, radius * 0.25, GROOVE)


func _draw_big_coin(center: Vector2, radius: float) -> void:
	_dot(center, radius, LEAF)
	_dot(center, radius * 0.87, GROOVE)
	_dot(center, radius * 0.8, LEAF)
	for i in 10:  # pointed arches, like horseshoes
		var out := Vector2.from_angle(TAU * i / 10.0 + PI / 10)
		var side := out.orthogonal()
		for layer: Array in [[1.0, 0.0, GROOVE], [0.42, 0.06, LEAF]]:
			var half: float = layer[0]
			var drop: float = layer[1]
			var arch := PackedVector2Array([
				out * 0.42 + side * 0.105 * half, out * 0.58 + side * 0.165 * half, out * (0.69 - drop) + side * 0.12 * half,
				out * (0.76 - drop * 1.6), out * (0.69 - drop) - side * 0.12 * half, out * 0.58 - side * 0.165 * half, out * 0.42 - side * 0.105 * half,
			])
			for p in arch.size():
				arch[p] = center + arch[p] * radius
			draw_colored_polygon(arch, layer[2])
	_dot(center, radius * 0.4, GROOVE)
	_dot(center, radius * 0.33, PAINT)
	for i in 4:
		var way := Vector2.from_angle(TAU * i / 4.0 + PI / 4)
		_dot(center + way * radius * 0.17, radius * 0.085, GROOVE)
		_leaf(center + way * radius * 0.02, center + way * radius * 0.24, radius * 0.06, GROOVE)


## A scalloped stick with a groove down the middle.
func _draw_stick(center: Vector2, tall: float, color: Color) -> void:
	var reach := tall / 2.0 - 6.5
	draw_line(center - Vector2(0, reach), center + Vector2(0, reach), color, 10.0, true)
	for y: float in [-reach, 0.0, reach]:
		_dot(center + Vector2(0, y), 6.7, color)
	_groove([center - Vector2(0, reach), center + Vector2(0, reach)], 3.6)


func _draw_zigzag(points: Array) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		draw_line(a, b, LEAF, 10.0, true)
		for t: float in [0.0, 0.5, 1.0]:
			_dot(a.lerp(b, t), 6.5, LEAF)
	_groove(points, 3.6)


func _groove(points: Array, wide: float) -> void:
	draw_polyline(PackedVector2Array(points), GROOVE, wide, true)
	for at: Vector2 in points:
		_dot(at, wide / 2.0, GROOVE)


## A bird on a perch, tail hanging down.
func _draw_perched_bird() -> void:
	_stroke([Vector2(-27, -1), Vector2(-14, 4), Vector2(0, 6), Vector2(14, 3), Vector2(28, -4)], 3.0)
	_stroke([Vector2(-31, 15), Vector2(-20, 8), Vector2(-12, 4)], 2.6)
	for end: Vector2 in [Vector2(-28, -2), Vector2(29, -5)]:
		_dot(end, 5.0, LEAF)
		_dot(end, 2.6, GROOVE)
	for feather: Array in [[Vector2(-9, 4), Vector2(-9, 18), Vector2(-3, 31)], [Vector2(-3, 5), Vector2(-1, 24), Vector2(5, 47)], [Vector2(4, 5), Vector2(6, 24), Vector2(11, 46)], [Vector2(11, 3), Vector2(13, 18), Vector2(17, 36)]]:
		_stroke(feather, 3.6, LEAF, 0.7, 0.4)
	# body and folded wings
	_ellipse(Vector2(1, -8), Vector2(15, 14), 0.0, LEAF)
	_ellipse(Vector2(1, -6), Vector2(10.5, 9.5), 0.0, GROOVE)
	for x: float in [-6.0, -1.5, 3.0, 7.5]:
		_leaf(Vector2(x, -16), Vector2(x, -5), 1.5, LEAF)
	for side: float in [-1.0, 1.0]:
		_leaf(Vector2(1 + side * 11, 4), Vector2(1 + side * 19, -29), 4.5, LEAF)
		_leaf(Vector2(1 + side * 12.5, -3), Vector2(1 + side * 17.5, -24), 2.0, GROOVE)
	# head, crest and beak
	_dot(Vector2(2, -26), 11.5, LEAF)
	_dot(Vector2(2, -26), 8.6, GROOVE)
	_dot(Vector2(2, -27), 4.6, PAINT)
	_dot(Vector2(2, -27), 1.7, GROOVE)
	_dot(Vector2(-4, -39), 4.2, LEAF)
	_dot(Vector2(-4, -39), 2.0, GROOVE)
	_stroke([Vector2(-3, -42), Vector2(8, -38), Vector2(24, -42)], 2.8)
	_stroke([Vector2(-16, -33), Vector2(-10, -31), Vector2(-6, -34)], 2.6)


## A border whose outer corners have the very tip cut off.
func _blunt_frame(area: Rect2, wide: float, cut: float) -> void:
	var rim := area.grow(wide / 2)
	var hole := area.grow(-wide / 2)
	var middle := area.get_center()
	var around := PackedVector2Array()
	var within := PackedVector2Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var tip := middle + rim.size / 2 * corner
		var ends := [tip - Vector2(corner.x * cut, 0), tip - Vector2(0, corner.y * cut)]
		if corner.x * corner.y > 0:
			ends.reverse()
		around.append_array(ends)
		var inside := middle + hole.size / 2 * corner
		within.append_array([inside, inside])
	for i in 8:
		var n := (i + 1) % 8
		draw_colored_polygon(PackedVector2Array([around[i], around[n], within[i]]), BLACK)
		if within[i] != within[n]:
			draw_colored_polygon(PackedVector2Array([around[n], within[n], within[i]]), BLACK)


func _draw_frame() -> void:
	var outer := Rect2(-24, -32, 54, 82)
	_blunt_frame(outer, 4.0, 1.7)
	var inner := outer.grow(-6.5)
	_blunt_frame(inner, 2.6, 1.0)
	for x: float in [0.0, 1.0]:
		for y: float in [0.0, 1.0]:
			var corner := inner.position + inner.size * Vector2(x, y)
			var inward := Vector2(1 - 2 * x, 1 - 2 * y)
			draw_line(corner + Vector2(inward.x * 9, 0), corner + Vector2(0, inward.y * 9), BLACK, 2.4, true)
			draw_line(corner, corner - inward * 5, BLACK, 2.0, true)


# --- Plants ---

## A smooth brush line through the points. It thins to `start` and `end` of its
## full width at the two ends.
func _stroke(points: Array, wide: float, color := LEAF, start := 0.6, end := 0.45) -> void:
	var parts := points.size() - 1
	for i in parts:
		var before: Vector2 = points[maxi(i - 1, 0)]
		var after: Vector2 = points[mini(i + 2, parts)]
		for step in 60:
			var along := (i + step / 60.0) / parts
			var thick := lerpf(start, 1.0, smoothstep(0.0, 0.35, along)) * lerpf(1.0, end, smoothstep(0.55, 1.0, along))
			_dot(points[i].cubic_interpolate(points[i + 1], before, after, step / 60.0), wide * 0.56 * thick, color)


## A blade of grass, thick at the root and pointed at the tip.
func _grass(points: Array, wide: float) -> void:
	_stroke(points, wide, LEAF, 1.0, 0.12)


## A solid leaf with a carved vein.
func _veined(base: Vector2, tip: Vector2, wide: float) -> void:
	_leaf(base, tip, wide, LEAF)
	_leaf(base.lerp(tip, 0.18), base.lerp(tip, 0.8), 0.75, IVORY)


func _open_leaf(base: Vector2, tip: Vector2, wide: float) -> void:
	_leaf(base, tip, wide, LEAF)
	_leaf(base.lerp(tip, 0.2), base.lerp(tip, 0.82), wide * 0.5, IVORY)


func _bud(at: Vector2, radius: float) -> void:
	_dot(at, radius, LEAF)
	_dot(at, radius * 0.45, IVORY)


## A blossom with outlined petals and a ring of stamens.
func _bloom(center: Vector2, radius: float, petals: int, turn := -PI / 2) -> void:
	var out := radius * 0.6
	var wide := out * sin(PI / petals) * 1.2
	for i in petals:
		_dot(center + Vector2.from_angle(TAU * i / petals + turn) * out, wide, PAINT)
	for i in petals:
		var way := Vector2.from_angle(TAU * i / petals + turn)
		_dot(center + way * out, wide - 1.9, IVORY)
		_leaf(center + way * radius * 0.35, center + way * radius * 0.85, 0.9, PAINT)
	_dot(center, radius * 0.4, PAINT)
	_dot(center, radius * 0.26, IVORY)
	_dot(center, radius * 0.11, PAINT)


func _plum() -> void:
	_stroke([Vector2(14, -48), Vector2(9, -38), Vector2(13, -24), Vector2(9, -8), Vector2(6, 6)], 3.0)
	for bud: Vector2 in [Vector2(7, -31), Vector2(16, -26), Vector2(7, -19), Vector2(16, -13), Vector2(5, -7), Vector2(14, -1)]:
		_bud(bud, 4.6)
	for bud: Vector2 in [Vector2(-22, -2), Vector2(-14, 1), Vector2(-20, 7)]:
		_bud(bud, 4.4)
	_stroke([Vector2(-18, 6), Vector2(-10, 13)], 2.6)
	_stroke([Vector2(-33, 53), Vector2(-26, 41), Vector2(-8, 42), Vector2(12, 40)], 3.8)
	_bud(Vector2(-23, 38), 4.6)
	_veined(Vector2(-26, 41), Vector2(-36, 55), 3.2)
	_stroke([Vector2(12, 40), Vector2(24, 30), Vector2(34, 44)], 3.2)
	_open_leaf(Vector2(18, 32), Vector2(38, 25), 5.0)
	_bloom(Vector2(-4, 22), 16, 5)


func _orchid() -> void:
	_grass([Vector2(3, 54), Vector2(0, 30), Vector2(6, 4), Vector2(16, -15), Vector2(7, -40)], 3.6)
	_grass([Vector2(-3, 54), Vector2(-9, 28), Vector2(-15, -2)], 3.4)
	_grass([Vector2(-9, 53), Vector2(-17, 28), Vector2(-28, 11), Vector2(-37, 24), Vector2(-32, 42)], 3.5)
	_grass([Vector2(9, 54), Vector2(8, 26), Vector2(21, 2), Vector2(36, 13), Vector2(33, 40)], 3.5)
	_grass([Vector2(6, 14), Vector2(17, -4), Vector2(32, -8)], 3.0)
	_stroke([Vector2(14, 53), Vector2(17, 40), Vector2(19, 27)], 2.6)
	var heart := Vector2(19, 21)
	for petal: Array in [[Vector2(7, 18), 4.6], [Vector2(31, 15), 4.6], [Vector2(20, 4), 5.0], [Vector2(11, 33), 4.4], [Vector2(28, 32), 4.4]]:
		_leaf(heart, petal[0], petal[1], PAINT)
		_leaf(heart.lerp(petal[0], 0.2), heart.lerp(petal[0], 0.82), petal[1] * 0.5, IVORY)
	_dot(heart, 3.2, PAINT)
	_dot(heart, 1.5, IVORY)


func _chrysanthemum() -> void:
	_stroke([Vector2(-2, -38), Vector2(8, -46), Vector2(13, -36), Vector2(4, -22), Vector2(9, -8), Vector2(4, 6)], 3.2)
	for leaf: Array in [[Vector2(5, -18), Vector2(-12, -8)], [Vector2(7, -14), Vector2(22, -20)], [Vector2(8, -4), Vector2(24, 0)], [Vector2(6, -2), Vector2(-9, 4)]]:
		_veined(leaf[0], leaf[1], 4.6)
	_stroke([Vector2(-36, 44), Vector2(-28, 30), Vector2(-14, 40), Vector2(6, 41), Vector2(24, 54)], 3.6)
	_veined(Vector2(16, 48), Vector2(38, 26), 6.0)
	_veined(Vector2(12, 45), Vector2(34, 56), 4.0)
	_veined(Vector2(-22, 34), Vector2(-14, 52), 3.8)
	_bloom(Vector2(0, 22), 16.5, 8)
	_bloom(Vector2(0, 22), 8.5, 6)


func _bamboo() -> void:
	for part in 4:
		var from := Vector2(-14, -10).lerp(Vector2(24, 48), part / 4.0)
		var to := Vector2(-14, -10).lerp(Vector2(24, 48), (part + 0.9) / 4.0)
		draw_line(from, to, LEAF, 13.0, true)
		draw_line(from.lerp(to, 0.2), to.lerp(from, 0.2), IVORY, 7.0, true)
	for spray: Array in [[Vector2(18, -14), [Vector2(6, -23), Vector2(38, -22), Vector2(36, -4), Vector2(2, -6), Vector2(18, 4)]], [Vector2(-20, 30), [Vector2(-39, 24), Vector2(-4, 22), Vector2(-34, 50), Vector2(-20, 52), Vector2(-6, 42)]]]:
		for tip: Vector2 in spray[1]:
			_veined(spray[0], tip, 4.2)
	for ring: Vector2 in [Vector2(18, -14), Vector2(-33, 11)]:
		_dot(ring, 5.4, LEAF)
		_dot(ring, 3.0, IVORY)
	for leaf: Array in [[Vector2(14, 18), Vector2(34, 8)], [Vector2(18, 26), Vector2(39, 28)], [Vector2(2, 34), Vector2(-2, 54)], [Vector2(10, 42), Vector2(10, 57)]]:
		_veined(leaf[0], leaf[1], 3.2)


func _spring() -> void:
	_stroke([Vector2(18, 56), Vector2(17, 40), Vector2(8, 24), Vector2(-8, 18), Vector2(-22, 24)], 3.6)
	_open_leaf(Vector2(-8, 18), Vector2(-36, 20), 8.0)
	_open_leaf(Vector2(12, 28), Vector2(34, 10), 8.0)
	_open_leaf(Vector2(15, 36), Vector2(-14, 44), 7.5)
	# a rose: petals wrapped round a spiral
	for petal: Array in [[Vector2(-10, -8), 15.0], [Vector2(3, -6), 14.0], [Vector2(-3, 2), 13.0]]:
		_dot(petal[0], petal[1], PAINT)
		_dot(petal[0], petal[1] - 2.4, IVORY)
	for ring: Array in [[Vector2(-3, -7), 10.5], [Vector2(-2, -7), 5.6]]:
		_dot(ring[0], ring[1], PAINT)
		_dot(ring[0], ring[1] - 2.4, IVORY)
	_dot(Vector2(-2, -7), 1.6, PAINT)


func _summer() -> void:
	_stroke([Vector2(-24, 8), Vector2(-20, -10), Vector2(-4, -16), Vector2(8, -6)], 3.2)
	_stroke([Vector2(-4, -16), Vector2(6, -22), Vector2(8, -36)], 3.2)
	_stroke([Vector2(-31, 50), Vector2(-28, 38), Vector2(-16, 33)], 3.2)
	_stroke([Vector2(-14, 46), Vector2(4, 50), Vector2(20, 36), Vector2(30, 20), Vector2(22, 10)], 3.4)
	_stroke([Vector2(28, 22), Vector2(38, 32)], 3.0)
	for blade: Array in [[Vector2(-6, 50), Vector2(-14, 36)], [Vector2(2, 50), Vector2(-2, 36)], [Vector2(8, 48), Vector2(8, 33)], [Vector2(14, 43), Vector2(17, 28)], [Vector2(2, 50), Vector2(10, 58)], [Vector2(-8, 48), Vector2(-6, 58)]]:
		_veined(blade[0], blade[1], 2.6)
	_bloom(Vector2(-3, 12), 18, 5, -PI / 2 + 0.3)


func _autumn() -> void:
	_stroke([Vector2(-8, -34), Vector2(4, -26), Vector2(4, -10), Vector2(9, 2), Vector2(8, 12)], 3.2)
	_open_leaf(Vector2(4, -20), Vector2(-14, -34), 5.0)
	_open_leaf(Vector2(8, -2), Vector2(-16, 2), 6.0)
	_open_leaf(Vector2(8, -2), Vector2(30, -10), 6.5)
	_stroke([Vector2(-30, 34), Vector2(-18, 42), Vector2(4, 44), Vector2(24, 36)], 3.4)
	_stroke([Vector2(-6, 43), Vector2(-2, 57)], 3.2)
	_open_leaf(Vector2(-18, 42), Vector2(-36, 28), 5.0)
	_open_leaf(Vector2(20, 38), Vector2(39, 46), 6.0)
	for fruit: Array in [[Vector2(14, 20), 12.0], [Vector2(-1, 23), 13.5]]:
		_dot(fruit[0], fruit[1], PAINT)
		_dot(fruit[0], fruit[1] - 2.4, IVORY)
	draw_line(Vector2(-7, 23), Vector2(5, 23), PAINT, 2.2, true)
	draw_line(Vector2(-1, 17), Vector2(-1, 29), PAINT, 2.2, true)


func _winter() -> void:
	_stroke([Vector2(-26, 2), Vector2(-14, 8), Vector2(-6, 18), Vector2(-2, 36), Vector2(0, 56)], 3.4)
	for leaf: Array in [[Vector2(-10, 14), Vector2(6, 6)], [Vector2(-5, 24), Vector2(-26, 18)], [Vector2(-3, 34), Vector2(-34, 32)], [Vector2(-2, 44), Vector2(-36, 52)], [Vector2(0, 52), Vector2(-20, 58)], [Vector2(-4, 28), Vector2(8, 20)]]:
		_veined(leaf[0], leaf[1], 5.0)
	_stroke([Vector2(6, 56), Vector2(8, 28), Vector2(18, 8), Vector2(36, -4)], 3.4)
	_stroke([Vector2(10, 56), Vector2(14, 36), Vector2(26, 24)], 3.2)
	_open_leaf(Vector2(16, 32), Vector2(38, 20), 5.5)
	_veined(Vector2(12, 50), Vector2(30, 40), 3.6)
	_bloom(Vector2(-10, -9), 16, 7)
	_dot(Vector2(-10, -9), 2.0, PAINT)
