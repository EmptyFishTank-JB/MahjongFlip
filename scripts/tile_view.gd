extends Node2D
## One tile. All art is drawn in code as a placeholder for real artwork.

const Layout := preload("res://scripts/tile_layout.gd")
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

var kind := 0
var face_up := false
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
	if marked:
		draw_style_box(_mark_box, rect.grow(8))
	draw_style_box(_face_box if face_up else _back_box, rect)
	if not face_up:
		return
	if kind < 9:
		_draw_pips(kind + 1, false)
	elif kind < 18:
		_draw_pips(kind - 8, true)
	elif kind < 27:
		_glyph(NUMERALS[kind - 18], Vector2(0, -26), 50, INK)
		_glyph("萬", Vector2(0, 27), 50, RED)
	elif kind < 31:
		_glyph(WINDS[kind - 27], Vector2.ZERO, 76, INK)
	elif kind == 31:
		_glyph("中", Vector2.ZERO, 80, RED)
	elif kind == 32:
		_glyph("發", Vector2.ZERO, 76, GREEN)
	elif kind == 33:
		draw_rect(rect.grow(-17), BLUE, false, 6.0)
	elif kind < 38:
		for i in 5:
			draw_circle(Vector2.from_angle(TAU * i / 5.0 - PI / 2) * 13 + Vector2(0, -30), 10, PINK, true, -1.0, true)
		draw_circle(Vector2(0, -30), 7, Color("f4c542"), true, -1.0, true)
		_glyph(FLOWERS[kind - 34], Vector2(0, 28), 50, PINK)
	else:
		for i in 8:
			var ray := Vector2.from_angle(TAU * i / 8.0)
			draw_line(ray * 17 + Vector2(0, -30), ray * 25 + Vector2(0, -30), ORANGE, 5.0, true)
		draw_circle(Vector2(0, -30), 13, ORANGE, true, -1.0, true)
		_glyph(SEASONS[kind - 38], Vector2(0, 28), 50, ORANGE)


func _glyph(text: String, center: Vector2, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string_outline(font, center + Vector2(-width / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, color)
	draw_string(font, center + Vector2(-width / 2, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_pips(count: int, bamboo: bool) -> void:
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
