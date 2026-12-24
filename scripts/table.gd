extends Control
## The tabletop behind everything, and the tiles lying on it behind the menu.

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const WOOD := preload("res://assets/table/wood.png")
const FELT := preload("res://assets/table/felt.png")
const Flourish := preload("res://scripts/flourish.gd")
const TILE_PIXELS := 1.35  # game units per layout unit for the menu's tiles
const CLEAR := 26.0  # room between those tiles and the menu's text and buttons

## "" plain, "wood" or "felt". Trays, stitching and menu tiles come with a table.
static var style := ""

var _surface := TextureRect.new()
var _shade := TextureRect.new()
var _taken := Rect2()
var _fallen := Control.new()  # the season's petals, leaves or snow on the table
var _stage := Stage.new()
var _falling := CPUParticles2D.new()  # only behind the menu, so nothing moves during a game


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for part: Control in [_surface, _shade, _fallen, _stage]:
		part.set_anchors_preset(PRESET_FULL_RECT)
		part.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(part)
	_surface.stretch_mode = TextureRect.STRETCH_TILE
	_surface.texture_repeat = TEXTURE_REPEAT_ENABLED
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.45, 1.0])
	fade.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.5)])
	var corners := GradientTexture2D.new()
	corners.gradient = fade
	corners.fill = GradientTexture2D.FILL_RADIAL
	corners.fill_from = Vector2(0.5, 0.5)
	corners.fill_to = Vector2(1.0, 1.0)
	corners.width = 128
	corners.height = 128
	_shade.texture = corners
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stage.cast_shadows(false)
	_fallen.draw.connect(_draw_fallen)
	_falling.amount = 16
	_falling.lifetime = 14.0
	_falling.preprocess = 14.0
	_falling.emitting = false
	add_child(_falling)


func apply_style(background: Color) -> void:
	_surface.visible = style != ""
	_shade.visible = style != ""
	_surface.texture = FELT if style == "felt" else WOOD
	_surface.self_modulate = background * 2.1 if style == "felt" else Color.WHITE
	_surface.self_modulate.a = 1.0
	_stage.apply_style()
	_fallen.queue_redraw()


## Scatters tiles around the menu, never under its text or buttons (`taken`) or
## the ad.
func scatter(taken: Rect2, ad: Rect2) -> void:
	_taken = taken
	_fallen.queue_redraw()
	for old in _stage.table.get_children():
		_stage.table.remove_child(old)
		old.queue_free()
	_stage.visible = style != "" and taken.has_area()
	_falling.visible = Flourish.season != "" and taken.has_area()
	if _falling.visible:
		_falling.texture = Flourish.PIECES[Flourish.SEASONS[Flourish.season]]
		Flourish.drift(_falling, size)
		_falling.initial_velocity_min = size.y / 22.0
		_falling.initial_velocity_max = size.y / 12.0
		_falling.gravity = Vector2.ZERO
	if _falling.emitting != _falling.visible:
		_falling.emitting = _falling.visible
	if not _stage.visible:
		return
	_stage.look(Vector2.ZERO, TILE_PIXELS)
	var chance := RandomNumberGenerator.new()
	chance.seed = 8  # the same arrangement every time
	var radius := Layout.TILE.length() / 2.0 * TILE_PIXELS
	var clear := taken.grow(CLEAR)
	var spots: Array[Vector2] = []
	for attempt in 1500:
		var at := Vector2(chance.randf_range(0, size.x), chance.randf_range(0, size.y))
		if at.distance_to(at.clamp(clear.position, clear.end)) < radius:
			continue
		if ad.has_area() and at.distance_to(at.clamp(ad.position, ad.end)) < radius:
			continue
		if spots.any(func(other: Vector2) -> bool: return other.distance_to(at) < radius * 2.0):
			continue
		spots.append(at)
		var tile := Tile.new()
		tile.kind = chance.randi_range(0, 41)
		tile.face_up = chance.randf() < 0.7
		tile.lay(_stage.to_table(at, Tile.THICKNESS / 2.0), chance.randf_range(-0.6, 0.6))
		_stage.table.add_child(tile)
	_stage.draw_once()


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
		if words.has_point(at * size):
			continue
		_fallen.draw_set_transform(at * size + Vector2(3, 5), turn, scale_by)
		_fallen.draw_texture(piece, -piece.get_size() / 2.0, Color(0, 0, 0, 0.35))
		_fallen.draw_set_transform(at * size, turn, scale_by)
		_fallen.draw_texture(piece, -piece.get_size() / 2.0, Color(0.88, 0.88, 0.88))
