extends SceneTree
## Paints the sets with light paint on dark tiles, their backs and menu pictures, all
## with clear backgrounds. Run without --headless, then --import:
##   godot_console --path . --script res://tools/painted/bake_lacquer.gd
## Add lacquer or tarot after `--` for just one.

const CELL := Vector2(95, 125)
const PIXELS := Vector2i(256, 336)
const WEAR := [0.0, 0.45, 0.85]
## For each set: its art, its corner marks, how many faces, and its back's kind and file.
const SETS := {
	"lacquer": [preload("lacquer_faces.gd"), preload("painted_marks.gd"), 42, 42, "black_lacquer"],
	"tarot": [preload("tarot_faces.gd"), preload("tarot_marks.gd"), 43, 43, "tarot"],
}

var _title := ""


func _init() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	for title: String in SETS:
		if not only.is_empty() and title not in only:
			continue
		_title = title
		for level in WEAR.size():
			var image := await _sheet(range(SETS[title][2]), Vector2i(8, 6), PIXELS, false, WEAR[level])
			print(title, " ", level, " ", error_string(image.save_png("res://assets/tile_faces_%s%s.png" % [title, "_worn%d" % level if level else ""])))
		var back := await _sheet([SETS[title][3]], Vector2i.ONE, Vector2i(380, 500), true, 0.0)
		print("back ", error_string(back.save_png("res://assets/backs/%s.png" % SETS[title][4])))
		var few := range(16).map(func(i: int) -> int: return [0, 9, 18, 34][i / 4] + i % 4)
		_save_tally(await _sheet(few, Vector2i(4, 4), PIXELS, true, 0.0))
	quit()


func _sheet(kinds: Array, grid: Vector2i, pixels: Vector2i, bare: bool, wear: float) -> Image:
	var full := pixels * grid * 2
	var views: Array[SubViewport] = []
	for layer in 3:
		var view := SubViewport.new()
		view.size = full
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		views.append(view)
	for place in kinds.size():
		var spot := Vector2(place % grid.x, place / grid.x)
		for layer in (1 if bare else 2):
			var frame := Control.new()
			frame.clip_contents = true
			frame.size = pixels * 2
			frame.position = spot * Vector2(pixels * 2)
			views[layer].add_child(frame)
			var art: Node2D = SETS[_title][layer].new()
			art.kind = kinds[place]
			if layer == 0:
				art.bare = bare
			elif _title == "lacquer":
				art.on_dark = true
			art.position = Vector2(pixels)
			art.scale = Vector2(pixels * 2) / CELL
			frame.add_child(art)
	var page := ColorRect.new()
	page.size = full
	page.material = ShaderMaterial.new()
	page.material.shader = load("res://tools/painted/lacquer.gdshader")
	for setting: Array in [["art", views[0].get_texture()], ["marks", views[1].get_texture()], ["size", CELL * Vector2(grid)], ["corners", not bare], ["wear", wear]]:
		page.material.set_shader_parameter(setting[0], setting[1])
	views[2].add_child(page)
	for frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := views[2].get_texture().get_image()
	for view in views:
		view.queue_free()
	image.convert(Image.FORMAT_RGBA8)
	image.premultiply_alpha()  # so clear pixels don't darken the edges
	image.resize(full.x / 2, full.y / 2, Image.INTERPOLATE_BILINEAR)
	for y in image.get_height():
		for x in image.get_width():
			var p := image.get_pixel(x, y)
			image.set_pixel(x, y, Color(p.r / p.a, p.g / p.a, p.b / p.a, p.a) if p.a > 0.004 else Color(0.8, 0.62, 0.3, 0.0))
	return image


## Cuts a sheet of 4 x 4 cells into pictures that each fill their place.
func _save_tally(image: Image) -> void:
	var small := Image.create(640, 640, false, Image.FORMAT_RGBA8)
	for i in 16:
		var part := image.get_region(Rect2i(Vector2i(i % 4, i / 4) * PIXELS, PIXELS))
		part = part.get_region(part.get_used_rect())
		var grow := minf(154.0 / part.get_width(), 140.0 / part.get_height())
		part.resize(int(part.get_width() * grow), int(part.get_height() * grow), Image.INTERPOLATE_LANCZOS)
		small.blit_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(i % 4, i / 4) * 160 + (Vector2i(160, 160) - part.get_size()) / 2)
	print("tally ", error_string(small.save_png("res://assets/table/tally_%s.png" % _title)))
