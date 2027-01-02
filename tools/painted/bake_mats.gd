extends "studio.gd"
## Paints the two picture mats, each upright and for a mat lying sideways. Run without --headless, then --import:
##   godot_console --path . --script res://tools/painted/bake_mats.gd
## Add names after `--` for just some: landscape, ladies, landscape_wide, ladies_wide.

const SIZE := Vector2(200, 246.3)
const PIXELS := Vector2i(1728, 2128)  # the mat with its edge, 100 to the inch
const Ladies := preload("silk_ladies.gd")
const Scene := preload("silk_landscape.gd")
const Extras := preload("mat_extras.gd")
const Hills := preload("mat_hills.gd")
const GOLD_MATS := {"cranes": [preload("lacquer_mat.gd"), Color("7c1722")]}
const InkMat := preload("ink_mat.gd")
const Cloud := preload("cloud_bank.gd")


func _init() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	var one := Vector2.ONE
	if only.is_empty() or "landscape" in only:
		await _bake("landscape", [
			[_scene.bind(false), Vector2.ZERO, SIZE / Vector2(190, 250)],
			[_extra.bind("writing"), Vector2.ZERO, one]], Color("dfca92"), "silk", 0.6, 0.24)
	if only.is_empty() or "ladies" in only:
		await _bake("ladies", [
			[_hills.bind(false), Vector2.ZERO, one],
			[_extra.bind("branch"), Vector2.ZERO, one], [_extra.bind("petals"), Vector2.ZERO, one],
			[_lady.bind(2), Vector2(0, 5), one * 0.5], [_lady.bind(3), Vector2(100, 3), one * 0.5],
			[_cloud.bind(215.0, 3), Vector2(100, 124), one],
			[_lady.bind(0), Vector2(0, 121), one * 0.5], [_lady.bind(1), Vector2(199, 119), Vector2(-1, 1) * 0.5],
			[_cloud.bind(215.0, 21), Vector2(100, 246), one]], Color("eee3c9"), "paper", 1.0, 0.18)
	var side := Vector2(SIZE.y, SIZE.x)
	if only.is_empty() or "landscape_wide" in only:
		await _bake("landscape_wide", [[_scene.bind(true), Vector2.ZERO, one], [_extra.bind("writing"), Vector2.ZERO, one]], Color("dfca92"), "silk", 0.6, 0.24, side)
	if only.is_empty() or "ladies_wide" in only:
		await _bake("ladies_wide", [
			[_hills.bind(true), Vector2.ZERO, one],
			[_extra.bind("branch"), Vector2(23, 0), one], [_extra.bind("petals"), Vector2(23, -20), one],
			[_lady.bind(2), Vector2(29, 3), one * 0.5], [_lady.bind(3), Vector2(130, 2), one * 0.48],
			[_cloud.bind(262.0, 3), Vector2(123, 116), one],
			[_extra.bind("garden"), Vector2(122, 172), one],
			[_lady.bind(0), Vector2(-7, 76), one * 0.5], [_lady.bind(1), Vector2(252, 74), Vector2(-1, 1) * 0.5],
			[_cloud.bind(262.0, 21), Vector2(123, 200), one]], Color("eee3c9"), "paper", 1.0, 0.18, side)
	for title: String in GOLD_MATS:
		for ending: String in ["", "_wide"]:
			if only.is_empty() or title + ending in only:
				await _gold(title + ending, GOLD_MATS[title][0], GOLD_MATS[title][1], side if ending else SIZE)
	for ending: String in ["", "_wide"]:
		if only.is_empty() or "tarot" + ending in only:
			await _ink("tarot" + ending, side if ending else SIZE)
	quit()


## Pen and ink, drawn double and shrunk.
func _ink(title: String, size: Vector2) -> void:
	var pixels := PIXELS if size == SIZE else Vector2i(PIXELS.y, PIXELS.x)
	var view := SubViewport.new()
	view.size = pixels * 2
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var art := InkMat.new()
	art.kind = 99  # no tile's
	art.room = size
	art.scale = Vector2(view.size) / size
	view.add_child(art)
	root.add_child(view)
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	view.queue_free()
	image.convert(Image.FORMAT_RGB8)
	image.resize(pixels.x, pixels.y, Image.INTERPOLATE_LANCZOS)
	_keep(title, image, size != SIZE)


func _hills(sideways: bool) -> Node2D:
	var art := Hills.new()
	art.wide_view = sideways
	return art


func _scene(sideways: bool) -> Node2D:
	var art := Scene.new()
	art.steady = true
	art.wide_view = sideways
	return art


func _extra(part: String) -> Node2D:
	var art := Extras.new()
	art.part = part
	return art


func _lady(which: int) -> Node2D:
	var art := Ladies.new()
	art.which = which
	return art


func _cloud(wide: float, salt: int) -> Node2D:
	var art := Cloud.new()
	art.wide = wide
	art.salt = salt
	art.steady = true
	art.paper = Color("eee3c9")
	return art


## `faint` is how far it fades toward the cloth, so the tiles stand out.
func _bake(title: String, made: Array, color: Color, kind: String, wet: float, faint: float, size := SIZE) -> void:
	var pixels := PIXELS if size == SIZE else Vector2i(PIXELS.y, PIXELS.x)
	var cloth := await ground(size, pixels * 2, color, kind)
	var image := await paint(made, size, pixels * 2, cloth, wet)
	var haze := Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	haze.fill(Color(color, faint))
	image.convert(Image.FORMAT_RGBA8)
	image.blend_rect(haze, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i.ZERO)
	image.convert(Image.FORMAT_RGB8)
	image.resize(pixels.x, pixels.y, Image.INTERPOLATE_LANCZOS)
	_keep(title, image, size != SIZE)


func _keep(title: String, image: Image, sideways: bool) -> void:
	if sideways:
		image.rotate_90(COUNTERCLOCKWISE)  # as it lies on the mat before that is turned
	print(title, " ", error_string(image.save_png("res://assets/table/mat_%s.png" % title)))


## Gold and lacquer colors on dark silk; `made` is a script with a `room` to fill.
func _gold(title: String, made: GDScript, color: Color, size: Vector2) -> void:
	var pixels := PIXELS if size == SIZE else Vector2i(PIXELS.y, PIXELS.x)
	var cloth := await ground(size, pixels, color, "silk")
	var views: Array[SubViewport] = []
	for layer in 2:
		var view := SubViewport.new()
		view.size = pixels * (2 - layer)
		view.transparent_bg = layer == 0
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		views.append(view)
	var art: Node2D = made.new()
	art.kind = 99  # no tile's
	art.room = size
	art.scale = Vector2(pixels * 2) / size
	views[0].add_child(art)
	var back := TextureRect.new()
	back.texture = cloth
	views[1].add_child(back)
	var clear := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	var page := ColorRect.new()
	page.size = pixels
	page.material = ShaderMaterial.new()
	page.material.shader = load("res://tools/painted/lacquer.gdshader").duplicate()
	page.material.shader.code = page.material.shader.code.replace("render_mode blend_disabled;", "")
	for setting: Array in [["art", views[0].get_texture()], ["marks", ImageTexture.create_from_image(clear)], ["size", size], ["cell", size * 3.0], ["keep", size * 3.0], ["corners", false]]:
		page.material.set_shader_parameter(setting[0], setting[1])
	views[1].add_child(page)
	for frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := views[1].get_texture().get_image()
	for view in views:
		view.queue_free()
	image.convert(Image.FORMAT_RGB8)
	_keep(title, image, size != SIZE)
