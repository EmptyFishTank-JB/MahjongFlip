extends SceneTree
## Paints assets/table/*.png. Run without --headless, then --import:
##   godot_console --path . --script res://tools/bake_table.gd -- C:/path/to/YujiBoku.ttf
## The font is only needed for the Chinese name on the menu.

const NAME := "麻將翻牌"


func _init() -> void:
	await process_frame
	for job: Array in [["wood", 0, 1024], ["felt", 1, 512], ["tray", 2, 192]]:
		var area := ColorRect.new()
		var paint := ShaderMaterial.new()
		paint.shader = load("res://tools/table.gdshader")
		paint.set_shader_parameter("kind", job[1])
		area.material = paint
		await save(area, Vector2i(job[2], job[2]), job[0])
	var path: String = OS.get_cmdline_user_args()[0]
	var font := FontFile.new()
	font.load_dynamic_font(path)
	var label := Label.new()
	label.text = NAME
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 190)
	label.add_theme_color_override("font_color", Color("f0c868"))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	label.add_theme_constant_override("shadow_offset_x", 5)
	label.add_theme_constant_override("shadow_offset_y", 7)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	await save(label, Vector2i(840, 240), "name")
	quit()


func save(what: Control, size: Vector2i, name: String) -> void:
	var view := SubViewport.new()
	view.size = size
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	what.size = size
	view.add_child(what)
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	print("baked ", name, ": ", error_string(view.get_texture().get_image().save_png("res://assets/table/%s.png" % name)))
	view.queue_free()
