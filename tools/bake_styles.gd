extends SceneTree
## Pictures a row of tiles for each face style, for the list in the settings. Run
## without --headless after bake_faces.gd, then --import:
##   godot_console --path . --script res://tools/bake_styles.gd

const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Looks := preload("res://scripts/looks.gd")
const KINDS := [0, 9, 20, 31, 32, 34, 39]  # a bit of everything
const PIXELS := 1.9
const GAP := 12.0


func _init() -> void:
	await process_frame
	Looks.dress(Tile, "Green", "ivory")
	var stage := Stage.new()
	stage.cast_shadows(false)
	root.add_child(stage)
	var tall := Layout.TILE.y * stage.flatten + Tile.THICKNESS * stage.rise
	stage.size = (Vector2(KINDS.size() * (Layout.TILE.x + GAP), tall + GAP) * PIXELS).ceil()
	stage.look(Vector2(GAP / 2.0, GAP / 2.0 + Tile.THICKNESS * stage.rise) * PIXELS, PIXELS)
	for i in KINDS.size():
		var tile := Tile.new()
		tile.kind = KINDS[i]
		tile._body.set_instance_shader_parameter("cut", Vector4(i * 0.37, i * 0.23, 0.0, 0.0))  # the same every time
		tile.lay(Vector2(i * (Layout.TILE.x + GAP), 0) + Layout.TILE / 2.0, 0.0)
		stage.table.add_child(tile)
	for style: String in Looks.FACES.values():
		Looks.dress(Tile, "Green", Looks.body_for(style, Looks.OWN_BODY.get(style, "ivory")))
		Tile.set_faces(style, 0)
		for frame in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var title := "style_%s" % (style if style != "" else "traditional")
		print("baked ", title, ": ", error_string(stage.viewport.get_texture().get_image().save_png("res://assets/table/%s.png" % title)))
	quit()
