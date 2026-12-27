extends "silk_ladies.gd"
## Ladies for hanging scrolls, 200 x 520, in looser brushwork. All original.

var in_a_group := false  # leave out what would cover the others
var _base := Vector2.ZERO  # everything is moved by this
var PALE := Color("f7dfe0")
var ROSE := Color("e2486f")
var WINE := Color("a80f3a")


func _draw() -> void:
	_luck.seed = 21 + which
	PALE = [Color("f7dfe0"), Color("dcefe2"), Color("f3e2c6"), Color("e3e8f3")][which]
	ROSE = [Color("e2486f"), Color("4fae96"), Color("c9713a"), Color("5b7fc0")][which]
	WINE = [Color("a80f3a"), Color("0d5b58"), Color("6b2148"), Color("1c2f6e")][which]
	_light = ROSE
	_deep = WINE
	[_spring, _summer, _autumn, _winter][which].call()


func _spring() -> void:
	_ground()
	_far_ribbons()
	_skirt()
	_left_sleeve()
	_body()
	_cords()
	_lady_head(Vector2(105, 123), 0.30)
	_fan()
	_right_arm()
	_near_ribbons()


func _far_ribbons() -> void:  # sheer silk, only its two edges drawn
	for band: Array in [
		[[Vector2(66, 186), Vector2(34, 226), Vector2(30, 300), Vector2(42, 370), Vector2(18, 440), Vector2(24, 476)], 9.0],
		[[Vector2(126, 184), Vector2(166, 236), Vector2(178, 310), Vector2(164, 384), Vector2(186, 446), Vector2(178, 474)], 8.0],
	]:
		var edge := []
		var other := []
		for i in band[0].size():
			var off := Vector2(band[1] * (0.6 + 0.5 * sin(i * 1.7)), 2)
			edge.append(band[0][i] - off / 2)
			other.append(band[0][i] + off / 2)
		_cloth(edge, other, func(u: float, t: float, _at: Vector2) -> Color: return Color("a9c2a4", 0.30 + 0.25 * absf(u - 0.5) * 2.0), 60, 6)
		for k in 3:
			var mid := []
			for i in edge.size():
				mid.append(edge[i].lerp(other[i], k / 2.0))
			_line(mid, 0.7, Color("6f8a70"))


func _skirt() -> void:
	var left := [Vector2(76, 200), Vector2(71, 236), Vector2(58, 284), Vector2(58, 332), Vector2(73, 384), Vector2(64, 430), Vector2(30, 466), Vector2(6, 488)]
	var right := [Vector2(115, 200), Vector2(111, 232), Vector2(114, 280), Vector2(117, 330), Vector2(123, 380), Vector2(142, 426), Vector2(164, 462), Vector2(197, 482)]
	_gown(left, right, [
		[Vector2(86, 212), Vector2(73, 280), Vector2(78, 350), Vector2(82, 420), Vector2(40, 484)],
		[Vector2(97, 214), Vector2(90, 290), Vector2(94, 370), Vector2(98, 430), Vector2(82, 490)],
		[Vector2(106, 212), Vector2(104, 290), Vector2(109, 372), Vector2(121, 432), Vector2(140, 486)],
		[Vector2(108, 300), Vector2(110, 360), Vector2(126, 424), Vector2(172, 480)],
	], 46)


## A long wet gown between two edges, its hem rippling along the floor.
func _gown(left: Array, right: Array, folds: Array, words: int) -> void:
	_cloth(left, right, func(u: float, t: float, at: Vector2) -> Color:
		var fold := _n.get_noise_2d(u * 95.0 / (0.55 + t * 0.7), t * 26.0)
		var deep := smoothstep(0.34, 0.0, t) * 0.75 + smoothstep(0.62, 1.0, t) * 0.8 + smoothstep(0.26, 0.0, minf(u, 1.0 - u)) * 0.5 + fold * 0.8
		var color := PALE.lerp(ROSE, clampf(deep * 1.15, 0.0, 1.0)).lerp(WINE, clampf(deep - 0.55, 0.0, 0.85))
		return color, 120, 60)
	var hem := [left[-1]]
	for i in range(1, 6):
		hem.append((left[-1] as Vector2).lerp(right[-1], i / 6.0) + Vector2(0, 7.0 if i % 2 else 0.0))
	hem.append(right[-1])
	var skirt_end := hem.duplicate()
	skirt_end.append((right[-1] as Vector2).lerp(left[-1], 0.25) + Vector2(0, -14))
	skirt_end.append((right[-1] as Vector2).lerp(left[-1], 0.75) + Vector2(0, -14))
	_poly(_flow(skirt_end, true), WINE.lerp(ROSE, 0.35))
	# the pattern: scribbles, like words nobody can read
	if which == 0 and not ink_layer:
		for i in words:
			var t := _luck.randf_range(0.10, 0.95)
			var a := _flow(left, false, 20)
			var b := _flow(right, false, 20)
			var k := int(t * (a.size() - 1))
			var at := a[k].lerp(b[k], _luck.randf_range(0.10, 0.90))
			var knots := [at]
			var lean := _luck.randf_range(-0.9, 0.9)
			var pen_at := Vector2.ZERO
			for bend in _luck.randi_range(4, 13):  # quick handwriting, never the same word
				pen_at += Vector2(_luck.randf_range(-0.6, 2.2), (1.0 if bend % 2 else -1.0) * _luck.randf_range(0.6, 4.4))
				pen_at.y *= 0.62
				knots.append(at + pen_at.rotated(lean))
			var pen := _flow(knots, false, 6)
			var white := Color(1, 0.99, 0.98, 0.9)
			for step in pen.size() - 1:
				draw_line(pen[step], pen[step + 1], white, 0.35 + 0.8 * absf(sin(step * 0.23 + i)), true)
			draw_circle(at + Vector2(_luck.randf_range(-5, 5), _luck.randf_range(-4, 4)), _luck.randf_range(0.4, 1.1), white)
	if which > 0:
		var a := _flow(left, false, 20)
		var b := _flow(right, false, 20)
		for i in words:
			var t := (i + _luck.randf()) / words * 0.86 + 0.10
			var k := int(t * (a.size() - 1))
			var at := a[k].lerp(b[k], _luck.randf_range(0.10, 0.90))
			match which:
				1:  # water: loose ripples, never the same twice
					if not ink_layer:
						for ring in _luck.randi_range(1, 4):
							var from := at + Vector2(_luck.randf_range(-5, 1), ring * _luck.randf_range(1.6, 3.0))
							var far := _luck.randf_range(4, 14)
							_stroke(_flow([from, from + Vector2(far * _luck.randf_range(0.25, 0.6), _luck.randf_range(-2.2, -0.3)), from + Vector2(far, _luck.randf_range(-0.8, 1.0))]), [0.1, _luck.randf_range(0.4, 1.0), 0.1], Color(1, 1, 0.96, _luck.randf_range(0.35, 0.8)))
				2: _maple(at, _luck.randf_range(4.0, 7.5), _luck.randf() * TAU, [Color("f0b84a"), Color("8c2436"), Color("e8d9a0")][i % 3])
				3: pass
	# folds and edges
	for fold: Array in folds:
		_line(fold, 1.0)
	_line(left, 1.7)
	_line(right, 1.7)
	_line(hem, 1.9)


func _left_sleeve() -> void:
	var outer := [Vector2(74, 168), Vector2(59, 196), Vector2(51, 236), Vector2(38, 276), Vector2(30, 312)]
	var inner := [Vector2(84, 178), Vector2(80, 210), Vector2(75, 246), Vector2(70, 284), Vector2(63, 318)]
	_cloth(outer, inner, func(u: float, t: float, at: Vector2) -> Color:
		return PALE.lightened(0.25).lerp(ROSE, clampf(smoothstep(0.55, 1.0, t) * 0.75 + _n.get_noise_2d(u * 60.0, t * 40.0) * 0.6 * t + 0.12 * absf(u - 0.5), 0, 1)))
	_line(outer, 1.2)
	_line(inner, 1.0)
	_line([Vector2(30, 312), Vector2(40, 321), Vector2(52, 316), Vector2(63, 318)], 1.2)
	_line([Vector2(70, 196), Vector2(62, 240), Vector2(50, 308)], 0.8)


func _throat() -> void:
	# neck and throat
	_poly(_flow([Vector2(91, 132), Vector2(106, 134), Vector2(105, 144), Vector2(109, 158), Vector2(122, 168), Vector2(100, 186), Vector2(76, 170), Vector2(89, 158), Vector2(92, 145)], true), SKIN)
	_line([Vector2(106, 143), Vector2(105, 150), Vector2(109, 158)], 0.6, SKIN_LINE)
	_line([Vector2(92, 140), Vector2(91.5, 149), Vector2(87, 159)], 0.6, SKIN_LINE)
	_line([Vector2(101, 166), Vector2(94, 169), Vector2(89, 167)], 0.35, SKIN_LINE)


func _body() -> void:
	_throat()
	[_crossed_top, _petal_top, _side_top, _button_top][which].call()


func _crossed_top() -> void:
	# robe, closed high and crossed
	var left := [Vector2(87, 157), Vector2(74, 168), Vector2(72, 184), Vector2(76, 206)]
	var right := [Vector2(109, 156), Vector2(121, 166), Vector2(121, 184), Vector2(115, 206)]
	var throat := _flow([Vector2(87, 157), Vector2(92, 168), Vector2(99, 177), Vector2(105, 167), Vector2(109, 156), Vector2(121, 166), Vector2(121, 186), Vector2(115, 206), Vector2(96, 209), Vector2(76, 206), Vector2(72, 184), Vector2(74, 168)], true, 6)
	_poly(throat, Color("fbe9e6"))
	_strip([Vector2(78, 186), Vector2(76, 196), Vector2(80, 206)], [2, 8, 4], Color(ROSE, 0.35))
	_strip([Vector2(117, 178), Vector2(118, 192), Vector2(112, 206)], [2, 8, 4], Color(ROSE, 0.35))
	for collar: Array in [[Vector2(110, 156), Vector2(106, 170), Vector2(88, 192)], [Vector2(86, 157), Vector2(91, 171), Vector2(110, 194)]]:
		_ink(collar, [4.6, 5.4, 4.6], WINE)
		_line(_moved(collar, Vector2(-2.6, 0.4)), 0.8)
		_line(_moved(collar, Vector2(2.6, 0.2)), 0.8)
	_line(left, 1.0)
	_line(right, 1.0)
	# high band
	_strip([Vector2(75, 200), Vector2(95, 204), Vector2(116, 199)], [10, 11, 10], Color("7c1030"))
	_line([Vector2(75, 194), Vector2(95, 198), Vector2(116, 193)], 0.8)
	_line([Vector2(75, 206), Vector2(95, 210), Vector2(116, 205)], 1.0)
	for k in 7:
		_dot(Vector2(79 + k * 5.6, 200.6 + sin(k * 0.52) * 3.2), 1.1, GOLD)




## The plain shape under every top, closed at the throat.
func _bodice(top: Color, low: Color) -> void:
	_wash([Vector2(88, 156), Vector2(98, 161), Vector2(108, 155), Vector2(121, 166), Vector2(121, 186), Vector2(115, 208), Vector2(96, 210), Vector2(76, 207), Vector2(72, 184), Vector2(74, 168)], top, low)
	_line([Vector2(88, 156), Vector2(74, 168), Vector2(72, 184), Vector2(76, 207)], 1.0)
	_line([Vector2(108, 155), Vector2(121, 166), Vector2(121, 186), Vector2(115, 207)], 1.0)


## Summer's: a collar cut like lotus petals over a light jacket, sash low and to one side.
func _petal_top() -> void:
	_bodice(Color("f3f6e6"), Color("bfe0cc"))
	for k in 4:
		_line([Vector2(84 + k * 9, 186), Vector2(83 + k * 9.5, 198), Vector2(84 + k * 9, 208)], 0.5, Color("4a8a78"))
	var heart := Vector2(98, 158)
	for k: int in [0, 4, 1, 3, 2]:
		var way := lerpf(PI * 0.98, PI * 0.02, k / 4.0)
		var out := Vector2.from_angle(way) * Vector2(1.0, 1.05)
		var side := out.orthogonal()
		var petal := [heart + side * 5, heart + out * 14 + side * 9, heart + out * 30, heart + out * 14 - side * 9, heart - side * 5]
		_wash(petal, Color("f7c9cf"), Color("e27f98"))
		_line(petal, 1.1, Color("7a2440"))
		_line([heart + out * 8, heart + out * 24], 0.6, Color("7a2440"))
		_dot(heart + out * 32, 1.5, Color("4c9a86"))
	_strip([Vector2(88, 156), Vector2(98, 162), Vector2(108, 155)], [3.4, 3.8, 3.4], Color("2f7f6e"))
	_line([Vector2(88, 158), Vector2(98, 164), Vector2(108, 157)], 0.7)
	_strip([Vector2(75, 205), Vector2(95, 211), Vector2(116, 206)], [12, 13, 12], Color("f3b562"))
	_line([Vector2(75, 199), Vector2(95, 205), Vector2(116, 200)], 0.9)
	_line([Vector2(75, 211), Vector2(95, 217.5), Vector2(116, 212)], 1.0)
	for loop: Array in [[Vector2(82, 207), Vector2(70, 198), Vector2(59, 205), Vector2(67, 215), Vector2(81, 213)], [Vector2(83, 207), Vector2(92, 197), Vector2(103, 201), Vector2(96, 213), Vector2(84, 213)]]:
		_poly(_flow(loop, true), Color("f6c67c"))
		_line(loop, 0.9)
	for tail: Array in [[Vector2(82, 210), Vector2(74, 250), Vector2(80, 296)], [Vector2(82, 210), Vector2(88, 246), Vector2(86, 274)]]:
		_strip(tail, [3, 7, 5], Color("f3b562"))
		_line(_moved(tail, Vector2(2.6, 0)), 0.8)


## Autumn's: a robe folded to one side with a broad brocade edge, and a wide belt.
func _side_top() -> void:
	_bodice(Color("e9b98a"), Color("b5613a"))
	for leaf: Array in [[Vector2(108, 182), 5.0, 0.4], [Vector2(80, 180), 4.4, -0.6], [Vector2(112, 197), 4.0, 1.4]]:
		_maple(leaf[0], leaf[1], leaf[2], Color("e2b04a"))
	_strip([Vector2(89, 154), Vector2(93, 166), Vector2(88, 180)], [4, 5, 4], Color("fbf4e4"))
	var edge := [Vector2(108, 152), Vector2(108, 168), Vector2(96, 186), Vector2(77, 200)]
	_strip(edge, [8, 10, 11, 10], Color("5b1c44"))
	_line(_moved(edge, Vector2(-4, -3)), 0.9)
	_line(_moved(edge, Vector2(4, 4)), 0.9)
	var along := _flow(edge)
	for k in 7:
		_dot(along[3 + k * 4], 1.4, GOLD)
	_strip([Vector2(74, 208), Vector2(95, 213), Vector2(117, 207)], [22, 23, 22], Color("7a2a50"))
	for k in 8:
		var at := Vector2(77 + k * 5.4, 209.5 + sin(k * 0.45) * 3.0)
		_poly(PackedVector2Array([at + Vector2(0, -5), at + Vector2(2.6, 0), at + Vector2(0, 5), at + Vector2(-2.6, 0)]), Color("e0a93a"))
		_dot(at, 0.9, Color("7a2a50"))
	_strip([Vector2(74, 209), Vector2(95, 214), Vector2(117, 208)], [2.4, 2.4, 2.4], Color("c8402c"))
	_line([Vector2(74, 198), Vector2(95, 202.5), Vector2(117, 197)], 1.0)
	_line([Vector2(74, 219), Vector2(95, 224.5), Vector2(117, 218)], 1.1)


## Winter's: a high buttoned collar and white brocade.
func _button_top() -> void:
	_bodice(Color("fdfbf6"), Color("cfd9ee"))
	_strip([Vector2(87, 147), Vector2(98, 152), Vector2(108, 146)], [13, 13, 13], Color("f4efe2"))
	_line([Vector2(87, 141), Vector2(98, 146), Vector2(108, 140)], 1.0)
	_line([Vector2(87, 153), Vector2(98, 158), Vector2(108, 152)], 0.9)
	_line([Vector2(98, 146), Vector2(98, 176), Vector2(97, 208)], 0.9)
	for y: float in [151.0, 170.0, 184.0, 198.0]:
		_strip([Vector2(92, y), Vector2(104, y)], [1.8, 1.8], Color("c8402c"))
		_dot(Vector2(98, y), 2.3, GOLD)
	_strip([Vector2(76, 207), Vector2(96, 210), Vector2(115, 207)], [6, 6, 6], Color("c8a24a"))
	_line([Vector2(76, 210), Vector2(96, 213), Vector2(115, 210)], 0.9)


func _cords() -> void:
	var red := Color("d3182c")
	for cord: Array in [
		[Vector2(97, 205), Vector2(92, 240), Vector2(99, 288), Vector2(91, 338), Vector2(98, 372)],
		[Vector2(97, 205), Vector2(101, 246), Vector2(94, 292), Vector2(104, 344), Vector2(100, 392)],
		[Vector2(97, 205), Vector2(116, 262), Vector2(148, 296), Vector2(176, 292), Vector2(186, 318), Vector2(168, 338)],
		[Vector2(97, 205), Vector2(88, 214), Vector2(84, 206), Vector2(97, 204), Vector2(110, 206), Vector2(107, 215), Vector2(97, 205)],
	]:
		if not ink_layer:
			_brush(_flow(cord, false, 14), [1.0, 0.7, 1.2, 0.7, 0.9], red)
	_dot(Vector2(97, 205), 2.1, red)
	for end: Vector2 in [Vector2(98, 372), Vector2(100, 392)]:
		if not ink_layer:
			for k in 5:
				draw_line(end, end + Vector2(-2.4 + k * 1.2, 11), red, 0.5, true)


func _lady_head(at: Vector2, turn: float) -> void:
	draw_set_transform(_base + at, -turn if which in [1, 3] else turn, Vector2(-1 if which in [1, 3] else 1, 1))  # two of them look the other way
	# hair behind: a great loose cloud and coils, wet and black
	_poly(_flow([Vector2(-19, 15), Vector2(-24, 0), Vector2(-22, -18), Vector2(-10, -31), Vector2(6, -32), Vector2(18, -23), Vector2(21, -7), Vector2(18, 7), Vector2(8, 4), Vector2(-6, 14)], true), INK_BLACK)
	var coils: Array = [
		[[Vector2(-15, -40), Vector2(19, 13), -0.5], [Vector2(5, -42), Vector2(14, 11), 0.35], [Vector2(-31, -26), Vector2(11, 8), 0.8]],
		[[Vector2(-27, -20), Vector2(12, 15), 0.3], [Vector2(24, -24), Vector2(10, 13), -0.3], [Vector2(-3, -34), Vector2(15, 8), 0.0]],
		[[Vector2(-4, -44), Vector2(12, 19), -0.12], [Vector2(-14, -34), Vector2(12, 9), 0.3], [Vector2(8, -34), Vector2(10, 8), -0.3]],
		[[Vector2(-8, -39), Vector2(17, 11), 0.15], [Vector2(12, -36), Vector2(11, 9), 0.5]],
	][which]
	for coil: Array in coils:
		_oval(coil[0], coil[1], coil[2], INK_BLACK)
		_combed(coil[0], coil[1], coil[2])
	# face
	var face: Array = [
		[Vector2(-12, -12), Vector2(-2, -20), Vector2(10, -17), Vector2(14.6, -6), Vector2(14.4, 3), Vector2(11.4, 12), Vector2(5.6, 19.4), Vector2(1.4, 20.8), Vector2(-6, 16.5), Vector2(-12, 6)],
		[Vector2(-13, -12), Vector2(-2, -20), Vector2(11, -17), Vector2(16, -7), Vector2(16, 3), Vector2(13.6, 11), Vector2(8.6, 16.6), Vector2(3, 18.2), Vector2(-5, 15.8), Vector2(-12.6, 7)],
		[Vector2(-11, -12), Vector2(-2, -21), Vector2(8.6, -18), Vector2(12.4, -7), Vector2(12.0, 4), Vector2(9.0, 14), Vector2(4.2, 22), Vector2(0.8, 23.4), Vector2(-5.5, 18.5), Vector2(-11, 7)],
		[Vector2(-13, -11), Vector2(-2, -20), Vector2(11, -17), Vector2(15.2, -7), Vector2(15, 2.5), Vector2(12.4, 11), Vector2(7.8, 17.4), Vector2(3, 19.6), Vector2(-4.6, 16.4), Vector2(-12.4, 6)],
	][which]
	_poly(_flow(face, true), Color("fdf1e6"))
	_glow(Vector2(-4.5, 7.5), 7.5, Color("ec8f8f", 0.55))
	_glow(Vector2(12, 6.5), 4.0, Color("ec8f8f", 0.5))
	_line(face.slice(3, 10), 0.75, SKIN_LINE)
	_hairline()
	for k in 16:  # combed strands, each its own length
		var s := _luck.randf_range(0, 13)
		_strand([Vector2(3 - s * 0.4, -24 - s * 0.25), Vector2(-9 - s * 0.7, -16 + s * 0.2), Vector2(-13 - s * 0.55, -2 + _luck.randf_range(-4, 4)), Vector2(-12 - s * 0.5, _luck.randf_range(4, 14))])
		if k % 2:
			_strand([Vector2(6 + s * 0.3, -25), Vector2(14 + s * 0.35, -17), Vector2(16.4 + s * 0.25, _luck.randf_range(-9, 0))])
	_line([Vector2(-13, 14), Vector2(-15, 24), Vector2(-11, 34), Vector2(-14, 44)], 0.8, INK_BLACK)  # a loose lock
	_line([Vector2(-15, 14), Vector2(-18, 22), Vector2(-15, 30)], 0.5, INK_BLACK)
	_line([Vector2(17, 4), Vector2(18, 12), Vector2(15.6, 18)], 0.5, INK_BLACK)
	_features()
	match which:
		0: _peony(Vector2(-20, -24))
		1:  # a lotus and its bud
			_lotus(Vector2(-10, -36), 15.0)
			_ink([Vector2(18, -26), Vector2(25, -36), Vector2(24, -44)], [0.8, 4.4, 0.4], Color("ee9fb4"))
		2:  # gold pins and maple leaves
			for pin: Array in [[Vector2(-20, -30), Vector2(-36, -38)], [Vector2(12, -32), Vector2(28, -42)]]:
				_ink(pin, [1.6, 1.2], GOLD)
				_dot(pin[1], 2.2, Color("c8402c"))
				for k in 4:
					_dot(pin[1] + Vector2(0, 4 + k * 3), 1.0, GOLD)
			_maple(Vector2(-13, -25), 8.5, -0.5, Color("d2452a"))
			_maple(Vector2(2, -30), 6.5, 0.4, Color("e58a2a"))
		3:  # white plum
			for spot: Vector3 in [Vector3(-18, -27, 7), Vector3(-7, -33, 6), Vector3(-25, -18, 5), Vector3(4, -34, 4.4)]:
				_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("fdf6f2"), Color("d2365a"))
	_ink([Vector2(-13, 15), Vector2(-13, 20)], [0.4, 0.4], GOLD)
	_dot(Vector2(-13, 22.5), 1.7, Color("4c9a86"))
	draw_set_transform(_base)


## How the hair falls round the face: parted in the middle, a fringe, swept from one
## side, or smooth with a peak and long sidelocks.
func _hairline() -> void:
	match which:
		0:
			_poly(_flow([Vector2(5, -21), Vector2(-4, -15), Vector2(-9.5, -5), Vector2(-10.5, 7), Vector2(-14, 16), Vector2(-20, 11), Vector2(-22, -8), Vector2(-14, -23), Vector2(0, -28)], true), INK_BLACK)
			_poly(_flow([Vector2(4, -21), Vector2(11, -15), Vector2(14, -6), Vector2(15.6, 5), Vector2(19.5, 3), Vector2(20, -10), Vector2(14, -23), Vector2(6, -27)], true), INK_BLACK)
		1:  # parted, the front locks curving off her brow like curtains
			_poly(_flow([Vector2(6, -21), Vector2(1.5, -14.5), Vector2(-6, -9.5), Vector2(-11, -3), Vector2(-12, 9), Vector2(-17, 12), Vector2(-21, -6), Vector2(-13, -23), Vector2(1, -28)], true), INK_BLACK)
			_poly(_flow([Vector2(5, -21), Vector2(9.5, -15), Vector2(14, -9.5), Vector2(16, -2), Vector2(16.6, 6), Vector2(20.5, 2), Vector2(20, -12), Vector2(14, -23), Vector2(6, -27)], true), INK_BLACK)
			for k in 7:  # a few soft wisps on the forehead
				var x := _luck.randf_range(-7, 3)
				_fine([Vector2(4, -18), Vector2(x * 0.6 + 1, -13.5), Vector2(x - 2, -9 + absf(x) * 0.25)], [0.5, 0.4, 0.05], HAIR)
			for k in 4:
				_fine([Vector2(6.5, -18), Vector2(10 + k * 0.7, -13), Vector2(13.4 + k * 0.6, -8 + k)], [0.5, 0.4, 0.05], HAIR)
		2:
			_poly(_flow([Vector2(-8, -21), Vector2(2, -17), Vector2(9, -10), Vector2(12.4, -1), Vector2(13, 9), Vector2(17.5, 6), Vector2(19, -9), Vector2(13, -23), Vector2(0, -28)], true), INK_BLACK)
			_poly(_flow([Vector2(-6, -21), Vector2(-9.4, -10), Vector2(-9.6, 2), Vector2(-12, 14), Vector2(-19, 13), Vector2(-21, -6), Vector2(-15, -22)], true), INK_BLACK)
		3:  # drawn softly back in two wings, a thin lock by each ear
			_poly(_flow([Vector2(5.5, -20.5), Vector2(-3, -16.5), Vector2(-9.6, -8.5), Vector2(-11.6, 1), Vector2(-12.6, 10), Vector2(-18, 10), Vector2(-21, -8), Vector2(-12, -24), Vector2(4, -28)], true), INK_BLACK)
			_poly(_flow([Vector2(4.5, -20.5), Vector2(10.5, -15.5), Vector2(14, -7.5), Vector2(15.4, 1), Vector2(19, 0), Vector2(20, -12), Vector2(13, -24), Vector2(4, -27)], true), INK_BLACK)
			for x: float in [-13.6, 16.4]:
				_strip([Vector2(x, 0), Vector2(x + 1.0, 11), Vector2(x - 0.8, 24)], [3.2, 2.0, 0.3], INK_BLACK)
				for k in 3:
					_fine([Vector2(x + k * 0.5, 4), Vector2(x + 1.2, 14), Vector2(x - 1.4 + k, 25 + k * 2)], [0.5, 0.3, 0.05], HAIR)


func _features() -> void:
	match which:
		0:  # shy: eyes lowered, a beauty spot
			for eye: Array in [[Vector2(-1.6, 2.2), 4.6], [Vector2(9.4, 1.8), 3.4]]:
				_lowered(eye[0], eye[1])
				_kind_brow(eye[0], eye[1] * 0.85, -1.0 if eye[0].x < 3 else 1.0, 6.6, 0.6)
			_kind_nose(Vector2(5.4, 9.4), 1.0)
			_kind_lips(Vector2(4.9, 14.0), 2.1, Color("d23a48"))
			_dot(Vector2(-0.6, 9.4), 0.55, SKIN_LINE)
		1:  # a sunny young face, gently smiling at her flower
			var shade := Color("f0988c")
			_kind_eye(Vector2(-1.4, 2.0), 3.7, -1.0, 0.95, Vector2(0.35, 0.15), shade)
			_kind_eye(Vector2(9.8, 1.8), 3.0, 1.0, 0.95, Vector2(0.35, 0.15), shade)
			_kind_brow(Vector2(-1.4, 2.0), 3.7, -1.0, 5.2, 0.85)
			_kind_brow(Vector2(9.8, 1.8), 3.0, 1.0, 5.2, 0.75)
			_kind_nose(Vector2(5.8, 8.2), 1.0)
			_kind_lips(Vector2(5.4, 12.4), 2.1, Color("e0676c"))
			for k in 3:
				_oval(Vector2(4.6, -6.6) + Vector2((k - 1) * 1.1, absf(k - 1) * 0.5), Vector2(0.55, 1.25), (k - 1) * 0.5, Color("e2577a"))
		2:  # wistful: eyes closed over plum shadow, long face
			for eye: Array in [[Vector2(-1.8, 2.8), 4.8], [Vector2(8.0, 2.5), 3.4]]:
				if not ink_layer:
					_glow(eye[0] + Vector2(0, -1.4), eye[1] * 0.9, Color("b86a94", 0.5))
				_lowered(eye[0], eye[1])
			_kind_brow(Vector2(-1.8, 2.8), 4.0, -1.0, 6.4, 0.6)
			_kind_brow(Vector2(8.0, 2.5), 2.9, 1.0, 6.4, 0.55)
			_kind_nose(Vector2(4.6, 11.0), 1.0)
			_kind_lips(Vector2(4.0, 16.2), 1.9, Color("b0405e"))
			_oval(Vector2(4.4, -11.5), Vector2(1.0, 2.2), 0.0, GOLD)
			_dot(Vector2(4.4, -7.8), 0.7, Color("c8402c"))
		3:  # quiet and warm, eyes resting on the snow, cheeks pink with cold
			var shade := Color("e58fa0")
			_glow(Vector2(6.0, 8.0), 2.4, Color("f0a0a0", 0.4))
			_kind_eye(Vector2(-1.5, 2.4), 3.7, -1.0, 0.68, Vector2(0.1, 0.3), shade)
			_kind_eye(Vector2(9.0, 2.2), 2.95, 1.0, 0.68, Vector2(0.1, 0.3), shade)
			_kind_brow(Vector2(-1.5, 2.4), 3.8, -1.0, 5.8, 0.65)
			_kind_brow(Vector2(9.0, 2.2), 3.0, 1.0, 5.8, 0.6)
			_kind_nose(Vector2(5.4, 9.2), 1.0)
			_kind_lips(Vector2(4.9, 13.4), 1.85, Color("cf3f50"))
			_flower(Vector2(4.4, -7.6), 1.9, 0.3, Color("dd5468"), Color("d6304a"))


func _nose(low: float) -> void:
	_ink([Vector2(6.0, 2.0), Vector2(7.7, low), Vector2(5.5, low + 1.3)], [0.08, 0.32, 0.4], SKIN_LINE)


func _brow(e: Vector2, w: float, from: float, top: float, to: float, wide: float) -> void:
	_ink([e + Vector2(-w * 1.15, from), e + Vector2(0, top), e + Vector2(w * 1.2, to)], [0.15, wide, 0.12], Color("2a2022"))


func _lips(at: Vector2, w: float, h: float, smile: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		_oval(at + Vector2(side * w * 0.42, -h * 0.35), Vector2(w * 0.58, h * 0.8), side * 0.25, color)
	_oval(at + Vector2(0, h * 0.75), Vector2(w * 0.7, h), 0.0, color.lightened(0.14))
	_ink([at + Vector2(-w * 1.05, -smile), at + Vector2(0, h * 0.18), at + Vector2(w * 1.05, -smile)], [0.12, 0.35, 0.12], Color("2a1016"))


func _lowered(e: Vector2, w: float) -> void:
	_ink([e + Vector2(-w, -0.9), e + Vector2(-w * 0.3, 0.9), e + Vector2(w * 0.5, 0.9), e + Vector2(w * 1.05, -0.7)], [0.2, 0.7, 0.9, 0.25], HAIR)
	_ink([e + Vector2(-w * 0.8, -2.5), e + Vector2(0, -2.9), e + Vector2(w * 0.9, -2.1)], [0.1, 0.35, 0.1], SKIN_LINE)


func _open(e: Vector2, w: float, tall: float, look: Vector2) -> void:
	_poly(_flow([e + Vector2(-w, 0.3), e + Vector2(-w * 0.2, -tall * 0.75), e + Vector2(w * 0.95, -0.2), e + Vector2(0, tall * 0.55)], true, 5), Color("fffdf8"))
	_ink([e + look + Vector2(0, -tall * 0.28), e + look + Vector2(0, tall * 0.22)], [tall * 0.85, tall * 0.85], HAIR)
	_dot(e + look + Vector2(0.45, -0.6), 0.4, Color.WHITE)
	_ink([e + Vector2(-w, 0.4), e + Vector2(-w * 0.2, -tall * 0.8), e + Vector2(w * 1.05, -0.3)], [0.3, 1.0, 0.4], HAIR)
	_ink([e + Vector2(-w * 0.6, tall * 0.45), e + Vector2(0, tall * 0.62), e + Vector2(w * 0.7, tall * 0.35)], [0.1, 0.3, 0.1], SKIN_LINE)


func _strand(points: Array) -> void:
	if not ink_layer:
		_brush(_flow(points), [0.06, _luck.randf_range(0.25, 0.6), 0.06], Color("8d8a96", _luck.randf_range(0.2, 0.5)))


func _fan() -> void:
	var middle := Vector2(157, 150)
	_strip([middle + Vector2(-5, 26), Vector2(147, 190), Vector2(142, 214)], [2.2, 2.2, 2.0], Color("7a4a2a"))
	_oval(middle, Vector2(26, 27), 0.0, Color("f3ead2"))
	if not ink_layer:
		_glow(middle + Vector2(8, 10), 20, Color("b7cfc0", 0.5))
		for branch: Array in [[Vector2(136, 164), Vector2(152, 156), Vector2(166, 142), Vector2(176, 136)], [Vector2(154, 155), Vector2(156, 144), Vector2(151, 134)]]:
			_brush(_flow(branch), [1.6, 1.2, 0.4], Color("5b4030"))
	for spot: Vector3 in [Vector3(166, 142, 5), Vector3(152, 135, 4.2), Vector3(156, 153, 4.6), Vector3(174, 136, 3.4)]:
		_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("ee7f98"), WINE)
	var rim := []
	for k in 13:
		rim.append(middle + Vector2.from_angle(TAU * k / 12.0 + 1.9) * Vector2(26, 27))
	_line(rim, 1.5)
	if not ink_layer:
		_brush(_flow([Vector2(142, 214), Vector2(145, 226), Vector2(141, 236)]), [0.8, 0.8, 0.8], Color("d3182c"))
		for k in 5:
			draw_line(Vector2(141, 236), Vector2(138 + k * 1.6, 250), Color("d3182c"), 0.6, true)


func _grip() -> void:
	# fingers round the handle, forearm showing out of the wide sleeve
	_poly(_flow([Vector2(136, 206), Vector2(139, 197), Vector2(146, 191), Vector2(152, 192), Vector2(153, 197), Vector2(150, 204), Vector2(145, 211), Vector2(141, 222), Vector2(131, 219)], true), SKIN)
	_line([Vector2(133, 214), Vector2(138, 198), Vector2(146, 191), Vector2(152, 192), Vector2(153, 198), Vector2(148, 207), Vector2(143, 218)], 0.65, SKIN_LINE)
	for k in 3:
		_line([Vector2(144, 195.5 + k * 3.2), Vector2(149, 194.8 + k * 3.2), Vector2(152.6, 196.6 + k * 3.0)], 0.5, SKIN_LINE)
	_ink([Vector2(132, 214), Vector2(138, 217), Vector2(143, 217.5)], [1.6, 1.8, 1.6], Color("4c9a86"))


func _right_arm() -> void:
	_grip()
	var upper := [Vector2(116, 164), Vector2(128, 188), Vector2(133, 212), Vector2(144, 218), Vector2(155, 236), Vector2(163, 268), Vector2(160, 296)]
	var lower := [Vector2(110, 178), Vector2(112, 204), Vector2(116, 230), Vector2(122, 244), Vector2(130, 262), Vector2(136, 284), Vector2(141, 304)]
	_cloth(lower, upper, func(u: float, t: float, at: Vector2) -> Color:
		return PALE.lightened(0.25).lerp(ROSE, clampf(smoothstep(0.5, 1.0, t) * 0.8 + _n.get_noise_2d(u * 60.0 + 200.0, t * 40.0) * 0.65 * t + 0.1 * u, 0, 1)))
	_line(upper, 1.3)
	_line(lower, 1.1)
	_line([Vector2(141, 304), Vector2(148, 307), Vector2(154, 299), Vector2(160, 296)], 1.2)
	_line([Vector2(120, 196), Vector2(128, 226), Vector2(140, 246), Vector2(150, 296)], 0.9)
	_line([Vector2(131, 216), Vector2(142, 236), Vector2(152, 264)], 0.7)




## Short bell sleeves with a wavy edge, forearms bare but for bangles.
func _bell_sleeves() -> void:
	_poly(_flow([Vector2(135, 214), Vector2(145, 216), Vector2(150, 238), Vector2(144, 250), Vector2(134, 244)], true), SKIN)
	_line([Vector2(135, 216), Vector2(135, 232), Vector2(138, 244)], 0.6, SKIN_LINE)
	_line([Vector2(145, 218), Vector2(149, 236)], 0.6, SKIN_LINE)
	_grip()
	_poly(_flow([Vector2(54, 246), Vector2(66, 248), Vector2(60, 280), Vector2(54, 316), Vector2(44, 316), Vector2(48, 280)], true), SKIN)
	_line([Vector2(55, 250), Vector2(48, 280), Vector2(44, 314)], 0.65, SKIN_LINE)
	_line([Vector2(66, 250), Vector2(60, 282), Vector2(54, 314)], 0.65, SKIN_LINE)
	for y: float in [300.0, 305.0]:
		_strip([Vector2(45, y), Vector2(51, y + 1.6), Vector2(57, y)], [2, 2.4, 2], Color("4c9a86") if y > 302.0 else GOLD)
	for arm: Array in [
		[[Vector2(75, 167), Vector2(58, 194), Vector2(42, 230), Vector2(34, 256)], [Vector2(84, 182), Vector2(82, 212), Vector2(80, 238), Vector2(78, 258)]],
		[[Vector2(111, 180), Vector2(113, 208), Vector2(118, 236), Vector2(122, 258)], [Vector2(117, 166), Vector2(136, 188), Vector2(156, 216), Vector2(168, 240)]],
	]:
		_cloth(arm[0], arm[1], func(u: float, t: float, _at: Vector2) -> Color:
			return Color("eef6ea").lerp(ROSE, clampf(smoothstep(0.35, 1.0, t) * 0.8 + _n.get_noise_2d(u * 50.0, t * 30.0) * 0.6 * t, 0, 1)))
		_line(arm[0], 1.2)
		_line(arm[1], 1.2)
		var from: Vector2 = arm[0][3]
		var to: Vector2 = arm[1][3]
		var hem := []
		for k in 9:
			hem.append(from.lerp(to, k / 8.0) + Vector2(0, 5.0 if k % 2 else -1.0))
		_strip(hem, [5, 5, 5], Color("f3b562"))
		_line(hem, 1.0)
		_line(_moved(hem, Vector2(0, 3)), 1.1)
		for k in 2:
			_line([(arm[0][1] as Vector2).lerp(arm[1][1], 0.35 + k * 0.3), (arm[0][2] as Vector2).lerp(arm[1][2], 0.35 + k * 0.3), (arm[0][3] as Vector2).lerp(arm[1][3], 0.35 + k * 0.3)], 0.8)


## Long petals of silk over the skirt.
func _petal_skirt() -> void:
	for petal: Array in [[Vector2(78, 212), Vector2(40, 330), -16.0], [Vector2(114, 212), Vector2(158, 326), 16.0], [Vector2(86, 212), Vector2(72, 352), -4.0], [Vector2(107, 212), Vector2(130, 350), 5.0], [Vector2(97, 212), Vector2(101, 372), 0.0]]:
		var top: Vector2 = petal[0]
		var tip: Vector2 = petal[1]
		var side := (tip - top).normalized().orthogonal() * 21.0
		var shape := [top - side * 0.35, top.lerp(tip, 0.5) - side, top.lerp(tip, 0.84) - side * 0.62, tip, top.lerp(tip, 0.84) + side * 0.62, top.lerp(tip, 0.5) + side, top + side * 0.35]
		_wash(shape, Color("dff0df"), Color("58b39c"))
		shape.append(shape[0])
		_line(shape, 1.2)
		for k in 3:
			_line([top, top.lerp(tip, 0.5) + side * (k - 1) * 0.45, tip.lerp(top, 0.08)], 0.55, Color("2f7a68"))


func _near_ribbons() -> void:
	_dry([Vector2(147, 268), Vector2(154, 312), Vector2(140, 356), Vector2(104, 388), Vector2(68, 384), Vector2(50, 398), Vector2(36, 430), Vector2(12, 448)], [1.0, 9.0, 11.0, 6.0, 10.0, 5.0, 8.0, 1.0], INK_BLACK, 0.78)
	_dry([Vector2(152, 270), Vector2(166, 320), Vector2(156, 376), Vector2(168, 420), Vector2(190, 446)], [1.5, 8.0, 5.0, 9.0, 2.0], INK_BLACK, 0.68)
	_dry([Vector2(48, 252), Vector2(34, 290), Vector2(38, 330), Vector2(20, 360)], [1.0, 8.0, 5.0, 0.8], INK_BLACK, 0.62)


func _ground() -> void:
	_dry([Vector2(2, 494), Vector2(60, 498), Vector2(120, 494), Vector2(196, 499)], [2.0, 9.0, 7.0, 1.0], Color("4b464c"), 0.42)
	_dry([Vector2(30, 503), Vector2(90, 505), Vector2(150, 502)], [1.0, 5.0, 0.5], Color("6a6468"), 0.3)


func _peony(heart: Vector2) -> void:
	for k in 9:
		_ink([Vector2(-8 + k * 1.8, -27), Vector2(-6 + k * 2.4, -31 - (k % 3)), Vector2(-5 + k * 3.0, -34 - (k % 2) * 3)], [0.6, 1.5, 0.2], Color("5f9a78").lightened(0.1 * (k % 3)))
	for ring in 3:
		for k in 8 - ring * 2:
			var way := Vector2.from_angle(TAU * k / (8 - ring * 2) + ring * 0.5 + _luck.randf_range(-0.2, 0.2))
			var big := 7.2 - ring * 1.9
			_oval(heart + way * (9.0 - ring * 3.4), Vector2(big, big * 0.82), way.angle(), Color("f4a3b4").lerp(Color("c4123c"), clampf(ring * 0.32 + _luck.randf_range(-0.12, 0.3), 0, 1)))
	for k in 9:
		_dot(heart + Vector2.from_angle(k * 0.7) * _luck.randf_range(0.5, 2.6), 0.8, Color("f0c040"))


func _lotus(at: Vector2, big: float) -> void:
	for ring in 2:
		for k in 7 - ring * 2:
			var way := lerpf(-PI * 0.97, -PI * 0.03, k / float(6 - ring * 2))
			var out := Vector2.from_angle(way) * Vector2(1.0, 0.9)
			var long := big * (1.0 - ring * 0.2)
			var petal := [at, at + out.rotated(-0.32) * long * 0.62, at + out * long, at + out.rotated(0.32) * long * 0.62]
			_poly(_flow(petal, true, 5), Color("f9d9dc").lerp(Color("e8698c"), clampf(0.25 + ring * 0.2 + _luck.randf_range(-0.2, 0.3), 0, 1)))
			_line([petal[0], petal[1], petal[2], petal[3], petal[0]], big * 0.05, Color("8f2a4a"))
	_oval(at + Vector2(0, -big * 0.16), Vector2(big * 0.2, big * 0.12), 0.0, Color("d9c04a"))


func _maple(at: Vector2, big: float, turn: float, color: Color) -> void:
	for k in 5:
		var out := Vector2.from_angle(turn - PI / 2 + (k - 2) * 0.72)
		var long: float = big * [0.62, 0.9, 1.0, 0.9, 0.62][k]
		_poly(_flow([at, at + out.rotated(-0.34) * long * 0.55, at + out * long, at + out.rotated(0.34) * long * 0.55], true, 4), color.lerp(Color("f0b040"), _luck.randf() * 0.35))
		_line([at, at + out * long * 0.85], big * 0.05, color.darkened(0.45))
	_line([at, at - Vector2.from_angle(turn - PI / 2) * big * 0.7], big * 0.08, color.darkened(0.45))


## Summer: a lotus leaf for a parasol.
func _summer() -> void:
	_ground()
	_far_ribbons()
	var stem := [Vector2(150, 212), Vector2(142, 150), Vector2(136, 98), Vector2(122, 58)]
	_strip(stem, [3.4, 3.0, 2.8, 2.4], Color("5f9a5c"))
	_line(_moved(stem, Vector2(1.4, 0)), 0.9)
	_gown([Vector2(76, 200), Vector2(74, 240), Vector2(68, 290), Vector2(66, 340), Vector2(54, 392), Vector2(34, 440), Vector2(10, 472), Vector2(-2, 488)],
		[Vector2(115, 200), Vector2(120, 236), Vector2(127, 284), Vector2(121, 336), Vector2(112, 390), Vector2(120, 440), Vector2(136, 472), Vector2(152, 486)], [
		[Vector2(86, 212), Vector2(82, 290), Vector2(76, 370), Vector2(54, 440), Vector2(24, 484)],
		[Vector2(97, 214), Vector2(100, 290), Vector2(92, 370), Vector2(78, 440), Vector2(62, 488)],
		[Vector2(106, 212), Vector2(115, 290), Vector2(103, 372), Vector2(102, 440), Vector2(108, 486)]], 26)
	_petal_skirt()
	_body()
	_lady_head(Vector2(96, 122), 0.16)
	# the great leaf, seen from below and one side
	var middle := Vector2(112, 52)
	var rim := []
	for k in 16:
		rim.append(middle + Vector2.from_angle(TAU * k / 16.0) * Vector2(70, 25) * (1.0 + 0.09 * sin(k * 2.6)) + Vector2(0, 5.0 * sin(k * 1.9)))
	_poly(_flow(rim, true, 6), Color("5d9e74"))
	for k in 16:
		_strip([middle + Vector2(4, 4), middle.lerp(rim[k], 0.55), middle.lerp(rim[k], 0.95)], [1.0, 8.0, 3.0], Color(Color("2f6e58") if k % 2 else Color("a9cf95"), 0.35))
		_line([middle + Vector2(4, 4), middle.lerp(rim[k], 0.5) + Vector2(0, -1.5), middle.lerp(rim[k], 0.97)], 0.9, Color("1f4a3c"))
	rim.append(rim[0])
	_line(rim.slice(0, 9), 1.8, Color("1f4a3c"))
	_line(rim.slice(8, 17), 1.5, Color("1f4a3c"))
	# the other hand trails a cut lotus
	_bell_sleeves()
	_hand(Vector2(47, 318), 1.9, 1.3)
	var cut := [Vector2(48, 316), Vector2(34, 340), Vector2(26, 372)]
	_strip(cut, [2.2, 2.2, 2.0], Color("5f9a5c"))
	_line(cut, 0.8)
	_lotus(Vector2(24, 392), 26.0)


## Autumn: kneeling with her pipa under a ring of moon.
func _autumn() -> void:
	var moon := []
	for k in 26:
		moon.append(Vector2(112, 150) + Vector2.from_angle(-2.4 + TAU * k / 24.0) * 88.0)
	if not ink_layer and not in_a_group:
		_dot(Vector2(112, 150), 84, Color("f6dc92", 0.5))
		_brush(_flow(moon), [1.0, 4.0, 2.0, 4.0, 1.0], Color("e3b341", 0.95))
	_base = Vector2(2, 136)
	draw_set_transform(_base)
	_dry([Vector2(-6, 332), Vector2(60, 337), Vector2(130, 332), Vector2(200, 338)], [2.0, 9.0, 7.0, 1.0], Color("4b464c"), 0.42)
	_gown([Vector2(77, 200), Vector2(70, 222), Vector2(42, 246), Vector2(14, 270), Vector2(0, 296), Vector2(-4, 322)],
		[Vector2(115, 200), Vector2(124, 220), Vector2(154, 240), Vector2(180, 264), Vector2(194, 292), Vector2(200, 318)], [
		[Vector2(84, 212), Vector2(68, 244), Vector2(34, 284), Vector2(16, 322)],
		[Vector2(92, 214), Vector2(86, 254), Vector2(66, 294), Vector2(56, 326)],
		[Vector2(100, 214), Vector2(106, 256), Vector2(112, 296), Vector2(108, 326)],
		[Vector2(108, 212), Vector2(128, 246), Vector2(156, 286), Vector2(164, 324)]], 34)
	_body()
	_lady_head(Vector2(103, 124), 0.32)
	# the pipa across her lap
	var way := Vector2(66, -92).normalized()
	var side := way.orthogonal()
	var foot := Vector2(84, 238)
	var shape := []
	for p: Vector2 in [Vector2(-22, 6), Vector2(-24, 26), Vector2(-14, 52), Vector2(-5, 76), Vector2(-4, 118), Vector2(4, 118), Vector2(5, 76), Vector2(14, 52), Vector2(24, 26), Vector2(22, 6), Vector2(0, -3)]:
		shape.append(foot + side * p.x + way * p.y)
	_poly(_flow(shape, true, 8), Color("a8713a"))
	_strip([foot + way * 6 - side * 9, foot + way * 34 - side * 9, foot + way * 66 - side * 2], [6, 13, 4], Color("d9a45c", 0.7))
	shape.append(shape[0])
	_line(shape, 1.6, Color("2e170c"))
	for k in 4:
		_line([foot + way * 14 + side * (k - 1.5) * 3.4, foot + way * 116 + side * (k - 1.5) * 1.5], 0.4, Color("2e170c"))
		_strip([foot + way * (102 + k * 5) - side * 9, foot + way * (102 + k * 5) + side * 9], [2.2, 2.2], Color("4a2a18"))
	for k in 6:
		_line([foot + way * (46 + k * 9) - side * (9 - k), foot + way * (46 + k * 9) + side * (9 - k)], 0.7, Color("2e170c"))
	_strip([foot + way * 14 - side * 9, foot + way * 14 + side * 9], [3, 3], Color("4a2a18"))
	_flower(foot + way * 30 + side * 13, 5.0, 0.4, Color("f3dfb6"), Color("c8402c"))
	# hands on the strings and on the neck
	_hand(Vector2(94, 217), -0.15, 1.35)
	_robe([Vector2(74, 168), Vector2(60, 186), Vector2(52, 212), Vector2(58, 232), Vector2(76, 234), Vector2(92, 226), Vector2(92, 210), Vector2(82, 200), Vector2(84, 180)], PALE.lightened(0.2), ROSE)
	_robe([Vector2(64, 226), Vector2(80, 232), Vector2(92, 224), Vector2(94, 244), Vector2(82, 274), Vector2(64, 266)], PALE, ROSE)
	_ink([Vector2(91, 210), Vector2(94, 226), Vector2(93, 246), Vector2(82, 274)], [2.6, 4.0, 4.0, 2.6], WINE)
	_hand(Vector2(132, 164), -1.0, 1.3)
	_robe([Vector2(116, 166), Vector2(128, 186), Vector2(136, 182), Vector2(128, 166), Vector2(140, 160), Vector2(152, 178), Vector2(158, 214), Vector2(148, 238), Vector2(130, 220), Vector2(114, 202)], PALE.lightened(0.2), ROSE)
	_ink([Vector2(128, 166), Vector2(140, 160)], [3.6, 3.6], WINE)
	_line([Vector2(134, 186), Vector2(144, 204), Vector2(146, 232)], 1.0)
	_dry([Vector2(56, 232), Vector2(30, 244), Vector2(20, 276), Vector2(-6, 300), Vector2(4, 326)], [1.0, 7.0, 9.0, 6.0, 1.0], INK_BLACK, 0.74)
	_dry([Vector2(152, 236), Vector2(168, 262), Vector2(162, 292), Vector2(184, 316)], [1.0, 8.0, 6.0, 1.0], INK_BLACK, 0.7)
	draw_set_transform(Vector2.ZERO)
	for leaf: Array in [[Vector2(30, 120), 11.0, 0.6], [Vector2(182, 214), 9.0, -0.7], [Vector2(24, 262), 8.0, 1.8], [Vector2(172, 74), 10.0, 0.2], [Vector2(60, 60), 7.0, 2.4], [Vector2(150, 474), 9.0, 1.2], [Vector2(38, 480), 8.0, -0.4]]:
		_maple(leaf[0], leaf[1], leaf[2], Color("d2452a") if leaf[1] > 8.5 else Color("e08a2e"))


## Winter: a fur-edged cloak, a red umbrella, and snow.
func _winter() -> void:
	_ground()
	var pole := [Vector2(132, 226), Vector2(124, 150), Vector2(112, 40)]
	_strip(pole, [2.8, 2.8, 2.4], Color("6b4329"))
	_line(_moved(pole, Vector2(1.3, 0)), 0.8)
	_gown([Vector2(78, 200), Vector2(72, 300), Vector2(62, 400), Vector2(46, 460), Vector2(34, 486)], [Vector2(115, 200), Vector2(126, 300), Vector2(136, 400), Vector2(154, 460), Vector2(170, 484)], [
		[Vector2(90, 300), Vector2(86, 400), Vector2(66, 484)], [Vector2(104, 300), Vector2(106, 400), Vector2(110, 488)]], 0)
	for k in 9:  # sharp pleats
		_line([Vector2(84 + k * 3.4, 214), Vector2(80 + k * 5.0, 330), Vector2(66 + k * 8.0, 484)], 0.7, Color("33466f"))
	for spot: Vector3 in [Vector3(60, 474, 5.2), Vector3(70, 466, 7.4), Vector3(78, 477, 3.6), Vector3(97, 471, 6.2), Vector3(116, 478, 4.2), Vector3(125, 467, 7.0), Vector3(134, 476, 5.0), Vector3(141, 463, 3.2), Vector3(88, 456, 3.0)]:
		_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("f6c2cc"), Color("c8273f"))
	_body()
	# the cloak, open down the front
	for flap: Array in [
		[[Vector2(82, 158), Vector2(62, 190), Vector2(50, 256), Vector2(40, 330), Vector2(30, 400), Vector2(20, 446)], [Vector2(90, 164), Vector2(82, 200), Vector2(84, 260), Vector2(80, 330), Vector2(80, 400), Vector2(76, 456)]],
		[[Vector2(108, 163), Vector2(114, 200), Vector2(118, 260), Vector2(122, 330), Vector2(124, 400), Vector2(130, 456)], [Vector2(116, 158), Vector2(140, 188), Vector2(154, 256), Vector2(164, 330), Vector2(174, 400), Vector2(184, 444)]],
	]:
		_cloth(flap[0], flap[1], func(u: float, t: float, _at: Vector2) -> Color:
			var fold := _n.get_noise_2d(u * 42.0 + 300.0, t * 24.0)
			return Color("5d86c6").lerp(Color("14245c"), clampf(0.42 + fold * 1.1 + smoothstep(0.5, 1.0, t) * 0.4 + 0.3 * absf(u - 0.5), 0, 1)))
		_line(flap[0], 1.6)
		_line(flap[1], 1.6)
		for k in 3:
			var fold := []
			for i in 6:
				fold.append((flap[0][i] as Vector2).lerp(flap[1][i], 0.25 + k * 0.25))
			_line(fold.slice(1), 1.0)
	if not ink_layer:
		for i in 30:  # gold clouds, birds and sparks scattered through the weave
			var t := _luck.randf_range(0.12, 0.96)
			var out := lerpf(24, 64, t) + _luck.randf_range(-11, 9) * (0.5 + t)
			var at := Vector2(101 + (out if _luck.randf() < 0.5 else -out), lerpf(178, 442, t))
			var line := [at]
			var turn := _luck.randf() * TAU
			for bend in _luck.randi_range(1, 6):
				turn += _luck.randf_range(-0.3, 1.5)
				line.append(line[-1] + Vector2.from_angle(turn) * _luck.randf_range(1.2, 3.6))
			if line.size() > 2:
				_brush(_flow(line, false, 5), [0.3, _luck.randf_range(0.7, 1.5), 0.2], Color("e7c566", _luck.randf_range(0.45, 0.95)))
			else:
				_dot(at, _luck.randf_range(0.6, 1.5), Color("e7c566", 0.85))
	_fur([Vector2(90, 164), Vector2(82, 200), Vector2(84, 260), Vector2(80, 330), Vector2(80, 400), Vector2(76, 456)], 5.0)
	_fur([Vector2(108, 163), Vector2(114, 200), Vector2(118, 260), Vector2(122, 330), Vector2(124, 400), Vector2(130, 456)], 5.0)
	_fur([Vector2(20, 446), Vector2(48, 456), Vector2(76, 456)], 5.5)
	_fur([Vector2(130, 456), Vector2(158, 456), Vector2(184, 444)], 5.5)
	_lady_head(Vector2(99, 121), 0.06)
	_fur([Vector2(78, 172), Vector2(80, 158), Vector2(90, 152)], 7.5)
	_fur([Vector2(78, 172), Vector2(90, 178), Vector2(100, 184), Vector2(110, 178), Vector2(121, 171), Vector2(118, 157), Vector2(109, 152)], 7.5)
	_strip([Vector2(133, 244), Vector2(130, 200), Vector2(127, 172)], [2.8, 2.8, 2.8], Color("6b4329"))
	_line([Vector2(134.4, 244), Vector2(131.4, 200), Vector2(128.4, 172)], 0.8)
	_poly(_flow([Vector2(124, 214), Vector2(126, 206), Vector2(134, 203), Vector2(138, 208), Vector2(137, 220), Vector2(128, 224)], true), SKIN)
	for k in 4:
		_line([Vector2(127, 208 + k * 4), Vector2(133, 206 + k * 4), Vector2(138, 208.6 + k * 3.6)], 0.6, SKIN_LINE)
	_fur([Vector2(118, 214), Vector2(120, 226), Vector2(130, 230)], 5.0)
	# the umbrella, with snow lying on it
	var top := Vector2(110, 26)
	var low := []
	for k in 9:
		low.append(top + Vector2(lerpf(-84, 84, k / 8.0), 40.0 - 16.0 * sin(PI * k / 8.0) * 0.2 + (3.0 if k % 2 else 0.0) + 5.0 * absf(k - 4) / 4.0))
	for k in 8:
		var a: Vector2 = low[k]
		var b: Vector2 = low[k + 1]
		var panel := [top, top.lerp(a, 0.5) + Vector2(0, -7), a, a.lerp(b, 0.5) + Vector2(0, -2.5), b, top.lerp(b, 0.5) + Vector2(0, -7)]
		_poly(PackedVector2Array(panel), Color("d3392f").lerp(Color("9e1a24"), 0.5 * (k % 2) + 0.06 * absf(k - 3.5)))
	for k in 9:
		_line([top, top.lerp(low[k], 0.5) + Vector2(0, -7), low[k]], 1.0, Color("3c0b10"))
	for k in 8:
		_line([low[k], (low[k] as Vector2).lerp(low[k + 1], 0.5) + Vector2(0, -2.5), low[k + 1]], 1.4, Color("3c0b10"))
	_strip([top + Vector2(0, 2), top + Vector2(0, -8)], [4.0, 2.4], Color("6b4329"))
	for i in 46:
		var x := _luck.randf_range(-0.62, 0.5)
		_oval(top + Vector2(x * 84, 4 + absf(x) * 27 + _luck.randf_range(-5, 4)), Vector2(_luck.randf_range(5, 11), _luck.randf_range(2, 4.2)), signf(x) * 0.28, Color("fbfbf8", 0.92))
	if not ink_layer:
		for i in 70:
			draw_circle(Vector2(_luck.randf_range(0, 200), _luck.randf_range(70, 490)), _luck.randf_range(0.8, 2.6), Color(1, 1, 1, 0.92))


## Thick white fur along an edge.
func _fur(points: Array, wide: float) -> void:
	var line := _flow(points, false, 14)
	for i in line.size():
		_oval(line[i] + Vector2(_luck.randf_range(-0.8, 0.8), 0), Vector2(wide, wide * 0.8) * _luck.randf_range(0.8, 1.1), _luck.randf(), Color("fbf8f1"))
	for i in line.size():
		for k in 3:
			var out := Vector2.from_angle(_luck.randf() * TAU)
			_line([line[i] + out * wide * 0.55, line[i] + out.rotated(0.25) * wide * 0.85, line[i] + out.rotated(0.4) * wide * 1.12], 0.42, Color("8d8a94"))
