extends Control
## The mat: draws tiles, handles tap, drag, pinch and mouse wheel.

signal tile_tapped(index: int)

const Layout := preload("res://scripts/tile_layout.gd")
const TileView := preload("res://scripts/tile_view.gd")
const MAX_ZOOM := 4.0
const TAP_SLOP := 18.0  # finger movement still counted as a tap
const NEAR_MISS := 14.0  # mat units around a tile that still count as a hit

var tiles: Dictionary = {}  # index -> TileView, only tiles still on the mat
var _world := Node2D.new()
var turned := false:  # mat lies sideways, for landscape
	set(value):
		if turned != value:
			turned = value
			_zoom = 1.0
			_apply_view()
var _zoom := 1.0
var _offset := Vector2.ZERO  # where the mat's top left sits, in board pixels
var _touches: Dictionary = {}
var _travel := 0.0
var _multi := false
var _toss: Tween  # runs until every tile has landed


func _init() -> void:
	clip_contents = true
	add_child(_world)
	_world.draw.connect(_draw_mat)
	resized.connect(_apply_view)


func _draw_mat() -> void:
	var mat := StyleBoxFlat.new()
	mat.bg_color = Color("17191b")
	mat.border_color = Color("2b2f32")
	mat.set_border_width_all(8)
	mat.set_corner_radius_all(24)
	_world.draw_style_box(mat, Rect2(Vector2.ZERO, Layout.MAT).grow(14))


func setup(kinds: Array[int], face_up: Array[bool], claimed_by: Array[int], spots: Array[Vector3], toss: bool) -> void:
	for tile: TileView in tiles.values():
		tile.queue_free()
	tiles.clear()
	_zoom = 1.0
	_offset = Vector2.ZERO
	_apply_view()
	if _toss:
		_toss.kill()
	if toss:
		_toss = create_tween()
		_toss.tween_interval(1.1)
	for i in kinds.size():
		if claimed_by[i] != -1:
			continue
		var tile := TileView.new()
		tile.kind = kinds[i]
		tile.face_up = face_up[i]
		var target := Vector2(spots[i].x, spots[i].y)
		tile.position = target
		tile.rotation = spots[i].z
		_world.add_child(tile)
		tiles[i] = tile
		if toss:
			tile.position = Layout.MAT * Vector2(0.5, 0.5) + Vector2.from_angle(randf() * TAU) * randf() * 160
			tile.rotation += randf_range(-4.0, 4.0)
			var delay := randf() * 0.35
			var tween := tile.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.tween_property(tile, "position", target, 0.7).set_delay(delay)
			tween.tween_property(tile, "rotation", spots[i].z, 0.7).set_delay(delay)


## Tiles can't be picked mid-toss: picks are final, and a moving tile is easy to miss.
func is_tossing() -> bool:
	return _toss != null and _toss.is_running()


func claim(index: int) -> void:
	tiles[index].fly_off()
	tiles.erase(index)


func _mat_size() -> Vector2:
	return Vector2(Layout.MAT.y, Layout.MAT.x) if turned else Layout.MAT


## Board pixels per mat unit.
func _view_scale() -> float:
	var room := _mat_size() + Vector2(40, 40)
	return minf(size.x / room.x, size.y / room.y) * _zoom


func _apply_view() -> void:
	var s := _view_scale()
	var extent := _mat_size() * s
	for axis in 2:
		var spare: float = size[axis] - extent[axis]
		if spare >= 0.0:
			_offset[axis] = spare / 2.0
		else:
			_offset[axis] = clampf(_offset[axis], spare - 20.0, 20.0)
	_world.position = _offset + (Vector2(extent.x, 0) if turned else Vector2.ZERO)
	_world.rotation = PI / 2 if turned else 0.0
	_world.scale = Vector2(s, s)


func _zoom_at(point: Vector2, factor: float) -> void:
	var before := (point - _offset) / _view_scale()
	_zoom = clampf(_zoom * factor, 1.0, MAX_ZOOM)
	_offset = point - before * _view_scale()
	_apply_view()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _touches.is_empty():
				_travel = 0.0
				_multi = false
			_touches[event.index] = event.position
			_multi = _multi or _touches.size() > 1
		elif _touches.has(event.index):
			_touches.erase(event.index)
			if _touches.is_empty() and not _multi and _travel < TAP_SLOP and not event.canceled:
				_tap(event.position)
	elif event is InputEventScreenDrag and _touches.has(event.index):
		_drag(event.index, event.position)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at(event.position, 1.15)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at(event.position, 1.0 / 1.15)


func _drag(finger: int, to: Vector2) -> void:
	var from: Vector2 = _touches[finger]
	_travel += from.distance_to(to)
	if _touches.size() == 1:
		_touches[finger] = to
		if _travel >= TAP_SLOP:
			_offset += to - from
			_apply_view()
		return
	var keys := _touches.keys()
	var other: Vector2 = _touches[keys[1] if keys[0] == finger else keys[0]]
	_touches[finger] = to
	_offset += (to - from) / 2.0
	if from.distance_to(other) > 1.0:
		_zoom_at((to + other) / 2.0, to.distance_to(other) / from.distance_to(other))


func _tap(point: Vector2) -> void:
	if is_tossing():
		return
	var on_mat := _world.transform.affine_inverse() * point
	var nearest := -1
	var least := NEAR_MISS
	for i: int in tiles:
		var distance: float = tiles[i].distance_to(on_mat)
		if distance < least:
			least = distance
			nearest = i
	if nearest != -1:
		tile_tapped.emit(nearest)


func _notification(what: int) -> void:
	# A finger lifted while the app is in the background never reports back.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED:
		_touches.clear()
