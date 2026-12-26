extends RefCounted
## Decorations at the ends of the menu's player buttons, counting the players in
## one of four styles. The menu moves on to the next style each time it's shown.

const STYLES := ["lines", "dots", "knots", "bamboo"]
const CENTER := 58.0  # from the button's end
const REACH := 38.0  # the most a decoration takes either side of its centre
const RED := Color("b3261e")
const GREEN := Color("1a7a50")
const BLUE := Color("234f94")
const IVORY := Color("ece6d8")

static var style := randi() % STYLES.size()


static func next() -> void:
	style = (style + 1) % STYLES.size()


## Draws on `button`, centred `middle` down. Short buttons only have room on the left.
static func draw(button: Button, count: int, middle: float, both_ends: bool) -> void:
	for right: bool in ([false, true] if both_ends else [false]):
		var at := Vector2(button.size.x - CENTER if right else CENTER, middle)
		for i in count:
			var off := i - (count - 1) / 2.0
			match STYLES[style]:
				"lines":  # one, two, three and the ancient four are just that many strokes
					var half := 34.0 if i == count - 1 else (30.0 if i == 0 and count > 2 else 24.0)
					_stroke(button, at + Vector2(0, off * 17), half)
				"dots":
					_dot(button, at + _spot(i, count) * 36, [GREEN, RED, BLUE, GREEN][i])
				"knots":
					_knot(button, at + _spot(i, count) * 38, right)
				"bamboo":
					_bamboo(button, at + Vector2(off * 20, 0))


## Up to two in a row, then a second row.
static func _spot(i: int, count: int) -> Vector2:
	var in_row := mini(2, count - i / 2 * 2)
	return Vector2(i % 2 - (in_row - 1) / 2.0, i / 2 - (0.5 if count > 2 else 0.0))


## A brush stroke, heavier at the ends and rising a little.
static func _stroke(on: CanvasItem, at: Vector2, half: float) -> void:
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for k in 17:
		var t := k / 16.0
		var thick := 1.0 if k in [0, 16] else 2.6 + 2.6 * pow(t * 2 - 1, 2.0)
		var p := at + Vector2(lerpf(-half, half, t), 2.0 - 4.0 * t - 2.0 * sin(t * PI))
		top.append(p - Vector2(0, thick))
		low.append(p + Vector2(0, thick))
	low.reverse()
	on.draw_colored_polygon(top + low, RED)


## Like the circles on the dots tiles.
static func _dot(on: CanvasItem, at: Vector2, color: Color) -> void:
	on.draw_circle(at, 16, color, true, -1, true)
	on.draw_circle(at, 11.5, IVORY, true, -1, true)
	for k in 8:
		on.draw_circle(at + Vector2.from_angle(k * TAU / 8) * 8.2, 1.9, color, true, -1, true)
	on.draw_circle(at, 4.5, color, true, -1, true)


static func _knot(on: CanvasItem, at: Vector2, mirrored: bool) -> void:
	var line := PackedVector2Array()
	for p: Vector2 in [Vector2(15, 15), Vector2(15, -15), Vector2(-15, -15), Vector2(-15, 15), Vector2(6, 15), Vector2(6, -6), Vector2(-6, -6), Vector2(-6, 6)]:
		line.append(at + Vector2(-p.x if mirrored else p.x, p.y))
	on.draw_polyline(line, RED, 4.0, true)


static func _bamboo(on: CanvasItem, at: Vector2) -> void:
	var stem := StyleBoxFlat.new()
	stem.bg_color = GREEN
	stem.set_corner_radius_all(5)
	for y in [-29, 2]:
		on.draw_style_box(stem, Rect2(at + Vector2(-5, y), Vector2(10, 27)))
	for y in [-30, 0, 30]:
		on.draw_line(at + Vector2(-7, y), at + Vector2(7, y), GREEN.darkened(0.35), 4.0, true)
