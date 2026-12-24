extends Control
## One player's claimed pairs. Each pair is a stack two high, so only the top
## tile shows. Rows are 10 stacks wide with a gap after the 5th, filled left to
## right; the 11th pair starts the second row.

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const PER_ROW := 10
const HALF_ROW := 5
const SPACE := Vector2(14, 10)
const HALF_GAP := 34.0
const PADDING := 14.0
const HEADER := 50.0
const MAX_SCALE := 0.85
const FLAT_EDGE := Vector2(7, 9)  # how far the lower tile peeks out in the flat look

var title := ""
var color := Color.WHITE
var _stage := Stage.new()
var _stacks: Array[Node3D] = []
var _fit := 1.0


func _init() -> void:
	_stage.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_stage)
	resized.connect(_place)


## Column and row of stack number `index`, counting from 0.
static func cell(index: int) -> Vector2i:
	return Vector2i(index % PER_ROW, index / PER_ROW)


func show_kinds(kinds: Array) -> void:
	while _stacks.size() > kinds.size():
		_stacks.pop_back().queue_free()
	for i in kinds.size():
		if i == _stacks.size():
			var stack := Node3D.new()
			for level in 2:
				var tile := Tile.new()
				tile.level = level
				tile.face_up = level == 1 or not Stage.flat
				stack.add_child(tile)
			_stage.table.add_child(stack)
			_stacks.append(stack)
		for tile: Tile in _stacks[i].get_children():
			tile.kind = kinds[i]
	_place()


## Size of a stack on screen, in layout units.
func _stack_size() -> Vector2:
	if Stage.flat:
		return Layout.TILE + FLAT_EDGE
	return Vector2(Layout.TILE.x, Layout.TILE.y * _stage.flatten + Tile.THICKNESS * 2 * _stage.rise)


func _corner(index: int) -> Vector2:
	var at := cell(index)
	return Vector2(at) * (_stack_size() + SPACE) + Vector2(HALF_GAP if at.x >= HALF_ROW else 0.0, 0)


func stack_rect(index: int) -> Rect2:
	return Rect2(Vector2(PADDING, HEADER) + _corner(index) * _fit, _stack_size() * _fit)


## Tiles are as big as a full row allows, and shrink only if rows run out of height.
func _place() -> void:
	queue_redraw()
	var rows := maxi(1, ceili(_stacks.size() / float(PER_ROW)))
	var pitch := _stack_size() + SPACE
	var needed := Vector2(PER_ROW * pitch.x + HALF_GAP, rows * pitch.y)
	var room := size - Vector2(PADDING * 2, PADDING + HEADER)
	_fit = maxf(minf(minf(room.x / needed.x, room.y / needed.y), MAX_SCALE), 0.05)
	_stage.look(Vector2(PADDING, HEADER), _fit)
	for i in _stacks.size():
		var corner := _corner(i)
		var middle := Vector2(corner.x, (corner.y + Tile.THICKNESS * 2 * _stage.rise) / _stage.flatten) + Layout.TILE / 2.0
		_stacks[i].get_child(0).lay(middle + (FLAT_EDGE if Stage.flat else Vector2.ZERO), 0.0)
		_stacks[i].get_child(1).lay(middle, 0.0)
	_stage.draw_once()


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(1, 1, 1, 0.05)
	box.border_color = Color(color, 0.55)
	box.set_border_width_all(3)
	box.set_corner_radius_all(16)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	draw_string(get_theme_default_font(), Vector2(PADDING, 38), title, HORIZONTAL_ALIGNMENT_LEFT, size.x - PADDING * 2, 30, color)
