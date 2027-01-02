extends Node2D
## Draws the pictures on the fancy tile backs, 190 x 250 each. All original.

const SIZE := Vector2(190, 250)
const GOLD := Color("e9b949")
const LINEN := 38.0  # threads across a card
const FOAM := Color("f4efdf")

var back := ""
var _luck := RandomNumberGenerator.new()


func _draw() -> void:
	_luck.seed = 7
	match back:
		"flecks": _flecks()
		"Clear glitter": _resin(Color("f6f4ec"), Color("cfdde0"), [Color.WHITE, Color("ffe9a8"), Color("b8f0ff"), Color("ffc9ec")])
		"Ruby glitter": _resin(Color("d02a4c"), Color("4a0718"), [Color("ffd9a0"), Color("ff8fa3"), Color.WHITE])
		"Ocean glitter": _resin(Color("1fa0b8"), Color("072a52"), [Color("c9fff4"), Color("7fd8ff"), GOLD])
		"Koi pond": _koi_pond()
		"Dragon": _dragon()
		"Lanterns": _lanterns()
		"Great wave": _wave()
		"Blossoms": _blossoms()
		"Crane": _crane()
		"Mountains": _mountains()
		"Jade": _jade()
		"Night sky": _night_sky()
		"Playing card": _playing_card()


# --- Tools ---

func _fade(top: Color, bottom: Color, from := 0.0, to := 250.0) -> void:
	draw_polygon(PackedVector2Array([Vector2(0, from), Vector2(190, from), Vector2(190, to), Vector2(0, to)]), PackedColorArray([top, top, bottom, bottom]))


## A flowing line through all the points.
func _flow(points: Array, closed := false, steps := 10) -> PackedVector2Array:
	var line := PackedVector2Array()
	var n := points.size()
	for i in (n if closed else n - 1):
		var a: Vector2 = points[posmod(i - 1, n) if closed else maxi(i - 1, 0)]
		var b: Vector2 = points[i]
		var c: Vector2 = points[(i + 1) % n]
		var d: Vector2 = points[(i + 2) % n if closed else mini(i + 2, n - 1)]
		for k in steps:
			line.append(b.cubic_interpolate(c, a, d, k / float(steps)))
	if not closed:
		line.append(points[n - 1])
	return line


func _shape(points: Array, color: Color) -> void:
	draw_colored_polygon(_flow(points, true), color)


## A line that swells and thins; `widths` are spread evenly along it.
func _brush(line: PackedVector2Array, widths: Array, color: Color) -> void:
	for i in line.size():
		var wide := _width(widths, i / float(line.size() - 1))
		draw_circle(line[i], wide / 2, color)
		if i > 0:
			var before := _width(widths, (i - 1) / float(line.size() - 1))
			var side := (line[i] - line[i - 1]).orthogonal().normalized()
			if side.length() > 0.5 and wide + before > 0.05:
				draw_colored_polygon(PackedVector2Array([line[i - 1] + side * (before / 2 + 0.01), line[i] + side * (wide / 2 + 0.01), line[i] - side * (wide / 2 + 0.01), line[i - 1] - side * (before / 2 + 0.01)]), color)


func _width(widths: Array, along: float) -> float:
	var at := along * (widths.size() - 1)
	var i := mini(int(at), widths.size() - 2)
	return lerpf(widths[i], widths[i + 1], at - i)


func _oval(at: Vector2, size: Vector2, turn: float, color: Color) -> void:
	draw_set_transform(at, turn, size)
	draw_circle(Vector2.ZERO, 1.0, color)
	draw_set_transform(Vector2.ZERO)


func _glow(at: Vector2, radius: float, color: Color) -> void:
	for i in 14:
		draw_circle(at, radius * (1.0 - i / 14.0), Color(color, color.a / 9.0))


func _flower(at: Vector2, big: float, turn: float, petal: Color, heart: Color) -> void:
	for i in 5:
		var way := Vector2.from_angle(turn + TAU * i / 5)
		_oval(at + way * big * 0.55, Vector2(big * 0.5, big * 0.42), turn + TAU * i / 5, petal)
		_oval(at + way * big * 0.34, Vector2(big * 0.26, big * 0.12), turn + TAU * i / 5, heart.lerp(petal, 0.45))
	draw_circle(at, big * 0.17, heart)
	for i in 5:
		var way := Vector2.from_angle(turn + TAU * (i + 0.5) / 5)
		draw_line(at, at + way * big * 0.42, heart, big * 0.05, true)
		draw_circle(at + way * big * 0.42, big * 0.06, GOLD)


## A small cloud of two curls and a tail.
func _cloud(at: Vector2, big: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var line := []
		for k in 20:
			var t := k / 19.0
			line.append(at + Vector2(side * (9 + cos(PI + t * TAU * 1.3) * lerpf(9, 2, t)), sin(PI + t * TAU * 1.3) * lerpf(9, 2, t)) * big)
		_brush(PackedVector2Array(line), [2.4 * big, 2.0 * big, 1.6 * big], color)
		_brush(_flow([at + Vector2(side * 9, 9) * big, at + Vector2(side * 22, 9) * big, at + Vector2(side * 34, 5) * big]), [2.2 * big, 0.4], color)


# --- The backs ---

func _resin(light: Color, deep: Color, flecks: Array) -> void:
	_fade(light.lerp(deep, 0.35), deep)
	_glow(Vector2(60, 70), 120, Color(light, 0.75))
	_glow(Vector2(140, 200), 80, Color(light, 0.45))
	for i in 900:  # deep, dim flecks first, then bright ones near the top
		var near := i / 900.0
		var at := Vector2(_luck.randf() * 190, _luck.randf() * 250)
		var big := _luck.randf_range(0.6, 1.4) + near * near * 2.2 * _luck.randf()
		var color: Color = flecks[_luck.randi() % flecks.size()]
		color.a = lerpf(0.18, 0.95, near) * _luck.randf_range(0.4, 1.0)
		var turn := _luck.randf() * TAU
		var points := PackedVector2Array()
		for k in 6:
			points.append(at + Vector2.from_angle(turn + TAU * k / 6) * big)
		draw_colored_polygon(points, color)
	for i in 9:
		var at := Vector2(_luck.randf_range(12, 178), _luck.randf_range(12, 238))
		var big := _luck.randf_range(4, 8)
		for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			_brush(PackedVector2Array([at - way * big, at, at + way * big]), [0.0, 1.6, 0.0], Color(1, 1, 1, 0.95))
		_glow(at, big * 0.8, Color(1, 1, 1, 0.5))


## Glitter that hangs in the resin, repeating at the edges.
func _flecks() -> void:
	var colors := [Color.WHITE, Color("ffe9a8"), Color("b8f0ff"), Color("ffc9ec")]
	for i in 210:
		var middle := Vector2(_luck.randf() * 190, _luck.randf() * 250)
		var big := _luck.randf_range(0.7, 2.6)
		var turn := _luck.randf() * TAU
		var color: Color = colors[i % 4]
		color.a = _luck.randf_range(0.55, 1.0)
		for shift: Vector2 in [Vector2.ZERO, Vector2(190, 0), Vector2(-190, 0), Vector2(0, 250), Vector2(0, -250)]:
			var points := PackedVector2Array()
			for k in 6:
				points.append(middle + shift + Vector2.from_angle(turn + TAU * k / 6) * big)
			draw_colored_polygon(points, color)


func _koi_pond() -> void:
	_fade(Color("12616b"), Color("08323f"))
	for ring: Array in [[Vector2(45, 62), 5], [Vector2(150, 192), 5], [Vector2(118, 40), 3]]:
		for i in ring[1]:
			draw_arc(ring[0], 12 + i * 11, 0, TAU, 60, Color(0.7, 0.95, 0.95, 0.30 - i * 0.05), 1.3, true)
	for pad: Array in [[Vector2(160, 30), 27.0, 2.4], [Vector2(22, 208), 31.0, -0.7], [Vector2(62, 236), 19.0, -1.6], [Vector2(182, 128), 17.0, 3.0]]:
		_pad(pad[0], pad[1], pad[2])
	_koi(_flow([Vector2(62, 42), Vector2(78, 72), Vector2(72, 106), Vector2(48, 132), Vector2(40, 156)]), Color("f3632b"), Color("fff6ea"))
	_koi(_flow([Vector2(134, 214), Vector2(112, 190), Vector2(112, 156), Vector2(134, 130), Vector2(138, 104)]), Color("fff6ea"), Color("e2442b"))
	_flower(Vector2(152, 34), 15, 0.4, Color("f7a8c4"), Color("d94f86"))
	_flower(Vector2(28, 202), 17, 1.0, Color("fbd3e0"), Color("e0709b"))


func _pad(at: Vector2, radius: float, notch: float) -> void:
	_oval(at + Vector2(3, 5), Vector2.ONE * radius, 0, Color(0, 0, 0, 0.25))
	var rim := PackedVector2Array([at])
	for k in 33:
		rim.append(at + Vector2.from_angle(notch + 0.25 + (TAU - 0.5) * k / 32) * radius)
	draw_colored_polygon(rim, Color("3b9154"))
	for k in 9:
		var way := Vector2.from_angle(notch + 0.4 + (TAU - 0.8) * k / 8)
		draw_line(at, at + way * radius * 0.88, Color("6dbb72"), 1.0, true)


func _koi(line: PackedVector2Array, body: Color, spots: Color) -> void:
	var shadow := PackedVector2Array()
	for p in line:
		shadow.append(p + Vector2(6, 9))
	var widths := [15, 25, 27, 23, 15, 7, 3]
	_brush(shadow, widths, Color(0, 0.08, 0.1, 0.28))
	var fin := Color(body.lerp(Color.WHITE, 0.35), 0.85)
	for part: Array in [[0.24, 23.0, 1.0], [0.6, 13.0, 0.8]]:
		var i := int(part[0] * (line.size() - 1))
		var ahead := (line[i + 1] - line[i]).normalized()
		for side: float in [-1.0, 1.0]:
			var out := ahead.orthogonal() * side
			var root := line[i] + out * _width(widths, part[0]) * 0.4
			_shape([root - ahead * 4, root + out * part[1] * 0.8 + ahead * 5, root + out * part[1] + ahead * 13, root + out * part[1] * 0.4 + ahead * 12, root + ahead * 6], fin)
	var tail := line[line.size() - 1]
	var away := (tail - line[line.size() - 5]).normalized()
	for side: float in [-1.0, 1.0]:
		var out := away.orthogonal() * side
		_shape([tail - away * 4, tail + away * 12 + out * 7, tail + away * 31 + out * 15, tail + away * 25 + out * 4, tail + away * 10], fin)
	_brush(line, widths, body)
	for spot: Array in [[0.06, 7.0, -0.1], [0.26, 10.0, 0.22], [0.48, 9.0, -0.2], [0.68, 5.5, 0.1]]:
		var i := int(spot[0] * (line.size() - 1))
		var ahead := (line[mini(i + 1, line.size() - 1)] - line[i]).normalized()
		_oval(line[i] + ahead.orthogonal() * spot[2] * 25, Vector2(spot[1] * 1.15, spot[1] * 0.78), ahead.angle(), spots)
	_brush(line.slice(8, line.size() - 6), [0.5, 2.6, 2.0, 0.5], body.lightened(0.3).lerp(spots, 0.25))
	var nose := (line[0] - line[2]).normalized()
	for side: float in [-1.0, 1.0]:
		var out := nose.orthogonal() * side
		draw_circle(line[0] + out * 5.4 + nose * 1.5, 1.9, Color("1b1b22"))
		draw_circle(line[0] + out * 5.0 + nose * 2.1, 0.6, Color.WHITE)
		_brush(_flow([line[0] + out * 3 + nose * 7, line[0] + out * 7 + nose * 11, line[0] + out * 10 + nose * 10]), [1.4, 0.4], body)


func _dragon() -> void:
	_fade(Color("8c1420"), Color("4e0812"))
	for spot: Array in [[Vector2(38, 34), 0.8], [Vector2(152, 226), 0.85], [Vector2(28, 224), 0.6], [Vector2(168, 118), 0.55]]:
		_cloud(spot[0], spot[1], Color(GOLD, 0.45))
	var line := _flow([Vector2(108, 66), Vector2(142, 84), Vector2(140, 116), Vector2(98, 126), Vector2(54, 136), Vector2(44, 168), Vector2(78, 188), Vector2(118, 184), Vector2(132, 206), Vector2(112, 228), Vector2(84, 230)], false, 14)
	var widths := [17, 22, 24, 25, 25, 24, 22, 18, 13, 7, 2]
	var last := line.size() - 1
	for i in range(4, last - 6, 4):  # spines along the back
		var ahead := (line[i + 1] - line[i - 1]).normalized()
		var out := ahead.orthogonal() * -1.0
		var wide := _width(widths, i / float(last)) / 2
		draw_colored_polygon(PackedVector2Array([line[i] + out * (wide - 2) - ahead * 4, line[i] + out * (wide + 6) + ahead * 4, line[i] + out * (wide - 2) + ahead * 4]), Color("f08a2c"))
	for leg: Array in [[0.24, -1.0], [0.36, 1.0], [0.60, 1.0], [0.72, -1.0]]:
		_claw(line, widths, leg[0], leg[1])
	_brush(line, widths.map(func(w: float) -> float: return w + 2.4), Color("5a2a08"))
	_brush(line, widths, GOLD)
	for i in range(3, last - 5, 3):  # scales and belly bands
		var ahead := (line[i + 1] - line[i - 1]).normalized()
		var side := ahead.orthogonal()
		var wide := _width(widths, i / float(last)) / 2
		for row in 3:
			var at := line[i] - side * wide * (0.72 - row * 0.46) + ahead * (1.6 if row == 1 else 0.0)
			draw_arc(at, wide * 0.27, ahead.angle() - 1.4, ahead.angle() + 1.4, 8, Color("a8661a"), 1.1, true)
		draw_line(line[i] + side * wide * 0.52, line[i] + side * wide * 0.96, Color("fff0bd"), 1.8, true)
	for tip: Vector2 in [Vector2(60, 220), Vector2(56, 232), Vector2(64, 242)]:
		_brush(_flow([Vector2(88, 230), Vector2(76, 229).lerp(tip, 0.2), tip]), [4, 5, 0.3], Color("f08a2c"))
	# the head looks left, toward a pearl
	for hair: Array in [[Vector2(134, 34), 0.0], [Vector2(146, 46), 3.0], [Vector2(148, 60), 6.0], [Vector2(140, 26), -3.0]]:
		_brush(_flow([Vector2(100, 58), Vector2(120, 50 + hair[1]), hair[0]]), [7, 6, 0.3], Color("f08a2c"))
	for horn: Array in [[Vector2(98, 48), Vector2(114, 32), Vector2(126, 12)], [Vector2(90, 46), Vector2(98, 28), Vector2(104, 8)]]:
		_brush(_flow(horn), [6, 4, 0.8], Color("fff0bd"))
	var dark := Color("5a2a08")
	var jaw := [Vector2(104, 74), Vector2(84, 84), Vector2(62, 86), Vector2(56, 80), Vector2(70, 76), Vector2(88, 68)]
	var top := [Vector2(114, 66), Vector2(108, 46), Vector2(92, 41), Vector2(80, 49), Vector2(62, 52), Vector2(48, 51), Vector2(41, 58), Vector2(45, 67), Vector2(60, 69), Vector2(80, 70), Vector2(98, 76)]
	for part: Array in [jaw, top]:
		var outline := _flow(part, true)
		outline.append(outline[0])
		draw_polyline(outline, dark, 3.4, true)
	_shape(jaw, GOLD.darkened(0.12))
	_shape([Vector2(92, 72), Vector2(74, 78), Vector2(60, 79), Vector2(58, 70), Vector2(78, 68)], Color("7a0d18"))
	_brush(_flow([Vector2(82, 75), Vector2(66, 76), Vector2(52, 82)]), [4, 3.4, 0.6], Color("ff6b5a"))
	_shape(top, GOLD)
	for tooth: Vector2 in [Vector2(50, 67), Vector2(59, 68), Vector2(68, 69)]:
		draw_colored_polygon(PackedVector2Array([tooth, tooth + Vector2(5, 0), tooth + Vector2(2.2, 6)]), Color.WHITE)
	_oval(Vector2(86, 53), Vector2(6, 4.6), -0.2, Color.WHITE)
	draw_circle(Vector2(84.5, 53.4), 2.7, Color("1b1b22"))
	_brush(_flow([Vector2(76, 48), Vector2(86, 44), Vector2(98, 47)]), [1, 4, 1], Color("f08a2c"))
	draw_circle(Vector2(49, 57), 1.8, dark)
	for whisker: Array in [[Vector2(46, 62), Vector2(30, 70), Vector2(24, 92), Vector2(36, 104)], [Vector2(50, 52), Vector2(38, 38), Vector2(48, 22), Vector2(62, 22)]]:
		_brush(_flow(whisker), [2.6, 2, 0.5], Color("fff0bd"))
	for beard: Vector2 in [Vector2(70, 102), Vector2(80, 104), Vector2(90, 100)]:
		_brush(_flow([Vector2(84, 82), Vector2(82, 92).lerp(beard, 0.3), beard]), [5, 3, 0.3], Color("f08a2c"))
	_glow(Vector2(20, 54), 20, Color(1, 0.85, 0.5, 0.7))
	draw_circle(Vector2(20, 54), 8, Color("fff3d6"))
	draw_circle(Vector2(18, 52), 3, Color.WHITE)


func _claw(line: PackedVector2Array, widths: Array, along: float, side: float) -> void:
	var i := int(along * (line.size() - 1))
	var ahead := (line[i + 1] - line[i - 1]).normalized()
	var out := ahead.orthogonal() * side
	var hip := line[i] + out * _width(widths, along) * 0.3
	var knee := hip + out * 16 - ahead * 5
	var foot := knee + out * 6 - ahead * 11
	_brush(_flow([hip, knee, foot]), [13, 9, 6], Color("5a2a08"))
	_brush(_flow([hip, knee, foot]), [11, 7, 4.4], GOLD)
	for k in 4:
		var way := (-ahead).rotated((k - 1.5) * 0.6 + side * 0.2)
		_brush(PackedVector2Array([foot, foot + way * 6, foot + way * 11]), [3.4, 2.8, 0.3], Color("fff0bd"))


func _lanterns() -> void:
	_fade(Color("131a44"), Color("5a2a52"))
	for i in 60:
		draw_circle(Vector2(_luck.randf() * 190, _luck.randf() * 170), _luck.randf_range(0.4, 1.1), Color(1, 1, 0.9, _luck.randf_range(0.3, 0.9)))
	_glow(Vector2(150, 38), 34, Color(1, 0.95, 0.8, 0.35))
	draw_circle(Vector2(150, 38), 17, Color("fdf1cf"))
	for part: Array in [[Vector2(30, 92), 0.42], [Vector2(168, 104), 0.38], [Vector2(102, 74), 0.5]]:
		_lantern(part[0], part[1], 0.65)
	_lantern(Vector2(58, 142), 1.0, 1.0)
	_lantern(Vector2(134, 176), 0.86, 1.0)
	_shape([Vector2(-10, 262), Vector2(-10, 226), Vector2(30, 218), Vector2(70, 232), Vector2(120, 238), Vector2(160, 226), Vector2(200, 232), Vector2(200, 262)], Color("1b1230"))


func _lantern(at: Vector2, big: float, bright: float) -> void:
	_glow(at, 62 * big, Color(1, 0.55, 0.2, 0.5 * bright))
	var red := Color("b01f22").lerp(Color("e63a2c"), bright)
	draw_line(at - Vector2(0, 27) * big, at - Vector2(0, 40) * big, GOLD, 1.6 * big, true)
	_oval(at, Vector2(31, 25) * big, 0, red.darkened(0.15))
	_oval(at, Vector2(23, 24.5) * big, 0, red.lerp(Color("ff8a3a"), 0.35))
	_oval(at, Vector2(12, 24) * big, 0, red.lerp(Color("ffc860"), 0.6))
	for reach: float in [31.0, 22.0, 11.0]:
		var line := PackedVector2Array()
		for k in 25:
			line.append(at + Vector2(cos(TAU * k / 24) * reach, sin(TAU * k / 24) * 25) * big)
		draw_polyline(line, Color("8c1420"), 1.1 * big, true)
	for y: float in [-1.0, 1.0]:
		draw_rect(Rect2(at + Vector2(-12, y * 25 - 3) * big, Vector2(24, 6) * big), GOLD)
	for x: float in [-4.0, 0.0, 4.0]:
		_brush(PackedVector2Array([at + Vector2(x * 0.5, 28) * big, at + Vector2(x, 48) * big]), [1.8 * big, 1.4 * big], GOLD)
	draw_circle(at + Vector2(0, 31) * big, 3 * big, Color("e63a2c"))


func _wave() -> void:
	_fade(Color("d8c391"), Color("ecdcb4"))
	draw_circle(Vector2(142, 58), 24, Color("d9482f"))
	# a far mountain, between the swells
	draw_colored_polygon(PackedVector2Array([Vector2(92, 176), Vector2(134, 128), Vector2(142, 128), Vector2(186, 176)]), Color("5f7f9c"))
	draw_colored_polygon(PackedVector2Array([Vector2(119, 145), Vector2(134, 128), Vector2(142, 128), Vector2(158, 145), Vector2(149, 142), Vector2(143, 149), Vector2(136, 141), Vector2(129, 148)]), FOAM)
	var deep := Color("16365c")
	_shape([Vector2(70, 190), Vector2(110, 170), Vector2(150, 178), Vector2(210, 158), Vector2(210, 262), Vector2(60, 262)], Color("3f7ba6"))
	# the great wave rises on the left and curls over to the right
	var back_edge := _flow([Vector2(-14, 120), Vector2(8, 74), Vector2(44, 44), Vector2(84, 42), Vector2(112, 62), Vector2(118, 88)])
	var inside := _flow([Vector2(118, 88), Vector2(100, 78), Vector2(80, 82), Vector2(66, 104), Vector2(66, 140), Vector2(84, 176), Vector2(120, 206), Vector2(170, 214), Vector2(204, 204)])
	var body := back_edge.duplicate()
	body.append_array(inside.slice(1))
	body.append_array(PackedVector2Array([Vector2(204, 262), Vector2(-14, 262)]))
	draw_colored_polygon(body, deep)
	for i in 6:  # stripes following the curl
		var t := 0.12 + i * 0.145
		var stripe := []
		for k in 9:
			var along := k / 8.0
			var a := inside[int(lerpf(3, inside.size() - 14, along))]
			var b := Vector2(-14, lerpf(96, 262, along))
			stripe.append(a.lerp(b, t))
		_brush(_flow(stripe), [1.5, 5.5 - i * 0.4, 6.0 - i * 0.4, 3.5, 1.0], Color("4f93bd") if i % 2 == 0 else Color("a9d0de"))
	var crest := _flow([Vector2(0, 92), Vector2(20, 60), Vector2(48, 42), Vector2(84, 40), Vector2(112, 60), Vector2(119, 88)])
	_brush(crest, [3, 9, 14, 16, 13, 5], FOAM)
	for i in range(8, crest.size(), 3):  # fingers of foam reaching down
		var ahead := (crest[i] - crest[i - 1]).normalized()
		var down := ahead.orthogonal()
		var reach := 10.0 + 7.0 * sin(i * 1.7) + i * 0.12
		var tip := crest[i] + down * reach + ahead * 5
		_brush(_flow([crest[i], crest[i] + down * reach * 0.6, tip, tip + ahead * 4 - down * 3]), [6, 4.4, 3, 1], FOAM)
		draw_circle(tip + ahead * 5 + down * 3, 1.3, FOAM)
	for i in 26:
		var at := Vector2(_luck.randf_range(92, 152), _luck.randf_range(74, 122))
		draw_circle(at, _luck.randf_range(0.6, 1.8), Color(FOAM, 0.95))
	_shape([Vector2(-14, 214), Vector2(24, 196), Vector2(60, 212), Vector2(96, 232), Vector2(140, 226), Vector2(204, 236), Vector2(204, 264), Vector2(-14, 264)], Color("2b5f8c"))
	_brush(_flow([Vector2(-14, 214), Vector2(24, 196), Vector2(60, 212), Vector2(96, 232), Vector2(140, 226), Vector2(204, 236)]), [5, 8, 6, 4, 6, 4], FOAM)


func _blossoms() -> void:
	_fade(Color("bfe0ea"), Color("f7e3e6"))
	var bark := Color("4c3230")
	_brush(_flow([Vector2(-8, 214), Vector2(36, 184), Vector2(64, 142), Vector2(104, 112), Vector2(146, 66), Vector2(198, 44)]), [15, 13, 10, 7, 5, 2], bark)
	_brush(_flow([Vector2(60, 148), Vector2(70, 104), Vector2(56, 66), Vector2(66, 30)]), [7, 5, 3, 1], bark)
	_brush(_flow([Vector2(98, 116), Vector2(134, 126), Vector2(158, 154), Vector2(172, 160)]), [5, 4, 2.4, 1], bark)
	for spot: Array in [[56, 66, 19], [72, 36, 14], [40, 88, 12], [74, 106, 16], [106, 106, 20], [142, 72, 19], [166, 48, 15], [122, 86, 12], [140, 128, 15], [164, 156, 17], [40, 178, 17], [18, 200, 13], [182, 66, 11]]:
		_flower(Vector2(spot[0], spot[1]), spot[2], spot[0], [Color("f9b4cb"), Color("fcd3e0"), Color("f592b4")][int(spot[0]) % 3], Color("c93b6d"))
	for i in 12:
		_oval(Vector2(_luck.randf_range(14, 180), _luck.randf_range(166, 244)), Vector2(4.4, 2.8), _luck.randf() * TAU, Color("f592b4", 0.8))


func _crane() -> void:
	_fade(Color("0f3f4e"), Color("1d6a6c"))
	draw_circle(Vector2(118, 82), 50, Color("e2583a"))
	for spot: Array in [[Vector2(40, 38), 0.7], [Vector2(150, 142), 0.8], [Vector2(36, 168), 0.6]]:
		_cloud(spot[0], spot[1], Color(GOLD, 0.8))
	var ink := Color("1c232b")
	# far wing, body, near wing
	for i in 7:
		var tip := Vector2(150, 24).lerp(Vector2(172, 84), i / 6.0)
		_brush(_flow([Vector2(98, 118), Vector2(126, 82).lerp(tip, 0.25), tip]), [9, 9, 1], ink if i < 5 and i % 2 == 0 else FOAM.darkened(0.12))
	for i in 9:
		var tip := Vector2(34, 44).lerp(Vector2(22, 128), i / 8.0)
		_brush(_flow([Vector2(92, 122), Vector2(64, 86).lerp(tip, 0.3), tip]), [10, 11, 1], ink if i % 2 == 0 else FOAM.darkened(0.06))
	_brush(_flow([Vector2(96, 116), Vector2(76, 96), Vector2(52, 78), Vector2(42, 62)]), [20, 24, 15, 3], FOAM)
	_brush(_flow([Vector2(100, 114), Vector2(122, 90), Vector2(140, 66), Vector2(146, 48)]), [18, 20, 12, 3], FOAM)
	_brush(_flow([Vector2(84, 148), Vector2(94, 128), Vector2(108, 114), Vector2(118, 104)]), [9, 22, 19, 8], FOAM)
	for x: float in [-3.0, 3.0]:
		_brush(_flow([Vector2(86 + x, 146), Vector2(70 + x, 178), Vector2(56 + x * 1.6, 212)]), [3, 2, 1.4], ink)
	_brush(_flow([Vector2(84, 142), Vector2(72, 152), Vector2(64, 164)]), [12, 9, 1], ink)
	_brush(_flow([Vector2(116, 106), Vector2(134, 104), Vector2(150, 112), Vector2(166, 108)]), [9, 6.5, 6, 7.5], FOAM)
	_brush(_flow([Vector2(130, 107), Vector2(142, 111), Vector2(154, 113)]), [1, 4, 3], ink)
	_brush(PackedVector2Array([Vector2(168, 107), Vector2(187, 103)]), [3.6, 0.6], GOLD)
	_oval(Vector2(166, 104.6), Vector2(4, 2), -0.2, Color("d9262c"))
	draw_circle(Vector2(168, 108), 0.9, ink)
	_shape([Vector2(-10, 262), Vector2(-10, 232), Vector2(40, 222), Vector2(96, 236), Vector2(150, 224), Vector2(200, 232), Vector2(200, 262)], Color("0c2f3a"))


func _mountains() -> void:
	_fade(Color("f6d9a8"), Color("f2a987"))
	draw_circle(Vector2(128, 62), 20, Color("e8553a"))
	var layers := [Color("c79aa0"), Color("93798f"), Color("5d5c7a"), Color("2f3c57")]
	for i in 4:
		var points := PackedVector2Array([Vector2(-5, 255)])
		var y := 104.0 + i * 36
		for k in 21:
			var x := k * 10.0 - 5
			points.append(Vector2(x, y - absf(sin(x * (0.021 + i * 0.006) + i * 2.1)) * (52 - i * 9) - sin(x * 0.16 + i) * 2.5))
		points.append(Vector2(200, 255))
		draw_colored_polygon(points, layers[i])
		if i < 3:  # mist in the valleys
			var clear := Color(1, 0.92, 0.82, 0)
			var mist := Color(1, 0.92, 0.82, 0.38)
			draw_polygon(PackedVector2Array([Vector2(0, y - 14), Vector2(190, y - 14), Vector2(190, y + 40), Vector2(0, y + 40)]), PackedColorArray([clear, clear, mist, mist]))
	for x: float in [18.0, 34.0, 158.0, 176.0]:
		var base := Vector2(x, 226 - fmod(x, 7))
		for k in 3:
			draw_colored_polygon(PackedVector2Array([base + Vector2(-9 + k * 2, -k * 9), base + Vector2(0, -17 - k * 9), base + Vector2(9 - k * 2, -k * 9)]), Color("1a2438"))
	for bird: Vector2 in [Vector2(52, 48), Vector2(70, 38), Vector2(66, 58)]:
		_brush(_flow([bird + Vector2(-7, -3), bird + Vector2(-3, -4), bird, bird + Vector2(3, -4), bird + Vector2(7, -3)], false, 4), [0.5, 1.8, 1.4, 1.8, 0.5], Color("3b3246"))


func _jade() -> void:
	_fade(Color("4fae83"), Color("23795a"))
	for i in 60:  # cloudy stone
		_glow(Vector2(_luck.randf_range(-10, 200), _luck.randf_range(-10, 260)), _luck.randf_range(14, 48), Color("d3f5dc", 0.16) if i % 5 < 3 else Color("0c4a38", 0.16))
	for part: Array in [[7.0, 3.0], [14.0, 1.4]]:
		var box := StyleBoxFlat.new()
		box.draw_center = false
		box.border_color = Color("dff5e2", 0.75)
		box.set_border_width_all(int(part[1]) if part[1] > 2 else 1)
		box.set_corner_radius_all(10)
		draw_style_box(box, Rect2(Vector2.ZERO, SIZE).grow(-part[0]))
	var middle := SIZE / 2
	# a carved ring, the oldest shape in Chinese jade
	for part: Array in [[Vector2(1.5, 3), Color("0c4a38", 0.55)], [Vector2.ZERO, Color("c4ecd0")]]:
		draw_arc(middle + part[0], 39, 0, TAU, 90, part[1], 38, true)
	for edge: float in [57.0, 21.0]:
		draw_arc(middle, edge, 0, TAU, 90, Color("f0fff2"), 2.2, true)
		draw_arc(middle, edge - 3.4 * signf(edge - 39), 0, TAU, 90, Color("3f9a74", 0.8), 1.2, true)
	for ring: Array in [[30.0, 10], [39.0, 14], [48.0, 18]]:
		for k: int in ring[1]:
			var at: Vector2 = middle + Vector2.from_angle(TAU * k / ring[1]) * ring[0]
			draw_circle(at + Vector2(0.6, 1.1), 3.0, Color("3f9a74", 0.8))
			draw_circle(at, 2.7, Color("e3f9e6"))


func _night_sky() -> void:
	_fade(Color("0b1030"), Color("2a1550"))
	for i in 26:
		var t := i / 25.0
		var at := Vector2(lerpf(-10, 200, t), lerpf(214, 30, t) + sin(t * 9) * 10)
		_glow(at, _luck.randf_range(24, 46), Color([Color("7a4fd0"), Color("3f7fe0"), Color("d65fb0")][i % 3], 0.24))
	for i in 340:
		var at := Vector2(_luck.randf() * 190, _luck.randf() * 250)
		draw_circle(at, _luck.randf_range(0.3, 1.0), Color(1, 1, _luck.randf_range(0.8, 1), _luck.randf_range(0.3, 1.0)))
	var stars := [Vector2(34, 60), Vector2(62, 48), Vector2(86, 62), Vector2(110, 74), Vector2(114, 104), Vector2(152, 110), Vector2(154, 78)]
	for pair: Array in [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 3]]:  # the Northern Dipper
		draw_line(stars[pair[0]], stars[pair[1]], Color(1, 0.9, 0.6, 0.55), 1.0, true)
	for at: Vector2 in stars + [Vector2(40, 200), Vector2(140, 206)]:
		_glow(at, 9, Color(1, 0.95, 0.8, 0.6))
		for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			_brush(PackedVector2Array([at - way * 7, at, at + way * 7]), [0.0, 2.2, 0.0], Color("fff7da"))


## The back of a playing card: the same either way up, like a real one.
func _playing_card() -> void:
	_fade(Color("b01c30"), Color("7a0f1e"))
	_glow(Vector2(95, 125), 105, Color("e2485a", 0.5))
	var cream := Color("f6ead0")
	for line: Array in [[18.0, 3.2, cream], [24.0, 1.3, GOLD]]:
		draw_rect(Rect2(Vector2.ONE * line[0], SIZE - Vector2.ONE * line[0] * 2), line[2], false, line[1])
	for half in 2:
		draw_set_transform(SIZE / 2, PI * half)
		for row in 9:  # a trellis, with a small gem at each crossing
			for col in 9:
				var at := Vector2((col - 4) * 19.0, -(row * 12.9) - 0.01)
				if (row + col) % 2 or absf(at.x) > 58 or at.y < -92:
					continue
				for side: float in [-1.0, 1.0]:
					var line := PackedVector2Array()
					for k in 9:
						var t := k / 8.0
						line.append(at + Vector2(side * 19.0 * t, -12.9 * t + sin(t * TAU) * 2.0))
					if absf(line[-1].x) < 58 and line[-1].y > -92:
						draw_polyline(line, Color(GOLD, 0.85), 1.1)
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4), at + Vector2(3, 0), at + Vector2(0, 4), at + Vector2(-3, 0)]), cream)
		draw_set_transform(Vector2.ZERO)
	var middle := SIZE / 2
	for k in 24:
		var way := Vector2.from_angle(TAU * k / 24)
		draw_circle(middle + way * 47, 7.0, GOLD)
		draw_circle(middle + way * 47, 5.2, Color("8a1424"))
		draw_circle(middle + way * 47, 1.8, cream)
	draw_circle(middle, 46, GOLD)
	draw_circle(middle, 43.5, Color("8f1526"))
	draw_arc(middle, 39, 0, TAU, 90, cream, 1.0)
	for k in 8:
		var way := Vector2.from_angle(TAU * k / 8 + PI / 8)
		_brush(_flow([middle + way * 9, middle + way * 22 + way.orthogonal() * 5, middle + way * 36]), [0.6, 2.6, 0.6], GOLD)
		draw_circle(middle + way * 33 + way.orthogonal() * 6, 1.6, GOLD)
	for k in 4:
		var turn := k * PI / 2
		var at := middle + Vector2(0, -25).rotated(turn)
		var line := PackedVector2Array()
		for i in 50:
			var t := TAU * i / 50.0
			var p := Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))) / 17.0
			if k % 2:
				p = Vector2(p.x * 0.92, -p.y * 0.92)
			line.append(at + (p * 9.5).rotated(turn))
		if k % 2:  # a spade's foot
			draw_colored_polygon(PackedVector2Array([at, at + Vector2(-4, 11).rotated(turn), at + Vector2(4, 11).rotated(turn)]), cream)
		draw_colored_polygon(line, cream)
	draw_circle(middle, 7.5, GOLD)
	draw_circle(middle, 4.8, cream)
	_linen()


## The pressed threads of a playing card, as on the linen tiles: a groove both ways, each
## with a bright edge beside it.
func _linen() -> void:
	var step := 190.0 / LINEN
	for k in range(-int(250 / step) - 1, int(440 / step) + 2):
		for side: float in [-1.0, 1.0]:
			var from := Vector2(k * step, 0)
			var to := from + Vector2(250 * side, 250)
			draw_line(from, to, Color(0.16, 0.0, 0.03, 0.17), step * 0.30)
			draw_line(from + Vector2(step * 0.30, 0), to + Vector2(step * 0.30, 0), Color(1.0, 0.86, 0.80, 0.10), step * 0.18)
