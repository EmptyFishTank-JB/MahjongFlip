extends Control
## The opening: a tile lies face down on the table, turns over to show the studio's logo,
## then everything fades to the menu. A tap skips it.

signal flipped
signal finished

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Top := preload("res://scripts/table_top.gd")
const Table := preload("res://scripts/table.gd")
const DARK := Color(0.06, 0.12, 0.11)  # the app's splash colour
const TURN := 0.07  # slightly askew
const FLIP := 0.5

var tile := Tile.new()
var _stage := Stage.new()
var _top := Top.new()
var _shadows: Array[MeshInstance3D] = []
var _cover := ColorRect.new()
var _tween: Tween
var _leaving := false


func _init() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	for part: Control in [_stage, _cover]:
		part.set_anchors_preset(PRESET_FULL_RECT)
		part.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(part)
	_cover.color = DARK
	_stage.cast_shadows(false)
	_stage.viewport.add_child(_top)
	tile.kind = Tile.LOGO
	tile.face_up = false
	tile.lay(Vector2.ZERO, TURN)
	_stage.table.add_child(tile)
	if not Stage.flat:
		for blur: float in [9.0, 24.0]:
			var shadow := Top.shadow(Vector2.ZERO, Layout.TILE / 2.0, tile.rotation.y, blur, 0.6)
			_shadows.append(shadow)
			_stage.table.add_child(shadow)
	resized.connect(_fit)


func _ready() -> void:
	_fit()
	for frame in 3:  # the first ones take longest, and would eat into the fade
		await get_tree().process_frame
	if _leaving:
		return
	_tween = create_tween()
	_tween.tween_property(_cover, "color:a", 0.0, 0.25)
	_tween.tween_interval(0.3)
	_tween.tween_callback(func() -> void:
		flipped.emit()
		tile.flip_to(true, FLIP))
	_tween.tween_interval(FLIP + 1.15)
	_tween.tween_callback(skip)


func _fit() -> void:
	if size.x < 1.0:
		return
	var pixels := minf(size.x * 0.62 / Layout.TILE.x, size.y * 0.62 / Layout.TILE.y)
	_stage.look(Vector2.ZERO, pixels)
	_top.build(_stage, size, pixels, 0.0, Table.style, RenderingServer.get_default_clear_color())
	var middle := _stage.to_table(size / 2.0, Tile.THICKNESS / 2.0) * Tile.UNIT
	tile.position.x = middle.x
	tile.position.z = middle.y


func _process(_delta: float) -> void:
	var lift := maxf(0.0, tile.position.y - Tile.SIZE.y / 2.0)
	for i in _shadows.size():  # slides away from the light as the tile rises
		var rest := Vector2(0.17, 0.04) if i == 1 else Vector2.ZERO
		_shadows[i].position.x = tile.position.x + rest.x + lift * 0.25
		_shadows[i].position.z = tile.position.z + rest.y + lift * 0.15
		_shadows[i].material_override.set_shader_parameter("dark", 0.6 - 0.25 * minf(lift, 1.0))  # and gets fainter


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		skip()


## Fades to the menu, whatever is still going on.
func skip() -> void:
	if _leaving:
		return
	_leaving = true
	mouse_filter = MOUSE_FILTER_IGNORE
	if _tween:
		_tween.kill()
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.35)
	fade.tween_callback(func() -> void:
		finished.emit()
		queue_free())
