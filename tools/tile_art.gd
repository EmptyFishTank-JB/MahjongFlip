extends Node2D
## Draws one tile face. Used only by bake_faces.gd to make the assets/tile_faces pictures.
## The middle of the tile is (0, 0). The corner numbers take up the top 28 units.

const Layout := preload("res://scripts/tile_layout.gd")
## Yuji Boku, cut down to the characters used here. Phones can't be relied on to
## supply Chinese glyphs, so any new character must be added to this file.
const GLYPHS: FontFile = preload("res://assets/fonts/tile_glyphs.ttf")
const CLEAR_NUMBERS: FontFile = preload("res://assets/fonts/clear_numbers.ttf")
const SIZE := Layout.TILE
const IVORY := Color("f8f3e4")
const RED := Color("b8322a")
const GREEN := Color("1d7a4c")
const BLUE := Color("1f4e8c")
const INK := Color("22262b")
const PINK := Color("c93f7c")
const ORANGE := Color("d9771e")
const GOLD := Color("f7d154")
const NUMERALS := ["一", "二", "三", "四", "五", "六", "七", "八", "九"]
const WINDS := ["東", "南", "西", "北"]
const WIND_LETTERS := ["E", "S", "W", "N"]
const FLOWERS := ["梅", "蘭", "菊", "竹"]
const SEASONS := ["春", "夏", "秋", "冬"]
const SEASON_LABELS := ["SPR", "SUM", "FAL", "WIN"]
const DRAGON_LABELS := ["C", "F", "P"]
const SHARPNESS := 9.0  # letters are made this much bigger, as the bake enlarges them
## Corner numbers and letters, in finished tile units whatever a set's `fit` is.
const MARK_TALL := 16.4
const MARK_Y := -43.2
const MARK_EDGE := 39.0
const FLOWER_NAME := 32.2  # the flowers' Chinese characters are bigger, to be readable
## How tall each font's numbers and capitals are, as a part of their size.
const HEIGHTS := {"brush": [0.671, 0.693], "clear": [0.736, 0.736], "one": 0.895}
## Dots, 1 to 9: x, y, radius, colour.
const DOTS := [
	[],
	[[0, -11, 21, GREEN], [0, 35, 21, BLUE]],
	[[25, -38, 17, BLUE], [0, 3, 17, RED], [-25, 41, 17, GREEN]],
	[[-21, -10, 19, GREEN], [21, -10, 19, BLUE], [-21, 36, 19, BLUE], [21, 36, 19, GREEN]],
	[[-26, -14, 15, GREEN], [26, -14, 15, BLUE], [0, 13, 15, RED], [-26, 41, 15, BLUE], [26, 41, 15, GREEN]],
	[[-18, -18, 14, GREEN], [18, -18, 14, GREEN], [-18, 13, 14, RED], [18, 13, 14, RED], [-18, 43, 14, RED], [18, 43, 14, RED]],
	[[-7, -47, 10.5, GREEN], [13.5, -35, 10.5, GREEN], [34, -23, 10.5, GREEN], [-18, 10, 14, RED], [18, 10, 14, RED], [-18, 41, 14, RED], [18, 41, 14, RED]],
	[[-17, -21, 11.5, BLUE], [17, -21, 11.5, BLUE], [-17, 2.5, 11.5, BLUE], [17, 2.5, 11.5, BLUE], [-17, 26, 11.5, BLUE], [17, 26, 11.5, BLUE], [-17, 49.5, 11.5, BLUE], [17, 49.5, 11.5, BLUE]],
	[[-28, -17, 13, GREEN], [0, -17, 13, GREEN], [28, -17, 13, GREEN], [-28, 13, 13, RED], [0, 13, 13, RED], [28, 13, 13, RED], [-28, 43, 13, BLUE], [0, 43, 13, BLUE], [28, 43, 13, BLUE]],
]
## Bamboo, 1 to 9: x, y, length, colour, lean. The 1 is a bird.
const STALKS := [
	[],
	[[0, -11, 40, GREEN, 0], [0, 36, 40, GREEN, 0]],
	[[0, -11, 40, GREEN, 0], [-20, 36, 40, GREEN, 0], [20, 36, 40, GREEN, 0]],
	[[-20, -11, 40, GREEN, 0], [20, -11, 40, GREEN, 0], [-20, 36, 40, GREEN, 0], [20, 36, 40, GREEN, 0]],
	[[-28, -11, 40, GREEN, 0], [28, -11, 40, GREEN, 0], [0, 12.5, 40, RED, 0], [-28, 36, 40, GREEN, 0], [28, 36, 40, GREEN, 0]],
	[[-27, -11, 40, GREEN, 0], [0, -11, 40, GREEN, 0], [27, -11, 40, GREEN, 0], [-27, 36, 40, GREEN, 0], [0, 36, 40, GREEN, 0], [27, 36, 40, GREEN, 0]],
	[[0, -26, 28, RED, 0], [-27, 9, 28, GREEN, 0], [0, 9, 28, GREEN, 0], [27, 9, 28, GREEN, 0], [-27, 43, 28, GREEN, 0], [0, 43, 28, GREEN, 0], [27, 43, 28, GREEN, 0]],
	[[-32, -10, 39, GREEN, 0], [-11, -10, 38, GREEN, -0.42], [11, -10, 38, GREEN, 0.42], [32, -10, 39, GREEN, 0], [-32, 36, 39, GREEN, 0], [-11, 36, 38, GREEN, 0.42], [11, 36, 38, GREEN, -0.42], [32, 36, 39, GREEN, 0]],
	[[-27, -17, 25, GREEN, 0], [0, -17, 25, RED, 0], [27, -17, 25, GREEN, 0], [-27, 13, 25, GREEN, 0], [0, 13, 25, RED, 0], [27, 13, 25, GREEN, 0], [-27, 43, 25, GREEN, 0], [0, 43, 25, RED, 0], [27, 43, 25, GREEN, 0]],
]

var kind := 0
var clear_numbers := false
var bare := false  # just the picture or numeral, for the menu
var fit := 0.87  # shrinks the drawing to stay clear of the tile's rounded edge


func _draw() -> void:
	var rect := Rect2(-SIZE / 2.0, SIZE)
	draw_rect(rect, IVORY)
	if kind < 27:
		_mark(str(kind % 9 + 1), false, RED)
	if kind < 9:
		_draw_dots()
	elif kind < 18:
		_draw_bamboo()
	elif kind < 27:
		_glyph(NUMERALS[kind - 18], Vector2(6, -23), 54, INK)
		_glyph("萬", Vector2(0, 30), 64, RED)
	elif kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, RED)
		_glyph(WINDS[kind - 27], Vector2(3, 11), 78, INK)
	elif kind == 31:
		_glyph("中", Vector2(4, 9), 84, RED)
	elif kind == 32:
		_glyph("發", Vector2(2, 12), 78, GREEN)
	elif kind == 33:
		_draw_white_dragon()
	elif kind < 38:
		_draw_flower(kind - 34)
		_glyph(FLOWERS[kind - 34], Vector2(-25, -41), roundi(FLOWER_NAME / fit), PINK, 1)
		_mark(str(kind - 33), true, RED)
	else:
		draw_set_transform(Vector2(0, 23), 0.0, Vector2(0.9, 0.9))
		_draw_season(kind - 38)
		draw_set_transform(Vector2.ZERO)
		_glyph(SEASONS[kind - 38], Vector2(0, 43), 38, INK, 2)
		_mark(str(kind - 37), false, INK)
		_mark(SEASON_LABELS[kind - 38], true, RED)
	if kind in [31, 32, 33]:
		_mark(DRAGON_LABELS[kind - 31], false, RED)


## A number or letters in a top corner, the same height in every set. The brush font's
## own 1 looks like a 7 and its R like an A, so brush strokes stand in for them.
func _mark(text: String, right: bool, color: Color) -> void:
	if bare:
		return
	var font := CLEAR_NUMBERS if clear_numbers else GLYPHS
	var tall := MARK_TALL / fit
	var size := roundi(tall / (HEIGHTS.clear if clear_numbers else HEIGHTS.brush)[0 if text.is_valid_int() else 1])
	var wide := 0.0
	for letter in text:
		wide += font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var squash := minf(1.0, 56.0 / fit / wide)
	var x := MARK_EDGE / fit - wide * squash / 2
	var center := Vector2(x if right else -x, MARK_Y / fit)
	if text == "1" and not clear_numbers:
		draw_set_transform(center, PI / 2)
		_glyph("一", Vector2.ZERO, roundi(tall / HEIGHTS.one), color)
		draw_set_transform(Vector2.ZERO)
		return
	draw_set_transform(center, 0.0, Vector2(squash, 1))
	var at := Vector2(-wide / 2, tall / 2 - size * 0.36)
	for letter in text:
		var step := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var middle := at + Vector2(step / 2, 0)
		var stand_in := letter == "R" and not clear_numbers
		_glyph("P" if stand_in else letter, middle, size, color, 3, font)
		if stand_in:
			_leaf(middle + Vector2(-0.10, 0.02) * size, middle + Vector2(0.30, 0.38) * size, size * 0.085, color)
		at.x += step
	draw_set_transform(Vector2.ZERO)


func _glyph(text: String, center: Vector2, size: int, color: Color, weight := 3, font := GLYPHS) -> void:
	if bare and (kind >= 27 or not text in NUMERALS):
		return
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string_outline(font, center + Vector2(-width / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, weight, color, TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_AUTO, TextServer.ORIENTATION_HORIZONTAL, SHARPNESS)
	draw_string(font, center + Vector2(-width / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color, TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_AUTO, TextServer.ORIENTATION_HORIZONTAL, SHARPNESS)


# --- Suits and dragons ---

func _draw_dots() -> void:
	if kind == 0:
		_draw_one_dot(Vector2(0, 13), 38)
	for dot: Array in DOTS[kind]:
		_draw_dot(Vector2(dot[0], dot[1]), dot[2], dot[3])


func _draw_bamboo() -> void:
	if kind == 9:
		_draw_bird()
	for stalk: Array in STALKS[kind - 9]:
		draw_set_transform(Vector2(stalk[0], stalk[1]), stalk[4])
		_draw_stalk(13.0, stalk[2], stalk[3])
	draw_set_transform(Vector2.ZERO)


## A coin: rim, ring of beads and a middle.
func _draw_dot(center: Vector2, radius: float, color: Color) -> void:
	_dot(center, radius, color)
	_dot(center, radius * 0.78, IVORY)
	_dot(center, radius * 0.64, color)
	for i in 6:
		_dot(center + Vector2.from_angle(TAU * i / 6.0) * radius * 0.4, radius * 0.13, IVORY)
	_dot(center, radius * 0.17, IVORY)


func _draw_one_dot(center: Vector2, radius: float) -> void:
	_dot(center, radius, GREEN)
	_dot(center, radius * 0.88, IVORY)
	for i in 16:
		_dot(center + Vector2.from_angle(TAU * i / 16.0) * radius * 0.76, radius * 0.085, BLUE)
	_dot(center, radius * 0.64, GREEN)
	_dot(center, radius * 0.56, IVORY)
	for i in 8:
		_leaf(center, center + Vector2.from_angle(TAU * i / 8.0) * radius * 0.53, radius * 0.12, RED)
	_dot(center, radius * 0.2, IVORY)
	_dot(center, radius * 0.13, RED)


## A bamboo stalk around (0, 0): two segments, flared at the ends and the joint.
func _draw_stalk(wide: float, tall: float, color: Color) -> void:
	var waist := wide * 0.33
	var flare := wide * 0.5
	var bend := wide * 0.3
	for side: float in [-1.0, 1.0]:
		var inner := side * 0.45
		var outer := side * tall / 2.0
		var shape := PackedVector2Array([
			Vector2(-flare, inner), Vector2(-waist, inner + side * bend),
			Vector2(-waist, outer - side * bend), Vector2(-flare, outer - side * 1.5),
			Vector2(-flare * 0.6, outer), Vector2(flare * 0.6, outer),
			Vector2(flare, outer - side * 1.5), Vector2(waist, outer - side * bend),
			Vector2(waist, inner + side * bend), Vector2(flare, inner),
		])
		draw_colored_polygon(shape, color)
		draw_line(
			Vector2(-waist * 0.25, inner + side * bend),
			Vector2(-waist * 0.25, outer - side * bend), color.lightened(0.62), wide * 0.17, true)


## The 1 of bamboo is a bird on most sets: here a peacock with its tail fanned out.
func _draw_bird() -> void:
	var root := Vector2(1, 36)
	# tail: long feathers ending in eyes, and shorter ones between them
	for i in 11:
		var way := Vector2.from_angle(lerpf(-PI - 0.02, 0.02, i / 10.0))
		var tip := root + way * Vector2(37, 74)
		_leaf(root, tip, 4.6, GREEN)
	for i in 10:
		var way := Vector2.from_angle(lerpf(-PI + 0.14, -0.14, i / 9.0))
		var tip := root + way * Vector2(28, 52)
		_leaf(root, tip, 3.6, RED if i % 2 == 0 else BLUE)
		_dot(tip, 3.4, RED if i % 2 == 0 else BLUE)
		_dot(tip, 1.5, GOLD)
	for i in 11:
		var way := Vector2.from_angle(lerpf(-PI - 0.02, 0.02, i / 10.0))
		var eye := root + way * Vector2(36, 73)
		_dot(eye, 7.0, GREEN)
		_dot(eye, 5.0, GOLD)
		_dot(eye, 3.5, BLUE)
	# perch
	draw_line(Vector2(-36, 58), Vector2(38, 55), GREEN, 5.0, true)
	draw_line(Vector2(-22, 54), Vector2(-22, 61), GREEN, 2.5, true)
	draw_line(Vector2(24, 52), Vector2(24, 59), GREEN, 2.5, true)
	# legs
	draw_line(Vector2(-4, 46), Vector2(-5, 57), RED, 2.6, true)
	draw_line(Vector2(5, 46), Vector2(6, 56), RED, 2.6, true)
	# the bird itself, with a bare edge that sets it off from the tail
	for bare_edge: float in [2.2, 0.0]:
		var color := IVORY if bare_edge > 0.0 else BLUE
		for i in 60:  # from the head down the curved neck into the body
			var t := i / 59.0
			var at := Vector2(-7, -5).bezier_interpolate(Vector2(6, 5), Vector2(-9, 15), Vector2(1, 34), t)
			var wide := lerpf(5.2, 4.4, t / 0.3) if t < 0.3 else lerpf(4.4, 13.5, smoothstep(0.3, 1.0, t))
			_dot(at, wide + bare_edge, color)
		_dot(Vector2(-7, -5), 6.0 + bare_edge, color)
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -9 - bare_edge), Vector2(-20 - bare_edge * 1.5, -2), Vector2(-10, -1 + bare_edge)]), IVORY if bare_edge > 0.0 else ORANGE)
	_dot(Vector2(-7, -5), 6.0, BLUE)
	for i in 3:  # crest: a little fan of beads
		var bead := Vector2(-6, -7) + Vector2.from_angle(-2.05 + i * 0.48) * 13.0
		draw_line(Vector2(-6, -9), bead, IVORY, 4.0, true)
		_dot(bead, 3.8, IVORY)
	for i in 3:
		var bead := Vector2(-6, -7) + Vector2.from_angle(-2.05 + i * 0.48) * 13.0
		draw_line(Vector2(-6, -9), bead, BLUE, 1.6, true)
		_dot(bead, 2.3, RED)
	_dot(Vector2(-8.5, -6), 2.5, IVORY)
	_dot(Vector2(-9, -6), 1.3, INK)
	# scales on the breast, and folded wings
	for spot: Vector2 in [Vector2(0, 21), Vector2(-3, 27.5), Vector2(3.4, 27.5), Vector2(0.5, 34), Vector2(0.5, 41)]:
		_dot(spot, 1.6, GOLD)
	for side: float in [-1.0, 1.0]:
		_leaf(Vector2(1 + side * 9, 26), Vector2(1 + side * 10, 50), 4.6, IVORY)
		_leaf(Vector2(1 + side * 10, 26), Vector2(1 + side * 11, 49), 3.6, GREEN, GOLD)


func _draw_white_dragon() -> void:
	var outer := Rect2(-25, -31, 62, 86)
	draw_rect(outer, BLUE, false, 6.0)
	draw_rect(outer.grow(-9), BLUE, false, 2.5)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			var corner := outer.get_center() + (outer.size / 2 - Vector2(9, 9)) * Vector2(x, y)
			var inward := Vector2(-x, -y)
			draw_colored_polygon(PackedVector2Array([corner, corner + Vector2(inward.x * 13, 0), corner + Vector2(0, inward.y * 13)]), BLUE)


# --- Shapes ---

func _dot(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center, radius, color, true, -1.0, true)


func _ellipse(center: Vector2, radii: Vector2, lean: float, color: Color) -> void:
	var shape := PackedVector2Array()
	for i in 32:
		shape.append(center + (Vector2.from_angle(TAU * i / 32.0) * radii).rotated(lean))
	draw_colored_polygon(shape, color)


## A pointed leaf or petal from `base` to `tip`, with an optional centre line.
func _leaf(base: Vector2, tip: Vector2, wide: float, color: Color, vein := Color.TRANSPARENT) -> void:
	var side := (tip - base).orthogonal().normalized() * wide
	var shape := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		shape.append(base.lerp(tip, t) + side * sin(PI * t))
	for i in range(11, 0, -1):
		var t := i / 12.0
		shape.append(base.lerp(tip, t) - side * sin(PI * t))
	draw_colored_polygon(shape, color)
	if vein.a > 0.0:
		draw_line(base.lerp(tip, 0.12), base.lerp(tip, 0.85), vein, 1.3, true)


## A tapering curve, for grass-like leaves.
func _blade(base: Vector2, bend: Vector2, tip: Vector2, wide: float, color: Color) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		var at := base.lerp(bend, t).lerp(bend.lerp(tip, t), t)
		var along := (bend - base).lerp(tip - bend, t).normalized()
		var side := along.orthogonal() * wide * (0.45 + 0.55 * sin(PI * minf(t * 1.3, 1.0))) * (1.0 - t * t)
		left.append(at + side)
		right.append(at - side)
	for i in 15:
		draw_colored_polygon(PackedVector2Array([left[i], left[i + 1], right[i + 1], right[i]]), color)
	draw_colored_polygon(PackedVector2Array([left[15], tip, right[15]]), color)


# --- Flowers: below the corner character and number ---

func _draw_flower(which: int) -> void:
	match which:
		0: _draw_plum()
		1: _draw_orchid()
		2: _draw_chrysanthemum()
		3: _draw_bamboo_plant()


func _draw_plum() -> void:
	var bark := Color("6b4530")
	draw_polyline(PackedVector2Array([Vector2(-40, 57), Vector2(-20, 40), Vector2(-4, 34), Vector2(14, 12), Vector2(33, -14)]), bark, 5.5, true)
	draw_polyline(PackedVector2Array([Vector2(-20, 40), Vector2(-28, 18), Vector2(-24, -4)]), bark, 4.0, true)
	draw_polyline(PackedVector2Array([Vector2(-4, 34), Vector2(18, 42), Vector2(36, 38)]), bark, 3.5, true)
	for bud: Vector2 in [Vector2(-24, -8), Vector2(38, 36), Vector2(-39, 34)]:
		_dot(bud, 5, Color("c2326a"))
	draw_line(Vector2(-27, 30), Vector2(-37, 34), bark, 2.5, true)
	for spot: Vector3 in [Vector3(8, 16, 1.45), Vector3(-25, 10, 0.95), Vector3(29, -12, 0.9), Vector3(14, 46, 0.8)]:
		var center := Vector2(spot.x, spot.y)
		for i in 5:
			var way := Vector2.from_angle(TAU * i / 5.0 - PI / 2)
			_dot(center + way * 9.5 * spot.z, 7.8 * spot.z, Color("e0457b"))
			_dot(center + way * 10.5 * spot.z, 5.0 * spot.z, Color("f07ba3"))
		for i in 10:
			var way := Vector2.from_angle(TAU * i / 10.0)
			draw_line(center, center + way * 7.5 * spot.z, IVORY, 1.0 * spot.z, true)
			_dot(center + way * 7.5 * spot.z, 1.2 * spot.z, GOLD)
		_dot(center, 3.2 * spot.z, GOLD)


func _draw_orchid() -> void:
	var base := Vector2(-2, 59)
	for leaf: Array in [
		[Vector2(-20, -4), Vector2(-43, 22), 3.6, GREEN.darkened(0.15)], [Vector2(26, 0), Vector2(44, 34), 3.6, GREEN.darkened(0.15)],
		[Vector2(-24, 22), Vector2(-42, 50), 3.4, GREEN], [Vector2(20, 28), Vector2(38, 56), 3.4, GREEN],
		[Vector2(-12, 6), Vector2(-24, -16), 3.8, Color("2f9560")],
	]:
		_blade(base, leaf[0], leaf[1], leaf[2], leaf[3])
	draw_polyline(PackedVector2Array([base, Vector2(3, 34), Vector2(10, 12), Vector2(20, -8)]), Color("4f9a3d"), 2.8, true)
	draw_line(Vector2(5, 28), Vector2(-9, 20), Color("4f9a3d"), 2.2, true)
	for bloom: Vector3 in [Vector3(18, -4, 1.25), Vector3(-10, 19, 0.85)]:
		var heart := Vector2(bloom.x, bloom.y)
		for i in 5:
			_leaf(heart, heart + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 20 * bloom.z, 5.4 * bloom.z, Color("8e4bb8"), Color("c79be0"))
		_leaf(heart, heart + Vector2(0, 11) * bloom.z, 4.2 * bloom.z, Color("e58fc4"))
		_dot(heart, 3.2 * bloom.z, GOLD)


func _draw_chrysanthemum() -> void:
	draw_line(Vector2(0, 24), Vector2(2, 61), GREEN, 4.0, true)
	for leaf: Array in [[Vector2(1, 52), Vector2(-32, 50)], [Vector2(1, 54), Vector2(34, 46)]]:
		_leaf(leaf[0], leaf[1], 7.0, GREEN, Color("6fb98a"))
	var middle := Vector2(0, 11)
	for ring: Array in [[20, 34, 3.6, Color("c97a0c"), 0.0], [18, 27, 3.4, Color("e59a18"), 0.5], [14, 20, 3.2, Color("f5bd2c"), 0.0], [9, 12, 2.8, Color("fbd75c"), 0.5]]:
		for i: int in ring[0]:
			_leaf(middle, middle + Vector2.from_angle(TAU * (i + ring[4]) / ring[0]) * ring[1], ring[2], ring[3])
	_dot(middle, 3.5, Color("b8650a"))


func _draw_bamboo_plant() -> void:
	var cane := Color("4f9a3d")
	for stem: Array in [[-16.0, -16.0, 8.0], [12.0, -24.0, 9.0]]:
		var top: float = stem[1]
		while top < 58.0:
			var bottom := minf(top + 21.0, 60.0)
			draw_line(Vector2(stem[0], top + 1.2), Vector2(stem[0], bottom - 1.2), cane, stem[2], true)
			draw_line(Vector2(stem[0] - 1.5, top + 3), Vector2(stem[0] - 1.5, bottom - 3), cane.lightened(0.45), 1.8, true)
			draw_line(Vector2(stem[0] - stem[2] * 0.62, bottom), Vector2(stem[0] + stem[2] * 0.62, bottom), cane.darkened(0.35), 1.8, true)
			top += 21.0
	for leaf: Array in [
		[Vector2(12, -3), Vector2(42, -18)], [Vector2(12, -3), Vector2(43, 4)], [Vector2(12, -3), Vector2(34, 18)],
		[Vector2(-16, 5), Vector2(-42, -10)], [Vector2(-16, 5), Vector2(-43, 12)], [Vector2(-16, 5), Vector2(-36, 26)],
		[Vector2(12, 39), Vector2(41, 30)], [Vector2(12, 39), Vector2(40, 50)], [Vector2(-16, 47), Vector2(-42, 42)],
	]:
		_leaf(leaf[0], leaf[1], 4.8, GREEN, Color("6fb98a"))


# --- Seasons: drawn around (0, -32) ---

func _draw_season(which: int) -> void:
	var middle := Vector2(0, -32)
	match which:
		0:  # Spring: a new sprout
			_ellipse(Vector2(0, -7), Vector2(27, 6), 0.0, Color("7a5236"))
			draw_line(Vector2(0, -8), Vector2(0, -34), Color("5fae3a"), 4.5, true)
			_leaf(Vector2(0, -28), Vector2(-36, -52), 10.0, Color("6cc044"), Color("b5e39a"))
			_leaf(Vector2(0, -28), Vector2(36, -52), 10.0, Color("5fae3a"), Color("b5e39a"))
			_leaf(Vector2(0, -32), Vector2(0, -58), 5.0, Color("8ad45f"))
		1:  # Summer: blazing sun
			for i in 16:
				var ray := Vector2.from_angle(TAU * i / 16.0)
				var side := ray.orthogonal() * 4.0
				draw_colored_polygon(PackedVector2Array([middle + ray * 16 + side, middle + ray * (28 if i % 2 == 0 else 23), middle + ray * 16 - side]), ORANGE)
			_dot(middle, 16.5, Color("f2a51d"))
			_dot(middle, 12, Color("fbc84a"))
		2:  # Autumn: a red maple leaf
			var red := Color("c8401c")
			var stem := Vector2(0, -19)
			draw_line(stem, Vector2(3, -3), Color("8a3a14"), 3.0, true)
			for lobe: Vector3 in [Vector3(-184, 27, 5), Vector3(4, 27, 5), Vector3(-138, 35, 7.5), Vector3(-42, 35, 7.5), Vector3(-90, 40, 8.5)]:
				_leaf(stem, stem + Vector2.from_angle(deg_to_rad(lobe.x)) * lobe.y, lobe.z, red, Color("f0a052"))
		3:  # Winter: a snowflake
			var ice := Color("3d8fd1")
			for i in 6:
				var arm := Vector2.from_angle(TAU * i / 6.0 - PI / 2)
				draw_line(middle, middle + arm * 28, ice, 3.2, true)
				for turn: float in [-0.8, 0.8]:
					draw_line(middle + arm * 17, middle + arm * 17 + arm.rotated(turn) * 10, ice, 2.8, true)
					draw_line(middle + arm * 9, middle + arm * 9 + arm.rotated(turn) * 6, ice, 2.4, true)
