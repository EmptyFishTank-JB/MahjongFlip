extends SceneTree
## Makes the printed felt mats, each upright and for a mat lying sideways. Run without
## --headless, then --import:
##   godot_console --path . --script res://tools/bake_prints.gd

const SIZE := Vector2(200, 246.3)
const PIXELS := Vector2i(1728, 2128)  # the mat with its edge, 100 to the inch
const Looks := preload("res://scripts/looks.gd")
const MATS := {"casino": preload("res://tools/printed_mat.gd")}


func _init() -> void:
	await process_frame
	for title: String in MATS:
		for wide: bool in [false, true]:
			var size := Vector2(SIZE.y, SIZE.x) if wide else SIZE
			var pixels := Vector2i(PIXELS.y, PIXELS.x) if wide else PIXELS
			var ink := SubViewport.new()
			ink.size = pixels * 2
			ink.transparent_bg = true
			ink.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(ink)
			var art: Node2D = MATS[title].new()
			art.room = size
			art.scale = Vector2(pixels * 2) / size
			ink.add_child(art)
			var view := SubViewport.new()
			view.size = pixels
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			var felt := ColorRect.new()
			felt.size = pixels
			felt.material = ShaderMaterial.new()
			felt.material.shader = load("res://tools/felt_print.gdshader")
			felt.material.set_shader_parameter("art", ink.get_texture())
			felt.material.set_shader_parameter("cloth", Looks.PICTURE_MATS[title])
			felt.material.set_shader_parameter("size", size)
			view.add_child(felt)
			for frame in 5:
				await process_frame
			await RenderingServer.frame_post_draw
			var image := view.get_texture().get_image()
			image.convert(Image.FORMAT_RGB8)
			if wide:
				image.rotate_90(COUNTERCLOCKWISE)  # as it lies on the mat before that is turned
			print(title, " ", error_string(image.save_png("res://assets/table/mat_%s%s.png" % [title, "_wide" if wide else ""])))
			ink.queue_free()
			view.queue_free()
	quit()
