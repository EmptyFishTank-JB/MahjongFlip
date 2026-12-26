extends Control
## One player's claimed pairs. Each pair is a stack two high, so only the top
## tile shows. Stacks fill a block 5 rows tall and 4 or 5 wide, whichever lets
## the tiles be bigger, left to right then down. The next block starts to its
## right. Tiles never shrink as pairs are added; swipe sideways to see more.

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Table := preload("res://scripts/table.gd")
const TRAY := preload("res://assets/table/tray.png")
const RIM := 15.0  # how much of the tray is its wooden edge
const ROWS := 5
const WIDTHS := [5, 4]
const SPACE := Vector2(14, 10)
const BLOCK_GAP := 40.0
const SWIPE := 40.0  # pixels before a drag turns the page
const MAX_SCALE := 0.85
const FLAT_EDGE := Vector2(7, 9)  # how far the lower tile peeks out in the flat look

var padding := 14.0
var header := 50.0
var title := ""
var color := Color.WHITE
var _stage := Stage.new()
var _stacks: Array[Node3D] = []
var _fit := 1.0
var _per_row := 5
var _across := 1  # whole blocks visible at once
var _scroll := 0.0  # in blocks
var _finger := -1
var _drag_from := 0.0
var _drag_start := 0.0
var _glide: Tween


func _init() -> void:
	_stage.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_stage)
	if Table.style != "":
		padding = 28.0
		header = 62.0
		var rim := Panel.new()  # on top, so swiped tiles slide under it
		rim.set_anchors_preset(PRESET_FULL_RECT)
		rim.mouse_filter = MOUSE_FILTER_IGNORE
		var wood := StyleBoxTexture.new()
		wood.texture = TRAY
		wood.set_texture_margin_all(32)
		rim.add_theme_stylebox_override("panel", wood)
		if not Stage.flat:  # the front of the tray, and its shadow
			var front := Panel.new()
			front.show_behind_parent = true
			front.set_anchors_preset(PRESET_FULL_RECT)
			front.mouse_filter = MOUSE_FILTER_IGNORE
			var side := StyleBoxFlat.new()
			side.bg_color = Color("3b2010")
			side.set_corner_radius_all(16)
			side.expand_margin_bottom = 11
			side.border_width_bottom = 3
			side.border_color = Color("1d0f07")
			side.shadow_color = Color(0, 0, 0, 0.6)
			side.shadow_size = 14
			side.shadow_offset = Vector2(6, 5)
			front.add_theme_stylebox_override("panel", side)
			add_child(front)
		add_child(rim)
	resized.connect(func() -> void:
		if _glide:
			_glide.kill()  # its target was worked out for the old size
		_fit_tiles()
		_scroll = last_page()
		_place())


## Column (across all blocks) and row of stack number `index`, counting from 0.
static func cell(index: int, per_row: int) -> Vector2i:
	var block := index / (per_row * ROWS)
	var within := index % (per_row * ROWS)
	return Vector2i(block * per_row + within % per_row, within / per_row)


func show_kinds(kinds: Array) -> void:
	var grew := kinds.size() > _stacks.size()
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
	if grew:
		go_to(last_page())


## Size of a stack on screen, in layout units.
func _stack_size() -> Vector2:
	if Stage.flat:
		return Layout.TILE + FLAT_EDGE
	return Vector2(Layout.TILE.x, Layout.TILE.y * _stage.flatten + Tile.THICKNESS * 2 * _stage.rise)


func _corner(index: int) -> Vector2:
	var at := cell(index, _per_row)
	return Vector2(at) * (_stack_size() + SPACE) + Vector2(at.x / _per_row * BLOCK_GAP, 0)


func stack_rect(index: int) -> Rect2:
	return Rect2(_origin() + _corner(index) * _fit, _stack_size() * _fit)


func _origin() -> Vector2:
	return Vector2(padding - _scroll * _block_width(), header)


## Pixels from the start of one block to the start of the next.
func _block_width() -> float:
	return (_per_row * (_stack_size().x + SPACE.x) + BLOCK_GAP) * _fit


## The furthest it can scroll, as the number of the block at the left edge.
func last_page() -> int:
	var blocks := ceili(_stacks.size() / float(_per_row * ROWS))
	return maxi(0, blocks - _across)


func page() -> int:
	return roundi(_scroll)


func go_to(target: int) -> void:
	if _glide:
		_glide.kill()
	target = clampi(target, 0, last_page())
	if not is_inside_tree() or is_equal_approx(_scroll, target):
		_set_scroll(target)
		return
	_glide = create_tween()
	_glide.tween_method(_set_scroll, _scroll, float(target), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _set_scroll(value: float) -> void:
	_scroll = value
	_stage.look(_origin(), _fit)
	_stage.draw_once()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1:
			_finger = event.index
			_drag_from = event.position.x
			_drag_start = _scroll
			if _glide:
				_glide.kill()
		elif not event.pressed and event.index == _finger:
			_finger = -1
			var moved: float = _drag_from - event.position.x
			var from := roundi(_drag_start)
			go_to(from + int(signf(moved)) * maxi(1, roundi(absf(moved) / _block_width())) if absf(moved) > SWIPE else from)
	elif event is InputEventScreenDrag and event.index == _finger:
		_set_scroll(clampf(_drag_start + (_drag_from - event.position.x) / _block_width(), -0.15, last_page() + 0.15))


## Picks the block width that gives the biggest tiles, whatever has been collected.
func _fit_tiles() -> void:
	var pitch := _stack_size() + SPACE
	var room := size - Vector2(padding * 2, padding + header)
	_fit = 0.05
	for width: int in WIDTHS:
		var fit := minf(minf(room.x / (width * pitch.x), room.y / (ROWS * pitch.y)), MAX_SCALE)
		if fit > _fit * 1.03:  # a hair bigger isn't worth a narrower block
			_fit = fit
			_per_row = width
	# If another whole block nearly fits, shrink a little to make room for it.
	var block := _per_row * pitch.x + BLOCK_GAP
	_across = maxi(1, floori(room.x / (block * _fit) + 0.12))
	_fit = minf(_fit, room.x / (_across * block - BLOCK_GAP - SPACE.x))


func _place() -> void:
	for i in _stacks.size():
		var corner := _corner(i)
		var middle := Vector2(corner.x, (corner.y + Tile.THICKNESS * 2 * _stage.rise) / _stage.flatten) + Layout.TILE / 2.0
		_stacks[i].get_child(0).lay(middle + (FLAT_EDGE if Stage.flat else Vector2.ZERO), 0.0)
		_stacks[i].get_child(1).lay(middle, 0.0)
	_set_scroll(clampf(_scroll, 0, last_page()))


func _draw() -> void:
	var box := StyleBoxFlat.new()
	if Table.style == "":
		box.bg_color = Color(1, 1, 1, 0.05)
		box.border_color = Color(color, 0.55)
		box.set_border_width_all(3)
		box.set_corner_radius_all(16)
		draw_style_box(box, Rect2(Vector2.ZERO, size))
	else:  # a dark lining with a trim in the player's colour, inside the rim
		box.bg_color = Color("17110d")
		box.border_color = Color(color, 0.85)
		box.set_border_width_all(5)
		box.set_corner_radius_all(8)
		draw_style_box(box, Rect2(Vector2.ZERO, size).grow(-RIM))
	var pages := last_page() + 1
	var dots := 20.0 * pages if pages > 1 else 0.0
	draw_string(get_theme_default_font(), Vector2(padding, header - 12), title, HORIZONTAL_ALIGNMENT_LEFT, size.x - padding * 2 - dots, 30, color)
	if pages > 1:
		for i in pages:
			draw_circle(Vector2(size.x - padding - dots + 20 * i + 12, header - 22), 6, color if i == page() else Color(color, 0.3), true, -1.0, true)
