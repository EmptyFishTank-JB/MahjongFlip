extends "studio.gd"
## Paints the three brush-painted sets and their tile backs. Run without --headless,
## then --import:
##   godot_console --path . --script res://tools/painted/bake_painted.gd
## Add names after `--` for just some: silk, scroll or land (their faces), or `backs`.

const CELL := Vector2(95, 125)
const PIXELS := Vector2i(256, 336)
const IVORY := Color("f8f3e4")
const WEAR := [0.0, 0.45, 0.85]
const INSIDE := 0.93  # how much of a back the picture fills
const CUT := 0.12  # it's paint, so hardly any depth
const Bake := preload("res://tools/bake_faces.gd")
const Ladies := preload("silk_ladies.gd")
const Scrolls := preload("scroll_ladies.gd")
const Scene := preload("silk_landscape.gd")
const Plates := preload("land_plates.gd")
const Faces := preload("painted_faces.gd")
const Marks := preload("painted_marks.gd")
const Cloud := preload("cloud_bank.gd")
const NAMES := {"silk": "silk_ladies", "scroll": "scroll_ladies", "land": "landscape"}
## Where each lady stands on her tile, and how big.
const PLACES := {
	"silk": [[Vector2(-34, -29), 0.46], [Vector2(-37, -21), 0.42], [Vector2(-38, -27), 0.44], [Vector2(-38, -21), 0.42]],
	"scroll": [[Vector2(-44, -58), 0.415], [Vector2(-45, -40), 0.39], [Vector2(-41, -101), 0.405], [Vector2(-43, -40), 0.39]],
}


func _init() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	for theme: String in NAMES:
		if only.is_empty() or theme in only:
			await faces(theme)
	if only.is_empty() or "backs" in only:
		await backs()
	quit()


func faces(theme: String) -> void:
	var flat := await _sheet(theme, range(42), Vector2i(8, 6), false)
	for level in WEAR.size():
		var image := await _finish(flat, WEAR[level])
		image.resize(PIXELS.x * 8, PIXELS.y * 6, Image.INTERPOLATE_LANCZOS)
		print(theme, " ", level, " ", error_string(image.save_png("res://assets/tile_faces_%s%s.png" % [NAMES[theme], "_worn%d" % level if level else ""])))
	var few := range(16).map(func(i: int) -> int: return [0, 9, 18, 34][i / 4] + i % 4)
	Bake.save_tally(await _finish(await _sheet(theme, few, Vector2i(4, 4), true), 0.0), "tally_" + NAMES[theme])


func _sheet(theme: String, kinds: Array, grid: Vector2i, bare: bool) -> Image:
	var made := []
	var marks := Node2D.new()
	for place in kinds.size():
		var kind: int = kinds[place]
		var middle := (Vector2(place % grid.x, place / grid.x) + Vector2(0.5, 0.5)) * CELL
		var frame := Rect2(middle - CELL / 2, CELL)
		if theme == "land" and kind >= 18 and not bare:
			made.append([func() -> Node2D:
				var art := Plates.new()
				art.kind = kind
				return art, middle, Vector2.ONE * 0.97, frame])
		var which := kind - (34 if theme == "silk" else 38)
		if PLACES.has(theme) and which in [0, 1, 2, 3]:
			made.append([func() -> Node2D:
				var art: Node2D = Ladies.new() if theme == "silk" else Scrolls.new()
				art.which = which
				if theme == "scroll":
					art.in_a_group = true
				return art, middle + PLACES[theme][which][0], Vector2.ONE * PLACES[theme][which][1], frame])
		made.append([func() -> Node2D:
			var art := Faces.new()
			art.theme = theme
			art.kind = kind
			art.bare = bare
			return art, middle, Vector2.ONE * 0.955, frame])
		if not bare:
			var mark := Marks.new()
			mark.kind = kind
			mark.position = middle
			marks.add_child(mark)
	return await paint(made, CELL * Vector2(grid), PIXELS * grid * 2, _plain(), 1.0, marks, CELL, not bare)


func _plain() -> Texture2D:
	var blank := Image.create(8, 8, false, Image.FORMAT_RGB8)
	blank.fill(IVORY)
	return ImageTexture.create_from_image(blank)


## Wears the paint off and gives it a trace of depth.
func _finish(flat: Image, wear: float) -> Image:
	var view := SubViewport.new()
	view.size = flat.get_size()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var page := TextureRect.new()
	page.texture = ImageTexture.create_from_image(flat)
	page.material = ShaderMaterial.new()
	page.material.shader = load("res://tools/engrave.gdshader")
	for setting: Array in [["art", page.texture], ["ivory", IVORY], ["wear", wear], ["cut", CUT], ["keep_red", 0.5], ["step_size", Vector2.ONE * 2.0 / Vector2(flat.get_size())]]:
		page.material.set_shader_parameter(setting[0], setting[1])
	view.add_child(page)
	root.add_child(view)
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	view.queue_free()
	image.convert(Image.FORMAT_RGB8)
	return image


func backs() -> void:
	var size := Vector2(190, 250)
	var pixels := Vector2i(1900, 2500)
	var lady := func(style: GDScript, which: int) -> Callable: return func() -> Node2D:
		var art: Node2D = style.new()
		art.which = which
		if style == Scrolls:
			art.in_a_group = true
		return art
	var cloud := func(wide: float, salt: int, cover := 0.0) -> Callable: return func() -> Node2D:
		var art := Cloud.new()
		art.wide = wide
		art.salt = salt
		art.cover = cover
		art.paper = IVORY
		return art
	var one := Vector2.ONE
	var pictures := {
		"silk_ladies": [1.0, [
			[lady.call(Ladies, 2), Vector2(-9, 1), one * 0.60], [lady.call(Ladies, 3), Vector2(84, -3), one * 0.60],
			[cloud.call(200.0, 3), Vector2(95, 141), one],
			[lady.call(Ladies, 0), Vector2(-9, 98), one * 0.60], [lady.call(Ladies, 1), Vector2(196, 94), Vector2(-1, 1) * 0.61],
			[cloud.call(210.0, 5), Vector2(95, 249), one]]],
		"scroll_ladies": [1.0, [
			[lady.call(Scrolls, 1), Vector2(3, -8), one * 0.45], [lady.call(Scrolls, 3), Vector2(96, -5), one * 0.45],
			[cloud.call(200.0, 8, 130.0), Vector2(95, 134), one],
			[lady.call(Scrolls, 0), Vector2(-2, 81), one * 0.45], [lady.call(Scrolls, 2), Vector2(95, 36), one * 0.45],
			[cloud.call(210.0, 15), Vector2(95, 247), one]]],
		"landscape": [0.6, [[func() -> Node2D: return Scene.new(), Vector2.ZERO, one]]],
	}
	var plain := _plain()
	for title: String in pictures:
		var picture: Array = pictures[title]
		for item: Array in picture[1]:  # clear of the tile's rounded edge
			item[1] = item[1] * INSIDE + size * (1.0 - INSIDE) / 2.0
			item[2] *= INSIDE
		var image := await paint(picture[1], size, pixels, plain, picture[0], null, Vector2.ZERO, true, Vector4(9, 9, 181, 241))
		image.resize(380, 500, Image.INTERPOLATE_LANCZOS)
		print(title, " ", error_string(image.save_png("res://assets/backs/%s.png" % title)))
