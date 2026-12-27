extends SceneTree
## Photographs a long blank 3D tile in every back colour, for the menu's buttons.
## Run without --headless, then --import:
##   godot_console --path . --script res://tools/bake_buttons.gd

const LONG := 220.0  # layout units; stretched to any length by the button
const DEEP := 70.0
const BIG := 1.35  # the same size as the loose tiles behind the menu
const MARGIN := 1.0  # pixels
const SHARP := 4


const Looks := preload("res://scripts/looks.gd")


func _init() -> void:
	await process_frame
	var Tile: GDScript = load("res://scripts/tile_3d.gd")
	var Stage: GDScript = load("res://scripts/tile_stage.gd")
	var stage: Control = Stage.new()
	root.add_child(stage)
	stage.cast_shadows(false)
	var tall: float = (DEEP * stage.flatten + Tile.THICKNESS * stage.rise) * BIG
	var size := Vector2i(int(LONG * BIG + MARGIN * 2), ceili(tall + MARGIN * 2))
	stage.size = size * SHARP
	stage.look(Vector2(MARGIN, MARGIN + Tile.THICKNESS * stage.rise * BIG) * SHARP, BIG * SHARP)
	var half: Vector3 = Vector3(LONG, Tile.THICKNESS, DEEP) * Tile.UNIT / 2.0
	var body := MeshInstance3D.new()
	body.mesh = Tile.rounded_box(half, Tile.EDGE * Tile.UNIT, 8)
	body.position = half
	var paint := ShaderMaterial.new()
	paint.shader = Tile.SHADER
	paint.set_shader_parameter("faces", load("res://assets/tile_faces.png"))
	paint.set_shader_parameter("cell", Vector2(4, 5))  # an unused, blank face
	paint.set_shader_parameter("size", Vector2(half.x, half.z) * 2.0)
	body.material_override = paint
	stage.table.add_child(body)
	for black: bool in [false, true]:  # ivory, and lacquer for the black set
		paint.set_shader_parameter("dark", black)
		paint.set_shader_parameter("body", load("res://assets/backs/%s.png" % ("lacquer" if black else "ivory")))
		paint.set_shader_parameter("faces", load("res://assets/tile_faces%s.png" % ("_lacquer" if black else "")))
		for color: String in Looks.BACKS:
			paint.set_shader_parameter("back", Looks.BACKS[color])
			var solid: bool = color in Looks.SOLID
			paint.set_shader_parameter("back_kind", 2 if solid else 0)
			paint.set_shader_parameter("picture", load("res://assets/backs/%s.png" % Looks.file_name(color)) if solid else null)
			for frame in 4:
				await process_frame
			await RenderingServer.frame_post_draw
			var image: Image = stage.viewport.get_texture().get_image()
			image.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
			print("baked ", color, " ", image.get_size(), " ", error_string(image.save_png("res://assets/table/button_%s%s.png" % ["dark_" if black else "", Looks.file_name(color)])))
	quit()
