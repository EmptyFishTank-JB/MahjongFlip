extends Control
## Shows this turn's picked tiles large, in the middle of the collection area.
## The size depends only on the screen, never on the number of players.

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const TILE_WIDTH := 250.0  # pixels, when there's room
const BETWEEN := 26.0  # layout units
const MARGIN := 34.0

var _stage := Stage.new()
var _tiles: Array[Tile] = []


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_stage.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_stage)
	_stage.cast_shadows(false)  # nothing underneath to fall on
	resized.connect(_place)
	hide()


func show_kinds(kinds: Array) -> void:
	if kinds.size() < _tiles.size():
		for tile in _tiles:
			tile.queue_free()
		_tiles.clear()
	visible = not kinds.is_empty()
	for i in range(_tiles.size(), kinds.size()):
		var tile := Tile.new()
		tile.kind = kinds[i]
		_stage.table.add_child(tile)
		_tiles.append(tile)
		tile.scale = Vector3.ONE * 0.3
		tile.create_tween().tween_property(tile, "scale", Vector3.ONE, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_place()


func _tile_size() -> Vector2:
	return Vector2(Layout.TILE.x, Layout.TILE.y * _stage.flatten + Tile.THICKNESS * _stage.rise)


func _pixels() -> float:
	var tile := _tile_size()
	return minf(TILE_WIDTH / tile.x, maxf(size.y - MARGIN * 2 - 20, 40) / tile.y)


## The backdrop, always wide enough for two tiles.
func panel_rect() -> Rect2:
	var tile := _tile_size()
	var area := Vector2(tile.x * 2 + BETWEEN, tile.y) * _pixels() + Vector2.ONE * MARGIN * 2
	return Rect2((size - area) / 2.0, area)


func _place() -> void:
	var pixels := _pixels()
	_stage.look(size / 2.0 + Vector2(0, Tile.THICKNESS * _stage.rise / 2.0 * pixels), pixels)
	for i in _tiles.size():
		_tiles[i].lay(Vector2((i - (_tiles.size() - 1) / 2.0) * (Layout.TILE.x + BETWEEN), 0), 0.0)
	queue_redraw()


func apply_style() -> void:
	_stage.apply_style()
	_place()


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.07, 0.07, 0.88)
	box.border_color = Color("ffd23f")
	box.set_border_width_all(4)
	box.set_corner_radius_all(28)
	draw_style_box(box, panel_rect())
