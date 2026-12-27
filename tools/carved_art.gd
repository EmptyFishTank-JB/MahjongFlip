extends "res://tools/tile_art.gd"
## The base for the hand-carved sets: lines cut by hand, never quite straight or even,
## with thin washes of colour. bake_faces.gd adds the uneven, watery pigment.

const WET := 0.55  # how uneven the paint is, for engrave.gdshader

var _wobble := FastNoiseLite.new()
var _cuts := 0
var _place := Vector2.ZERO  # where, how big and which way round lines are drawn
var _grow := 1.0
var _mirror := 1.0


func _init() -> void:
	_wobble.frequency = 0.06


func _put(place := Vector2.ZERO, grow := 1.0, mirror := false) -> void:
	_place = place
	_grow = grow
	_mirror = -1.0 if mirror else 1.0


## "x,y x,y ..." as points, moved to where _put() says.
func _at(text: String) -> PackedVector2Array:
	var points := PackedVector2Array()
	for pair in text.split(" ", false):
		var part := pair.split(",")
		points.append(_place + Vector2(float(part[0]) * _mirror, float(part[1])) * _grow)
	return points


## A smooth line through the points, `loop` joining its ends.
func _smooth(points: PackedVector2Array, loop := false) -> PackedVector2Array:
	var out := PackedVector2Array()
	var count := points.size()
	for i in count if loop else count - 1:
		var a := points[i]
		var b := points[(i + 1) % count]
		var before := points[(i - 1 + count) % count] if loop else points[maxi(i - 1, 0)]
		var after := points[(i + 2) % count] if loop else points[mini(i + 2, count - 1)]
		var steps := maxi(2, ceili(a.distance_to(b) / 0.7))
		for step in steps:
			out.append(a.cubic_interpolate(b, before, after, step / float(steps)))
	out.append(points[0] if loop else points[count - 1])
	return out


## Cuts a line. It starts and ends thin, unless it's a `loop`.
func _cut(where: Variant, wide: float, color: Color, loop := false, thin := 0.35) -> void:
	var line := _smooth(_at(where) if where is String else where, loop)
	_ribbon(line, wide, color, loop, thin)


func _ribbon(line: PackedVector2Array, wide: float, color: Color, loop := false, thin := 0.35) -> void:
	_cuts += 1
	var count := line.size()
	if count < 2:
		return
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in count:
		var t := i / float(count - 1)
		var seed_at := _cuts * 37.0 + kind * 211.0
		var ends := 1.0 if loop else lerpf(thin, 1.0, smoothstep(0.0, 0.22, minf(t, 1.0 - t)))
		var fade := sin(PI * t) if loop else 1.0  # so a loop meets itself
		var half := wide * 0.5 * ends * (1.0 + 0.55 * _wobble.get_noise_2d(i * 1.3, seed_at) * fade)
		var way := (line[mini(i + 1, count - 1)] - line[maxi(i - 1, 0)]).normalized().orthogonal()
		if loop and (i == 0 or i == count - 1):
			way = (line[1] - line[count - 2]).normalized().orthogonal()
		var at := line[i] + way * _wobble.get_noise_2d(i * 0.7, seed_at + 90.0) * 0.8 * fade
		points.append_array([at + way * half, at - way * half])
		colors.append_array([color, color])
		if i > 0:
			var n := i * 2
			indices.append_array([n - 2, n - 1, n, n - 1, n + 1, n])
		if i == 0 or i == count - 1:
			draw_circle(at, half, color)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)


## Bare tile over whatever is behind, tinted with a thin wash if a colour is given.
func _fill(where: Variant, color := IVORY, strength := 0.0, smooth := true) -> void:
	var points: PackedVector2Array = _at(where) if where is String else where
	var shape := _smooth(points, true).slice(0, -1) if smooth else points
	if Geometry2D.triangulate_polygon(shape).is_empty():
		push_error("a wash crosses itself on kind %d: %s" % [kind, where])
		return
	draw_colored_polygon(shape, IVORY.lerp(color, strength))


func _circle(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var turn := randf() * TAU
	for i in 14:
		points.append(center + Vector2.from_angle(turn + TAU * i / 14.0) * radius)
	return points


func _ring(center: Vector2, radius: float, wide: float, color: Color) -> void:
	_cut(_circle(center, radius), wide, color, true)


func _spot(where: String, radius: float, color: Color) -> void:
	for at in _at(where):
		draw_circle(at, radius * _grow, color)
