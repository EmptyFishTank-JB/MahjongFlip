extends "scroll_ladies.gd"
## The suits, winds, dragons, flowers and seasons of the three painted sets, 95 x 125 with
## the middle at (0, 0), without their corner marks. painted_plates.gd turns them into
## pictures. Ladies and landscapes come from their own scripts.

const Land := preload("silk_landscape.gd")
const RUBY := Color("c2283a")
const JADE := Color("1f7f63")
const SEA := Color("1f5f9c")
const DOTS := [[], [[0, -11, 21, 1], [0, 35, 21, 2]], [[24, -34, 16.5, 2], [0, 4, 17, 0], [-24, 37, 16.5, 1]],
	[[-20, -10, 18, 1], [20, -10, 18, 2], [-20, 34, 18, 2], [20, 34, 18, 1]], [[-25, -13, 14.5, 1], [25, -13, 14.5, 2], [0, 12, 14.5, 0], [-25, 38, 14.5, 2], [25, 38, 14.5, 1]],
	[[-17, -18, 13.5, 1], [17, -18, 13.5, 1], [-17, 12, 13.5, 0], [17, 12, 13.5, 0], [-17, 41, 13.5, 0], [17, 41, 13.5, 0]],
	[[-6, -44, 10, 1], [13, -33, 10, 1], [32, -22, 10, 1], [-17, 10, 13.5, 0], [17, 10, 13.5, 0], [-17, 40, 13.5, 0], [17, 40, 13.5, 0]],
	[[-16, -21, 11, 2], [16, -21, 11, 2], [-16, 2, 11, 2], [16, 2, 11, 2], [-16, 25, 11, 2], [16, 25, 11, 2], [-16, 47, 11, 2], [16, 47, 11, 2]],
	[[-27, -16, 12.5, 1], [0, -16, 12.5, 1], [27, -16, 12.5, 1], [-27, 13, 12.5, 0], [0, 13, 12.5, 0], [27, 13, 12.5, 0], [-27, 42, 12.5, 2], [0, 42, 12.5, 2], [27, 42, 12.5, 2]]]
const STALKS := [[], [[0, -11, 40, 1, 0], [0, 34, 40, 1, 0]], [[0, -11, 40, 1, 0], [-20, 34, 40, 1, 0], [20, 34, 40, 1, 0]], [[-20, -11, 40, 1, 0], [20, -11, 40, 1, 0], [-20, 34, 40, 1, 0], [20, 34, 40, 1, 0]],
	[[-27, -11, 40, 1, 0], [27, -11, 40, 1, 0], [0, 12, 40, 0, 0], [-27, 34, 40, 1, 0], [27, 34, 40, 1, 0]], [[-26, -11, 40, 1, 0], [0, -11, 40, 1, 0], [26, -11, 40, 1, 0], [-26, 34, 40, 1, 0], [0, 34, 40, 1, 0], [26, 34, 40, 1, 0]],
	[[0, -25, 27, 0, 0], [-26, 8, 28, 1, 0], [0, 8, 28, 1, 0], [26, 8, 28, 1, 0], [-26, 41, 28, 1, 0], [0, 41, 28, 1, 0], [26, 41, 28, 1, 0]],
	[[-31, -10, 38, 1, 0], [-11, -10, 37, 1, -0.42], [11, -10, 37, 1, 0.42], [31, -10, 38, 1, 0], [-31, 34, 38, 1, 0], [-11, 34, 37, 1, 0.42], [11, 34, 37, 1, -0.42], [31, 34, 38, 1, 0]],
	[[-26, -16, 25, 1, 0], [0, -16, 25, 0, 0], [26, -16, 25, 1, 0], [-26, 13, 25, 1, 0], [0, 13, 25, 0, 0], [26, 13, 25, 1, 0], [-26, 42, 25, 1, 0], [0, 42, 25, 0, 0], [26, 42, 25, 1, 0]]]

var theme := "silk"  # silk, scroll or land
var kind := 0
var bare := false  # just the picture or numeral, for the menu
var _font: FontFile = preload("res://assets/fonts/tile_glyphs.ttf")


func _draw() -> void:
	_luck.seed = 100 + kind * 7 + theme.length()
	_light = Color("d98a9c")
	_deep = Color("3c2030")
	if kind < 9:
		if kind == 0:
			_medal(Vector2(0, 12), 36, 0, true)
		for dot: Array in DOTS[kind]:
			_medal(Vector2(dot[0], dot[1]), dot[2], dot[3], false)
	elif kind == 9:
		if theme == "scroll":
			draw_set_transform(Vector2(3, 5), 0.0, Vector2(0.92, 0.92))
		[_oriole, _crane, _duck][["silk", "scroll", "land"].find(theme)].call()
		draw_set_transform(Vector2.ZERO)
	elif kind < 18:
		for stalk: Array in STALKS[kind - 9]:
			draw_set_transform(Vector2(stalk[0], stalk[1]), stalk[4] + _luck.randf_range(-0.03, 0.03))
			_stalk(stalk[2], [RUBY, JADE][stalk[3]])
			draw_set_transform(Vector2.ZERO)
	elif kind < 27:
		if theme != "land" and not bare:
			_behind(kind - 18)
		_write("一二三四五六七八九"[kind - 18], Vector2(5, -21), 47, INK_BLACK)
		if bare:
			return
		_write("萬", Vector2(0, 26), 56, Color("b3202c"))
	elif kind < 31:
		if theme != "land":
			_wind(kind - 27)
		_write("東南西北"[kind - 27], Vector2(3, 10), 68, INK_BLACK)
	elif kind < 33:
		_dragon(kind - 31)
	elif kind == 33:
		_blank()
	elif kind < 38 and theme != "silk":
		_big_flower(kind - 34)
	elif kind >= 38:
		if theme == "silk":
			_season_things(kind - 38)
		draw_set_transform(Vector2(31.5, 44), _luck.randf_range(-0.06, 0.06))
		_seal("春夏秋冬"[kind - 38], 15.5, 12)
		draw_set_transform(Vector2.ZERO)


## Writing with a loaded brush.
func _write(text: String, at: Vector2, size: int, color: Color) -> void:
	if not ink_layer:
		return
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var foot := at + Vector2(-wide / 2, size * 0.36)
	draw_string_outline(_font, foot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 2, color, 3, 0, 0, 9.0)
	draw_string(_font, foot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color, 3, 0, 0, 9.0)


## A red stamp, its edge worn by hand, the character left bare.
func _seal(text: String, big: float, size: int) -> void:
	var edge := PackedVector2Array()
	for side in 4:
		for k in 6:
			var p := Vector2(lerpf(-0.5, 0.5, k / 6.0), -0.5).rotated(side * PI / 2) * big
			edge.append(p + Vector2(_luck.randf_range(-1, 1), _luck.randf_range(-1, 1)) * big * 0.022)
	if ink_layer:
		draw_colored_polygon(edge, Color.WHITE)
		return
	draw_colored_polygon(edge, Color("c02a26"))
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	for pass_ in 2:
		draw_string_outline(_font, Vector2(-wide / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 1, Color("fffaf0"), 3, 0, 0, 9.0)
		draw_string(_font, Vector2(-wide / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("fffaf0"), 3, 0, 0, 9.0)


# --- Suits ---

func _tones(suit: int) -> Array:
	return [[Color("f2a0a4"), Color("bf2038")], [Color("a5d6b4"), Color("17705a")], [Color("a5c8ec"), Color("1d529a")]][suit]


func _medal(at: Vector2, r: float, suit: int, big: bool) -> void:
	match theme:
		"silk": _blossom(at, r, suit, big)
		"scroll": _round_fan(at, r, suit, big)
		"land": _moon_view(at, r, suit, big)


## A full blossom seen from the front.
func _blossom(at: Vector2, r: float, suit: int, big: bool) -> void:
	var tones := _tones(suit)
	var turn := _luck.randf() * TAU
	for ring in (3 if big else 2):
		var n: int = [8, 6, 5][ring] if big else [6, 5][ring]
		var out := r * (1.0 - ring * (0.29 if big else 0.4))
		for k in n:
			var way := Vector2.from_angle(turn + ring * 0.5 + TAU * k / n + _luck.randf_range(-0.08, 0.08))
			var side := way.orthogonal()
			var long := out * _luck.randf_range(0.92, 1.04)
			var wide: float = out * PI / n * _luck.randf_range(0.9, 1.05)
			var petal := [at, at + way * long * 0.5 + side * wide * 0.8, at + way * long * 0.88 + side * wide * 0.62, at + way * long * 0.93, at + way * long * 0.9 - side * wide * 0.6, at + way * long * 0.5 - side * wide * 0.8]
			_poly(_flow(petal, true, 4), (tones[0] as Color).lerp(tones[1], clampf(0.1 + ring * 0.38 + _luck.randf_range(-0.1, 0.22), 0, 1)))
			_line([petal[1], petal[2], petal[3], petal[4], petal[5]], maxf(0.7, r * 0.045), (tones[1] as Color).darkened(0.45))
			if big:
				for v in 3:
					_line([at + way * long * 0.3, at + (way * long * 0.75) + side * wide * (v - 1) * 0.35], 0.5, tones[1])
	_oval(at, Vector2.ONE * r * 0.17, 0.0, Color("f2c53d"))
	for k in 9:
		_dot(at + Vector2.from_angle(TAU * k / 9 + _luck.randf() * 0.4) * r * _luck.randf_range(0.17, 0.27), r * 0.04, Color("d8921e"))


## A round silk fan with a sprig on it.
func _round_fan(at: Vector2, r: float, suit: int, big: bool) -> void:
	var tones := _tones(suit)
	var turn := _luck.randf_range(-0.35, 0.35) if not big else 0.0
	_oval(at, Vector2(r, r) * 0.95, 0.0, (tones[0] as Color).lerp(Color("fbf4e2"), 0.52))
	if not ink_layer:
		_glow(at + Vector2(r * 0.3, r * 0.35), r * 0.75, Color(tones[1], 0.4))
	var branch := [Vector2(-0.8, 0.45), Vector2(-0.25, 0.25), Vector2(0.15, -0.2), Vector2(0.62, -0.42)].map(func(p: Vector2) -> Vector2: return at + (p * r).rotated(turn))
	_strip(branch, [r * 0.12, r * 0.08, r * 0.03], Color("4a3326"))
	if big:
		var twig := [Vector2(-0.1, 0.1), Vector2(-0.2, -0.3), Vector2(-0.05, -0.62)].map(func(p: Vector2) -> Vector2: return at + p * r)
		_strip(twig, [2.0, 1.4, 0.4], Color("4a3326"))
	var spots := [Vector2(0.12, -0.12), Vector2(-0.38, 0.22)] if not big else [Vector2(0.18, -0.16), Vector2(-0.34, 0.24), Vector2(-0.1, -0.56), Vector2(0.56, -0.42), Vector2(0.28, 0.32)]
	for i in spots.size():
		_flower(at + (spots[i] * r).rotated(turn), r * (0.36 - i * 0.05) if not big else r * (0.25 - i * 0.025), _luck.randf() * TAU, (tones[0] as Color).lerp(tones[1], 0.45), tones[1])
	var rim := []
	for k in 15:
		rim.append(at + Vector2.from_angle(TAU * k / 13.0 + _luck.randf() * 0.1) * r * 0.96)
	_line(rim, maxf(1.8, r * 0.13), (tones[1] as Color).darkened(0.4))
	_line(rim.slice(3, 11), maxf(1.0, r * 0.07), (tones[1] as Color).darkened(0.55))


## The moon or sun over hills, in a round window.
func _moon_view(at: Vector2, r: float, suit: int, big: bool) -> void:
	var tones := _tones(suit)
	_oval(at, Vector2(r, r) * 0.94, 0.0, (tones[0] as Color).lerp(Color("f6ecd0"), 0.6))
	_dot(at + Vector2(_luck.randf_range(-0.35, 0.35), -0.38) * r, r * 0.24, Color("fdf6dc") if suit == 2 else Color("ec6a45"))
	for layer in 2:
		var hill := []
		var base := 0.06 + layer * 0.34
		for k in 9:
			var x := lerpf(-0.93, 0.93, k / 8.0)
			var top := base - 0.42 * absf(_n.get_noise_2d(k * 13.0 + layer * 50.0, at.x * 3.0 + at.y * 5.0 + kind * 20.0)) * 2.0
			hill.append(Vector2(x, clampf(top, -sqrt(maxf(0.0, 0.88 - x * x)), sqrt(maxf(0.0, 0.88 - x * x)))))
		var shape := PackedVector2Array()
		for p: Vector2 in hill:
			shape.append(at + p * r)
		var rim := PackedVector2Array(shape)
		for k in 13:
			var angle := lerpf(asin(clampf(hill[8].y, -0.9, 0.9)), PI - asin(clampf(hill[0].y, -0.9, 0.9)), k / 12.0)
			rim.append(at + Vector2.from_angle(angle) * r * 0.94)
		if not Geometry2D.triangulate_polygon(rim).is_empty():
			_poly(rim, (tones[0] as Color).lerp(tones[1], 0.45 + layer * 0.5))
		_line(Array(shape), maxf(0.8, r * 0.05), (tones[1] as Color).darkened(0.5))
		if big:
			for k in 7:
				var from := shape[1 + k]
				_line([from, from + Vector2(_luck.randf_range(-3, 3), 6), from + Vector2(_luck.randf_range(-5, 5), 13)], 0.6, (tones[1] as Color).darkened(0.5))
	var ring := []
	for k in 15:
		ring.append(at + Vector2.from_angle(TAU * k / 13.0 + 2.0) * r * _luck.randf_range(0.95, 0.98))
	_line(ring, maxf(1.8, r * 0.12), (tones[1] as Color).darkened(0.35))
	if big:
		for k in 4:
			var bird := at + Vector2(-8 + k * 5, -16 + absf(k - 1) * 2.0)
			_line([bird + Vector2(-2.4, -1), bird, bird + Vector2(2.6, -1.3)], 0.8, LINE)


## A length of bamboo with a joint, and a leaf or two.
func _stalk(tall: float, color: Color) -> void:
	var pale := color.lerp(Color("e9f2c8"), 0.5)
	var wide := 9.0 if tall > 30.0 else 8.0
	if theme == "scroll":  # one press of the brush for each length
		for half: float in [-1.0, 1.0]:
			var a := Vector2(_luck.randf_range(-0.6, 0.6), half * tall * 0.48)
			_strip([a, Vector2(0, half * tall * 0.25), Vector2(0, half * 1.6)], [wide * 1.15, wide * 0.8, wide * 1.1], color.lerp(pale, 0.3))
			_dry([a + Vector2(wide * 0.2, 0), Vector2(wide * 0.22, half * tall * 0.25), Vector2(wide * 0.2, half * 1.6)], [wide * 0.6, wide * 0.4, wide * 0.6], color.darkened(0.55), 0.62)
	else:
		for half: float in [-1.0, 1.0]:
			var a := Vector2(0, half * tall * 0.49)
			var b := Vector2(0, half * 1.2)
			_strip([a, a.lerp(b, 0.5), b], [wide * 1.1, wide * 0.78, wide * 1.12], pale)
			_strip([a + Vector2(wide * 0.2, 0), a.lerp(b, 0.5) + Vector2(wide * 0.16, 0), b + Vector2(wide * 0.2, 0)], [wide * 0.6, wide * 0.4, wide * 0.6], Color(color, 0.85))
			for side: float in [-1.0, 1.0]:
				_line([a + Vector2(side * wide * 0.52, 0), a.lerp(b, 0.5) + Vector2(side * wide * 0.38, 0), b + Vector2(side * wide * 0.54, 0)], 1.0, color.darkened(0.55))
			_line([a + Vector2(-wide * 0.55, 0), a + Vector2(0, half * 0.8), a + Vector2(wide * 0.55, 0)], 1.1, color.darkened(0.55))
	_line([Vector2(-wide * 0.62, 0.4), Vector2(0, -0.6), Vector2(wide * 0.62, 0.3)], 1.7, color.darkened(0.6))
	if tall > 26.0:
		var side := -1.0 if _luck.randf() < 0.5 else 1.0
		var from := Vector2(side * wide * 0.45, _luck.randf_range(-2, 1))
		var out := Vector2(side * _luck.randf_range(5.0, 7.0), _luck.randf_range(-9, 5))
		_strip([from, from + out * 0.5 + Vector2(0, -1), from + out], [0.8, 3.6, 0.2], color.lerp(Color("6f9a4a"), 0.3))


func _oriole() -> void:
	var twig := [Vector2(-38, 46), Vector2(-14, 38), Vector2(10, 40), Vector2(38, 28)]
	_strip(twig, [4.0, 3.0, 2.6, 1.0], Color("7a553a"))
	_line(_moved(twig, Vector2(0, 1.6)), 1.2)
	for spot: Vector3 in [Vector3(-30, 40, 8), Vector3(26, 30, 7), Vector3(35, 40, 5), Vector3(-37, 27, 5)]:
		_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("f3a0b4"), Color("b3123f"))
	var tail := [Vector2(14, 20), Vector2(26, 40), Vector2(30, 53)]
	_strip(tail, [8, 7, 3], Color("2a2a34"))
	_wash([Vector2(-26, -20), Vector2(-14, -31), Vector2(0, -27), Vector2(8, -13), Vector2(18, 6), Vector2(18, 22), Vector2(4, 33), Vector2(-12, 28), Vector2(-20, 12), Vector2(-19, -6)], Color("ffd84a"), Color("e58a18"))
	_closed([Vector2(-26, -20), Vector2(-14, -31), Vector2(0, -27), Vector2(8, -13), Vector2(18, 6), Vector2(18, 22), Vector2(4, 33), Vector2(-12, 28), Vector2(-20, 12), Vector2(-19, -6)])
	_strip([Vector2(-20, -21), Vector2(-10, -24), Vector2(2, -20)], [2, 4.5, 1], Color("2a2a34"))
	_wash([Vector2(-6, -8), Vector2(8, -8), Vector2(20, 8), Vector2(25, 28), Vector2(12, 24), Vector2(-2, 12)], Color("3d4a5c"), Color("191a24"))
	for k in 5:
		_line([Vector2(0 + k * 2, -4 + k * 5), Vector2(10 + k * 2, 2 + k * 5), Vector2(18 + k * 1.4, 10 + k * 4)], 0.9, Color("f6d670"))
	_dot(Vector2(-15, -20.6), 2.4, Color.WHITE)
	_ink([Vector2(-15, -21.4), Vector2(-15, -20.2)], [2.8, 2.8], HAIR)
	_poly(PackedVector2Array([Vector2(-24, -22), Vector2(-37, -17), Vector2(-24, -15)]), Color("d2512a"))
	_line([Vector2(-24, -22), Vector2(-37, -17), Vector2(-24, -15)], 0.9)
	for x: float in [-4.0, 4.0]:
		_line([Vector2(x, 31), Vector2(x - 1, 39), Vector2(x - 5, 41)], 1.4)


func _crane() -> void:
	_dry([Vector2(-36, 53), Vector2(0, 55), Vector2(38, 52)], [1, 5, 1], Color("4b464c"), 0.5)
	_line([Vector2(-1, 26), Vector2(-3, 40), Vector2(-2, 53)], 1.8)
	_line([Vector2(6, 25), Vector2(10, 36), Vector2(4, 44)], 1.6)
	_wash([Vector2(-20, 2), Vector2(-4, -8), Vector2(14, -4), Vector2(28, 10), Vector2(20, 24), Vector2(0, 28), Vector2(-16, 20)], Color("fdfcf8"), Color("cfd8e0"))
	_dry([Vector2(8, 4), Vector2(26, 14), Vector2(39, 34)], [6, 13, 3], INK_BLACK, 0.9)
	_dry([Vector2(4, 12), Vector2(20, 24), Vector2(30, 40)], [4, 9, 2], INK_BLACK, 0.8)
	_closed([Vector2(-20, 2), Vector2(-4, -8), Vector2(14, -4), Vector2(28, 10), Vector2(20, 24), Vector2(0, 28), Vector2(-16, 20)])
	for k in 4:
		_line([Vector2(-10 + k * 6, 2 + k), Vector2(-4 + k * 6, 10 + k), Vector2(4 + k * 6, 14 + k * 2)], 0.7, Color("6b7683"))
	var neck := [Vector2(-15, 6), Vector2(-26, -4), Vector2(-20, -18), Vector2(-9, -27), Vector2(-14, -38)]
	_strip(neck, [11, 7, 5.6, 5, 6], Color("fdfcf8"))
	_dry(_moved(neck, Vector2(1.4, 1)), [6, 4.4, 4, 3.6, 1], INK_BLACK, 0.85)
	_line(_moved(neck, Vector2(-3, -0.6)), 1.1)
	_oval(Vector2(-15, -39), Vector2(5.4, 4.6), 0.1, Color("fdfcf8"))
	_oval(Vector2(-14, -43), Vector2(4.4, 2.2), 0.1, Color("d2203a"))
	_line([Vector2(-10, -42), Vector2(-11, -35), Vector2(-18, -35)], 0.8)
	_ink([Vector2(-20, -39), Vector2(-28, -36.5), Vector2(-37, -34)], [2.4, 1.6, 0.4], Color("3f4238"))
	_ink([Vector2(-16.4, -39.6), Vector2(-16.2, -39.2)], [1.7, 1.7], HAIR)


func _duck() -> void:
	for reed: Array in [[Vector2(30, 34), Vector2(33, 4), Vector2(28, -24)], [Vector2(35, 34), Vector2(38, 12), Vector2(39, -8)], [Vector2(26, 34), Vector2(24, 12), Vector2(17, -14)]]:
		_strip(reed, [2.2, 3.0, 0.3], Color("6f9a5a"))
		_line(reed, 0.7, Color("2f4a34"))
	_strip([Vector2(28, -26), Vector2(28.6, -18), Vector2(29, -11)], [3.4, 4.6, 3.4], Color("8a5a34"))
	var body := [Vector2(-29, 20), Vector2(-22, 11), Vector2(-6, 10), Vector2(14, 13), Vector2(30, 7), Vector2(37, 1), Vector2(35, 16), Vector2(26, 30), Vector2(6, 37), Vector2(-16, 36), Vector2(-28, 30)]
	_wash(body, Color("d9a56a"), Color("fbf3e2"))
	_closed(body)
	_wash([Vector2(-30, 20), Vector2(-24, 10), Vector2(-12, 10), Vector2(-9, 22), Vector2(-14, 35), Vector2(-27, 30)], Color("8a4f9c"), Color("5a2a6a"))
	for x: float in [-9.0, -5.2]:
		_strip([Vector2(x - 1, 12), Vector2(x + 1.5, 22), Vector2(x - 2, 33)], [1.4, 2.2, 1.2], Color("fffaf0"))
	_wash([Vector2(-2, 20), Vector2(12, 15), Vector2(30, 13), Vector2(35, 9), Vector2(28, 23), Vector2(12, 28)], Color("3f8fa0"), Color("20506a"))
	for k in 4:
		_line([Vector2(0 + k * 3, 21 + k * 1.2), Vector2(14 + k * 2, 19 + k * 1.6), Vector2(31 - k * 1.5, 13 + k * 2.6)], 0.7)
	var sail := [Vector2(6, 17), Vector2(7, 4), Vector2(16, -9), Vector2(20, 2), Vector2(24, 13), Vector2(16, 18)]
	_wash(sail, Color("f7a53a"), Color("d2592a"))
	_closed(sail)
	for k in 3:
		_line([Vector2(10 + k * 3, 15), Vector2(12 + k * 2, 5), Vector2(16, -5 + k * 2)], 0.6, Color("8a3a18"))
	# head: a green crown sweeping back, white cheek, orange ruff
	_wash([Vector2(-26, 16), Vector2(-27, 0), Vector2(-18, -6), Vector2(-7, -2), Vector2(-5, 9), Vector2(-9, 19), Vector2(-18, 20)], Color("f4a94a"), Color("c8522a"))
	_wash([Vector2(-31, -1), Vector2(-27, -11), Vector2(-16, -16), Vector2(-4, -12), Vector2(3, 0), Vector2(1, 9), Vector2(-7, 0), Vector2(-18, -5)], Color("2f8a6c"), Color("7a2a4a"))
	_wash([Vector2(-31, 2), Vector2(-27, -5), Vector2(-18, -7), Vector2(-5, -1), Vector2(-14, 3), Vector2(-24, 7)], Color("fffdf6"), Color("fbefd8"))
	_line([Vector2(-31, 0), Vector2(-27, -11), Vector2(-16, -16), Vector2(-4, -12), Vector2(3, 0), Vector2(1, 9)], 1.0)
	for k in 6:
		_line([Vector2(-22 + k * 2.4, 6), Vector2(-20 + k * 2.6, 12), Vector2(-20 + k * 2.2, 18 - absf(k - 3))], 0.6, Color("8a3a18"))
	_poly(_flow([Vector2(-30, -1), Vector2(-36, 2), Vector2(-39.5, 6), Vector2(-33, 7.4), Vector2(-28, 6)], true, 5), Color("dd4a34"))
	_line([Vector2(-30, 3), Vector2(-35, 4.4), Vector2(-39, 6)], 0.6)
	_spot(Vector2(-23.5, -1.4), Vector2(1.7, 1.8), Color("1d1719"))
	_dot(Vector2(-23.0, -2.0), 0.5, Color.WHITE)
	# still water
	for ripple: Array in [[Vector2(-38, 38), Vector2(-14, 41), Vector2(10, 38), Vector2(32, 41)], [Vector2(-30, 46), Vector2(-16, 44.6), Vector2(-1, 47)], [Vector2(6, 45), Vector2(22, 47.6), Vector2(38, 45)], [Vector2(-14, 52), Vector2(4, 50.5), Vector2(18, 53)]]:
		_line(ripple, 1.0, Color("3f7f98"))
		_strip(_moved(ripple, Vector2(0, 1.4)), [0.6, 2.8, 0.6], Color("a9d2da"))


# --- Characters, winds and dragons: something faint behind the writing ---

func _behind(i: int) -> void:
	if theme == "silk":  # pale blossom, a different scatter behind each number
		var tint: Color = [Color("f3b4c0"), Color("c9b6ea"), Color("a8dcd2"), Color("f7d48a"), Color("f2b79a"), Color("b4cdf0"), Color("eab0d2"), Color("bfe0a8"), Color("f5c2a8")][i]
		for k in _luck.randi_range(3, 5):
			var at := Vector2(_luck.randf_range(-32, 32), _luck.randf_range(-22, 46))
			var big := _luck.randf_range(5, 12)
			var turn := _luck.randf() * TAU
			if not ink_layer:
				for petal in 5:
					var way := turn + petal * TAU / 5 + _luck.randf_range(-0.15, 0.15)
					_oval(at + Vector2.from_angle(way) * big * 0.55, Vector2(big * 0.48, big * 0.4), way, Color(tint.lerp(Color.WHITE, 0.25), 0.55))
			else:
				for petal in 5:
					_luck.randf_range(0, 1)
		for k in 6:
			_oval(Vector2(_luck.randf_range(-37, 37), _luck.randf_range(-22, 52)), Vector2(2.2, 1.1), _luck.randf() * PI, Color(tint, 0.6))
	else:  # one sweep of a drying brush, going its own way each time
		var from := Vector2(_luck.randf_range(-38, -26), _luck.randf_range(-6, 50))
		var to := Vector2(_luck.randf_range(24, 38), _luck.randf_range(-10, 50))
		var bend := _luck.randf_range(-26, 26)
		_dry([from, from.lerp(to, 0.35) + Vector2(0, bend), from.lerp(to, 0.7) + Vector2(0, -bend * 0.5), to], [1, _luck.randf_range(6, 13), _luck.randf_range(3, 9), 0.5], Color("a8a0a4"), 0.36)
		for k in _luck.randi_range(5, 14):
			_dot(Vector2(_luck.randf_range(-38, 38), _luck.randf_range(-24, 52)), _luck.randf_range(0.4, 1.3), Color("dca832"))


func _wind(i: int) -> void:
	if theme == "silk":  # what each season's wind carries: blossom, willow, maple, snow
		for k in 4:
			var y := _luck.randf_range(-24, 48)
			var far := _luck.randf_range(26, 62)
			var x := _luck.randf_range(-38, 38 - far)
			_line([Vector2(x, y), Vector2(x + far * 0.35, y - _luck.randf_range(2, 7)), Vector2(x + far * 0.7, y + _luck.randf_range(-1, 5)), Vector2(x + far, y - _luck.randf_range(0, 6))], _luck.randf_range(0.6, 1.1), Color("9fb4c4"))
		for k in 12:
			var angle := k * 0.58 + _luck.randf_range(-0.2, 0.2)
			var at := Vector2(cos(angle) * _luck.randf_range(25, 35), 11 + sin(angle) * _luck.randf_range(29, 38))
			var big := _luck.randf_range(3.2, 6.8)
			match i:
				0: _flower(at, big, angle, Color("f6a8bc"), Color("c8285a")) if k % 3 == 0 else _oval(at, Vector2(2.4, 1.3), angle, Color("f2a0b6"))
				1:
					var way := Vector2.from_angle(_luck.randf_range(-0.7, 0.7)) * big * 1.5
					_strip([at - way * 0.6, at, at + way * 0.7], [0.4, 3.2, 0.2], Color("5fa060").lerp(Color("a9c860"), _luck.randf()))
					_line([at - way * 0.6, at, at + way * 0.7], 0.5, Color("2f5a34"))
				2: _maple(at, big * 1.05, angle, Color("cc3a24").lerp(Color("eaa030"), _luck.randf()))
				3:
					for arm in 6:
						var out := Vector2.from_angle(angle + arm * TAU / 6) * big * 0.75
						_line([at, at + out * 0.5, at + out], 0.65, Color("5f8fc8"))
						if big > 4.6:
							_line([at + out * 0.6 + out.orthogonal() * 0.25, at + out * 0.45, at + out * 0.6 - out.orthogonal() * 0.25], 0.45, Color("5f8fc8"))
	else:
		var way: Array = [
			[Vector2(-39, 34), Vector2(-20, 52), Vector2(14, 48), Vector2(35, 24), Vector2(37, -12)],
			[Vector2(38, 44), Vector2(8, 53), Vector2(-28, 40), Vector2(-37, 8), Vector2(-20, -22)],
			[Vector2(-38, -8), Vector2(-8, -27), Vector2(28, -18), Vector2(38, 16), Vector2(20, 48)],
			[Vector2(-38, 48), Vector2(-14, 38), Vector2(12, 53), Vector2(38, 40)]][i]
		_dry(way, [1, 9, 6, 10, 1], Color("8f888c"), 0.45)
		for k in 26:
			_dot(Vector2(_luck.randf_range(-38, 38), _luck.randf_range(-24, 52)), _luck.randf_range(0.4, 1.4), Color("dca832"))


func _dragon(i: int) -> void:
	var color: Color = [Color("bd2230"), Color("17754f")][i]
	match theme:
		"silk":
			for loop: Array in [[Vector2(-3, 48), Vector2(-20, 41), Vector2(-33, 46), Vector2(-20, 53), Vector2(-4, 50)], [Vector2(3, 48), Vector2(18, 40), Vector2(34, 44), Vector2(22, 53), Vector2(4, 50)]]:
				_strip(loop, [3, 6, 5, 6, 3], color.lerp(Color("fff0ee"), 0.5))
				_line(loop, 0.8, color.darkened(0.35))
			_dot(Vector2(0, 49), 3.6, Color("f0c040"))
			_write("中發"[i], Vector2(3, 6) if i == 0 else Vector2(2, 7), 72 if i == 0 else 66, color)
		"scroll":
			if i == 0:
				draw_set_transform(Vector2(2, 12), -0.02)
				_seal("中", 68, 62)
				draw_set_transform(Vector2.ZERO)
			else:
				_dry([Vector2(-37, 2), Vector2(-24, 34), Vector2(4, 51), Vector2(30, 36), Vector2(38, 4)], [1, 8, 10, 8, 1], Color("8fc0a6"), 0.5)
				_write("發", Vector2(2, 8), 70, color)
		"land":
			_write("中發"[i], Vector2(3, 8), 74 if i == 0 else 68, color)


func _blank() -> void:
	match theme:
		"silk":
			var way := [Vector2(-31, -28), Vector2(0, -30), Vector2(31, -28), Vector2(33, 12), Vector2(31, 50), Vector2(0, 52), Vector2(-31, 50), Vector2(-33, 12), Vector2(-31, -28)]
			_strip(way, [6, 9, 6, 9, 6, 9, 6, 9, 6], Color("a9c6ee"))
			_line(_moved(way, Vector2(-3.4, -3.4)), 1.1, Color("1d3f7a"))
			_line(way.map(func(p: Vector2) -> Vector2: return Vector2(0, 11) + (p - Vector2(0, 11)) * 0.86), 1.1, Color("1d3f7a"))
			for corner: Vector2 in [Vector2(-31, -28), Vector2(31, -28), Vector2(31, 50), Vector2(-31, 50)]:
				_flower(corner, 8.5, corner.x + corner.y, Color("9fc0ee"), Color("1d529a"))
		"scroll":
			for side: Array in [[Vector2(-32, -30), Vector2(-33, 10), Vector2(-31, 52)], [Vector2(32, -30), Vector2(31, 10), Vector2(33, 52)], [Vector2(-34, -28), Vector2(0, -30), Vector2(34, -28)], [Vector2(-33, 50), Vector2(0, 52), Vector2(34, 50)]]:
				_dry(side, [6, 7.5, 5], Color("1f3f86"), 0.95)
			for side: Array in [[Vector2(-24, -19), Vector2(-1, -20), Vector2(23, -19)], [Vector2(24, -18), Vector2(23, 10), Vector2(24, 40)], [Vector2(23, 42), Vector2(2, 41), Vector2(-23, 42)], [Vector2(-24, 41), Vector2(-23, 12), Vector2(-24, -18)]]:
				_line(side, 0.8, Color("1f3f86"))
		"land":  # a hanging scroll of misty hills
			_strip([Vector2(-27, 12), Vector2(27, 12)], [70, 70], Color("dfeaf4"))
			_strip([Vector2(-21, 12), Vector2(21, 12)], [56, 56], Color("fbf6e6"))
			for layer in 3:
				var top := []
				for k in 9:
					top.append(Vector2(-20 + k * 5, 14 + layer * 9 - 26 * absf(_n.get_noise_2d(k * 14.0, layer * 70.0 + 9.0))))
				var shape := PackedVector2Array(top)
				shape.append_array([Vector2(20, 38), Vector2(-20, 38)])
				_poly(shape, [Color("cfe0e4"), Color("8fb6c8"), Color("3f7fae")][layer])
				_line(top, 0.9, Color("1d3f5a"))
			for side: Array in [[Vector2(-27, -22), Vector2(-27.6, 12), Vector2(-27, 47)], [Vector2(27, -22), Vector2(27.6, 14), Vector2(27, 47)]]:
				_line(side, 1.1, Color("1d3f7a"))
			for y: float in [-25.0, 49.0]:
				_strip([Vector2(-33, y), Vector2(33, y)], [5, 5], Color("7a4a2a"))
				_line([Vector2(-33, y + 2.4), Vector2(33, y + 2.4)], 1.2)


# --- Flowers and seasons ---

func _big_flower(i: int) -> void:
	var land := theme == "land"
	if land:  # growing from a garden rock
		var rock := [Vector2(-40, 57)]
		var steps := _luck.randi_range(4, 6)
		var peak := _luck.randf_range(0.2, 0.75)
		var wide := _luck.randf_range(30, 44)
		var tall := _luck.randf_range(17, 28)
		for k in steps:
			var t := (k + 0.3) / steps
			rock.append(Vector2(-40 + t * wide + _luck.randf_range(-1.5, 1.5), 56 - tall * (1.0 - pow(absf(t - peak) * 1.5, 1.6)) + _luck.randf_range(-3, 2)))
		rock.append(Vector2(-39 + wide, 57))
		var tint: Color = [Color("6fa9b8"), Color("7fae98"), Color("8aa3c0"), Color("9ab08a")][i]
		_wash(rock, tint, [Color("2a5f86"), Color("2f6b5e"), Color("33508a"), Color("4a6b58")][i])
		_line(rock, 1.5)
		for k in _luck.randi_range(2, 5):  # creases
			var from: Vector2 = (rock[1 + _luck.randi() % (rock.size() - 2)] as Vector2) + Vector2(_luck.randf_range(-1, 3), 3)
			_line([from, from + Vector2(_luck.randf_range(-2, 3), 6), from + Vector2(_luck.randf_range(-4, 4), _luck.randf_range(10, 16))], _luck.randf_range(0.6, 1.1))
	match i:
		0:
			var branch := [Vector2(-34, 52), Vector2(-18, 30), Vector2(4, 20), Vector2(14, -4), Vector2(30, -20)]
			if land:
				_strip(branch, [7, 5, 4, 3, 1], Color("7a553a"))
				_line(_moved(branch, Vector2(1.5, 1.5)), 1.4)
			else:
				_dry(branch, [8, 6, 5, 3.5, 1], INK_BLACK, 0.95)
			for twig: Array in [[Vector2(-14, 27), Vector2(-24, 10), Vector2(-22, -8)], [Vector2(6, 18), Vector2(22, 22), Vector2(36, 12)]]:
				_line(twig, 2.2, INK_BLACK)
			for spot: Vector3 in [Vector3(2, 16, 13), Vector3(-23, 2, 10), Vector3(17, -8, 11), Vector3(30, 18, 9), Vector3(-12, 34, 8), Vector3(31, -22, 6)]:
				_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("f08aa2"), Color("b3123f"))
		1:
			for leaf: Array in [[Vector2(-4, 52), Vector2(-22, 20), Vector2(-39, 8)], [Vector2(-2, 52), Vector2(2, 10), Vector2(-8, -22)], [Vector2(0, 52), Vector2(20, 14), Vector2(38, 2)], [Vector2(2, 52), Vector2(24, 34), Vector2(40, 36)], [Vector2(-5, 53), Vector2(-24, 38), Vector2(-39, 40)]]:
				if land:
					_strip(leaf, [2, 6.5, 0.3], Color("3f8a54").lerp(Color("8cc06a"), _luck.randf() * 0.6))
					_line(leaf, 0.9)
				else:
					_dry(leaf, [2, 6.5, 0.4], Color("23463a").lerp(Color("3f7a45"), _luck.randf()), 0.92)
			for stem: Array in [[Vector2(0, 50), Vector2(10, 16), Vector2(14, -16)]]:
				_line(stem, 1.6, Color("6b9a55"))
			for spot: Vector3 in [Vector3(14, -16, 11), Vector3(5, 4, 9.5), Vector3(19, 13, 9)]:
				for k in 5:
					var way := TAU * k / 5 - PI / 2 + _luck.randf_range(-0.15, 0.15)
					var out := Vector2.from_angle(way)
					_oval(Vector2(spot.x, spot.y) + out * spot.z * 0.62, Vector2(spot.z * 0.62, spot.z * 0.27), way, Color("a678dc").lightened(_luck.randf_range(0, 0.4)))
					_line([Vector2(spot.x, spot.y), Vector2(spot.x, spot.y) + out * spot.z * 1.2], 0.6, Color("5a2a8c"))
				_dot(Vector2(spot.x, spot.y), spot.z * 0.24, Color("e8b52e"))
		2:
			_line([Vector2(4, 54), Vector2(8, 34), Vector2(6, 12)], 2.4, Color("3f7a45"))
			_line([Vector2(2, 54), Vector2(-10, 40), Vector2(-20, 26)], 1.8, Color("3f7a45"))
			for leaf: Array in [[Vector2(7, 40), Vector2(22, 34), Vector2(38, 44)], [Vector2(6, 46), Vector2(22, 50), Vector2(34, 55)], [Vector2(2, 48), Vector2(-10, 52), Vector2(-22, 48)]]:
				_strip(leaf, [1, 9, 0.5], Color("4c8a4f"))
				_line(leaf, 1.0)
			_mum(Vector2(-22, 22), 12)
			_mum(Vector2(8, 4), 27)
		3:
			for cane: Array in [[-14.0, 6.0], [10.0, 7.5], [28.0, 4.5]]:
				var y := 56.0
				while y > -14.0:
					var long := _luck.randf_range(17, 28)
					var x: float = cane[0] + (56 - y) * 0.05
					if land:
						_strip([Vector2(x, y), Vector2(x + 0.4, y - long * 0.5), Vector2(x + 0.8, y - long + 1.6)], [cane[1] * 1.12, cane[1] * 0.85, cane[1] * 1.12], Color("4f9a68").lerp(Color("a8cf7a"), _luck.randf() * 0.5))
						_line([Vector2(x - cane[1] * 0.6, y - long + 1), Vector2(x + 0.8, y - long + 0.2), Vector2(x + cane[1] * 0.7, y - long + 1)], 1.2)
						_line([Vector2(x + cane[1] * 0.45, y), Vector2(x + cane[1] * 0.45, y - long + 2)], 0.8)
					else:
						_dry([Vector2(x, y), Vector2(x + 0.4, y - long * 0.5), Vector2(x + 0.8, y - long + 2)], [cane[1] * 1.1, cane[1] * 0.85, cane[1] * 1.1], Color("1f4a3a"), 0.9)
					y -= long
			for k in 17:
				var from := Vector2([-14, 12, 30][k % 3] + 3, _luck.randf_range(-24, 32))
				var way := Vector2.from_angle(_luck.randf_range(0.15, 1.2) if k % 2 else PI - _luck.randf_range(0.15, 1.2)) * _luck.randf_range(11, 19)
				_strip([from, from + way * 0.45 + Vector2(0, -1.4), from + way], [0.6, 5.0, 0.2], Color("2f7a4a").lerp(Color("8cc06a"), _luck.randf() * 0.7))
				_line([from, from + way], 0.5, Color("17402a"))


## What the silk ladies carry through the year.
func _season_things(i: int) -> void:
	match i:
		0:  # a swallow kite over peach blossom
			_line([Vector2(4, 8), Vector2(-14, 30), Vector2(-8, 44), Vector2(-30, 55)], 1.0)
			var kite := [Vector2(4, 14), Vector2(-8, 2), Vector2(-34, -4), Vector2(-36, -16), Vector2(-14, -18), Vector2(4, -26), Vector2(22, -18), Vector2(40, -14), Vector2(38, -2), Vector2(16, 2)]
			_wash(kite, Color("f6d04a"), Color("e2486f"))
			_line(kite + [kite[0]], 1.3)
			for side: float in [-1.0, 1.0]:
				var tail := [Vector2(4, 8), Vector2(4 + side * 9, 22), Vector2(4 + side * 17, 38)]
				_strip(tail, [6, 7, 3], Color("2f8f9c"))
				_line(tail, 1.0)
			_strip([Vector2(4, -23), Vector2(4.4, -10), Vector2(4, 8)], [2.0, 6.0, 1.0], Color("2f8f9c"))
			for side: float in [-1.0, 1.0]:  # ribs of the wings
				_line([Vector2(4 + side * 5, -19), Vector2(4 + side * 17, -13), Vector2(4 + side * 33, -11)], 0.7)
			for spot: Vector3 in [Vector3(-32, 40, 8), Vector3(-20, 50, 7), Vector3(30, 48, 8), Vector3(17, 53, 5)]:
				_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("f6a8bc"), Color("c8285a"))
		1:  # lotus and its leaf
			for leaf: Array in [[Vector2(-18, 40), 21.0], [Vector2(22, 46), 17.0]]:
				_oval(leaf[0], Vector2(leaf[1], leaf[1] * 0.45), 0.0, Color("4f9a6c"))
				for k in 9:
					var out := Vector2.from_angle(TAU * k / 9 + _luck.randf() * 0.3) * Vector2(leaf[1], leaf[1] * 0.45)
					_line([leaf[0], leaf[0] + out * 0.92], 0.8, Color("1f4a3c"))
			_line([Vector2(2, 50), Vector2(4, 30), Vector2(0, 12)], 2.4, Color("4f8a5c"))
			_line([Vector2(20, 44), Vector2(26, 20), Vector2(28, 0)], 1.8, Color("4f8a5c"))
			_ink([Vector2(28, 4), Vector2(30, -8), Vector2(27, -20)], [2, 10, 0.5], Color("ee8fa8"))
			_lotus(Vector2(-4, 14), 33)
		2:  # harvest moon, pipa and maple leaves
			_dot(Vector2(8, 4), 29, Color("f8df8a"))
			var way := Vector2(46, -58).normalized()
			var side := way.orthogonal()
			var foot := Vector2(-26, 46)
			var shape := []
			for p: Vector2 in [Vector2(-13, 5), Vector2(-15, 17), Vector2(-9, 32), Vector2(-3.4, 46), Vector2(-3, 84), Vector2(3, 84), Vector2(3.4, 46), Vector2(9, 32), Vector2(15, 17), Vector2(13, 5), Vector2(0, -2)]:
				shape.append(foot + side * p.x + way * p.y)
			_poly(_flow(shape, true, 8), Color("b0763a"))
			_strip([foot + way * 6 - side * 5, foot + way * 24 - side * 5, foot + way * 42 - side], [4, 9, 2], Color("e0ae66"))
			_line(shape + [shape[0]], 1.5, Color("2e170c"))
			for k in 4:
				_line([foot + way * 9 + side * (k - 1.5) * 2.2, foot + way * 80 + side * (k - 1.5)], 0.5, Color("2e170c"))
				_strip([foot + way * (68 + k * 4.4) - side * 6.5, foot + way * (68 + k * 4.4) + side * 6.5], [2, 2], Color("4a2a18"))
			for leaf: Array in [[Vector2(-28, 2), 11.0, 0.5], [Vector2(28, 38), 13.0, -0.4], [Vector2(12, 50), 8.0, 1.3], [Vector2(-34, 22), 7.0, 2.2]]:
				_maple(leaf[0], leaf[1], leaf[2], Color("d2452a"))
		3:  # red umbrella in the snow
			_line([Vector2(0, -24), Vector2(4, 20), Vector2(7, 50)], 2.8, Color("5b3520"))
			var top := Vector2(-1, -24)
			for k in 7:
				var a := Vector2(lerpf(-39, 38, k / 7.0), 12 + 3.0 * absf(k - 3.5) / 3.5)
				var b := Vector2(lerpf(-39, 38, (k + 1) / 7.0), 12 + 3.0 * absf(k - 2.5) / 3.5)
				_poly(PackedVector2Array([top, top.lerp(a, 0.5) + Vector2(0, -5), a, a.lerp(b, 0.5) + Vector2(0, -2), b, top.lerp(b, 0.5) + Vector2(0, -5)]), Color("dd4034").lerp(Color("9e1a24"), _luck.randf_range(0.0, 0.7)))
				_line([top, top.lerp(a, 0.5) + Vector2(0, -5), a], 1.0, Color("3c0b10"))
				_line([a, a.lerp(b, 0.5) + Vector2(0, -2), b], 1.4, Color("3c0b10"))
			for spot: Vector3 in [Vector3(-26, 46, 8), Vector3(26, 42, 8.5), Vector3(34, 28, 5)]:
				_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("f07a94"), Color("a80f3a"))
			_line([Vector2(-38, 54), Vector2(-20, 48), Vector2(2, 52), Vector2(22, 46), Vector2(39, 38)], 2.0, Color("4a3326"))
			for k in 24:
				var flake := Vector2(_luck.randf_range(-40, 40), _luck.randf_range(-30, 54))
				_dot(flake, _luck.randf_range(0.8, 1.9), Color("a9c3e6"))
