extends SceneTree
## Renders every tile face into assets/tile_faces*.png: each set new, lightly worn
## (_worn1) and well worn (_worn2). Run after changing the art, then --import:
##   godot_console --path . --script res://tools/bake_faces.gd
## Add 0, 1 or 2 after `--` for just one amount of wear, `tally` for just the menu's
## small pictures (assets/table/tally*.png), `logo` for just the studio's tile (from
## make_logo.py), or names from SETS for just those. The painted sets are made by
## painted/bake_painted.gd instead.

const WEAR := [0.0, 0.45, 0.85]
const Art := preload("res://tools/tile_art.gd")
const SimpleArt := preload("res://tools/simple_art.gd")
const ClassicArt := preload("res://tools/classic_art.gd")
const AntiqueArt := preload("res://tools/antique_art.gd")
const ButterscotchArt := preload("res://tools/butterscotch_art.gd")
const Carved := preload("res://tools/carved_art.gd")
## Name, how it's drawn, and whether it has the clear numbers.
const SETS := {
	"traditional": [Art, false], "clear": [Art, true], "simple": [SimpleArt, true], "classic": [ClassicArt, false],
	"antique": [AntiqueArt, false], "butterscotch": [ButterscotchArt, false],
	"animals": [preload("res://tools/animals_art.gd"), true], "dim_sum": [preload("res://tools/dim_sum_art.gd"), true],
	"casino": [preload("res://tools/casino_art.gd"), true],
}
const CELL := Vector2i(256, 336)
const GRID := Vector2i(8, 6)
const SMOOTH := 3  # drawn this much bigger, then shrunk for smooth edges


var wear := 0.0  # 0 is new, 1 is all but gone
var windows: Array[Vector4] = []  # see engrave.gdshader
var wet := 0.0  # how watery the paint is


func _init() -> void:
	var only := OS.get_cmdline_user_args()
	if only.is_empty() or "tally" in only:
		await bake_tally("tally", Art)
		await bake_tally("tally_simple", SimpleArt)
		await bake_tally("tally_classic", ClassicArt)
		await bake_tally("tally_antique", AntiqueArt)
		await bake_tally("tally_butterscotch", ButterscotchArt)
		await bake_tally("tally_animals", SETS.animals[0])
		await bake_tally("tally_dim_sum", SETS.dim_sum[0])
		await bake_tally("tally_casino", SETS.casino[0])
	if only.is_empty() or "logo" in only:
		await bake_logo()
	var levels := Array(only).filter(func(word: String) -> bool: return word.is_valid_int())
	var sets := Array(only).filter(func(word: String) -> bool: return SETS.has(word))
	if ("tally" in only or "logo" in only) and sets.is_empty():
		levels = ["none"]
	for level in WEAR.size():
		if not levels.is_empty() and str(level) not in levels:
			continue
		wear = WEAR[level]
		for title: String in SETS:
			if sets.is_empty() or title in sets:
				var ending := "_worn%d" % level if level > 0 else ""
				await bake("tile_faces" + ("_" + title if title != "traditional" else "") + ending, SETS[title][0], SETS[title][1])
	quit()


func bake_logo() -> void:
	var image := await engrave(Image.load_from_file("res://tools/logo_flat.png"), 6.0)
	image.convert(Image.FORMAT_RGB8)
	image.resize(CELL.x * 4, CELL.y * 4, Image.INTERPOLATE_LANCZOS)
	print("baked: ", error_string(image.save_png("res://assets/logo_tile.png")))


## The 1 to 4 of each suit and the flowers, without corner marks, each made to fit.
func bake_tally(title: String, style: GDScript) -> void:
	wet = Carved.WET if style in [AntiqueArt, ButterscotchArt] else 0.0
	var sheet := SubViewport.new()
	sheet.size = CELL * 4 * SMOOTH
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	for i in 16:
		var art: Art = style.new()
		art.kind = [0, 9, 18, 34][i / 4] + i % 4
		art.bare = true
		art.scale = Vector2(CELL * SMOOTH) / Art.SIZE
		art.position = (Vector2(i % 4, i / 4) + Vector2(0.5, 0.5)) * Vector2(CELL * SMOOTH)
		sheet.add_child(art)
	for frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := await engrave(sheet.get_texture().get_image())
	image.convert(Image.FORMAT_RGB8)
	save_tally(image, title)
	sheet.queue_free()


## Cuts a sheet of 4 x 4 cells into pictures that each fill their place.
static func save_tally(image: Image, title: String) -> void:
	image.resize(CELL.x * 4, CELL.y * 4, Image.INTERPOLATE_LANCZOS)
	var small := Image.create(640, 640, false, Image.FORMAT_RGB8)
	small.fill(Art.IVORY)
	for i in 16:
		var cell := image.get_region(Rect2i(Vector2i(i % 4, i / 4) * CELL, CELL))
		var ink := Rect2i()
		for y in CELL.y:
			for x in CELL.x:
				var p := cell.get_pixel(x, y)
				if absf(p.r - Art.IVORY.r) + absf(p.g - Art.IVORY.g) + absf(p.b - Art.IVORY.b) > 0.12:
					ink = Rect2i(x, y, 1, 1) if ink.size == Vector2i.ZERO else ink.merge(Rect2i(x, y, 1, 1))
		var part := cell.get_region(ink.grow(2).intersection(Rect2i(Vector2i.ZERO, CELL)))
		var grow := minf(154.0 / part.get_width(), 140.0 / part.get_height())
		part.resize(int(part.get_width() * grow), int(part.get_height() * grow), Image.INTERPOLATE_LANCZOS)
		small.blit_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(i % 4, i / 4) * 160 + (Vector2i(160, 160) - part.get_size()) / 2)
	print("baked: ", error_string(small.save_png("res://assets/table/%s.png" % title)))


func bake(title: String, style: GDScript, clear_numbers: bool) -> void:
	wet = Carved.WET if style in [AntiqueArt, ButterscotchArt] else 0.0
	var sheet := SubViewport.new()
	sheet.size = CELL * GRID * SMOOTH
	var empty := ColorRect.new()  # no dark cells to bleed into their neighbors
	empty.color = Art.IVORY
	empty.size = sheet.size
	sheet.add_child(empty)
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	for kind in (43 if title.begins_with("tile_faces_casino") else 42):  # with its joker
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
	if title.begins_with("tile_faces_casino"):
		windows = style.reels()
	image = await engrave(image)
	windows = []
	image.convert(Image.FORMAT_RGB8)
	image.resize(CELL.x * GRID.x, CELL.y * GRID.y, Image.INTERPOLATE_LANCZOS)
	print("baked: ", error_string(image.save_png("res://assets/%s.png" % title)))
	sheet.queue_free()


func engrave(flat: Image, depth := float(SMOOTH)) -> Image:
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
	material.set_shader_parameter("wet", wet)
	material.set_shader_parameter("windows", windows)
	material.set_shader_parameter("step_size", Vector2.ONE * depth / Vector2(flat.get_size()))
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
