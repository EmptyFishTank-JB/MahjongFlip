extends Node2D
## What's printed on the "Casino table" mat: a wheel, a betting grid, card places and
## lettering, in the colors of a real felt. Drawn 200 x 246.3, or 246.3 x 200 for a mat
## lying sideways. bake_prints.gd lays it on cloth.

const GOLD := Color("e3bd62")
const CREAM := Color("f1e7cc")
const RED := Color("b5202c")
const BLACK := Color("15171c")
const DEEP := Color("0a3d28")
## The order of a wheel with one zero.
const WHEEL := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const REDS := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]

var room := Vector2(200, 246.3)
var _font := SystemFont.new()
var _numbers := SystemFont.new()  # all the same height


func _draw() -> void:
	_font.font_names = ["Georgia", "Times New Roman"]
	_font.font_weight = 700
	_numbers.font_names = ["Times New Roman"]
	_numbers.font_weight = 700
	var wide := room.x > room.y
	_frame()
	if wide:
		_wheel(Vector2(room.x / 2, 82), 45)
		_grid(Rect2(37, 149, 172, 36))
		_arc_words("MAHJONG  FLIP", Vector2(room.x / 2, 82), 52.5, -PI / 2, 10.5, GOLD)
		for side: float in [-1.0, 1.0]:
			var x := room.x / 2 + side * 79
			for i in 2:
				_place(Vector2(x + side * (4.0 if i == 0 else -7.0), 43 + i * 50), 27, [0, 1, 2, 3][i * 2 + int(side > 0)], side * (0.10 - i * 0.2))
			_scroll(Vector2(x - side * 1, 131), side, 10.5)
	else:
		_wheel(Vector2(100, 121), 47)
		_grid(Rect2(20, 192, 160, 36))
		_arc_words("MAHJONG  FLIP", Vector2(100, 121), 55, -PI / 2, 11.5, GOLD)
		for i in 4:
			var along := (i - 1.5) / 1.5
			_place(Vector2(100 + along * 62, 34 + along * along * 9), 30, i, along * 0.20)
		for side: float in [-1.0, 1.0]:
			_scroll(Vector2(100 + side * 68, 170), side, 11.5)
			_star(Vector2(100 + side * 76, 104), 5.5, GOLD)
			_star(Vector2(100 + side * 82, 117), 3.0, GOLD)
			_star(Vector2(100 + side * 72, 88), 3.0, GOLD)


func _xf(points: PackedVector2Array, at: Vector2, r: float, turn := 0.0) -> PackedVector2Array:
	return Transform2D(turn, Vector2(r, r), 0.0, at) * points


func _heart() -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 60:
		var t := TAU * i / 60.0
		line.append(Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))) / 17.0 + Vector2(0, -0.12))
	return line


func _suit(which: int, at: Vector2, r: float, color: Color, turn := 0.0) -> void:
	if which in [0, 2]:
		var foot := PackedVector2Array()
		for side: float in [-1.0, 1.0]:
			for i in 9:
				var t := i / 8.0 if side < 0 else 1.0 - i / 8.0
				foot.append(Vector2(side * lerpf(0.06, 0.36, pow(t, 2.6)), lerpf(0.1, 0.98, t)))
		draw_colored_polygon(_xf(foot, at, r, turn), color)
	match which:
		0:
			var line := _heart()
			for i in line.size():
				line[i] = Vector2(line[i].x * 0.92, -line[i].y * 0.92 - 0.12)
			draw_colored_polygon(_xf(line, at, r, turn), color)
		1: draw_colored_polygon(_xf(_heart(), at, r, turn), color)
		2:
			for lobe: Vector2 in [Vector2(0, -0.5), Vector2(-0.47, 0.17), Vector2(0.47, 0.17), Vector2(0, -0.02)]:
				draw_circle(at + lobe.rotated(turn) * r, (0.45 if lobe.y != -0.02 else 0.24) * r, color)
		3:
			var line := PackedVector2Array()
			var ends := [Vector2(0, -1), Vector2(0.74, 0), Vector2(0, 1), Vector2(-0.74, 0)]
			for i in 4:
				for k in 8:
					line.append(ends[i].lerp(ends[(i + 1) % 4], k / 8.0) * (1.0 - 0.13 * sin(PI * k / 8.0)))
			draw_colored_polygon(_xf(line, at, r, turn), color)


func _star(at: Vector2, r: float, color: Color, points := 5) -> void:
	var line := PackedVector2Array()
	for i in points * 2:
		line.append(at + Vector2.from_angle(-PI / 2 + PI * i / points) * r * (1.0 if i % 2 == 0 else 0.42))
	draw_colored_polygon(line, color)


func _box(box: Rect2, r: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for corner: Array in [[Vector2(box.end.x - r, box.position.y + r), -0.25], [box.end - Vector2(r, r), 0.0], [Vector2(box.position.x + r, box.end.y - r), 0.25], [box.position + Vector2(r, r), 0.5]]:
		for i in 9:
			line.append(corner[0] + Vector2.from_angle(TAU * (corner[1] + i / 32.0)) * r)
	return line


func _loop(line: PackedVector2Array, wide: float, color: Color) -> void:
	var whole := line.duplicate()
	whole.append(line[0])
	whole.append(line[1])
	draw_polyline(whole, color, wide)


func _word(text: String, at: Vector2, tall: float, color: Color, turn := 0.0) -> void:
	var font := _numbers if text.is_valid_int() else _font
	var across := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 160).x
	draw_set_transform(at, turn, Vector2.ONE * tall / 115.0)
	draw_string(font, Vector2(-across / 2, 57), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 160, color)
	draw_set_transform(Vector2.ZERO)


## Words bent along a circle, `middle` is the angle they're centered on.
func _arc_words(text: String, at: Vector2, r: float, middle: float, tall: float, color: Color) -> void:
	var scale_by := tall / 115.0
	var total := 0.0
	for letter in text:
		total += _font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 160).x * scale_by + tall * 0.16
	var along := -total / 2
	for letter in text:
		var step := _font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 160).x * scale_by + tall * 0.16
		var angle := middle + (along + step / 2) / (r + tall / 2)
		if letter != " ":
			_word(letter, at + Vector2.from_angle(angle) * (r + tall / 2), tall, color, angle + PI / 2)
		along += step
	for side: float in [-1.0, 1.0]:  # a flourish at each end
		var end := middle + side * (total / 2 + 7.0) / (r + tall / 2)
		_suit(3, at + Vector2.from_angle(end) * (r + tall / 2), 2.9, RED, end + PI / 2)
		draw_arc(at, r + tall / 2, end + side * 0.07, end + side * 0.42, 24, color, 0.9)
		draw_circle(at + Vector2.from_angle(end + side * 0.45) * (r + tall / 2), 1.3, color)


## Gold lines around the edge, stepped in at the corners around a fan.
func _frame() -> void:
	for line: Array in [[9.5, 1.3, 11.0], [12.6, 0.5, 12.5]]:
		var d: float = line[0]
		var cut: float = line[2]
		var points := PackedVector2Array()
		for corner: Array in [[Vector2(d, d), 1.0, 1.0], [Vector2(room.x - d, d), -1.0, 1.0], [Vector2(room.x - d, room.y - d), -1.0, -1.0], [Vector2(d, room.y - d), 1.0, -1.0]]:
			var bend := PackedVector2Array()
			for k in 13:  # scooped corners
				var a := PI / 2 * k / 12.0
				bend.append((corner[0] as Vector2) + Vector2(cos(a) * corner[1], sin(a) * corner[2]) * cut)
			if corner[1] * corner[2] > 0:
				bend.reverse()
			points.append_array(bend)
		_loop(points, line[1], GOLD)
	for corner: Array in [[Vector2(9.5, 9.5), 0], [Vector2(room.x - 9.5, 9.5), 1], [room - Vector2(9.5, 9.5), 2], [Vector2(9.5, room.y - 9.5), 3]]:
		_suit(corner[1], corner[0] + (room / 2 - corner[0]).sign() * 2.0, 4.4, CREAM if corner[1] % 2 == 0 else RED.lightened(0.08), [0.0, 0.0, PI, PI][corner[1]])


func _wheel(at: Vector2, r: float) -> void:
	draw_circle(at, r, DEEP)
	for ring: Array in [[1.0, 1.5], [0.955, 0.5], [0.70, 0.9], [0.52, 0.9], [0.49, 0.4]]:
		draw_arc(at, r * ring[0], 0, TAU, 180, GOLD, ring[1])
	var n := WHEEL.size()
	for i in n:
		var a := TAU * i / n - PI / 2
		var half := PI / n
		var slice := PackedVector2Array()
		for k in 7:
			slice.append(at + Vector2.from_angle(a + lerpf(-half, half, k / 6.0)) * r * 0.94)
		for k in 7:
			slice.append(at + Vector2.from_angle(a + lerpf(half, -half, k / 6.0)) * r * 0.71)
		var number: int = WHEEL[i]
		draw_colored_polygon(slice, Color("1c7a4c") if number == 0 else (RED if number in REDS else BLACK))
		_word(str(number), at + Vector2.from_angle(a) * r * 0.855, 3.7, CREAM, a + PI / 2)
	for i in n:
		var way := Vector2.from_angle(TAU * (i + 0.5) / n - PI / 2)
		draw_line(at + way * r * 0.705, at + way * r * 0.95, GOLD, 0.5)
		draw_circle(at + way * r * 0.61, 0.75, GOLD)
	for i in 8:  # petals in the middle, and the four suits
		var way := Vector2.from_angle(TAU * i / 8 - PI / 2)
		if i % 2 == 0:
			_suit(i / 2, at + way * r * 0.345, r * 0.095, CREAM if i % 4 == 0 else RED.lightened(0.10), way.angle() + PI / 2)
		else:
			var side := way.orthogonal()
			var leaf := PackedVector2Array()
			for k in 13:
				leaf.append(at + way * r * lerpf(0.12, 0.46, k / 12.0) + side * sin(PI * k / 12.0) * r * 0.055)
			for k in 13:
				leaf.append(at + way * r * lerpf(0.46, 0.12, k / 12.0) - side * sin(PI * k / 12.0) * r * 0.055)
			_loop(leaf, 0.6, GOLD)
			draw_line(at + way * r * 0.17, at + way * r * 0.38, GOLD, 0.4)
	draw_circle(at, r * 0.155, GOLD)
	draw_circle(at, r * 0.13, DEEP)
	_star(at, r * 0.115, GOLD, 8)


## The numbers to bet on, 1 to 36 in threes with a zero at the end.
func _grid(box: Rect2) -> void:
	var step := Vector2(box.size.x / 13.0, box.size.y / 3.0)
	for i in 36:
		var at := box.position + Vector2(i / 3 + 1.5, 2.5 - i % 3) * step
		var oval := PackedVector2Array()
		for k in 36:
			oval.append(at + Vector2.from_angle(TAU * k / 36.0) * step * Vector2(0.39, 0.41))
		draw_colored_polygon(oval, RED if i + 1 in REDS else BLACK)
		_word(str(i + 1), at, 5.4, CREAM)
	for i in range(1, 14):
		draw_line(box.position + Vector2(i * step.x, 0), box.position + Vector2(i * step.x, box.size.y), CREAM, 0.6)
	for i in 4:
		draw_line(box.position + Vector2(step.x, i * step.y), box.position + Vector2(box.size.x, i * step.y), CREAM, 0.6)
	var zero := PackedVector2Array([box.position + Vector2(step.x, 0)])
	for k in 21:
		var a := -PI / 2 - PI * k / 20.0
		zero.append(box.position + Vector2(step.x, box.size.y / 2) + Vector2(cos(a) * step.x * 0.95, sin(a) * box.size.y / 2))
	draw_polyline(zero, CREAM, 0.6)
	_word("0", box.position + Vector2(step.x * 0.52, box.size.y / 2), 7.0, CREAM, -PI / 2)


## Where a card goes: a rounded outline with a suit in the middle.
func _place(at: Vector2, tall: float, suit: int, turn: float) -> void:
	var tone := CREAM if suit % 2 == 0 else Color("d8404a")
	var half := Vector2(tall * 0.36, tall * 0.5)
	for inset: Array in [[0.0, 0.9], [1.7, 0.4]]:
		var ring := _box(Rect2(-half + Vector2.ONE * inset[0], half * 2 - Vector2.ONE * inset[0] * 2), 2.6)
		_loop(Transform2D(turn, at) * ring, inset[1], GOLD)
	_suit(suit, at, tall * 0.19, tone, turn)
	for way: float in [-1.0, 1.0]:
		_suit(suit, at + (half - Vector2(4.2, 4.6)).rotated(turn) * way, tall * 0.055, tone, turn + (PI if way > 0 else 0.0))


## One long gold stem that winds into a curl at each end, with leaves along it.
func _scroll(at: Vector2, side: float, big: float) -> void:
	var line := PackedVector2Array([Vector2.ZERO])
	var heading := 0.0
	for way: float in [-1.0, 1.0]:  # out from the middle, tightening all the way
		heading = -0.5
		var end := Vector2.ZERO
		for i in 90:
			var t := i / 89.0
			heading += way * (0.012 + 0.17 * t * t * t + 0.05 * t)
			end += Vector2.from_angle(heading) * way * 0.040 * (1.0 - t * 0.62)
			if way < 0:
				line.insert(0, end)
			else:
				line.append(end)
	var place := Transform2D(0.0, Vector2(side, 1) * big, 0.0, at)
	for i in line.size() - 1:
		draw_line(place * line[i], place * line[i + 1], GOLD, lerpf(0.45, 1.7, sin(PI * i / line.size())))
		draw_circle(place * line[i], lerpf(0.45, 1.7, sin(PI * i / line.size())) / 2, GOLD)
	for tip: Vector2 in [line[0], line[-1]]:
		draw_circle(place * tip, 1.25, GOLD)
	for leaf: Array in [[62, 1.0, 0.42], [74, -1.0, 0.40], [91, 1.0, 0.46], [106, -1.0, 0.42], [118, 1.0, 0.36]]:
		var root: Vector2 = line[leaf[0]]
		var way: Vector2 = (line[leaf[0] + 1] - root).normalized().rotated(leaf[1] * 0.85) * leaf[2]
		var out := way.orthogonal() * 0.24
		var shape := PackedVector2Array()
		for k in 9:
			shape.append(place * (root + way * (k / 8.0) + out * sin(PI * pow(k / 8.0, 0.8))))
		for k in range(7, 0, -1):
			shape.append(place * (root + way * (k / 8.0) - out * sin(PI * pow(k / 8.0, 0.8)) * 0.55))
		draw_colored_polygon(shape, GOLD)
