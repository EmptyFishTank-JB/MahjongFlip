extends SceneTree
## Paints pictures and saves them. Shared by everything drawn with wet_paint.gd.

## `made` is a list of [art node, position, scale vector]; returns the finished picture.
func paint(made: Array, size: Vector2, pixels: Vector2i, ground: Texture2D, wet := 1.0, over: Node2D = null, cell := Vector2.ZERO, corners := true, keep := Vector4(-1e4, -1e4, 1e4, 1e4)) -> Image:
	var layers := []
	for ink in 2:
		var view := SubViewport.new()
		view.size = pixels
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var zoom := Node2D.new()
		zoom.scale = Vector2(pixels) / size
		view.add_child(zoom)
		for item: Array in made:
			var art: Node2D = item[0].call()
			art.ink_layer = ink == 1
			art.position = item[1]
			art.scale = item[2]
			if item.size() > 3:  # kept inside its own frame
				var frame := Control.new()
				frame.clip_contents = true
				frame.position = item[3].position
				frame.size = item[3].size
				art.position -= frame.position
				frame.add_child(art)
				zoom.add_child(frame)
			else:
				zoom.add_child(art)
		layers.append(view)
	for f in 3: await process_frame
	var out := SubViewport.new()
	out.size = pixels
	out.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var page := ColorRect.new()
	page.size = pixels
	page.material = ShaderMaterial.new()
	page.material.shader = load(get_script().resource_path.get_base_dir() + "/wet_paint.gdshader")
	page.material.set_shader_parameter("wash", layers[0].get_texture())
	page.material.set_shader_parameter("ink", layers[1].get_texture())
	page.material.set_shader_parameter("ground", ground)
	page.material.set_shader_parameter("size", size)
	page.material.set_shader_parameter("wet", wet)
	page.material.set_shader_parameter("keep", keep)
	if cell != Vector2.ZERO:
		page.material.set_shader_parameter("cell", cell)
		page.material.set_shader_parameter("keep", Vector4(-39.6, -54, 39.6, 53))
		page.material.set_shader_parameter("corners", corners)
	out.add_child(page)
	if over:
		over.scale = Vector2(pixels) / size
		out.add_child(over)
	root.add_child(out)
	for f in 2: await process_frame
	await RenderingServer.frame_post_draw
	var image := out.get_texture().get_image()
	for view: SubViewport in layers + [out]: view.queue_free()
	image.convert(Image.FORMAT_RGB8)
	return image

func ground(size: Vector2, pixels: Vector2i, color: Color, kind: String) -> Texture2D:
	var view := SubViewport.new()
	view.size = pixels
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var cloth: Node2D = load(get_script().resource_path.get_base_dir() + "/silk_ground.gd").new()
	cloth.size = size
	cloth.color = color
	cloth.kind = kind
	cloth.scale = Vector2(pixels) / size
	view.add_child(cloth)
	for f in 2: await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	view.queue_free()
	return ImageTexture.create_from_image(image)
