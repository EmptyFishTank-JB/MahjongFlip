extends "lacquer_faces.gd"
## The tarot set: gold, silver and a few enamel colors on midnight blue, painted like the
## black set. Pentacles, wands and swords; cups in bloom for the flowers; and the cards
## with names for the rest, told by their signs alone. Kind 42 is the joker, the Fool,
## and 43 the picture for the back.

const NIGHT := Color("10123a")
const SILVER := Color("eef1fb")
const STEEL := Color("9fb0dc")
const BLUE := Color("3d5fc4")
const GREEN := Color("3fae74")
const DARK_GREEN := Color("1c6a48")
const ROSE := Color("f0879a")


func _draw() -> void:
	_luck.seed = 900 + kind * 17
	if kind < 9:
		if kind == 0:
			_great_pentacle(Vector2(0, 11), 36.5)
		for dot: Array in Shapes.DOTS[kind]:
			_pentacle(Vector2(dot[0] * 0.93, 1.0 + dot[1] * 0.91), dot[2] * 0.92, dot[3])
	elif kind == 9:
		_great_wand()
	elif kind < 18:
		for stalk: Array in Shapes.STALKS[kind - 9]:
			draw_set_transform(Vector2(stalk[0], stalk[1]), stalk[4] + _luck.randf_range(-0.04, 0.04))
			_wand(stalk[2], stalk[3] == 0)
			draw_set_transform(Vector2.ZERO)
	elif kind < 27:
		_swords(kind - 17)
	elif kind < 42:
		[_magician, _justice, _hermit, _tower, _lovers, _world, _priestess, _cup.bind(0), _cup.bind(1), _cup.bind(2), _cup.bind(3), _star_card, _sun_card, _wheel_card, _moon_card][kind - 27].call()
	elif kind == 42:
		_fool()
	else:
		_back_picture()


# --- Small things used all over ---

## A star with every point split into a lit and a shaded half.
func _facets(at: Vector2, r: float, points: int, deep := 0.42, lit := PALE, low := DEEP, turn := 0.0) -> void:
	for i in points:
		var a := -PI / 2 + TAU * i / points + turn
		var tip := at + Vector2.from_angle(a) * r
		for side: float in [-1.0, 1.0]:
			var dip := at + Vector2.from_angle(a + side * PI / points) * r * deep
			draw_colored_polygon(PackedVector2Array([at, tip, dip]), lit if side < 0 else low)


func _twinkle(at: Vector2, r: float, color := PALE) -> void:
	for way: Vector2 in [Vector2(1, 0), Vector2(0, 1)]:
		var out := way.orthogonal() * r * 0.13
		var long := r * (1.0 if way.y > 0 else 0.72)
		draw_colored_polygon(PackedVector2Array([at - way * long, at + out, at + way * long, at - out]), color)
	draw_circle(at, r * 0.16, color)


func _night(count: int, area: Rect2) -> void:
	for i in count:
		var at := area.position + Vector2(_luck.randf(), _luck.randf()) * area.size
		if i % 4 == 0:
			_twinkle(at, _luck.randf_range(2.0, 3.4))
		else:
			draw_circle(at, _luck.randf_range(0.35, 0.8), PALE)


## A round boss of metal or enamel, lit from the top left.
func _boss(at: Vector2, r: float, lit: Color, mid: Color, low: Color) -> void:
	_mesh(40, 9, func(u: float, t: float) -> Vector2: return at + Vector2.from_angle(u * TAU) * r * t,
		func(u: float, t: float, _p: Vector2) -> Color:
			var side := Vector2.from_angle(u * TAU).dot(Vector2(-0.6, -0.8)) * t
			return mid.lerp(lit, clampf(side, 0, 1)).lerp(low, clampf(-side * 0.9, 0, 1)))


## The moon with its horns to one side. `fat` is how full it is.
func _crescent(at: Vector2, r: float, turn: float, fat := 0.45, lit := PALE, low := BRIGHT) -> void:
	var line := PackedVector2Array()
	var colors := PackedColorArray()
	for i in 33:
		var a := PI / 2 + PI * i / 32.0
		line.append(at + (Vector2.from_angle(a) * r).rotated(turn))
		colors.append(lit)
	for i in range(1, 32):
		var a := PI * 1.5 - PI * i / 32.0
		line.append(at + (Vector2(cos(a) * r * (1.0 - fat * 1.25), sin(a) * r)).rotated(turn))
		colors.append(low)
	draw_polygon(line, colors)


## A calm, sleeping face for the sun and the moon.
func _calm(at: Vector2, r: float, ink: Color, cheeks := true) -> void:
	if cheeks:
		for side: float in [-1.0, 1.0]:
			for k in 6:
				_oval(at + Vector2(side * 0.47, 0.20) * r, Vector2(0.20, 0.14) * r * (1.0 - k * 0.14), 0.0, Color("e2643f", 0.22))
	for side: float in [-1.0, 1.0]:
		var e := at + Vector2(side * 0.34, -0.03) * r
		_g([e + Vector2(-0.19, -0.03) * r, e + Vector2(0, 0.075) * r, e + Vector2(0.19, -0.03) * r], r * 0.062, ink)
		for k in 3:
			var from := e + Vector2((k - 1) * 0.11, 0.045 - absf(k - 1) * 0.03) * r
			_g([from, from + Vector2((k - 1) * 0.03, 0.045) * r, from + Vector2((k - 1) * 0.06, 0.085) * r], r * 0.032, ink)
		_g([e + Vector2(-side * 0.17, -0.19) * r, e + Vector2(0, -0.26) * r, e + Vector2(side * 0.22, -0.17) * r], r * 0.042, ink)
	_g([at + Vector2(0.03, -0.10) * r, at + Vector2(0.07, 0.15) * r, at + Vector2(-0.04, 0.19) * r], r * 0.036, ink)
	_shape([at + Vector2(-0.15, 0.37) * r, at + Vector2(-0.05, 0.335) * r, at + Vector2(0, 0.35) * r, at + Vector2(0.05, 0.335) * r, at + Vector2(0.15, 0.37) * r, at + Vector2(0, 0.455) * r], Color("c93a34"), Color("d9544a"))
	_g([at + Vector2(-0.20, 0.345) * r, at + Vector2(0, 0.395) * r, at + Vector2(0.20, 0.345) * r], r * 0.032, ink)


func _heart(at: Vector2, r: float, lit := RED, low := DARK_RED, turn := 0.0) -> PackedVector2Array:
	var line := PackedVector2Array()
	var colors := PackedColorArray()
	for i in 48:
		var t := TAU * i / 48.0
		var p := Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))) / 17.0
		line.append(at + (p * r).rotated(turn))
		colors.append(lit.lerp(low, clampf(0.45 + p.y * 0.5 + p.x * 0.25, 0, 1)))
	draw_polygon(line, colors)
	return line


func _leaf(root: Vector2, way: Vector2, wide := 2.2, color := GREEN) -> void:
	_petal(root, way, wide, DARK_GREEN, color, Color(NIGHT, 0.9))
	_g([root, root + way * 0.5, root + way * 0.85], 0.45, color.lightened(0.5))


func _rays(at: Vector2, from: float, to: float, count: int, wide: float, color := BRIGHT) -> void:
	for i in count:
		var way := Vector2.from_angle(TAU * i / count - PI / 2)
		var far := to if i % 2 == 0 else lerpf(from, to, 0.62)
		var out := way.orthogonal() * wide
		draw_polygon(PackedVector2Array([at + way * from - out, at + way * far, at + way * from + out]), PackedColorArray([color, Color(PALE, 1.0), color]))


# --- Suits ---

func _pentacle(at: Vector2, r: float, tone: int) -> void:
	_boss(at, r * 0.97, PALE, BRIGHT, DEEP)
	draw_circle(at, r * 0.80, NIGHT)
	var enamel: Array = [[Color("f0604e"), RED, DARK_RED], [Color("7f9cf0"), BLUE, Color("223a8c")], [Color("6fd39c"), Color("2f9463"), DARK_GREEN]][tone]
	_boss(at, r * 0.755, enamel[0], enamel[1], enamel[2])
	_facets(at + Vector2(0, r * 0.03), r * 0.70, 5, 0.40, PALE, BRIGHT)
	if r > 12.0:
		for i in 10:
			draw_circle(at + Vector2.from_angle(TAU * i / 10 + PI / 10) * r * 0.885, r * 0.035, NIGHT)


func _great_pentacle(at: Vector2, r: float) -> void:
	_rays(at, r * 0.86, r * 1.05, 40, 1.5)
	_boss(at, r * 0.90, PALE, BRIGHT, DEEP)
	draw_circle(at, r * 0.82, NIGHT)
	for i in 20:  # beads, and little moons between them
		var way := Vector2.from_angle(TAU * i / 20)
		if i % 2 == 0:
			_twinkle(at + way * r * 0.735, 2.5)
		else:
			_crescent(at + way * r * 0.735, 1.9, way.angle() + PI, 0.5)
	_circle_line(at, r * 0.65, 1.5)
	_boss(at, r * 0.62, Color("6c8cec"), BLUE, Color("1d2f78"))
	for i in 5:  # five leaves behind the star
		_leaf(at + Vector2.from_angle(PI / 2 + TAU * i / 5) * r * 0.16, Vector2.from_angle(PI / 2 + TAU * i / 5) * r * 0.42, 3.4)
	_facets(at + Vector2(0, r * 0.02), r * 0.60, 5, 0.40, PALE, BRIGHT)
	_boss(at, r * 0.13, Color("ff8a78"), RED, DARK_RED)


## A living staff, budding along its length, with a bright tip.
func _wand(tall: float, red: bool) -> void:
	var half := tall / 2.0
	var wide := 4.2 if tall > 30 else 3.5
	var bend := _luck.randf_range(-0.8, 0.8)
	var line := [Vector2(0, half), Vector2(bend, half * 0.3), Vector2(-bend, -half * 0.3), Vector2(0, -half * 0.62)]
	_strip(line, [wide * 0.8, wide, wide * 0.85, wide * 0.95], DEEP)
	_strip(_moved(line, Vector2(-wide * 0.18, 0)), [wide * 0.4, wide * 0.5, wide * 0.42, wide * 0.5], BRIGHT)
	_g(_moved(line, Vector2(-wide * 0.27, 0)), 0.7, PALE)
	for band: float in [0.86, -0.50]:
		_g([Vector2(-wide * 0.62, half * band), Vector2(0, half * band + 0.5), Vector2(wide * 0.62, half * band)], 1.3, PALE)
	var big := 1.0 if tall > 30 else 0.78
	for leaf: Array in [[0.42, 1, 0.55], [0.02, -1, 0.5], [-0.26, 1, 0.62]] if tall > 30 else [[0.35, 1, 0.5], [-0.12, -1, 0.5]]:
		_leaf(Vector2(leaf[1] * wide * 0.3, half * leaf[0]), Vector2(leaf[1] * 6.2, -6.0 * leaf[2]) * big, 2.0 * big, ROSE if red else GREEN)
	var top := Vector2(0, -half * 0.80)
	_boss(top, 3.5 * big, Color("ff9a88") if red else Color("b9c8ff"), RED if red else BLUE, DARK_RED if red else Color("223a8c"))
	_g([top + Vector2(-3.4, 3.2) * big, top + Vector2(-4.4, -0.5) * big, top + Vector2(-2.2, -3.8) * big], 1.2, BRIGHT)
	_g([top + Vector2(3.4, 3.2) * big, top + Vector2(4.4, -0.5) * big, top + Vector2(2.2, -3.8) * big], 1.2, BRIGHT)


func _great_wand() -> void:
	_drift(Vector2(0, 40), 74, 16, 0.6)
	_rays(Vector2(0, -14), 9.5, 17.5, 16, 1.3)
	var line := [Vector2(-3, 52), Vector2(2, 36), Vector2(-2, 18), Vector2(1, 2), Vector2(0, -8)]
	_strip(line, [7.4, 7.0, 6.4, 6.0, 5.4], DEEP)
	_strip(_moved(line, Vector2(-1.1, 0)), [3.8, 3.6, 3.2, 3.0, 2.8], BRIGHT)
	_g(_moved(line, Vector2(-1.9, 0)), 1.0, PALE)
	for twist in 4:  # a vine climbing round it
		var y := 46.0 - twist * 13.5
		_g([Vector2(-5.5, y), Vector2(0, y - 4.5), Vector2(5.5, y - 6.5)], 1.6, GREEN)
		for side: float in [-1.0, 1.0]:
			var root := Vector2(side * 5.2, y - 3.4 - side * 3.0)
			_leaf(root, Vector2(side * _luck.randf_range(13, 17), _luck.randf_range(-9, -3)), 4.0)
			_leaf(root + Vector2(0, 2), Vector2(side * _luck.randf_range(8, 11), _luck.randf_range(2, 6)), 2.8)
	for bloom: Array in [[-19, 22, 5.2], [20, 8, 5.6], [-20, -3, 4.6], [21, 33, 4.8]]:
		_blossom(Vector2(bloom[0], bloom[1]), bloom[2], Color("e9b3a8"), SILVER, Color(BRIGHT, 0.6), RED)
	for side: float in [-1.0, 1.0]:
		_g([Vector2(side * 2.5, -5), Vector2(side * 9.5, -10), Vector2(side * 9.0, -19), Vector2(side * 3.5, -24)], 2.2, BRIGHT)
	_boss(Vector2(0, -14), 7.6, Color("c9d6ff"), BLUE, Color("1d2f78"))
	_twinkle(Vector2(0, -14), 7.0, SILVER)


## A sword from its pommel at `at`, `long` to the point.
func _sword(at: Vector2, angle: float, long: float, big := 1.0, grip := RED) -> void:
	var way := Vector2.from_angle(angle)
	var side := way.orthogonal()
	var guard := at + way * long * 0.27
	var tip := at + way * long
	var wide := 2.3 * big
	draw_colored_polygon(PackedVector2Array([guard - side * (wide + 0.9), tip + way * 1.2, guard + side * (wide + 0.9)]), NIGHT)
	var shoulder := guard.lerp(tip, 0.84)
	draw_colored_polygon(PackedVector2Array([guard - side * wide, shoulder - side * wide * 0.72, tip, guard]), SILVER)
	draw_colored_polygon(PackedVector2Array([guard, tip, shoulder + side * wide * 0.72, guard + side * wide]), STEEL)
	_g([guard, guard.lerp(tip, 0.45), guard.lerp(tip, 0.8)], 0.5, Color("5d6ea6"))
	_strip([at + way * 1.5, guard], [2.3 * big, 2.3 * big], grip)
	for k in 3:
		var spot := at.lerp(guard, 0.35 + k * 0.22)
		_g([spot - side * 1.2 * big, spot + side * 1.2 * big], 0.6, PALE)
	_g([guard - side * 5.6 * big + way * 1.6 * big, guard - side * 2.6 * big, guard + side * 2.6 * big, guard + side * 5.6 * big + way * 1.6 * big], 2.5 * big, BRIGHT)
	_boss(at, 2.0 * big, PALE, BRIGHT, DEEP)


func _swords(count: int) -> void:
	var heart := Vector2(0, 11)
	match count:
		1:
			for side: float in [-1.0, 1.0]:  # laurel on either side
				_g([Vector2(side * 5, 48), Vector2(side * 24, 36), Vector2(side * 30, 12), Vector2(side * 22, -8)], 1.4, BRIGHT)
				for k in 8:
					var t := k / 7.0
					var root := Vector2(side * 8, 47).bezier_interpolate(Vector2(side * 30, 40), Vector2(side * 33, 8), Vector2(side * 22, -8), t)
					_leaf(root, Vector2(side * lerpf(9, 4, t), lerpf(-3, -10, t)), 2.7)
					_leaf(root, Vector2(-side * lerpf(2, 8, t), lerpf(-9, -5, t)), 2.3)
			_sword(Vector2(0, 49), -PI / 2, 77, 1.9, RED)
			_crown(Vector2(0, -2), 17)
			draw_colored_polygon(PackedVector2Array([Vector2(-3.4, -4), Vector2(-2.8, -18), Vector2(0, -28), Vector2(0, -4)]), SILVER)
			draw_colored_polygon(PackedVector2Array([Vector2(3.4, -4), Vector2(2.8, -18), Vector2(0, -28), Vector2(0, -4)]), STEEL)
		2:
			_dust(heart + Vector2(0, -3), 29, 0.0, 0.35)
			_crescent(Vector2(0, -12), 10.5, -PI / 2, 0.5)
			_twinkle(Vector2(0, -15), 5.5, SILVER)
			for side: float in [-1.0, 1.0]:
				_sword(Vector2(side * 25, 46), -PI / 2 - side * 0.68, 76, 1.5, RED if side < 0 else BLUE)
			_blossom(Vector2(0, 16.5), 7.0, DARK_RED, RED, Color(PALE, 0.9), PALE)
		3:
			_drift(Vector2(0, 46), 72, 12, 0.5)
			for side: float in [-1.0, 1.0]:
				_sword(Vector2(side * 31, -22), PI / 2 + side * 0.62, 84, 1.25, BLUE)
			_sword(Vector2(0, -28), PI / 2, 79, 1.25, BLUE)
			_heart(heart + Vector2(0, -1), 25.5, NIGHT, NIGHT)
			var line := _heart(heart + Vector2(0, -1), 24.0, Color("f2604e"), DARK_RED)
			line.append(line[0])
			ink_layer = true
			_pull(line, [1.5, 1.5], BRIGHT)
			ink_layer = false
			for side: float in [-1.0, 0.0, 1.0]:  # where each goes in
				var from := Vector2(side * 14.5, -5.0 + absf(side) * -3.0)
				var way := Vector2(-side * 0.58, 1.0).normalized()
				draw_colored_polygon(PackedVector2Array([from - way * 9 - way.orthogonal() * 2.4, from, from - way * 9 + way.orthogonal() * 2.4]), SILVER)
				_g([from + Vector2(-3, -0.6), from + Vector2(0, 0.6), from + Vector2(3, -0.6)], 1.0, NIGHT)
			_strip([Vector2(-14, 6), Vector2(-12, 14), Vector2(-6, 21)], [0.3, 2.6, 0.3], Color("ffc0b4"))
		_:
			_circle_line(heart, 24.0, 0.7, DEEP)
			var big: float = [1.75, 1.65, 1.55, 1.35, 1.25, 1.1][count - 4]
			var start := 9.0 if count < 7 else 11.0
			for i in count:
				var angle := -PI / 2 + TAU * i / count + (PI / 4 if count == 4 else 0.0)
				var reach := minf(38.5 / maxf(absf(cos(angle)), 0.01), 41.0)
				_sword(heart + Vector2.from_angle(angle) * start, angle, reach - start, big, RED if i % 2 == 0 or count % 2 else BLUE)
			_boss(heart, start * 0.86, PALE, BRIGHT, DEEP)
			draw_circle(heart, start * 0.72, NIGHT)
			_facets(heart, start * 0.66, 5 if count % 2 else 8, 0.44, PALE, BRIGHT)


func _crown(at: Vector2, wide: float) -> void:
	var tips := [-1.0, -0.5, 0.0, 0.5, 1.0]
	var line := PackedVector2Array([at + Vector2(-wide * 0.72, 5.5)])
	for i in 5:
		line.append(at + Vector2(tips[i] * wide, -7.0 - 3.0 * (1.0 - absf(tips[i]))))
		if i < 4:
			line.append(at + Vector2((tips[i] + 0.25) * wide * 0.86, -0.5))
	line.append(at + Vector2(wide * 0.72, 5.5))
	draw_colored_polygon(line, BRIGHT)
	for i in 5:
		_boss(at + Vector2(tips[i] * wide, -7.6 - 3.0 * (1.0 - absf(tips[i]))), 1.7, SILVER, PALE, DEEP)
	_g([at + Vector2(-wide * 0.76, 5.6), at + Vector2(0, 7.4), at + Vector2(wide * 0.76, 5.6)], 3.6, PALE)
	for i in 3:
		_boss(at + Vector2((i - 1) * wide * 0.44, 6.5 - absf(i - 1) * 0.6), 1.5, Color("ff8a78"), RED, DARK_RED)


# --- Winds ---

func _magician() -> void:  # the endless loop over the four tools
	var line := PackedVector2Array()
	for i in 81:
		var t := TAU * i / 80.0
		var under := 1.0 + sin(t) * sin(t)
		line.append(Vector2(2, -16) + Vector2(cos(t) * 19.0, sin(t) * cos(t) * 17.0) / under)
	ink_layer = true
	_pull(line, [3.0, 4.4, 3.0, 4.4, 3.0], BRIGHT)
	_pull(_moved(Array(line), Vector2(-0.3, -0.5)), [0.8, 1.3, 0.8, 1.3, 0.8], PALE)
	ink_layer = false
	_rays(Vector2(0, 20), 10, 23, 16, 1.2)
	draw_set_transform(Vector2(1, 21), -0.76, Vector2.ONE * 1.16)
	_wand(60, false)
	draw_set_transform(Vector2.ZERO)
	_sword(Vector2(-24, 46), -PI / 2 + 0.76, 69, 1.6, RED)
	draw_circle(Vector2(0, 21), 10.6, NIGHT)
	_pentacle(Vector2(0, 21), 9.8, 0)
	_chalice(Vector2(0, 35.5), 0.46)
	_night(7, Rect2(-37, -4, 12, 30))
	_night(7, Rect2(26, -8, 11, 30))


func _justice() -> void:
	_drift(Vector2(0, 47), 70, 10, 0.6)
	_sword(Vector2(0, -26), PI / 2, 76, 1.5, RED)
	_g([Vector2(-31, -6), Vector2(-16, -11), Vector2(0, -8.5), Vector2(16, -11), Vector2(31, -6)], 3.2, BRIGHT)
	_g([Vector2(-30, -6.8), Vector2(-16, -11.8), Vector2(0, -9.3), Vector2(16, -11.8), Vector2(30, -6.8)], 0.9, PALE)
	_boss(Vector2(0, -8.5), 4.2, Color("9db4ff"), BLUE, Color("223a8c"))
	for side: float in [-1.0, 1.0]:
		var hook := Vector2(side * 30, -5)
		_boss(hook, 1.9, PALE, BRIGHT, DEEP)
		var pan := Vector2(side * 24.5, 25)
		for x: float in [-11.5, 0.0, 11.5]:
			_g([hook, hook.lerp(pan + Vector2(x, 0), 0.5), pan + Vector2(x, 0)], 0.75, PALE)
		_shape([pan + Vector2(-13, 0), pan + Vector2(-8, 6.5), pan + Vector2(0, 8.2), pan + Vector2(8, 6.5), pan + Vector2(13, 0), pan + Vector2(0, 1.2)], BRIGHT, DEEP)
		_g([pan + Vector2(-13.2, -0.2), pan + Vector2(0, 1.0), pan + Vector2(13.2, -0.2)], 1.5, PALE)
	_heart(Vector2(-24.5, 18.5), 6.6)
	var quill := [Vector2(17, 23), Vector2(24, 17), Vector2(33, 9)]  # a feather, just as heavy
	for k in 9:
		var at := Vector2(18, 22.2).lerp(Vector2(32.4, 9.6), k / 8.0)
		_petal(at, Vector2(5.4, -0.6) * (1.0 - k * 0.05), 1.5, STEEL, SILVER)
		_petal(at, Vector2(0.2, -5.6) * (1.0 - k * 0.05), 1.5, STEEL, SILVER)
	_g(quill, 0.8, PALE)


func _hermit() -> void:  # his lantern, with a star for a flame
	var heart := Vector2(0, 16)
	_rays(heart, 17, 38, 24, 1.5)
	draw_circle(heart, 24.5, NIGHT)
	_dust(heart, 25, 0.9, 0.0)
	_circle_line(Vector2(0, -19), 6.0, 2.0)
	_shape([Vector2(0, -15), Vector2(8, -9), Vector2(17, -3), Vector2(-17, -3), Vector2(-8, -9)], PALE, DEEP, false)
	_g([Vector2(-18, -2.6), Vector2(0, -1.6), Vector2(18, -2.6)], 3.0, BRIGHT)
	draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(14, 0), Vector2(16.5, 34), Vector2(-16.5, 34)]), Color("2b2f74"))
	_mesh(20, 10, func(u: float, t: float) -> Vector2: return Vector2(0, 16) + Vector2.from_angle(u * TAU) * Vector2(13, 16) * t, func(_u: float, t: float, _p: Vector2) -> Color: return Color("ffd76a").lerp(Color("2b2f74"), t))
	_facets(Vector2(0, 16), 14.5, 6, 0.40, Color("fff6cf"), BRIGHT)
	_boss(Vector2(0, 16), 2.6, SILVER, PALE, BRIGHT)
	for side: float in [-1.0, 1.0]:
		_g([Vector2(side * 14.6, -1), Vector2(side * 15.9, 17), Vector2(side * 17.2, 35)], 2.6, BRIGHT)
		_g([Vector2(side * 5.0, 0), Vector2(side * 5.2, 3.5), Vector2(side * 9.0, 5.5), Vector2(side * 14, 5)], 0.9, PALE)
	_shape([Vector2(-19, 34), Vector2(19, 34), Vector2(22, 41), Vector2(-22, 41)], BRIGHT, DEEP, false)
	_g([Vector2(-19, 34.4), Vector2(0, 34.8), Vector2(19, 34.4)], 1.2, PALE)
	for i in 5:
		_boss(Vector2((i - 2) * 7.5, 38), 1.4, Color("ff8a78"), RED, DARK_RED)


func _tower() -> void:
	_drift(Vector2(0, 47), 76, 12, 0.8)
	_crescent(Vector2(-26, -8), 7.0, 0.3, 0.45)
	_night(9, Rect2(-37, -2, 15, 34))
	_night(6, Rect2(22, 14, 14, 24))
	_shape([Vector2(-12, -8), Vector2(12, -8), Vector2(16, 48), Vector2(-16, 48)], Color("7f8fd0"), Color("38458f"), false)
	draw_colored_polygon(PackedVector2Array([Vector2(3, -8), Vector2(12, -8), Vector2(16, 48), Vector2(5, 48)]), Color("2b3676", 1.0))
	for row in 10:  # stones
		var y := -3.0 + row * 5.3
		var half := lerpf(12.4, 15.6, row / 9.0)
		_g([Vector2(-half, y), Vector2(0, y + 0.3), Vector2(half, y)], 0.6, NIGHT)
		var x := -half + (3.0 if row % 2 else 6.0)
		while x < half - 1.0:
			_g([Vector2(x, y), Vector2(x, y + 5.0)], 0.6, NIGHT)
			x += _luck.randf_range(5.5, 7.5)
	_shape([Vector2(-15, -12), Vector2(15, -12), Vector2(12.5, -6), Vector2(-12.5, -6)], STEEL, Color("5a69ad"), false)
	for i in 4:
		draw_rect(Rect2(-15 + i * 8.0, -17, 5.6, 5.6), STEEL)
	for window: Vector2 in [Vector2(-3, 8), Vector2(4, 25)]:
		draw_colored_polygon(_flow([window + Vector2(-3.4, 6), window + Vector2(-3.4, -2), window + Vector2(0, -6), window + Vector2(3.4, -2), window + Vector2(3.4, 6)], true, 4), NIGHT)
		_petal(window + Vector2(0, 5.4), Vector2(0.4, -10), 2.5, RED, Color("ffd76a"))
	draw_colored_polygon(_flow([Vector2(-4.5, 48), Vector2(-4.5, 40), Vector2(0, 36), Vector2(4.5, 40), Vector2(4.5, 48)], false, 4), NIGHT)
	for flame: Array in [[-9, -15, -13], [-2, -16, -11], [6, -15, -9]]:
		_petal(Vector2(flame[0], flame[1]), Vector2(-2, flame[2]), 3.2, RED, Color("ffcf5c"))
	var bolt := PackedVector2Array([Vector2(38, -29), Vector2(20, -25), Vector2(24, -18.5), Vector2(8, -9), Vector2(31, -16), Vector2(27, -21.5)])
	draw_colored_polygon(bolt, Color("ffe07a"))
	_g([Vector2(36, -27.5), Vector2(29, -25), Vector2(23.5, -23.5)], 1.2, SILVER)
	draw_set_transform(Vector2(28, 1), 0.6, Vector2.ONE * 0.62)
	_crown(Vector2.ZERO, 11)
	draw_set_transform(Vector2.ZERO)


# --- Dragons ---

func _lovers() -> void:  # red: a winged heart, alight
	_rays(Vector2(0, 6), 20, 38, 32, 1.1, DEEP)
	for side: float in [-1.0, 1.0]:
		for row in 3:
			for k in 6:
				var root := Vector2(side * (11 + k * 2.4), 12 - k * 4.0 + row * 2.5)
				var way := Vector2(side * (15.5 - row * 4.0 + k * 0.3), -9.0 + k * 0.2 + row * 7.0 - k * 1.6)
				_petal(root, way, 2.5, STEEL if row < 2 else SILVER, SILVER, Color(NIGHT, 0.95))
	for flame: Array in [[-6, -7, 3.2], [0, -14, 4.4], [6, -8, 3.2]]:
		_petal(Vector2(flame[0], -4), Vector2(flame[0] * 0.3, flame[1] - 4), flame[2], RED, Color("ffcf5c"), Color(PALE, 0.5))
	_heart(Vector2(0, 16), 24.5, NIGHT, NIGHT)
	var line := _heart(Vector2(0, 16), 22.5, Color("f86a55"), DARK_RED)
	line.append(line[0])
	ink_layer = true
	_pull(line, [1.8, 1.8], BRIGHT)
	ink_layer = false
	_strip([Vector2(-14.5, 7), Vector2(-13.5, 16), Vector2(-7, 25)], [0.3, 3.4, 0.3], Color("ffc0b4"))
	for side: float in [-1.0, 1.0]:  # two rings, one through the other
		_circle_line(Vector2(side * 4.6, 15), 7.2, 1.9, PALE)
	_g([Vector2(-1.9, 9.2), Vector2(0.5, 10.2), Vector2(2.2, 12.6)], 2.0, PALE)
	_twinkle(Vector2(0, 44), 5.5)
	_night(6, Rect2(-34, 30, 18, 16))
	_night(6, Rect2(16, 30, 18, 16))


func _world() -> void:  # green: a wreath around everything
	var heart := Vector2(0, 10)
	for ring in 2:
		for i in 26:
			var a := TAU * (i + ring * 0.5) / 26
			var at := heart + Vector2.from_angle(a) * Vector2(29.5 - ring * 3.0, 34.5 - ring * 3.0)
			var along := a + (PI / 2 if sin(a) * 0 + cos(a) < 0 else -PI / 2)
			_leaf(at, Vector2.from_angle(along + (0.55 if ring == 0 else -0.5) * (1.0 if cos(a) < 0 else -1.0) * -1.0) * 10.0, 2.8, GREEN if i % 3 else Color("7fd08f"))
	for i in 9:
		var a := TAU * i / 9 + 0.5
		_boss(heart + Vector2.from_angle(a) * Vector2(29, 34), 1.6, Color("ff8a78"), RED, DARK_RED)
	for y: float in [-24.5, 44.5]:  # red ribbon, top and bottom
		_strip([Vector2(-8, y + 3.5), Vector2(0, y), Vector2(8, y - 3.5)], [3.6, 4.2, 3.6], RED)
		_strip([Vector2(-8, y - 3.5), Vector2(0, y), Vector2(8, y + 3.5)], [3.6, 4.2, 3.6], DARK_RED)
		_boss(Vector2(0, y), 2.4, PALE, BRIGHT, DEEP)
	_boss(heart, 16.5, Color("86a5f5"), BLUE, Color("1b2c72"))
	for land: Array in [[[Vector2(-11, -6), Vector2(-4, -12), Vector2(1, -9), Vector2(-3, -4), Vector2(-6, 1), Vector2(-11, 0)]], [[Vector2(3, -5), Vector2(10, -8), Vector2(13, -1), Vector2(9, 7), Vector2(5, 3)]], [[Vector2(-7, 5), Vector2(-1, 4), Vector2(1, 9), Vector2(-4, 14), Vector2(-7, 10)]]]:
		_shape(_moved(land[0], heart), Color("7fd08f"), DARK_GREEN)
	_circle_line(heart, 16.5, 1.3)
	ink_layer = true  # the path of a little moon
	var path := PackedVector2Array()
	for i in 41:
		var t := lerpf(-0.12, 1.12, i / 40.0) * PI
		path.append(heart + (Vector2(cos(t) * 21.5, sin(t) * 6.0)).rotated(-0.35))
	_pull(path, [0.5, 1.3, 1.3, 0.5], PALE)
	ink_layer = false
	_boss(heart + Vector2(19.3, -3.2), 2.7, SILVER, PALE, BRIGHT)
	for spot: Vector2 in [Vector2(-10, -10), Vector2(11, 31), Vector2(-13, 29), Vector2(12, -13)]:
		_twinkle(spot, 3.2)


func _priestess() -> void:  # white: the three moons between her pillars
	for side: float in [-1.0, 1.0]:
		var x := side * 27.0
		var lit := SILVER if side > 0 else Color("6b78b8")
		var low := STEEL if side > 0 else Color("2a3270")
		_mesh(8, 12, func(u: float, t: float) -> Vector2: return Vector2(x + (u - 0.5) * 11.0, lerpf(-16, 41, t)), func(u: float, _t: float, _p: Vector2) -> Color: return lit.lerp(low, absf(u - 0.35) * 1.5))
		for flute in 3:
			_g([Vector2(x + (flute - 1) * 3.2, -14), Vector2(x + (flute - 1) * 3.2, 39)], 0.6, NIGHT)
		for cap: Array in [[-17.5, 8.4, 3.0], [-21.5, 9.6, 3.0], [42.5, 8.6, 3.2], [47.0, 10.0, 3.2]]:
			_g([Vector2(x - cap[1] * 0.9, cap[0]), Vector2(x, cap[0]), Vector2(x + cap[1] * 0.9, cap[0])], cap[2], BRIGHT)
	for k in 9:  # the veil between them
		var sag := 5.0 + 3.0 * sin(k * 2.1)
		_strip([Vector2(-21, 28 + k * 2.3), Vector2(0, 28 + k * 2.3 + sag), Vector2(21, 28 + k * 2.3)], [0.4, 1.4, 0.4], Color("5d73cc"))
	_rays(Vector2(0, 8), 12.5, 20, 20, 1.0)
	_crescent(Vector2(-10.5, 8), 9.0, 0.0, 0.42, SILVER, STEEL)
	_crescent(Vector2(10.5, 8), 9.0, PI, 0.42, SILVER, STEEL)
	draw_circle(Vector2(0, 8), 10.2, NIGHT)
	_boss(Vector2(0, 8), 9.0, Color.WHITE, SILVER, STEEL)
	_crescent(Vector2(0, 36), 12.0, -PI / 2, 0.34)
	_twinkle(Vector2(0, 32), 4.5, SILVER)
	_twinkle(Vector2(0, -16), 6.0)
	for spot: Vector2 in [Vector2(-10, -11), Vector2(10, -11), Vector2(-14, 24), Vector2(14, 24)]:
		_twinkle(spot, 2.8)


# --- Cups ---

## A golden goblet; its rim is at the middle of `at`.
func _chalice(at: Vector2, big: float) -> void:
	var around := [Vector2(17, 0), Vector2(16.4, 9), Vector2(11.5, 16.5), Vector2(4.0, 20.5), Vector2(2.7, 24.5), Vector2(4.4, 27), Vector2(2.7, 29.5), Vector2(4.0, 32.5), Vector2(13.0, 36.5)]
	var half := _flow(around, false, 6)
	_mesh(14, half.size() - 1, func(u: float, t: float) -> Vector2:
		var p := half[roundi(t * (half.size() - 1))]
		return at + Vector2(p.x * (u * 2.0 - 1.0), p.y + 1.6 * (1.0 - pow(u * 2.0 - 1.0, 2.0))) * big,
		func(u: float, _t: float, _p: Vector2) -> Color: return DEEP.lerp(PALE, smoothstep(0.0, 0.26, u)).lerp(BRIGHT, smoothstep(0.26, 0.5, u)).lerp(DEEP, smoothstep(0.62, 1.0, u)))
	var rim := []
	for i in 21:
		rim.append(at + Vector2.from_angle(TAU * i / 20.0) * Vector2(17, 3.4) * big)
	draw_colored_polygon(PackedVector2Array(rim.slice(0, 20)), Color("232a6b"))
	ink_layer = true
	_pull(PackedVector2Array(rim), [1.6 * big, 1.6 * big], PALE)
	ink_layer = false
	if big < 0.6:
		return
	_g([at + Vector2(-15.4, 9) * big, at + Vector2(0, 11.8) * big, at + Vector2(15.4, 9) * big], 1.1, DEEP.darkened(0.3))
	for i in 3:
		_boss(at + Vector2((i - 1) * 8.5, 7.2 - absf(i - 1) * 0.9) * big, 2.1 * big, [Color("9db4ff"), Color("ff8a78"), Color("9db4ff")][i], [BLUE, RED, BLUE][i], [Color("223a8c"), DARK_RED, Color("223a8c")][i])


func _cup(which: int) -> void:
	var rim := Vector2(0, 15)
	_drift(Vector2(0, 49), 66, 9, 0.7)
	if which == 0 or which == 1:
		for leaf: Array in [[-15, 2, 3.4], [16, 0, 3.4], [-12, -9, 2.8], [14, -10, 2.8]]:
			_leaf(rim + Vector2(signf(leaf[0]) * 7, 0), Vector2(leaf[0], leaf[1]) * 1.25, leaf[2] * 1.3)
	match which:
		0:  # plum blossom
			for twig: Array in [[Vector2(-4, 15), Vector2(-9, 4), Vector2(-21, -6)], [Vector2(3, 15), Vector2(5, -2), Vector2(14, -19)], [Vector2(5, 15), Vector2(16, 5), Vector2(28, 2)]]:
				_bough(twig, 2.6)
			for bloom: Array in [[-20, -5, 8.6, 0], [-5, -3, 10.5, 1], [13, -17, 8.0, 0], [13, 3, 9.0, 0], [27, 0, 7.4, 1], [-11, 9, 7.4, 1]]:
				if bloom[3]:
					_blossom(Vector2(bloom[0], bloom[1]), bloom[2], Color("f0b9a4"), SILVER, Color(BRIGHT, 0.6), RED)
				else:
					_blossom(Vector2(bloom[0], bloom[1]), bloom[2], DARK_RED, RED, Color(PALE, 0.6), PALE)
		1:  # lilies
			for lily: Array in [[Vector2(0, -6), 18.0, 0.0], [Vector2(-17, 3), 13.5, -0.55], [Vector2(18, 1), 13.5, 0.55]]:
				var at: Vector2 = lily[0]
				_g([rim, rim.lerp(at, 0.5) + Vector2(0, -1), at], 1.8, GREEN)
				for k in 6:
					var way := Vector2.from_angle(lily[2] - PI / 2 + (k - 2.5) * 0.62) * float(lily[1]) * (1.0 - absf(k - 2.5) * 0.06)
					_petal(at, way, float(lily[1]) * 0.25, Color("c9a9d6"), SILVER, Color(BRIGHT, 0.7))
				for k in 4:
					var way := Vector2.from_angle(lily[2] - PI / 2 + (k - 1.5) * 0.3) * float(lily[1]) * 0.62
					_g([at, at + way], 0.6, PALE)
					draw_circle(at + way, 1.0, Color("e59a3c"))
		2:  # a golden chrysanthemum
			for leaf: Array in [[-24, 4, 5.0], [24, 3, 5.0], [-19, -4, 4.0], [19, -5, 4.0]]:
				_leaf(rim + Vector2(signf(leaf[0]) * 6, -1), Vector2(leaf[0], leaf[1]), leaf[2])
			_big_mum(Vector2(0, -3), 20.5, false)
			_big_mum(Vector2(-22, 6), 8.5, true)
			_big_mum(Vector2(22, 5), 8.5, true)
		3:  # a lotus
			var heart := Vector2(0, 13)
			for layer: Array in [[7, 30.0, 0.42, 6.2, 0.0], [6, 22.5, 0.56, 6.2, 1.0], [5, 14.5, 0.8, 5.2, 2.0]]:
				for k: int in layer[0]:
					_petal(heart + Vector2(0, layer[4]), Vector2.from_angle(-PI / 2 + (k - (layer[0] - 1) / 2.0) * layer[2]) * float(layer[1]), layer[3], Color("e8cfd8"), ROSE.lerp(SILVER, layer[4] * 0.45), Color(BRIGHT, 0.85))
	_chalice(rim, 0.92)
	_night(5, Rect2(-36, 24, 15, 20))
	_night(5, Rect2(21, 24, 15, 20))


# --- Seasons ---

func _star_card() -> void:  # spring: the Star over a stream
	var at := Vector2(0, 2)
	for i in 7:
		_facets(at + Vector2.from_angle(TAU * i / 7 - PI / 2 + 0.45) * Vector2(31, 23), 4.6, 8, 0.38, SILVER, STEEL)
	_rays(at, 10, 24, 24, 1.1, DEEP)
	_facets(at, 23, 8, 0.36, SILVER, STEEL, PI / 8)
	_facets(at, 26, 8, 0.34, PALE, BRIGHT)
	_boss(at, 4.2, Color("9db4ff"), BLUE, Color("223a8c"))
	for band in 5:
		var y := 33.0 + band * 4.2
		var line := []
		for k in 7:
			line.append(Vector2(lerpf(-39, 39, k / 6.0), y + sin(k * 1.7 + band * 1.1 + _luck.randf() * 0.5) * 2.0))
		_strip(line, [0.4, 3.6, 5.0, 3.6, 0.4], Color("3d5fc4"))
		_g(line, 0.9, [SILVER, STEEL, Color("8fa9f0")][band % 3])
	for tulip: Array in [[-31, 46, 15, RED], [-23, 48, 11, ROSE], [30, 46, 14, ROSE], [22, 48, 10, RED]]:
		var foot := Vector2(tulip[0], tulip[1])
		var top := foot + Vector2(_luck.randf_range(-1, 1), -tulip[2])
		_g([foot, foot.lerp(top, 0.5), top], 1.5, GREEN)
		_leaf(foot, Vector2(-5, -9), 1.9)
		_leaf(foot, Vector2(5, -8), 1.9)
		for k in 3:
			_petal(top + Vector2(0, 1.5), Vector2((k - 1) * 2.9, -7.6), 2.5, (tulip[3] as Color).darkened(0.3), tulip[3], Color(PALE, 0.5))


func _sun_card() -> void:
	var at := Vector2(0, 10)
	for i in 24:  # straight rays and rippling ones, turn about
		var way := Vector2.from_angle(TAU * i / 24 - PI / 2)
		var side := way.orthogonal()
		if i % 2 == 0:
			for half: float in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([at + way * 18, at + way * 37, at + way * 18 + side * half * 3.5]), PALE if half < 0 else DEEP)
		else:
			_strip([at + way * 18, at + way * 23 + side * 1.6, at + way * 28 - side * 1.6, at + way * 34], [4.4, 3.4, 2.4, 0.3], Color("f08a3c") if i % 4 == 1 else BRIGHT)
	draw_circle(at, 21.5, NIGHT)
	_circle_line(at, 20.6, 1.6)
	_boss(at, 18.8, Color("ffeeb0"), Color("ffcf5c"), Color("e79a35"))
	_calm(at, 18.8, Color("7a3a16"))
	for side: float in [-1.0, 1.0]:  # sunflowers below
		var bloom := Vector2(side * 29, 43)
		for k in 13:
			_petal(bloom, Vector2.from_angle(TAU * k / 13) * 7.6, 1.7, DEEP, Color("ffcf5c"), Color(NIGHT, 0.7))
		_boss(bloom, 3.0, Color("9a5a2c"), Color("6b3a1a"), Color("3d1f10"))


func _wheel_card() -> void:  # fall: the Wheel of Fortune
	var at := Vector2(0, 11)
	_boss(at, 31, PALE, BRIGHT, DEEP)
	draw_circle(at, 28.2, NIGHT)
	_boss(at, 27.2, Color("5d78d8"), Color("2f4596"), Color("1b2660"))
	for i in 16:
		var way := Vector2.from_angle(TAU * i / 16)
		draw_circle(at + way * 29.6, 0.8, NIGHT)
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8 - PI / 2)
		_strip([at, at + way * 27.5], [3.6, 2.6], BRIGHT)
		_g([at, at + way * 14, at + way * 27.5], 0.9, PALE)
		_boss(at + way * 31.5, 2.8, PALE, BRIGHT, DEEP)
		var between := at + way.rotated(PI / 8) * 20.5
		if i % 2 == 0:
			_twinkle(between, 4.6)
		else:
			_crescent(between, 3.6, way.rotated(PI / 8).angle(), 0.45)
	_circle_line(at, 13.5, 1.6)
	_boss(at, 7.5, PALE, BRIGHT, DEEP)
	_facets(at, 6.4, 8, 0.4, RED.lightened(0.25), DARK_RED)
	for leaf: Array in [[-31, -12, 8.0, 2.6], [32, -9, 7.0, 0.7], [-33, 30, 7.4, -2.5], [-18, 45, 8.6, 1.9], [4, 47, 7.0, -1.2], [25, 40, 9.0, -0.5], [35, 20, 6.0, 1.4]]:
		_maple(Vector2(leaf[0], leaf[1]), leaf[2] * 1.16, leaf[3], NIGHT)
		_maple(Vector2(leaf[0], leaf[1]), leaf[2], leaf[3], [RED, Color("f08a3c"), Color("ffcf5c")][_luck.randi() % 3])


func _moon_card() -> void:  # winter: the Moon over snow
	var at := Vector2(3, 3)
	_rays(at, 23, 31, 40, 1.0, DEEP)
	draw_circle(at, 24, NIGHT)
	_boss(at, 22.5, Color("3b4da6"), Color("27347c"), Color("1b2459"))
	_crescent(at, 22.5, 0.0, 0.62, SILVER, STEEL)
	# its sleeping profile, along the inside of the curve
	for brow: Array in [[[Vector2(-14, -3.0), Vector2(-9.5, -5.0), Vector2(-5, -3.5)], 0.9], [[Vector2(-13.5, 1), Vector2(-9.5, 3.2), Vector2(-5.5, 1.2)], 1.25]]:
		_g(_moved(brow[0], at), brow[1], Color("3a4684"))
	for k in 3:
		_g([at + Vector2(-12 + k * 2.6, 2.1 + (0.7 if k == 1 else 0.0)), at + Vector2(-12.6 + k * 2.9, 4.6)], 0.6, Color("3a4684"))
	for k in 5:
		_oval(at + Vector2(-12, 8), Vector2(3.4, 2.4) * (1.0 - k * 0.16), 0.0, Color("f0a0b0", 0.9))
	_g([at + Vector2(-8.2, 12.6), at + Vector2(-5.2, 13.6), at + Vector2(-2.8, 12.2)], 1.1, Color("c04a5c"))
	_night(12, Rect2(3, -12, 20, 26))
	for side: float in [-1.0, 1.0]:  # snowy pines
		for tree: Array in [[side * 30.0, 45.0, 19.0], [side * 19.0, 49.0, 13.0]]:
			for tier in 4:
				var y: float = tree[1] - tier * tree[2] * 0.25
				var half: float = tree[2] * (0.42 - tier * 0.085)
				_shape([Vector2(tree[0] - half, y), Vector2(tree[0], y - tree[2] * 0.42), Vector2(tree[0] + half, y)], GREEN, DARK_GREEN, false)
				_strip([Vector2(tree[0] - half * 0.95, y - 0.4), Vector2(tree[0] - half * 0.35, y - tree[2] * 0.22), Vector2(tree[0], y - tree[2] * 0.40)], [0.6, 2.2, 0.8], SILVER)
	_shape([Vector2(-40, 53), Vector2(-40, 46), Vector2(-24, 43), Vector2(-4, 47), Vector2(14, 44), Vector2(30, 45.5), Vector2(40, 44), Vector2(40, 53)], SILVER, STEEL, false)
	for i in 14:
		draw_circle(Vector2(_luck.randf_range(-38, 38), _luck.randf_range(-22, 40)), _luck.randf_range(0.5, 1.0), SILVER)


# --- The joker ---

func _fool() -> void:  # his bundle on its stick, his white rose, and the sun behind
	_rays(Vector2(23, -17), 9.5, 17, 18, 1.2)
	_boss(Vector2(23, -17), 9.0, Color("ffeeb0"), Color("ffcf5c"), Color("e79a35"))
	_strip([Vector2(-31, 48), Vector2(-8, 20), Vector2(26, -21)], [4.2, 4.0, 3.2], DEEP)
	_strip([Vector2(-31.8, 47.4), Vector2(-8.8, 19.4), Vector2(25.4, -21.4)], [2.2, 2.0, 1.6], BRIGHT)
	for side: float in [-1.0, 1.0]:  # the knot's two ears
		_petal(Vector2(-13, 0), Vector2(side * 11 - 2, -12), 4.6, DARK_RED, RED, Color(PALE, 0.7))
	_shape([Vector2(-13, 0), Vector2(0, 8), Vector2(5, 22), Vector2(-3, 34), Vector2(-16, 37), Vector2(-30, 31), Vector2(-34, 18), Vector2(-26, 6)], Color("f2604e"), DARK_RED)
	for fold: Array in [[Vector2(-13, 2), Vector2(-20, 12), Vector2(-22, 24)], [Vector2(-12, 2), Vector2(-9, 14), Vector2(-10, 28)], [Vector2(-11, 2), Vector2(-3, 11), Vector2(0, 21)]]:
		_g(fold, 1.1, DARK_RED.darkened(0.3))
	for spot: Array in [[-25, 17, 3.6], [-15, 25, 4.2], [-4, 22, 3.6], [-26, 28, 2.8], [-10, 12, 3.0], [-8, 33, 2.6]]:
		_facets(Vector2(spot[0], spot[1]), spot[2], 5, 0.42, PALE, BRIGHT)
	_boss(Vector2(-13, 1), 3.4, PALE, BRIGHT, DEEP)
	_g([Vector2(22, 50), Vector2(20, 40), Vector2(21, 30)], 2.0, GREEN)
	_leaf(Vector2(21, 45), Vector2(13, -5), 3.4)
	_leaf(Vector2(20, 41), Vector2(-11, -2), 3.0)
	for ring in 4:  # the rose
		var n: int = [7, 6, 5, 3][ring]
		for k in n:
			var way := Vector2.from_angle(TAU * k / n + ring * 0.5) * (11.5 - ring * 2.9)
			_petal(Vector2(21, 22), way, 5.0 - ring * 1.0, STEEL, SILVER, Color("8c98c8", 0.9))
	_boss(Vector2(21, 22), 1.9, Color("ffeeb0"), BRIGHT, DEEP)
	_night(8, Rect2(-36, -28, 32, 16))
	for side: float in [-1.0, 1.0]:  # a butterfly, just as free
		_petal(Vector2(5, -19), Vector2(side * 7, -6), 3.0, BLUE, Color("a9bcff"), Color(PALE, 0.7))
		_petal(Vector2(5, -19), Vector2(side * 5, 5), 2.3, BLUE, Color("a9bcff"), Color(PALE, 0.7))
	_g([Vector2(5, -22), Vector2(5, -19), Vector2(5, -15)], 1.3, PALE)


# --- The back ---

## The same either way up: sun and moon as one, with the moon's phases above and below.
func _back_picture() -> void:
	for inset: Array in [[0.0, 1.7], [3.4, 0.7]]:
		var a: Vector2 = Vector2(-38, -51) + Vector2.ONE * float(inset[0])
		var b: Vector2 = -a
		for side: Array in [[a, Vector2(b.x, a.y)], [Vector2(b.x, a.y), b], [b, Vector2(a.x, b.y)], [Vector2(a.x, b.y), a]]:
			ink_layer = true
			_pull(_flow([side[0], side[0].lerp(side[1], 0.5), side[1]], false, 20), [inset[1], inset[1]], BRIGHT)
			ink_layer = false
	for half in 2:
		draw_set_transform(Vector2.ZERO, PI * half)
		for i in 5:
			var at := Vector2((i - 2) * 12.0, -38.5 + absf(i - 2) * 2.2)
			if i == 2:
				_boss(at, 5.4, Color.WHITE, SILVER, STEEL)
			else:
				_crescent(at, 4.8 - absf(i - 2) * 0.5, 0.0 if i > 2 else PI, 0.62 if absi(i - 2) == 1 else 0.3, SILVER, STEEL)
		for spot: Array in [[-28, -26, 3.4], [28, -26, 3.4], [-17, -28.5, 1.8], [17, -28.5, 1.8]]:
			_twinkle(Vector2(spot[0], spot[1]), spot[2])
		for i in 9:
			draw_circle(Vector2(_luck.randf_range(-31, 31), _luck.randf_range(-33, -24)), 0.5, PALE)
	draw_set_transform(Vector2.ZERO)
	_sun_and_moon(Vector2.ZERO, 30.0, true)


## Half day, half night, in one circle.
func _sun_and_moon(at: Vector2, r: float, plain := false) -> void:
	for i in 32:
		var way := Vector2.from_angle(TAU * i / 32 - PI / 2)
		var side := way.orthogonal()
		var far := r * (1.0 if i % 4 == 0 else (0.88 if i % 2 == 0 else 0.78))
		for half: float in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([at + way * r * 0.60, at + way * far, at + way * r * 0.60 + side * half * r * 0.058]), PALE if half < 0 else DEEP)
	draw_circle(at, r * 0.64, NIGHT)
	_circle_line(at, r * 0.615, r * 0.045)
	_boss(at, r * 0.56, Color("ffeeb0"), Color("ffcf5c"), Color("e79a35"))
	if plain:
		# turned half round it's the same: two moons, two stars
		draw_circle(at, r * 0.44, NIGHT)
		for way: float in [0.0, PI]:
			_crescent(at + Vector2(-r * 0.03, 0).rotated(way), r * 0.38, way, 0.36, SILVER, STEEL)
		_facets(at, r * 0.25, 8, 0.36, PALE, BRIGHT)
		return
	_calm(at, r * 0.56, Color("7a3a16"))
