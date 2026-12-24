extends SubViewportContainer
## A small 3D scene seen from above at a slight tilt, so tiles show their front
## edge. The camera has no perspective, which keeps the maths between screen and
## table simple. Table positions are in layout units (see tile_3d.gd).

const UNIT := 0.01
const TILT := 0.4  # radians away from straight down
const DISTANCE := 40.0

## The "Flat" tile option: seen from straight above, with no light or shadow.
static var flat := false

var flatten := 1.0  # how much depth shrinks on screen
var rise := 0.0  # how far up the screen a unit of height moves
var viewport := SubViewport.new()
var table := Node3D.new()
var _camera := Camera3D.new()
var _sun := DirectionalLight3D.new()
var _offset := Vector2.ZERO
var _scale := 1.0
var _rests := false
var _frames_left := 0


func _init() -> void:
	stretch = true
	mouse_filter = MOUSE_FILTER_IGNORE
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.gui_disable_input = true
	viewport.msaa_3d = Viewport.MSAA_4X
	add_child(viewport)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.near = 1.0
	_camera.far = DISTANCE * 2.0
	viewport.add_child(_camera)
	_sun.rotation = Vector3(-1.0, -0.6, 0)
	_sun.shadow_opacity = 0.75
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = DISTANCE * 1.6
	viewport.add_child(_sun)
	cast_shadows(true)
	var surroundings := WorldEnvironment.new()
	surroundings.environment = Environment.new()
	surroundings.environment.background_mode = Environment.BG_COLOR
	surroundings.environment.background_color = Color.BLACK
	surroundings.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	surroundings.environment.ambient_light_color = Color.WHITE
	surroundings.environment.ambient_light_energy = 0.42
	viewport.add_child(surroundings)
	viewport.add_child(table)
	apply_style()
	resized.connect(_aim)
	resized.connect(_redraw_if_resting)
	viewport.size_changed.connect(_redraw_if_resting)


func apply_style() -> void:
	var tilt := 0.0 if flat else TILT
	flatten = cos(tilt)
	rise = sin(tilt)
	_camera.rotation.x = tilt - PI / 2
	_sun.visible = not flat
	_aim()


## The Compatibility renderer adds a shadow-casting light on top of the finished
## picture instead of mixing it in, so it needs far less energy to look the same.
func cast_shadows(on: bool) -> void:
	_sun.shadow_enabled = on
	_sun.light_energy = 0.07 if on else 0.55


## Puts the table's origin at `offset` pixels, at `pixels` per layout unit.
func look(offset: Vector2, pixels: float) -> void:
	_offset = offset
	_scale = pixels
	_aim()


func _aim() -> void:
	if size.y < 1.0:
		return
	var middle := to_table(size / 2.0, 0.0) * UNIT
	_camera.size = size.y / _scale * UNIT
	_camera.position = Vector3(middle.x, 0, middle.y) + _camera.basis.z * DISTANCE


func to_screen(at: Vector2, height: float) -> Vector2:
	return _offset + Vector2(at.x, at.y * flatten - height * rise) * _scale


func to_table(pixel: Vector2, height: float) -> Vector2:
	var p := (pixel - _offset) / _scale
	return Vector2(p.x, (p.y + height * rise) / flatten)


## For scenes that only change now and then: draw a few frames, then rest to save
## battery. Anything that could wipe the picture starts it drawing again.
func draw_once() -> void:
	_rests = true
	_frames_left = 4
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _process(_delta: float) -> void:
	if _rests and _frames_left > 0:
		_frames_left -= 1
		if _frames_left == 0:
			viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _redraw_if_resting() -> void:
	if _rests:
		draw_once()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_APPLICATION_RESUMED:
		_redraw_if_resting()
