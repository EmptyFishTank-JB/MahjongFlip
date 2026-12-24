extends SceneTree
## Renders every tile face into assets/tile_faces*.png: traditional and simple art,
## each with brush and clear numbers, and classic art with its own numbers. Run after changing the art:
##   godot_console --path . --script res://tools/bake_faces.gd

const Art := preload("res://tools/tile_art.gd")
const SimpleArt := preload("res://tools/simple_art.gd")
const ClassicArt := preload("res://tools/classic_art.gd")
const CELL := Vector2i(256, 336)
const GRID := Vector2i(8, 6)
const SMOOTH := 3  # drawn this much bigger, then shrunk for smooth edges


func _init() -> void:
	await bake("res://assets/tile_faces.png", Art, false)
	await bake("res://assets/tile_faces_clear.png", Art, true)
	await bake("res://assets/tile_faces_simple.png", SimpleArt, false)
	await bake("res://assets/tile_faces_simple_clear.png", SimpleArt, true)
	await bake("res://assets/tile_faces_classic.png", ClassicArt, false)
	quit()


func bake(path: String, style: GDScript, clear_numbers: bool) -> void:
	var sheet := SubViewport.new()
	sheet.size = CELL * GRID * SMOOTH
	var empty := ColorRect.new()  # no dark cells to bleed into their neighbours
	empty.color = Art.IVORY
	empty.size = sheet.size
	sheet.add_child(empty)
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	for kind in 42:
		var art: Art = style.new()
		art.kind = kind
		art.clear_numbers = clear_numbers
		art.scale = Vector2(CELL * SMOOTH) / Art.SIZE * art.fit
		art.position = (Vector2(kind % GRID.x, kind / GRID.x) + Vector2(0.5, 0.5)) * Vector2(CELL * SMOOTH)
		sheet.add_child(art)
	for frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := sheet.get_texture().get_image()
	if style != SimpleArt:
		image = await engrave(image)
	image.convert(Image.FORMAT_RGB8)
	image.resize(CELL.x * GRID.x, CELL.y * GRID.y, Image.INTERPOLATE_LANCZOS)
	print("baked: ", error_string(image.save_png(path)))
	sheet.queue_free()


func engrave(flat: Image) -> Image:
	var sheet := SubViewport.new()
	sheet.size = flat.get_size()
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	var texture := ImageTexture.create_from_image(flat)
	var material := ShaderMaterial.new()
	material.shader = load("res://tools/engrave.gdshader")
	material.set_shader_parameter("art", texture)
	material.set_shader_parameter("ivory", Art.IVORY)
	material.set_shader_parameter("step_size", Vector2.ONE * SMOOTH / Vector2(flat.get_size()))
	var picture := TextureRect.new()
	picture.texture = texture
	picture.material = material
	sheet.add_child(picture)
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var carved := sheet.get_texture().get_image()
	sheet.queue_free()
	return carved
