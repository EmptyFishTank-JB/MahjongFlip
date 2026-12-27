extends "studio.gd"
## Paints the two picture mats, each upright and for a mat lying sideways. Run without --headless, then --import:
##   godot_console --path . --script res://tools/painted/bake_mats.gd
## Add names after `--` for just some: landscape, ladies, landscape_wide, ladies_wide.

const SIZE := Vector2(200, 246.3)
const PIXELS := Vector2i(1728, 2128)  # the mat with its edge, 100 to the inch
const Ladies := preload("silk_ladies.gd")
const Scene := preload("silk_landscape.gd")
const Extras := preload("mat_extras.gd")
const Hills := preload("mat_hills.gd")
const Cloud := preload("cloud_bank.gd")


func _init() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	var one := Vector2.ONE
	if only.is_empty() or "landscape" in only:
		await _bake("landscape", [
			[_scene.bind(false), Vector2.ZERO, SIZE / Vector2(190, 250)],
			[_extra.bind("writing"), Vector2.ZERO, one]], Color("dfca92"), "silk", 0.6, 0.24)
	if only.is_empty() or "ladies" in only:
		await _bake("ladies", [
			[_hills.bind(false), Vector2.ZERO, one],
			[_extra.bind("branch"), Vector2.ZERO, one], [_extra.bind("petals"), Vector2.ZERO, one],
			[_lady.bind(2), Vector2(0, 5), one * 0.5], [_lady.bind(3), Vector2(100, 3), one * 0.5],
			[_cloud.bind(215.0, 3), Vector2(100, 124), one],
			[_lady.bind(0), Vector2(0, 121), one * 0.5], [_lady.bind(1), Vector2(199, 119), Vector2(-1, 1) * 0.5],
			[_cloud.bind(215.0, 21), Vector2(100, 246), one]], Color("eee3c9"), "paper", 1.0, 0.18)
	var side := Vector2(SIZE.y, SIZE.x)
	if only.is_empty() or "landscape_wide" in only:
		await _bake("landscape_wide", [[_scene.bind(true), Vector2.ZERO, one], [_extra.bind("writing"), Vector2.ZERO, one]], Color("dfca92"), "silk", 0.6, 0.24, side)
	if only.is_empty() or "ladies_wide" in only:
		await _bake("ladies_wide", [
			[_hills.bind(true), Vector2.ZERO, one],
			[_extra.bind("branch"), Vector2(23, 0), one], [_extra.bind("petals"), Vector2(23, -20), one],
			[_lady.bind(2), Vector2(29, 3), one * 0.5], [_lady.bind(3), Vector2(130, 2), one * 0.48],
			[_cloud.bind(262.0, 3), Vector2(123, 116), one],
			[_extra.bind("garden"), Vector2(122, 172), one],
			[_lady.bind(0), Vector2(-7, 76), one * 0.5], [_lady.bind(1), Vector2(252, 74), Vector2(-1, 1) * 0.5],
			[_cloud.bind(262.0, 21), Vector2(123, 200), one]], Color("eee3c9"), "paper", 1.0, 0.18, side)
	quit()


func _hills(sideways: bool) -> Node2D:
	var art := Hills.new()
	art.wide_view = sideways
	return art


func _scene(sideways: bool) -> Node2D:
	var art := Scene.new()
	art.steady = true
	art.wide_view = sideways
	return art


func _extra(part: String) -> Node2D:
	var art := Extras.new()
	art.part = part
	return art


func _lady(which: int) -> Node2D:
	var art := Ladies.new()
	art.which = which
	return art


func _cloud(wide: float, salt: int) -> Node2D:
	var art := Cloud.new()
	art.wide = wide
	art.salt = salt
	art.steady = true
	art.paper = Color("eee3c9")
	return art


## `faint` is how far it fades towards the cloth, so the tiles stand out.
func _bake(title: String, made: Array, color: Color, kind: String, wet: float, faint: float, size := SIZE) -> void:
	var pixels := PIXELS if size == SIZE else Vector2i(PIXELS.y, PIXELS.x)
	var cloth := await ground(size, pixels * 2, color, kind)
	var image := await paint(made, size, pixels * 2, cloth, wet)
	var haze := Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	haze.fill(Color(color, faint))
	image.convert(Image.FORMAT_RGBA8)
	image.blend_rect(haze, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i.ZERO)
	image.convert(Image.FORMAT_RGB8)
	image.resize(pixels.x, pixels.y, Image.INTERPOLATE_LANCZOS)
	if size != SIZE:
		image.rotate_90(COUNTERCLOCKWISE)  # as it lies on the mat before that is turned
	print(title, " ", error_string(image.save_png("res://assets/table/mat_%s.png" % title)))
