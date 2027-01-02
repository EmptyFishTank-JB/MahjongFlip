extends "res://tools/picture_art.gd"
## The "Casino" faces: chips, clear dice and playing cards; then a slot machine, a wheel,
## a royal flush and stacks of chips; King, Queen and Jack; the fruit off the reels; and a neon sign
## for each season. Kind 42 is the joker.

const RUBY := Color("c3182b")
const NAVY := Color("1d4a94")
const FELT := Color("157a4a")
const NIGHT := Color("20242e")
const METAL := Color("e0aa35")
const CARD := Color("dfe8f2")
const SUIT_COLORS := [Color("23262f"), Color("c8202f"), Color("23262f"), Color("c8202f")]  # spade, heart, club, diamond
const SERIF := ["Georgia", "Times New Roman"]
## Where a playing card's pips go, 2 to 9: across -1 to 1, down -1 to 1.
const CARDS := [
	[[0, -1], [0, 1]],
	[[0, -1], [0, 0], [0, 1]],
	[[-1, -1], [1, -1], [-1, 1], [1, 1]],
	[[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]],
	[[-1, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [1, 1]],
	[[-1, -1], [1, -1], [0, -0.5], [-1, 0], [1, 0], [-1, 1], [1, 1]],
	[[-1, -1], [1, -1], [0, -0.5], [-1, 0], [1, 0], [0, 0.5], [-1, 1], [1, 1]],
	[[-1, -1], [1, -1], [-1, -0.34], [1, -0.34], [0, 0], [-1, 0.34], [1, 0.34], [-1, 1], [1, 1]],
]

var _serif := SystemFont.new()
var _nth := 0  # how many of a suit's pictures are drawn already


func _draw() -> void:
	_serif.font_names = SERIF
	_serif.font_weight = 700
	if kind < 42:
		super()
		return
	draw_rect(Rect2(-SIZE / 2.0, SIZE), IVORY)
	_joker()


func _draw_suit(suit: int, count: int) -> void:
	_nth = 0
	if suit == 2:
		_card(count)
	else:
		super(suit, count)


func _draw_pip(suit: int, at: Vector2, r: float, row: int) -> void:
	var big := r > 30.0
	var tight := kind % 9 == 3  # two by two takes the whole width
	if suit == 0:
		_chip(at, r if big or r < 15 else (18.6 if tight else 20.5), [NAVY, FELT, RUBY][row])
	else:  # red and black in turn, like a checkerboard
		var odd := (_nth + (row if kind % 9 in [3, 5] else 0)) % 2 == 1
		_die(at, r * (0.96 if big else (1.06 if r < 15 else (0.93 if tight else 1.04))), NIGHT if odd else RUBY, posmod(int(at.x * 3.0 + at.y * 5.0), 6) + 1)
	_nth += 1


## The corner numbers take the color of their suit.
func _mark(text: String, right: bool, color: Color) -> void:
	if kind in [31, 32, 33]:
		_court_marks(text)
	else:
		super(text, right, _ink() if kind < 27 else color)


func _flower_mark(spot: Vector2) -> void:  # a lotus
	var root := spot + Vector2(0, 5.6)
	for petal: Array in [[-1.18, 10.0, 2.5, 0], [1.18, 10.0, 2.5, 0], [-0.62, 11.2, 3.0, 1], [0.62, 11.2, 3.0, 1], [0.0, 12.2, 3.3, 2]]:
		var way := Vector2.UP.rotated(petal[0])
		var out := way.orthogonal() * float(petal[2])
		for layer: Array in [[1.0, [Color("a81f63"), Color("c93a7f"), Color("e0588f")][petal[3]]], [0.62, [Color("dc5f97"), Color("ee83ae"), Color("ffb3cb")][petal[3]]]]:
			var line := PackedVector2Array()
			for i in 15:
				var t := i / 14.0
				line.append(root + way * float(petal[1]) * lerpf(1.0 - layer[0], 1.0, t) * (1.0 if layer[0] == 1.0 else 0.94) + out * layer[0] * sin(PI * pow(t, 0.85)))
			for i in range(13, 0, -1):
				var t := i / 14.0
				line.append(root + way * float(petal[1]) * lerpf(1.0 - layer[0], 1.0, t) * (1.0 if layer[0] == 1.0 else 0.94) - out * layer[0] * sin(PI * pow(t, 0.85)))
			draw_colored_polygon(line, layer[1])
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([root + Vector2(0, -0.6), root + Vector2(side * 5, -0.4), root + Vector2(side * 9, 0.4), root + Vector2(side * 4.5, 2.0), root + Vector2(0, 1.6)]), Color("2f8a3f"))


func _ink() -> Color:
	return [NAVY, RUBY, SUIT_COLORS[kind % 9 % 4]][kind / 9]


# --- Shapes that go anywhere inside the picture being drawn ---

func _moved(points: PackedVector2Array, at: Vector2, r: float, turn := 0.0) -> PackedVector2Array:
	return Transform2D(turn, Vector2(r, r), 0.0, at) * points


func _heart_line() -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 44:
		var t := TAU * i / 44.0
		line.append(Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))) / 17.0 + Vector2(0, -0.12))
	return line


## Spade, heart, club or diamond, `r` tall from its middle.
func _suit(which: int, at: Vector2, r: float, color: Color, turn := 0.0) -> void:
	if which in [0, 2]:
		var foot := PackedVector2Array()
		for side: float in [-1.0, 1.0]:
			for i in 7:
				var t := i / 6.0 if side < 0 else 1.0 - i / 6.0
				foot.append(Vector2(side * lerpf(0.07, 0.36, pow(t, 2.6)), lerpf(0.1, 0.98, t)))
		_puff(_moved(foot, at, r, turn), color)
	match which:
		0:
			var line := _heart_line()
			for i in line.size():
				line[i] = Vector2(line[i].x * 0.92, -line[i].y * 0.92 - 0.12)
			_puff(_moved(line, at, r, turn), color)
		1: _puff(_moved(_heart_line(), at, r, turn), color)
		2:
			for lobe: Vector2 in [Vector2(0, -0.5), Vector2(-0.47, 0.17), Vector2(0.47, 0.17)]:
				_dot(at + lobe.rotated(turn) * r, 0.45 * r, color)
			draw_circle(at + Vector2(0, -0.02).rotated(turn) * r, 0.24 * r, color.darkened(0.08))
		3:
			var line := PackedVector2Array()
			var ends := [Vector2(0, -1), Vector2(0.74, 0), Vector2(0, 1), Vector2(-0.74, 0)]
			for i in 4:
				for k in 8:
					var p: Vector2 = ends[i].lerp(ends[(i + 1) % 4], k / 8.0)
					line.append(p * (1.0 - 0.13 * sin(PI * k / 8.0)))
			_puff(_moved(line, at, r, turn), color)


func _box(from: Vector2, to: Vector2, r: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for corner: Array in [[Vector2(to.x - r, from.y + r), -0.25], [to - Vector2(r, r), 0.0], [Vector2(from.x + r, to.y - r), 0.25], [from + Vector2(r, r), 0.5]]:
		for i in 7:
			line.append(corner[0] + Vector2.from_angle(TAU * (corner[1] + i / 24.0)) * r)
	return line


func _closed(line: PackedVector2Array, wide: float, color: Color) -> void:
	var loop := line.duplicate()
	loop.append(line[0])
	loop.append(line[1])
	draw_polyline(loop, color, wide)


func _letter(text: String, at: Vector2, tall: float, color: Color, font: Font = null) -> void:
	# drawn big and scaled down by hand, as sizes are whole numbers
	var face := font if font else _serif
	var wide := face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x
	var was := get_meta("at") as Transform2D
	draw_set_transform_matrix(was * Transform2D(0.0, Vector2.ONE * tall / 72.0, 0.0, at))
	draw_string(face, Vector2(-wide / 2, 36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100, color)
	draw_set_transform_matrix(was)


func _at(center: Vector2, size: float, turn := 0.0, mirror := false) -> void:
	super(center, size, turn, mirror)
	if kind > 26 or kind % 9 == 0:
		center = MIDDLE + (center - MIDDLE) * BIG
		size *= BIG
	set_meta("at", Transform2D(turn, Vector2(size, size), 0.0, center))


func _star(at: Vector2, r: float, color: Color, points := 5, deep := 0.45) -> void:
	var line := PackedVector2Array()
	for i in points * 2:
		line.append(at + Vector2.from_angle(-PI / 2 + PI * i / points) * r * (1.0 if i % 2 == 0 else deep))
	_puff(line, color)


# --- Suits ---

func _chip(at: Vector2, r: float, color: Color) -> void:
	_at(at, r)
	var big := r > 30.0
	_dot(Vector2.ZERO, 1.0, color.darkened(0.12))
	var spots := 8 if big else 6
	for i in spots:
		var from := 360.0 / spots * i - 90.0
		_arc(Vector2.ZERO, 0.87, from - 11.5, from + 11.5, 0.23, Color("f4ecd6"))
		if big:
			_arc(Vector2.ZERO, 0.87, from - 4.0, from + 4.0, 0.23, METAL)
			var way := Vector2.from_angle(deg_to_rad(from + 180.0 / spots))
			_suit(i % 4, way * 0.865, 0.085, Color("f4ecd6"), way.angle() + PI / 2)
	draw_arc(Vector2.ZERO, 0.745, 0, TAU, 64, color.darkened(0.55), 0.05)
	_dot(Vector2.ZERO, 0.72, color)
	if big:
		for i in 40:  # a milled ring
			var way := Vector2.from_angle(TAU * i / 40.0)
			draw_line(way * 0.60, way * 0.69, METAL if i % 2 == 0 else color.darkened(0.3), 0.035)
		draw_arc(Vector2.ZERO, 0.58, 0, TAU, 64, METAL.darkened(0.15), 0.035)
		_dot(Vector2.ZERO, 0.55, Color("f0e6cb"))
		draw_arc(Vector2.ZERO, 0.50, 0, TAU, 64, METAL, 0.02)
		_suit(0, Vector2(0, 0.01), 0.37, NIGHT)
		_suit(3, Vector2(0, -0.01), 0.12, METAL)
	else:
		for i in 12:
			draw_circle(Vector2.from_angle(TAU * i / 12.0) * 0.61, 0.045, Color("f4ecd6"))
		_dot(Vector2.ZERO, 0.50, Color("f0e6cb"))
		_star(Vector2(0, 0.01), 0.36, color)
	_arc(Vector2.ZERO, 0.95, 195, 262, 0.045, Color(1, 1, 1, 0.55))


const FACE_PIPS := [[], [[0, 0]], [[-1, -1], [1, 1]], [[-1, -1], [0, 0], [1, 1]], [[-1, -1], [1, -1], [-1, 1], [1, 1]], [[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]], [[-1, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [1, 1]]]


## A see-through casino die, seen from one corner.
func _die(at: Vector2, r: float, color: Color, top: int) -> void:
	_at(at, r)
	var big := r > 30.0
	var h := 0.48
	var w := 0.86
	var outside := PackedVector2Array([Vector2(0, -0.96), Vector2(w, -h), Vector2(w, h), Vector2(0, 0.96), Vector2(-w, h), Vector2(-w, -h)])
	var round_ones: Array = Geometry2D.offset_polygon(Geometry2D.offset_polygon(outside, -0.10)[0], 0.10, Geometry2D.JOIN_ROUND)
	draw_colored_polygon(round_ones[0], color.darkened(0.45))
	var left := [3, 1, 2, 1, 4, 2][top - 1] as int
	var right := [2, 4, 1, 5, 1, 3][top - 1] as int
	for face: Array in [  # its corner, its two sides, how light, how many
		[Vector2(0, 0.0), Vector2(-w, -h), Vector2(w, -h), color.lightened(0.30), top],
		[Vector2(-w, -h), Vector2(w, h), Vector2(0, 0.96), color.lightened(0.03), left],
		[Vector2(0, 0.0), Vector2(w, -h), Vector2(0, 0.96), color.darkened(0.24), right],
	]:
		var place := Transform2D(face[1], face[2], face[0])
		var tone: Color = face[3]
		var plate := place * _box(Vector2(0.03, 0.03), Vector2(0.97, 0.97), 0.12)
		draw_colored_polygon(plate, tone)
		if big:  # light caught inside the clear plastic
			draw_colored_polygon(place * _box(Vector2(0.10, 0.10), Vector2(0.90, 0.90), 0.1), tone.lightened(0.10))
			draw_colored_polygon(place * PackedVector2Array([Vector2(0.10, 0.62), Vector2(0.62, 0.10), Vector2(0.84, 0.10), Vector2(0.10, 0.84)]), Color(1, 1, 1, 0.10))
			draw_colored_polygon(place * PackedVector2Array([Vector2(0.34, 0.90), Vector2(0.90, 0.34), Vector2(0.90, 0.44), Vector2(0.44, 0.90)]), Color(1, 1, 1, 0.07))
		for spot: Array in FACE_PIPS[face[4]]:
			var middle := Vector2(0.5, 0.5) + Vector2(spot[0], spot[1]) * 0.26
			var hole := PackedVector2Array()
			for i in 20:
				hole.append(place * (middle + Vector2.from_angle(TAU * i / 20.0) * (0.125 if big else 0.14)))
			draw_colored_polygon(hole, Color("fbf6e6"))
			if big:
				_closed(hole, 0.018, tone.darkened(0.5))
	for edge: Vector2 in [Vector2(-w, -h), Vector2(w, -h), Vector2(0, 0.96)]:
		draw_line(edge * 0.06, edge * 0.93, color.lightened(0.55), 0.035 if big else 0.05)


## The whole tile is a playing card, each number in its own suit.
func _card(count: int) -> void:
	var which := (count - 1) % 4
	var color: Color = SUIT_COLORS[which]
	if count == 1:
		_ace()
		return
	var spots: Array = CARDS[count - 2]
	var r: float = [15.5, 14.0, 13.0, 12.5, 11.8, 11.3, 11.3, 9.6][count - 2]
	var reach := Vector2(14.0, 41.0 if count > 5 else 37.0)
	_size = 1.0
	for spot: Array in spots:
		_suit(which, Vector2(spot[0], spot[1]) * reach + Vector2(0.5, 5.0), r, color, PI if spot[1] > 0 else 0.0)
	if bare:
		return
	_suit(which, Vector2(-36, -25.5), 5.8, color)
	_suit(which, Vector2(37, 29), 5.8, color, PI)
	draw_set_transform(Vector2(37, 46.5), PI)
	_glyph(str(count), Vector2.ZERO, 20, color, 2, CLEAR_NUMBERS)
	draw_set_transform(Vector2.ZERO)


func _ace() -> void:
	_at(MIDDLE, 44)
	for side: float in [-1.0, 1.0]:  # scrolls either side of the foot
		for curl: Array in [[Vector2(side * 0.52, 0.72), 0.22, 1.0]]:
			var line := PackedVector2Array()
			for i in 26:
				var t := i / 25.0
				line.append(curl[0] + Vector2.from_angle(PI / 2 + side * curl[2] * t * TAU * 1.25) * curl[1] * (1.0 - t * 0.8) * Vector2(1.0, 1.0))
			draw_polyline(line, METAL.darkened(0.12), 0.055)
		_leaf(Vector2(side * 0.28, 0.84), Vector2(side * 0.74, 0.97), 0.05, METAL.darkened(0.1))
	_suit(0, Vector2(0, -0.04), 1.0, SUIT_COLORS[0])
	var inner := _heart_line()
	for i in inner.size():
		inner[i] = Vector2(inner[i].x * 0.68, -inner[i].y * 0.68 - 0.17)
	_closed(inner, 0.035, METAL)
	_suit(1, Vector2(0, 0.0), 0.30, RUBY)
	_closed(_moved(_heart_line(), Vector2(0, 0.0), 0.37), 0.022, METAL)
	for side: float in [-1.0, 1.0]:
		_leaf(Vector2(side * 0.10, 0.34), Vector2(side * 0.44, 0.22), 0.055, METAL)
		_leaf(Vector2(side * 0.07, -0.40), Vector2(side * 0.20, -0.24), 0.04, METAL)
	_star(Vector2(0, -0.50), 0.10, METAL, 4, 0.35)


# --- Pictures of their own ---

func _draw_special(which: int) -> void:
	match which:
		27: _slot_machine()
		28: _roulette()
		29: _royal_flush()
		30: _stacks()
		31: _court("K", RUBY, 1)
		32: _court("Q", FELT, 2)
		33: _court("J", NAVY, 3)
		34: _cherries()
		35: _lemon()
		36: _grapes()
		37: _watermelon()
		38: _neon(0)
		39: _neon(1)
		40: _neon(2)
		41: _neon(3)


func _bulb(at: Vector2, r: float, lit := true) -> void:
	draw_circle(at, r * 1.25, METAL.darkened(0.45))
	draw_circle(at, r, Color("ffe27a") if lit else Color("ff9d5c"))
	draw_circle(at + Vector2(-0.25, -0.25) * r, r * 0.45, Color("fffbe2"))


func _seven(at: Vector2, r: float, color: Color) -> void:
	var line := PackedVector2Array([Vector2(-0.62, -0.9), Vector2(0.66, -0.9), Vector2(0.66, -0.52), Vector2(0.12, 0.28), Vector2(0.02, 0.95), Vector2(-0.48, 0.95), Vector2(-0.34, 0.2), Vector2(0.10, -0.42), Vector2(-0.30, -0.42), Vector2(-0.38, -0.2), Vector2(-0.62, -0.2)])
	draw_colored_polygon(_moved(line, at, r * 1.22), METAL.darkened(0.35))
	draw_colored_polygon(_moved(line, at, r), color)


func _slot_machine() -> void:
	_at(MIDDLE, 46)
	_line([Vector2(0.72, 0.12), Vector2(0.86, 0.10), Vector2(0.86, -0.42)], 0.09, Color("8b94a3"))  # the arm
	draw_line(Vector2(0.84, 0.05), Vector2(0.84, -0.4), Color("dfe5ee"), 0.025)
	_dot(Vector2(0.86, -0.50), 0.12, RUBY)
	_shine(Vector2(0.82, -0.54), Vector2(0.04, 0.03), -0.6, 1.0)
	_puff(_box(Vector2(-0.78, 0.78), Vector2(0.76, 1.0), 0.06), NIGHT)
	_puff(_box(Vector2(-0.70, -0.66), Vector2(0.70, 0.88), 0.10), RUBY)
	var arch := PackedVector2Array()  # the lit sign on top
	for i in 25:
		arch.append(Vector2(0, -0.54) + Vector2.from_angle(PI + PI * i / 24.0) * Vector2(0.72, 0.44))
	_puff(arch, METAL)
	draw_colored_polygon(Transform2D(0.0, Vector2(0.80, 0.78), 0.0, Vector2(0, -0.126)) * arch, NIGHT)
	for i in 9:
		_bulb(Vector2(0, -0.54) + Vector2.from_angle(PI + PI * (i + 0.5) / 9.0) * Vector2(0.645, 0.385), 0.034, i % 2 == 0)
	for i in 3:
		_star(Vector2((i - 1) * 0.28, -0.66 - (0.07 if i == 1 else 0.0)), 0.11 if i == 1 else 0.08, Color("ffd75e"))
	_puff(_box(Vector2(-0.61, -0.47), Vector2(0.61, 0.15), 0.07), METAL)
	for i in 3:
		var x := (i - 1) * 0.375
		var glass := _box(Vector2(x - 0.165, -0.40), Vector2(x + 0.165, 0.08), 0.03)
		draw_colored_polygon(glass, Color("fff9ea"))
		_seven(Vector2(x, -0.16), 0.15, RUBY)
		for shade: Array in [[-0.40, 1.0], [0.08, -1.0]]:  # the reels curve away
			for k in 4:
				draw_line(Vector2(x - 0.16, shade[0] + shade[1] * (0.015 + k * 0.03)), Vector2(x + 0.16, shade[0] + shade[1] * (0.015 + k * 0.03)), Color(0.12, 0.10, 0.14, 0.5 - k * 0.12), 0.03)
		_closed(glass, 0.025, METAL.darkened(0.5))
	for i in 3:
		_dot(Vector2((i - 1) * 0.30, 0.29), 0.075, [Color("ffd75e"), Color("59c27b"), Color("6aa8ec")][i])
	_puff(_box(Vector2(-0.46, 0.46), Vector2(0.46, 0.76), 0.08), NIGHT)
	for coin: Vector3 in [Vector3(-0.26, 0.69, 0.11), Vector3(0.24, 0.70, 0.11), Vector3(0.0, 0.68, 0.12), Vector3(-0.13, 0.60, 0.11), Vector3(0.14, 0.61, 0.10)]:
		_ellipse(Vector2(coin.x, coin.y), Vector2(coin.z, coin.z * 0.72), 0.15 * signf(coin.x), METAL)
		_star(Vector2(coin.x, coin.y), coin.z * 0.5, Color("fff0b0"))
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * 0.645, -0.42), Vector2(side * 0.645, 0.76), METAL, 0.035)


func _roulette() -> void:
	_at(MIDDLE, 44)
	_dot(Vector2.ZERO, 1.0, Color("7a3d1c"))
	for i in 46:  # grain in the wooden rim
		var from := _chance.randf() * 360.0
		_arc(Vector2.ZERO, _chance.randf_range(0.88, 0.97), from, from + _chance.randf_range(12, 40), 0.012, Color("4c220d", 0.6) if i % 2 == 0 else Color("b06a35", 0.5))
	draw_arc(Vector2.ZERO, 0.86, 0, TAU, 72, METAL, 0.045)
	var n := 26
	for i in n:
		var a := 360.0 / n * i - 90.0
		var tone := FELT if i % 13 == 0 else (RUBY if i % 2 == 0 else NIGHT)
		var slice := PackedVector2Array()
		for k in 5:
			slice.append(Vector2.from_angle(deg_to_rad(a + (k / 4.0 - 0.5) * 360.0 / n)) * 0.835)
		for k in 5:
			slice.append(Vector2.from_angle(deg_to_rad(a + (0.5 - k / 4.0) * 360.0 / n)) * 0.50)
		draw_colored_polygon(slice, tone)
		var way := Vector2.from_angle(deg_to_rad(a))
		draw_line(way * 0.70, way * 0.77, Color("fbf3df"), 0.055)
	for i in n:
		var way := Vector2.from_angle(TAU * (i + 0.5) / n - PI / 2)
		draw_line(way * 0.50, way * 0.835, Color("f2d48c"), 0.02)
	draw_arc(Vector2.ZERO, 0.635, 0, TAU, 72, Color("f2d48c"), 0.022)
	_dot(Vector2.ZERO, 0.50, Color("8a4a22"))
	draw_arc(Vector2.ZERO, 0.49, 0, TAU, 64, METAL, 0.04)
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8.0 + 0.2)
		_leaf(way * 0.14, way * 0.45, 0.035, Color("c98a45"))
	for i in 4:  # the turret's arms
		var way := Vector2.from_angle(TAU * i / 4.0 + 0.45)
		_line([Vector2.ZERO, way * 0.28], 0.075, METAL)
		_dot(way * 0.31, 0.07, METAL)
	_dot(Vector2.ZERO, 0.155, METAL)
	_dot(Vector2.ZERO, 0.08, Color("fff0b8"))
	var ball := Vector2.from_angle(deg_to_rad(-90 + 360.0 / n * 4)) * 0.575
	draw_circle(ball + Vector2(0.02, 0.03), 0.07, Color(0, 0, 0, 0.45))
	_dot(ball, 0.066, Color("ffffff"))
	_arc(Vector2.ZERO, 0.945, 200, 250, 0.03, Color(1, 1, 1, 0.45))


func _royal_flush() -> void:
	_at(MIDDLE + Vector2(0, 6), 39)
	var base := get_meta("at") as Transform2D
	for i in 5:
		var turn := deg_to_rad((i - 2) * 19.0)
		var place := base * Transform2D(turn, Vector2(0, 0.86)) * Transform2D(0.0, Vector2(0, -0.98))
		draw_set_transform_matrix(place)
		set_meta("at", place)
		draw_colored_polygon(_box(Vector2(-0.365, -0.58), Vector2(0.385, 0.60), 0.07), Color(0.1, 0.1, 0.16, 0.35))
		draw_colored_polygon(_box(Vector2(-0.36, -0.57), Vector2(0.36, 0.57), 0.07), Color("3d4658"))
		draw_colored_polygon(_box(Vector2(-0.34, -0.55), Vector2(0.34, 0.55), 0.06), CARD.lightened(0.45))
		_letter(["10", "J", "Q", "K", "A"][i], Vector2(-0.19, -0.40), 0.20, SUIT_COLORS[1], _serif)
		_suit(1, Vector2(-0.19, -0.17), 0.095, SUIT_COLORS[1])
		if i == 4:
			_suit(1, Vector2(0.06, 0.13), 0.27, SUIT_COLORS[1])
	set_meta("at", base)
	draw_set_transform_matrix(base)


func _stacks() -> void:
	_at(MIDDLE, 44)
	for stack: Array in [[-0.10, 0.34, 9, NIGHT, 0.38], [-0.56, 0.66, 5, RUBY, 0.38], [0.52, 0.58, 7, NAVY, 0.38], [0.02, 0.84, 3, FELT, 0.38]]:
		var r: float = stack[4]
		for i: int in stack[2]:
			var at := Vector2(stack[0] + _chance.randf_range(-0.018, 0.018), stack[1] - i * 0.125)
			var tone: Color = stack[3]
			var side := PackedVector2Array()
			for k in 17:
				side.append(at + Vector2(cos(PI * k / 16.0) * r, sin(PI * k / 16.0) * r * 0.36 + 0.055))
			for k in 17:
				side.append(at + Vector2(-cos(PI * k / 16.0) * r, sin(PI * k / 16.0) * r * 0.36 - 0.055))
			draw_colored_polygon(side, tone.darkened(0.15))
			var shift := _chance.randf() * 0.4
			for k in 5:
				var a := PI * (k + 0.2 + shift) / 5.0
				var mark := PackedVector2Array()
				for q: Array in [[-0.10, -0.045], [0.10, -0.045], [0.10, 0.045], [-0.10, 0.045]]:
					var spot := clampf(a + q[0], 0.02, PI - 0.02)
					mark.append(at + Vector2(-cos(spot) * r, sin(spot) * r * 0.36 + q[1]))
				draw_colored_polygon(mark, Color("f4ecd6"))
			var rim := PackedVector2Array()
			for k in 17:
				rim.append(at + Vector2(-cos(PI * k / 16.0) * r, sin(PI * k / 16.0) * r * 0.36 + 0.06))
			draw_polyline(rim, tone.darkened(0.6), 0.022)
		var top := Vector2(stack[0], stack[1] - (stack[2] - 1) * 0.125 - 0.055)
		var color: Color = stack[3]
		_ellipse(top, Vector2(r, r * 0.36), 0.0, color)
		for k in 6:
			var a := TAU * k / 6.0 + 0.3
			var mark := PackedVector2Array()
			for q: Array in [[-0.13, 0.98], [0.13, 0.98], [0.13, 0.74], [-0.13, 0.74]]:
				mark.append(top + Vector2(cos(a + q[0]), sin(a + q[0]) * 0.36) * r * q[1])
			draw_colored_polygon(mark, Color("f4ecd6"))
		_ellipse(top, Vector2(r, r * 0.36) * 0.62, 0.0, Color("f0e6cb"))
		_ellipse(top, Vector2(r, r * 0.36) * 0.36, 0.0, METAL)


## A court card: the crown or cap it wears over a big letter, between two suits.
## King, Queen and Jack as on a real card: the same whichever way up. Everything is drawn
## twice, the second time turned half round the middle of the tile.
func _court(letter: String, color: Color, which: int) -> void:
	_size = 1.0
	draw_colored_polygon(_box(Vector2(-28.5, -54.5), Vector2(28.5, 54.5), 3.0), color)
	draw_colored_polygon(_box(Vector2(-27.3, -53.3), Vector2(27.3, 53.3), 2.2), METAL.lightened(0.15))
	draw_colored_polygon(_box(Vector2(-26.3, -52.3), Vector2(26.3, 52.3), 1.6), Color("fbf4e2"))
	for half in 2:
		_chance.seed = 7
		draw_set_transform(Vector2.ZERO, PI * half)
		match letter:
			"K": _king()
			"Q": _queen()
			"J": _jack()
		_suit(which, Vector2(-19.6, -45.0), 4.9, color)
	for half in 2:  # the sash where the two halves meet
		draw_set_transform(Vector2.ZERO, PI * half)
		draw_colored_polygon(PackedVector2Array([Vector2(-26.3, 5.6), Vector2(26.3, -12.8), Vector2(26.3, -9.2), Vector2(-26.3, 9.2)]), METAL)
		draw_colored_polygon(PackedVector2Array([Vector2(-26.3, 6.9), Vector2(26.3, -11.5), Vector2(26.3, -9.2), Vector2(-26.3, 9.2)]), color.darkened(0.15))
	for half in 2:
		draw_set_transform(Vector2.ZERO, PI * half)
		for k in 3:
			var at := Vector2(21.0 - k * 7.0, 0) * Vector2(1, 0) + Vector2(0, -(21.0 - k * 7.0) * 0.35)
			draw_circle(at, 1.5, METAL.lightened(0.35))
			draw_circle(at, 0.8, color)
	draw_set_transform(Vector2.ZERO)
	_star(Vector2.ZERO, 3.2, METAL.lightened(0.4), 8, 0.5)


func _court_marks(label: String) -> void:
	if bare:
		return
	var which := kind - 31
	var color: Color = [RUBY, FELT, NAVY][which]
	var size := roundi(MARK_TALL / fit / HEIGHTS.clear[1])
	_size = 1.0
	for half in 2:
		var place := func(at: Vector2) -> void: draw_set_transform(at.rotated(PI * half), PI * half)
		var letter: String = ["K", "Q", "J"][which]
		var wide := CLEAR_NUMBERS.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var squash := minf(1.0, 13.0 / wide)
		draw_set_transform(Vector2(-36.6, -47.5).rotated(PI * half), PI * half, Vector2(squash, 1))
		_glyph(letter, Vector2.ZERO, size, color, 3, CLEAR_NUMBERS)
		draw_set_transform(Vector2.ZERO, PI * half)
		_suit(which + 1, Vector2(-36.6, -29.5), 5.6, color)
		place.call(Vector2(36.8, -49.0))  # the tile's own letter
		_glyph(label, Vector2.ZERO, roundi(size * 0.62), color, 2, CLEAR_NUMBERS)
	draw_set_transform(Vector2.ZERO)


## Cloth that ends where the other half begins.
func _cloth(points: Array, color: Color, smooth := false) -> void:
	var half := PackedVector2Array([Vector2(-26.3, -52.3), Vector2(26.3, -52.3), Vector2(26.3, -9.0), Vector2(-26.3, 9.0)])
	for part: PackedVector2Array in Geometry2D.intersect_polygons(_smooth(points) if smooth else PackedVector2Array(points), half):
		_puff(part, color)


const SKIN := Color("f6d3b4")
const LINE := Color("4a2c22")


func _face(at: Vector2, hair: Color, iris: Color, soft: bool) -> void:
	_blob([at + Vector2(-7.0, -5.5), at + Vector2(0, -8.6), at + Vector2(7.0, -5.5), at + Vector2(7.2, 0.5), at + Vector2(4.8, 6.2), at + Vector2(0, 9.0), at + Vector2(-4.8, 6.2), at + Vector2(-7.2, 0.5)], SKIN)
	for side: float in [-1.0, 1.0]:
		var eye := at + Vector2(side * 3.2, -0.6)
		for k in 3:
			_tint(at + Vector2(side * 4.5, 3.0), 2.1 - k * 0.45, Color("ee8f7c", 0.20))
		var white := PackedVector2Array()
		for i in 9:
			white.append(eye + Vector2(lerpf(-1.9, 1.9, i / 8.0), -1.25 * sin(PI * i / 8.0)))
		for i in range(7, 0, -1):
			white.append(eye + Vector2(lerpf(-1.9, 1.9, i / 8.0), 0.75 * sin(PI * i / 8.0)))
		draw_colored_polygon(white, Color("fffaf2"))
		draw_circle(eye + Vector2(0, -0.2), 0.95, iris)
		draw_circle(eye + Vector2(0, -0.2), 0.5, LINE)
		draw_circle(eye + Vector2(-0.3, -0.55), 0.25, Color.WHITE)
		var lid := PackedVector2Array()
		for i in 9:
			lid.append(eye + Vector2(lerpf(-2.1, 2.2, i / 8.0) * 1.0, -1.35 * sin(PI * i / 8.0)))
		draw_polyline(lid, LINE, 0.62 if soft else 0.5)
		if soft:
			draw_line(eye + Vector2(side * 1.9, -0.3), eye + Vector2(side * 2.9, -1.1), LINE, 0.45)
		var brow := PackedVector2Array()
		for i in 9:
			brow.append(eye + Vector2(side * lerpf(-1.7, 2.3, i / 8.0), -3.0 - 0.75 * sin(PI * (i / 8.0) * 0.85)))
		draw_polyline(brow, hair.darkened(0.35), 0.55 if soft else 0.8)
	draw_polyline(PackedVector2Array([at + Vector2(0.5, -0.4), at + Vector2(0.95, 2.2), at + Vector2(0.1, 2.8), at + Vector2(-0.6, 2.6)]), Color("b97a5c"), 0.45)
	draw_colored_polygon(_smooth([at + Vector2(-1.9, 4.7), at + Vector2(-0.7, 4.25), at + Vector2(0, 4.45), at + Vector2(0.7, 4.25), at + Vector2(1.9, 4.7), at + Vector2(0, 5.7)]), Color("cc4f4a") if soft else Color("bf6a58"))
	draw_polyline(PackedVector2Array([at + Vector2(-2.1, 4.6), at + Vector2(-0.8, 4.9), at + Vector2(0.8, 4.9), at + Vector2(2.1, 4.6)]), Color("7c2f2c"), 0.35)


func _tint(at: Vector2, r: float, color: Color) -> void:
	draw_circle(at, r, color)


func _hand(at: Vector2, turn: float, cuff: Color) -> void:
	var way := Vector2.from_angle(turn)
	_ellipse(at - way * 3.6, Vector2(2.2, 3.4), turn, cuff)
	_ellipse(at, Vector2(3.0, 2.5), turn, SKIN)
	for k in 3:
		var p := at + way * 1.3 + way.orthogonal() * (k - 1) * 1.4
		draw_line(p - way * 0.8, p + way * 1.3, Color("b97a5c"), 0.35)


func _robe(main: Color, other: Color) -> void:
	_cloth([Vector2(-26.3, 12), Vector2(-26.3, -4), Vector2(-20, -13), Vector2(-9, -17.5), Vector2(9, -17.5), Vector2(20, -13), Vector2(26.3, -4), Vector2(26.3, 12)], main)
	for side: float in [-1.0, 1.0]:  # braid on the sleeves
		for k in 3:
			var from := Vector2(side * (15.5 + k * 3.4), -13.5 + k * 2.6)
			var line := PackedVector2Array()
			for i in 8:
				var p := from + Vector2(side * sin(i * 0.5) * 1.4, i * 2.6)
				if p.y < -p.x * 0.342 - 3.5:
					line.append(p)
			if line.size() > 1:
				draw_polyline(line, METAL.lightened(0.15), 0.9)
	_cloth([Vector2(-7.5, 12), Vector2(-8.5, -16), Vector2(0, -12), Vector2(8.5, -16), Vector2(7.5, 12)], other)
	for row in 5:
		for k in 3:
			var p := Vector2((k - 1) * 4.6 + (2.3 if row % 2 else 0.0), -10.5 + row * 3.6)
			if absf(p.x) < 6.2 and p.y < -p.x * 0.342 - 4.6:
				_star(p, 1.25, METAL.lightened(0.2), 4, 0.4)


func _king() -> void:
	var hair := Color("8c6a4a")
	_robe(RUBY, Color("24408a"))
	for side: float in [-1.0, 1.0]:  # curls
		for k in 4:
			_dot(Vector2(side * (8.8 + (k % 2) * 1.1), -32.5 + k * 3.6), 2.9 - k * 0.15, hair)
			_arc(Vector2(side * (8.8 + (k % 2) * 1.1), -32.5 + k * 3.6), 1.5, 0, 260, 0.45, hair.darkened(0.35))
	_cloth([Vector2(-15.5, -13), Vector2(-9, -18.5), Vector2(0, -15), Vector2(9, -18.5), Vector2(15.5, -13), Vector2(10, -8), Vector2(0, -5.5), Vector2(-10, -8)], Color("fdfaf3"), true)  # ermine
	for spot: Vector2 in [Vector2(-11.5, -12.8), Vector2(11.5, -12.8), Vector2(-7.4, -10), Vector2(7.4, -10)]:
		_leaf(spot + Vector2(0, -1.5), spot + Vector2(0, 1.5), 0.6, NIGHT)
	_face(Vector2(0, -28), hair, Color("4f7a9c"), false)
	_blob([Vector2(-7.3, -26.5), Vector2(-5.4, -24.0), Vector2(-3.2, -24.6), Vector2(0, -25.0), Vector2(3.2, -24.6), Vector2(5.4, -24.0), Vector2(7.3, -26.5), Vector2(7.2, -19.5), Vector2(3.6, -12.8), Vector2(0, -10.2), Vector2(-3.6, -12.8), Vector2(-7.2, -19.5)], hair)  # beard
	for k in 9:
		var x := (k - 4) * 1.45
		draw_polyline(PackedVector2Array([Vector2(x, -21.5), Vector2(x * 0.9 + 0.5, -18), Vector2(x * 0.55, -13.6 + absf(k - 4) * 0.6)]), (hair.lightened(0.3) if k % 2 else hair.darkened(0.3)), 0.45)
	draw_colored_polygon(_smooth([Vector2(-1.9, -23.3), Vector2(0, -23.7), Vector2(1.9, -23.3), Vector2(0, -22.1)]), Color("bf6a58"))
	for side: float in [-1.0, 1.0]:
		_leaf(Vector2(0, -24.5), Vector2(side * 5.8, -23.2), 1.25, hair.lightened(0.12))
	_blob([Vector2(-8.6, -35.2), Vector2(-9.0, -41.5), Vector2(-4, -45), Vector2(4, -45), Vector2(9.0, -41.5), Vector2(8.6, -35.2)], RUBY)
	_shape([Vector2(-9.2, -34.6), Vector2(-11.6, -45.0), Vector2(-6.4, -40.2), Vector2(-4.6, -47.0), Vector2(0, -41.4), Vector2(4.6, -47.0), Vector2(6.4, -40.2), Vector2(11.6, -45.0), Vector2(9.2, -34.6)], METAL)
	for tip: Vector2 in [Vector2(-11.6, -45.4), Vector2(-4.6, -47.4), Vector2(4.6, -47.4), Vector2(11.6, -45.4)]:
		_dot(tip, 1.35, Color("f6f0df"))
	draw_line(Vector2(0, -50.6), Vector2(0, -42.5), METAL.darkened(0.1), 1.5)
	draw_line(Vector2(-2.4, -48.2), Vector2(2.4, -48.2), METAL.darkened(0.1), 1.5)
	_band_of_gems(-36.0, 9.0, RUBY)
	# his sword, upright
	_shape([Vector2(19.6, -17), Vector2(19.8, -46), Vector2(21.4, -50.5), Vector2(23.0, -46), Vector2(23.2, -17)], Color("cfd9e6"))
	draw_line(Vector2(21.4, -47), Vector2(21.4, -19), Color("8796ab"), 0.6)
	draw_line(Vector2(16.6, -17.4), Vector2(25.6, -17.4), METAL, 2.2)
	_hand(Vector2(21.0, -13.6), -PI * 0.55, Color("fdfaf3"))


func _band_of_gems(y: float, half: float, gem: Color) -> void:
	_puff(_box(Vector2(-half, y - 1.7), Vector2(half, y + 1.7), 1.2), METAL.lightened(0.12))
	for k in 5:
		_dot(Vector2((k - 2) * half * 0.42, y), 1.05, gem if k % 2 == 0 else Color("f6f0df"))


func _queen() -> void:
	var hair := Color("a8512c")
	for side: float in [-1.0, 1.0]:  # long waves over her shoulders
		_blob([Vector2(side * 2, -38), Vector2(side * 9.5, -35), Vector2(side * 11.8, -27), Vector2(side * 10.8, -20), Vector2(side * 13.6, -13.5), Vector2(side * 9.0, -9.5), Vector2(side * 5.5, -15), Vector2(side * 5.5, -28)], hair)
	_robe(FELT, Color("8e1f3c"))
	for side: float in [-1.0, 1.0]:
		_blob([Vector2(side * 7.0, -33), Vector2(side * 10.8, -29), Vector2(side * 10.4, -21), Vector2(side * 13.2, -14), Vector2(side * 9.4, -9.6), Vector2(side * 7.2, -15), Vector2(side * 7.4, -24)], hair)
		for k in 3:
			draw_polyline(PackedVector2Array([Vector2(side * (7.8 + k), -31 + k), Vector2(side * (8.4 + k * 0.7), -22), Vector2(side * (9.2 + k), -15), Vector2(side * (9.2 + k * 0.7), -11.6)]), hair.lightened(0.28) if k == 1 else hair.darkened(0.3), 0.45)
	_shape([Vector2(-2.8, -22), Vector2(2.8, -22), Vector2(3.8, -15.5), Vector2(0, -12.6), Vector2(-3.8, -15.5)], SKIN.darkened(0.05))
	_face(Vector2(0, -28), hair, Color("3c7d5a"), true)
	for side: float in [-1.0, 1.0]:  # parted hair
		_blob([Vector2(0, -37.2), Vector2(side * 5.5, -36.2), Vector2(side * 8.8, -31.0), Vector2(side * 8.0, -26.5), Vector2(side * 6.3, -31.2), Vector2(side * 2.4, -34.4)], hair)
		_dot(Vector2(side * 7.9, -24.3), 0.95, Color("f6f0df"))
	for k in 7:  # pearls
		var t := (k - 3) / 3.0
		_dot(Vector2(t * 4.8, -15.2 + 2.4 * (1 - t * t)), 1.0, Color("f8f3e6"))
	_suit_plain(Vector2(0, -10.2))
	_shape([Vector2(-8.0, -36.2), Vector2(-10.2, -43.4), Vector2(-5.6, -40.4), Vector2(-4.0, -46.2), Vector2(0, -41.6), Vector2(4.0, -46.2), Vector2(5.6, -40.4), Vector2(10.2, -43.4), Vector2(8.0, -36.2)], METAL)
	_shape([Vector2(-2.6, -41), Vector2(0, -49.8), Vector2(2.6, -41)], METAL.lightened(0.1))
	for tip: Vector2 in [Vector2(-10.2, -44), Vector2(-4, -46.8), Vector2(0, -50.2), Vector2(4, -46.8), Vector2(10.2, -44)]:
		_dot(tip, 1.25, Color("f8f3e6"))
	_band_of_gems(-37.2, 8.0, FELT)
	# a rose in her hand
	draw_polyline(PackedVector2Array([Vector2(18.6, -14), Vector2(19.6, -24), Vector2(19.0, -32)]), Color("2c7a40"), 1.1)
	_leaf(Vector2(19.4, -22), Vector2(25.2, -26), 1.6, Color("2f8a46"))
	_leaf(Vector2(19.5, -25), Vector2(14.2, -28.6), 1.4, Color("2f8a46"))
	for k in 6:
		_dot(Vector2(19, -35.8) + Vector2.from_angle(TAU * k / 6 + 0.3) * 2.9, 2.5, Color("d63a4c"))
	_dot(Vector2(19, -35.8), 2.7, Color("e85a68"))
	_arc(Vector2(19, -35.8), 1.5, 20, 290, 0.55, Color("8c1626"))
	_hand(Vector2(18.4, -15.2), -PI * 0.6, Color("fdfaf3"))


func _suit_plain(at: Vector2) -> void:  # her pendant
	_dot(at, 1.7, METAL)
	_dot(at, 1.0, Color("35a06c"))


func _jack() -> void:
	var hair := Color("d9a441")
	for side: float in [-1.0, 1.0]:  # a page's bob, turned under
		_blob([Vector2(side * 2, -38), Vector2(side * 9.2, -36), Vector2(side * 11.4, -28), Vector2(side * 11.6, -20.4), Vector2(side * 7.4, -18.4), Vector2(side * 5, -24)], hair)
		for k in 3:
			draw_polyline(PackedVector2Array([Vector2(side * (7.6 + k * 1.1), -33 + k), Vector2(side * (8.4 + k), -26), Vector2(side * (8.2 + k * 0.9), -20.2)]), hair.lightened(0.3) if k == 1 else hair.darkened(0.28), 0.45)
	_robe(NAVY, Color("b9852a"))
	_shape([Vector2(-2.8, -22), Vector2(2.8, -22), Vector2(3.6, -16), Vector2(0, -14), Vector2(-3.6, -16)], SKIN.darkened(0.05))
	for side: float in [-1.0, 1.0]:  # a wide white collar
		_shape([Vector2(0, -14.0), Vector2(side * 3.6, -18.2), Vector2(side * 11.5, -15.4), Vector2(side * 9.5, -9.4), Vector2(side * 2.2, -10.0)], Color("fdfaf3"))
	_face(Vector2(0, -28), hair, Color("3f6ca8"), false)
	_blob([Vector2(-8.4, -29.5), Vector2(-8.4, -35.2), Vector2(0, -38), Vector2(8.4, -35.2), Vector2(8.4, -29.5), Vector2(6.4, -32.4), Vector2(2.2, -33.2), Vector2(-1.8, -32.2), Vector2(-6.0, -33.0)], hair)
	_blob([Vector2(-9.8, -36.0), Vector2(-12.2, -41.4), Vector2(-6, -46.4), Vector2(3, -46.6), Vector2(11.2, -42.8), Vector2(9.8, -36.0)], NAVY.lightened(0.08))
	for x: float in [-5.5, -0.5, 4.8]:
		draw_polyline(PackedVector2Array([Vector2(x * 0.7, -37), Vector2(x, -41), Vector2(x * 0.72, -45.4)]), NAVY.darkened(0.35), 0.6)
	_band_of_gems(-36.4, 9.6, NAVY)
	var quill := []
	for i in 12:
		quill.append(Vector2(7.2, -38).bezier_interpolate(Vector2(9.5, -50), Vector2(17, -52), Vector2(23.2, -42.5), i / 11.0))
	for i in range(1, 12):
		var way: Vector2 = ((quill[i] as Vector2) - quill[i - 1]).normalized()
		for side: float in [-1.0, 1.0]:
			_leaf(quill[i], (quill[i] as Vector2) + (way * 0.8 + way.orthogonal() * side) * 3.0 * sin(PI * (0.18 + i / 15.0)), 0.75, Color("f4f6fb") if i % 2 else Color("c5d6f0"))
	draw_polyline(PackedVector2Array(quill), NAVY.lightened(0.25), 0.5)
	_dot(Vector2(7.2, -37.4), 1.9, METAL)
	_dot(Vector2(7.2, -37.4), 1.1, RUBY)
	# a rolled letter
	_shape([Vector2(15.6, -29), Vector2(22.4, -29), Vector2(22.4, -12.5), Vector2(15.6, -12.5)], Color("f7e9c6"))
	for y: float in [-29.0, -12.5]:
		_puff(_box(Vector2(14.4, y - 1.5), Vector2(23.6, y + 1.5), 1.4), Color("ecd6a2"))
	for k in 4:
		draw_line(Vector2(17, -25.6 + k * 2.1), Vector2(21 - (k % 2) * 1.2, -25.6 + k * 2.1), Color("8a6a44"), 0.45)
	_hand(Vector2(18.8, -15.2), -PI * 0.55, Color("fdfaf3"))


func _cherries() -> void:
	_at(MIDDLE, 43)
	for stem: Array in [[Vector2(-0.42, 0.20), Vector2(-0.30, -0.35)], [Vector2(0.44, 0.34), Vector2(0.44, -0.35)]]:
		var line := PackedVector2Array()
		for i in 17:
			line.append((stem[0] as Vector2).bezier_interpolate(stem[1], Vector2(0.05, -0.70), Vector2(0.16, -0.90), i / 16.0))
		draw_polyline(line, Color("3f6a24"), 0.065)
		draw_polyline(line, Color("84b04a"), 0.022)
	_line([Vector2(0.08, -0.91), Vector2(0.25, -0.92)], 0.10, Color("6b4522"))
	_leaf(Vector2(0.16, -0.86), Vector2(-0.74, -0.66), 0.21, Color("2f8a3f"), Color("a5dba0"))
	for i in 4:
		var t := 0.25 + i * 0.16
		var mid := Vector2(0.16, -0.86).lerp(Vector2(-0.74, -0.66), t)
		for side: float in [-1.0, 1.0]:
			draw_line(mid, mid + Vector2(-0.11, side * 0.11 * (1.0 - absf(t - 0.5))), Color("a5dba0", 0.8), 0.014)
	for fruit: Array in [[Vector2(-0.43, 0.42), 0.43], [Vector2(0.42, 0.54), 0.42]]:
		var at: Vector2 = fruit[0]
		var r: float = fruit[1]
		_puff(_moved(_smooth([Vector2(0, -0.80), Vector2(0.55, -0.92), Vector2(1.0, -0.25), Vector2(0.72, 0.68), Vector2(0, 0.98), Vector2(-0.72, 0.68), Vector2(-1.0, -0.25), Vector2(-0.55, -0.92)]), at, r), Color("cf1730"))
		draw_arc(at + Vector2(0, 0.05), r * 0.80, 0.15, 1.5, 20, Color("ff8a86", 0.55), 0.05)
		_ellipse(at + Vector2(0, -0.80) * r, Vector2(0.24, 0.09) * r, 0.0, Color("7c0c1c"))
		_shine(at + Vector2(-0.40, -0.36) * r, Vector2(0.24, 0.15) * r, -0.7, 1.3)
		_shine(at + Vector2(-0.58, 0.02) * r, Vector2(0.07, 0.10) * r, 0.1, 0.9)


func _lemon() -> void:
	_at(MIDDLE, 43)
	var skin := Color("f2c21c")
	_line([Vector2(0.26, -0.72), Vector2(0.34, -0.90)], 0.08, Color("6b5a24"))
	_leaf(Vector2(0.30, -0.78), Vector2(-0.50, -0.94), 0.17, Color("2f8a3f"), Color("a5dba0"))
	_leaf(Vector2(0.32, -0.80), Vector2(0.88, -0.74), 0.13, Color("3a9a48"), Color("a5dba0"))
	_blob([Vector2(0.28, -0.78), Vector2(0.56, -0.58), Vector2(0.76, -0.14), Vector2(0.62, 0.36), Vector2(0.20, 0.62), Vector2(-0.16, 0.66), Vector2(-0.42, 0.82), Vector2(-0.52, 0.68), Vector2(-0.62, 0.40), Vector2(-0.68, -0.06), Vector2(-0.44, -0.52), Vector2(0.0, -0.74)], skin)
	for i in 60:  # pores in the rind
		var spot := Vector2(0.02, -0.06) + Vector2.from_angle(_chance.randf() * TAU) * sqrt(_chance.randf()) * Vector2(0.60, 0.60)
		draw_circle(spot, 0.013, Color("b9860e", 0.75))
		draw_circle(spot + Vector2(-0.008, -0.010), 0.008, Color("fff3a8", 0.8))
	_shine(Vector2(-0.22, -0.36), Vector2(0.20, 0.10), -0.7, 1.2)
	_ellipse(Vector2(0.40, 0.50), Vector2(0.50, 0.48), 0.0, skin.darkened(0.06))  # half of another, cut open
	draw_circle(Vector2(0.40, 0.50), 0.415, Color("fff6d0"))
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		var wedge := PackedVector2Array([Vector2(0.40, 0.50) + Vector2.from_angle(a) * 0.05])
		for k in 7:
			wedge.append(Vector2(0.40, 0.50) + Vector2.from_angle(a + lerpf(-0.29, 0.29, k / 6.0)) * (0.365 if k in [1, 2, 3, 4, 5] else 0.33))
		draw_colored_polygon(wedge, Color("ffd938"))
		for k in 3:
			var way := Vector2.from_angle(a + (k - 1) * 0.15)
			draw_line(Vector2(0.40, 0.50) + way * 0.14, Vector2(0.40, 0.50) + way * (0.30 - absf(k - 1) * 0.02), Color("fff2a0"), 0.018)


func _grapes() -> void:
	_at(MIDDLE, 43)
	_line([Vector2(0.04, -0.58), Vector2(0.10, -0.94)], 0.10, Color("6b4522"))
	var curl := PackedVector2Array()
	for i in 40:
		var t := i / 39.0
		curl.append(Vector2(0.16, -0.70) + Vector2(t * 0.52, -0.10 - 0.06 * t) + Vector2.from_angle(t * TAU * 1.9) * 0.10 * (1.0 - t * 0.5))
	draw_polyline(curl, Color("5f8f34"), 0.035)
	var order := [[-0.50, -0.30], [0.52, -0.30], [-0.26, -0.44], [0.28, -0.44], [0.0, -0.40], [-0.38, -0.04], [0.40, -0.04], [-0.14, -0.14], [0.14, -0.12], [-0.25, 0.20], [0.27, 0.20], [0.0, 0.14], [-0.12, 0.46], [0.15, 0.46], [0.02, 0.74]]
	for i in order.size():
		var at := Vector2(order[i][0], order[i][1] + 0.05)
		draw_circle(at + Vector2(0.015, 0.03), 0.213, Color("2b0f3c"))
		_dot(at, 0.20, [Color("7a35a4"), Color("6a2b94"), Color("8a44b4")][i % 3])
		_arc(at, 0.145, 20, 100, 0.035, Color("d59cf0", 0.55))
		_shine(at + Vector2(-0.07, -0.08), Vector2(0.06, 0.04), -0.7, 1.3)
	var leaf := [Vector2(0.06, -0.62), Vector2(-0.14, -0.86), Vector2(-0.34, -0.80), Vector2(-0.48, -0.96), Vector2(-0.60, -0.74), Vector2(-0.86, -0.72), Vector2(-0.70, -0.50), Vector2(-0.74, -0.30), Vector2(-0.48, -0.36), Vector2(-0.28, -0.26), Vector2(-0.20, -0.46)]
	_shape(leaf, Color("35933f"))
	for tip: Vector2 in [Vector2(-0.44, -0.84), Vector2(-0.74, -0.68), Vector2(-0.62, -0.40), Vector2(-0.30, -0.36)]:
		draw_line(Vector2(0.0, -0.63), tip, Color("a5dba0"), 0.022)


func _watermelon() -> void:
	_at(MIDDLE + Vector2(0, -3), 45)
	var heart := Vector2(0, -0.42)
	for layer: Array in [[1.28, Color("1f6b34")], [1.215, Color("58a84c")], [1.155, Color("e9f3cf")], [1.10, Color("e5344a")]]:
		var slice := PackedVector2Array([heart + Vector2(0, -0.28 * (layer[0] / 1.28))])
		for i in 31:
			slice.append(heart + Vector2(0, -0.28) + Vector2.from_angle(lerpf(PI * 0.5 - 0.72, PI * 0.5 + 0.72, i / 30.0)) * layer[0] * 1.17)
		_puff(slice, layer[1])
	for i in 11:  # dark stripes on the rind
		var a := lerpf(PI * 0.5 - 0.68, PI * 0.5 + 0.68, i / 10.0)
		var way := Vector2.from_angle(a)
		draw_line(heart + Vector2(0, -0.28) + way * 1.435, heart + Vector2(0, -0.28) + way.rotated(0.02) * 1.49, Color("0f4a22"), 0.05)
	for i in 60:  # sugary flesh
		var t := sqrt(_chance.randf())
		var spot := heart + Vector2(0, -0.20) + Vector2.from_angle(PI * 0.5 + _chance.randf_range(-0.66, 0.66) * 0.95) * t * 1.18
		draw_circle(spot, 0.016, Color("ff9a9c", 0.7))
	for seed: Array in [[0.0, -0.20], [-0.17, 0.05], [0.18, 0.08], [0.0, 0.30], [-0.36, 0.33], [0.38, 0.32], [-0.18, 0.56], [0.19, 0.57], [-0.52, 0.52], [0.54, 0.50]]:
		var at := Vector2(seed[0], seed[1] - 0.06)
		var turn := atan2(at.x, 1.2) * -1.0
		_ellipse(at, Vector2(0.050, 0.082), turn, Color("2a1512"))
		draw_circle(at + Vector2(-0.014, -0.025), 0.015, Color("f5dcd0"))
	_shine(Vector2(-0.10, -0.38), Vector2(0.05, 0.16), 0.5, 0.9)


# --- Neon signs ---

func _tube(points: Array, color: Color, closed := false) -> void:
	var line := PackedVector2Array(points)
	if points.size() <= 20 and closed:
		line = _smooth(points)
	elif points.size() <= 20:
		line = PackedVector2Array()
		for i in points.size() - 1:
			for k in 10:
				line.append((points[i] as Vector2).cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], k / 10.0))
		line.append(points[-1])
	if closed:
		line.append(line[0])
		line.append(line[1])
	for glow: Array in [[0.20, 0.10], [0.14, 0.16], [0.095, 0.30]]:
		_band(line, glow[0], Color(color, glow[1]))
	_band(line, 0.058, color)
	_band(line, 0.024, color.lerp(Color.WHITE, 0.72))
	for end: Vector2 in ([] if closed else [line[0], line[-1]]):
		draw_circle(end, 0.03, color)


## A see-through ribbon with blunt joins, as sharp corners would grow spikes.
func _band(line: PackedVector2Array, wide: float, color: Color) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in line.size():
		var side := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized().orthogonal() * wide / 2
		left.append(line[i] + side)
		right.append(line[i] - side)
	for i in line.size() - 1:
		draw_primitive(PackedVector2Array([left[i], right[i], right[i + 1], left[i + 1]]), PackedColorArray([color, color, color, color]), PackedVector2Array())


func _neon(season: int) -> void:
	_at(MIDDLE, 46)
	_puff(_box(Vector2(-0.84, -0.80), Vector2(0.84, 1.0), 0.16), METAL)
	_puff(_box(Vector2(-0.69, -0.65), Vector2(0.69, 0.85), 0.09), Color("1a1730"))
	for i in 26:  # a marquee of bulbs
		var t := i / 26.0 * 4.0
		var along := t - int(t)
		var a: Vector2 = [Vector2(-0.765, -0.725), Vector2(0.765, -0.725), Vector2(0.765, 0.925), Vector2(-0.765, 0.925)][int(t)]
		var b: Vector2 = [Vector2(0.765, -0.725), Vector2(0.765, 0.925), Vector2(-0.765, 0.925), Vector2(-0.765, -0.725)][int(t)]
		_bulb(a.lerp(b, along), 0.036, i % 2 == 0)
	match season:
		0:  # a tulip and a butterfly
			_tube([Vector2(-0.06, 0.70), Vector2(-0.10, 0.45), Vector2(-0.08, 0.14)], Color("58e07a"))
			_tube([Vector2(-0.07, 0.62), Vector2(-0.34, 0.50), Vector2(-0.46, 0.18), Vector2(-0.24, 0.34), Vector2(-0.08, 0.56)], Color("58e07a"))
			_tube([Vector2(-0.05, 0.64), Vector2(0.20, 0.54), Vector2(0.32, 0.26)], Color("58e07a"))
			_tube([Vector2(-0.08, 0.10), Vector2(-0.36, -0.02), Vector2(-0.38, -0.44), Vector2(-0.22, -0.26), Vector2(-0.08, -0.50), Vector2(0.06, -0.26), Vector2(0.22, -0.44), Vector2(0.20, -0.02)], Color("ff5fa8"), true)
			for side: float in [-1.0, 1.0]:
				_tube([Vector2(0.44, -0.24), Vector2(0.44 + side * 0.15, -0.42), Vector2(0.44 + side * 0.17, -0.22), Vector2(0.44 + side * 0.10, -0.08)], Color("ffd34d"), true)
		1:  # a sun over the waves
			var sun := []
			for i in 30:
				sun.append(Vector2(0, -0.06) + Vector2.from_angle(TAU * i / 30.0) * 0.245)
			_tube(sun, Color("ffc62e"), true)
			for i in 10:
				var way := Vector2.from_angle(TAU * i / 10.0 - PI / 2)
				if way.y < 0.75:
					_tube([Vector2(0, -0.06) + way * 0.35, Vector2(0, -0.06) + way * 0.42, Vector2(0, -0.06) + way * (0.52 if i % 2 == 0 else 0.47)], Color("ff8a3a"))
			for row in 2:
				var wave := []
				for i in 34:
					wave.append(Vector2(-0.52 + i * 0.0315, 0.50 + row * 0.19 + sin(i * 0.57 + row * 1.6) * 0.055))
				_tube(wave, Color("37c8f5") if row == 0 else Color("4f8bff"))
		2:  # a maple leaf
			var leaf := []
			for p: Vector2 in [Vector2(0, -0.54), Vector2(0.11, -0.30), Vector2(0.27, -0.37), Vector2(0.23, -0.08), Vector2(0.40, -0.19), Vector2(0.55, -0.11), Vector2(0.50, 0.06), Vector2(0.57, 0.16), Vector2(0.30, 0.33), Vector2(0.34, 0.45), Vector2(0.05, 0.40)]:
				leaf.append(p)
			var outline := PackedVector2Array(leaf)
			for i in range(leaf.size() - 1, 0, -1):
				outline.append(Vector2(-leaf[i].x, leaf[i].y))
			_tube(Array(outline), Color("ff7a2c"), true)
			_tube([Vector2(0, -0.28), Vector2(0, 0.20), Vector2(0.02, 0.72)], Color("ffc62e"))
			for side: float in [-1.0, 1.0]:
				_tube([Vector2(0, 0.22), Vector2(side * 0.16, 0.08), Vector2(side * 0.34, -0.02)], Color("ffc62e"))
		3:  # a snowflake
			for i in 6:
				var way := Vector2.from_angle(TAU * i / 6.0 - PI / 2)
				var side := way.orthogonal()
				var heart := Vector2(0, 0.10)
				_tube([heart + way * 0.04, heart + way * 0.30, heart + way * 0.58], Color("6fe4ff"))
				_tube([heart + way * 0.50 + side * 0.15, heart + way * 0.36, heart + way * 0.50 - side * 0.15], Color("8fb4ff"))
				_tube([heart + way * 0.30 + side * 0.10, heart + way * 0.20, heart + way * 0.30 - side * 0.10], Color("6fe4ff"))


# --- The joker ---

func _joker() -> void:
	_at(Vector2(0, 2), 43.5)
	var parts := [
		[[Vector2(-0.44, 0.42), Vector2(-0.50, 0.05), Vector2(-0.74, -0.16), Vector2(-0.92, 0.20), Vector2(-0.98, 0.10), Vector2(-0.86, -0.42), Vector2(-0.48, -0.50), Vector2(-0.12, -0.10), Vector2(-0.10, 0.42)], Color("7a3aa8"), Vector2(-0.93, 0.24)],
		[[Vector2(0.44, 0.42), Vector2(0.50, 0.05), Vector2(0.74, -0.16), Vector2(0.92, 0.20), Vector2(0.98, 0.10), Vector2(0.86, -0.42), Vector2(0.48, -0.50), Vector2(0.12, -0.10), Vector2(0.10, 0.42)], FELT, Vector2(0.93, 0.24)],
		[[Vector2(-0.26, 0.42), Vector2(-0.28, 0.0), Vector2(-0.18, -0.50), Vector2(0.10, -0.94), Vector2(0.20, -0.90), Vector2(0.16, -0.50), Vector2(0.30, 0.0), Vector2(0.26, 0.42)], RUBY, Vector2(0.18, -0.98)],
	]
	for part: Array in parts:
		_blob(part[0], part[1])
	for side: float in [-1.0, 1.0]:  # diamonds sewn on the outer two
		for spot: Vector3 in [Vector3(0.36, 0.16, 0.10), Vector3(0.55, -0.16, 0.10), Vector3(0.76, -0.30, 0.075)]:
			_suit(3, Vector2(side * spot.x, spot.y), spot.z, Color("f6d777"), side * spot.y * -0.8)
	for stripe: float in [0.26, 0.02, -0.22, -0.45]:
		_suit(1, Vector2(0.005, stripe), 0.095 - absf(stripe - 0.02) * 0.05, Color("f6d777"))
	for i in 7:  # a collar of points, each with its own bell
		var x := (i - 3) * 0.225
		var low := 0.80 - absf(i - 3) * 0.045
		_shape([Vector2(x - 0.13, 0.42), Vector2(x + 0.13, 0.42), Vector2(x * 1.1, low)], [RUBY, FELT, Color("7a3aa8")][(i + 1) % 3])
		_jingle(Vector2(x * 1.1, low + 0.02), 0.062)
	_puff(_box(Vector2(-0.64, 0.33), Vector2(0.64, 0.52), 0.07), METAL)
	for i in 7:
		_suit(i % 4, Vector2((i - 3) * 0.165, 0.425), 0.06, NIGHT if i % 2 == 0 else RUBY)
	for part: Array in parts:
		_jingle(part[2], 0.115)


func _jingle(at: Vector2, r: float) -> void:
	_dot(at, r, METAL)
	draw_line(at + Vector2(-0.75, 0.12) * r, at + Vector2(0.75, 0.12) * r, METAL.darkened(0.55), r * 0.16)
	draw_circle(at + Vector2(0, 0.52) * r, r * 0.17, METAL.darkened(0.6))
	draw_circle(at + Vector2(-0.35, -0.42) * r, r * 0.20, Color("fff6cf"))
