extends MeshInstance3D
## The tabletop itself, in the same 3D view as the tiles on it: planks with rounded
## grooves between them, or a smooth slab, and a rounded front edge.

const Stage := preload("res://scripts/tile_stage.gd")
const UNIT := Stage.UNIT
const WOOD := preload("res://assets/table/wood.png")
const FELT := preload("res://assets/table/felt.png")
const SHADOW := preload("res://scripts/shadow.gdshader")
const PLANK := 0.25  # of the wood picture
const GROOVE := Vector2(7, 6)  # half its width, and its depth
const NOSE := 24.0  # how round the front edge is
const SLAB := 84.0  # how thick the top is
const APRON := Vector2(26, 300)  # how far back the board under it sits, and how far down it goes
const LIGHT := Vector2(0.47, 0.88)  # towards the front and up
const BRIGHTEST := 1.7
const ACROSS := 16  # pieces from side to side, for the darker corners


## Fills `stage`, `size` pixels big. The front edge starts `edge` pixels from the
## bottom of the screen; 0 runs the table off the screen.
func build(stage: Stage, size: Vector2, pixels: float, edge: float, style: String, color: Color) -> void:
	var back := stage.to_table(Vector2.ZERO, 0.0).y - 40.0
	var front := stage.to_table(Vector2(0, size.y - edge), 0.0).y + (0.0 if edge > 0.0 else 40.0)
	var wide := size.x / pixels
	var made := ArrayMesh.new()
	var picture := WOOD.get_width() / pixels  # layout units
	var top := PackedVector2Array([Vector2(front - NOSE, 0)])  # z and height, front to back
	if style == "wood":
		var z := front
		while z > back:
			z -= picture * PLANK
			for step in 9:
				var t := step / 4.0 - 1.0
				top.append(Vector2(z - t * GROOVE.x, -GROOVE.y * (1.0 - t * t)))
	else:
		top.append(Vector2(back, 0))
	var nose := PackedVector2Array()
	for step in 13:  # round at the bottom too
		var angle := PI / 2 * step / 12.0
		nose.append(Vector2(front - NOSE * 0.6, -SLAB + NOSE * 0.6) + Vector2(sin(angle), -cos(angle)) * NOSE * 0.6)
	for step in 13:
		var angle := PI / 2 * step / 12.0
		nose.append(Vector2(front - NOSE, -NOSE) + Vector2(cos(angle), sin(angle)) * NOSE)
	var apron := PackedVector2Array([Vector2(front - APRON.x, -APRON.y), Vector2(front - APRON.x, -SLAB - 34.0), Vector2(front - APRON.x, -SLAB)])
	_strip(made, top, wide, front, picture, stage, size)
	_strip(made, nose, wide, front, picture, stage, size)
	_strip(made, apron, wide, front, picture, stage, size)
	mesh = made
	for part in 3:
		var paint := StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if style == "wood" or (style == "felt" and part > 0):  # felt has a wooden rail
			paint.albedo_texture = WOOD
			paint.albedo_color = Color(1.5, 1.45, 1.4)
		elif style == "felt":
			paint.albedo_texture = FELT
			paint.uv1_scale = Vector3.ONE * WOOD.get_width() / FELT.get_width()
			paint.albedo_color = color * 2.7
		else:
			paint.albedo_color = color * 1.55  # light enough for shadows to show
		paint.albedo_color = (paint.albedo_color.srgb_to_linear() * BRIGHTEST).linear_to_srgb()
		paint.albedo_color.a = 1.0
		set_surface_override_material(part, paint)


func _strip(made: ArrayMesh, side: PackedVector2Array, wide: float, front: float, picture: float, stage: Stage, size: Vector2) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	var surface := made.get_surface_count()
	for i in side.size():
		if i > 0:
			along += side[i].distance_to(side[i - 1])
		var slope := (side[mini(i + 1, side.size() - 1)] - side[maxi(i - 1, 0)]).normalized()
		for j in ACROSS + 1:
			var x := wide * j / ACROSS
			var on_screen := stage.to_screen(Vector2(x, side[i].x), side[i].y) / size - Vector2(0.5, 0.5)
			if surface > 0:  # the front catches the light
				on_screen.y *= 0.45
			var lit := maxf(0.0, Vector2(-slope.y, slope.x).dot(LIGHT) * -1.0)
			var shade := 0.35 + 0.74 * lit + 0.55 * pow(lit, 40.0)
			if Stage.flat:
				shade = 1.0
			elif side.size() == 3:  # in the shadow of the top
				shade *= [0.62, 0.62, 0.15][i]
			var dark := shade / BRIGHTEST * (1.0 - 0.5 * smoothstep(0.32, 0.75, on_screen.length()))
			tool.set_color(Color(dark, dark, dark))
			tool.set_uv(Vector2(x / picture, (side[i].x - front) / picture if surface == 0 else -along / picture))
			tool.add_vertex(Vector3(x, side[i].y, side[i].x) * UNIT)
	for i in side.size() - 1:
		for j in ACROSS:
			var a := i * (ACROSS + 1) + j
			for corner: int in [a, a + ACROSS + 1, a + 1, a + 1, a + ACROSS + 1, a + ACROSS + 2]:
				tool.add_index(corner)
	tool.commit(made)


## A soft shadow on the table, `half` its size each way from the middle.
static func shadow(at: Vector2, half: Vector2, turn: float, blur: float, dark: float) -> MeshInstance3D:
	var quad := PlaneMesh.new()
	quad.size = (half + Vector2.ONE * blur) * 2.0 * UNIT
	var paint := ShaderMaterial.new()
	paint.shader = SHADOW
	paint.set_shader_parameter("half_size", half + Vector2.ONE * blur)
	paint.set_shader_parameter("blur", blur)
	paint.set_shader_parameter("dark", dark)
	var made := MeshInstance3D.new()
	made.mesh = quad
	made.material_override = paint
	made.position = Vector3(at.x, 0.8, at.y) * UNIT
	made.rotation.y = turn
	return made
