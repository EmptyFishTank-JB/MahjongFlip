extends Control
## The mat: draws tiles, handles tap, drag, pinch and mouse wheel.

signal tile_tapped(index: int)

const Layout := preload("res://scripts/tile_layout.gd")
const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Table := preload("res://scripts/table.gd")
const Looks := preload("res://scripts/looks.gd")
const Trim := preload("res://scripts/mat_trim.gd")
const EDGE := 14.0  # how far the mat reaches past where tiles can lie
const MAX_ZOOM := 4.0
const TAP_SLOP := 18.0  # finger movement still counted as a tap
const NEAR_MISS := 16.0  # mat units around a tile that still count as a hit

var tiles: Dictionary = {}  # index -> Tile, only tiles still on the mat
var _stage := Stage.new()
var _world := Node3D.new()  # turned sideways in landscape
var _mat := MeshInstance3D.new()
var _side := MeshInstance3D.new()  # the darker edge under it, so it looks thick
var _trim := MeshInstance3D.new()
var foam_color := Color("23262a")
static var fabric := ""  # see Looks.FABRICS
var turned := false:  # mat lies sideways, for landscape
	set(value):
		if turned != value:
			turned = value
			_dress_mat()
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
	_stage.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_stage)
	_stage.table.add_child(_world)
	_mat.position = Vector3(Layout.MAT.x / 2, -4, Layout.MAT.y / 2) * Tile.UNIT
	_mat.material_override = StandardMaterial3D.new()
	_world.add_child(_mat)
	_side.position = Vector3(Layout.MAT.x / 2, -28, Layout.MAT.y / 2) * Tile.UNIT
	_side.material_override = StandardMaterial3D.new()
	_side.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_side.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_side)
	_trim.material_override = StandardMaterial3D.new()
	_trim.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_trim.material_override.vertex_color_use_as_albedo = true
	_trim.material_override.vertex_color_is_srgb = true
	_trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_trim)
	resized.connect(_apply_view)


## The mat with a little room around it, in layout units.
static func room() -> Vector2:
	return Layout.MAT + Vector2.ONE * (EDGE + 6.0) * 2.0


## Lays the chosen material on the mat, or its picture the right way up.
func _dress_mat() -> void:
	var foam: StandardMaterial3D = _mat.material_override
	if foam == null:
		return
	var pictured := fabric in Looks.PICTURE_MATS
	foam.roughness = 1.0
	foam.metallic_specular = 0.0
	# In 3D the light dims the mat, so start brighter to end up at the chosen color.
	foam.albedo_color = foam_color if Stage.flat else Color(foam_color.r * 1.35, foam_color.g * 1.35, foam_color.b * 1.35)
	foam.albedo_texture = load("res://assets/table/mat_%s%s.png" % [fabric, "_wide" if pictured and turned else ""]) if fabric != "" else null
	foam.uv1_triplanar = fabric != ""  # the mat has no texture coordinates of its own
	foam.uv1_scale = Vector3.ONE * 0.4  # the picture repeats every 2.5 inches
	foam.uv1_offset = Vector3.ZERO
	if pictured:
		foam.albedo_color = Color.WHITE if Stage.flat else Color(0.97, 0.97, 0.97)
		var across := (Layout.MAT + Vector2.ONE * EDGE * 2.0) * Tile.UNIT
		foam.uv1_scale = Vector3(1.0 / across.x, 1.0 / across.x, 1.0 / across.y)
		foam.uv1_offset = Vector3.ONE * 0.5
	elif fabric != "":
		foam.albedo_color = foam.albedo_color.lightened(0.12)
	foam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if Stage.flat else BaseMaterial3D.SHADING_MODE_PER_PIXEL


func setup(kinds: Array[int], face_up: Array[bool], claimed_by: Array[int], spots: Array[Vector3], toss: bool) -> void:
	_stage.apply_style()
	_dress_mat()
	_side.visible = not Stage.flat
	_side.material_override.albedo_color = foam_color.darkened(0.45)
	_side.mesh = Tile.rounded_box(Vector3(Layout.MAT.x + EDGE * 2, 50, Layout.MAT.y + EDGE * 2) * Tile.UNIT / 2.0, 0.08)
	_mat.mesh = Tile.rounded_box(Vector3(Layout.MAT.x + EDGE * 2, 8, Layout.MAT.y + EDGE * 2) * Tile.UNIT / 2.0, 0.035)
	_trim.visible = Trim.style != "" or Trim.stitching != ""
	if _trim.visible:
		var cloth: Color = Looks.PICTURE_MATS.get(fabric, foam_color)
		var pale := cloth.get_luminance() > 0.4  # gold wouldn't show on a light mat
		var gold := cloth.lerp(Color("5a3312"), 0.8) if pale else cloth.lerp(Color("d9a94e"), 0.72)
		var thread := cloth.lerp(Color("fbf3df"), 0.7)
		Trim.shade = cloth.darkened(0.5)
		Trim.threads = Looks.THREADS.get(fabric, [])
		_trim.mesh = Trim.build(Layout.MAT, EDGE, Tile.UNIT, gold, thread)
	for tile: Tile in tiles.values():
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
		var tile := Tile.new()
		tile.kind = kinds[i]
		tile.face_up = face_up[i]
		var target := Vector2(spots[i].x, spots[i].y)
		tile.lay(target, spots[i].z)
		_world.add_child(tile)
		tiles[i] = tile
		if toss:
			var heap := Layout.MAT / 2.0 + Vector2.from_angle(randf() * TAU) * randf() * 200
			tile.position = Vector3(heap.x * Tile.UNIT, randf_range(0.5, 5.0), heap.y * Tile.UNIT)
			tile.rotation.y += randf_range(-4.0, 4.0)
			var delay := randf() * 0.35
			var tween := tile.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.tween_property(tile, "position", tile.resting(target), 0.7).set_delay(delay)
			tween.tween_property(tile, "rotation:y", -spots[i].z, 0.7).set_delay(delay)


## Tiles can't be picked mid-toss: picks are final, and a moving tile is easy to miss.
func is_tossing() -> bool:
	return _toss != null and _toss.is_running()


func claim(index: int) -> void:
	tiles[index].fly_off()
	tiles.erase(index)


## The mat's size on screen, in layout units.
func _mat_size() -> Vector2:
	var across := Vector2(Layout.MAT.y, Layout.MAT.x) if turned else Layout.MAT
	return Vector2(across.x, across.y * _stage.flatten)


## Where the whole mat lies when not zoomed in.
func mat_rect() -> Rect2:
	var s := _view_scale() / _zoom
	return Rect2(position + (size - _mat_size() * s) / 2.0, _mat_size() * s).grow(EDGE * s)


## Board pixels per mat unit.
func _view_scale() -> float:
	var around := _mat_size() + Vector2.ONE * (EDGE + 6.0) * 2.0
	return minf(size.x / around.x, size.y / around.y) * _zoom


func _apply_view() -> void:
	var s := _view_scale()
	var extent := _mat_size() * s
	for axis in 2:
		var spare: float = size[axis] - extent[axis]
		if spare >= 0.0:
			_offset[axis] = spare / 2.0
		else:
			var past := maxf(20.0, (EDGE + 6.0) * s)
			_offset[axis] = clampf(_offset[axis], spare - past, past)
	_world.position.x = Layout.MAT.y * Tile.UNIT if turned else 0.0
	_world.rotation.y = -PI / 2 if turned else 0.0
	_stage.look(_offset, s)
	queue_redraw()


## The mat's shadow on the table.
func _draw() -> void:
	if Table.style == "":
		return
	var s := _view_scale()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.5)
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 16
	box.shadow_offset = Vector2(0, 5)
	box.set_corner_radius_all(8)
	draw_style_box(box, Rect2(_offset, _mat_size() * s).grow(EDGE * s * 0.97))


## Shows the mat's corner close up, for the settings.
func show_corner(pixels: float) -> void:
	_zoom = pixels * _zoom / _view_scale()
	_offset = Vector2(size.x, size.y)
	_apply_view()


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


## The spot on the mat whose tile top is drawn at this pixel.
func _to_mat(pixel: Vector2) -> Vector2:
	var at := _stage.to_table(pixel, Tile.THICKNESS)
	return Vector2(at.y, Layout.MAT.y - at.x) if turned else at


## Where the middle of a tile's top is drawn.
func screen_of(index: int) -> Vector2:
	var at := Vector2(tiles[index].position.x, tiles[index].position.z) / Tile.UNIT
	if turned:
		at = Vector2(Layout.MAT.y - at.y, at.x)
	return _stage.to_screen(at, Tile.THICKNESS)


## From a point on the mat to the tile's edge; 0 when inside.
func _distance(tile: Tile, point: Vector2) -> float:
	var middle := Vector2(tile.position.x, tile.position.z) / Tile.UNIT
	var local := (point - middle).rotated(tile.rotation.y).abs() - Layout.TILE / 2.0
	return local.max(Vector2.ZERO).length()


func _tap(point: Vector2) -> void:
	if is_tossing():
		return
	var on_mat := _to_mat(point)
	var nearest := -1
	var least := NEAR_MISS
	for i: int in tiles:
		var distance := _distance(tiles[i], on_mat)
		if distance < least:
			least = distance
			nearest = i
	if nearest != -1:
		tile_tapped.emit(nearest)


func _notification(what: int) -> void:
	# A finger lifted while the app is in the background never reports back.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED:
		_touches.clear()
