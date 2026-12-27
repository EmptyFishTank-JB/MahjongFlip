extends SceneTree
## Paints assets/table/mat_*.png. Run without --headless, then --import:
##   godot_console --path . --script res://tools/bake_fabrics.gd

const Looks := preload("res://scripts/looks.gd")


func _init() -> void:
	await process_frame
	var kind := 0
	for fabric: String in Looks.FABRICS.values():
		if fabric == "" or fabric in Looks.PICTURE_MATS:  # those come from painted/bake_mats.gd
			continue
		var view := SubViewport.new()
		view.size = Vector2i(512, 512)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var area := ColorRect.new()
		area.size = view.size
		var paint := ShaderMaterial.new()
		paint.shader = load("res://tools/fabric.gdshader")
		paint.set_shader_parameter("kind", kind)
		area.material = paint
		view.add_child(area)
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var picture := view.get_texture().get_image()
		picture.convert(Image.FORMAT_L8)
		print(fabric, " ", error_string(picture.save_png("res://assets/table/mat_%s.png" % fabric)))
		view.queue_free()
		kind += 1
	quit()
