extends Node2D
## Loose brush painting: wet colour, thin springy ink and big half-dry strokes. Everything
## is drawn twice, once with `ink_layer` off and once on, and wet_paint.gdshader lays the
## two on paper the way paint dries. Colour covers the ink of whatever is behind it.

const LINE := Color("2a2022")
const SKIN := Color("fbeadb")
const SKIN_LINE := Color("8a4f45")
const HAIR := Color("17141a")
const INK_BLACK := Color("1d1a20")
const BLUSH := Color("e88f86")
const GOLD := Color("e9b949")

var ink_layer := false
var steady := false  # big pictures: colour and ink stay together, and detail is finer
var _quiver := RandomNumberGenerator.new()  # the hand's shake, so ink doesn't disturb _luck
var veil := false  # mist: even faint colour dims the ink behind it
var _light := Color.WHITE
var _deep := Color.WHITE
var _pale := Color.WHITE
var _luck := RandomNumberGenerator.new()
var _n := FastNoiseLite.new()


func _init() -> void:
	_luck.seed = 7
	_n.frequency = 0.05


## Starts the luck afresh for whatever stands here, the same for its colour and its ink.
func _settle(at: Vector2) -> void:
	if steady:
		_luck.seed = int(at.x * 131.0) * 1009 + int(at.y * 97.0)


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


func _width(widths: Array, along: float) -> float:
	var at := along * (widths.size() - 1)
	var i := mini(int(at), widths.size() - 2)
	return lerpf(widths[i], widths[i + 1], at - i)


## A line that swells and thins; `widths` are spread evenly along it.
func _stroke(line: PackedVector2Array, widths: Array, color: Color) -> void:
	for i in line.size():
		var wide := _width(widths, i / float(line.size() - 1))
		draw_circle(line[i], wide / 2, color)
		if i > 0:
			var before := _width(widths, (i - 1) / float(line.size() - 1))
			var side := (line[i] - line[i - 1]).orthogonal().normalized()
			if side.length() > 0.5 and wide + before > 0.05:
				draw_colored_polygon(PackedVector2Array([line[i - 1] + side * (before / 2 + 0.01), line[i] + side * (wide / 2 + 0.01), line[i] - side * (wide / 2 + 0.01), line[i - 1] - side * (before / 2 + 0.01)]), color)


func _brush(line: PackedVector2Array, widths: Array, color: Color) -> void:
	var is_ink := color.is_equal_approx(LINE) or color.is_equal_approx(_deep.darkened(0.45)) or color == HAIR or color == SKIN_LINE
	if is_ink and not ink_layer:
		return
	if is_ink and color != HAIR and color != SKIN_LINE and widths.max() < 2.3:
		_pull(line, widths, color)
		return
	_stroke(line, widths, color if is_ink or not ink_layer else Color(1, 1, 1, color.a if color.a > 0.8 else 0.0))


func _oval(at: Vector2, size: Vector2, turn: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 20:
		points.append(at + (Vector2.from_angle(TAU * i / 20) * size).rotated(turn))
	draw_colored_polygon(points, _tone(color))


func _dot(at: Vector2, radius: float, color: Color) -> void:
	draw_circle(at, radius, color if color == HAIR and ink_layer and radius < 2.0 else _tone(color))


func _poly(points: PackedVector2Array, color: Color) -> void:
	if Geometry2D.triangulate_polygon(points).is_empty():
		push_error("a shape crosses itself, near %s" % points[0])
		return
	draw_colored_polygon(points, _tone(color))


func _glow(at: Vector2, radius: float, color: Color) -> void:
	if not ink_layer:
		for i in 14:
			draw_circle(at, radius * (1.0 - i / 14.0), Color(color, color.a / 9.0))


func _tone(color: Color) -> Color:
	return Color(1, 1, 1, color.a if color.a > 0.8 or veil else 0.0) if ink_layer else color


## Wet petals, darker towards the heart, each a single touch of the brush.
func _flower(at: Vector2, big: float, turn: float, petal: Color, heart: Color) -> void:
	for i in 5:
		var way := Vector2.from_angle(turn + TAU * i / 5 + _luck.randf_range(-0.15, 0.15))
		var size := big * _luck.randf_range(0.42, 0.56)
		_oval(at + way * big * 0.55, Vector2(size, size * 0.86), way.angle(), petal.lightened(_luck.randf_range(0.0, 0.35)))
		_oval(at + way * big * 0.26, Vector2(big * 0.3, big * 0.16), way.angle(), heart.lerp(petal, 0.4))
	if big > 3.0:
		for i in 7:
			var way := Vector2.from_angle(turn + TAU * i / 7)
			_brush(PackedVector2Array([at, at + way * big * 0.36]), [0.25, 0.25], LINE)
			_dot(at + way * big * 0.42, big * 0.07, GOLD)


## A see-through stroke, all in one piece.
func _strip(points: Array, widths: Array, color: Color) -> void:
	if ink_layer:
		return
	var line := _flow(points)
	for i in line.size() - 1:
		var a := _width(widths, i / float(line.size() - 1)) / 2.0
		var b := _width(widths, (i + 1) / float(line.size() - 1)) / 2.0
		var side := (line[i + 1] - line[i]).orthogonal().normalized()
		draw_primitive(PackedVector2Array([line[i] - side * a, line[i] + side * a, line[i + 1] + side * b, line[i + 1] - side * b]), PackedColorArray([color, color, color, color]), PackedVector2Array())


func _wash(points: Array, top: Color, bottom: Color, closed_flow := true) -> PackedVector2Array:
	var line := _flow(points, true, 8) if closed_flow else PackedVector2Array(points)
	var low := 1e9
	var high := -1e9
	for at in line:
		low = minf(low, at.y)
		high = maxf(high, at.y)
	var colors := PackedColorArray()
	for at in line:
		colors.append(top.lerp(bottom, smoothstep(0.0, 1.0, (at.y - low) / (high - low))))
	if ink_layer:
		_poly(line, Color.WHITE)
	else:
		draw_polygon(line, colors)
	return line


func _ink(points: Array, widths := [0.2, 1.0, 0.2], color := LINE) -> void:
	_brush(_flow(points), widths, color)


## An outline in two or three separate strokes that press and lift, as a brush does.
func _closed(points: Array) -> void:
	var line := _flow(points, true, 10)
	var n := line.size()
	var at := _luck.randi() % n
	for stroke in 3:
		var part := PackedVector2Array()
		for i in int(n * _luck.randf_range(0.27, 0.33)):
			part.append(line[(at + i) % n])
		at += int(n / 3.0)
		_brush(part, [0.15, 0.6, 1.25, 0.5, 0.1], _deep.darkened(0.45))


func _moved(points: Array, by: Vector2) -> Array:
	return points.map(func(p: Vector2) -> Vector2: return p + by)


func _robe(points: Array, top: Color, bottom: Color) -> void:
	_wash(points, top, bottom)
	_closed(points)


func _fold(points: Array, light := 0.34) -> void:
	_strip(points, [0.3, 3.0, 8.0, 4.0], Color(_deep.darkened(0.25), 0.42))
	_strip(_moved(points, Vector2(-4, 0)), [0.2, 3.0, 5.5, 1.0], Color(1, 1, 1, light))
	_ink(points, [0.1, 0.8, 0.3, 0.0])


func _hand(at: Vector2, turn: float, big := 1.0) -> void:
	var points := []
	for p: Vector2 in [Vector2(-5, 3), Vector2(-1, -1.5), Vector2(4, -3.4), Vector2(9, -2.4), Vector2(9.4, -0.4), Vector2(5, 1.4), Vector2(1, 4), Vector2(-4, 6)]:
		points.append(at + (p * big).rotated(turn))
	_poly(_flow(points, true), SKIN)
	_ink(points.slice(0, 7), [0.3, 0.55, 0.3], SKIN_LINE)
	for k in 2:
		_ink([at + (Vector2(4.5, -1.6 + k * 1.3) * big).rotated(turn), at + (Vector2(9, -1.4 + k * 1.1) * big).rotated(turn)], [0.3, 0.3], SKIN_LINE)


func _bloom(at: Vector2, big: float) -> void:  # a chrysanthemum
	for ring in 4:
		var n := 17 - ring * 3
		for k in n:
			var way := Vector2.from_angle(TAU * (k + ring * 0.5) / n + _luck.randf_range(-0.05, 0.05))
			_oval(at + way * big * (0.72 - ring * 0.19), Vector2(big * (0.30 - ring * 0.04), big * 0.095), way.angle(), Color("dc7f16").lerp(Color("ffe07a"), ring / 3.0).darkened(0.1 * (k % 2)))
	_dot(at, big * 0.11, Color("b85a12"))


## A long band of see-through silk with ink along one edge.
func _silk(points: Array, widths: Array) -> void:
	var line := _flow(points, false, 12)
	var one := PackedVector2Array()
	var two := PackedVector2Array()
	for i in line.size():
		var way := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized().orthogonal()
		var half := _width(widths, i / float(line.size() - 1)) / 2.0
		one.append(line[i] + way * half)
		two.append(line[i] - way * half)
	for i in line.size() - 1:
		var tint := _pale.lerp(_light, 0.35 + 0.35 * sin(i * 0.21))
		if not ink_layer:
			draw_primitive(PackedVector2Array([one[i], one[i + 1], two[i + 1], two[i]]), PackedColorArray([tint, tint, _light, _light]), PackedVector2Array())
	_brush(one, [0.2, 1.1, 0.4, 1.3, 0.3, 1.0, 0.1], _deep.darkened(0.45))
	_brush(two, [0.6, 0.2, 1.0, 0.2, 0.9, 0.1], _deep.darkened(0.45))


## A stroke of a big, half-dry brush: every bristle leaves its own broken line.
func _dry(points: Array, press: Array, color := INK_BLACK, wetness := 0.75) -> void:
	if not ink_layer:
		return
	var line := _flow(points, false, 22)
	var most: float = press.max()
	var count := int(most * 7)
	var last := line.size() - 1
	var sides := PackedVector2Array()
	for i in line.size():
		sides.append((line[mini(i + 1, last)] - line[maxi(i - 1, 0)]).normalized().orthogonal())
	for b in count:
		var across := (b + _luck.randf()) / count - 0.5
		var salt := _luck.randf() * 900.0
		for i in last:
			var t := i / float(last)
			var load := wetness * (1.25 - t * 0.85) - absf(across) * 0.35
			if _n.get_noise_2d(i * 1.5, salt) * 0.9 + load < 0.12:
				continue
			var a := _width(press, t)
			var c := _width(press, (i + 1) / float(last))
			draw_line(line[i] + sides[i] * across * a, line[i + 1] + sides[i + 1] * across * c, Color(color, clampf(0.45 + load * 0.6, 0.3, 0.95)), 0.34)


## A thin springy contour that presses and lifts and sometimes leaves the paper.
func _line(points: Array, wide := 0.9, color := Color("3a1420")) -> void:
	if ink_layer:
		_pull(_flow(points, false, 16), [wide * 0.12, wide * 0.75, wide * 1.15, wide * 0.8, wide * 0.1], color)


## One pull of a pointed brush: it presses, lifts, wavers and runs dry, never one even width.
func _pull(line: PackedVector2Array, widths: Array, color: Color) -> void:
	var last := line.size() - 1
	if last < 1:
		return
	var salt := (_quiver if steady else _luck).randf() * 900.0
	var most: float = widths.max()
	var path := PackedVector2Array()
	for i in line.size():
		var side := (line[mini(i + 1, last)] - line[maxi(i - 1, 0)]).normalized().orthogonal()
		path.append(line[i] + side * _n.get_noise_2d(line[i].x * 2.0 + salt, line[i].y * 2.0) * minf(most, 1.6) * 0.55)
	for hair in (3 if most > 0.7 else 1):
		var off: float = [0.0, 0.42, -0.42][hair]
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		var tones := PackedColorArray()
		for i in line.size():
			var at := path[i]
			var side := (path[mini(i + 1, last)] - path[maxi(i - 1, 0)]).normalized().orthogonal()
			var press := _n.get_noise_2d(at.x * 1.1 + salt, at.y * 1.1 + hair * 60.0)
			var full := _width(widths, i / float(last))
			var wide := maxf(0.05, full * (0.72 + press * 1.2)) * (1.0 if hair == 0 else 0.35)
			var load := clampf(0.7 + press * 0.9, 0.4, 1.0) if hair == 0 else smoothstep(-0.05, 0.15, press) * 0.8
			left.append(at + side * (off * full - wide / 2))
			right.append(at + side * (off * full + wide / 2))
			tones.append(Color(color, load))
		for i in last:  # one unbroken ribbon of ink
			draw_primitive(PackedVector2Array([left[i], right[i], right[i + 1], left[i + 1]]), PackedColorArray([tones[i], tones[i], tones[i + 1], tones[i + 1]]), PackedVector2Array())


# --- Gentle faces: everything small, soft and a little rounded ---

func _fine(points: Array, widths: Array, color: Color) -> void:
	if ink_layer:
		_stroke(_flow(points, false, 14), widths, color)


func _spot(at: Vector2, size: Vector2, color: Color) -> void:
	if ink_layer:
		var points := PackedVector2Array()
		for i in 18:
			points.append(at + Vector2.from_angle(TAU * i / 18) * size)
		draw_colored_polygon(points, color)


## An almond eye. `outer` is -1 or 1, the side towards the ear; `open` 0.5 is drowsy, 1 is awake.
func _kind_eye(e: Vector2, w: float, outer: float, open: float, look: Vector2, shade: Color) -> void:
	var tall := w * 0.52 * open
	_glow(e + Vector2(outer * w * 0.35, -w * 0.25), w * 1.15, Color(shade, 0.42))
	_poly(_flow([e + Vector2(-w, 0.2), e + Vector2(-w * 0.35, -tall), e + Vector2(w * 0.4, -tall), e + Vector2(w, 0.1), e + Vector2(w * 0.35, tall * 0.6), e + Vector2(-w * 0.35, tall * 0.6)], true, 5), Color("fffaf3"))
	var iris := e + Vector2(look.x * w * 0.3, -tall * 0.12 + look.y)
	_spot(iris, Vector2(w * 0.31, minf(w * 0.33, tall * 0.82)), Color("5a3a30"))
	_spot(iris + Vector2(0, -0.05), Vector2(w * 0.18, minf(w * 0.2, tall * 0.55)), Color("21161a"))
	_dot(iris + Vector2(w * 0.1, -tall * 0.3), w * 0.075, Color("fffdf8"))
	var ink := Color("2b1c20")
	_fine([e + Vector2(-outer * w * 1.02, 0.35), e + Vector2(-outer * w * 0.4, -tall * 0.98), e + Vector2(outer * w * 0.35, -tall * 1.05), e + Vector2(outer * w * 1.02, 0.0), e + Vector2(outer * w * 1.28, -0.1)], [0.12, 0.42, 0.72, 0.62, 0.06], ink)
	for k in 3:
		var from := e + Vector2(outer * w * (0.62 + k * 0.2), -tall * (0.8 - k * 0.36))
		_fine([from, from + Vector2(outer * w * 0.16, -w * 0.13)], [0.26, 0.05], ink)
	_fine([e + Vector2(-w * 0.7, -tall - w * 0.2), e + Vector2(0, -tall - w * 0.34), e + Vector2(w * 0.75, -tall - w * 0.18)], [0.05, 0.22, 0.05], Color("c99a8c"))
	_fine([e + Vector2(-w * 0.45, tall * 0.62), e + Vector2(w * 0.1, tall * 0.74), e + Vector2(w * 0.6, tall * 0.55)], [0.05, 0.18, 0.05], Color("c99a8c"))


## A long soft brow, highest just past the middle and falling away at both ends.
func _kind_brow(e: Vector2, w: float, outer: float, up: float, wide: float) -> void:
	var line := [e + Vector2(-outer * w * 0.8, -up), e + Vector2(-outer * w * 0.1, -up - w * 0.3), e + Vector2(outer * w * 0.6, -up - w * 0.28), e + Vector2(outer * w * 1.35, -up + w * 0.2)]
	_fine(line, [wide * 0.25, wide, wide * 0.8, 0.06], Color("7b6663"))


func _kind_nose(at: Vector2, side: float) -> void:
	_fine([at + Vector2(-side * 0.5, -4.4), at + Vector2(side * 0.5, -1.6), at + Vector2(side * 0.75, -0.3)], [0.04, 0.16, 0.2], Color("d3a294"))
	_fine([at + Vector2(side * 0.8, -0.2), at + Vector2(side * 0.1, 0.55), at + Vector2(-side * 0.9, 0.2)], [0.1, 0.32, 0.08], Color("b9796c"))


## Small lips with a little bow, the corners just turned up.
func _kind_lips(at: Vector2, w: float, color: Color) -> void:
	if ink_layer:
		var up := w * 0.42
		draw_colored_polygon(_flow([at + Vector2(-w, -up * 0.5), at + Vector2(-w * 0.38, -up), at + Vector2(0, -up * 0.62), at + Vector2(w * 0.38, -up), at + Vector2(w, -up * 0.5), at + Vector2(w * 0.4, up * 0.25), at + Vector2(-w * 0.4, up * 0.25)], true, 5), color)
		draw_colored_polygon(_flow([at + Vector2(-w * 0.72, -up * 0.05), at + Vector2(0, up * 0.2), at + Vector2(w * 0.72, -up * 0.05), at + Vector2(w * 0.36, up * 1.05), at + Vector2(-w * 0.36, up * 1.05)], true, 5), color.lightened(0.22))
	_fine([at + Vector2(-w * 1.18, -w * 0.34), at + Vector2(-w * 0.45, 0.02), at + Vector2(0, w * 0.06), at + Vector2(w * 0.45, 0.02), at + Vector2(w * 1.18, -w * 0.34)], [0.06, 0.2, 0.24, 0.2, 0.06], color.darkened(0.38))


## Fine hairs combed round a coil, with a few escaping its edge.
func _combed(at: Vector2, size: Vector2, turn: float) -> void:
	for k in 13:
		var ring := _luck.randf_range(0.3, 0.93)
		var from := _luck.randf_range(0.95, 1.3) * PI
		var to := from + _luck.randf_range(0.4, 0.9) * PI
		var line := []
		for i in 5:
			line.append(at + (Vector2.from_angle(lerpf(from, to, i / 4.0)) * size * ring).rotated(turn))
		if not ink_layer:
			_stroke(_flow(line), [0.05, _luck.randf_range(0.25, 0.6), 0.05], Color("77737f", _luck.randf_range(0.16, 0.42)))
	for k in 9:
		var from := _luck.randf() * TAU
		var line := []
		for i in 4:
			line.append(at + (Vector2.from_angle(from + i * 0.22) * size * (0.97 + i * _luck.randf_range(0.0, 0.035))).rotated(turn))
		_fine(line, [0.5, 0.3, 0.05], HAIR)


## A sheet of cloth between two edges, coloured point by point.
func _cloth(left: Array, right: Array, paint: Callable, rows := 90, across := 40) -> void:
	var a := _flow(left, false, 20)
	var b := _flow(right, false, 20)
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for j in rows + 1:
		var t := j / float(rows)
		var p := a[mini(int(t * (a.size() - 1)), a.size() - 1)]
		var q := b[mini(int(t * (b.size() - 1)), b.size() - 1)]
		for i in across + 1:
			var u := i / float(across)
			points.append(p.lerp(q, u))
			colors.append(Color.WHITE if ink_layer else paint.call(u, t, p.lerp(q, u)))
			if i > 0 and j > 0:
				var n := points.size() - 1
				var row := across + 1
				indices.append_array([n, n - 1, n - row, n - 1, n - row - 1, n - row])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)


func _sheer(points: Array, color: Color) -> void:
	if not ink_layer:
		draw_colored_polygon(_flow(points, true, 8), color)


## A bank of cloud: soft white puffs, each curled over with a thin line.
func _clouds(at: Vector2, wide: float, tint := Color("fbf6ea"), curl := Color("a39a86")) -> void:
	for i in 170:  # many faint puffs, so its edges are only mist
		var x := _luck.randf_range(-0.5, 0.5)
		var r := wide * _luck.randf_range(0.02, 0.055)
		_oval(at + Vector2(x * wide, _luck.randfn(0.0, 0.028) * wide + _n.get_noise_1d(x * 60.0 + at.y * 7.0) * wide * 0.09), Vector2(r * 1.9, r * 0.75), 0.0, Color(tint, 0.24))
	# a few curls, no two alike: big and small, turning either way, singly or in pairs
	var x := -0.48 + _luck.randf_range(0.0, 0.12)
	while x < 0.48:
		var r := wide * (0.012 + (0.02 if steady else 0.036) * pow(_luck.randf(), 1.6))
		var way := -1.0 if _luck.randf() < 0.45 else 1.0
		var middle := at + Vector2(x * wide, _luck.randf_range(-0.035, 0.03) * wide)
		var flat := _luck.randf_range(0.6, 1.0)
		var line := []
		var tail := _luck.randf_range(1.5, 6.5)
		if _luck.randf() < 0.75:
			line.append(middle + Vector2(-way * r * tail, r * _luck.randf_range(0.2, 1.1)))
			line.append(middle + Vector2(-way * r * tail * 0.55, r * _luck.randf_range(0.7, 1.2)))
		var turns := _luck.randi_range(9, 13) if steady else _luck.randi_range(5, 11)
		var start := _luck.randf_range(0.7, 0.9) * PI
		var bend := _luck.randf_range(0.6, 0.78)
		var close := _luck.randf_range(0.075, 0.095)
		for step in turns:
			var angle := start + step * bend
			line.append(middle + Vector2(cos(angle) * way * 1.25, sin(angle) * flat) * r * maxf(1.0 - step * close, 0.1))
		_line(line, _luck.randf_range(0.4, 0.85), Color(curl, _luck.randf_range(0.55, 1.0)))
		if _luck.randf() < 0.35:  # a loose line drifting off alone
			var from := middle + Vector2(_luck.randf_range(-3, 3) * r, r * _luck.randf_range(1.4, 2.4))
			_line([from, from + Vector2(r * _luck.randf_range(1.5, 3), -r * 0.4), from + Vector2(r * _luck.randf_range(4, 8), r * _luck.randf_range(-0.3, 0.5))], 0.45, curl)
		x += _luck.randf_range(0.09, 0.34)
