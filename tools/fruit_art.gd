extends "res://tools/picture_art.gd"
## Ripe fruit, painted with smooth light: every shape is a fine mesh, colored point by
## point as if the sun were at the top left.

var fruit_spot := MIDDLE
var fruit_size := 43.0

const SUN := Vector3(-0.46, -0.58, 0.67)
const SHEEN := Vector3(-0.27, -0.34, 0.90)  # halfway between the sun and the eye


## A net of points, `across` by `down`, each placed and colored by where it is, 0 to 1 both ways.
func _net(across: int, down: int, place: Callable, paint: Callable) -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var corners := PackedInt32Array()
	for j in down + 1:
		for i in across + 1:
			var u := i / float(across)
			var v := j / float(down)
			points.append(place.call(u, v))
			colors.append(paint.call(u, v, points[-1]))
			if i < across and j < down:
				var n := j * (across + 1) + i
				corners.append_array([n, n + 1, n + across + 1, n + 1, n + across + 2, n + across + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), corners, points, colors)


## Something round and ripe inside this outline. `skin` gives the bare color at a place;
## `wet` is how much it shines and `glow` the light that comes through from behind.
func _ripe(outline: PackedVector2Array, center: Vector2, skin: Callable, wet := 0.6, glow := Color(0, 0, 0, 0), dim := Color(0.42, 0.30, 0.40)) -> void:
	var n := outline.size()
	_net(n, 26, func(u: float, v: float) -> Vector2:
		return center.lerp(outline[roundi(u * n) % n], sin(v * PI / 2)),
		func(u: float, v: float, p: Vector2) -> Color:
			var way := (outline[roundi(u * n) % n] - center).normalized()
			var t := sin(v * PI / 2)
			var normal := Vector3(way.x * t, way.y * t, sqrt(maxf(0.0, 1.0 - t * t)))
			var lit := maxf(0.0, normal.dot(SUN))
			var base: Color = skin.call(p)
			var dark := Color(base.r * dim.r, base.g * dim.g, base.b * dim.b)
			var c := dark.lerp(base, smoothstep(0.0, 0.62, lit)).lerp(base.lightened(0.28), smoothstep(0.66, 1.0, lit) * 0.75)
			var behind := maxf(0.0, normal.dot(Vector3(0.58, 0.70, 0.30)))
			c = c.lerp(Color(glow, 1.0), glow.a * pow(behind, 2.6))
			c = c.lerp(Color.WHITE, wet * smoothstep(0.935, 0.992, normal.dot(SHEEN)))
			return Color(c, 1.0))


func _round(r: Vector2, at: Vector2, turn := 0.0) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 56:
		line.append(at + (Vector2.from_angle(TAU * i / 56) * r).rotated(turn))
	return line


func _soft_shade(at: Vector2, r: Vector2, strength: float, color := Color(0.1, 0, 0.05), turn := 0.0) -> void:
	_net(28, 6, func(u: float, v: float) -> Vector2: return at + (Vector2.from_angle(u * TAU) * r * v).rotated(turn),
		func(_u: float, v: float, _p: Vector2) -> Color: return Color(color, strength * (1.0 - smoothstep(0.0, 1.0, v))))


## A leaf that bends along `bow`, toothed and veined, one half in the light.
func _true_leaf(base: Vector2, tip: Vector2, wide: float, bow: float, color: Color, teeth := 11.0) -> void:
	var lean := (tip - base).orthogonal()
	var rib := func(t: float) -> Vector2: return base.lerp(tip, t) + lean * bow * sin(PI * t)
	var edge := func(t: float, side: float) -> Vector2:
		var tooth := 1.0 + (0.07 * fposmod(t * teeth, 1.0) if teeth > 0.0 else 0.0)
		return rib.call(t) + lean.normalized() * side * wide * pow(sin(PI * pow(t, 0.78)), 0.85) * tooth
	for side: float in [-1.0, 1.0]:
		var sunny := lean.normalized().dot(Vector2(-0.5, -0.8)) * side > 0
		_net(44, 8, func(u: float, v: float) -> Vector2: return (rib.call(u) as Vector2).lerp(edge.call(u, side), v),
			func(u: float, v: float, _p: Vector2) -> Color:
				var ridge := 0.5 + 0.5 * cos((u * 7.0 - v * 1.5) * TAU)  # puckered between the veins
				var c := color.darkened(0.34 - 0.30 * sin(PI * v * 0.9)).lerp(color.lightened(0.34), (0.50 if sunny else 0.10) * (0.35 + 0.65 * (1.0 - ridge)))
				return c.darkened(0.25 * (1.0 - smoothstep(0.0, 0.16, u))))
		for k in 6:
			var t := 0.12 + k * 0.125
			var from: Vector2 = rib.call(t)
			var to := (rib.call(minf(t + 0.19, 1.0)) as Vector2).lerp(edge.call(minf(t + 0.19, 1.0), side), 0.86)
			_taper(from, from.lerp(to, 0.5) - lean.normalized() * side * wide * 0.05, to, 0.020, 0.005, color.lightened(0.46))
	for i in 20:
		var a: Vector2 = rib.call(i / 20.0)
		var b: Vector2 = rib.call((i + 1) / 20.0)
		draw_line(a, b, color.lightened(0.55), lerpf(0.042, 0.010, i / 20.0))


func _taper(a: Vector2, b: Vector2, c: Vector2, from: float, to: float, color: Color) -> void:
	var last := a
	for i in range(1, 11):
		var t := i / 10.0
		var at := a.lerp(b, t).lerp(b.lerp(c, t), t)
		draw_line(last, at, color, lerpf(from, to, t))
		last = at


## A stem with one side in the light.
func _stem(points: Array, from: float, to: float, color: Color) -> void:
	_net(6, 30, func(u: float, v: float) -> Vector2: return _along(points, v) + _across(points, v) * (u - 0.5) * lerpf(from, to, v),
		func(u: float, v: float, _p: Vector2) -> Color:
			var facing := _across(points, v).dot(Vector2(-0.62, -0.78)) * (u * 2 - 1)
			return color.darkened(0.45).lerp(color.lightened(0.34), smoothstep(-0.9, 0.8, facing)))


func _across(points: Array, t: float) -> Vector2:
	return (_along(points, minf(t + 0.02, 1.0)) - _along(points, maxf(t - 0.02, 0.0))).orthogonal().normalized()


func _along(points: Array, t: float) -> Vector2:
	return (points[0] as Vector2).bezier_interpolate(points[1], points[2], points[3], t)


# --- The four ---

func _cherries() -> void:
	_at(fruit_spot, fruit_size)
	_true_leaf(Vector2(0.20, -0.84), Vector2(0.98, -0.50), 0.19, 0.16, Color("2c8a3c"))
	_stem([Vector2(0.14, -0.88), Vector2(-0.02, -0.55), Vector2(-0.36, -0.28), Vector2(-0.42, 0.20)], 0.085, 0.052, Color("5f8f34"))
	_stem([Vector2(0.18, -0.88), Vector2(0.24, -0.50), Vector2(0.46, -0.20), Vector2(0.43, 0.34)], 0.085, 0.052, Color("5f8f34"))
	_true_leaf(Vector2(0.12, -0.86), Vector2(-0.90, -0.60), 0.24, -0.17, Color("379a45"))
	_stem([Vector2(0.05, -0.92), Vector2(0.12, -0.96), Vector2(0.22, -0.95), Vector2(0.30, -0.88)], 0.13, 0.12, Color("7a5230"))
	for fruit: Array in [[Vector2(-0.44, 0.46), 0.46, 0.10], [Vector2(0.44, 0.57), 0.43, -0.12]]:
		var at: Vector2 = fruit[0]
		var r: float = fruit[1]
		var line := PackedVector2Array()
		for i in 64:  # plump, dipping where the stem goes in
			var a := TAU * i / 64 - PI / 2
			var dip := 0.20 * exp(-pow(wrapf(a + PI / 2, -PI, PI) / 0.34, 2)) + 0.035 * exp(-pow(wrapf(a - PI / 2, -PI, PI) / 0.25, 2))
			line.append(at + (Vector2(cos(a) * 1.02, sin(a) * 0.97) * (1.0 - dip) * r).rotated(fruit[2]))
		var flecks := []
		for i in 46:
			flecks.append(at + Vector2.from_angle(_chance.randf() * TAU) * sqrt(_chance.randf()) * r * 0.9)
		_ripe(line, at, func(p: Vector2) -> Color:
			var q := (p - at) / r
			return Color("d3122e").lerp(Color("8f0a26"), clampf(0.35 + q.y * 0.45 + 0.22 * sin(q.x * 3.0 + q.y * 2.0), 0, 1)), 0.0, Color("ff5a52", 0.75))
		for f: Vector2 in flecks:
			draw_circle(f, 0.008, Color("ff9a86", 0.30))
		var dent := at + Vector2(0, -0.70 * r).rotated(fruit[2])  # the hollow, and the stem's foot in it
		_soft_shade(dent, Vector2(0.44, 0.24) * r, 0.95, Color("3c0410"), fruit[2])
		_soft_shade(dent + Vector2(0, 0.15) * r, Vector2(0.40, 0.10) * r, 0.50, Color("ff8d84"), fruit[2])
		_stem([dent + Vector2(0.01 if r < 0.45 else 0.02, -0.22 * r), dent + Vector2(0, -0.12 * r), dent + Vector2(0, -0.06 * r), dent + Vector2(0, 0.02 * r)], 0.052, 0.085, Color("5f8f34"))
		_gleam(at + Vector2(-0.42, -0.34) * r, r * 0.30, 0.85, Color("ffe1dc"))
		_gleam(at + Vector2(-0.62, 0.10) * r, r * 0.11, 0.55, Color("ffd0ca"))


## A window's reflection, bent around the fruit, fading at its edges.
func _gleam(at: Vector2, r: float, strength: float, color: Color) -> void:
	_net(16, 12, func(u: float, v: float) -> Vector2:
		var p := Vector2(u * 2 - 1, v * 2 - 1)
		return at + Vector2(p.x * 0.60 + p.y * p.y * 0.34, p.y).rotated(0.72) * r,
		func(u: float, v: float, _p: Vector2) -> Color:
			var p := Vector2(u * 2 - 1, v * 2 - 1)
			return Color(color, strength * (1.0 - smoothstep(0.35, 1.0, absf(p.x))) * (1.0 - smoothstep(0.35, 1.0, absf(p.y))) * (1.0 - 0.35 * v)))


func _lemon() -> void:
	_at(fruit_spot, fruit_size)
	_true_leaf(Vector2(0.42, -0.66), Vector2(-0.42, -0.90), 0.20, -0.14, Color("2c8a3c"), 0.0)
	_true_leaf(Vector2(0.46, -0.66), Vector2(1.02, -0.28), 0.17, 0.16, Color("379a45"), 0.0)
	var at := Vector2(-0.10, -0.06)
	var lean := -0.86
	var line := PackedVector2Array()
	for i in 90:  # an oval with a nub at the flower end and a shoulder at the stem
		var a := TAU * i / 90
		var away := 1.0 + 0.215 * exp(-pow(wrapf(a - PI, -PI, PI) / 0.20, 2)) + 0.085 * exp(-pow(wrapf(a, -PI, PI) / 0.22, 2))
		line.append(at + (Vector2(cos(a) * 0.76, sin(a) * 0.59) * away).rotated(lean))
	_ripe(line, at, func(p: Vector2) -> Color:
		var q := (p - at).rotated(-lean)
		var end := smoothstep(0.58, 0.92, absf(q.x))
		return Color("ffd51f").lerp(Color("d9b81e"), end * 0.8).lerp(Color("f7c414"), 0.5 + 0.5 * sin(q.x * 9.0 + sin(q.y * 7.0))), 0.0, Color("ffdf5a", 0.60), Color(0.80, 0.56, 0.20))
	for i in 210:  # pores, each a dimple with a bright lip
		var q := Vector2.from_angle(_chance.randf() * TAU) * sqrt(_chance.randf())
		var p := at + (q * Vector2(0.72, 0.55)).rotated(lean)
		var r := 0.0125 * sqrt(1.05 - q.length_squared() * 0.8)
		draw_circle(p, r, Color("b07a08", 0.42))
		draw_circle(p + Vector2(0.008, 0.010), r * 0.75, Color("fff2a0", 0.55))
	_gleam(at + Vector2(-0.24, -0.28), 0.27, 0.80, Color("fff07a"))
	var knob := at + (Vector2(0.80, 0)).rotated(lean)
	_soft_shade(knob, Vector2(0.15, 0.09), 0.8, Color("6a5a10"), lean + PI / 2)
	_stem([knob + Vector2(0.06, -0.12), knob + Vector2(0.04, -0.08), knob + Vector2(0.02, -0.04), knob], 0.10, 0.12, Color("6f7a30"))
	# the other one, cut open
	var cut := Vector2(0.46, 0.50)
	_soft_shade(cut + Vector2(-0.13, -0.15), Vector2(0.53, 0.53), 0.85, Color("7a4c00"))
	_ripe(_round(Vector2(0.50, 0.49), cut), cut, func(_p: Vector2) -> Color: return Color("f6c818"), 0.0, Color(0, 0, 0, 0), Color(0.80, 0.56, 0.20))
	_net(60, 6, func(u: float, v: float) -> Vector2: return cut + Vector2(-0.008, -0.008) + Vector2.from_angle(u * TAU) * 0.445 * v,
		func(_u: float, v: float, _p: Vector2) -> Color: return Color("fff3bd").lerp(Color("fff9de"), smoothstep(0.7, 0.95, v)))
	for i in 9:
		var mid := TAU * i / 9 + 0.17 + _chance.randf_range(-0.03, 0.03)
		var half := 0.312
		var outer := 0.385
		_net(14, 10, func(u: float, v: float) -> Vector2:
			var r := lerpf(0.045, outer, v) - 0.035 * pow(absf(u * 2 - 1), 5.0) * v
			var inset := 0.016 / maxf(r, 0.05)
			return cut + Vector2.from_angle(mid + (u * 2 - 1) * maxf(half - inset, 0.02)) * r,
			func(u: float, v: float, _p: Vector2) -> Color:
				return Color("ffdc2e").lerp(Color("f2a90e"), 0.75 * pow(absf(u * 2 - 1), 2.4) + 0.40 * pow(v, 3.0)).lerp(Color("ffe95c"), 0.5 * (1.0 - v)))
		for k in 15:  # drops of juice, pointing at the heart
			var a := mid + _chance.randf_range(-0.21, 0.21)
			var r := _chance.randf_range(0.13, 0.33)
			var way := Vector2.from_angle(a)
			var o := way.orthogonal() * 0.0135
			var long := _chance.randf_range(0.05, 0.085)
			draw_colored_polygon(PackedVector2Array([cut + way * (r - long), cut + way * r + o, cut + way * (r + 0.02), cut + way * r - o]), Color("fff069", 0.60) if k % 3 else Color("e08f08", 0.45))
	for seed: Array in [[1.55, 0.17], [3.66, 0.20], [5.75, 0.16]]:
		var way := Vector2.from_angle(seed[0])
		var p := cut + way * float(seed[1])
		_ellipse(p, Vector2(0.050, 0.026), seed[0], Color("dcb56a"))
		draw_circle(p - way * 0.012 + Vector2(-0.006, -0.008), 0.010, Color("fff0cf"))


func _grapes() -> void:
	_at(fruit_spot, fruit_size)
	_stem([Vector2(0.20, -0.96), Vector2(0.12, -0.88), Vector2(0.08, -0.74), Vector2(0.06, -0.44)], 0.13, 0.08, Color("7a5230"))
	_stem([Vector2(-0.10, -0.99), Vector2(0.02, -0.97), Vector2(0.26, -0.95), Vector2(0.36, -0.99)], 0.10, 0.12, Color("7a5230"))
	var last := Vector2(0.16, -0.80)
	for i in range(1, 91):  # the tendril
		var t := i / 90.0
		var at := Vector2(0.16 + t * 0.70, -0.80 + 0.14 * sin(t * 3.0)) + Vector2.from_angle(t * TAU * 2.6 - 1.2) * 0.095 * smoothstep(0.1, 0.5, t) * (1.15 - t * 0.5)
		draw_line(last, at, Color("4f7d2c"), lerpf(0.045, 0.016, t))
		draw_line(last + Vector2(-0.006, -0.008), at + Vector2(-0.006, -0.008), Color("a8cf6a"), lerpf(0.014, 0.005, t))
		last = at
	# back ones first, the nearest last
	var bunch := [[-0.63, -0.22, 0.190, 0], [0.64, -0.20, 0.190, 0], [0.34, -0.42, 0.185, 0], [-0.30, -0.42, 0.185, 0], [-0.50, 0.14, 0.190, 0], [0.52, 0.15, 0.190, 0], [-0.33, 0.46, 0.185, 0], [0.34, 0.47, 0.185, 0], [0.02, -0.33, 0.200, 1],
		[-0.37, -0.12, 0.205, 1], [0.38, -0.10, 0.205, 1], [-0.19, 0.20, 0.205, 1], [0.24, 0.22, 0.205, 1], [-0.11, 0.54, 0.195, 1], [0.13, 0.64, 0.185, 1], [0.01, -0.02, 0.215, 2], [0.03, 0.38, 0.205, 2], [-0.01, 0.84, 0.165, 1]]
	_blob([Vector2(-0.58, -0.28), Vector2(0, -0.46), Vector2(0.58, -0.28), Vector2(0.50, 0.20), Vector2(0.30, 0.56), Vector2(0, 0.80), Vector2(-0.30, 0.54), Vector2(-0.50, 0.20)], Color("260a38"))
	for i in bunch.size():
		var at := Vector2(bunch[i][0], bunch[i][1] + 0.05)
		var r: float = bunch[i][2]
		var near: int = bunch[i][3]
		if near and i < bunch.size() - 1:
			_soft_shade(at + Vector2(0.01, 0.02), Vector2.ONE * r * 1.25, 0.85, Color("16041f"))
		var tone: Color = [Color("5a2180"), Color("6f2b9c"), Color("8036ae")][near].lerp(Color("8a2f86"), 0.30 * _chance.randf())
		var haze := _chance.randf() * TAU
		_ripe(_round(Vector2(r * 0.98, r * 1.03), at, _chance.randf_range(-0.3, 0.3)), at, func(p: Vector2) -> Color:
			var q := (p - at) / r
			var bloom := 0.5 + 0.5 * sin(q.x * 3.1 + haze) * cos(q.y * 2.7 + haze)  # the dust on a fresh grape
			return tone.lerp(Color("8f86d8"), 0.34 * bloom * smoothstep(0.5, -0.9, q.y)), 0.0, Color("e070d8", 0.80))
		_gleam(at + Vector2(-0.36, -0.40) * r, r * 0.27, 0.85, Color("f3e6ff"))
		if near:
			draw_arc(at, r * 0.80, 0.35, 1.35, 14, Color("f0a6ee", 0.32), r * 0.07)
		if i == 8:
			_vine_leaf()


## A grape leaf: five lobes, toothed, with a vein to each.
func _vine_leaf() -> void:
	var root := Vector2(-0.02, -0.60)
	var color := Color("3a9a42")
	var lobes := [[3.95, 0.48], [3.36, 0.90], [2.70, 0.74], [2.02, 0.45]]
	var edge := func(a: float) -> float:
		var far := 0.20
		for lobe: Array in lobes:
			far = maxf(far, lobe[1] * (1.0 - pow(clampf(absf(a - lobe[0]) / 0.47, 0, 1), 1.25) * 0.62))
		return far * (1.0 - 0.055 * absf(sin(a * 17.0)))
	var spot := func(u: float, v: float) -> Vector2:
		var a := lerpf(1.55, 4.55, u)
		var fade := smoothstep(0.0, 0.10, u) * smoothstep(1.0, 0.90, u)
		return root + Vector2(cos(a) * 1.0, sin(a) * 0.86) * float(edge.call(a)) * lerpf(0.35, 1.0, fade) * v
	_net(40, 6, func(u: float, v: float) -> Vector2: return (spot.call(u, v) as Vector2) + Vector2(0.03, 0.055), func(_u: float, v: float, _p: Vector2) -> Color: return Color(0.06, 0.0, 0.10, 0.45 * (1.0 - smoothstep(0.75, 1.0, v))))
	_net(150, 12, spot, func(u: float, v: float, _p: Vector2) -> Color:
		var a := lerpf(1.55, 4.55, u)
		var near := 9.0
		for lobe: Array in lobes:
			near = minf(near, absf(a - lobe[0]))
		var crease := exp(-pow(near / 0.07, 2)) * 0.30
		var c := color.darkened(0.30 * (1.0 - smoothstep(0.0, 0.45, v)) + crease)
		return c.lerp(color.lightened(0.40), 0.42 * smoothstep(0.02, 0.22, near) * sin(PI * minf(v, 0.95)) * (1.0 if a > 2.8 else 0.55)).lerp(Color("b7a63c"), 0.30 * smoothstep(0.90, 1.0, v)))
	for lobe: Array in lobes:
		var way := Vector2(cos(lobe[0]), sin(lobe[0]) * 0.86)
		var tip: Vector2 = root + way * lobe[1] * 0.94
		_taper(root, root.lerp(tip, 0.5) + way.orthogonal() * 0.03, tip, 0.034, 0.007, color.lightened(0.52))
		for k in 4:
			for side: float in [-1.0, 1.0]:
				var from := root.lerp(tip, 0.30 + k * 0.16)
				var to: Vector2 = from + way.normalized().rotated(side * 0.72) * lobe[1] * (0.25 - k * 0.045)
				_taper(from, from.lerp(to, 0.5), to, 0.014, 0.004, color.lightened(0.42))


func _watermelon() -> void:
	_at(fruit_spot + Vector2(0, 0.06) * fruit_size, fruit_size)
	# a thick slice: its heart at the top, the rind curving below
	var heart := Vector2(0.02, -0.92)
	var reach := 1.52
	var wide := 0.70
	var spot := func(u: float, r: float) -> Vector2:
		var a := PI / 2 + (0.5 - u) * 2 * wide
		return heart + Vector2(cos(a) * 1.03, sin(a)) * r
	# the rind's outside, seen below the cut, its stripes running round the melon
	_net(420, 10, func(u: float, v: float) -> Vector2: return (spot.call(u, reach) as Vector2) + Vector2(0, 0.17 * v * pow(sin(PI * u), 0.55)),
		func(u: float, v: float, _p: Vector2) -> Color:
			# stripes of uneven width, leaning away from the middle, with feathered edges
			var along := u + (u - 0.5) * 0.10 * v + 0.0035 * sin(v * 9.0 + u * 41.0) + 0.0025 * sin(v * 21.0 - u * 97.0)
			var wave := sin(along * 47.0 + 1.5 * sin(along * 13.0 + 0.8) + 0.9 * sin(along * 29.0))
			var c := Color("5cb24c").lerp(Color("14562c"), smoothstep(-0.55, 0.45, wave + 0.25 * sin(along * 19.0 + 2.0)))
			c = c.lerp(Color("2f8038"), 0.35 * smoothstep(0.3, 1.0, sin(along * 210.0 + v * 5.0)))
			return c.lightened(0.14 * (1.0 - v) * (1.0 - u)).darkened(0.50 * pow(v, 1.7)))
	# the face: flesh, then the pale part, then green
	_net(64, 44, func(u: float, v: float) -> Vector2: return spot.call(u, maxf(v, 0.0) * reach),
		func(u: float, v: float, p: Vector2) -> Color:
			var grain := 0.5 + 0.25 * sin(p.x * 23.0 + 3.0 * sin(p.y * 11.0)) + 0.25 * sin(p.y * 29.0 + 4.0 * sin(p.x * 9.0))
			var c := Color("f0384a").lerp(Color("d81f3a"), 0.55 * grain).lerp(Color("ff6a68"), 0.40 * smoothstep(0.35, 0.0, v))
			c = c.lerp(Color("f77f7c"), smoothstep(0.80, 0.872, v))
			c = c.lerp(Color("eef3cc"), smoothstep(0.862, 0.895, v))
			c = c.lerp(Color("bfe08a"), smoothstep(0.918, 0.945, v))
			c = c.lerp(Color("2f8a3a"), smoothstep(0.945, 0.965, v))
			c = c.lerp(Color("175c2c"), smoothstep(0.965, 1.0, v))
			var side := (u - 0.5) * 2
			return c.lightened(0.10 * clampf(-side, 0, 1)).darkened(0.20 * clampf(side, 0, 1) + 0.12 * smoothstep(0.86, 1.0, absf(side))))
	for i in 420:  # sugar in the flesh, running out from the heart
		var u := _chance.randf_range(0.03, 0.97)
		var v := sqrt(_chance.randf_range(0.02, 0.66))
		var p: Vector2 = spot.call(u, v * reach)
		var way := (p - heart).normalized() * _chance.randf_range(0.012, 0.045)
		draw_line(p, p + way, Color("ffb0aa", 0.38) if i % 2 else Color("a80f2a", 0.28), _chance.randf_range(0.008, 0.016))
	for pip: Array in [[0.50, 0.36], [0.30, 0.50], [0.69, 0.51], [0.50, 0.58], [0.16, 0.66], [0.84, 0.665], [0.355, 0.70], [0.635, 0.715], [0.24, 0.815], [0.50, 0.80], [0.765, 0.82]]:
		var p: Vector2 = spot.call(pip[0], (pip[1] - 0.065) * reach)
		var way := (p - heart).normalized()
		_soft_shade(p, Vector2(0.115, 0.080), 0.80, Color("8a0a22"), way.angle())
		var drop := PackedVector2Array()
		for i in 30:
			var a := TAU * i / 30
			drop.append(p + (Vector2(cos(a) * 0.074, sin(a) * 0.043 * (1.0 + 0.42 * cos(a)))).rotated(way.angle()))
		_ripe(drop, p, func(_p: Vector2) -> Color: return Color("3a201a"), 0.0, Color("8a5a40", 0.5))
		draw_circle(p + Vector2(-0.013, -0.016), 0.0115, Color("f0d4c4", 0.9))
	for side: float in [0.0, 1.0]:  # a wet edge down either side
		for i in 30:
			var t := i / 30.0
			draw_line((spot.call(side, (0.02 + t * 0.84) * reach) as Vector2), (spot.call(side, (0.05 + t * 0.84) * reach) as Vector2), Color("ffc2bc", 0.75) if side == 0.0 else Color("8a0c26", 0.6), 0.020)
