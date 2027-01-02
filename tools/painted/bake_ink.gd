extends SceneTree
## Draws the pen-and-ink tarot set and its tile back. Run without --headless, then --import:
##   godot_console --path . --script res://tools/painted/bake_ink.gd

const CELL := Vector2(95, 125)
const PIXELS := Vector2i(256, 336)
const WEAR := [0.0, 0.45, 0.85]
const Bake := preload("res://tools/bake_faces.gd")
const Ink := preload("ink_faces.gd")


var _near := {}  # for each kind, how far every spot is from something drawn


func _init() -> void:
	await process_frame
	await _look()
	var flat := await _sheet(range(43), Vector2i(8, 6), PIXELS, false)
	for level in WEAR.size():
		var image := await _wear(flat, WEAR[level])
		image.resize(PIXELS.x * 8, PIXELS.y * 6, Image.INTERPOLATE_LANCZOS)
		print("tarot ", level, " ", error_string(image.save_png("res://assets/tile_faces_tarot%s.png" % ("_worn%d" % level if level else ""))))
	var few := range(16).map(func(i: int) -> int: return [0, 9, 18, 34][i / 4] + i % 4)
	Bake.save_tally(await _wear(await _sheet(few, Vector2i(4, 4), PIXELS, true), 0.0), "tally_tarot")
	var back := await _sheet([43], Vector2i.ONE, Vector2i(380, 500), true)
	back.resize(380, 500, Image.INTERPOLATE_LANCZOS)
	print("back ", error_string(back.save_png("res://assets/backs/tarot.png")))
	quit()


## Draws the things alone, and measures from there.
func _look() -> void:
	var wide := int(CELL.x)
	var tall := int(CELL.y)
	var view := SubViewport.new()
	view.size = Vector2i(wide * 8, tall * 6) * 2
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for kind in 43:
		var art := Ink.new()
		art.kind = kind
		art.shape_only = true
		art.scale = Vector2.ONE * 2
		art.position = (Vector2(kind % 8, kind / 8) + Vector2(0.5, 0.5)) * CELL * 2
		view.add_child(art)
	var image := await _picture(view, Image.FORMAT_RGBA8)
	image.resize(wide * 8, tall * 6, Image.INTERPOLATE_BILINEAR)
	for kind in 43:
		var far := PackedFloat32Array()
		far.resize(wide * tall)
		for i in far.size():
			far[i] = 0.0 if image.get_pixel(kind % 8 * wide + i % wide, kind / 8 * tall + i / wide).a > 0.3 else 99.0
		for way: int in [1, -1]:  # down the tile and back up, each spot one step from its neighbors
			for n in far.size():
				var i := n if way == 1 else far.size() - 1 - n
				var x := i % wide
				var y := i / wide
				var x_ok := x - way >= 0 and x - way < wide
				var other_ok := x + way >= 0 and x + way < wide
				var y_ok := y - way >= 0 and y - way < tall
				if x_ok:
					far[i] = minf(far[i], far[i - way] + 1.0)
				if y_ok:
					far[i] = minf(far[i], far[i - way * wide] + 1.0)
					if x_ok:
						far[i] = minf(far[i], far[i - way * wide - way] + 1.41)
					if other_ok:
						far[i] = minf(far[i], far[i - way * wide + way] + 1.41)
		_near[kind] = far


## Twice as big as it will be, to be shrunk smoothly.
func _sheet(kinds: Array, grid: Vector2i, pixels: Vector2i, bare: bool) -> Image:
	var view := SubViewport.new()
	view.size = pixels * grid * 2
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var paper := ColorRect.new()
	paper.color = Ink.PAPER
	paper.size = view.size
	view.add_child(paper)
	for place in kinds.size():
		var art := Ink.new()
		art.kind = kinds[place]
		art.bare = bare
		art.near = _near.get(kinds[place], PackedFloat32Array())
		art.scale = Vector2(pixels * 2) / CELL
		art.position = (Vector2(place % grid.x, place / grid.x) + Vector2(0.5, 0.5)) * Vector2(pixels * 2)
		view.add_child(art)
	return await _picture(view)


func _wear(flat: Image, wear: float) -> Image:
	var view := SubViewport.new()
	view.size = flat.get_size()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var page := TextureRect.new()
	page.texture = ImageTexture.create_from_image(flat)
	page.material = ShaderMaterial.new()
	page.material.shader = load("res://tools/engrave.gdshader")
	for setting: Array in [["art", page.texture], ["ivory", Ink.PAPER], ["wear", wear], ["cut", 0.05], ["keep_red", 0.5], ["step_size", Vector2.ONE * 2.0 / Vector2(flat.get_size())]]:
		page.material.set_shader_parameter(setting[0], setting[1])
	view.add_child(page)
	return await _picture(view)


func _picture(view: SubViewport, format := Image.FORMAT_RGB8) -> Image:
	root.add_child(view)
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	view.queue_free()
	image.convert(format)
	return image
