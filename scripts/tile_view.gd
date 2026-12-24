extends Node2D
## One tile. All art is drawn in code as a placeholder for real artwork.

const Layout := preload("res://scripts/tile_layout.gd")
## Yuji Boku, cut down to the characters used here. Phones can't be relied on to
## supply Chinese glyphs, so any new character must be added to this file.
const GLYPHS: FontFile = preload("res://assets/fonts/tile_glyphs.ttf")
const SIZE := Layout.TILE
const RED := Color("b8322a")
const GREEN := Color("1d7a4c")
const BLUE := Color("1f4e8c")
const INK := Color("22262b")
const PINK := Color("c93f7c")
const ORANGE := Color("d9771e")
const NUMERALS := ["一", "二", "三", "四", "五", "六", "七", "八", "九"]
const WINDS := ["東", "南", "西", "北"]
const FLOWERS := ["梅", "蘭", "菊", "竹"]
const SEASONS := ["春", "夏", "秋", "冬"]
## Rows of pips for dots and bamboo, 1 to 9.
const ROWS := [[1], [1, 1], [1, 1, 1], [2, 2], [2, 1, 2], [2, 2, 2], [2, 3, 2], [3, 2, 3], [3, 3, 3]]

static var _face_box: StyleBoxFlat
static var _back_box: StyleBoxFlat
static var _mark_box: StyleBoxFlat
static var _under_box: StyleBoxFlat

var kind := 0
var face_up := false
var stacked := false  # draws the edge of a second tile underneath
var marked := false:
	set(value):
		marked = value
		queue_redraw()


static func _box(fill: Color, edge: Color, border: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(border)
	box.set_corner_radius_all(12)
	return box


func _init() -> void:
	if _face_box == null:
		_face_box = _box(Color("f8f3e4"), Color("cfc6ad"), 3)
		_back_box = _box(Color("23876a"), Color("176350"), 5)
		_under_box = _box(Color("23876a"), Color("a89f86"), 3)
		_mark_box = _box(Color("ffd23f"), Color("ffd23f"), 0)
		_mark_box.set_corner_radius_all(18)


func flip_to(up: bool) -> void:
	z_index = 1
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(0.03, 1.12), 0.13)
	tween.tween_callback(func() -> void:
		face_up = up
		queue_redraw())
	tween.tween_property(self, "scale", Vector2.ONE, 0.13)
	tween.tween_callback(func() -> void: z_index = 0)


func fly_off() -> void:
	z_index = 2
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.35, 1.35), 0.15)
	tween.tween_property(self, "scale", Vector2(0.2, 0.2), 0.25)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)


## Distance from a point (in the parent's space) to the tile; 0 when inside.
func distance_to(point: Vector2) -> float:
	var local := (point - position).rotated(-rotation).abs() - SIZE / 2.0
	return local.max(Vector2.ZERO).length()


func _draw() -> void:
	var rect := Rect2(-SIZE / 2.0, SIZE)
	if stacked:
		draw_style_box(_under_box, Rect2(rect.position + Vector2(7, 9), rect.size))
	if marked:
		draw_style_box(_mark_box, rect.grow(8))
	draw_style_box(_face_box if face_up else _back_box, rect)
	if not face_up:
		return
	if kind < 27:
		_glyph(str(kind % 9 + 1), Vector2(-33, -46), 32, INK)
	if kind < 9:
		_draw_pips(kind + 1, false)
	elif kind < 18:
		_draw_pips(kind - 8, true)
	elif kind < 27:
		_glyph(NUMERALS[kind - 18], Vector2(5, -25), 54, INK)
		_glyph("萬", Vector2(0, 28), 64, RED)
	elif kind < 31:
		_glyph(WINDS[kind - 27], Vector2.ZERO, 88, INK)
	elif kind == 31:
		_glyph("中", Vector2.ZERO, 92, RED)
	elif kind == 32:
		_glyph("發", Vector2.ZERO, 88, GREEN)
	elif kind == 33:
		draw_rect(rect.grow(-17), BLUE, false, 6.0)
	elif kind < 38:
		_draw_flower(kind - 34)
		_glyph(FLOWERS[kind - 34], Vector2(0, 27), 58, PINK)
	else:
		_draw_season(kind - 38)
		_glyph(SEASONS[kind - 38], Vector2(0, 27), 58, ORANGE)


func _glyph(text: String, center: Vector2, size: int, color: Color) -> void:
	var width := GLYPHS.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string_outline(GLYPHS, center + Vector2(-width / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, color)
	draw_string(GLYPHS, center + Vector2(-width / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_pips(count: int, bamboo: bool) -> void:
	draw_set_transform(Vector2(2, 8), 0.0, Vector2(0.88, 0.88))  # room for the corner number
	var rows: Array = ROWS[count - 1]
	var step_y := 34.0 if rows.size() == 3 else 48.0
	for r in rows.size():
		var y := (r - (rows.size() - 1) / 2.0) * step_y
		var step_x := 26.0 if rows[r] == 3 else 38.0
		for c in rows[r]:
			var p := Vector2((c - (rows[r] - 1) / 2.0) * step_x, y)
			var color: Color = [GREEN, RED, BLUE][r % 3]
			if bamboo:
				var tall := 72.0 if count == 1 else (38.0 if rows.size() == 2 else 27.0)
				var wide := 22.0 if count == 1 else 12.0
				if count != 1:
					color = RED if (count in [5, 7, 9] and r == 1 and p.x == 0) else GREEN
				_draw_stalk(p, wide, tall, color)
			else:
				var radius := 30.0 if count == 1 else (16.0 if rows.size() == 2 else 12.0)
				if count == 1:
					color = RED
				draw_circle(p, radius, color, true, -1.0, true)
				draw_circle(p, radius * 0.45, Color("f8f3e4"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


## A bamboo stalk: two rounded segments, flared at the ends and the joint.
func _draw_stalk(center: Vector2, wide: float, tall: float, color: Color) -> void:
	var waist := wide * 0.32
	var flare := wide * 0.5
	var bend := wide * 0.35
	for side: float in [-1.0, 1.0]:
		var inner := side * 1.0
		var outer := side * tall / 2.0
		var shape := PackedVector2Array([
			Vector2(-flare, inner), Vector2(-waist, inner + side * bend),
			Vector2(-waist, outer - side * bend), Vector2(-flare, outer),
			Vector2(flare, outer), Vector2(waist, outer - side * bend),
			Vector2(waist, inner + side * bend), Vector2(flare, inner),
		])
		for i in shape.size():
			shape[i] += center
		draw_colored_polygon(shape, color)
		shape.append(shape[0])
		draw_polyline(shape, color, 1.5, true)
		draw_line(
			center + Vector2(-waist * 0.3, inner + side * bend),
			center + Vector2(-waist * 0.3, outer - side * bend), color.lightened(0.5), wide * 0.14, true)


func _dot(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center, radius, color, true, -1.0, true)


## A pointed leaf or petal from `base` to `tip`.
func _leaf(base: Vector2, tip: Vector2, wide: float, color: Color) -> void:
	var side := (tip - base).orthogonal().normalized() * wide
	var shape := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		shape.append(base.lerp(tip, t) + side * sin(PI * t))
	for i in range(7, 0, -1):
		var t := i / 8.0
		shape.append(base.lerp(tip, t) - side * sin(PI * t))
	draw_colored_polygon(shape, color)
	shape.append(shape[0])
	draw_polyline(shape, color, 1.5, true)


## The four flowers, drawn in the top half of the tile.
func _draw_flower(which: int) -> void:
	match which:
		0:  # Plum: round five-petal blossoms on a bare branch
			var bark := Color("6b4530")
			draw_polyline(PackedVector2Array([Vector2(-36, -8), Vector2(-12, -20), Vector2(8, -28), Vector2(34, -52)]), bark, 5.0, true)
			draw_line(Vector2(-4, -23), Vector2(-20, -46), bark, 3.5, true)
			for spot: Vector3 in [Vector3(12, -28, 1.0), Vector3(-20, -44, 0.8), Vector3(33, -50, 0.55)]:
				var center := Vector2(spot.x, spot.y)
				for i in 5:
					_dot(center + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 9 * spot.z, 7.5 * spot.z, Color("e0457b"))
				_dot(center, 5 * spot.z, Color("f7d154"))
		1:  # Orchid: long arching leaves and a violet bloom
			for tip: Vector2 in [Vector2(-38, -30), Vector2(-26, -50), Vector2(38, -26)]:
				var bend := Vector2(tip.x * 0.45, tip.y - 8)
				var blade := PackedVector2Array()
				for i in 9:
					var t := i / 8.0
					blade.append(Vector2(0, -4).lerp(bend, t).lerp(bend.lerp(tip, t), t))
				draw_polyline(blade, GREEN, 4.0, true)
			draw_line(Vector2(0, -4), Vector2(12, -36), GREEN, 3.0, true)
			var heart := Vector2(12, -38)
			for i in 5:
				_leaf(heart, heart + Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 21, 5.5, Color("8e4bb8"))
			_dot(heart, 5, Color("f7d154"))
		2:  # Chrysanthemum: dense rings of narrow petals
			var middle := Vector2(0, -32)
			for i in 18:
				_leaf(middle, middle + Vector2.from_angle(TAU * i / 18.0) * 26, 3.0, Color("d98a12"))
			for i in 12:
				_leaf(middle, middle + Vector2.from_angle(TAU * (i + 0.5) / 12.0) * 17, 3.0, Color("f5c02e"))
			_dot(middle, 5, Color("b8650a"))
		3:  # Bamboo: thin canes with sprays of leaves
			for x: float in [-12.0, 8.0]:
				for part in 3:
					var top := -58.0 + part * 18
					draw_line(Vector2(x, top + 1), Vector2(x, top + 16), Color("4f9a3d"), 7.0, true)
			for leaf: Array in [
				[Vector2(8, -42), Vector2(36, -54)], [Vector2(8, -42), Vector2(38, -36)],
				[Vector2(8, -24), Vector2(32, -14)], [Vector2(-12, -42), Vector2(-38, -50)],
				[Vector2(-12, -24), Vector2(-38, -28)], [Vector2(-12, -24), Vector2(-32, -10)],
			]:
				_leaf(leaf[0], leaf[1], 5.0, GREEN)


## The four seasons, drawn in the top half of the tile.
func _draw_season(which: int) -> void:
	var middle := Vector2(0, -32)
	match which:
		0:  # Spring: a new sprout
			draw_line(Vector2(-24, -8), Vector2(24, -8), Color("7a5236"), 6.0, true)
			draw_line(Vector2(0, -8), Vector2(0, -34), Color("5fae3a"), 4.5, true)
			_leaf(Vector2(0, -30), Vector2(-30, -52), 9.0, Color("6cc044"))
			_leaf(Vector2(0, -30), Vector2(30, -52), 9.0, Color("5fae3a"))
		1:  # Summer: blazing sun
			for i in 12:
				var ray := Vector2.from_angle(TAU * i / 12.0)
				draw_line(middle + ray * 18, middle + ray * 27, ORANGE, 4.5, true)
			_dot(middle, 15, Color("f2a51d"))
		2:  # Autumn: a red maple leaf
			var red := Color("c8401c")
			var stem := Vector2(0, -20)
			draw_line(stem, Vector2(0, -4), Color("8a3a14"), 3.5, true)
			for lobe: Vector3 in [Vector3(-90, 38, 8), Vector3(-138, 33, 7), Vector3(-42, 33, 7), Vector3(-184, 25, 5), Vector3(4, 25, 5)]:
				_leaf(stem, stem + Vector2.from_angle(deg_to_rad(lobe.x)) * lobe.y, lobe.z, red)
		3:  # Winter: a snowflake
			var ice := Color("3d8fd1")
			for i in 6:
				var arm := Vector2.from_angle(TAU * i / 6.0 - PI / 2)
				draw_line(middle, middle + arm * 26, ice, 3.5, true)
				for turn: float in [-0.8, 0.8]:
					draw_line(middle + arm * 15, middle + arm * 15 + arm.rotated(turn) * 10, ice, 3.0, true)
