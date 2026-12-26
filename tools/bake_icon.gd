extends SceneTree
## Draws the app icon from the game's own tiles. Run without --headless:
##   godot_console --path . --script res://tools/bake_icon.gd -- <idea> <folder>
## Ideas: pair, square (pair with a square frame), flip, resin. Writes back.png and front.png (432, for Android's
## moving icons), plain.png (one colour), launcher.png (192) and full.png (512, for the
## Play Store). The game's own are in assets/icon, made with `square`.

const Tile := preload("res://scripts/tile_3d.gd")
const Looks := preload("res://scripts/looks.gd")
const GOLD := Color("e9b949")
const FACE := 0  # the 1 Dots


func _init() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var idea := args[0]
	Tile.set_faces("classic", false, 1)
	var framed := idea == "square"
	if framed:
		idea = "pair"
	Looks.dress(Tile, "Koi pond" if idea == "resin" else "Green", "ivory")
	var back := await _picture(_backdrop(idea, framed), false)
	var front := await _picture(_tiles(idea), true)
	back.save_png(args[1] + "/back.png")
	front.save_png(args[1] + "/front.png")
	var full := back.duplicate()
	full.convert(Image.FORMAT_RGBA8)
	full.blend_rect(front, Rect2i(0, 0, 432, 432), Vector2i.ZERO)
	full = full.get_region(Rect2i(66, 66, 300, 300))  # what phones show of the two layers
	full.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	full.save_png(args[1] + "/full.png")
	var launcher := full.duplicate()
	launcher.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	launcher.save_png(args[1] + "/launcher.png")
	var plain := front.duplicate()  # one colour, for phones that tint their icons
	for y in 432:
		for x in 432:
			var c: Color = front.get_pixel(x, y)
			plain.set_pixel(x, y, Color(1, 1, 1, c.a * clampf(c.get_luminance() * 1.15, 0.0, 1.0)))
	plain.save_png(args[1] + "/plain.png")
	print("icon ", idea)
	quit()


func _picture(what: Node, see_through: bool) -> Image:
	var view := SubViewport.new()
	view.size = Vector2i(1728, 1728)
	view.own_world_3d = true
	view.transparent_bg = see_through
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	view.add_child(what)
	for frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	image.resize(432, 432, Image.INTERPOLATE_LANCZOS)
	image.convert(Image.FORMAT_RGBA8)
	view.queue_free()
	return image


## A glowing colour with a faint ring or square frame of square spirals.
func _backdrop(idea: String, framed: bool) -> Node:
	var art := Node2D.new()
	art.scale = Vector2.ONE * 4
	var colors: Array = {"pair": [Color("b3262e"), Color("5a0c16")], "flip": [Color("1f8f6c"), Color("07372b")], "resin": [Color("c9302f"), Color("5a0c16")]}[idea]
	art.draw.connect(func() -> void:
		art.draw_rect(Rect2(0, 0, 432, 432), colors[1])
		for i in 60:
			art.draw_circle(Vector2(216, 196), 250 * (1.0 - i / 60.0), colors[1].lerp(colors[0], i / 59.0))
		if framed:
			for reach: Array in [[139.0, 52], [108.0, 24]]:
				var edge := StyleBoxFlat.new()
				edge.draw_center = false
				edge.border_color = Color(GOLD, 0.5)
				edge.set_border_width_all(3)
				edge.set_corner_radius_all(reach[1])
				edge.corner_detail = 16
				art.draw_style_box(edge, Rect2(Vector2.ONE * (216 - reach[0]), Vector2.ONE * reach[0] * 2))
			for side in 4:
				for i in 7:
					var spot := Vector2((i - 3) * 27.0, -123.5)
					var turn := side * PI / 2
					if i == 6:  # one in each corner instead
						continue
					spot.x += 13.5
					art.draw_set_transform(Vector2(216, 216) + spot.rotated(turn), turn)
					_spiral(art, i >= 3)
				art.draw_set_transform(Vector2(216, 216) + Vector2(0, -157).rotated(side * PI / 2 + PI / 4), side * PI / 2 + PI / 4)
				_spiral(art, false)
			art.draw_set_transform(Vector2.ZERO)
			return
		for i in 24:
			art.draw_set_transform(Vector2(216, 216), TAU * i / 24)
			var line := PackedVector2Array()
			for p: Vector2 in [Vector2(-14, 0), Vector2(-14, 22), Vector2(10, 22), Vector2(10, 6), Vector2(-7, 6), Vector2(-7, 15), Vector2(3, 15)]:
				line.append(p + Vector2(0, -150))
			art.draw_polyline(line, Color(GOLD, 0.5), 3.0)
		art.draw_set_transform(Vector2.ZERO)
		for radius: float in [120.0, 157.0]:
			art.draw_arc(Vector2(216, 216), radius, 0, TAU, 120, Color(GOLD, 0.5), 2.5))
	return art


func _spiral(art: Node2D, mirrored: bool) -> void:
	var line := PackedVector2Array()
	for p: Vector2 in [Vector2(-10, 10), Vector2(-10, -10), Vector2(10, -10), Vector2(10, 9), Vector2(-3, 9), Vector2(-3, -3), Vector2(3.5, -3)]:
		line.append(Vector2(-p.x if mirrored else p.x, p.y))
	art.draw_polyline(line, Color(GOLD, 0.5), 3.0)


func _tiles(idea: String) -> Node:
	var scene := Node3D.new()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position.y = 10
	camera.rotation.x = -PI / 2
	camera.size = 3.05
	scene.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-1.05, -0.5, 0)
	sun.light_energy = 0.6
	scene.add_child(sun)
	var around := WorldEnvironment.new()
	around.environment = Environment.new()
	around.environment.background_mode = Environment.BG_CLEAR_COLOR
	around.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	around.environment.ambient_light_color = Color.WHITE
	around.environment.ambient_light_energy = 0.5
	scene.add_child(around)
	var places: Array = {
		"pair": [[false, Vector3(-0.30, 0, -0.14), Vector3(-0.40, 0.24, 0), 0.92], [true, Vector3(0.27, 1.5, 0.10), Vector3(-0.40, -0.16, 0), 0.92]],
		"flip": [[true, Vector3(0.0, 1.0, 0.0), Vector3(-0.38, 0.0, -0.55), 1.2]],
		"resin": [[true, Vector3(0.30, 0, -0.14), Vector3(-0.40, -0.22, 0), 0.92], [false, Vector3(-0.27, 1.5, 0.10), Vector3(-0.40, 0.14, 0), 0.92]],
	}[idea]
	for place: Array in places:
		var tile := Tile.new()
		tile.kind = FACE
		tile.face_up = place[0]
		tile.position = place[1]
		var turn: Vector3 = place[2]
		tile.basis = Basis(Vector3.RIGHT, turn.x) * Basis(Vector3.BACK, turn.z) * Basis(Vector3.UP, turn.y)
		tile.scale = Vector3.ONE * place[3]
		scene.add_child(tile)
	return scene
