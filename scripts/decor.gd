extends Control
## Holiday decorations on the tabletop: string lights around the screen, and little
## 3D scenes that stand among the menu's tiles. The table places the scenes; this
## builds them and draws everything that glows or twinkles.

const Stage := preload("res://scripts/tile_stage.gd")
const Tile := preload("res://scripts/tile_3d.gd")
## Scenes for each holiday, biggest first, with the room each needs in inches.
const PIECES := {
	"christmas": [["village", 1.30], ["house", 0.88], ["snowman", 0.66], ["presents", 0.64], ["canes", 0.56]],
	"halloween": [["graveyard", 1.30], ["cauldron", 0.80], ["pumpkins", 0.78], ["hat", 0.66], ["candy", 0.56]],
}
## The ones small enough to stand beside the mat during a game.
const SMALL := {
	"christmas": [["snowman", 0.66], ["presents", 0.64], ["canes", 0.56]],
	"halloween": [["pumpkins", 0.78], ["candy", 0.56], ["hat", 0.66]],
}
const BULBS := {
	"christmas": [Color("ff3b30"), Color("34d158"), Color("ffcf33"), Color("3d9bff"), Color("ff7ad9")],
	"halloween": [Color("ff8a1f"), Color("a64dff"), Color("ff8a1f"), Color("7be04a")],
}
const SPACING := 62.0  # between bulbs
const HOOKS := 5  # bulbs from one hook to the next
const SAG := 20.0
const FRAMES := 12.0  # a second, plenty for twinkling

static var holiday := ""
static var _materials := {}

var scenes := Node3D.new()  # lives in the table's 3D view
var ad := Rect2()  # nothing twinkles next to an ad
var lip := 0.0  # height of the table's front edge on screen
var covered: Array[Rect2] = []  # the lights pass behind these
var _built := {}  # name -> scene, made once and moved around
var _bulbs: Array = []  # place, way in, colour
var _wires: Array[PackedVector2Array] = []
var _glows: Array = []  # place, radius, colour
var _webs := false
var _time := 0.0
var _halo: GradientTexture2D


## Which holiday it is on this date, if any.
static func on(date: Dictionary) -> String:
	return {12: "christmas", 10: "halloween"}.get(int(date.month), "")


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	_halo = GradientTexture2D.new()
	_halo.gradient = fade
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1.0, 0.5)
	resized.connect(_string_lights)


func _process(delta: float) -> void:
	if holiday == "" or not is_visible_in_tree():
		return
	var before := int(_time * FRAMES)
	_time += delta
	if int(_time * FRAMES) != before:
		queue_redraw()


## Starts over, for a new layout. `menu` is whether the scenes will be out too.
func clear(menu: bool) -> void:
	for old: Node3D in scenes.get_children():
		old.hide()
	_glows.clear()
	_webs = menu and holiday == "halloween"
	_string_lights()


## Stands a scene on the table, middle at `spot` in layout units.
func place(piece: String, spot: Vector2, stage: Stage, big := 1.0) -> void:
	var key := piece + (" flat" if Stage.flat else "")
	if not _built.has(key):
		_built[key] = Node3D.new()
		call("_" + piece, _built[key])
		scenes.add_child(_built[key])
	var made: Node3D = _built[key]
	made.show()
	made.scale = Vector3.ONE
	made.position = Vector3(spot.x, 0, spot.y) * Tile.UNIT
	# Straight towards the camera, which looks the same but keeps its back above the table.
	made.position += Vector3(0, stage.flatten, stage.rise) * 2.0
	# Leaning back shows more of its front than the table's steep view would.
	made.rotation.x = -(1.0 - (0.0 if Stage.flat else Stage.TILT))
	made.scale = Vector3.ONE * big
	for light: Node3D in made.find_children("*", "Marker3D", true, false):
		var at := light.position
		var above := light.get_parent()
		while above != scenes:  # it may not be on screen yet
			at = above.transform * at
			above = above.get_parent()
		at /= Tile.UNIT
		_glows.append([stage.to_screen(Vector2(at.x, at.z), at.y), light.get_meta("radius") * big, light.get_meta("color")])


# --- Lights ---

func _string_lights() -> void:
	_bulbs.clear()
	_wires.clear()
	queue_redraw()
	if holiday == "" or size.x < 100.0:
		return
	var area := Rect2(Vector2.ZERO, size).grow(-9)
	var corners := [area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]
	for side in 4:
		if side == 2 and lip > 0.0:  # hanging off the front of the table
			_string(Vector2(area.position.x, size.y - lip), Vector2(area.end.x, size.y - lip), 0.6)
			continue
		var gap := Vector2(0, 46.0 * (1 if side == 1 else -1)) if side % 2 == 1 else Vector2.ZERO  # no bulbs on top of each other in the corners
		var from: Vector2 = corners[side] + gap
		var to: Vector2 = corners[(side + 1) % 4] - gap
		if lip > 0.0:
			from.y = minf(from.y, size.y - lip - 40.0)
			to.y = minf(to.y, size.y - lip - 40.0)
		_string(from, to)
	if covered.size() == 3:  # upright, the mat fills the width: hang some below it
		var mat := covered[2]
		var trays := covered[1]
		if trays.position.y > mat.end.y and trays.position.y - mat.end.y > 34.0:
			_string(Vector2(area.position.x, mat.end.y + 5), Vector2(area.end.x, mat.end.y + 5), 0.45)


## One line of lights, leaving out any stretch that would run behind something.
func _string(from: Vector2, to: Vector2, sag := 1.0) -> void:
	var inward := (to - from).normalized().orthogonal() * -1.0
	var spans := maxi(1, roundi(from.distance_to(to) / (SPACING * HOOKS)))
	var clear_of := ad.grow(40) if ad.has_area() else Rect2()
	for span in spans:
		var hang := func(t: float) -> Vector2: return from.lerp(to, (span + t) / spans) + inward * SAG * sag * 4.0 * t * (1.0 - t)
		var wire := PackedVector2Array()
		for step in 13:
			wire.append(hang.call(step / 12.0))
		var bulbs: Array = []
		for i in HOOKS:
			var count := _bulbs.size() + i
			bulbs.append([hang.call((i + 0.5) / HOOKS), inward.rotated(sin(count * 2.7) * 0.22), BULBS[holiday][count % BULBS[holiday].size()], count])
		if bulbs.any(func(bulb: Array) -> bool: return _hidden(bulb[0] + bulb[1] * 16.0, clear_of)):
			continue
		_wires.append(wire)
		_bulbs.append_array(bulbs)


func _draw() -> void:
	if holiday == "":
		return
	if _webs:
		for corner: Vector2 in [Vector2(0, 0), Vector2(size.x, 0)]:
			_web(corner, 1.0 if corner.x == 0.0 else -1.0)
	for wire in _wires:
		draw_polyline(wire * Transform2D(0.0, Vector2(-2, -4)), Color(0, 0, 0, 0.35), 4.0)
		draw_polyline(wire, Color("2c6a44") if holiday == "christmas" else Color("4a3c58"), 4.0, true)
	for bulb: Array in _bulbs:
		var beat := 0.5 + 0.5 * sin(_time * 2.2 + bulb[3] * 1.9)
		_bulb(bulb[0], bulb[1], bulb[2], 0.35 + 0.65 * beat, holiday == "halloween" and bulb[3] % 4 == 0)
	for i in _glows.size():
		var glow: Array = _glows[i]
		var flicker := 0.62 + 0.22 * sin(_time * 7.0 + i * 2.1) + 0.16 * sin(_time * 12.7 + i * 5.3)
		_glow(glow[0], glow[1], Color(glow[2], 0.75 * flicker))


func _hidden(at: Vector2, clear_of: Rect2) -> bool:
	return clear_of.has_point(at) or covered.any(func(part: Rect2) -> bool: return part.has_point(at))


func _glow(at: Vector2, radius: float, color: Color) -> void:
	draw_texture_rect(_halo, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false, color)


func _bulb(at: Vector2, way: Vector2, color: Color, lit: float, pumpkin: bool) -> void:
	var middle := at + way * 17.0
	_glow(middle, 44.0, Color(color, 0.55 * lit))
	draw_line(at, at + way * 8.0, Color("23302a"), 9.0)
	if pumpkin:
		for x: float in [-6.0, 6.0, 0.0]:
			draw_set_transform(middle + way.orthogonal() * x, way.angle() - PI / 2, Vector2(0.72, 1.0))
			draw_circle(Vector2.ZERO, 11.5, color.darkened(0.12 + absf(x) * 0.03), true, -1.0, true)
		draw_set_transform(middle)
		var face := Color("ffe27a").lerp(Color("8a3a08"), 1.0 - lit)
		for x: float in [-5.0, 5.0]:
			draw_colored_polygon(PackedVector2Array([Vector2(x - 3, -1), Vector2(x + 3, -1), Vector2(x, -6)]), face)
		draw_colored_polygon(PackedVector2Array([Vector2(-7, 2), Vector2(-3, 4), Vector2(0, 2.5), Vector2(3, 4), Vector2(7, 2), Vector2(4, 7), Vector2(-4, 7)]), face)
	else:
		draw_set_transform(middle, way.angle() - PI / 2, Vector2(0.72, 1.15))
		draw_circle(Vector2.ZERO, 11.0, color.darkened(0.45 * (1.0 - lit)), true, -1.0, true)
		draw_circle(Vector2(0, -1), 6.0, color.lightened(0.55 * lit), true, -1.0, true)
		draw_circle(Vector2(-3.5, -4), 2.2, Color(1, 1, 1, 0.85), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _web(corner: Vector2, side: float) -> void:
	var thread := Color(0.92, 0.94, 1.0, 0.42)
	var ways: Array[Vector2] = []
	for i in 6:
		ways.append(Vector2(side, 1) * Vector2.from_angle(PI / 2 * i / 5.0) * [1.0, 0.84, 0.95, 0.80, 0.92, 1.0][i])
		draw_line(corner, corner + ways[i] * 190.0, thread, 2.0, true)
	for ring: float in [44.0, 78.0, 112.0, 146.0, 176.0]:
		for i in 5:
			var from := corner + ways[i] * ring
			var to := corner + ways[i + 1] * ring
			var bend := (from + to) / 2.0 + (corner - (from + to) / 2.0) * 0.14
			var last := from
			for step in range(1, 9):
				var t := step / 8.0
				var next := from.lerp(bend, t).lerp(bend.lerp(to, t), t)
				draw_line(last, next, thread, 1.8, true)
				last = next
	if side < 0.0:  # with a little spider
		var at := corner + Vector2(-122, 158 + 7.0 * sin(_time * 0.9))
		draw_line(corner + ways[2] * 112.0, at, thread, 1.8, true)
		for leg in 8:
			var out := Vector2.from_angle((-0.75 + (leg % 4) * 0.5) + (PI if leg > 3 else 0.0))
			draw_polyline(PackedVector2Array([at, at + out * 13 + Vector2(0, -6), at + out * 21 + Vector2(0, 4)]), Color("0d0b10"), 2.4, true)
		draw_circle(at + Vector2(0, 3), 9.5, Color("17131c"), true, -1.0, true)
		draw_circle(at + Vector2(0, -7), 6.0, Color("17131c"), true, -1.0, true)
		for x: float in [-2.4, 2.4]:
			draw_circle(at + Vector2(x, -8), 1.6, Color("ff5a3a"), true, -1.0, true)


# --- Building blocks, in inches ---

static func _paint(color: Color, rough := 0.7, shine := 0.0) -> StandardMaterial3D:
	var key := [color, rough, shine, Stage.flat]
	if not _materials.has(key):
		var made := StandardMaterial3D.new()
		made.albedo_color = color
		made.vertex_color_use_as_albedo = true
		made.vertex_color_is_srgb = true
		made.roughness = rough
		if shine > 0.0:
			made.emission_enabled = true
			made.emission = color
			made.emission_energy_multiplier = shine
		if Stage.flat:
			made.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materials[key] = made
	return _materials[key]


func _add(to: Node3D, mesh: Mesh, at: Vector3, material: Material, turn := Vector3.ZERO, stretch := Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.rotation = turn
	part.scale = stretch
	part.material_override = material
	to.add_child(part)
	return part


func _ball(to: Node3D, at: Vector3, radius: float, color: Color, stretch := Vector3.ONE, rough := 0.6, shine := 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	_add(to, mesh, at, _paint(color, rough, shine), Vector3.ZERO, stretch)


func _box(to: Node3D, at: Vector3, size_in: Vector3, color: Color, turn := Vector3.ZERO, shine := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size_in
	_add(to, mesh, at, _paint(color, 0.7, shine), turn)


## Spins a side view (radius, height), from the bottom up, into a solid. `lobes`
## ripples it, like a pumpkin's ribs or a tree's branches.
func _spin(to: Node3D, at: Vector3, side: Array, color: Color, lobes := 0, depth := 0.0, colors: Array = [], turn := Vector3.ZERO) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var around := maxi(28, lobes * 6)
	for i in side.size():
		for j in around + 1:
			var angle := TAU * j / around
			var ripple := 1.0 - depth * (0.5 - 0.5 * cos(angle * lobes)) if lobes > 0 else 1.0
			tool.set_smooth_group(0)
			tool.set_color(colors[i] if i < colors.size() else Color.WHITE)
			tool.add_vertex(Vector3(cos(angle) * side[i].x * ripple, side[i].y, sin(angle) * side[i].x * ripple))
	for i in side.size() - 1:
		for j in around:
			var a := i * (around + 1) + j
			for corner: int in [a, a + 1, a + around + 1, a + 1, a + around + 2, a + around + 1]:
				tool.add_index(corner)
	tool.generate_normals()
	return _add(to, tool.commit(), at, _paint(color), turn)


## A rod along a path. With two colours it's striped like a candy cane.
func _rod(to: Node3D, path: Array, radius: float, color: Color, stripe := Color.TRANSPARENT, thin_to := 1.0) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long := 0.0
	var around := 14
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.BACK if absf(along.z) < 0.9 else Vector3.UP).normalized()
		var up := side.cross(along)
		if i > 0:
			long += path[i].distance_to(path[i - 1])
		for j in around + 1:
			var angle := TAU * j / around
			tool.set_smooth_group(0)
			tool.set_color(stripe if stripe.a > 0.0 and fposmod(angle / TAU + long * 4.5, 1.0) < 0.45 else color)
			tool.add_vertex(path[i] + (side * cos(angle) + up * sin(angle)) * radius * lerpf(1.0, thin_to, i / float(path.size() - 1)))
	for i in path.size() - 1:
		for j in around:
			var a := i * (around + 1) + j
			for corner: int in [a, a + around + 1, a + 1, a + 1, a + around + 1, a + around + 2]:
				tool.add_index(corner)
	tool.generate_normals()
	var paint := _paint(Color.WHITE, 0.35).duplicate()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add(to, tool.commit(), Vector3.ZERO, paint)
	for end: int in [0, path.size() - 1]:
		_ball(to, path[end], radius * (1.0 if end == 0 else thin_to), color)


## A cut-out shape with some thickness, facing the front.
func _cutout(to: Node3D, outline: Array, at: Vector3, thick: float, color: Color, shine := 0.0, turn := Vector3.ZERO) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat := PackedVector2Array(outline)
	var order := Geometry2D.triangulate_polygon(flat)
	for z: float in [thick / 2.0, -thick / 2.0]:
		for corner in order:
			tool.set_normal(Vector3(0, 0, signf(z)))
			tool.set_color(Color.WHITE)
			tool.add_vertex(Vector3(flat[corner].x, flat[corner].y, z))
	for i in flat.size():
		var a := flat[i]
		var b := flat[(i + 1) % flat.size()]
		var out := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		for corner: Vector3 in [Vector3(a.x, a.y, thick / 2), Vector3(b.x, b.y, thick / 2), Vector3(b.x, b.y, -thick / 2), Vector3(a.x, a.y, thick / 2), Vector3(b.x, b.y, -thick / 2), Vector3(a.x, a.y, -thick / 2)]:
			tool.set_normal(out)
			tool.set_color(Color.WHITE)
			tool.add_vertex(corner)
	var paint := _paint(color, 0.7, shine).duplicate()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add(to, tool.commit(), at, paint, turn)


func _light(to: Node3D, at: Vector3, radius: float, color: Color) -> void:
	var mark := Marker3D.new()
	mark.position = at
	mark.set_meta("radius", radius)
	mark.set_meta("color", color)
	to.add_child(mark)


func _group(to: Node3D, at: Vector3, big := 1.0, turn := 0.0) -> Node3D:
	var made := Node3D.new()
	made.position = at
	made.scale = Vector3.ONE * big
	made.rotation.y = turn
	to.add_child(made)
	return made


## A round, slightly lumpy patch of ground.
func _ground(to: Node3D, radius: float, color: Color) -> void:
	_spin(to, Vector3.ZERO, [Vector2(0.0, -0.10), Vector2(radius * 0.96, -0.10), Vector2(radius, -0.04), Vector2(radius * 0.97, 0.02), Vector2(radius * 0.85, 0.05), Vector2(radius * 0.4, 0.07), Vector2(0.0, 0.08)], color, 9, 0.07)


# --- Christmas ---

const SNOW := Color("f4f8fc")

func _village(to: Node3D) -> void:
	_ground(to, 1.16, SNOW)
	for mound: Array in [[Vector3(-0.72, 0.02, -0.52), 0.34], [Vector3(0.62, 0.02, -0.62), 0.40], [Vector3(0.0, 0.0, -0.80), 0.30]]:
		_ball(to, mound[0], mound[1], SNOW, Vector3(1.2, 0.5, 0.9), 0.8)
	_tree(_group(to, Vector3(-0.30, 0.06, -0.24)))
	_frosty(_group(to, Vector3(0.52, 0.06, 0.02), 0.74, -0.2))
	_gift(_group(to, Vector3(-0.62, 0.06, 0.40), 0.62, 0.4), Color("c62a2a"), Color("ffd166"))
	_gift(_group(to, Vector3(-0.18, 0.06, 0.52), 0.48, -0.3), Color("2563b0"), Color("f4f8fc"))
	_gift(_group(to, Vector3(-0.86, 0.06, 0.10), 0.44, 0.1), Color("7b3fb0"), Color("8fe3a8"))
	# a lamp post
	_rod(to, [Vector3(0.18, 0.05, 0.52), Vector3(0.18, 0.62, 0.52)], 0.025, Color("23282e"))
	_box(to, Vector3(0.18, 0.70, 0.52), Vector3(0.12, 0.15, 0.12), Color("ffdf8a"), Vector3.ZERO, 0.8)
	_spin(to, Vector3(0.18, 0.77, 0.52), [Vector2(0.12, 0.0), Vector2(0.0, 0.10)], Color("23282e"))
	_light(to, Vector3(0.18, 0.70, 0.58), 74, Color("ffc85a"))


func _tree(to: Node3D) -> void:
	_rod(to, [Vector3(0, 0, 0), Vector3(0, 0.25, 0)], 0.09, Color("6b4226"))
	for tier: Array in [[0.16, 0.60, 0.62], [0.50, 0.49, 0.54], [0.82, 0.37, 0.46], [1.10, 0.24, 0.38]]:
		var y: float = tier[0]
		var wide: float = tier[1]
		var tall: float = tier[2]
		var green := Color("1f7a42").lightened(y * 0.10)
		_spin(to, Vector3(0, y, 0), [Vector2(0.02, 0.09), Vector2(wide, 0.0), Vector2(wide * 0.96, 0.05), Vector2(wide * 0.62, tall * 0.36), Vector2(wide * 0.28, tall * 0.72), Vector2(0.0, tall)], Color.WHITE, 11, 0.20, [green.darkened(0.5), SNOW, green.lightened(0.15), green, green.darkened(0.12), green.darkened(0.2)], Vector3(0, y * 3.0, 0))
		var count := roundi(wide * 15)
		for i in count:
			var angle := TAU * (i + y * 2.0) / count
			if sin(angle) < -0.35:
				continue  # round the back
			var spot := Vector3(cos(angle) * wide * 0.80, y + tall * 0.20, sin(angle) * wide * 0.80)
			var color: Color = BULBS.christmas[(i + int(y * 10)) % 5]
			_ball(to, spot, 0.048, color, Vector3.ONE, 0.2, 0.25)
			if i % 2 == 0:
				_light(to, spot, 22, color.lightened(0.3))
	var star: Array = []
	for i in 10:
		star.append(Vector2.from_angle(PI / 2 + TAU * i / 10.0) * (0.17 if i % 2 == 0 else 0.075))
	_cutout(to, star, Vector3(0, 1.58, 0), 0.06, Color("ffd23f"), 0.5)
	_light(to, Vector3(0, 1.58, 0.05), 60, Color("ffe08a"))


func _snowman(to: Node3D) -> void:
	_ground(to, 0.56, SNOW)
	_frosty(_group(to, Vector3(0, 0.05, -0.02), 0.95))


func _frosty(to: Node3D) -> void:
	_ball(to, Vector3(0, 0.27, 0), 0.32, SNOW, Vector3(1, 0.92, 1), 0.85)
	_ball(to, Vector3(0, 0.68, 0), 0.235, SNOW, Vector3.ONE, 0.85)
	_ball(to, Vector3(0, 1.00, 0), 0.18, SNOW, Vector3.ONE, 0.85)
	var coal := Color("1e2024")
	for spot: Vector3 in [Vector3(-0.065, 1.05, 0.155), Vector3(0.065, 1.05, 0.155), Vector3(0, 0.76, 0.225), Vector3(0, 0.65, 0.235), Vector3(0, 0.54, 0.205)]:
		_ball(to, spot, 0.024, coal, Vector3.ONE, 0.3)
	for i in 5:
		var x := (i - 2) * 0.036
		_ball(to, Vector3(x, 0.925 + x * x * 7.0, 0.168), 0.011, coal)
	_spin(to, Vector3(0, 0.995, 0.16), [Vector2(0.034, 0.0), Vector2(0.026, 0.08), Vector2(0.0, 0.22)], Color("f07a1c"), 0, 0.0, [], Vector3(PI / 2, 0, 0))
	var red := Color("c8322a")
	_spin(to, Vector3(0, 0.80, 0), [Vector2(0.15, 0.0), Vector2(0.215, 0.03), Vector2(0.215, 0.075), Vector2(0.14, 0.11)], red, 18, 0.06)
	_box(to, Vector3(0.11, 0.69, 0.22), Vector3(0.09, 0.26, 0.04), red, Vector3(-0.1, 0, 0.18))
	for y: float in [0.60, 0.66]:
		_box(to, Vector3(0.125, y, 0.232), Vector3(0.094, 0.025, 0.042), SNOW, Vector3(-0.1, 0, 0.18))
	_spin(to, Vector3(0, 1.13, 0), [Vector2(0.0, 0.0), Vector2(0.24, 0.0), Vector2(0.24, 0.03), Vector2(0.15, 0.035), Vector2(0.155, 0.28), Vector2(0.14, 0.295), Vector2(0.0, 0.30)], Color("2a2d36"))
	_spin(to, Vector3(0, 1.165, 0), [Vector2(0.158, 0.0), Vector2(0.160, 0.06)], red)
	for side: float in [-1.0, 1.0]:
		var hand := Vector3(side * 0.50, 0.86, 0.06)
		_rod(to, [Vector3(side * 0.20, 0.70, 0.02), hand], 0.018, Color("6b4226"))
		for turn: float in [-0.5, 0.5]:
			_rod(to, [hand.lerp(Vector3(side * 0.2, 0.7, 0.02), 0.2), hand + Vector3(side * 0.06, 0.05 + turn * 0.14, 0)], 0.012, Color("6b4226"))


func _presents(to: Node3D) -> void:
	_gift(_group(to, Vector3(-0.20, 0, -0.10), 1.0, 0.25), Color("c62a2a"), Color("ffd166"))
	_gift(_group(to, Vector3(0.32, 0, 0.0), 0.72, -0.3), Color("1f8a55"), Color("f4f8fc"))
	_gift(_group(to, Vector3(0.02, 0, 0.36), 0.56, 0.1), Color("2563b0"), Color("ffb3d1"))


func _gift(to: Node3D, paper: Color, ribbon: Color) -> void:
	_box(to, Vector3(0, 0.21, 0), Vector3(0.50, 0.42, 0.50), paper)
	_box(to, Vector3(0, 0.42, 0), Vector3(0.55, 0.10, 0.55), paper.lightened(0.12))
	for i in 9:  # dotted paper
		_ball(to, Vector3((i % 3 - 1) * 0.16 + 0.05 * (i / 3 % 2), 0.08 + (i / 3) * 0.12, 0.25), 0.018, paper.lightened(0.5), Vector3(1, 1, 0.3))
	_box(to, Vector3(0, 0.235, 0), Vector3(0.09, 0.475, 0.565), ribbon)
	_box(to, Vector3(0, 0.235, 0), Vector3(0.565, 0.475, 0.09), ribbon)
	for side: float in [-1.0, 1.0]:
		var loop: Array = []
		for i in 13:
			var t := TAU * i / 12.0
			loop.append(Vector3(side * (0.10 - 0.10 * cos(t)), 0.50 + 0.075 * sin(t) + 0.05 * (1.0 - cos(t)) * 0.5, 0))
		_rod(to, loop, 0.028, ribbon)
	_ball(to, Vector3(0, 0.50, 0), 0.045, ribbon)


func _canes(to: Node3D) -> void:
	for side: float in [-1.0, 1.0]:
		var path: Array = []
		for i in 13:
			path.append(Vector3(0, i / 12.0 * 0.72, 0))
		for i in range(1, 13):
			var t := PI * i / 12.0
			path.append(Vector3(side * 0.15 * (1.0 - cos(t)), 0.72 + 0.15 * sin(t), 0))
		path.append(Vector3(side * 0.30, 0.64, 0))
		var turn := Basis(Vector3.BACK, side * 0.42)
		_rod(to, path.map(func(p: Vector3) -> Vector3: return turn * (p + Vector3(side * 0.14, 0, 0)) + Vector3(side * 0.16, -0.05, side * 0.04)), 0.058, SNOW, Color("d3262a"))
	var red := Color("c8322a")
	for side: float in [-1.0, 1.0]:  # a bow where they cross
		_ball(to, Vector3(side * 0.12, 0.30, 0.13), 0.10, red, Vector3(1.25, 0.8, 0.5))
		_box(to, Vector3(side * 0.08, 0.16, 0.12), Vector3(0.07, 0.22, 0.03), red, Vector3(0, 0, side * 0.35))
	_ball(to, Vector3(0, 0.30, 0.16), 0.05, Color("ffd166"), Vector3.ONE, 0.3)
	for side: float in [-1.0, 1.0]:
		_ball(to, Vector3(side * 0.09, 0.43, 0.12), 0.09, Color("1f7a42"), Vector3(1.5, 0.45, 0.4))
	for x: float in [-0.04, 0.03, 0.0]:
		_ball(to, Vector3(x, 0.42 + absf(x), 0.18), 0.030, Color("e0252a"), Vector3.ONE, 0.2)


## A gingerbread house with icing and a warm window.
func _house(to: Node3D) -> void:
	_ground(to, 0.80, SNOW)
	var ginger := Color("b5692c")
	var wall := [Vector2(-0.42, 0.0), Vector2(0.42, 0.0), Vector2(0.42, 0.46), Vector2(0, 0.88), Vector2(-0.42, 0.46)]
	_cutout(to, wall, Vector3(0, 0.05, 0), 0.62, ginger)
	for side: float in [-1.0, 1.0]:
		_box(to, Vector3(side * 0.255, 0.735, 0), Vector3(0.70, 0.07, 0.80), Color("8a4a1c"), Vector3(0, 0, side * -0.785))
		_box(to, Vector3(side * 0.275, 0.775, 0), Vector3(0.66, 0.05, 0.84), SNOW, Vector3(0, 0, side * -0.785))
		for i in 7:  # icing along the edge
			var t := i / 6.0
			_ball(to, Vector3(side * (0.03 + t * 0.49), 0.98 - t * 0.49, 0.42), 0.052, SNOW)
		for i in 5:  # sweets on the roof
			_ball(to, Vector3(side * (0.14 + (i % 3) * 0.14), 0.95 - (i % 3) * 0.14, -0.20 + (i / 3) * 0.36), 0.042, BULBS.christmas[(i + (2 if side > 0 else 0)) % 5], Vector3.ONE, 0.2)
		_box(to, Vector3(side * 0.25, 0.32, 0.315), Vector3(0.18, 0.18, 0.02), Color("ffcf5a"), Vector3.ZERO, 0.9)
		_box(to, Vector3(side * 0.25, 0.32, 0.328), Vector3(0.19, 0.022, 0.01), SNOW)
		_box(to, Vector3(side * 0.25, 0.32, 0.328), Vector3(0.022, 0.19, 0.01), SNOW)
		_light(to, Vector3(side * 0.25, 0.32, 0.34), 40, Color("ffb93a"))
		_rod(to, [Vector3(side * 0.42, 0.05, 0.33), Vector3(side * 0.42, 0.50, 0.33)], 0.035, SNOW, Color("d3262a"))
	_rod(to, [Vector3(0, 1.0, -0.40), Vector3(0, 1.0, 0.41)], 0.065, SNOW)
	_cutout(to, [Vector2(-0.10, 0), Vector2(0.10, 0), Vector2(0.10, 0.24), Vector2(0.06, 0.31), Vector2(0, 0.335), Vector2(-0.06, 0.31), Vector2(-0.10, 0.24)], Vector3(0, 0.05, 0.32), 0.03, Color("7a2a20"))
	_ball(to, Vector3(0.06, 0.18, 0.345), 0.016, Color("ffd166"))
	_ball(to, Vector3(0, 0.62, 0.32), 0.065, Color("e0457b"), Vector3(1, 1, 0.4), 0.3)
	_box(to, Vector3(0.24, 1.0, -0.12), Vector3(0.14, 0.28, 0.14), Color("8a4a1c"))
	_box(to, Vector3(0.24, 1.15, -0.12), Vector3(0.18, 0.05, 0.18), SNOW)


# --- Halloween ---

const PUMPKIN := Color("ee7d1a")

func _graveyard(to: Node3D) -> void:
	_ground(to, 1.16, Color("38482c"))
	for i in 26:  # tufts of grass
		var angle := i * 2.4
		var far := 1.04 * sqrt((i + 1) / 26.0)
		_spin(to, Vector3(cos(angle) * far, 0.05, sin(angle) * far * 0.95), [Vector2(0.022, 0.0), Vector2(0.0, 0.13)], Color("5c7a3a"), 0, 0.0, [], Vector3(0.2 * sin(i), 0, 0.3 * cos(i * 3.0)))
	_bare_tree(_group(to, Vector3(-0.52, 0.04, -0.36)))
	_stone(_group(to, Vector3(0.12, 0.04, -0.26), 1.0, -0.06), true)
	_stone(_group(to, Vector3(0.78, 0.04, -0.12), 0.74, 0.18), false)
	_ghost(_group(to, Vector3(0.48, 0.58, -0.42), 0.72, -0.15))
	_lantern_pumpkin(_group(to, Vector3(-0.22, 0.04, 0.44), 0.86, 0.12), 0)
	_lantern_pumpkin(_group(to, Vector3(0.42, 0.04, 0.52), 0.56, -0.2), 1)
	_lantern_pumpkin(_group(to, Vector3(-0.78, 0.04, 0.26), 0.46, 0.35), 2)


func _bare_tree(to: Node3D) -> void:
	var bark := Color("4a3a3e")
	_rod(to, [Vector3(0, -0.02, 0), Vector3(0.05, 0.30, 0), Vector3(-0.03, 0.62, 0), Vector3(0.06, 0.92, 0), Vector3(0.02, 1.16, 0)], 0.105, bark, Color.TRANSPARENT, 0.42)
	for branch: Array in [
		[Vector3(-0.02, 0.56, 0), Vector3(-0.24, 0.80, 0.04), Vector3(-0.30, 1.04, 0.04), Vector3(-0.46, 1.18, 0.04)],
		[Vector3(-0.26, 0.86, 0.04), Vector3(-0.44, 0.88, 0.06), Vector3(-0.56, 0.98, 0.06)],
		[Vector3(0.03, 0.80, 0), Vector3(0.26, 0.98, 0.03), Vector3(0.30, 1.20, 0.03), Vector3(0.46, 1.34, 0.03)],
		[Vector3(0.28, 1.04, 0.03), Vector3(0.46, 1.04, 0.05), Vector3(0.58, 1.12, 0.05)],
		[Vector3(0.03, 1.12, 0), Vector3(-0.08, 1.32, 0), Vector3(-0.04, 1.52, 0)],
		[Vector3(0.02, 1.14, 0), Vector3(0.14, 1.34, 0), Vector3(0.12, 1.50, 0)],
	]:
		_rod(to, branch, 0.045, bark, Color.TRANSPARENT, 0.3)
	for side: float in [-1.0, 1.0]:
		_rod(to, [Vector3(side * 0.03, 0.08, 0.05), Vector3(side * 0.20, 0.0, 0.12)], 0.06, bark, Color.TRANSPARENT, 0.4)
	# an owl keeping watch
	var owl := _group(to, Vector3(-0.30, 1.12, 0.08), 0.9)
	_ball(owl, Vector3(0, 0.08, 0), 0.095, Color("7a5a48"), Vector3(1, 1.25, 0.9))
	for side: float in [-1.0, 1.0]:
		_ball(owl, Vector3(side * 0.042, 0.13, 0.08), 0.038, Color("ffd23f"), Vector3(1, 1, 0.5), 0.3, 0.7)
		_ball(owl, Vector3(side * 0.042, 0.13, 0.10), 0.017, Color("15110f"))
		_spin(owl, Vector3(side * 0.06, 0.18, 0.02), [Vector2(0.028, 0.0), Vector2(0.0, 0.07)], Color("5a4034"))
	_ball(owl, Vector3(0, 0.10, 0.10), 0.014, Color("f07a1c"), Vector3(1, 1.6, 1))


func _stone(to: Node3D, cross: bool) -> void:
	var grey := Color("8d939c")
	var outline: Array = [Vector2(-0.22, 0), Vector2(0.22, 0), Vector2(0.22, 0.42)]
	for i in range(1, 12):
		outline.append(Vector2(0, 0.42) + Vector2.from_angle(PI * i / 12.0) * 0.22)
	outline.append(Vector2(-0.22, 0.42))
	_cutout(to, outline, Vector3.ZERO, 0.14, grey)
	_box(to, Vector3(0, 0.03, 0), Vector3(0.56, 0.09, 0.26), grey.darkened(0.15))
	var cut := Color("4c515a")
	if cross:
		_box(to, Vector3(0, 0.42, 0.072), Vector3(0.045, 0.24, 0.01), cut)
		_box(to, Vector3(0, 0.46, 0.072), Vector3(0.16, 0.045, 0.01), cut)
	else:
		for y: float in [0.48, 0.38, 0.28]:
			_box(to, Vector3(0, y, 0.072), Vector3(0.24 - (0.48 - y) * 0.5, 0.032, 0.01), cut)
	for spot: Vector3 in [Vector3(-0.16, 0.12, 0.07), Vector3(-0.10, 0.09, 0.07), Vector3(0.17, 0.10, 0.07)]:  # moss
		_ball(to, spot, 0.055, Color("5c7a3a"), Vector3(1, 0.8, 0.4))


func _ghost(to: Node3D) -> void:
	var sheet := Color("f0f2fa")
	_spin(to, Vector3.ZERO, [Vector2(0.38, -0.04), Vector2(0.34, 0.10), Vector2(0.28, 0.32), Vector2(0.26, 0.52), Vector2(0.235, 0.66), Vector2(0.16, 0.77), Vector2(0.0, 0.82)], sheet, 7, 0.16)
	for side: float in [-1.0, 1.0]:
		_rod(to, [Vector3(side * 0.20, 0.46, 0.06), Vector3(side * 0.36, 0.50, 0.14), Vector3(side * 0.42, 0.60, 0.16)], 0.075, sheet, Color.TRANSPARENT, 0.6)
		_ball(to, Vector3(side * 0.085, 0.60, 0.215), 0.042, Color("20202a"), Vector3(1, 1.4, 0.6), 0.3)
		_ball(to, Vector3(side * 0.15, 0.51, 0.215), 0.032, Color("f5a8b8"), Vector3(1.2, 0.7, 0.4))
	_ball(to, Vector3(0, 0.49, 0.245), 0.036, Color("20202a"), Vector3(1, 1.25, 0.5), 0.3)
	_light(to, Vector3(0, 0.45, 0.3), 60, Color(0.75, 0.82, 1.0, 1.0))


func _pumpkins(to: Node3D) -> void:
	_lantern_pumpkin(_group(to, Vector3(-0.20, 0, -0.08), 1.05, 0.12), 0)
	_lantern_pumpkin(_group(to, Vector3(0.42, 0, 0.14), 0.66, -0.25), 1)
	_lantern_pumpkin(_group(to, Vector3(-0.02, 0, 0.42), 0.46, 0.05), 2)


## A carved pumpkin. `face` picks one of three grins.
func _lantern_pumpkin(to: Node3D, face: int) -> void:
	var side: Array = []
	for i in 15:
		var angle := -PI / 2 + PI * i / 14.0
		side.append(Vector2(cos(angle) * 0.42 * (1.0 + 0.06 * cos(angle)), 0.32 + sin(angle) * 0.32 - 0.05 * pow(maxf(0.0, sin(angle)), 6.0)))
	_spin(to, Vector3.ZERO, side, PUMPKIN, 11, 0.13, [], Vector3(0, PI / 22, 0))
	_rod(to, [Vector3(0, 0.56, 0), Vector3(0.01, 0.68, 0), Vector3(0.07, 0.77, 0.02)], 0.055, Color("5d7a34"), Color.TRANSPARENT, 0.7)
	var fire := Color("ffd54a")
	var shapes: Array = []
	for x: float in [-1.0, 1.0]:
		match face:
			0: shapes.append([Vector2(x * 0.07, 0.36), Vector2(x * 0.24, 0.36), Vector2(x * 0.18, 0.49)])
			1: shapes.append([Vector2(x * 0.14 - 0.06, 0.37), Vector2(x * 0.14, 0.32), Vector2(x * 0.14 + 0.06, 0.37), Vector2(x * 0.14 + 0.055, 0.45), Vector2(x * 0.14, 0.48), Vector2(x * 0.14 - 0.055, 0.45)])
			2: shapes.append([Vector2(x * 0.05, 0.36), Vector2(x * 0.22, 0.34), Vector2(x * 0.26, 0.48)])
	shapes.append([Vector2(-0.035, 0.27), Vector2(0.035, 0.27), Vector2(0, 0.33)])
	if face == 1:
		shapes.append([Vector2(-0.08, 0.14), Vector2(0, 0.10), Vector2(0.08, 0.14), Vector2(0.08, 0.21), Vector2(0, 0.24), Vector2(-0.08, 0.21)])
	else:
		shapes.append([Vector2(-0.27, 0.25), Vector2(-0.20, 0.13), Vector2(-0.09, 0.08), Vector2(-0.07, 0.125), Vector2(-0.01, 0.125), Vector2(0.01, 0.075), Vector2(0.10, 0.08), Vector2(0.20, 0.13), Vector2(0.27, 0.25), Vector2(0.17, 0.19), Vector2(0.10, 0.175), Vector2(0.08, 0.215), Vector2(0.02, 0.215), Vector2(0.0, 0.17), Vector2(-0.10, 0.175), Vector2(-0.17, 0.19)])
	for shape: Array in shapes:
		_carve(to, shape, Color("7a3208"), 0.424, 1.16)
		_carve(to, shape, fire, 0.436, 1.0)
	_light(to, Vector3(0, 0.30, 0.45), 74 * to.scale.x, Color("ff9a2a"))


## Lays a flat shape onto the front of a pumpkin.
func _carve(to: Node3D, shape: Array, color: Color, far: float, grow: float) -> void:
	var middle := Vector2.ZERO
	for p: Vector2 in shape:
		middle += p / shape.size()
	var flat := PackedVector2Array(shape.map(func(p: Vector2) -> Vector2: return middle + (p - middle) * grow))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner in Geometry2D.triangulate_polygon(flat):
		var p := flat[corner]
		var level := (p.y - 0.32) / 0.34
		var round := far * sqrt(maxf(0.05, 1.0 - level * level))
		tool.set_color(Color.WHITE)
		tool.set_normal(Vector3.BACK)
		tool.add_vertex(Vector3(p.x, p.y, sqrt(maxf(0.0, round * round - p.x * p.x)) + 0.005))
	var paint := _paint(color, 0.9, 0.9 if color.v > 0.8 else 0.0).duplicate()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add(to, tool.commit(), Vector3.ZERO, paint)


func _cauldron(to: Node3D) -> void:
	var iron := Color("34363f")
	for x: float in [-0.30, -0.10, 0.10, 0.30]:  # logs and embers
		_rod(to, [Vector3(x, 0.03, 0.30 - absf(x) * 0.3), Vector3(x * 0.3, 0.09, -0.1)], 0.055, Color("5a3a24"))
		_spin(to, Vector3(x * 0.9, 0.02, 0.26 - absf(x) * 0.2), [Vector2(0.06, 0.0), Vector2(0.075, 0.07), Vector2(0.0, 0.26)], Color("ff8a1f"))
	_light(to, Vector3(0, 0.10, 0.34), 74, Color("ff8a1f"))
	_spin(to, Vector3(0, 0.12, 0), [Vector2(0.0, 0.0), Vector2(0.26, 0.03), Vector2(0.42, 0.18), Vector2(0.46, 0.34), Vector2(0.40, 0.50), Vector2(0.37, 0.55), Vector2(0.45, 0.59), Vector2(0.45, 0.64), Vector2(0.37, 0.64), Vector2(0.36, 0.58)], iron)
	var brew := Color("6fe03a")
	_spin(to, Vector3(0, 0.70, 0), [Vector2(0.37, 0.0), Vector2(0.0, 0.03)], brew).material_override = _paint(brew, 0.3, 0.5)
	for bubble: Array in [[Vector3(-0.17, 0.75, 0.06), 0.095], [Vector3(0.12, 0.76, 0.12), 0.075], [Vector3(0.06, 0.78, -0.12), 0.11], [Vector3(-0.06, 0.74, 0.20), 0.055], [Vector3(0.24, 0.74, -0.02), 0.06], [Vector3(0.02, 0.98, 0.0), 0.045], [Vector3(-0.12, 1.10, 0.0), 0.032]]:
		_ball(to, bubble[0], bubble[1], brew.lightened(0.15), Vector3.ONE, 0.15, 0.35)
	for side: float in [-1.0, 1.0]:
		var ring: Array = []
		for i in 13:
			ring.append(Vector3(side * 0.50, 0.42, 0.02) + Vector3(side * 0.02, cos(TAU * i / 12.0) * 0.08, sin(TAU * i / 12.0) * 0.08))
		_rod(to, ring, 0.018, iron.lightened(0.3))
	_rod(to, [Vector3(0.10, 0.72, -0.08), Vector3(0.38, 1.10, -0.16)], 0.028, Color("8a5a30"))
	_light(to, Vector3(0, 0.80, 0.0), 84, Color("7be04a"))


func _hat(to: Node3D) -> void:
	var cloth := Color("4a2f78")
	_spin(to, Vector3.ZERO, [Vector2(0.0, 0.0), Vector2(0.60, 0.0), Vector2(0.62, 0.02), Vector2(0.58, 0.045), Vector2(0.32, 0.06)], cloth, 6, 0.06)
	var cone := []
	for i in 9:  # crumpled towards the tip
		var t := i / 8.0
		cone.append(Vector3(0.24 * t * t, 0.04 + t * 0.84 - 0.10 * t * t, 0))
	_rod(to, cone, 0.32, cloth, Color.TRANSPARENT, 0.10)
	_spin(to, Vector3(0.0, 0.06, 0), [Vector2(0.335, 0.0), Vector2(0.325, 0.13)], Color("f28a1c"))
	_box(to, Vector3(0, 0.125, 0.335), Vector3(0.17, 0.15, 0.03), Color("ffd23f"))
	_box(to, Vector3(0, 0.125, 0.350), Vector3(0.10, 0.08, 0.02), cloth.darkened(0.4))
	for star: Vector3 in [Vector3(-0.12, 0.36, 0.265), Vector3(0.14, 0.42, 0.225), Vector3(0.02, 0.56, 0.18)]:
		var points: Array = []
		for i in 10:
			points.append(Vector2.from_angle(PI / 2 + TAU * i / 10.0) * (0.055 if i % 2 == 0 else 0.024))
		_cutout(to, points, star, 0.015, Color("ffd23f"), 0.3, Vector3(-0.3, 0, 0))


func _candy(to: Node3D) -> void:
	for corn: Array in [[Vector3(-0.22, 0.02, 0.0), 0.30, 1.0], [Vector3(0.20, 0.02, -0.08), -0.25, 0.92], [Vector3(0.04, 0.02, 0.30), 0.9, 0.84]]:
		var piece := _group(to, corn[0], corn[2])
		piece.rotation.z = corn[1]
		var side := [Vector2(0.0, 0.0), Vector2(0.15, 0.01), Vector2(0.19, 0.06), Vector2(0.17, 0.17), Vector2(0.168, 0.171), Vector2(0.125, 0.33), Vector2(0.124, 0.331), Vector2(0.06, 0.46), Vector2(0.0, 0.50)]
		var yellow := Color("ffce2e")
		var orange := Color("ff7f1a")
		_spin(piece, Vector3.ZERO, side, Color.WHITE, 0, 0.0, [yellow, yellow, yellow, yellow, orange, orange, SNOW, SNOW, SNOW]).scale = Vector3(1, 1, 0.6)
	for sweet: Array in [[Vector3(0.44, 0.09, 0.26), Color("8a3fd0")], [Vector3(-0.42, 0.09, 0.32), Color("4fae3a")]]:  # wrapped sweets
		_ball(to, sweet[0], 0.10, sweet[1], Vector3.ONE, 0.25)
		for side: float in [-1.0, 1.0]:
			_spin(to, sweet[0] + Vector3(side * 0.085, 0, 0), [Vector2(0.015, 0.0), Vector2(0.09, 0.11)], sweet[1].lightened(0.3), 8, 0.25, [], Vector3(0, 0, side * -PI / 2)).material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
