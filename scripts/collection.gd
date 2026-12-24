extends Control
## One player's claimed pairs. Each pair is a stack two high, so only the top
## tile shows. Rows are 10 stacks wide with a gap after the 5th, filled left to
## right; the 11th pair starts the second row.

const TileView := preload("res://scripts/tile_view.gd")
const PER_ROW := 10
const HALF_ROW := 5
const CELL := Vector2(109, 142)  # tile, stack edge and space around it
const HALF_GAP := 34.0
const PADDING := 14.0
const HEADER := 50.0
const MAX_SCALE := 0.85

var title := ""
var color := Color.WHITE
var _stacks: Array[TileView] = []


func _init() -> void:
	resized.connect(_place)


## Column and row of stack number `index`, counting from 0.
static func cell(index: int) -> Vector2i:
	return Vector2i(index % PER_ROW, index / PER_ROW)


func show_kinds(kinds: Array) -> void:
	while _stacks.size() > kinds.size():
		_stacks.pop_back().queue_free()
	for i in kinds.size():
		if i == _stacks.size():
			var tile := TileView.new()
			tile.face_up = true
			tile.stacked = true
			add_child(tile)
			_stacks.append(tile)
		_stacks[i].kind = kinds[i]
		_stacks[i].queue_redraw()
	_place()


## Tiles are as big as a full row allows, and shrink only if rows run out of height.
func _place() -> void:
	queue_redraw()
	var rows := maxi(1, ceili(_stacks.size() / float(PER_ROW)))
	var needed := Vector2(PER_ROW * CELL.x + HALF_GAP, rows * CELL.y)
	var room := size - Vector2(PADDING * 2, PADDING + HEADER)
	var fit := maxf(minf(minf(room.x / needed.x, room.y / needed.y), MAX_SCALE), 0.05)
	for i in _stacks.size():
		var at := cell(i)
		var corner := Vector2(at) * CELL + Vector2(HALF_GAP if at.x >= HALF_ROW else 0.0, 0)
		_stacks[i].scale = Vector2(fit, fit)
		_stacks[i].position = Vector2(PADDING, HEADER) + (corner + TileView.SIZE / 2.0) * fit


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("16272a")
	box.border_color = Color(color, 0.55)
	box.set_border_width_all(3)
	box.set_corner_radius_all(16)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	draw_string(get_theme_default_font(), Vector2(PADDING, 38), title, HORIZONTAL_ALIGNMENT_LEFT, size.x - PADDING * 2, 30, color)
