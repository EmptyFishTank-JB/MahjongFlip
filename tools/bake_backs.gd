extends SceneTree
## Paints assets/backs/*.png. Run without --headless, then --import:
##   godot_console --path . --script res://tools/bake_backs.gd

const Looks := preload("res://scripts/looks.gd")
const Art := preload("res://tools/back_art.gd")
const MATERIALS := ["bone", "maple", "cherry", "marble", "bamboo", "rosewood", "aged_bone", "butterscotch", "rice_paper", "old_ivory", "lacquer", "milk_glass", "pink_milk_glass", "felt", "card_linen"]  # the painted backs are made by painted/bake_painted.gd


func _init() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()  # names after `--` bake just those
	for back: String in Looks.PICTURED + ["flecks"]:
		if back in ["Casino felt", "Tarot"] or (not only.is_empty() and back not in only):
			continue
		var art := Art.new()
		art.back = back
		var fine := 2 if back == "Playing card" else 1  # its linen threads are thin
		art.scale = Vector2.ONE * 4 * fine  # shrunk afterward, for smooth edges
		await _save(art, Vector2i(Art.SIZE * 4 * fine), Vector2i(Art.SIZE * 2 * fine), back, back == "flecks")
	if only.is_empty() or "Casino felt" in only:
		var art: Node2D = load("res://tools/casino_back.gd").new()
		art.scale = Vector2.ONE * 8
		await _save(art, Vector2i(760, 1000), Vector2i(380, 500), "Casino felt", false)
	for kind in MATERIALS.size():
		if not only.is_empty() and MATERIALS[kind] not in only:
			continue
		var fine := 2 if MATERIALS[kind] in ["old_ivory", "card_linen", "felt"] else 1  # its cracks are thin
		var area := ColorRect.new()
		area.size = Vector2(512, 512) * fine
		var paint := ShaderMaterial.new()
		paint.shader = load("res://tools/tile_material.gdshader")
		paint.set_shader_parameter("kind", kind)
		area.material = paint
		await _save(area, Vector2i(512, 512) * fine, Vector2i(256, 256) * fine, MATERIALS[kind], false)
	var ivory := Image.create(8, 8, false, Image.FORMAT_RGB8)
	ivory.fill(Color("f8f3e4"))
	ivory.save_png("res://assets/backs/ivory.png")
	quit()


func _save(what: CanvasItem, size: Vector2i, small: Vector2i, name: String, see_through: bool) -> void:
	var view := SubViewport.new()
	view.size = size
	view.transparent_bg = see_through
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	view.add_child(what)
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	picture.resize(small.x, small.y, Image.INTERPOLATE_LANCZOS)
	picture.convert(Image.FORMAT_RGBA8 if see_through else Image.FORMAT_RGB8)
	print(name, " ", error_string(picture.save_png("res://assets/backs/%s.png" % Looks.file_name(name))))
	view.queue_free()
