extends Node2D
## Old silk, or old paper with gold flecks: what a picture is painted on.
var size := Vector2(190, 250)
var color := Color("dcc68c")
var kind := "silk"
var _n := FastNoiseLite.new()

func _draw() -> void:
	seed(5)
	_n.frequency = 0.012
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for y in 81:
		for x in 61:
			var n := _n.get_noise_2d(x * 2.2, y * 1.8) * 0.8 + _n.get_noise_2d(x * 9.0, y * 7.0) * 0.35
			points.append(Vector2(x / 60.0, y / 80.0) * size)
			colors.append(color.lerp(color.darkened(0.16) if kind == "silk" else color.darkened(0.06), clampf(0.35 + n, 0, 1)))
			if x > 0 and y > 0:
				var i := points.size() - 1
				indices.append_array([i, i - 1, i - 61, i - 1, i - 62, i - 61])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)
	if kind == "silk":
		for i in int(size.y * 2):
			draw_line(Vector2(0, i / 2.0), Vector2(size.x, i / 2.0), Color("8a6a34", 0.03 + 0.05 * randf()), 0.22)
		for i in int(size.x * 2):
			draw_line(Vector2(i / 2.0, 0), Vector2(i / 2.0, size.y), Color("fff2c8", 0.02 + 0.05 * randf()), 0.2)
	else:
		for i in int(size.x * size.y / 90.0):
			var at := Vector2(randf(), randf()) * size
			draw_line(at, at + Vector2.from_angle(randf() * TAU) * randf_range(0.6, 2.6), Color("9a8455", randf_range(0.08, 0.28)), 0.25, true)
