extends SceneTree
## Renders every tile face into assets/tile_faces.png (brush numbers) and
## assets/tile_faces_clear.png (clear numbers). Run after changing the art:
##   godot_console --path . --script res://tools/bake_faces.gd

const Art := preload("res://tools/tile_art.gd")
const CELL := Vector2i(256, 336)
const GRID := Vector2i(8, 6)


func _init() -> void:
	await bake("res://assets/tile_faces.png", false)
	await bake("res://assets/tile_faces_clear.png", true)
	quit()


func bake(path: String, clear_numbers: bool) -> void:
	var sheet := SubViewport.new()
	sheet.size = CELL * GRID
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	for kind in 42:
		var art := Art.new()
		art.kind = kind
		art.clear_numbers = clear_numbers
		art.scale = Vector2(CELL) / Art.SIZE
		art.position = (Vector2(kind % GRID.x, kind / GRID.x) + Vector2(0.5, 0.5)) * Vector2(CELL)
		sheet.add_child(art)
	for frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := sheet.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	print("baked: ", error_string(image.save_png(path)))
	sheet.queue_free()
