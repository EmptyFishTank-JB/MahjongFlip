extends "ink_faces.gd"
## The mat for the tarot set: a great tree at night. Above the ground it's black against the
## moon; below, its roots are the light, scratched out of the dark. Drawn `room` big.

const NIGHT := Color("201e2c")  # a little softer than the cards, so they stand out on it
const MOON := Color("e9e1cd")
const MOONS := 79.0  # how far out the month goes round
const DISC := 59.0

var room := Vector2(200, 246.3)
var _mid := Vector2.ZERO
var _leaves: Array[Array] = []


func _draw() -> void:
	_mid = room / 2
	_r.seed = 31
	draw_rect(Rect2(Vector2.ZERO, room), NIGHT)
	_scratches()
	_burst(_mid, DISC)
	_lit_half()
	_roots()
	_tree()
	_ground()
	_month()
	var sideways := room.x > room.y
	for c: Array in [[Vector2(25, 28), 0], [Vector2(-25, 28), 1], [Vector2(-25, -28), 2], [Vector2(25, -28), 3]]:
		var at: Vector2 = c[0]
		if sideways:
			at = Vector2(at.y, at.x)
		at += Vector2(room.x if at.x < 0 else 0.0, room.y if at.y < 0 else 0.0)
		_suit_in_light(c[1], at)
	for side: float in [-1.0, 1.0]:
		var out := Vector2(side, 0) if sideways else Vector2(0, side)
		_base = Transform2D(out.angle() + PI / 2 + 0.07 * side, Vector2.ONE * 0.98, 0.0, _mid + out * 105.5)
		_moth(0.50 if side < 0 else 0.0)
	_base = Transform2D.IDENTITY
	draw_set_transform(Vector2.ZERO)


# --- The sky ---

func _scratches() -> void:
	var drift := FastNoiseLite.new()
	drift.seed = 5
	drift.frequency = 0.016
	for i in 15000:  # thick in some places and thin in others, like weather
		var at := Vector2(_r.randf() * room.x, _r.randf() * room.y)
		var here := drift.get_noise_2dv(at) * 0.5 + 0.5
		if _r.randf() > smoothstep(0.30, 0.75, here) + 0.10:
			continue
		var lean := Vector2(0.16 + 0.5 * drift.get_noise_2d(at.y, at.x), 1).normalized()
		_pen([at, at + lean * _r.randf_range(1.2, 4.2)], _r.randf_range(0.10, 0.24), Color(MOON, _r.randf_range(0.18, 0.55)), 0.3, 0.0)
	for i in 230:
		var at := Vector2(_r.randf() * room.x, _r.randf() * room.y)
		draw_circle(at, _r.randf_range(0.14, 0.42), Color(MOON, _r.randf_range(0.5, 1.0)))
	for i in 15:
		_star(Vector2(_r.randf() * room.x, _r.randf() * room.y), _r.randf_range(1.2, 2.4), MOON)


## The dark scraped away all round something, in ragged strokes, the last of them colored.
func _burst(at: Vector2, r: float, colored := 0.5) -> void:
	var count := int(r * 15)
	for i in count:
		var a := TAU * (i + _r.randf()) / count
		var way := Vector2.from_angle(a)
		var from := at + way * (r - 1.5)
		var long := _r.randf_range(0.03, 0.12) * r + 1.6
		_pen([from, from + way * long], 0.34 + r * 0.006, MOON, 1.0, 0.0)
		if _r.randf() < colored:
			_pen([from + way * long * 0.55, from + way * long * _r.randf_range(1.15, 1.6)], 0.30 + r * 0.003, _hue(absf(fposmod(a / PI + 0.5, 2.0) - 1.0)), 0.3, 0.0)


func _hill(x: float) -> float:  # where the ground is, from the middle
	return 9.0 + 2.2 * sin(x * 0.055 + 0.6) + 0.8 * sin(x * 0.17) - 3.2 * exp(-x * x / 160.0)


func _lit_half() -> void:
	var line := PackedVector2Array()
	for i in 181:
		var p := Vector2.from_angle(-PI - 0.24 + (PI + 0.48) * i / 180.0) * DISC
		if p.y < _hill(p.x):
			line.append(_mid + p)
	var far: float = line[-1].x - _mid.x
	for i in range(1, 80):
		var x := lerpf(far, line[0].x - _mid.x, i / 80.0)
		line.append(_mid + Vector2(x, _hill(x)))
	draw_colored_polygon(line, MOON)
	for spot: Array in [[-31, -25, 9, 0.52], [25, -38, 11, 0.66], [37, -12, 7, 0.90], [-12, -45, 7, 0.60], [-43, -5, 5, 0.75]]:  # the moon's seas
		_wash(_mid + Vector2(spot[0], spot[1]), Vector2(spot[2], spot[2] * 0.8), _hue(spot[3]), 0.15)
		for k in 26:
			var p := _mid + Vector2(spot[0], spot[1]) + Vector2.from_angle(_r.randf() * TAU) * sqrt(_r.randf()) * float(spot[2])
			_pen([p, p + Vector2(_r.randf_range(1.2, 3.0), -0.4)], 0.16, Color(INK, 0.5), 0.2, 0.0)
	var wide := 260
	for i in wide:  # shade round the moon's rim
		var a := -PI * (i + _r.randf()) / wide
		var p := Vector2.from_angle(a) * (DISC - 0.6)
		_pen([_mid + p, _mid + p * _r.randf_range(0.90, 0.97)], 0.17, Color(INK, 0.55), 0.8, 0.0)


# --- The tree ---

## A limb from one point to the next, thinning as it goes.
func _limb(line: PackedVector2Array, from: float, to: float, color: Color) -> void:
	var n := line.size()
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in n:
		var side := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).orthogonal().normalized()
		var w := lerpf(from, to, i / float(n - 1)) / 2 * _r.randf_range(0.94, 1.06)
		left.append(line[i] + side * w)
		right.append(line[i] - side * w)
	for i in n - 1:
		draw_primitive(PackedVector2Array([left[i], left[i + 1], right[i + 1], right[i]]), PackedColorArray([color, color, color, color]), PackedVector2Array())
	draw_circle(line[-1], to / 2, color)


func _grow(at: Vector2, way: float, long: float, wide: float, depth: int, color: Color, root: bool) -> void:
	var bend := _r.randf_range(-0.35, 0.35)
	var end := at + Vector2.from_angle(way + bend * 0.4) * long
	var limit := DISC - (6.0 if root else 5.0)
	if end.length() > limit:
		end = at.lerp(end, 0.45)
		if end.length() > limit:
			return
		depth = maxi(depth, 7)
	if (root and end.y < _hill(end.x) + 3.0) or (not root and end.y > _hill(end.x) - 7.0):
		return
	var middle := at.lerp(end, 0.5) + Vector2.from_angle(way + PI / 2) * bend * long * 0.35
	var line := _flow([_mid + at, _mid + middle, _mid + end], false, 5)
	var thin := maxf(wide * 0.68, 0.20)
	_limb(line, wide, thin, color)
	if wide > 1.1:  # bark
		for k in int(wide * 7):
			var t := _r.randf()
			var p := line[mini(int(t * line.size()), line.size() - 2)] + Vector2(_r.randf_range(-0.36, 0.36), _r.randf_range(-0.36, 0.36)) * wide
			_pen([p, p + Vector2.from_angle(way) * _r.randf_range(1.2, 3.0)], 0.17, NIGHT if root else MOON, 0.5, 0.0)
	if root:
		if depth >= 7 and _r.randf() < 0.5:
			_leaves.append([end, way])
	elif depth >= 3:
		for k in (1 if depth < 5 else 2):
			_leaves.append([at.lerp(end, _r.randf_range(0.3, 1.0)), way + _r.randf_range(-1.4, 1.4)])
	if depth >= (7 if root else 8):
		return
	if not root and depth in [2, 3, 4]:  # twigs along the way, to fill the crown
		for k in 2:
			var from := at.lerp(end, _r.randf_range(0.35, 0.9))
			_grow(from, way + _r.randf_range(0.6, 1.2) * (1.0 if k else -1.0), long * 0.42, minf(thin * 0.45, 0.9), 6, color, false)
	var forks := 3 if _r.randf() < (0.30 if depth < 5 else 0.12) else 2
	var spread := _r.randf_range(0.55, 0.85) if not root else _r.randf_range(0.38, 0.72)
	for k in forks:
		var turn := lerpf(-spread, spread, k / float(forks - 1)) * _r.randf_range(0.65, 1.15)
		var next := way + turn
		next = lerp_angle(next, end.angle(), 0.12 if not root else 0.22)  # out into the open
		if root:
			next += _r.randf_range(-0.16, 0.16)
		_grow(end, next, long * _r.randf_range(0.70, 0.86), thin * (0.92 if k == 0 else 0.80), depth + 1, color, root)


func _tree() -> void:
	_leaves.clear()
	var top := Vector2(0.5, -11)
	var bark: Array[PackedVector2Array] = []
	var trunk := PackedVector2Array()
	for side: float in [-1.0, 1.0]:  # swelling where it meets the ground
		var edge := []
		for i in 9:
			var t := i / 8.0
			var half := 3.9 + 10.0 * pow(t, 3.6) + 0.5 * sin(t * 9.0 + side)
			edge.append(_mid + Vector2(side * half + sin(t * 3.0) * 0.8, lerpf(top.y, _hill(side * half) + 0.8, t)))
		var flowing := _flow(edge, false, 4)
		bark.append(flowing)
		if side > 0:
			flowing = flowing.duplicate()
			flowing.reverse()
		trunk.append_array(flowing)
	draw_colored_polygon(trunk, INK)
	for i in 120:  # the grain, following the trunk
		var across := _r.randf_range(0.05, 0.95)
		var from := _r.randi_range(0, bark[0].size() - 9)
		var line := []
		for k in [0, 4, 8]:
			line.append(bark[0][from + k].lerp(bark[1][from + k], across + 0.02 * sin(k + across * 20.0)))
		_pen(line, 0.16 + 0.10 * absf(across - 0.35), Color(MOON, 0.85), 0.2, 0.0)
	for limb: Array in [[-PI / 2 - 0.72, 15.5, 5.0, -2.3], [-PI / 2 + 0.78, 15.0, 4.8, 2.5], [-PI / 2 - 0.05, 14.0, 5.0, 0.3], [-PI / 2 - 1.22, 13.5, 2.8, -3.0], [-PI / 2 + 1.26, 14.0, 2.9, 3.0]]:
		_grow(top + Vector2(limb[3], 1.2 if absf(limb[3]) < 2.9 else 4.0), limb[0], limb[1], limb[2], 1, INK, false)
	for leaf in _leaves:
		var at: Vector2 = leaf[0]
		var a := atan2(at.x, -(at.y - 4.0))  # the colors go over the crown like a rainbow
		_small_leaf(_mid + at, float(leaf[1]), _r.randf_range(2.0, 3.3), _hue(clampf(0.5 + a / 2.9 + _r.randf_range(-0.05, 0.05), 0, 1)))


func _small_leaf(at: Vector2, way: float, long: float, color: Color) -> void:
	var w := Vector2.from_angle(way) * long
	var o := w.orthogonal() * 0.27
	draw_colored_polygon(PackedVector2Array([at, at + w * 0.28 + o * 0.85, at + w * 0.58 + o, at + w * 0.85 + o * 0.45, at + w, at + w * 0.85 - o * 0.45, at + w * 0.58 - o, at + w * 0.28 - o * 0.85]), color)
	_pen([at, at + w * 0.9], 0.26, INK, 1.0, 0.2)
	_pen([at + o * 0.2, at + w * 0.55 - o * 1.05, at + w], 0.24, INK, 0.5, 0.3)


func _roots() -> void:
	_leaves.clear()
	for i in 1100:  # soil
		var p := Vector2.from_angle(_r.randf_range(0.05, PI - 0.05)) * sqrt(_r.randf()) * (DISC - 2)
		if p.y > _hill(p.x) + 2:
			_pen([_mid + p, _mid + p + Vector2(_r.randf_range(0.6, 2.2), _r.randf_range(-0.3, 0.3))], 0.16, Color(MOON, 0.34), 0.2, 0.0)
	for i in 620:
		var a := _r.randf_range(-0.10, PI + 0.10)
		var p := Vector2.from_angle(a) * (DISC + 0.4)
		if p.y > _hill(p.x):
			_pen([_mid + p, _mid + p * _r.randf_range(0.93, 0.985)], 0.5, MOON, 1.0, 0.0)
	for limb: Array in [[PI / 2 + 0.05, 13.0, 4.6, 0.0], [PI / 2 + 0.62, 13.5, 4.2, -4.0], [PI / 2 - 0.66, 13.5, 4.3, 4.0], [PI / 2 + 1.12, 14.0, 3.6, -8.0], [PI / 2 - 1.10, 14.0, 3.6, 8.0]]:
		var x: float = limb[3]
		_grow(Vector2(x, _hill(x) + 0.5), limb[0], limb[1], limb[2], 1, MOON, true)
	for tip in _leaves:  # where they drink, a little light
		var at: Vector2 = tip[0]
		var color := _hue(clampf(0.5 - atan2(at.x, at.y) / 2.9, 0, 1))
		draw_circle(_mid + at, 1.05, NIGHT)
		draw_circle(_mid + at, _r.randf_range(0.5, 0.8), color)


func _ground() -> void:
	var x := -DISC + 1.5
	while x < DISC - 1.5:
		var at := Vector2(x, _hill(x) + 0.5)
		if at.length() < DISC - 0.5:
			var tall := _r.randf_range(1.4, 4.4) * (1.0 if absf(x) > 9 else 0.5)
			_pen([_mid + at, _mid + at + Vector2(_r.randf_range(-0.6, 0.6), -tall * 0.6), _mid + at + Vector2(_r.randf_range(-1.8, 1.8), -tall)], 0.55, INK, 1.0, 0.0)
			if _r.randf() < 0.5:
				_pen([_mid + at, _mid + at + Vector2(_r.randf_range(-0.5, 0.5), _r.randf_range(0.8, 2.6))], 0.20, MOON, 0.9, 0.0)
		x += 0.42
	for shroom: Array in [[-24.0, 1.25, 0.02], [-20.5, 0.8, 0.02], [27.0, 1.1, 0.15], [30.6, 1.5, 0.15], [34.0, 0.85, 0.15], [-38.0, 0.9, 0.95]]:
		var foot := _mid + Vector2(shroom[0], _hill(shroom[0]) + 0.2)
		var s: float = shroom[1]
		_pen([foot, foot + Vector2(0.3, -2.0) * s, foot + Vector2(0, -4.0) * s], 1.5 * s, INK, 1.0, 1.0)
		_pen([foot + Vector2(-0.1, -0.5) * s, foot + Vector2(0, -3.4) * s], 0.7 * s, MOON, 1.0, 1.0)
		var cap := _fill([foot + Vector2(-3.0, -3.5) * s, foot + Vector2(-2.0, -5.6) * s, foot + Vector2(0, -6.6) * s, foot + Vector2(2.0, -5.6) * s, foot + Vector2(3.0, -3.5) * s, foot + Vector2(0, -3.9) * s], _hue(shroom[2]))
		_outline(cap, 0.36)
		for dot: Vector2 in [Vector2(-1.3, -4.7), Vector2(0.3, -5.5), Vector2(1.5, -4.5)]:
			draw_circle(foot + dot * s, 0.36 * s, MOON)


# --- Round the tree ---

func _month() -> void:
	for i in 12:
		var a := -PI / 2 + TAU * i / 12
		_phase(_mid + Vector2.from_angle(a) * MOONS, 5.0 if i % 6 else 6.2, i / 12.0)
		for k in range(1, 8):  # a dotted way from each to the next
			if k > 1 and k < 7:
				draw_circle(_mid + Vector2.from_angle(a + TAU / 12 * k / 8.0) * MOONS, 0.42 if k == 4 else 0.26, MOON)


## The moon some way through its month: full at 0, new at a half.
func _phase(at: Vector2, r: float, t: float) -> void:
	draw_circle(at, r, INK)
	var lit := cos(t * TAU)  # 1 full, -1 new
	var side := 1.0 if t > 0.5 else -1.0
	if lit > -0.99:
		var shape := PackedVector2Array()
		for k in 33:
			var b := -PI / 2 + PI * k / 32.0
			shape.append(at + Vector2(cos(b) * r * side, sin(b) * r))
		for k in range(31, 0, -1):
			var b := -PI / 2 + PI * k / 32.0
			shape.append(at + Vector2(-cos(b) * r * side * lit, sin(b) * r))
		draw_colored_polygon(shape, MOON)
		for k in 34:
			var p := at + Vector2.from_angle(_r.randf() * TAU) * r * _r.randf_range(0.3, 0.92)
			if Geometry2D.is_point_in_polygon(p, shape) and Geometry2D.is_point_in_polygon(p + Vector2(1.2, 0.2), shape):
				_pen([p, p + Vector2(1.1, 0.15)], 0.15, Color(INK, 0.65), 0.3, 0.0)
		if lit > 0.3:
			_wash(at + Vector2(side * r * 0.25, r * 0.15), Vector2(r, r) * 0.38, _hue(0.55 + 0.4 * absf(t - 0.5)), 0.4)
	var rim := PackedVector2Array()
	for k in 60:
		rim.append(at + Vector2.from_angle(TAU * k / 60) * r)
	_outline(rim, 0.34, MOON)


## A cup, a wand, a sword and a coin, each in its own light.
func _suit_in_light(which: int, at: Vector2) -> void:
	var lumps := PackedVector2Array()
	for i in 90:
		var a := TAU * i / 90
		lumps.append(at + Vector2.from_angle(a) * (14.2 + 0.5 * sin(a * 3 + which) + 0.4 * sin(a * 7 + which * 2)))
	_burst(at, 14.6, 0.7)
	draw_colored_polygon(lumps, MOON)
	var tilt: float = [-0.10, 0.20, 0.42, 0.12][which]
	match which:
		0:
			draw_set_transform_matrix(Transform2D(tilt, Vector2.ONE * 0.60, 0.0, at) * Transform2D(0.0, Vector2(0, -33)))
			nib = 1.15
			_chalice(0.5)
		1:
			draw_set_transform_matrix(Transform2D(tilt, Vector2.ONE * 0.66, 0.0, at + Vector2(0, 1.8)))
			nib = 1.15
			_branch(37, 0.02)
		2:
			draw_set_transform_matrix(Transform2D(tilt, Vector2.ONE * 0.70, 0.0, at))
			_sword(Vector2(0, 19), Vector2(0, -20), 0.45)
		3:
			draw_set_transform_matrix(Transform2D(tilt, Vector2.ONE * 0.52, 0.0, at))
			_coin(Vector2.ZERO, 21, 0.3, true)
	nib = 1.0
	draw_set_transform(Vector2.ZERO)


## A moon moth, its wings like the sky's own leaves.
func _moth(tint: float) -> void:
	for side: float in [-1.0, 1.0]:
		draw_set_transform_matrix(_base * Transform2D(Vector2(side, 0), Vector2(0, 1), Vector2.ZERO))
		var low := _fill([Vector2(0.8, 0.5), Vector2(7, 1.5), Vector2(11.5, 5.0), Vector2(9.0, 9.0), Vector2(7.2, 12.5), Vector2(8.6, 16.5), Vector2(7.0, 17.3), Vector2(4.6, 12.5), Vector2(2.4, 7.0)], MOON)
		var high := _fill([Vector2(0.8, 0.8), Vector2(2.2, -3.6), Vector2(8.0, -8.0), Vector2(15.5, -10.0), Vector2(18.6, -8.6), Vector2(16.0, -3.4), Vector2(13.0, 1.0), Vector2(7.0, 2.4)], MOON)
		for wing: Array in [[low, Vector2(1, 2), 420, 0.10], [high, Vector2(1, -0.5), 620, 0.0]]:
			var root: Vector2 = wing[1]
			_fur(wing[0], wing[2], 3.0, 0.20, func(p: Vector2) -> Vector2: return root - p,
				func(p: Vector2) -> float: return clampf(1.15 - p.distance_to(root) / 10.0, 0.16, 0.9), INK)
			_fur(wing[0], int(wing[2] * 0.8), 2.6, 0.30, func(p: Vector2) -> Vector2: return root - p,
				func(p: Vector2) -> float: return smoothstep(6.0, 15.0, p.distance_to(root)) * 0.9, _hue(tint + wing[3]))
			_outline(wing[0], 0.42)
		for vein: Array in [[Vector2(1, -0.5), Vector2(8, -4.6), Vector2(16.5, -8.6)], [Vector2(1, 0), Vector2(8, -2.4), Vector2(15.5, -3.6)], [Vector2(1, 0.4), Vector2(7, 0.2), Vector2(12.6, 0.8)], [Vector2(1, 1.5), Vector2(6, 4.4), Vector2(10.6, 6)], [Vector2(1, 2), Vector2(4.5, 7.6), Vector2(7.6, 16.4)]]:
			_pen(vein, 0.28, INK, 1.0, 0.2)
		for eye: Array in [[Vector2(9.6, -4.6), 1.5], [Vector2(6.7, 5.0), 1.1]]:
			draw_circle(eye[0], eye[1] * 1.25, INK)
			draw_circle(eye[0], eye[1], _hue(tint + 0.16))
			draw_circle(eye[0], eye[1] * 0.55, MOON)
			draw_circle(eye[0], eye[1] * 0.30, INK)
		_pen([Vector2(0.5, -4.2), Vector2(2.6, -7.2), Vector2(5.8, -9.4)], 0.5, MOON, 1.0, 0.4)
		for k in 8:
			var p := Vector2(0.5, -4.2).bezier_interpolate(Vector2(1.8, -6.2), Vector2(3.6, -8.2), Vector2(5.8, -9.4), 0.2 + k * 0.1)
			_pen([p, p + Vector2(-1.0, -1.1) * (1.1 - k * 0.07)], 0.24, MOON, 1.0, 0.2)
			_pen([p, p + Vector2(1.3, 0.3) * (1.1 - k * 0.07)], 0.24, MOON, 1.0, 0.2)
	draw_set_transform_matrix(_base)
	var body := _fill([Vector2(0, -4.6), Vector2(1.5, -3.2), Vector2(1.5, 0), Vector2(1.1, 4.5), Vector2(0, 8.2), Vector2(-1.1, 4.5), Vector2(-1.5, 0), Vector2(-1.5, -3.2)], MOON)
	_fur(body, 260, 1.3, 0.24, func(_p: Vector2) -> Vector2: return Vector2(0.1, 1), func(p: Vector2) -> float: return 0.35 + 0.5 * absf(p.x))
	for k in 4:
		_pen([Vector2(-1.1 + k * 0.1, 1.6 + k * 1.4), Vector2(0, 2.0 + k * 1.4), Vector2(1.1 - k * 0.1, 1.6 + k * 1.4)], 0.36, INK, 0.6, 0.6)
	_outline(body, 0.36)
	draw_set_transform(Vector2.ZERO)
