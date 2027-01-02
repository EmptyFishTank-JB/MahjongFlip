extends Node2D
## The tarot set in pen and ink, with washes of color: every card a night scene, where the
## dark is scratched away around whatever is drawn. Pentacles, wands and swords are the
## three suits, flowers stand in the cups, and an animal or a scene stands for each card
## with a name. Kind 42 is the joker, the Fool, and 43 the picture for the back.
const INK := Color("15131a")
const PAPER := Color("f8f3e4")
const HUES := [Color("e0433f"), Color("f08a35"), Color("f6c93c"), Color("59b05c"), Color("2fa3ab"), Color("3f6cc4"), Color("8a4fb0")]
const OWN_DARK := [18, 29, 30, 33, 41, 43]  # cards whose light falls some way of its own
const CARD := Vector2(95, 125)
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"]
## Where the pentacles go, and their size.
const COINS := [[], [[0, -5], [0, 31], 15.8], [[20.5, -11], [0, 12.5], [-20.5, 36], 13.8], [[-19, -5], [19, -5], [-19, 33], [19, 33], 16.2],
	[[-22, -14], [22, -14], [0, 11], [-22, 37], [22, 37], 14.2], [[-18, -13], [18, -13], [-18, 13], [18, 13], [-18, 39], [18, 39], 12.0],
	[[-14, -12], [14, -12], [-25, 13], [0, 13], [25, 13], [-14, 38], [14, 38], 11.3], [[-25, -12], [0, -12], [25, -12], [-14, 13], [14, 13], [-25, 38], [0, 38], [25, 38], 11.3],
	[[-25, -12], [0, -12], [25, -12], [-25, 13], [0, 13], [25, 13], [-25, 38], [0, 38], [25, 38], 11.3]]
## Rows of wands: how many, the middle of the row, their size.
const WANDS := [[], [[2, 13, 1.68]], [[3, 13, 1.68]], [[2, -7, 0.94], [2, 34, 0.94]], [[3, -7, 0.94], [2, 34, 0.94]], [[3, -7, 0.94], [3, 34, 0.94]],
	[[4, -7, 0.94], [3, 34, 0.94]], [[4, -7, 0.94], [4, 34, 0.94]], [[3, -13, 0.66], [3, 13, 0.66], [3, 39, 0.66]]]
var kind := 0
var bare := false  # no corner marks, for the menu
var shape_only := false  # just the things, without stars or marks, to see where they are
var near := PackedFloat32Array()  # how far each spot of the 95 x 125 tile is from a thing
var nib := 1.0  # a wider pen for things drawn small
var _base := Transform2D.IDENTITY
var _r := RandomNumberGenerator.new()
var _serif := SystemFont.new()


func _hue(t: float) -> Color:
	t = clampf(t, 0, 1) * 6.0
	return HUES[int(t)].lerp(HUES[mini(int(t) + 1, 6)], fposmod(t, 1.0))


func _draw() -> void:
	_serif.font_names = ["Garamond", "Book Antiqua", "Times New Roman"]
	_r.seed = 700 + kind * 13
	if not near.is_empty() and not kind in OWN_DARK:
		_night()
	if kind == 0:
		_pentacle_1()
	elif kind < 9:
		_coins()
	elif kind == 9:
		_wand_1()
	elif kind < 18:
		_wands()
	elif kind < 27:
		call("_sword_%d" % (kind - 17))
	else:
		[_fox, _koi, _firefly, _lighthouse, _seahorses, _turtle, _hare, _cup, _cup, _cup, _cup, _spring, _sun, _nautilus, _wolf, _frog, _back][kind - 27].call()


# --- The pen ---

## One stroke that swells in the middle and thins to nothing.
func _pen(points: Array, wide: float, color := INK, start := 0.15, end := 0.1) -> void:
	var line := _flow(points) if points.size() > 2 else PackedVector2Array([points[0], (points[0] as Vector2).lerp(points[1], 0.33), (points[0] as Vector2).lerp(points[1], 0.66), points[1]])
	var n := line.size()
	wide *= nib
	for i in n - 1:
		var w := []
		for k in [i, i + 1]:
			var t := float(k) / (n - 1)
			w.append(wide * 0.5 * minf(1.0, minf(lerpf(start, 1.0, t / 0.3), lerpf(end, 1.0, (1.0 - t) / 0.4))))
		var a := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).orthogonal().normalized()
		var b := (line[mini(i + 2, n - 1)] - line[i]).orthogonal().normalized()
		draw_primitive(PackedVector2Array([line[i] + a * w[0], line[i + 1] + b * w[1], line[i + 1] - b * w[1], line[i] - a * w[0]]), PackedColorArray([color, color, color, color]), PackedVector2Array())


func _flow(points: Array, closed := false, steps := 8) -> PackedVector2Array:
	var line := PackedVector2Array()
	var n := points.size()
	for i in (n if closed else n - 1):
		var p := []
		for k in range(-1, 3):
			p.append(points[posmod(i + k, n)] if closed else points[clampi(i + k, 0, n - 1)])
		for k in steps:
			line.append((p[1] as Vector2).cubic_interpolate(p[2], p[0], p[3], float(k) / steps))
	if not closed:
		line.append(points[-1])
	return line


func _fill(points: Array, color: Color) -> PackedVector2Array:
	var line := _flow(points, true)
	draw_colored_polygon(line, color)
	return line


func _outline(line: PackedVector2Array, wide: float, color := INK) -> void:  # broken here and there, as by hand
	var n := line.size()
	var i := 0
	while i < n:
		var run := _r.randi_range(9, 20)
		var part := []
		for k in range(0, run + 1, 3):
			part.append(line[(i + k) % n] + Vector2(_r.randf_range(-0.12, 0.12), _r.randf_range(-0.12, 0.12)))
		_pen(part, wide * _r.randf_range(0.7, 1.25), color, 0.4, 0.3)
		i += run - 1


## Fills a shape with hairs. `way` gives their direction, `dark` how many there are, 0 to 1.
func _fur(shape: PackedVector2Array, count: int, long: float, wide: float, way: Callable, dark: Callable, color := INK, clip := true) -> void:
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		box = box.expand(p)
	for i in count:
		var at := box.position + Vector2(_r.randf(), _r.randf()) * box.size
		if _r.randf() > dark.call(at) or not Geometry2D.is_point_in_polygon(at, shape):
			continue
		var d: Vector2 = (way.call(at) as Vector2).normalized().rotated(_r.randf_range(-0.16, 0.16)) * long * _r.randf_range(0.6, 1.2)
		if clip and not Geometry2D.is_point_in_polygon(at + d, shape):
			d *= 0.45
		_pen([at, at + d * 0.5 + d.orthogonal() * _r.randf_range(-0.07, 0.07), at + d], wide * _r.randf_range(0.6, 1.2), color, 0.6, 0.0)


## A night sky, or any dark: ink laid on solid, its edge dissolving into strokes, scratched
## with light. `keep` says how dark it is at a place.
func _dark(keep: Callable, lean := Vector2(0.12, 1)) -> void:
	var x := -39.5
	while x < 39.5:
		var y := -54.5
		while y < 54.0:
			var at := Vector2(x + _r.randf_range(-0.5, 0.5), y)
			var d: float = keep.call(at)
			if _r.randf() < d * 1.25:
				var end := at + lean * _r.randf_range(3.5, 6.5)
				end = end.clamp(Vector2(-39.5, -55), Vector2(39.5, 54.8))
				_pen([at, end], 0.25 + 1.15 * d, INK, 0.5, 0.1)
			y += _r.randf_range(1.6, 2.8)
		x += 0.62
	for i in 420:
		var at := Vector2(_r.randf_range(-39, 39), _r.randf_range(-54, 50))
		if _r.randf() < keep.call(at) * 0.7:
			_pen([at, at + lean * _r.randf_range(1.5, 3.6)], 0.20, Color(PAPER, 0.75))


## The night, with the ink scratched off around each thing in ragged strokes.
func _night() -> void:
	var halo := 6.0 if kind < 27 and kind % 9 > 3 else 8.5
	var mark := 5.0 + _serif.get_string_size(_corner(), HORIZONTAL_ALIGNMENT_LEFT, -1, 200).x * 17 / 200.0
	_dark(func(p: Vector2) -> float:
		if p.y < -34.0 and not bare and (p.x < -37.0 + mark or (kind > 37 and kind < 42 and p.x > 3)):
			return 1.0  # somewhere for the corner marks to stand
		var d := near[clampi(int(p.x + 47.5), 0, 94) + clampi(int(p.y + 62.5), 0, 124) * 95]
		return smoothstep(halo * 0.45, halo, d + _r.randf_range(-1.2, 1.2)))


func _corner() -> String:
	if kind < 27:
		return ROMAN[kind % 9]
	return ["E", "S", "W", "N", "C", "F", "P", "I", "II", "III", "IV", "I", "II", "III", "IV", ""][mini(kind - 27, 15)]


## Moves the pen to somewhere inside whatever is being drawn.
func _place(at: Vector2, turn := 0.0, size := 1.0) -> void:
	draw_set_transform_matrix(_base * Transform2D(turn, Vector2.ONE * size, 0.0, at))


func _sky(stars: Array) -> void:
	for c: Array in stars:
		_star(Vector2(c[0], c[1]), c[2])


func _wash(at: Vector2, r: Vector2, color: Color, strength := 0.5) -> void:  # a bloom of watercolor
	var lumps := []
	for i in 9:
		lumps.append(_r.randf_range(0.8, 1.12))
	for ring in 16:
		var s := 1.0 - ring * 0.045
		var p := []
		for i in 9:
			p.append(at + Vector2.from_angle(TAU * i / 9 + ring * 0.05) * r * s * lumps[i])
		draw_colored_polygon(_flow(p, true), Color(color, strength * (0.36 if ring == 0 else 0.055)))


func _star(at: Vector2, r: float, color := PAPER) -> void:
	if shape_only:
		return
	for i in 4:
		_pen([at - Vector2.from_angle(i * PI / 4) * r * (1.0 if i % 2 == 0 else 0.5), at + Vector2.from_angle(i * PI / 4) * r * (1.0 if i % 2 == 0 else 0.5)], r * 0.16, color, 0.0, 0.0)
	draw_circle(at, r * 0.17, color)


func _letters(text: String, at: Vector2, size: float, color: Color, right := false) -> void:
	var wide := _serif.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 200).x * size / 200.0
	draw_set_transform(at - Vector2(wide if right else 0.0, 0), 0.0, Vector2.ONE * size / 200.0)
	draw_string_outline(_serif, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 200, 5, color)
	draw_string(_serif, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 200, color)
	draw_set_transform(Vector2.ZERO)


func _mark(text: String, color := PAPER) -> void:
	if bare or shape_only:
		return
	_letters(text, Vector2(-36, -37.5), 17, color)


func _season(text: String, color := Color("ff8a7a")) -> void:
	if not bare and not shape_only:
		_letters(text, Vector2(36.5, -37.5), 15, color, true)


## The star in its circle, drawn without lifting the pen.
func _coin(at: Vector2, r: float, tint: float, rainbow := false) -> void:
	if not rainbow:
		_wash(at, Vector2(r, r) * 0.95, _hue(tint), 0.85)
	var w := maxf(r * 0.07, 0.95)
	var turn := _r.randf() * TAU
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 97:  # nearly round, a little heavier on one side
		var way := Vector2.from_angle(TAU * i / 96)
		var mid := r * (1.0 + 0.008 * sin(TAU * i / 96 * 2 + turn))
		var half := w * (0.55 + 0.20 * sin(TAU * i / 96 + turn))
		outer.append(at + way * (mid + half))
		inner.append(at + way * (mid - half))
	for i in 96:
		draw_primitive(PackedVector2Array([outer[i], outer[i + 1], inner[i + 1], inner[i]]), PackedColorArray([INK, INK, INK, INK]), PackedVector2Array())
	for i in 5:
		var a := at + Vector2.from_angle(-PI / 2 + TAU * i * 2 / 5) * r * 0.93
		var b := at + Vector2.from_angle(-PI / 2 + TAU * (i + 1) * 2 / 5) * r * 0.93
		if rainbow:
			for k in 30:
				draw_line(a.lerp(b, k / 30.0), a.lerp(b, (k + 1.3) / 30.0), _hue((i + k / 30.0) / 5.0), w * 1.9)
			for side: float in [-1.0, 1.0]:
				var o := (b - a).orthogonal().normalized() * w * 1.05 * side
				_pen([a + o, a.lerp(b, 0.5) + o + o * 0.06, b + o], w * 0.5, INK, 0.7, 0.7)
		else:
			_pen([a, a.lerp(b, 0.5) + (b - a).orthogonal() * 0.006, b], w, INK, 0.75, 0.75)


# --- The test tiles ---

func _pentacle_1() -> void:
	var at := Vector2(0, 10)
	for i in 150:  # fine lines all round, breathing in and out
		var a := TAU * i / 150
		var way := Vector2.from_angle(a)
		var far := minf(39.0 / maxf(absf(way.x), 0.01), 44.0) * _r.randf_range(0.90, 1.0)
		_pen([at + way * 30.5, at + way * far], 0.42, INK, 0.9, 0.0)
	draw_circle(at, 29, PAPER)
	_coin(at, 28, 0, true)
	_mark("I")


func _coins() -> void:
	var places: Array = COINS[kind]
	var r: float = places[-1]
	if kind == 1:  # a rainbow round the pair, drawn in one line
		for k in 7:
			for half in 2:
				var at := Vector2(0, places[half][1])
				for i in 60:
					var a := Vector2.from_angle(TAU * i / 60) * (17.7 + k * 0.72)
					var b := Vector2.from_angle(TAU * (i + 1) / 60) * (17.7 + k * 0.72)
					if (at.y + a.y - 13.0) * (1 if half else -1) > 0:
						draw_line(at + a, at + b, _hue(k / 6.0), 0.6)
	for i in places.size() - 1:
		var at := Vector2(places[i][0], places[i][1])
		if kind in [2, 3]:
			for k in 46:
				var way := Vector2.from_angle(TAU * k / 46)
				_pen([at + way * (r + 1.6), at + way * (r + _r.randf_range(2.8, 4.2))], 0.4)
		draw_circle(at, r, PAPER)
		_coin(at, r, [0.0, 0.34, 0.62, 0.17, 0.85, 0.5, 0.08, 0.72, 0.27][(i + kind) % 9])
	_mark(ROMAN[kind])


func _branch(tall: float, tint: float) -> void:
	var h := tall / 2
	var bend := _r.randf_range(-1.6, 1.6)
	var line := [Vector2(0, h), Vector2(bend, h * 0.35), Vector2(-bend, -h * 0.35), Vector2(bend * 0.4, -h * 0.86)]
	_pen(line, 5.0, INK, 0.9, 0.55)
	for k in 26:  # bark, scratched in
		var t := _r.randf_range(0.04, 0.9)
		var p: Vector2 = (line[1] as Vector2).lerp(line[2], t) if t > 0.3 and t < 0.7 else Vector2(0, lerpf(h, -h * 0.8, t))
		p.x += _r.randf_range(-1.1, 1.1)
		_pen([p, p + Vector2(_r.randf_range(-0.3, 0.3), -_r.randf_range(2, 4.5))], 0.32, PAPER)
	for twig: Array in [[0.25, 1], [-0.15, -1], [-0.5, 1]]:
		var root := Vector2(0, h * twig[0])
		var tip := root + Vector2(twig[1] * _r.randf_range(4.5, 6), -_r.randf_range(4, 7))
		_pen([root, root.lerp(tip, 0.5) + Vector2(0, 0.8), tip], 1.5, INK, 1.0, 0.3)
		draw_circle(tip, 1.1, INK)
	var top := Vector2(bend * 0.4, -h * 0.84)
	for f: Array in [[3.4, 8.5, 0.0], [2.3, 6.4, 0.10], [1.2, 4.0, 0.3]]:
		_fill([top + Vector2(0, 1), top + Vector2(-f[0], -f[1] * 0.3), top + Vector2(-f[0] * 0.3, -f[1] * 0.66), top + Vector2(0.4, -f[1]), top + Vector2(f[0] * 0.75, -f[1] * 0.5), top + Vector2(f[0], -f[1] * 0.15)], _hue(minf(tint + f[2], 0.32) if tint < 0.3 else tint + f[2]))


func _wand_1() -> void:
	for i in 120:
		var way := Vector2.from_angle(TAU * i / 120)
		var at := Vector2(0, -3) + way * Vector2(5, 9)
		_pen([at, at + way * _r.randf_range(12, 24)], 0.6, _hue(0.02 + 0.28 * _r.randf()), 1.0, 0.0)
	var line := [Vector2(-1, 51.5), Vector2(3, 38), Vector2(-3, 22), Vector2(1, 8)]
	_pen(line, 9.5, INK, 1.0, 0.75)
	for k in 90:
		var t := _r.randf()
		var p := Vector2(lerpf(-2, 1, t) + sin(t * 6.3) * 2.6 + _r.randf_range(-2.8, 2.8), lerpf(50, 10, t))
		_pen([p, p + Vector2(_r.randf_range(-0.5, 0.5), -_r.randf_range(3, 7))], 0.4, PAPER)
	for twig: Array in [[Vector2(2, 40), Vector2(13, 36), Vector2(23, 26)], [Vector2(-2, 28), Vector2(-13, 25), Vector2(-24, 12)], [Vector2(0, 46), Vector2(-12, 44), Vector2(-20, 37)], [Vector2(0, 19), Vector2(9, 14), Vector2(18, 7)]]:
		_pen(twig, 2.6, INK, 1.0, 0.35)
		for k in 5:
			var t := 0.35 + k * 0.16
			var p: Vector2 = (twig[0] as Vector2).lerp(twig[1], t * 2) if t < 0.5 else (twig[1] as Vector2).lerp(twig[2], minf(t * 2 - 1, 1.0))
			var out: Vector2 = ((twig[2] as Vector2) - twig[0]).normalized().rotated(1.0 if k % 2 else -1.0) if k < 4 else ((twig[2] as Vector2) - twig[1]).normalized()
			_leaf(p, out * 8.5, 2.5, _hue(0.45 + k * 0.05))
	for f: Array in [[9.0, 28.0, 0.0], [6.6, 21.5, 0.12], [4.0, 14.0, 0.30]]:
		_fill([Vector2(0, 10), Vector2(-f[0], 10 - f[1] * 0.3), Vector2(-f[0] * 0.4, 10 - f[1] * 0.66), Vector2(1.5, 10 - f[1]), Vector2(f[0] * 0.62, 10 - f[1] * 0.6), Vector2(f[0], 10 - f[1] * 0.25)], _hue(f[2]))
	for k in 5:
		_pen([Vector2(-4 + k * 2, 8), Vector2(-5 + k * 2.3, 1), Vector2(-1 + k * 0.6, -8 - absf(k - 2) * -2)], 0.4)
	_mark("I")


func _wands() -> void:
	var i := 0
	for row: Array in WANDS[kind - 9]:
		for k: int in row[0]:
			var gap: float = {2: 30.0, 3: 25.0, 4: 19.5}[row[0]]
			draw_set_transform(Vector2((k - (row[0] - 1) / 2.0) * gap, row[1]), _r.randf_range(-0.12, 0.12), Vector2.ONE * float(row[2]))
			_branch(37, [0.0, 0.1, 0.02, 0.55, 0.62, 0.50, 0.58, 0.05, 0.12][(i + kind) % 9])
			i += 1
	draw_set_transform(Vector2.ZERO)
	_mark(ROMAN[kind - 9])


## A leaf with its veins.
func _leaf(root: Vector2, way: Vector2, wide: float, color: Color) -> void:
	var o := way.orthogonal().normalized() * wide
	var leaf := _fill([root, root + way * 0.45 + o, root + way, root + way * 0.45 - o], color.lerp(PAPER, 0.12))
	_pen([root, root + way * 0.9], 0.5, INK, 1.0, 0.2)
	for k in 3:
		for side: float in [-1.0, 1.0]:
			var p := root + way * (0.22 + k * 0.2)
			_pen([p, p + way * 0.16 + o * side * 0.62], 0.3)
	_outline(leaf, 0.45)


func _sword(at: Vector2, to: Vector2, tint: float) -> void:
	var way := (to - at).normalized()
	var s := way.orthogonal()
	var long := at.distance_to(to)
	var g := at + way * long * 0.25
	draw_colored_polygon(PackedVector2Array([g + s * 1.9, to - way * 5 + s * 1.3, to, to - way * 5 - s * 1.3, g - s * 1.9]), INK)
	for k in 12:
		var a := g.lerp(to, 0.03 + k * 0.07) + s * 0.35
		_pen([a, a + way * 4.4 + s * 0.3], 0.6, PAPER if k % 2 else _hue(tint + k * 0.02))
	_pen([at + way * 1.5, g], 2.4, INK, 1.0, 1.0)
	for k in 4:
		var p := at.lerp(g, 0.25 + k * 0.18)
		_pen([p - s * 1.0 - way * 0.4, p + s * 1.0 + way * 0.4], 0.5, PAPER)
	_pen([g - s * 6 + way * 1.6, g - s * 2.5, g + s * 2.5, g + s * 6 + way * 1.6], 2.0, INK, 0.6, 0.6)
	draw_circle(at, 2.1, INK)
	draw_circle(at, 0.9, _hue(tint))


## A sword bigger than the rest, maybe with a light edge for dark places.
func _blade(at: Vector2, to: Vector2, tint: float, big: float, edge := 0.0) -> void:
	var way := (to - at).normalized()
	if edge > 0.0:
		var s := way.orthogonal()
		var g := at + way * at.distance_to(to) * 0.25
		draw_colored_polygon(PackedVector2Array([g + s * (1.9 * big + edge), to - way * 5 * big + s * (1.3 * big + edge), to + way * edge * 1.6, to - way * 5 * big - s * (1.3 * big + edge), g - s * (1.9 * big + edge)]), PAPER)
		_pen([at, g], 2.4 * big + edge * 2, PAPER, 1, 1)
		_pen([g - s * 6.6 * big + way * 1.7 * big, g - s * 2.5 * big, g + s * 2.5 * big, g + s * 6.6 * big + way * 1.7 * big], 2.0 * big + edge * 2, PAPER, 0.8, 0.8)
		draw_circle(at, 2.1 * big + edge, PAPER)
	draw_set_transform(at, 0.0, Vector2.ONE * big)
	_sword(Vector2.ZERO, (to - at) / big, tint)
	draw_set_transform(Vector2.ZERO)


func _sword_1() -> void:  # drawn up out of the water, and the dark makes room
	_dark(func(p: Vector2) -> float: return smoothstep(7.0, 24.0, Vector2(p.x, (p.y - 2) * 0.42).length() + 1.5 * sin(p.y * 0.9)) * clampf((46.0 - p.y) / 12.0, 0, 1))
	for turn in 3:  # a ribbon round the blade, behind and before
		for k in 7:
			var y := 16.0 - turn * 14.0 - k * 0.75
			_pen([Vector2(11, y + 6), Vector2(0, y + 9.5), Vector2(-11, y + 4)], 0.95, _hue(k / 6.0), 0.3, 0.3)
	_blade(Vector2(0, 46), Vector2(0, -50), 0.5, 1.9, 0.7)
	for turn in 3:
		for k in 7:
			var y := 9.0 - turn * 14.0 - k * 0.75
			_pen([Vector2(-11, y + 11), Vector2(0, y + 5), Vector2(11, y + 1)], 0.95, _hue(k / 6.0), 0.3, 0.3)
	for k in 11:
		var y := 43.0 + k * 1.1
		var half := 36.0 - absf(k - 5) * 2.0
		for side: float in [-1.0, 1.0]:
			_pen([Vector2(side * (3 + k * 0.5), y), Vector2(side * half * 0.5, y + sin(k * 2.0) * 0.8), Vector2(side * half, y)], 0.55, _hue(0.55 + 0.04 * (k % 5)) if k % 3 == 0 else INK)
	_mark("I", PAPER)


func _sword_2() -> void:  # crossed, over a sleeping moon
	for i in 130:
		var way := Vector2.from_angle(TAU * i / 130)
		_pen([Vector2(0, 11) + way * 13, Vector2(0, 11) + way * _r.randf_range(21, 26)], 0.5, _hue(absf(i / 65.0 - 1.0)), 0.8, 0.0)
	for side: float in [-1.0, 1.0]:
		_blade(Vector2(side * 29, 50), Vector2(-side * 27, -27), 0.0 if side < 0 else 0.6, 1.5, 0.8)
	draw_circle(Vector2(0, 11), 12.0, INK)
	draw_circle(Vector2(0, 11), 11.0, PAPER)
	var dark := []
	for i in 21:
		dark.append(Vector2(0, 11) + Vector2.from_angle(-PI / 2 + PI * i / 20.0) * 11.0)
	for i in range(19, 0, -1):
		dark.append(Vector2(0, 11) + Vector2(4.5 * cos(-PI / 2 + PI * i / 20.0), 11.0 * sin(-PI / 2 + PI * i / 20.0)))
	draw_colored_polygon(PackedVector2Array(dark), INK)
	_pen([Vector2(-7.5, 10), Vector2(-4.5, 12), Vector2(-1.5, 10.4)], 0.8)
	_pen([Vector2(-5.5, 15.8), Vector2(-3.4, 16.8), Vector2(-1, 15.6)], 0.6)
	_wash(Vector2(-6, 14), Vector2(2, 1.5), _hue(0.0), 0.8)
	_star(Vector2(7.2, 11), 2.2)
	_mark("II")


func _sword_3() -> void:
	for side: float in [-1.0, 1.0]:
		_blade(Vector2(side * 30, -22), Vector2(-side * 17, 51), 0.6, 1.3)
	_blade(Vector2(0, -30), Vector2(0, 54), 0.6, 1.3)
	var heart := []
	for i in 32:
		var t := TAU * i / 32
		heart.append(Vector2(0, 10) + Vector2(16 * pow(sin(t), 3), -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))) * 1.36)
	var line := _fill(heart, _hue(0.0))
	_wash(Vector2(7, 10), Vector2(8, 9), _hue(1.0), 0.8)
	_wash(Vector2(-10, 2), Vector2(8, 7), _hue(0.13), 0.9)
	_fur(line, 700, 5, 0.42, func(p: Vector2) -> Vector2: return Vector2(-p.x * 0.6, 20 - p.y * 0.2), func(p: Vector2) -> float: return clampf(smoothstep(2, 22, p.x + (p.y - 8) * 0.5) * 0.8, 0.02, 1))
	_outline(line, 1.0)
	for from: Array in [[Vector2(-15.5, 0), Vector2(-25, -14.6)], [Vector2(15.5, 0), Vector2(25, -14.6)], [Vector2(0, 2), Vector2(0, -9)]]:
		var way: Vector2 = ((from[0] as Vector2) - from[1]).normalized()
		var o := way.orthogonal()
		draw_colored_polygon(PackedVector2Array([from[1] - o * 2.3, from[0] - o * 2.1, from[0] + o * 2.1, from[1] + o * 2.3]), INK)
		_pen([(from[1] as Vector2) + o * 0.6, (from[0] as Vector2) + o * 0.5], 0.7, PAPER)
		_pen([from[0] - o * 4, (from[0] as Vector2) + way * 0.8, from[0] + o * 4], 1.0)
	for drop: Array in [[-9, 41, 0.0], [10, 45, 0.9], [21, 37, 0.06]]:
		var at := Vector2(drop[0], drop[1])
		_outline(_fill([at + Vector2(0, -4), at + Vector2(1.9, 0.6), at + Vector2(0, 2.4), at + Vector2(-1.9, 0.6)], _hue(drop[2])), 0.5)
	_mark("III")


func _sword_4() -> void:  # at rest, round a sleeping cat's-eye of a pool
	for i in 4:
		var way := Vector2.from_angle(PI / 4 + i * PI / 2)
		_blade(Vector2(0, 11) + way * Vector2(1, 1.06) * 14, Vector2(0, 11) + way * Vector2(51, 55), 0.35 + i * 0.16, 1.45)
	for k in 7:
		_ring(Vector2(0, 11), 13.0 - k * 1.55, 1.0, _hue(k / 6.0))
	_ring(Vector2(0, 11), 13.9, 0.7, INK)
	draw_circle(Vector2(0, 11), 2.2, INK)
	_mark("IV")


func _sword_5() -> void:  # a hand of them, like feathers in a tail
	for i in 5:
		var a := -PI / 2 + (i - 2) * 0.235
		var way := Vector2.from_angle(a)
		for k in 16:  # the vane either side
			for side: float in [-1.0, 1.0]:
				var p := Vector2(0, 64) + way * (41 + k * 2.3)
				_pen([p, p + (way * 1.0 + way.orthogonal() * side * 0.85) * (5.6 - absf(k - 8) * 0.34)], 0.5, _hue((i + k / 16.0) / 5.0), 1.0, 0.0)
		_blade(Vector2(0, 64) + way * 15, Vector2(0, 64) + way * (90 - absf(i - 2) * 3.0), 0.2 * i, 1.1)
	_mark("V")


func _sword_6() -> void:
	for i in 90:
		var way := Vector2.from_angle(TAU * i / 90)
		_pen([Vector2(0, 11) + way * 13, Vector2(0, 11) + way * _r.randf_range(20, 32)], 0.45, _hue(absf(i / 45.0 - 1.0)), 0.9, 0.0)
	for i in 6:
		var way := Vector2.from_angle(-PI / 2 + i * TAU / 6)
		_blade(Vector2(0, 11) + way * 13, Vector2(0, 11) + way * (43.5 if i % 3 == 0 else 42.5), 0.16 * i, 1.25)
	var eye := Vector2(0, 11)
	var lids := _fill([eye + Vector2(-11, 0), eye + Vector2(-5, -5.5), eye + Vector2(0, -6.8), eye + Vector2(5, -5.5), eye + Vector2(11, 0), eye + Vector2(5, 5.5), eye + Vector2(0, 6.8), eye + Vector2(-5, 5.5)], PAPER)
	draw_circle(eye, 5.6, INK)
	draw_circle(eye, 5.0, _hue(0.68))
	for k in 24:
		_pen([eye + Vector2.from_angle(TAU * k / 24) * 2.4, eye + Vector2.from_angle(TAU * k / 24) * 4.9], 0.4, INK if k % 2 else _hue(0.5))
	draw_circle(eye, 2.5, INK)
	draw_circle(eye + Vector2(-1.3, -1.5), 0.9, PAPER)
	_outline(lids, 0.9)
	_mark("VI")


func _sword_7() -> void:  # caught in a bramble
	for i in 7:
		var x := -31.0 + i * 10.3
		_sword(Vector2(x + _r.randf_range(-1, 1), -21 + absf(i - 3) * 2.5), Vector2(x + _r.randf_range(-2.5, 2.5), 50 - absf(i - 3) * 1.5), 0.55 + i * 0.05)
	for v in 2:
		var line := []
		for k in 9:
			line.append(Vector2(-38 + k * 9.5, 17 + v * 9 + sin(k * 1.25 + v * 2.4) * 7.5))
		_pen(line, 3.4, PAPER, 0.6, 0.6)
		_pen(line, 1.9, INK, 0.3, 0.3)
		var fine := _flow(line)
		for k in range(4, fine.size() - 4, 5):
			var o := (fine[k + 1] - fine[k]).orthogonal().normalized() * (1 if k % 2 else -1)
			_pen([fine[k], fine[k] + o * 3.0 + (fine[k + 1] - fine[k])], 1.1, INK, 1.0, 0.0)
	for bloom: Array in [[-20, 12, 5.4, 0.0], [12, 24, 6.2, 0.02], [30, 15, 4.4, 0.98]]:
		_rose(Vector2(bloom[0], bloom[1]), bloom[2], bloom[3])
	_mark("VII")


func _sword_8() -> void:  # behind a web hung with dew
	for i in 8:
		var x := -33.0 + i * 9.43
		_sword(Vector2(x, 52), Vector2(x + _r.randf_range(-1, 1), -26 + absf(i - 3.5) * 2.0), 0.3 + i * 0.05)
	var hub := Vector2(2, 9)
	var spokes := []
	for i in 12:
		var way := Vector2.from_angle(TAU * i / 12 + 0.16)
		spokes.append(way * minf(38.0 / maxf(absf(way.x), 0.01), 33.0))
		for c: Array in [[1.5, PAPER], [0.5, INK]]:
			_pen([hub, hub + spokes[i]], c[0], c[1], 1, 0.8)
	for ring in range(1, 7):
		for i in 12:
			var a: Vector2 = hub + spokes[i] * ring / 6.6
			var b: Vector2 = hub + spokes[(i + 1) % 12] * ring / 6.6
			var mid := a.lerp(b, 0.5).lerp(hub, 0.10)
			for c: Array in [[1.5, PAPER], [0.5, INK]]:
				_pen([a, mid, b], c[0], c[1], 0.9, 0.9)
			if (i * 5 + ring * 3) % 4 == 0:
				draw_circle(mid, 1.35, INK)
				draw_circle(mid, 1.0, _hue(fposmod(i / 12.0 + ring * 0.1, 1.0)))
				draw_circle(mid + Vector2(-0.3, -0.35), 0.3, PAPER)
	_mark("VIII")


func _sword_9() -> void:  # like teeth, and dawn in between
	for k in 42:
		var t := k / 41.0
		var line := []
		for i in 7:
			line.append(Vector2(-38 + i * 12.67, 4 + t * 17 + sin(i * 1.3 + 0.5) * 2.5))
		_pen(line, 0.48, _hue(t), 0.2, 0.2)
	for i in 5:
		_blade(Vector2(-31 + i * 15.5, -28 if i > 1 else -26), Vector2(-31 + i * 15.5, 27), 0.05, 1.05, 0.5)
	for i in 4:
		_blade(Vector2(-23.25 + i * 15.5, 52), Vector2(-23.25 + i * 15.5, -3), 0.6, 1.05, 0.5)
	_mark("IX")


func _ring(at: Vector2, r: float, wide: float, color: Color) -> void:
	for i in 72:
		var a := Vector2.from_angle(TAU * i / 72)
		var b := Vector2.from_angle(TAU * (i + 1) / 72)
		draw_primitive(PackedVector2Array([at + a * (r + wide / 2), at + b * (r + wide / 2), at + b * (r - wide / 2), at + a * (r - wide / 2)]), PackedColorArray([color, color, color, color]), PackedVector2Array())


func _rose(at: Vector2, r: float, tint: float) -> void:
	draw_circle(at, r * 1.12, PAPER)
	_wash(at, Vector2(r, r), _hue(tint), 1.5)
	for k in 15:
		var a := k * 2.4
		var d := r * sqrt(k / 15.0)
		_pen([at + Vector2.from_angle(a) * d, at + Vector2.from_angle(a + 0.65) * d * 1.13, at + Vector2.from_angle(a + 1.3) * d], 0.65, INK)


func _hare() -> void:  # P, the High Priestess: a white hare under the new moon
	var body := _flow([Vector2(-13, 52), Vector2(-20, 40), Vector2(-18, 25), Vector2(-9, 14), Vector2(-9, 6), Vector2(-4, 0), Vector2(4, 0), Vector2(9, 6), Vector2(9, 14), Vector2(18, 25), Vector2(20, 40), Vector2(13, 52)], true)
	var ears := [_flow([Vector2(-6, 3), Vector2(-10.5, -9), Vector2(-11.5, -22), Vector2(-7.5, -28), Vector2(-3.8, -19), Vector2(-1.5, -5), Vector2(-1, 3)], true), _flow([Vector2(6, 3), Vector2(10.5, -9), Vector2(11.5, -22), Vector2(7.5, -28), Vector2(3.8, -19), Vector2(1.5, -5), Vector2(1, 3)], true)]
	_dark(func(p: Vector2) -> float: return clampf((49.0 - p.y) / 26.0, 0, 1))
	for s in ears + [body]:
		draw_colored_polygon(s, PAPER)
	for side: float in [-1.0, 1.0]:  # inside the ears
		var inner := _flow([Vector2(side * 5.2, -2), Vector2(side * 8.8, -12), Vector2(side * 9.0, -21), Vector2(side * 7.3, -24), Vector2(side * 5.2, -16), Vector2(side * 3.6, -5)], true)
		_fur(inner, 150, 5, 0.42, func(_p: Vector2) -> Vector2: return Vector2(side * 0.15, -1), func(p: Vector2) -> float: return clampf((p.y + 26) / 20.0, 0.2, 1.0))
	# fur, darkest at the edges and under the chin
	_fur(body, 1500, 4.6, 0.36, func(p: Vector2) -> Vector2: return Vector2(p.x * 0.05, 1) if p.y > 15 else (p - Vector2(0, 11)) * Vector2(1, 0.8), func(p: Vector2) -> float:
		var edge := smoothstep(6.0, 17.0, absf(p.x)) if p.y > 17 else smoothstep(5.0, 9.5, p.distance_to(Vector2(0, 8))) * 0.6
		var chin := exp(-pow((p.y - 19.5) / 2.6, 2)) * (1.0 - smoothstep(5, 11, absf(p.x)))
		var legs := exp(-pow((absf(p.x) - 1.0) / 1.0, 2)) * smoothstep(34, 46, p.y) + exp(-pow((absf(p.x) - 9.0) / 1.2, 2)) * smoothstep(33, 45, p.y)
		return clampf(edge * 0.62 + chin + legs, 0.05, 1.0))
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(side * 5.4, 7.6)
		_fill([eye + Vector2(-side * 1.9, 0.5), eye + Vector2(0, -1.7), eye + Vector2(side * 1.9, 0.1), eye + Vector2(0, 1.6)], INK)
		draw_circle(eye + Vector2(-0.45, -0.5), 0.45, PAPER)
		_pen([eye + Vector2(-side * 2.3, 0.7), eye + Vector2(0, 2.4), eye + Vector2(side * 2.2, 0.4)], 0.35)
		for k in 3:
			_pen([Vector2(side * 2.2, 14.0 + k * 0.7), Vector2(side * 8, 13.0 + k * 1.6), Vector2(side * 13, 13.5 + k * 2.8)], 0.28)
		_pen([Vector2(0, 14.2), Vector2(side * 1.0, 15.4), Vector2(side * 2.4, 15.3)], 0.5)
		_pen([Vector2(side * 3.5, 51.5), Vector2(side * 5, 49.3), Vector2(side * 7.5, 51.8)], 0.6)
	_fill([Vector2(-1.6, 12.4), Vector2(0, 11.9), Vector2(1.6, 12.4), Vector2(0, 14.0)], Color("e88f97"))
	_outline(body, 0.55)
	var moon := Vector2(0, -42)
	draw_circle(moon, 8.5, INK)
	var horns := []
	for i in 21:
		horns.append(moon + Vector2.from_angle(PI * i / 20.0) * 7.5)
	for i in range(19, 0, -1):
		horns.append(moon + Vector2(cos(PI * i / 20.0) * 7.5, sin(PI * i / 20.0) * 3.0))
	draw_colored_polygon(PackedVector2Array(horns), Color("fff3c4"))
	for c: Array in [[-27, -20, 2.8], [28, -26, 3.6], [24, -5, 2.0], [-29, 5, 2.2], [20, -46, 2.0], [-20, -33, 1.7], [31, 12, 1.6]]:
		_star(Vector2(c[0], c[1]), c[2])
	for i in 7:  # the pearl she keeps: every color in it
		var a := TAU * i / 7
		draw_circle(Vector2(0, 27) + Vector2.from_angle(a) * 2.2, 2.6, Color(_hue(i / 6.0), 0.75))
	draw_arc(Vector2(0, 27), 4.9, 0, TAU, 40, INK, 0.6)
	draw_circle(Vector2(-1.5, 25.3), 1.0, Color(1, 1, 1, 0.9))
	_mark("P", PAPER)


func _firefly() -> void:  # W, the Hermit: one small light in all that dark
	var glow := Vector2(1, 17)
	_dark(func(p: Vector2) -> float: return smoothstep(11.0, 32.0, p.distance_to(glow) + 2.0 * sin(atan2(p.y - glow.y, p.x - glow.x) * 9.0)), Vector2(0.1, 1))
	for i in 110:
		var way := Vector2.from_angle(TAU * i / 110)
		_pen([glow + way * _r.randf_range(7, 10), glow + way * _r.randf_range(19, 33)], 0.5, _hue(0.20 + 0.12 * sin(i * 1.7)), 0.9, 0.0)
	_wash(glow, Vector2(12, 12), Color("ffe04a"), 0.9)
	for blade: Array in [[-31, 55, -25, 12, -5], [-22, 55, -19, 30, 7], [22, 55, 22, 26, -7], [32, 55, 28, 8, 5], [-11, 55, -12, 42, -3], [12, 55, 11, 40, 4]]:
		var root := Vector2(blade[0], blade[1])
		var tip := Vector2(blade[2] + blade[4], blade[3])
		for c: Array in [[3.2, PAPER], [1.9, INK]]:
			_pen([root, Vector2(blade[2], lerpf(blade[1], blade[3], 0.6)), tip], c[0], c[1], 1.0, 0.0)
	for side: float in [-1.0, 1.0]:
		draw_set_transform(Vector2(1, 0), 0.0, Vector2(side, 1))
		for w: Array in [[[Vector2(2, 1), Vector2(13, -7), Vector2(27, -7), Vector2(33, 0), Vector2(26, 6), Vector2(12, 6)], 0.0], [[Vector2(2, 5), Vector2(12, 7), Vector2(22, 13), Vector2(23, 20), Vector2(15, 20), Vector2(6, 13)], 1.0]]:  # clear wings
			var wing := _fill(w[0], PAPER)
			for k in 9:
				var tip: Vector2 = (w[0][2] as Vector2).lerp(w[0][4], k / 8.0) + Vector2(3.0 - absf(k - 4) * 0.5, 0)
				_pen([w[0][0], (w[0][0] as Vector2).lerp(tip, 0.5) + Vector2(0, -1.4 + w[1]), tip], 0.32)
			_outline(wing, 0.6)
		for leg: Array in [[Vector2(3, 0), Vector2(8, -5), Vector2(10, -12)], [Vector2(3, 8), Vector2(7, 14), Vector2(7, 24)]]:
			_pen(leg, 1.0, INK, 1.0, 0.3)
		_pen([Vector2(1.4, -10), Vector2(5, -19), Vector2(12, -24)], 0.9, PAPER, 1.0, 0.5)
		var shell := _fill([Vector2(1, -5), Vector2(6, -9), Vector2(11, -18), Vector2(11, -27), Vector2(6, -24), Vector2(2, -14)], INK)  # wing cases, lifted
		_outline(shell, 0.7, PAPER)
		for k in 4:
			_pen([Vector2(3.5, -9), Vector2(5 + k, -16), Vector2(7.2 + k, -24)], 0.32, PAPER)
	draw_set_transform(Vector2(1, 0))
	var tail := _fill([Vector2(-5, 5), Vector2(-6, 14), Vector2(-4.5, 23), Vector2(0, 29), Vector2(4.5, 23), Vector2(6, 14), Vector2(5, 5)], INK)
	draw_colored_polygon(_flow([Vector2(-5.1, 12.5), Vector2(-4.0, 22.5), Vector2(0, 28), Vector2(4.0, 22.5), Vector2(5.1, 12.5), Vector2(0, 13.8)], true), Color("fff27a"))
	for y: float in [16.5, 20.5, 24.2]:
		_pen([Vector2(-4.9 + (y - 16) * 0.2, y), Vector2(0, y + 1.3), Vector2(4.9 - (y - 16) * 0.2, y)], 0.6, Color("a8741c"), 0.6, 0.6)
	_outline(tail, 0.5)
	_fill([Vector2(-5, 6), Vector2(-5.4, 0), Vector2(-3, -5), Vector2(0, -6.5), Vector2(3, -5), Vector2(5.4, 0), Vector2(5, 6), Vector2(0, 7.5)], INK)
	_wash(Vector2(0, -2), Vector2(3.6, 2.4), _hue(0.03), 2.2)
	for k in 7:
		_pen([Vector2(-3 + k, 2.2), Vector2(-3.2 + k * 1.05, 5.4)], 0.35, PAPER)
	draw_circle(Vector2(0, -8), 3.0, INK)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * 2.2, -8.6), 1.1, PAPER)
		draw_circle(Vector2(side * 2.2, -8.6), 0.7, INK)
	draw_set_transform(Vector2.ZERO)
	for c: Array in [[-27, -20, 1.8], [26, -38, 2.4], [-5, -44, 1.7], [32, -20, 1.5], [-32, -2, 1.3]]:
		_star(Vector2(c[0], c[1]), c[2])
	_mark("W", PAPER)


func _seahorses() -> void:  # C, the Lovers
	for i in 130:  # colored light from where they meet
		var a := TAU * i / 130
		var way := Vector2.from_angle(a)
		var far := minf(39.0 / maxf(absf(way.x), 0.01), (48.0 if way.y < 0 else 44.0) / maxf(absf(way.y), 0.01))
		if a > PI * 1.06 and a < PI * 1.42:
			far = minf(far, 42.0)
		_pen([Vector2(0, 8) + way * 8, Vector2(0, 8) + way * far * _r.randf_range(0.9, 1.0)], 0.9, _hue(absf(fposmod(a / TAU + 0.25, 1.0) * 2 - 1)), 0.2, 0.4)
	for side: float in [-1.0, 1.0]:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(side, 1))
		var spine := _flow([Vector2(18.4, -9), Vector2(18, -7), Vector2(17.5, -5), Vector2(17, -3), Vector2(19, 8), Vector2(23, 17), Vector2(21, 28), Vector2(13, 36), Vector2(6, 41), Vector2(4, 47), Vector2(8, 51), Vector2(13, 48), Vector2(11.5, 44.5)])
		var widths := [4.4, 4.5, 4.5, 4.6, 7.0, 8.0, 5.8, 3.8, 2.7, 2.1, 1.7, 1.2, 0.5]
		var fin := _fill([Vector2(25, 8), Vector2(33, 6), Vector2(35.5, 14), Vector2(33, 22), Vector2(27, 23)], PAPER)
		_wash(Vector2(30, 14.5), Vector2(5, 7.5), _hue(0.72 if side < 0 else 0.1), 1.0)
		for k in 9:
			_pen([Vector2(26, 11 + k * 1.3), Vector2(34.5 - absf(k - 4) * 0.35, 6.5 + k * 1.9)], 0.5)
		_outline(fin, 0.45)
		for pass_i in 2:
			for i in spine.size():
				var t := float(i) / (spine.size() - 1) * 12.0
				draw_circle(spine[i], lerpf(widths[int(t)], widths[mini(int(t) + 1, 12)], fposmod(t, 1)) + (0.6 if pass_i == 0 else 0.0), INK if pass_i == 0 else PAPER)
		for i in range(19, spine.size() - 4, 3):  # rings of the armor
			var t := float(i) / (spine.size() - 1) * 12.0
			var w: float = lerpf(widths[int(t)], widths[mini(int(t) + 1, 12)], fposmod(t, 1))
			var d := (spine[i + 1] - spine[i - 1]).normalized()
			var o := d.orthogonal()
			_pen([spine[i] - o * w, spine[i] + d * w * 0.28, spine[i] + o * w], 0.55, INK, 0.8, 0.8)
			for k in 7:  # shade down the back
				var p := spine[i] - o * w * (0.95 - k * 0.14)
				_pen([p, p + d * 2.6], 0.42)
			if i % 2 == 0:
				_pen([spine[i] - o * w, spine[i] - o * (w + 1.9)], 1.2, INK, 1.0, 0.0)
		_seahorse_head()
	draw_set_transform(Vector2.ZERO)
	var heart := []
	for i in 20:
		var t := TAU * i / 20
		heart.append(Vector2(0, 5) + Vector2(16 * pow(sin(t), 3), -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))) * 0.36)
	_outline(_fill(heart, _hue(0.0)), 0.7)
	_pen([Vector2(-3.6, 2.5), Vector2(-3.4, 5), Vector2(-1.4, 7.5)], 0.9, Color("ffc9c0"))
	_mark("C")


func _sun() -> void:  # SUM II: a sunflower for a sun
	var at := Vector2(0, 12)
	for i in 210:
		var way := Vector2.from_angle(TAU * i / 210)
		var far := minf(39.0 / maxf(absf(way.x), 0.01), 42.0)
		_pen([at + way * 22, at + way * far * _r.randf_range(0.82, 1.0)], 0.75, _hue(0.02 + 0.30 * _r.randf()), 1.0, 0.0)
	for ring in 2:
		for k in 21:
			var a := TAU * (k + ring * 0.5) / 21
			var w := Vector2.from_angle(a)
			var o := w.orthogonal()
			var long := 24.5 - ring * 3.5
			var petal := _fill([at + w * 9, at + w * 16 + o * 2.9, at + w * long, at + w * 16 - o * 2.9], _hue(0.30 - ring * 0.02).lerp(PAPER, 0.06))
			_wash(at + w * 13, Vector2(2.3, 2.3), _hue(0.12), 0.8)
			_outline(petal, 0.5)
			for j in 3:
				_pen([at + w * 11 + o * (j - 1) * 1.1, at + w * (long - 4 - absf(j - 1)) + o * (j - 1) * 0.9], 0.36)
	draw_circle(at, 11.2, INK)
	for k in 150:  # seeds in their spirals
		var d := 10.6 * sqrt(k / 150.0)
		draw_circle(at + Vector2.from_angle(k * 2.39996) * d, 0.24 + d * 0.022, _hue(0.20 - d * 0.014) if d > 4 else Color("8fbf58"))
	_mark("II")
	_season("SUM")


func _frog() -> void:  # the joker, the Fool: off he goes
	for band in 7:  # the rainbow is his jump
		for s in 4:
			var r := 42.5 - band * 2.0 - s * 0.5
			var p := []
			for i in 15:
				p.append(Vector2(-3, 44) + Vector2(cos(lerpf(PI * 1.03, PI * 1.62, i / 14.0)) * r * 0.82, sin(lerpf(PI * 1.03, PI * 1.62, i / 14.0)) * r * 1.28))
			_pen(p, 0.62, _hue(band / 6.0), 0.5, 0.15)
	var pad := PackedVector2Array([Vector2(-20, 48.5)])
	for i in 41:
		pad.append(Vector2(-20, 48.5) + Vector2.from_angle(lerpf(-0.35, TAU - 0.95, i / 40.0)) * Vector2(18, 5.2))
	draw_colored_polygon(pad, Color("4f9a58"))
	for i in range(3, 40, 4):
		_pen([pad[0], pad[i]], 0.45, INK, 1.0, 0.2)
	_fur(pad, 260, 2.6, 0.35, func(p: Vector2) -> Vector2: return p - Vector2(-20, 48.5), func(p: Vector2) -> float: return clampf((p.y - 46.0) / 8.0, 0.1, 0.9))
	for i in pad.size():
		_pen([pad[i], pad[(i + 1) % pad.size()]], 0.8, INK, 1.0, 1.0)
	draw_set_transform(Vector2(11, 4), -0.5, Vector2.ONE * 1.08)
	var green := Color("63b25a")
	for far: bool in [true, false]:  # legs stretched out behind, arms ahead
		var o := Vector2(0, -3) if far else Vector2.ZERO
		_pen([o + Vector2(-9, 4), o + Vector2(-19, 0), o + Vector2(-14, 9), o + Vector2(-28, 13)], 6.4, INK, 0.9, 0.5)
		_pen([o + Vector2(-9, 4), o + Vector2(-19, 0), o + Vector2(-14, 9), o + Vector2(-28, 13)], 4.8, green.darkened(0.25) if far else green, 0.9, 0.5)
		for k in 3:
			_pen([o + Vector2(-27, 12.8), o + Vector2(-33, 11 + k * 3)], 1.2, INK, 1.0, 0.6)
			draw_circle(o + Vector2(-33, 11 + k * 3), 1.0, INK)
		_pen([o + Vector2(6, 6), o + Vector2(11, 11), o + Vector2(18, 10)], 4.2, INK, 0.9, 0.5)
		_pen([o + Vector2(6, 6), o + Vector2(11, 11), o + Vector2(18, 10)], 2.8, green.darkened(0.25) if far else green, 0.9, 0.5)
		for k in 3:
			_pen([o + Vector2(17.5, 10), o + Vector2(22, 7.5 + k * 2.6)], 1.0, INK, 1.0, 0.6)
			draw_circle(o + Vector2(22, 7.5 + k * 2.6), 0.9, INK)
	var body := _fill([Vector2(-14, 2), Vector2(-6, -6), Vector2(4, -9), Vector2(8, -12.5), Vector2(12.5, -10), Vector2(18, -4), Vector2(18.5, 0), Vector2(12, 4.5), Vector2(4, 8), Vector2(-7, 7.5)], green)
	_wash(Vector2(-4, -1), Vector2(8, 4), Color("2a8f9c"), 0.8)
	_wash(Vector2(8, 4.5), Vector2(8, 2.4), Color("fbf3b0"), 1.6)
	_fur(body, 420, 2.6, 0.38, func(_p: Vector2) -> Vector2: return Vector2(1, 0.25), func(p: Vector2) -> float: return clampf(0.65 - (p.y + 9) * 0.05, 0.06, 0.7))
	for s: Array in [[-7, -2, 1.5], [-2, -4.5, 1.2], [-3, 1, 1.2], [3, -5, 1.0]]:
		draw_circle(Vector2(s[0], s[1]), s[2], INK)
	_outline(body, 0.7)
	_pen([Vector2(18.2, -2), Vector2(13, 0.6), Vector2(7.5, -1.2)], 0.7)
	draw_circle(Vector2(9, -9.2), 3.2, INK)
	draw_circle(Vector2(9, -9.2), 2.6, _hue(0.27))
	draw_circle(Vector2(9.5, -9.2), 1.5, INK)
	draw_circle(Vector2(9.0, -9.9), 0.55, PAPER)
	draw_set_transform(Vector2.ZERO)
	for c: Array in [[-10, -40, 2.4], [30, -36, 3.2], [-29, -14, 2.0], [2, -47, 1.5], [33, 30, 2.0]]:
		_star(Vector2(c[0], c[1]), c[2])


func _cup() -> void:  # the flowers: one cup, two cups, three and four, each with its own bloom
	var which := kind - 34
	var places: Array = [[[0, 0, 0.98]], [[-19, 9, 0.62], [19, 9, 0.62]], [[7, -17.0, 0.47], [-19, 28, 0.47], [19, 28, 0.47]], [[-16, -15, 0.45], [20, -15, 0.45], [-18, 29, 0.45], [18, 29, 0.45]]][which]
	_sky([[[-31, 20, 2.2], [31, 32, 1.8], [-29, 44, 1.5], [33, -32, 1.8]], [[0, -32, 2.4], [24, -40, 2.0], [-24, 49, 1.6], [32, -30, 1.4]], [[-25, -8, 2.4], [33, -28, 2.0], [-33, 4, 1.5]], [[36, -44, 1.5]]][which])
	for i in places.size():
		_base = Transform2D(0.0, Vector2.ONE * float(places[i][2]), 0.0, Vector2(places[i][0], places[i][1]))
		nib = lerpf(1.0, 1.0 / places[i][2], 0.5)
		_place(Vector2.ZERO)
		match which:
			0: _poppies()
			1: _iris(i == 1)
			2: _mum([0.22, 0.03, 0.12][i])
			3: _lotus([Color("ee6f9c"), Color("5f8be0"), Color("f2b53a"), Color("a566c9")][i])
		_chalice([[0.5], [0.05, 0.45], [0.5, 0.6, 0.7], [0.55, 0.05, 0.7, 0.3]][which][i])
	_base = Transform2D.IDENTITY
	nib = 1.0
	draw_set_transform(Vector2.ZERO)
	_mark(ROMAN[which])


func _iris(blue: bool) -> void:
	for side: float in [-1.0, 1.0]:  # blades of leaf
		for k in 2:
			var tip := Vector2(side * (25 - k * 8), -4 - k * 15)
			_leaf(Vector2(side * 2, 17), tip - Vector2(side * 2, 17), 2.6, _hue(0.47))
	for f: Array in [[0, -8, 1.3, 0.0]]:
		var at := Vector2(f[0], f[1])
		_pen([Vector2(0, 17), Vector2(f[0] * 0.45, 10), at], 1.6, INK, 1, 1)
		_place(at, f[3], f[2])
		for p: Array in [[Vector2(-15, 5), 6.0, 0.86], [Vector2(15, 5), 6.0, 0.86], [Vector2(-7, -16), 5.0, 0.76], [Vector2(7, -16), 5.0, 0.76], [Vector2(0, -18), 5.0, 0.70], [Vector2(0, 14), 7.0, 0.92]]:
			var way: Vector2 = p[0]
			var o := way.orthogonal().normalized() * float(p[1])
			var petal := _fill([Vector2.ZERO, way * 0.35 + o * 0.6, way * 0.8 + o, way * 1.06, way * 0.8 - o, way * 0.35 - o * 0.6], _hue(p[2] if blue else (p[2] - 0.70) * 1.1).lerp(PAPER, 0.28))
			_wash(way * 0.75, Vector2.ONE * float(p[1]) * 0.7, _hue(p[2] if blue else (p[2] - 0.70) * 1.1), 0.8)
			for j in 7:
				_pen([way * 0.15, way * (0.8 - absf(j - 3) * 0.06) + o * (j - 3) * 0.24], 0.34)
			_outline(petal, 0.55)
			if p[0].y > 0:
				_pen([Vector2.ZERO, way * 0.55], 2.2, _hue(0.30), 0.8, 0.0)
		_place(Vector2.ZERO)


func _mum(tint: float) -> void:
	for f: Array in [[0, -8, 24.0, tint]]:
		var at := Vector2(f[0], f[1])
		_pen([Vector2(0, 17), at], 1.8, INK, 1, 1)
		for side: float in [-1.0, 1.0]:
			_leaf(Vector2(side * 2, 16), Vector2(side * 24, -3), 4.0, _hue(0.47))
		for ring in 5:
			var n: int = [22, 19, 15, 11, 7][ring]
			var long: float = f[2] * (1.0 - ring * 0.17)
			for k in n:
				var w := Vector2.from_angle(TAU * (k + ring * 0.5) / n + ring * 0.3)
				var o := w.orthogonal() * long * 0.115
				var petal := _fill([at, at + w * long * 0.55 + o, at + w * long + o * 0.3, at + w * long * 0.96 - o * 0.5, at + w * long * 0.5 - o], _hue(f[3] + ring * 0.018).lerp(PAPER, 0.10 + ring * 0.05))
				for i in range(0, petal.size(), 2):
					draw_line(petal[i], petal[(i + 2) % petal.size()], INK, 0.38 * nib)


func _lotus(tip: Color) -> void:
	var at := Vector2(0, 15)
	for layer: Array in [[7, 30.0, 0.40, 6.2], [6, 24.0, 0.44, 6.0], [5, 17.0, 0.50, 5.2]]:
		var order := range(layer[0])
		order.sort_custom(func(a: int, b: int) -> bool: return absf(a - (layer[0] - 1) / 2.0) > absf(b - (layer[0] - 1) / 2.0))
		for k: int in order:
			var way := Vector2.from_angle(-PI / 2 + (k - (layer[0] - 1) / 2.0) * layer[2]) * float(layer[1])
			var o := way.orthogonal().normalized() * float(layer[3])
			var petal := _fill([at, at + way * 0.5 + o, at + way * 0.85 + o * 0.55, at + way * 1.05, at + way * 0.85 - o * 0.55, at + way * 0.5 - o], PAPER)
			_wash(at + way * 0.82, Vector2(4.2, 4.2), tip, 1.0)
			for j in 5:
				_pen([at + way * 0.25 + o * (j - 2) * 0.2, at + way * (0.86 - absf(j - 2) * 0.07) + o * (j - 2) * 0.3], 0.34)
			_outline(petal, 0.55)


func _poppies() -> void:
	for s: Array in [[Vector2(0, 16), Vector2(-3, 2), Vector2(-15, -7)], [Vector2(1, 16), Vector2(4, 0), Vector2(3, -19)], [Vector2(2, 16), Vector2(10, 5), Vector2(21, 2)]]:
		_pen(s, 1.3, INK, 1, 0.8)
	for f: Array in [[-16, -8, 11.5, 0.0], [4, -20, 12.5, 0.07], [22, 1, 10.0, 0.93]]:
		var at := Vector2(f[0], f[1])
		for k in 5:
			var a: float = TAU * k / 5 + f[2]
			var w := Vector2.from_angle(a)
			var o := w.orthogonal()
			var r: float = f[2]
			var petal := _fill([at + w * 1, at + w * r * 0.6 + o * r * 0.52, at + w * r + o * r * 0.26, at + w * r * 0.93, at + w * r - o * r * 0.26, at + w * r * 0.6 - o * r * 0.52], _hue(f[3]).lerp(PAPER, 0.12))
			_wash(at + w * r * 0.4, Vector2.ONE * r * 0.3, _hue(f[3]).darkened(0.35), 1.1)
			for j in 9:
				var q: float = a + (j - 4) * 0.13
				_pen([at + Vector2.from_angle(q) * r * 0.25, at + Vector2.from_angle(q) * r * _r.randf_range(0.6, 0.9)], 0.36)
			_outline(petal, 0.5)
		draw_circle(at, f[2] * 0.2, INK)
		for j in 14:
			var q := TAU * j / 14
			_pen([at, at + Vector2.from_angle(q) * f[2] * 0.34], 0.3)
			draw_circle(at + Vector2.from_angle(q) * f[2] * 0.36, 0.5, INK)


func _chalice(tint: float) -> void:
	var bowl := _flow([Vector2(-14, 15), Vector2(-13, 24), Vector2(-7, 31), Vector2(-2, 34), Vector2(-1.7, 42), Vector2(-4, 46), Vector2(-11, 49), Vector2(0, 51), Vector2(11, 49), Vector2(4, 46), Vector2(1.7, 42), Vector2(2, 34), Vector2(7, 31), Vector2(13, 24), Vector2(14, 15), Vector2(0, 16.5)], true)
	draw_colored_polygon(bowl, PAPER)
	_fur(bowl, 900, 4, 0.42, func(p: Vector2) -> Vector2: return Vector2(-p.x * 0.05, 1), func(p: Vector2) -> float:
		var half := 14.0 if p.y < 24 else (8.0 if p.y < 33 else (2.4 if p.y < 46 else 11.0))
		return clampf(smoothstep(-0.1, 1.0, p.x / half) + smoothstep(0.75, 1.0, -p.x / half) * 0.7, 0.03, 1))
	_outline(bowl, 0.8)
	_pen([Vector2(-14, 15), Vector2(-5, 17.4), Vector2(5, 17.4), Vector2(14, 15)], 1.0, INK, 0.7, 0.7)
	for k in 3:
		_pen([Vector2(-12.5 + k * 0.6, 20 + k * 0.9), Vector2(0, 22.6 + k * 0.9), Vector2(12.5 - k * 0.6, 20 + k * 0.9)], 0.5, _hue(clampf(tint + k * 0.06, 0, 1)), 0.8, 0.8)


func _fox() -> void:  # E, the Magician, and the trick that never ends
	_sky([[-30, -14, 2.4], [31, -12, 2.0], [-33, 16, 1.6], [-31, 40, 2.0], [-21, -26, 1.4], [36, 4, 1.3]])
	var loop := []
	for i in 65:
		var t := TAU * i / 64.0
		loop.append(Vector2(6, -33) + Vector2(cos(t) * 21, sin(t) * cos(t) * 17) / (1.0 + sin(t) * sin(t)))
	for pass_i in 2:
		for i in 64:
			draw_circle((loop[i] as Vector2).lerp(loop[i + 1], 0.5), 1.95 if pass_i == 0 else 1.4, INK if pass_i == 0 else _hue(absf(i / 32.0 - 1.0)))
			draw_circle(loop[i], 1.95 if pass_i == 0 else 1.4, INK if pass_i == 0 else _hue(absf(i / 32.0 - 1.0)))
	var red := Color("ec7a35")
	var tail := _fill([Vector2(6, 50), Vector2(20, 51.5), Vector2(32, 44), Vector2(35, 28), Vector2(29, 13), Vector2(25, 24), Vector2(21, 36), Vector2(10, 42)], red)
	_fur(tail, 700, 5, 0.42, func(p: Vector2) -> Vector2: return Vector2(0.35, -1) if p.x > 20 else Vector2(1, -0.2), func(p: Vector2) -> float: return clampf(0.25 + (p.x - 24) * 0.05, 0.12, 0.8))
	draw_colored_polygon(_flow([Vector2(34.4, 24), Vector2(29, 13), Vector2(26, 22), Vector2(28.5, 25), Vector2(31, 22.5)], true), PAPER)
	_outline(tail, 0.7)
	var body := _fill([Vector2(-13, 51.5), Vector2(-16, 42), Vector2(-12, 28), Vector2(-7, 16), Vector2(7, 16), Vector2(12, 28), Vector2(16, 42), Vector2(13, 51.5)], red)
	_fill([Vector2(-7, 17), Vector2(-8, 27), Vector2(0, 42), Vector2(8, 27), Vector2(7, 17)], PAPER)
	_fur(body, 1000, 4.6, 0.4, func(p: Vector2) -> Vector2: return Vector2(p.x * 0.05, 1), func(p: Vector2) -> float: return clampf(smoothstep(6, 16, absf(p.x)) * 0.8 + exp(-pow(p.x / 0.9, 2)) * smoothstep(38, 45, p.y), 0.07, 1))
	for side: float in [-1.0, 1.0]:  # dark socks
		_fill([Vector2(side * 1.2, 42), Vector2(side * 6.4, 41), Vector2(side * 7, 51), Vector2(side * 1.0, 51.4)], INK)
		_pen([Vector2(side * 3.2, 51.2), Vector2(side * 3.4, 48.8)], 0.5, PAPER)
	_outline(body, 0.8)
	for side: float in [-1.0, 1.0]:
		var ear := _fill([Vector2(side * 2.5, -3), Vector2(side * 9, -18), Vector2(side * 13, -16), Vector2(side * 13.5, 1)], red)
		draw_colored_polygon(PackedVector2Array([Vector2(side * 6, -5), Vector2(side * 10, -15.5), Vector2(side * 11.8, -2)]), INK)
		_outline(ear, 0.7)
	var head := _fill([Vector2(0, -6), Vector2(8, -5), Vector2(14.5, 1), Vector2(17, 7), Vector2(9, 12), Vector2(3.4, 19), Vector2(0, 21), Vector2(-3.4, 19), Vector2(-9, 12), Vector2(-17, 7), Vector2(-14.5, 1), Vector2(-8, -5)], red)
	for side: float in [-1.0, 1.0]:
		_fill([Vector2(side * 16.3, 7), Vector2(side * 10.5, 5.4), Vector2(side * 4, 9), Vector2(side * 1.4, 16), Vector2(side * 2.6, 19), Vector2(side * 8.6, 11.8)], PAPER)
	_fur(head, 620, 3.2, 0.36, func(p: Vector2) -> Vector2: return p - Vector2(0, 16), func(p: Vector2) -> float: return clampf(0.5 - (p.y + 6) * 0.045, 0.03, 0.6))
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(side * 6.3, 5.2)
		_fill([eye + Vector2(-side * 2.5, 1.6), eye + Vector2(0, -1.5), eye + Vector2(side * 2.7, -1.0), eye + Vector2(side * 0.5, 1.4)], INK)
		draw_circle(eye + Vector2(0, -0.1), 1.0, _hue(0.28))
		draw_circle(eye + Vector2(0, -0.1), 0.55, INK)
		for k in 3:
			_pen([Vector2(side * 3, 15.5 + k * 0.8), Vector2(side * 10, 14.6 + k * 2), Vector2(side * 15, 15 + k * 3)], 0.28)
	_fill([Vector2(-2.3, 17), Vector2(0, 16), Vector2(2.3, 17), Vector2(0, 20)], INK)
	_outline(head, 0.7)
	_mark("E")


func _koi() -> void:  # S, Justice: two that always balance
	for ring in 13:
		for part in 9:
			var a := TAU * part / 9 + ring * 0.37
			var pts := []
			for k in 6:
				pts.append(Vector2(0, 11) + Vector2.from_angle(a + k * 0.115) * Vector2(1, 1.06) * (10 + ring * 2.35))
			_pen(pts, 0.5, INK if ring % 3 else _hue(0.56), 0.2, 0.2)
	_blade(Vector2(0, 50), Vector2(0, -27), 0.5, 1.25, 1.0)
	for turn in 2:
		draw_set_transform(Vector2(0, 11), turn * PI)
		var spots: Color = _hue(0.0) if turn == 0 else _hue(0.72)
		var spine := _flow([Vector2(13, -25), Vector2(20, -19), Vector2(24.5, -9), Vector2(25, 1), Vector2(22, 10), Vector2(17, 17), Vector2(12, 21)])
		var widths := [3.6, 6.2, 7.2, 6.4, 4.6, 2.8, 1.5]
		for side: float in [-1.0, 1.0]:  # fins
			var fin := _fill([Vector2(23 + side * 5.5, -12), Vector2(23 + side * 13, -11 if side > 0 else -6), Vector2(23 + side * 12.5, -3 if side > 0 else 1), Vector2(24 + side * 6, -5)], PAPER)
			for k in 5:
				_pen([Vector2(23.5 + side * 6, -10 + k), Vector2(23 + side * 12, -9 + k * 1.9)], 0.35)
			_outline(fin, 0.5)
		var fan := _fill([Vector2(13, 20.5), Vector2(8, 18), Vector2(1, 18.5), Vector2(4.5, 23.5), Vector2(3, 31), Vector2(10, 28)], PAPER)
		_wash(Vector2(6, 23), Vector2(3.4, 4), spots, 0.9)
		for tip: Vector2 in [Vector2(3, 19), Vector2(5, 20.5), Vector2(5.5, 22.5), Vector2(5, 25), Vector2(4.5, 28), Vector2(7, 28)]:
			_pen([Vector2(12, 21), tip], 0.35)
		_outline(fan, 0.55)
		for pass_i in 2:
			for i in spine.size():
				var t := float(i) / (spine.size() - 1) * 6.0
				var w: float = lerpf(widths[int(t)], widths[mini(int(t) + 1, 6)], fposmod(t, 1))
				draw_circle(spine[i], w + (0.7 if pass_i == 0 else 0.0), INK if pass_i == 0 else PAPER)
		for b: Array in [[24, -9, 5.8], [23.5, 4, 4.6]]:
			_wash(Vector2(b[0], b[1]), Vector2(b[2], b[2]) * 0.95, spots, 2.0)
		for i in range(12, spine.size() - 3, 3):  # scales
			var t := float(i) / (spine.size() - 1) * 6.0
			var w: float = lerpf(widths[int(t)], widths[mini(int(t) + 1, 6)], fposmod(t, 1))
			var d := (spine[i + 1] - spine[i - 1]).normalized()
			for k in 3:
				var c := spine[i] + d.orthogonal() * (k - 1 + (0.5 if (i / 3) % 2 else 0.0)) * w * 0.62
				if c.distance_to(spine[i]) < w - 1.3:
					_pen([c + d.orthogonal() * 1.3 - d * 0.3, c + d * 0.9, c - d.orthogonal() * 1.3 - d * 0.3], 0.38, INK, 0.5, 0.5)
		_pen([Vector2(16.5, -14.5), Vector2(20.5, -17.5), Vector2(24.3, -20)], 0.6)
		for e: Vector2 in [Vector2(12.6, -21.2), Vector2(17.6, -24.8)]:
			draw_circle(e, 1.3, INK)
			draw_circle(e + Vector2(-0.3, -0.3), 0.45, PAPER)
		_pen([Vector2(10.4, -24), Vector2(7.6, -24), Vector2(6.2, -22)], 0.6)
		_pen([Vector2(12.4, -28), Vector2(11, -30.5), Vector2(12.4, -32.4)], 0.6)
	draw_set_transform(Vector2.ZERO)
	_mark("S")


## Like a horse's: a high brow, a round cheek, and a long thin snout, facing left.
func _seahorse_head() -> void:
	for k in 5:  # its coronet, five small points
		var root := Vector2(11.4 + k * 1.75, -23.0 - 0.9 * sin(PI * k / 4.0))
		var way := Vector2.from_angle(-PI / 2 - 0.42 + k * 0.26) * (4.0 + 1.5 * sin(PI * k / 4.0))
		var o := way.orthogonal().normalized() * 1.15
		draw_colored_polygon(PackedVector2Array([root - o - way * 0.2, root + way, root + o - way * 0.2]), INK)
		_pen([root, root + way * 0.66], 0.55, _hue(0.16), 1.0, 0.2)
	var head := _fill([Vector2(21.7, -3.5), Vector2(22.8, -9), Vector2(22.4, -15), Vector2(20, -20.2), Vector2(16.2, -23), Vector2(12.0, -23.2), Vector2(8.8, -20.8), Vector2(7.2, -17.4),
		Vector2(4.9, -14.6), Vector2(2.5, -12.7), Vector2(0.9, -12.5), Vector2(0.5, -10.6), Vector2(1.5, -8.9), Vector2(3.1, -9.4), Vector2(5.6, -10.9), Vector2(8.2, -11.5), Vector2(10.3, -9.8), Vector2(12.9, -7.6), Vector2(13.3, -3.5), Vector2(17.5, -2.4)], PAPER)
	_fur(head, 420, 2.6, 0.36, func(p: Vector2) -> Vector2: return (p - Vector2(12, -14)).orthogonal(), func(p: Vector2) -> float: return smoothstep(7.0, 11.0, p.distance_to(Vector2(12.2, -14.5))) * float(p.x > 12) * 0.9)
	_wash(Vector2(11.6, -12.3), Vector2(1.9, 1.5), _hue(0.0), 0.55)
	_outline(head, 0.8)
	_pen([Vector2(15.6, -18.6), Vector2(17.6, -14.8), Vector2(16.6, -10.6), Vector2(13.6, -8.4)], 0.75, INK, 0.2, 0.3)  # the gill
	for k in 3:
		_pen([Vector2(18.6 + k * 0.5, -16.6 + k * 2.6), Vector2(20.6 + k * 0.4, -16.0 + k * 2.6), Vector2(22.2, -16.6 + k * 2.8)], 0.45, INK, 0.5, 0.5)
	for k in 3:  # creases round the snout
		var at := Vector2(6.9, -14.0).lerp(Vector2(3.1, -11.1), k / 2.0)
		_pen([at + Vector2(-0.3, -1.3), at + Vector2(0.5, 0.0), at + Vector2(0.7, 1.3)], 0.36, INK, 0.6, 0.3)
	_pen([Vector2(0.7, -10.5), Vector2(2.0, -10.5)], 0.4, INK, 1.0, 0.2)
	var eye := Vector2(11.9, -17.0)
	draw_circle(eye, 2.15, INK)
	_pen([eye + Vector2(-1.3, 0.7), eye + Vector2(0, 1.45), eye + Vector2(1.3, 0.7)], 0.6, _hue(0.6), 0.2, 0.2)
	draw_circle(eye + Vector2(-0.6, -0.6), 0.62, PAPER)
	draw_circle(eye + Vector2(0.75, 0.35), 0.28, PAPER)
	_pen([eye + Vector2(-2.7, -0.8), eye + Vector2(-0.6, -2.6), eye + Vector2(2.6, -1.4)], 0.7, INK, 0.3, 0.3)


## A jagged line that narrows to a point, with sharp corners.
func _jag(points: Array, wide: float, color: Color, more := 0.0) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var n := points.size()
	for i in n:
		var a: Vector2 = ((points[i] as Vector2) - points[maxi(i - 1, 0)]).normalized()
		var b: Vector2 = ((points[mini(i + 1, n - 1)] as Vector2) - points[i]).normalized()
		if i == 0:
			a = b
		if i == n - 1:
			b = a
		var miter := (a.orthogonal() + b.orthogonal()).normalized()
		var w := (wide * (1.0 - i / float(n - 1)) + more) / 2 / maxf(miter.dot(a.orthogonal()), 0.5)
		left.append(points[i] + miter * w)
		right.append(points[i] - miter * w)
	for i in n - 1:
		draw_primitive(PackedVector2Array([left[i], left[i + 1], right[i + 1], right[i]]), PackedColorArray([color, color, color, color]), PackedVector2Array())


## A cloud scratched out of the dark: bright along the top of each billow, fading to
## nothing below. Each lobe is its middle and how big it is; `floor_y` is the flat underside.
func _cloud(lobes: Array, floor_y: float) -> void:
	for n in lobes.size():
		var lobe: Vector3 = lobes[n]
		var middle := Vector2(lobe.x, lobe.y)
		for i in int(lobe.z * 34):
			var way := Vector2.from_angle(_r.randf_range(-PI - 0.25, 0.25))
			var out := 1.0 - 0.75 * pow(_r.randf(), 1.7)  # most of them near the edge
			var at := middle + way * lobe.z * out
			var hidden := at.y > floor_y
			for k in lobes.size():  # billows in front cover those behind
				if k != n and absf(k - 1.4) < absf(n - 1.4) and at.distance_to(Vector2(lobes[k].x, lobes[k].y)) < lobes[k].z * 1.04:
					hidden = true
			if hidden:
				continue
			var turn := _r.randf_range(0.18, 0.42)
			var line := []
			for k in 3:
				line.append(middle + way.rotated((k - 1) * turn) * lobe.z * (out + _r.randf_range(-0.03, 0.03)))
			if line[0].y > floor_y + 0.3 or line[2].y > floor_y + 0.3:
				continue
			_pen(line, lerpf(0.24, 0.62, out) * _r.randf_range(0.7, 1.2), PAPER, 0.1, 0.0)
	var from: float = lobes[0].x - lobes[0].z
	var to: float = lobes[-1].x + lobes[-1].z
	for i in 16:  # rain-dark underneath, a few long strokes
		var x := _r.randf_range(from, to - 5.0)
		_pen([Vector2(x, floor_y + _r.randf_range(-0.9, 0.7)), Vector2(minf(x + _r.randf_range(3, 8), to), floor_y + _r.randf_range(-0.9, 0.7))], 0.34, PAPER, 0.1, 0.0)


func _lighthouse() -> void:  # N, the Tower
	_dark(func(p: Vector2) -> float: return clampf((44.0 - p.y) / 10.0, 0, 1) * (1.0 - 0.92 * float(p.x > 4 and absf(p.y + 14 - (p.x - 4) * 0.10) < 2.0 + (p.x - 4) * 0.28)))
	for k in 16:  # its beam
		var y := lerpf(-1.0, 1.0, k / 15.0)
		_pen([Vector2(5, -14 + y * 2), Vector2(38.5, -10.6 + y * 10)], 0.7, _hue(0.30 + 0.05 * sin(k * 2.1)), 0.9, 0.9)
	_cloud([Vector3(12, -45.5, 4.5), Vector3(18.5, -48, 5.5), Vector3(26, -48.5, 5.5), Vector3(33, -46, 4.5)], -42.0)
	_cloud([Vector3(-33, -25, 3.6), Vector3(-27, -27.5, 5.0), Vector3(-20, -26, 4.2), Vector3(-15, -24.2, 2.8)], -22.0)
	var bolt := [Vector2(26.5, -44.6), Vector2(18.2, -41), Vector2(20.4, -37.6), Vector2(10.6, -35.4), Vector2(13.0, -31.6), Vector2(4.2, -30.2), Vector2(5.6, -27.4), Vector2(-1.5, -25.4)]
	var forks := [[bolt[2], Vector2(24.4, -34.6), Vector2(23.2, -31.8), Vector2(28.6, -28.4), Vector2(28.0, -25.4)], [bolt[4], Vector2(16.4, -29.2), Vector2(15.4, -27.0), Vector2(18.6, -23.6)], [bolt[3], Vector2(6.4, -37.2), Vector2(4.8, -35.6), Vector2(0.6, -37.0)]]
	for i in bolt.size() - 1:  # the air lit up around it
		for k in 22:
			var at: Vector2 = (bolt[i] as Vector2).lerp(bolt[i + 1], _r.randf())
			var way: Vector2 = ((bolt[i + 1] as Vector2) - bolt[i]).orthogonal().normalized() * (1.0 if k % 2 else -1.0)
			_pen([at + way * 1.6, at + way.rotated(_r.randf_range(-0.4, 0.4)) * _r.randf_range(2.8, 5.0)], 0.34, Color(PAPER, 0.85), 0.8, 0.0)
	for fork: Array in forks:
		_jag(fork, 1.5, PAPER, 0.5)
		_jag(fork, 1.2, _hue(0.30))
	_jag(bolt, 3.4, INK, 2.2)
	_jag(bolt, 3.4, PAPER, 1.0)
	_jag(bolt, 3.0, _hue(0.32), 0.3)
	_jag(bolt, 1.2, Color("fff6cf"), 0.0)
	var tower := PackedVector2Array([Vector2(-8, -7), Vector2(5, -7), Vector2(10, 43), Vector2(-14, 43)])
	draw_colored_polygon(tower, PAPER)
	for band in 3:
		var t0 := 0.14 + band * 0.31
		var t1 := t0 + 0.15
		draw_colored_polygon(PackedVector2Array([Vector2(lerpf(-8, -14, t0), lerpf(-7, 43, t0)), Vector2(lerpf(5, 10, t0), lerpf(-7, 43, t0)), Vector2(lerpf(5, 10, t1), lerpf(-7, 43, t1)), Vector2(lerpf(-8, -14, t1), lerpf(-7, 43, t1))]), _hue(0.0))
	_fur(tower, 1100, 4.2, 0.45, func(_p: Vector2) -> Vector2: return Vector2(0.03, 1), func(p: Vector2) -> float: return clampf(smoothstep(-5, 9, p.x), 0.04, 1))
	for side: Array in [[tower[0], tower[3]], [tower[1], tower[2]]]:
		_pen(side, 0.8, INK, 1.0, 1.0)
	draw_rect(Rect2(-7, -19, 11, 12), _hue(0.30))
	for x: float in [-7.0, -3.3, 0.4, 4.0]:
		_pen([Vector2(x, -19), Vector2(x, -7)], 0.8, INK, 1, 1)
	_pen([Vector2(-11, -7), Vector2(8, -7)], 2.4, INK, 1, 1)
	_pen([Vector2(-11, -6.4), Vector2(8, -6.4)], 0.5, PAPER, 1, 1)
	draw_colored_polygon(PackedVector2Array([Vector2(-9, -18.5), Vector2(-1.5, -26), Vector2(6, -18.5)]), PAPER)
	draw_colored_polygon(PackedVector2Array([Vector2(-7.6, -19), Vector2(-1.5, -25), Vector2(4.6, -19)]), INK)
	for k in 7:  # where it strikes
		var way := Vector2.from_angle(-PI / 2 + (k - 3) * 0.48)
		_pen([Vector2(-1.5, -25.6) + way * 1.4, Vector2(-1.5, -25.6) + way * (4.4 if k % 2 else 3.2)], 0.6, _hue(0.30), 1.0, 0.0)
	for y: float in [6.0, 24.0]:
		_fill([Vector2(-3.4, y + 3), Vector2(-3.4, y - 1), Vector2(-1.8, y - 3), Vector2(-0.2, y - 1), Vector2(-0.2, y + 3)], INK)
	for row in 4:  # the sea gets up
		var y := 39.0 + row * 3.6
		for w in 6:
			var x := -45.0 + w * 15 + (row % 2) * 7.5
			var wave := [Vector2(x, y + 3), Vector2(x + 5, y - 2.5), Vector2(x + 10, y - 4), Vector2(x + 13, y - 1), Vector2(x + 10.5, y - 0.6), Vector2(x + 12, y + 3.5)]
			var ok := x > -37.5 and x + 13 < 38.5
			if ok:
				_fill(wave + [Vector2(x + 8, y + 5)], PAPER)
				_pen(wave, 1.1, INK, 0.3, 0.4)
				for k in 3:
					_pen([Vector2(x + 2 + k * 1.7, y + 3), Vector2(x + 6 + k * 1.3, y - 0.8 + k * 0.4), Vector2(x + 9 + k * 0.6, y - 2.4 + k * 0.7)], 0.5, _hue(0.6) if k == 1 else INK)
	_mark("N", PAPER)


func _turtle() -> void:  # F, the World, on somebody's back
	for ring in 2:
		for i in 24:
			var a := TAU * (i + ring * 0.5) / 24 + 0.06
			var at := Vector2(0, 10) + Vector2.from_angle(a) * Vector2(32.5 - ring * 3.5, 36.5 - ring * 3.5)
			_leaf(at, Vector2.from_angle(a + PI / 2 + (-0.55 if ring == 0 else 0.5)) * 9.5, 2.3, _hue(0.44 + 0.05 * (i % 3)))
	var skin := Color("7cc07a")
	for side: float in [-1.0, 1.0]:
		for limb: Array in [[Vector2(side * 9, -3), Vector2(side * 17, -11), Vector2(side * 24, -7), Vector2(side * 25, 3), Vector2(side * 21, -1), Vector2(side * 12, 5)], [Vector2(side * 8, 24), Vector2(side * 14, 27), Vector2(side * 17, 33), Vector2(side * 12, 34), Vector2(side * 5, 29)]]:
			var flipper := _fill(limb, skin)
			for k in 26:
				var p: Vector2 = (limb[0] as Vector2).lerp(limb[2], _r.randf()) + Vector2(_r.randf_range(-3, 3), _r.randf_range(-1, 6))
				if Geometry2D.is_point_in_polygon(p, flipper):
					draw_circle(p, _r.randf_range(0.5, 1.1), INK)
			_outline(flipper, 0.7)
	var head := _fill([Vector2(-3.5, -5), Vector2(-5, -12), Vector2(0, -18), Vector2(5, -12), Vector2(3.5, -5)], skin)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * 3.3, -12), 1.1, INK)
		_pen([Vector2(side * 1.0, -7), Vector2(side * 1.6, -14)], 0.5)
	_outline(head, 0.7)
	var shell := _fill([Vector2(0, -7), Vector2(11, -2), Vector2(15, 9), Vector2(11, 22), Vector2(0, 32), Vector2(-11, 22), Vector2(-15, 9), Vector2(-11, -2)], _hue(0.72).lerp(PAPER, 0.15))
	for land: Array in [[-5, 4, 6, 7], [7, 14, 5, 6], [-4, 22, 5, 4], [6, 0, 3.4, 2.6]]:
		_wash(Vector2(land[0], land[1]), Vector2(land[2], land[3]), Color("3fa157"), 2.6)
	for i in 5:  # the plates of it
		var y := -3.0 + i * 7.0
		for side: float in [-1.0, 1.0]:
			_pen([Vector2(0, y - 1.5), Vector2(side * 4.4, y + 1.2), Vector2(side * 4.4, y + 4.6), Vector2(0, y + 5.5)], 0.7, INK, 1, 1)
			if i in [0, 1, 2, 3]:
				_pen([Vector2(side * 4.4, y + 3), Vector2(side * (13.0 - absf(i - 1.4) * 1.6), y + 2.0 + i * 0.8)], 0.7, INK, 1, 1)
	_fur(shell, 560, 3, 0.36, func(p: Vector2) -> Vector2: return p - Vector2(0, 11), func(p: Vector2) -> float: return clampf(((p - Vector2(0, 12)) / Vector2(15, 19)).length() - 0.45, 0.03, 0.8))
	_outline(shell, 1.3)
	_mark("F")


func _spring() -> void:  # the Star, over a branch in blossom
	var at := Vector2(5, -2)
	for i in 160:
		var a := TAU * i / 160
		var far := (_r.randf_range(23, 29) if i % 9 == 0 else (_r.randf_range(16, 22) if i % 3 == 0 else _r.randf_range(10, 15)))
		_pen([at + Vector2.from_angle(a) * 4.0, at + Vector2.from_angle(a) * far * _r.randf_range(0.92, 1.0)], 0.72, _hue(absf(fposmod(i / 160.0 + 0.1, 1.0) * 2 - 1)), 1.0, 0.0)
	for i in 36:  # brightest in the middle
		_pen([at + Vector2.from_angle(TAU * i / 36) * 8.0, at], 1.1, _hue(0.30).lerp(PAPER, 0.35), 0.0, 0.9)
	draw_circle(at, 3.0, Color("fffbe6"))
	var bough := [Vector2(-38, 46), Vector2(-20, 41), Vector2(-4, 43), Vector2(14, 34), Vector2(33, 31)]
	_pen(bough, 5.0, INK, 1.0, 0.2)
	for twig: Array in [[Vector2(-22, 41), Vector2(-25, 30), Vector2(-20, 20)], [Vector2(2, 42), Vector2(10, 47), Vector2(24, 48)], [Vector2(13, 34), Vector2(18, 26), Vector2(28, 21)], [Vector2(-8, 42), Vector2(-5, 35), Vector2(-7, 29)]]:
		_pen(twig, 2.0, INK, 1.0, 0.2)
	for k in 40:
		var t := _r.randf()
		var p := _flow(bough)[int(t * 24)] + Vector2(0, _r.randf_range(-1.2, 1.2))
		_pen([p, p + Vector2(3.5, -0.4)], 0.35, PAPER)
	for b: Array in [[-20, 20, 6.0], [-29, 35, 5.4], [-7, 28, 5.6], [5, 44, 5.0], [26, 47, 5.6], [29, 21, 6.0], [32, 32, 5.0], [15, 29, 4.8], [-16, 46, 4.8]]:
		var c := Vector2(b[0], b[1])
		var turn := _r.randf() * TAU
		for k in 5:
			var w := Vector2.from_angle(turn + TAU * k / 5) * float(b[2])
			var o := w.orthogonal() * 0.46
			var petal := _fill([c, c + w * 0.6 + o, c + w + o * 0.5, c + w * 0.86, c + w - o * 0.5, c + w * 0.6 - o], PAPER)
			_wash(c + w * 0.45, Vector2.ONE * float(b[2]) * 0.3, Color("ee6f9c"), 1.3)
			_outline(petal, 0.42)
		for k in 7:
			_pen([c, c + Vector2.from_angle(TAU * k / 7) * b[2] * 0.42], 0.3)
		draw_circle(c, 0.8, INK)
	_mark("I")
	_season("SPR")


func _nautilus() -> void:  # fall: the Wheel, still turning
	for leaf: Array in [[-31, -19, 9, 0.9, 0.05], [30, -24, 9, 2.0, 0.16], [-32, 36, 9, -0.5, 0.0], [-12, 48, 8, 0.2, 0.17], [16, 49, 9, -0.3, 0.06], [33, 38, 9, -1.2, 0.0], [34, 5, 7, 1.7, 0.20], [-36, 8, 7, 1.3, 0.14]]:
		_leaf(Vector2(leaf[0], leaf[1]) - Vector2.from_angle(leaf[3]) * leaf[2] * 0.5, Vector2.from_angle(leaf[3]) * float(leaf[2]) * 1.25, 2.9, _hue(leaf[4]))
	var heart := Vector2(1, 15)
	var spin := func(t: float) -> Vector2: return heart + Vector2.from_angle(t) * 1.36 * exp(0.175 * t)
	var last := TAU * 2.95
	var shell := PackedVector2Array()
	for i in 73:
		shell.append(spin.call(last - TAU * i / 72.0))
	draw_colored_polygon(shell, PAPER)
	for i in 300:  # color, chamber by chamber
		var t := lerpf(TAU, last, i / 299.0)
		var outer: Vector2 = spin.call(t)
		var inner: Vector2 = spin.call(t - TAU)
		_pen([inner, outer], 1.5, _hue(fposmod(i / 300.0 * 1.0, 1.0)).lerp(PAPER, 0.25), 1, 1)
	for i in 22:
		var t := last - 0.45 - i * 0.56
		if t < TAU:
			break
		var outer: Vector2 = spin.call(t)
		var inner: Vector2 = spin.call(t - TAU + 0.15)
		var bow := (outer - inner).orthogonal() * 0.20
		_pen([inner, inner.lerp(outer, 0.5) + bow, outer], 1.0, INK, 0.8, 0.9)
		for k in 9:
			var p := inner.lerp(outer, 0.25 + k * 0.085) + bow * (1 - pow((0.25 + k * 0.085) * 2 - 1, 2))
			_pen([p, p + bow.normalized() * _r.randf_range(1.5, 4.0) * minf(1.0, outer.distance_to(inner) / 12.0)], 0.38)
	var line := []
	for i in 90:
		line.append(spin.call(last * i / 89.0))
	for i in 89:
		draw_line(line[i], line[i + 1], INK, 0.6 + 1.0 * i / 89.0)
		draw_circle(line[i + 1], 0.3 + 0.5 * i / 89.0, INK)
	_pen([spin.call(last), (spin.call(last) as Vector2).lerp(spin.call(last - TAU), 0.5) + Vector2(-2, -2), spin.call(last - TAU)], 1.4, INK, 1, 1)
	_mark("III")
	_season("FAL")


func _wolf() -> void:  # winter: the Moon, and someone singing to it
	var moon := Vector2(3, 5)
	_dark(func(p: Vector2) -> float: return smoothstep(27.5, 29.5, p.distance_to(moon)) * clampf((40.0 - p.y) / 8.0, 0, 1))
	draw_circle(moon, 27.8, PAPER)
	for c: Array in [[-12, -4, 7, 0.62], [17, -12, 6, 0.75], [21, 8, 5.5, 0.55], [-6, -15, 5, 0.9], [-15, 12, 5, 0.5]]:
		_wash(Vector2(c[0], c[1]), Vector2(c[2], c[2] * 0.85), _hue(c[3]), 0.5)
	var disc := PackedVector2Array()
	for i in 64:
		disc.append(moon + Vector2.from_angle(TAU * i / 64) * 27.4)
	_fur(disc, 420, 3.4, 0.34, func(_p: Vector2) -> Vector2: return Vector2(1, 0.4), func(p: Vector2) -> float: return clampf(smoothstep(8, 28, (p - moon).dot(Vector2(0.8, 0.6))), 0.02, 0.7))
	var hill := _fill([Vector2(-38, 53), Vector2(-38, 43), Vector2(-20, 38), Vector2(0, 36), Vector2(20, 39), Vector2(38, 44), Vector2(38, 53)], PAPER)
	_fur(hill, 200, 5, 0.45, func(p: Vector2) -> Vector2: return Vector2(1, p.x * 0.006), func(p: Vector2) -> float: return clampf((p.y - 40) / 18.0, 0.05, 0.6) * float(p.x < 31 and p.x > -37 and p.y < 51), _hue(0.68))
	for tree: Array in [[-31, 47, 27], [-22, 44, 16], [32, 49, 24], [25, 46, 13]]:  # pines under snow
		for k in 15:
			var t := (k + 1) / 15.0
			var at := Vector2(tree[0], tree[1] - tree[2] * (1 - t))
			for side: float in [-1.0, 1.0]:
				_pen([at, at + Vector2(side * tree[2] * 0.14 * t, 0.8), at + Vector2(side * minf(tree[2] * 0.28 * t, 7.0), 2.6 * t + 0.6)], 1.9, INK, 1, 0.1)
				_pen([at + Vector2(side * 0.5, -0.5), at + Vector2(side * tree[2] * 0.2 * t, 0.9)], 0.6, PAPER)
	# seated, muzzle to the sky, all in shadow
	draw_set_transform(Vector2(1, 39), 0.0, Vector2.ONE * 1.18)
	_pen([Vector2(-5, -2.2), Vector2(-12, -1.2), Vector2(-17, -3.5), Vector2(-20, -8)], 4.6, INK, 1.0, 0.1)
	_fill([Vector2(-8, 0), Vector2(-9.6, -6), Vector2(-7.6, -14), Vector2(-3, -21), Vector2(-0.6, -27), Vector2(-0.4, -31), Vector2(3, -33), Vector2(7.5, -28), Vector2(8.3, -22), Vector2(7.4, -14), Vector2(7.2, -6), Vector2(8.6, 0), Vector2(4.4, 0.4), Vector2(3.6, -6), Vector2(1.5, -5), Vector2(1, 0.4)], INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-0.6, -29), Vector2(-0.2, -33.5), Vector2(4, -38), Vector2(9.6, -44.5), Vector2(11.0, -44.0), Vector2(8.6, -38.2), Vector2(12.0, -41.0), Vector2(12.5, -40.0), Vector2(8.6, -34), Vector2(7.6, -27)]), INK)  # head, mouth open
	draw_colored_polygon(PackedVector2Array([Vector2(0.4, -32.5), Vector2(-4.8, -34.4), Vector2(-1.2, -29)]), INK)  # ears laid back
	draw_colored_polygon(PackedVector2Array([Vector2(1.6, -34.5), Vector2(-2.6, -37.8), Vector2(0, -31.5)]), INK)
	for k in 9:  # ruff
		_pen([Vector2(-1.5 - k * 0.75, -27 + k * 1.9), Vector2(-4.4 - k * 0.8, -24.5 + k * 2.0)], 1.3, INK, 1, 0)
		_pen([Vector2(7.5, -27 + k * 1.3), Vector2(9.4 - k * 0.1, -24.6 + k * 1.4)], 1.1, INK, 1, 0)
	for k in 26:
		var at := Vector2(_r.randf_range(-3.5, 6), _r.randf_range(-26, -8))
		_pen([at, at + Vector2(-0.8, 2.8)], 0.28, PAPER)
	_pen([Vector2(4.0, -36.2), Vector2(5.4, -36.6)], 0.45, PAPER)
	draw_set_transform(Vector2.ZERO)
	for c: Array in [[-31, -20, 2.2], [-3, -40, 1.7], [-33, 4, 1.6], [35, -18, 2.0], [-22, -29, 1.3]]:
		_star(Vector2(c[0], c[1]), c[2])
	for i in 26:
		draw_circle(Vector2(_r.randf_range(-37, 37), _r.randf_range(-26, 50)), _r.randf_range(0.4, 0.8), PAPER)
	_mark("IV", PAPER)
	_season("WIN", Color("ff8a7a"))


func _back() -> void:  # the same either way up: the moon's whole month round one open flower of light
	draw_rect(Rect2(-CARD / 2, CARD), INK)  # out to the edges, as it lies under clear resin
	for half in 2:
		draw_set_transform(Vector2.ZERO, PI * half)
		_r.seed = 77
		for i in 330:
			var at := Vector2(_r.randf_range(-47, 47), _r.randf_range(-62, 0))
			if at.length() > 29:
				_pen([at, at + Vector2(0.3, _r.randf_range(1.5, 3.4))], 0.2, Color(PAPER, 0.75))
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2.ZERO, 28.5, INK)
	for i in 180:
		var way := Vector2.from_angle(TAU * i / 180)
		_pen([way * 9.5, way * (26.5 if i % 15 == 0 else (23.0 if i % 3 else 20.0))], 0.85, _hue(absf(fposmod(i / 90.0, 1.0) * 2 - 1)), 1.0, 0.0)
	_ring(Vector2.ZERO, 9.0, 0.9, PAPER)
	for i in 6:  # petals drawn in one line
		for side: float in [-1.0, 1.0]:
			var w := Vector2.from_angle(i * TAU / 6)
			_pen([Vector2.ZERO, w * 4 + w.orthogonal() * side * 2.2, w * 8.6], 0.6, PAPER, 1, 1)
	for half in 2:
		draw_set_transform(Vector2.ZERO, PI * half)
		for i in 5:
			var at := Vector2((i - 2) * 14.0, -43 + absf(i - 2) * 3.0)
			var r: float = [3.4, 4.3, 5.6, 4.3, 3.4][i]
			if i == 2:
				draw_circle(at, r, PAPER)
				_wash(at + Vector2(1, 1), Vector2(3, 2.6), _hue(0.7), 0.5)
			else:
				var horns := []
				var s := -1.0 if i < 2 else 1.0
				for k in 17:
					horns.append(at + Vector2(cos(-PI / 2 + PI * k / 16.0) * r * s, sin(-PI / 2 + PI * k / 16.0) * r))
				for k in range(15, 0, -1):
					horns.append(at + Vector2(cos(-PI / 2 + PI * k / 16.0) * r * s * (0.5 if i in [0, 4] else -0.35), sin(-PI / 2 + PI * k / 16.0) * r))
				draw_colored_polygon(PackedVector2Array(horns), PAPER)
		for c: Array in [[-33, -25, 3.0], [33, -25, 3.0], [-20, -31, 1.7], [20, -31, 1.7], [0, -33, 2.2], [-35, -8, 1.7], [35, -8, 1.7]]:
			_star(Vector2(c[0], c[1]), c[2])
	draw_set_transform(Vector2.ZERO)
