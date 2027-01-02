extends "silk_landscape.gd"
## The black lacquer set: gold laid on thick or sprinkled as dust, with white and red.
## Half-clear color comes out as dust; see lacquer.gdshader. Everything stays within
## 41 x 54 of the middle.

const Shapes := preload("painted_faces.gd")
const BRIGHT := Color("e9bc55")
const PALE := Color("fbe6a6")
const DEEP := Color("b07a2c")
const WHITE := Color("f7f1e4")
const RED := Color("e23a2c")
const DARK_RED := Color("a81f1c")
const BLACK := Color("0d0b0c")

var kind := 0  # 42 is the picture for the back, drawn 95 x 125 too
var bare := false  # just the picture or numeral, for the menu
var _font: FontFile = preload("res://assets/fonts/tile_glyphs.ttf")


func _init() -> void:
	super()
	steady = true


func _draw() -> void:
	_luck.seed = 300 + kind * 13
	if kind < 9:
		if kind == 0:
			_big_medal(Vector2(0, 11))
		for dot: Array in Shapes.DOTS[kind]:
			var many := kind >= 7  # four rows have to stay clear of the edge
			_medal(Vector2(dot[0], dot[1] * (0.93 if many else 1.0)), dot[2] * (0.93 if many else 0.97), dot[3])
	elif kind == 9:
		_crane(Vector2(1, 10), 1.0)
	elif kind < 18:
		for stalk: Array in Shapes.STALKS[kind - 9]:
			draw_set_transform(Vector2(stalk[0], stalk[1]), stalk[4] + _luck.randf_range(-0.03, 0.03))
			_stalk(stalk[2], stalk[3] == 0)
			draw_set_transform(Vector2.ZERO)
	elif kind < 27:
		if not bare:
			_drift(Vector2(0, 30), 74.0, 17.0)
		_text("一二三四五六七八九"[kind - 18], Vector2(5, -21), 47, WHITE)
		if not bare:
			_text("萬", Vector2(0, 26), 56, RED)
	elif kind < 31:
		_wind(kind - 27)
		_text("東南西北"[kind - 27], Vector2(2, 10), 68, WHITE)
	elif kind < 33:
		_ring(Vector2(0, 11), 39.0)
		_text("中發"[kind - 31], Vector2(0, 10), 58, RED if kind == 31 else BRIGHT)
	elif kind == 33:
		_blank()
	elif kind < 38:
		[_plum, _orchid, _mum, _bamboo][kind - 34].call()
	elif kind < 42:
		[_spring, _summer, _autumn, _winter][kind - 38].call()
		if not bare:
			draw_set_transform(Vector2(31, 44), _luck.randf_range(-0.06, 0.06))
			_stamp("春夏秋冬"[kind - 38])
			draw_set_transform(Vector2.ZERO)
	else:
		_back_picture()


# --- Ways of painting ---

## Gold is laid on thick, so unlike ink it never runs dry; it only swells and thins.
func _pull(line: PackedVector2Array, widths: Array, color: Color) -> void:
	var last := line.size() - 1
	if last < 1:
		return
	var salt := _quiver.randf() * 900.0
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in line.size():
		var side := (line[mini(i + 1, last)] - line[maxi(i - 1, 0)]).normalized().orthogonal()
		var press := _n.get_noise_2d(line[i].x * 1.3 + salt, line[i].y * 1.3)
		var wide := maxf(0.08, _width(widths, i / float(last)) * (0.95 + press * 0.7)) / 2.0
		left.append(line[i] - side * wide)
		right.append(line[i] + side * wide)
	for i in last:
		draw_primitive(PackedVector2Array([left[i], right[i], right[i + 1], left[i + 1]]), PackedColorArray([color, color, color, color]), PackedVector2Array())


## A raised line, pressed and lifted like a brush.
func _g(points: Array, wide := 1.2, color := BRIGHT) -> void:
	ink_layer = true
	_pull(_flow(points, false, 14), [wide * 0.2, wide * 0.8, wide * 1.15, wide * 0.8, wide * 0.15], color)
	ink_layer = false


func _shape(points: Array, top: Color, low: Color, smooth := true) -> PackedVector2Array:
	var line := _flow(points, true, 7) if smooth else PackedVector2Array(points)
	var from := 1e9
	var to := -1e9
	for p in line:
		from = minf(from, p.y)
		to = maxf(to, p.y)
	var colors := PackedColorArray()
	for p in line:
		colors.append(top.lerp(low, (p.y - from) / maxf(to - from, 0.01)))
	draw_polygon(line, colors)
	return line


## One petal or leaf from its root to its tip.
func _petal(root: Vector2, way: Vector2, wide: float, inner: Color, outer: Color, edge := Color(0, 0, 0, 0), notch := 0.0) -> void:
	var side := way.orthogonal().normalized() * wide
	var line := _flow([root, root + way * 0.45 + side * 0.85, root + way * 0.84 + side * 0.72, root + way * (1.0 - notch), root + way * 0.84 - side * 0.72, root + way * 0.45 - side * 0.85], true, 5)
	var colors := PackedColorArray()
	for p in line:
		colors.append(inner.lerp(outer, clampf((p - root).dot(way) / way.length_squared(), 0, 1)))
	draw_polygon(line, colors)
	if edge.a > 0.0:
		_g([root + way * 0.3 + side * 0.7, root + way * 0.84 + side * 0.74, root + way * (1.0 - notch), root + way * 0.84 - side * 0.74, root + way * 0.3 - side * 0.7], maxf(0.5, wide * 0.13), edge)


## A disc of gold dust, thick at the rim or in the middle.
func _dust(at: Vector2, r: float, middle: float, rim: float, color := BRIGHT) -> void:
	_mesh(40, 8, func(u: float, t: float) -> Vector2: return at + Vector2.from_angle(u * TAU) * r * t, func(_u: float, t: float, _p: Vector2) -> Color: return Color(color, lerpf(middle, rim, t)))


## A drifting bank of dust, with no edges.
func _drift(at: Vector2, wide: float, tall: float, thick := 0.34, color := BRIGHT) -> void:
	var salt := _luck.randf() * 500.0
	_mesh(40, 14, func(u: float, t: float) -> Vector2: return at + Vector2((u - 0.5) * wide, (t - 0.5) * tall + _n.get_noise_2d(u * 40.0, salt) * tall * 0.7),
		func(u: float, t: float, _p: Vector2) -> Color: return Color(color, thick * sin(PI * t) * sin(PI * u) * clampf(0.75 + _n.get_noise_2d(u * 60.0, salt + t * 20.0) * 1.6, 0, 1.4)))


func _text(text: String, at: Vector2, size: int, color: Color) -> void:
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var foot := at + Vector2(-wide / 2, size * 0.36)
	draw_string_outline(_font, foot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 9, BLACK, 3, 0, 0, 9.0)  # clear of what's behind
	draw_string_outline(_font, foot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 2, color, 3, 0, 0, 9.0)
	draw_string(_font, foot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color, 3, 0, 0, 9.0)


func _stamp(text: String) -> void:
	var edge := []
	for side in 4:
		for k in 5:
			edge.append(Vector2(lerpf(-7.6, 7.6, k / 5.0), -7.6).rotated(side * PI / 2) + Vector2(_luck.randf_range(-0.3, 0.3), _luck.randf_range(-0.3, 0.3)))
	_shape(edge.map(func(p: Vector2) -> Vector2: return p * 1.18), BLACK, BLACK, false)
	_shape(edge, RED, DARK_RED, false)
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string_outline(_font, Vector2(-wide / 2, 4.4), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 1, WHITE, 3, 0, 0, 9.0)
	draw_string(_font, Vector2(-wide / 2, 4.4), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, WHITE, 3, 0, 0, 9.0)


func _circle_line(at: Vector2, r: float, wide: float, color := BRIGHT) -> void:
	var start := _luck.randf() * TAU
	for part in 2:  # two pulls of the brush, overlapping a little
		var line := []
		for i in 13:
			line.append(at + Vector2.from_angle(start + part * PI + (i / 12.0) * PI * 1.09) * r * (1.0 + 0.012 * sin(i * 1.7 + start)))
		ink_layer = true
		_pull(_flow(line, false, 5), [wide * 0.6, wide, wide * 1.1, wide, wide * 0.5], color)
		ink_layer = false


# --- Suits ---

func _blossom(at: Vector2, r: float, inner: Color, outer: Color, edge: Color, heart: Color, turn := -1.0) -> void:
	turn = _luck.randf() * TAU if turn < 0.0 else turn
	for k in 5:
		var way := Vector2.from_angle(turn + TAU * k / 5 + _luck.randf_range(-0.07, 0.07)) * r * _luck.randf_range(0.94, 1.05)
		_petal(at, way, r * 0.56, inner, outer, edge, 0.06)
	for k in 9:
		var way := Vector2.from_angle(turn + TAU * k / 9 + _luck.randf_range(-0.1, 0.1)) * r
		_g([at + way * 0.1, at + way * 0.26, at + way * 0.42], maxf(0.35, r * 0.035), heart)
		draw_circle(at + way * 0.46, maxf(0.35, r * 0.045), heart)
	draw_circle(at, r * 0.13, heart)


func _medal(at: Vector2, r: float, tone: int) -> void:
	_dust(at, r * 0.95, 0.0, 0.42, RED if tone == 0 else BRIGHT)
	_circle_line(at, r * 0.95, maxf(1.3, r * 0.10))
	match tone:
		0: _blossom(at, r * 0.76, DARK_RED, RED, Color(PALE, 0.9), PALE)
		1: _blossom(at, r * 0.76, Color("e8d9b8"), WHITE, Color(BRIGHT, 0.0), DARK_RED)
		2:
			var turn := _luck.randf()
			for ring in 2:
				for k in 11 - ring * 3:
					_petal(at, Vector2.from_angle(turn + ring * 0.3 + TAU * k / (11 - ring * 3)) * r * (0.76 - ring * 0.27), r * (0.17 - ring * 0.02), DEEP, PALE if ring else BRIGHT, Color(BLACK, 0.95))
			draw_circle(at, r * 0.12, RED)


func _big_medal(at: Vector2) -> void:
	_dust(at, 37, 0.0, 0.55)
	_circle_line(at, 37.5, 2.4)
	_circle_line(at, 34.0, 0.8, PALE)
	for k in 12:  # curling clouds in the rim
		var way := Vector2.from_angle(TAU * k / 12 + _luck.randf_range(-0.06, 0.06))
		var side := way.orthogonal()
		_petal(at + way * 20.5, way * 11.5, 4.7, DARK_RED if k % 2 else DEEP, RED if k % 2 else BRIGHT, Color(PALE, 0.9))
	_circle_line(at, 20.6, 1.5)
	draw_circle(at, 19.6, BLACK)
	_dust(at, 19.5, 0.0, 0.3, RED)
	_blossom(at, 17.5, Color("e8d3b0"), WHITE, Color(BRIGHT, 0.9), RED, 0.3)


func _stalk(tall: float, red: bool) -> void:
	var lit := RED.lerp(PALE, 0.25) if red else PALE
	var mid := RED if red else BRIGHT
	var low := DARK_RED if red else DEEP
	var wide := 8.6 if tall > 30.0 else 7.6
	for half: float in [-1.0, 1.0]:
		var bend := _luck.randf_range(-0.4, 0.4)
		_mesh(10, 14, func(u: float, t: float) -> Vector2:
			var y := lerpf(1.1, tall * 0.485, t)
			var w := wide * (0.40 + 0.13 * pow(absf(t * 2.0 - 1.0), 3.0))
			return Vector2((u * 2.0 - 1.0) * w + bend * sin(PI * t), y * half),
			func(u: float, t: float, p: Vector2) -> Color:
				var shade := lit.lerp(mid, smoothstep(0.0, 0.45, u)).lerp(low, smoothstep(0.5, 1.0, u))
				return Color(shade, clampf(1.02 - 0.42 * smoothstep(0.55, 1.0, u) * (0.7 + _n.get_noise_2d(p.x * 9.0, p.y * 5.0 + tall)), 0.4, 1.0)))
		_g([Vector2(-wide * 0.6, half * tall * 0.488), Vector2(0, half * tall * 0.47), Vector2(wide * 0.6, half * tall * 0.488)], 1.3, lit)
	_g([Vector2(-wide * 0.62, 0.3), Vector2(0, -0.5), Vector2(wide * 0.62, 0.3)], 1.5, PALE if red else WHITE)
	if tall > 26.0:
		var side := -1.0 if _luck.randf() < 0.5 else 1.0
		var root := Vector2(side * wide * 0.45, _luck.randf_range(-2, 1))
		_petal(root, Vector2(side * _luck.randf_range(5.5, 7.0), _luck.randf_range(-7, 4)), 1.5, WHITE, WHITE)


## A crane on the wing in front of the rising sun.
## `lift` lowers the wings, `way` -1 flies to the right.
func _crane(at: Vector2, big: float, turn := 0.0, way_on := 1.0, lift := 0.0) -> void:
	draw_set_transform(at, turn, Vector2(way_on, 1.0) * big)
	if kind == 9:
		draw_circle(Vector2(5, -9), 25.5, RED)
		_dust(Vector2(5, -9), 25.5, 0.0, 1.0, DARK_RED)
		_drift(Vector2(-4, 34), 78, 15, 0.7)
		_drift(Vector2(10, 24), 60, 8, 0.5)
	# the far wing, then the near one: long flight feathers under two rows of short ones
	for wing: Array in [[Vector2(3, 1), Vector2(26, -25), -0.62, 0.86], [Vector2(-5, 3), Vector2(-24, -31), 0.0, 1.0]]:
		var root: Vector2 = wing[0]
		var tip: Vector2 = wing[1] + Vector2(signf(wing[1].x) * lift * 0.45, lift)
		var elbow := root.lerp(tip, 0.5) + Vector2(0, -7)
		var arm := _flow([root, elbow, tip], false, 12)
		var hang := 1.0 if tip.x > 0.0 else -1.0
		for i in 11:
			var from := arm[int(i / 10.0 * (arm.size() - 1))]
			var way := Vector2(hang * (3.0 + i * 0.9), 23.0 - i * 1.6) * float(wing[3])
			_petal(from, way, 2.5, WHITE, WHITE if i < 5 else BRIGHT, Color(BLACK, 1.0))
		for row in 2:
			for i in 9:
				var from := arm[int((i + 0.4) / 9.6 * (arm.size() - 1))]
				_petal(from, Vector2(hang * (2.0 + i * 0.4), 11.5 - row * 4.5 - i * 0.4) * float(wing[3]), 2.2, WHITE, Color("e6dcc8") if row == 0 else WHITE, Color(BLACK, 0.95))
		_g([root, elbow, tip], 2.6, WHITE)
	for leg: float in [0.0, 1.6]:
		_g([Vector2(12, 11 + leg), Vector2(22, 17 + leg), Vector2(35, 21 + leg * 1.6)], 1.1, BRIGHT)
	for k in 5:  # tail
		_petal(Vector2(8, 7), Vector2(13 - k * 0.8, 1.5 + k * 1.7), 1.8, BRIGHT, DEEP, Color(BLACK, 0.95))
	_shape([Vector2(-14, 2), Vector2(-5, -3), Vector2(6, 1), Vector2(13, 8), Vector2(4, 12), Vector2(-8, 9)], WHITE, Color("e3d6bd"))
	_g([Vector2(-14, 2.4), Vector2(-7, 9.6), Vector2(4, 12.4), Vector2(12, 8.6)], 0.8, BLACK)
	var neck := [Vector2(-11, 4), Vector2(-19, 5), Vector2(-25, 0), Vector2(-32, -2)]
	_stroke(_flow(_moved(neck, Vector2(0, 0.5)), false, 14), [6.4, 4.5, 3.8, 4.2], BLACK)
	_stroke(_flow(neck, false, 14), [5.6, 3.4, 2.7, 3.2], WHITE)
	_oval(Vector2(-32.6, -2.4), Vector2(3.0, 2.3), 0.15, WHITE)
	_oval(Vector2(-32.6, -4.0), Vector2(2.3, 1.15), 0.12, PALE)
	_oval(Vector2(-32.6, -4.1), Vector2(2.0, 0.95), 0.12, RED)
	_g([Vector2(-34.6, -2.3), Vector2(-37.6, -1.6), Vector2(-40.4, -0.7)], 1.3, BRIGHT)
	draw_circle(Vector2(-33.5, -2.5), 0.5, BLACK)
	draw_set_transform(Vector2.ZERO)


# --- Winds, dragons and the blank ---

## Each wind carries its season's own thing through a breath of gold.
func _wind(i: int) -> void:
	for band in 3:
		var y := -8.0 + band * 20.0
		var line := []
		for k in 6:
			line.append(Vector2(lerpf(-39, 39, k / 5.0), y + _luck.randf_range(-4, 4)))
		ink_layer = false
		_strip(line, [0.5, 6.0, 9.0, 4.0, 0.5], Color(BRIGHT, 0.36))
	for k in 11:
		var at := Vector2(_luck.randf_range(26, 37) * (1.0 if k % 2 else -1.0), -18.0 + k * 6.0 + _luck.randf_range(-3, 3))
		if at.x < 0.0 and at.y < -14.0:
			continue
		var way := Vector2.from_angle(_luck.randf() * TAU)
		match i:
			0: _petal(at, way * 4.6, 1.9, RED, WHITE)
			1: _petal(at, way * 6.4, 1.5, DEEP, PALE)
			2: _maple(at, 3.7, _luck.randf() * TAU, RED if k % 3 else BRIGHT)
			3: _flake(at, _luck.randf_range(2.2, 3.6))


func _flake(at: Vector2, r: float) -> void:
	var turn := _luck.randf()
	for k in 3:
		var way := Vector2.from_angle(turn + PI * k / 3) * r
		_g([at - way, at, at + way], 0.75, WHITE)


func _maple(at: Vector2, r: float, turn: float, color: Color) -> void:
	for k in 5:
		var angle := turn + (k - 2) * 0.72
		_petal(at, Vector2.from_angle(angle) * r * [0.72, 0.98, 1.2, 0.98, 0.72][k], r * 0.27, color.darkened(0.25), color)
	_g([at, at - Vector2.from_angle(turn) * r * 0.5, at - Vector2.from_angle(turn + 0.2) * r * 0.95], maxf(0.5, r * 0.09), BRIGHT)
	if r > 5.0:
		for k in 5:
			_g([at, at + Vector2.from_angle(turn + (k - 2) * 0.72) * r * 0.8], 0.45, PALE)


func _ring(at: Vector2, r: float) -> void:
	_dust(at, r, 0.0, 0.5)
	_circle_line(at, r, 1.7)
	draw_circle(at + Vector2(0, 0), r * 0.80, BLACK)
	_dust(at, r * 0.8, 0.0, 0.12)
	_circle_line(at, r * 0.82, 0.7, PALE)


func _blank() -> void:
	var a := Vector2(-33, -27)
	var b := Vector2(33, 47)
	for inset: Array in [[0.0, 3.6, WHITE], [6.4, 1.0, BRIGHT]]:
		var p: Vector2 = a + Vector2.ONE * inset[0]
		var q: Vector2 = b - Vector2.ONE * inset[0]
		for side: Array in [[p, Vector2(q.x, p.y)], [Vector2(q.x, p.y), q], [q, Vector2(p.x, q.y)], [Vector2(p.x, q.y), p]]:
			var over: Vector2 = (side[1] - side[0]).normalized() * float(inset[1]) * 0.35
			ink_layer = true
			_pull(_flow([side[0] - over, side[0].lerp(side[1], 0.5), side[1] + over], false, 20), [inset[1], inset[1] * 1.05, inset[1]], inset[2])
			ink_layer = false
	for corner: Vector2 in [a, b, Vector2(a.x, b.y), Vector2(b.x, a.y)]:
		draw_circle(corner, 6.6, BLACK)
		_blossom(corner, 6.4, DARK_RED, RED, Color(PALE, 0.8), PALE)


# --- Flowers ---

func _bough(points: Variant, wide: Variant) -> void:  # a branch: dust on its shaded side
	_strip(points, [wide, wide * 0.8, wide * 0.55, 0.5], DEEP)
	_strip(_moved(points, Vector2(-0.18, -0.22) * float(wide)), [wide * 0.6, wide * 0.5, wide * 0.3, 0.3], BRIGHT)
	_g(_moved(points, Vector2(-0.35, -0.4) * float(wide)), maxf(0.5, float(wide) * 0.16), PALE)


func _plum() -> void:
	_drift(Vector2(6, 40), 70, 18, 0.5)
	_bough([Vector2(-31, 51), Vector2(-17, 33), Vector2(-4, 22), Vector2(9, 1), Vector2(27, -17)], 6.4)
	_bough([Vector2(-6, 24), Vector2(9, 24), Vector2(24, 15), Vector2(37, 18)], 3.4)
	_bough([Vector2(-17, 33), Vector2(-23, 18), Vector2(-33, 9)], 3.2)
	for bloom: Array in [[-30, 7, 8.4, 1], [-5, 17, 10.5, 0], [12, -3, 9.0, 1], [28, -17, 7.4, 0], [24, 13, 8.6, 1], [-17, 36, 7.4, 0]]:
		if bloom[3]:
			_blossom(Vector2(bloom[0], bloom[1]), bloom[2], Color("f0c9b0"), WHITE, Color(BRIGHT, 0.7), RED)
		else:
			_blossom(Vector2(bloom[0], bloom[1]), bloom[2], DARK_RED, RED, Color(PALE, 0.7), PALE)
	for bud: Vector2 in [Vector2(36, 19), Vector2(36, -8), Vector2(-24, 21), Vector2(3, 8)]:
		_petal(bud + Vector2(0, 2.6), Vector2(0.6, -5.2), 2.1, DARK_RED, RED)


func _orchid() -> void:
	_drift(Vector2(0, 47), 74, 14, 0.7)
	for blade: Array in [[-37, 14, -20], [-29, 31, -16], [36, 10, 18], [31, 33, 15], [-13, -14, -9], [15, 18, 6], [-20, 41, -12]]:
		var tip := Vector2(blade[0], blade[1])
		var way := [Vector2(-1, 49), Vector2(blade[2] * 0.55, lerpf(49, tip.y - 8, 0.62)), tip]
		_strip(way, [1.6, 3.6, 2.8, 0.3], DEEP)
		_strip(_moved(way, Vector2(-0.4, 0)), [1.0, 2.3, 1.5, 0.2], BRIGHT)
		_g(way, 0.5, PALE)
	for stem: Array in [[Vector2(2, 48), Vector2(5, 20), Vector2(17, -14)], [Vector2(0, 48), Vector2(-3, 25), Vector2(-9, 9)]]:
		_g(stem, 1.6, BRIGHT)
	for bloom: Array in [[17, -15, 11.5, 0.2], [27, 3, 9.0, 0.9], [4, 1, 9.5, -0.3], [-13, 9, 8.0, 0.4]]:
		var at := Vector2(bloom[0], bloom[1])
		for k in 5:
			var way := Vector2.from_angle(bloom[3] - PI / 2 + TAU * k / 5)
			_petal(at, way * float(bloom[2]) * (1.0 if k != 2 and k != 3 else 0.82), bloom[2] * 0.27, Color("e6b79c"), WHITE, Color(BRIGHT, 0.75))
		_petal(at, Vector2.from_angle(bloom[3] + PI / 2) * float(bloom[2]) * 0.62, bloom[2] * 0.2, RED, RED)
		draw_circle(at, bloom[2] * 0.1, PALE)


func _big_mum(at: Vector2, r: float, red: bool) -> void:
	for ring in 5:
		var n: int = [21, 18, 14, 10, 6][ring]
		var out := r * (1.0 - ring * 0.19)
		for k in n:
			var way := Vector2.from_angle(TAU * (k + ring * 0.5) / n + _luck.randf_range(-0.05, 0.05)) * out * _luck.randf_range(0.93, 1.05)
			_petal(at, way, out * 2.3 / n, DARK_RED if red else DEEP, (RED if red else BRIGHT).lerp(PALE, ring * 0.13), Color(BLACK, 1.0))
	draw_circle(at, r * 0.07, PALE)


func _mum() -> void:
	_drift(Vector2(0, 48), 74, 14, 0.6)
	for stem: Array in [[Vector2(4, 53), Vector2(7, 32), Vector2(10, 8)], [Vector2(2, 53), Vector2(-9, 42), Vector2(-20, 30)]]:
		_g(stem, 2.0, BRIGHT)
	for leaf: Array in [[7, 40, 23, 0], [6, 45, 17, 8], [0, 47, -20, 4], [8, 32, 24, -9]]:
		_petal(Vector2(leaf[0], leaf[1]), Vector2(leaf[2], leaf[3]), 5.0, DEEP, BRIGHT, Color(BLACK, 0.9))
		_g([Vector2(leaf[0], leaf[1]), Vector2(leaf[0], leaf[1]) + Vector2(leaf[2], leaf[3]) * 0.85], 0.55, PALE)
	_big_mum(Vector2(11, 3), 24.5, false)
	_big_mum(Vector2(-21, 28), 14.5, true)


func _bamboo() -> void:
	_dust(Vector2(12, 8), 23, 0.10, 0.5)
	_circle_line(Vector2(12, 8), 23, 1.0)
	for cane: Array in [[-17, 5.6, -11], [3, 7.4, -30], [22, 5.0, -8]]:
		var y := 52.0
		var x := float(cane[0])
		while y > cane[2]:
			var tall := _luck.randf_range(15, 20)
			var top := maxf(y - tall, cane[2] - 4.0)
			_strip([Vector2(x, y), Vector2(x + 0.2, (y + top) / 2), Vector2(x + 0.4, top + 1.2)], [cane[1] * 1.08, cane[1] * 0.84, cane[1] * 1.08], BLACK)
			_strip([Vector2(x, y), Vector2(x + 0.2, (y + top) / 2), Vector2(x + 0.4, top + 1.2)], [cane[1], cane[1] * 0.76, cane[1]], DEEP)
			_strip([Vector2(x - cane[1] * 0.17, y), Vector2(x - cane[1] * 0.12, (y + top) / 2), Vector2(x - cane[1] * 0.1, top + 1.2)], [cane[1] * 0.6, cane[1] * 0.42, cane[1] * 0.6], BRIGHT)
			_g([Vector2(x - cane[1] * 0.6, top + 0.9), Vector2(x + 0.3, top + 0.3), Vector2(x + cane[1] * 0.65, top + 0.9)], 1.0, WHITE)
			y = top
			x += 0.4
	for spray: Vector3 in [Vector3(-14, 6, -1), Vector3(7, -15, 1), Vector3(24, 8, 1), Vector3(6, 24, 1), Vector3(-15, 32, -1)]:
		for k in 4:
			var way := Vector2.from_angle((0.25 + k * 0.42) * PI * 0.5) * _luck.randf_range(10, 14)
			_petal(Vector2(spray.x, spray.y), Vector2(way.x * spray.z, way.y * 0.8), 1.9, Color("d9cba8"), WHITE, Color(BLACK, 0.95))


# --- Seasons ---

func _spring() -> void:  # blossom over a stream
	for band in 5:
		var y := 28.0 + band * 5.4
		var line := []
		for k in 7:
			line.append(Vector2(lerpf(-39, 38, k / 6.0), y + sin(k * 1.5 + band * 0.9 + _luck.randf() * 0.5) * 3.0))
		_strip(line, [0.4, 4.0, 6.0, 4.0, 0.4], Color(BRIGHT, 0.4))
		_g(line, 0.9, BRIGHT if band % 2 else PALE)
	_bough([Vector2(38, -24), Vector2(20, -18), Vector2(3, -7), Vector2(-13, -7), Vector2(-32, 8)], 5.4)
	_bough([Vector2(3, -7), Vector2(9, 5), Vector2(22, 11)], 2.8)
	for bloom: Array in [[27, -15, 8.4, 1], [10, -13, 9.0, 0], [-9, -7, 10.0, 1], [-28, 6, 8.2, 0], [21, 10, 8.4, 1], [6, 4, 6.4, 0]]:
		if bloom[3]:
			_blossom(Vector2(bloom[0], bloom[1]), bloom[2], Color("f0b9a4"), WHITE, Color(BRIGHT, 0.6), RED)
		else:
			_blossom(Vector2(bloom[0], bloom[1]), bloom[2], DARK_RED, RED, Color(PALE, 0.6), PALE)
	for i in 8:
		_petal(Vector2(_luck.randf_range(-34, 20), _luck.randf_range(17, 47)), Vector2.from_angle(_luck.randf() * TAU) * 3.8, 1.6, WHITE, RED if i % 3 == 0 else WHITE)


func _summer() -> void:  # a lotus
	for leaf: Array in [[-23, 40, 16, 7.0], [17, 45, 17, 6.4]]:
		var at := Vector2(leaf[0], leaf[1])
		var line := []
		for k in 14:
			line.append(at + Vector2.from_angle(TAU * k / 14) * Vector2(leaf[2], leaf[3]) * _luck.randf_range(0.9, 1.06))
		_shape(line, Color(BRIGHT, 1.0), Color(DEEP, 0.55))
		for k in 9:
			_g([at, at + Vector2.from_angle(TAU * k / 9 + 0.2) * Vector2(leaf[2], leaf[3]) * 0.86], 0.6, BLACK)
	_g([Vector2(3, 47), Vector2(-2, 36), Vector2(0, 24)], 2.2, BRIGHT)
	_g([Vector2(20, 42), Vector2(27, 22), Vector2(25, 6)], 1.6, BRIGHT)
	_petal(Vector2(25, 8), Vector2(1, -19), 5.0, WHITE, RED, Color(BRIGHT, 0.8))
	_petal(Vector2(23, 8), Vector2(-1.5, -14), 3.4, WHITE, RED, Color(BRIGHT, 0.8))
	var heart := Vector2(-3, 23)
	for k in 7:
		_petal(heart, Vector2.from_angle(-PI / 2 + (k - 3) * 0.44) * _luck.randf_range(29, 32), 6.4, Color("ecd6b6"), RED.lerp(WHITE, 0.25), Color(BRIGHT, 0.85))
	for k in 6:
		_petal(heart + Vector2(0, 2), Vector2.from_angle(-PI / 2 + (k - 2.5) * 0.58) * _luck.randf_range(21, 24), 6.4, Color("e8cfa8"), WHITE, Color(BRIGHT, 0.85))
	for k in 5:
		_petal(heart + Vector2(0, 3), Vector2.from_angle(-PI / 2 + (k - 2) * 0.82) * _luck.randf_range(13, 16), 5.4, WHITE, WHITE, Color(BRIGHT, 0.85))


func _autumn() -> void:  # maple in front of the harvest moon
	draw_circle(Vector2(8, 5), 27, BRIGHT)
	_dust(Vector2(8, 5), 27, 0.0, 1.0, DEEP)
	for i in 5:  # the moon's own shadows
		_oval(Vector2(8 + _luck.randf_range(-14, 14), 5 + _luck.randf_range(-14, 14)), Vector2(_luck.randf_range(3, 7), _luck.randf_range(2, 4)), _luck.randf(), Color(DEEP, 0.55))
	_drift(Vector2(-4, 38), 72, 13, 0.9)
	_strip([Vector2(-37, 47), Vector2(-22, 28), Vector2(-2, 18), Vector2(20, 2), Vector2(33, -7)], [5.4, 4.6, 3.6, 2.0, 0.8], BLACK)
	_g([Vector2(-37, 46), Vector2(-22, 27), Vector2(-2, 17), Vector2(20, 1), Vector2(33, -8)], 1.5, PALE)
	_strip([Vector2(-22, 28), Vector2(-24, 14), Vector2(-31, 3)], [3, 2, 0.6], BLACK)
	_g([Vector2(-22, 27), Vector2(-24, 14), Vector2(-31, 3)], 1.1, PALE)
	for leaf: Array in [[-29, 5, 9.5, -1.9], [-13, 17, 11.0, -0.6], [3, 9, 10.0, -2.2], [18, 7, 9.0, 0.9], [29, -10, 8.6, -0.9], [-22, 36, 8.4, 2.4], [8, 27, 8.0, 1.5]]:
		_maple(Vector2(leaf[0], leaf[1]), leaf[2] * 1.14, leaf[3], BLACK)
		_maple(Vector2(leaf[0], leaf[1]), leaf[2], leaf[3], RED.lerp(DARK_RED, _luck.randf() * 0.6))


func _winter() -> void:  # an old pine under snow
	_drift(Vector2(0, 46), 78, 13, 0.8, WHITE)
	_bough([Vector2(-23, 53), Vector2(-15, 34), Vector2(-3, 24), Vector2(-7, 8), Vector2(5, -8)], 7.6)
	_bough([Vector2(-4, 25), Vector2(11, 20), Vector2(25, 23)], 3.8)
	_bough([Vector2(-10, 30), Vector2(-22, 22), Vector2(-31, 21)], 3.2)
	for pad: Vector3 in [Vector3(-29, 17, 10), Vector3(25, 20, 12), Vector3(-15, 3, 11), Vector3(13, 1, 13), Vector3(3, -13, 11), Vector3(8, 37, 8)]:
		var at := Vector2(pad.x, pad.y)
		for i in 46:  # needles fanned out below the snow
			var x := _luck.randf_range(-0.95, 0.95)
			var root := at + Vector2(x * pad.z, _luck.randf_range(-0.05, 0.12) * pad.z)
			_g([root, root + Vector2(x * 1.6 + _luck.randf_range(-1, 1), _luck.randf_range(2.6, 4.8))], 0.7, BRIGHT.lerp(DEEP, _luck.randf()))
		var snow := []
		for k in 9:
			var u := k / 8.0
			snow.append(at + Vector2((u * 2 - 1) * pad.z, -sin(PI * u) * pad.z * _luck.randf_range(0.36, 0.52)))
		for k in 5:
			snow.append(at + Vector2((0.8 - k * 0.4) * pad.z, pad.z * _luck.randf_range(0.02, 0.16)))
		_shape(snow, WHITE, Color("d8d2c6"))
	for i in 16:
		var at := Vector2(_luck.randf_range(-37, 37), _luck.randf_range(-22, 44))
		draw_circle(at, _luck.randf_range(0.5, 1.1), WHITE)


# --- The back ---

func _back_picture() -> void:
	draw_circle(Vector2(11, -21), 20.5, RED)
	_dust(Vector2(11, -21), 20.5, 0.0, 1.0, DARK_RED)
	for bank: Array in [[-14, -30, 60, 9], [20, -8, 54, 8], [-10, 6, 70, 10]]:
		_drift(Vector2(bank[0], bank[1]), bank[2], bank[3], 0.75)
	var y := 17.0
	while y < 52.0:  # the sea: every swell its own size, some breaking white
		var x := -44.0 - _luck.randf() * 9.0
		while x < 40.0:
			var r := _luck.randf_range(5.0, 13.5)
			_swell(Vector2(clampf(x + r, -41 + r, 41 - r), y + _luck.randf_range(-3.0, 3.5) + r * 0.3), r, _luck.randf_range(0.55, 0.95))
			x += r * _luck.randf_range(1.3, 1.9)
		y += _luck.randf_range(7.0, 9.5)
	_crane(Vector2(-4, -20), 0.74)


## One swell of the sea, as rings of gold over black.
func _swell(at: Vector2, r: float, flat: float) -> void:
	var hump := []
	for k in 15:
		hump.append(at + Vector2.from_angle(PI + PI * k / 14.0) * Vector2(1.0, flat) * r)
	_shape(hump + [at + Vector2(r * 0.7, 4.5), at + Vector2(-r * 0.7, 4.5)], BLACK, BLACK, false)
	_mesh(14, 5, func(u: float, t: float) -> Vector2: return at + Vector2.from_angle(PI + PI * u) * Vector2(1.0, flat) * r * (1.0 - t * 0.9), func(_u: float, t: float, _p: Vector2) -> Color: return Color(BRIGHT, 0.55 * (1.0 - t)))
	var foam := _luck.randf() < 0.22
	var rings := _luck.randi_range(2, 4)
	for ring in rings:
		var arc := []
		var from := _luck.randf_range(0.0, 0.12) if ring else 0.0
		for k in 7:
			arc.append(at + Vector2.from_angle(PI * (1.0 + lerpf(from, 1.0 - from, k / 6.0))) * Vector2(1.0, flat) * r * (1.0 - ring * 0.8 / rings))
		_g(arc, 1.4 - ring * 0.28, WHITE if foam and ring == 0 else BRIGHT)
	if foam:
		for k in 7:
			draw_circle(at + Vector2.from_angle(PI * _luck.randf_range(1.15, 1.85)) * Vector2(1.0, flat) * r * _luck.randf_range(1.05, 1.35), _luck.randf_range(0.4, 0.9), WHITE)
