extends Control
## The tabletop behind everything, and the tiles lying on it behind the menu.

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Top := preload("res://scripts/table_top.gd")
const Flourish := preload("res://scripts/flourish.gd")
const Decor := preload("res://scripts/decor.gd")
const TILE_PIXELS := 1.35  # game units per layout unit for the menu's tiles
const EDGE := 100.0  # how much of the screen shows the front of the table, on the menu
const CLEAR := 26.0  # room between those tiles and the menu's text and buttons

## "" plain, "wood" or "felt". The trays come with a table.
static var style := ""

var _top := Top.new()
var _shadows := Node3D.new()
var _background := Color.BLACK
var _spots: Array[Vector3] = []  # what lies on the table: x, y and how much room it takes
var _taken := Rect2()
var _last := []
var _fallen := Control.new()  # the season's petals, leaves or snow on the table
var _stage := Stage.new()
var _decor := Decor.new()
var _falling := CPUParticles2D.new()  # only behind the menu, so nothing moves during a game


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for part: Control in [_stage, _fallen]:
		part.set_anchors_preset(PRESET_FULL_RECT)
		part.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(part)
	_stage.cast_shadows(false)  # the table draws its own, softer ones
	_stage.viewport.add_child(_top)
	_stage.viewport.add_child(_shadows)
	_stage.viewport.add_child(_decor.scenes)
	add_child(_decor)
	_fallen.draw.connect(_draw_fallen)
	_falling.amount = 16
	_falling.lifetime = 14.0
	_falling.preprocess = 14.0
	_falling.emitting = false
	add_child(_falling)


func apply_style(background: Color) -> void:
	_background = background
	_last = []
	_stage.apply_style()
	_fallen.queue_redraw()


## Scatters tiles around the menu, never under its text or buttons (`taken`) or
## the ad. During a game `busy` is where the mat, trays and scores are, and only a few
## holiday pieces stand around them.
func scatter(taken: Rect2, ad: Rect2, busy: Array[Rect2] = []) -> void:
	var now := [taken, ad, busy, Decor.holiday, Stage.flat, size]
	if not taken.has_area() and now == _last:
		return
	_last = now
	_taken = taken
	_fallen.queue_redraw()
	for old in _stage.table.get_children():
		_stage.table.remove_child(old)
		old.queue_free()
	_decor.ad = ad
	_decor.covered = busy
	_decor.lip = EDGE - 6.0 if taken.has_area() and not Stage.flat else 0.0
	_decor.clear(taken.has_area())
	_falling.visible = Flourish.season != "" and taken.has_area()
	if _falling.visible:
		_falling.texture = Flourish.PIECES[Flourish.SEASONS[Flourish.season]]
		Flourish.drift(_falling, size)
		_falling.initial_velocity_min = size.y / 22.0
		_falling.initial_velocity_max = size.y / 12.0
		_falling.gravity = Vector2.ZERO
	if _falling.emitting != _falling.visible:
		_falling.emitting = _falling.visible
	_spots.clear()
	for old in _shadows.get_children():
		old.queue_free()
	if size.x < 1.0:
		return
	_stage.look(Vector2.ZERO, TILE_PIXELS)
	var edge := EDGE if taken.has_area() and not Stage.flat else 0.0
	_top.build(_stage, size, TILE_PIXELS, edge, style, _background)
	_stage.draw_once()
	if not taken.has_area() and busy.is_empty():
		return
	var room := Vector2(size.x, size.y - (EDGE if taken.has_area() else 0.0))
	var chance := RandomNumberGenerator.new()
	chance.seed = 8  # the same arrangement every time
	var radius := Layout.TILE.length() / 2.0 * TILE_PIXELS
	var clear := taken.grow(CLEAR)
	var spots := _spots
	var words: Array[Rect2] = [clear]
	if not taken.has_area():
		words = busy
	for piece: Array in (Decor.PIECES if taken.has_area() else Decor.SMALL).get(Decor.holiday, []):
		var tries := 0
		while tries < 900:  # smaller each time it finds no room
			var big: float = ([1.0, 0.8, 0.64] if taken.has_area() else [0.66, 0.54, 0.44])[tries / 300]
			var reach: float = piece[1] / Tile.UNIT * TILE_PIXELS * big
			var at := Vector2(chance.randf_range(reach, room.x - reach), chance.randf_range(reach, room.y - reach))
			tries += 1
			if _blocked(at, reach, words, ad, spots):
				continue
			spots.append(Vector3(at.x, at.y, reach))
			var foot := _stage.to_table(at + Vector2(0, reach * 0.42), 0.0)
			_decor.place(piece[0], foot, _stage, big)
			var wide: float = piece[1] * big / Tile.UNIT
			_shade(foot + Vector2(wide * 0.16, wide * 0.05), Vector2(wide * 0.88, wide * 0.52), 0.0, wide * 0.30, 0.7)
			break
	if not taken.has_area():
		_stage.draw_once()
		return
	for attempt in 1500:
		var at := Vector2(chance.randf_range(0, room.x), chance.randf_range(0, room.y - radius * 0.9))
		if _blocked(at, radius, words, ad, spots):
			continue
		spots.append(Vector3(at.x, at.y, radius))
		var tile := Tile.new()
		tile.kind = chance.randi_range(0, 41)
		tile.face_up = chance.randf() < 0.7
		tile.lay(_stage.to_table(at, Tile.THICKNESS / 2.0), chance.randf_range(-0.6, 0.6))
		_stage.table.add_child(tile)
		var spot := Vector2(tile.position.x, tile.position.z) / Tile.UNIT
		_shade(spot, Layout.TILE / 2.0, tile.rotation.y, 9.0, 0.6)
		_shade(spot + Vector2(17, 4), Layout.TILE / 2.0, tile.rotation.y, 24.0, 0.6)
	_stage.draw_once()


func _shade(at: Vector2, half: Vector2, turn: float, blur: float, dark: float) -> void:
	if not Stage.flat:
		_shadows.add_child(Top.shadow(at, half, turn, blur, dark))


func _blocked(at: Vector2, reach: float, words: Array[Rect2], ad: Rect2, spots: Array[Vector3]) -> bool:
	if words.any(func(part: Rect2) -> bool: return at.distance_to(at.clamp(part.position, part.end)) < reach):
		return true
	if ad.has_area() and at.distance_to(at.clamp(ad.position, ad.end)) < reach:
		return true
	return spots.any(func(other: Vector3) -> bool: return Vector2(other.x, other.y).distance_to(at) < reach + other.z)


## Mostly near the edges, and never behind words.
func _draw_fallen() -> void:
	if Flourish.season == "":
		return
	var piece: Texture2D = Flourish.PIECES[Flourish.SEASONS[Flourish.season]]
	var chance := RandomNumberGenerator.new()
	chance.seed = 21
	var words := _taken.grow(16) if _taken.has_area() else Rect2(size.x * 0.12, 0, size.x * 0.76, size.y)
	for i in 90:
		var at := Vector2(chance.randf(), chance.randf())
		at.x = pow(at.x * 2.0, 2.2) / 2.0 if at.x < 0.5 else 1.0 - pow((1.0 - at.x) * 2.0, 2.2) / 2.0
		var turn := chance.randf() * TAU
		var scale_by := Vector2.ONE * chance.randf_range(0.35, 0.75)
		if words.has_point(at * size) or at.y * size.y > size.y - EDGE - 24.0:
			continue
		if _spots.any(func(spot: Vector3) -> bool: return Vector2(spot.x, spot.y).distance_to(at * size) < spot.z + 20.0):
			continue
		_fallen.draw_set_transform(at * size + Vector2(3, 5), turn, scale_by)
		_fallen.draw_texture(piece, -piece.get_size() / 2.0, Color(0, 0, 0, 0.35))
		_fallen.draw_set_transform(at * size, turn, scale_by)
		_fallen.draw_texture(piece, -piece.get_size() / 2.0, Color(0.88, 0.88, 0.88))
