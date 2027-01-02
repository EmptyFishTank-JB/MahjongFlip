extends "res://tools/tile_art.gd"
## The base for picture sets such as Animals: the suits are counts of three small
## pictures and every other tile is a picture of its own. The corner numbers and
## letters are the same as on the other sets, so the pairs work the same way.

const ROWS := [[1], [1, 1], [1, 1, 1], [2, 2], [2, 1, 2], [2, 2, 2], [2, 3, 2], [3, 2, 3], [3, 3, 3]]
const BIG := 0.93
const MIDDLE := Vector2(0, 12)  # of the room under the corner marks


func _init() -> void:
	fit = 0.9
	clear_numbers = true


func _draw() -> void:
	draw_rect(Rect2(-SIZE / 2.0, SIZE), IVORY)
	if kind < 27:
		_draw_suit(kind / 9, kind % 9 + 1)
		_mark(str(kind % 9 + 1), false, RED)
		return
	_draw_special(kind)
	draw_set_transform(Vector2.ZERO)
	if kind < 31:
		_mark(WIND_LETTERS[kind - 27], false, INK)
	elif kind < 34:
		_mark(DRAGON_LABELS[kind - 31], false, RED)
	elif bare:
		return
	elif kind < 38:  # a blossom, as any two flowers make a pair
		_flower_mark(Vector2(-MARK_EDGE + 9, MARK_Y + 1) / fit)
		_mark(str(kind - 33), true, RED)
	else:
		_mark(str(kind - 37), false, INK)
		_mark(SEASON_LABELS[kind - 38], true, RED)


func _draw_suit(suit: int, count: int) -> void:
	var rows: Array = ROWS[count - 1]
	var radius: float = [38.0, 21.0, 14.0][rows.size() - 1]
	var step_y: float = [0.0, 44.0, 29.5][rows.size() - 1]
	for r in rows.size():
		for c: int in rows[r]:
			var step_x := 27.5 if rows[r] == 3 else 40.0
			var at := MIDDLE + Vector2((c - (rows[r] - 1) / 2.0) * step_x, (r - (rows.size() - 1) / 2.0) * step_y)
			_draw_pip(suit, at, minf(radius, 13.2) if 3 in rows else radius, r)
	draw_set_transform(Vector2.ZERO)


## One of a suit's small pictures, inside a circle of this radius.
func _draw_pip(_suit: int, _at: Vector2, _radius: float, _row: int) -> void:
	pass


func _draw_special(_which: int) -> void:
	pass


# --- Shapes, drawn 1 unit big around (0, 0) after _at() ---
# Anything big enough is shaded like something round: lit from the top left, darker
# toward its edge. Godot's own edge smoothing is always 1 unit wide, which swamps
# pictures drawn this small, so none is used: the bake shrinks everything instead.

const LAYERS := 6
var _size := 1.0  # how much bigger things are drawn just now
var _chance := RandomNumberGenerator.new()


func _at(center: Vector2, size: float, turn := 0.0, mirror := false) -> void:
	if kind > 26 or kind % 9 == 0:  # the big pictures keep clear of the rounded edge
		center = MIDDLE + (center - MIDDLE) * BIG
		size *= BIG
	_size = size
	_chance.seed = 7
	draw_set_transform(center, turn, Vector2(-size if mirror else size, size))


func _shape(points: Array, color: Color) -> void:
	_puff(PackedVector2Array(points), color)


func _puff(outline: PackedVector2Array, color: Color) -> void:
	var box := Rect2(outline[0], Vector2.ZERO)
	for p in outline:
		box = box.expand(p)
	var thick := minf(box.size.x, box.size.y)
	if thick * _size < 5.0:
		draw_colored_polygon(outline, color)
		return
	var reach := box.size.length() / 2.0
	for layer in LAYERS:
		var inside := layer / float(LAYERS - 1)
		var tone := color.darkened(0.30 * pow(1.0 - inside, 1.6))
		var parts: Array = [outline] if layer == 0 else Geometry2D.offset_polygon(outline, -thick * 0.16 * inside)
		for part: PackedVector2Array in parts:
			if part.size() < 3 or Geometry2D.triangulate_polygon(part).is_empty():
				continue
			var colors := PackedColorArray()
			for p in part:
				var lit := (p - box.get_center()).dot(Vector2(-0.5, -0.87)) / reach
				colors.append(tone.lightened(0.24 * lit) if lit > 0.0 else tone.darkened(-0.26 * lit))
			draw_polygon(part, colors)


## A smooth outline through these points. `tuft` makes it furry.
func _smooth(points: Array, tuft := 0.0) -> PackedVector2Array:
	var curve := PackedVector2Array()
	var middle := Vector2.ZERO
	for p: Vector2 in points:
		middle += p / points.size()
	var steps := 10 if tuft > 0.0 else 8
	for i in points.size():
		for step in steps:
			var at := (points[i] as Vector2).cubic_interpolate(points[(i + 1) % points.size()], points[i - 1], points[(i + 2) % points.size()], step / float(steps))
			if step % 2 == 1:
				at += (at - middle).normalized() * tuft * _chance.randf_range(0.5, 1.2)
			curve.append(at)
	return curve


func _blob(points: Array, color: Color, tuft := 0.0) -> void:
	_puff(_smooth(points, tuft), color)


func _ellipse(center: Vector2, radii: Vector2, lean: float, color: Color) -> void:
	var outline := PackedVector2Array()
	for i in 36:
		outline.append(center + (Vector2.from_angle(TAU * i / 36.0) * radii).rotated(lean))
	_puff(outline, color)


func _dot(center: Vector2, radius: float, color: Color) -> void:
	_ellipse(center, Vector2(radius, radius), 0.0, color)


func _leaf(base: Vector2, tip: Vector2, wide: float, color: Color, vein := Color.TRANSPARENT) -> void:
	super(base, tip, wide, color)
	draw_colored_polygon(PackedVector2Array([base, base.lerp(tip, 0.3) + (tip - base).orthogonal().normalized() * wide * 0.78, base.lerp(tip, 0.7) + (tip - base).orthogonal().normalized() * wide * 0.78, tip]), Color(1, 1, 1, 0.16))
	if vein.a > 0.0:
		draw_line(base.lerp(tip, 0.12), base.lerp(tip, 0.85), vein, wide * 0.2)


func _line(points: Array, wide: float, color: Color) -> void:
	draw_polyline(PackedVector2Array(points), color, wide)
	for end: Vector2 in [points[0], points[-1]]:
		draw_circle(end, wide / 2, color)


## Part of a circle's edge, in degrees; 90 is down.
func _arc(center: Vector2, radius: float, from: float, to: float, wide: float, color: Color) -> void:
	draw_arc(center, radius, deg_to_rad(from), deg_to_rad(to), 24, color, wide)


## A soft gleam.
func _shine(center: Vector2, radii: Vector2, lean: float, strength := 0.5) -> void:
	for layer in 4:
		var outline := PackedVector2Array()
		for i in 24:
			outline.append(center + (Vector2.from_angle(TAU * i / 24.0) * radii * (1.0 - layer * 0.22)).rotated(lean))
		draw_colored_polygon(outline, Color(1, 1, 1, strength * 0.34))


## Short hairs growing away from `from`, inside an oval.
func _fur(center: Vector2, radii: Vector2, from: Vector2, color: Color, amount: int, long := 0.10) -> void:
	for i in amount:
		var at := center + Vector2.from_angle(_chance.randf() * TAU) * radii * sqrt(_chance.randf())
		var way := (at - from).normalized().rotated(_chance.randf_range(-0.25, 0.25)) * long * _chance.randf_range(0.6, 1.2)
		var tone := color.lightened(0.35) if i % 2 == 0 else color.darkened(0.30)
		draw_line(at, at + way, Color(tone, 0.55), 0.018)


## A shiny round eye.
func _eye(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center, radius, Color("17110f"))
	draw_circle(center + Vector2(0, radius * 0.12), radius * 0.78, color)
	draw_circle(center + Vector2(0, radius * 0.02), radius * 0.52, Color("17110f"))
	draw_circle(center + Vector2(-radius, -radius) * 0.34, radius * 0.28, Color.WHITE)
	draw_circle(center + Vector2(radius, radius) * 0.32, radius * 0.13, Color(1, 1, 1, 0.7))


## The small sign in the corner of every flower.
func _flower_mark(spot: Vector2) -> void:
	for i in 5:
		_dot(spot + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 5.6, 4.4, PINK)
	_dot(spot, 3.0, GOLD)
