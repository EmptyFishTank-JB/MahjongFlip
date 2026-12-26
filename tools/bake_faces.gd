extends SceneTree
## Renders every tile face into assets/tile_faces*.png: each set new, lightly worn
## (_worn1) and well worn (_worn2). Run after changing the art, then --import:
##   godot_console --path . --script res://tools/bake_faces.gd
## Add 0, 1 or 2 after `--` for just one amount of wear.

const WEAR := [0.0, 0.45, 0.85]
const Art := preload("res://tools/tile_art.gd")
const SimpleArt := preload("res://tools/simple_art.gd")
const ClassicArt := preload("res://tools/classic_art.gd")
const CELL := Vector2i(256, 336)
const GRID := Vector2i(8, 6)
const SMOOTH := 3  # drawn this much bigger, then shrunk for smooth edges


var wear := 0.0  # 0 is new, 1 is all but gone


func _init() -> void:
	for level in WEAR.size():
		var only := OS.get_cmdline_user_args()
		if not only.is_empty() and str(level) not in only:
			continue
		wear = WEAR[level]
		var ending := "" if level == 0 else "_worn%d" % level
		await bake("tile_faces" + ending, Art, false)
		await bake("tile_faces_clear" + ending, Art, true)
		await bake("tile_faces_simple" + ending, SimpleArt, true)
		await bake("tile_faces_classic" + ending, ClassicArt, false)
	quit()


func bake(title: String, style: GDScript, clear_numbers: bool) -> void:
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
	image = await engrave(image)
	image.convert(Image.FORMAT_RGB8)
	image.resize(CELL.x * GRID.x, CELL.y * GRID.y, Image.INTERPOLATE_LANCZOS)
	print("baked: ", error_string(image.save_png("res://assets/%s.png" % title)))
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
	material.set_shader_parameter("wear", wear)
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
