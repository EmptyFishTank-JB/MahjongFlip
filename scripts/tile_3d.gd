extends Node3D
## A solid mahjong tile: ivory face, green back, rounded edges.
## Layout units are hundredths of an inch; the 3D world is in inches.

const Layout := preload("res://scripts/tile_layout.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const SHADER: Shader = preload("res://scripts/tile_3d.gdshader")
const GLOW_SHADER: Shader = preload("res://scripts/highlight.gdshader")
const UNIT := 0.01
const THICKNESS := 58.0  # layout units
const SIZE := Vector3(Layout.TILE.x, THICKNESS, Layout.TILE.y) * UNIT
const EDGE := 8.0  # layout units; the face is only flat inside this rounded edge
const LIFT := 0.35  # how far a picked tile rises
const FLIP_SECONDS := 0.32
const LOGO := 99  # the studio's own tile. 42 is kept for the joker, which some sets have a face for already
const LOGO_FACE := preload("res://assets/logo_tile.png")

static var _mesh: ArrayMesh
static var _materials: Dictionary = {}
static var _look := {}
static var _faces: Texture2D
static var _glow_material: StandardMaterial3D
static var _glow_sheet: PlaneMesh  # for every highlight but the plain gold one
static var highlight := 0  # see Looks.HIGHLIGHTS

var kind := 0:
	set(value):
		kind = value
		_body.material_override = _material(value)
var face_up := true:
	set(value):
		face_up = value
		_body.rotation.z = 0.0 if value else PI
var marked := false:
	set(value):
		marked = value
		_glow.visible = value
		if value:
			_light_up()
		_move_to_rest(0.12)
var level := 0  # 1 when lying on top of another tile
var _body := MeshInstance3D.new()
var _glow := MeshInstance3D.new()
var _motion: Tween


func _init() -> void:
	if _mesh == null:
		_mesh = rounded_box(SIZE / 2.0, EDGE * UNIT, 6)
		_glow_material = StandardMaterial3D.new()
		_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow_material.albedo_color = Color("ffd23f")
		_glow_sheet = PlaneMesh.new()
		_glow_sheet.size = Vector2(SIZE.x, SIZE.z) + Vector2.ONE * 0.66
		_glow_sheet.material = ShaderMaterial.new()
		_glow_sheet.material.shader = GLOW_SHADER
		_glow_sheet.material.set_shader_parameter("sheet", _glow_sheet.size)
		_glow_sheet.material.set_shader_parameter("tile", Vector2(SIZE.x, SIZE.z))
	_body.mesh = _mesh
	# By chance alone, so marble never hints at the face.
	_body.set_instance_shader_parameter("cut", Vector4(randf(), randf(), randf() * TAU, randf() * 0.7))
	add_child(_body)
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.visible = false
	add_child(_glow)


func _light_up() -> void:
	var plain := highlight == 0
	_glow.mesh = _mesh if plain else _glow_sheet
	_glow.material_override = _glow_material if plain else null
	_glow.scale = Vector3(1.2, 0.12, 1.15) if plain else Vector3.ONE
	_glow.position.y = -SIZE.y / 2.0 + (0.0 if plain else 0.24)  # over its neighbors
	_glow_sheet.material.set_shader_parameter("style", highlight)


static func _material(for_kind: int) -> ShaderMaterial:
	if not _materials.has(for_kind):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("cell", Vector2(for_kind % 8, for_kind / 8))
		material.set_shader_parameter("size", Vector2(SIZE.x, SIZE.z))
		if for_kind == LOGO:
			material.set_shader_parameter("cell", Vector2.ZERO)
			material.set_shader_parameter("cells", Vector2.ONE)
		_materials[for_kind] = material
	_materials[for_kind].set_shader_parameter("flat_look", Stage.flat)
	_apply_look(_materials[for_kind])
	_materials[for_kind].set_shader_parameter("faces", LOGO_FACE if for_kind == LOGO else _faces)
	return _materials[for_kind]


## The tile's material and back; see Looks.dress(). Every tile shares these, so this
## changes tiles already on show too.
static func set_look(look: Dictionary) -> void:
	_look = look
	for material: ShaderMaterial in _materials.values():
		_apply_look(material)


static func _apply_look(material: ShaderMaterial) -> void:
	for part: String in _look:
		material.set_shader_parameter(part, _look[part])
	if _look.get("dark", false) and material == _materials.get(LOGO):  # the logo is painted for ivory
		material.set_shader_parameter("dark", false)
		material.set_shader_parameter("body", load("res://assets/backs/ivory.png"))


## Loads only the wanted picture sheet, since each takes a fair bit of memory.
## `style` is one of Looks.FACES. `wear` is 0 for new paint, 1 for lightly worn or 2 for well worn.
static func set_faces(style: String, wear: int) -> void:
	var set_name := "_" + style if style != "" else ""
	_faces = load("res://assets/tile_faces%s%s.png" % [set_name, "_worn%d" % wear if wear > 0 else ""])
	for each: int in _materials:
		if each != LOGO:
			_materials[each].set_shader_parameter("faces", _faces)


## Lays the tile at a spot in layout units, turned by `angle` (clockwise).
func lay(at: Vector2, angle: float) -> void:
	position = resting(at)
	rotation.y = -angle


func resting(at: Vector2) -> Vector3:
	return Vector3(at.x * UNIT, _rest_height(), at.y * UNIT)


func _rest_height() -> float:
	return SIZE.y * (level + 0.5) + (LIFT if marked else 0.0)


func _move_to_rest(seconds: float) -> void:
	if _motion:
		_motion.kill()
	if not is_inside_tree():
		position.y = _rest_height()
		return
	_motion = create_tween()
	_motion.tween_property(self, "position:y", _rest_height(), seconds)


## Turns the tile over in the air.
func flip_to(up: bool, seconds := FLIP_SECONDS) -> void:
	if _motion:
		_motion.kill()
	var from := _body.rotation.z
	face_up = up
	_body.rotation.z = from
	_motion = create_tween()
	_motion.tween_property(self, "position:y", SIZE.y * 0.5 + 1.0, seconds * 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_motion.parallel().tween_property(_body, "rotation:z", 0.0 if up else PI, seconds).set_trans(Tween.TRANS_SINE)
	_motion.tween_property(self, "position:y", _rest_height(), seconds * 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func fly_off() -> void:
	if _motion:
		_motion.kill()
	_motion = create_tween()
	_motion.tween_property(self, "position:y", 2.5, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_motion.tween_property(self, "scale", Vector3.ONE * 0.02, 0.22)
	_motion.tween_callback(queue_free)


## A box with rounded edges: an octant of a sphere at each corner, joined up.
static func rounded_box(half: Vector3, radius: float, steps := 4) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var signs := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	var inner := half - Vector3.ONE * radius
	for hemisphere in 2:
		for i in steps + 1:
			var down := (hemisphere + i / float(steps)) * PI / 2
			for quadrant in 4:
				for j in steps + 1:
					var around := (quadrant + j / float(steps)) * PI / 2
					var normal := Vector3(sin(down) * cos(around), cos(down), sin(down) * sin(around))
					var corner := Vector3(signs[quadrant].x, 1.0 if hemisphere == 0 else -1.0, signs[quadrant].y)
					points.append(corner * inner + normal * radius)
					normals.append(normal)
	var columns := 4 * (steps + 1)
	var rows := 2 * (steps + 1)
	for row in rows - 1:
		for column in columns:
			var a := row * columns + column
			var b := row * columns + (column + 1) % columns
			indices.append_array([a, a + columns, b + columns, a, b + columns, b])
	var top: Array[int] = []
	for quadrant in 4:
		top.append(quadrant * (steps + 1))
	var base := (rows - 1) * columns
	indices.append_array([top[0], top[1], top[2], top[0], top[2], top[3]])
	indices.append_array([base + top[0], base + top[2], base + top[1], base + top[0], base + top[3], base + top[2]])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
