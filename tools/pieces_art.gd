extends Node2D
## Draws one small loose piece in a 96 unit square: see KINDS.

const KINDS := ["star", "petal", "bamboo", "maple", "flake"]

var kind := ""


func _draw() -> void:
	match kind:
		"star":  # a four-pointed glint
			draw_circle(Vector2.ZERO, 17, Color(1, 0.8, 0.3, 0.25))
			_star(44, 7, Color("ffc93c"))
			_star(30, 4.5, Color("fff3c4"))
		"petal":  # plum blossom, with its notched tip
			var outline := PackedVector2Array()
			for i in 61:
				var turn := TAU * i / 60.0
				var reach := 34.0 * (1.0 - 0.24 * exp(-pow(angle_difference(turn, -PI / 2) * 4.0, 2.0)))
				outline.append(Vector2(cos(turn) * reach * (0.86 - 0.22 * sin(turn)), sin(turn) * reach))
			draw_colored_polygon(outline, Color("ee86ab"))
			for i in outline.size():
				outline[i] = outline[i] * 0.72 + Vector2(0, -5)
			draw_colored_polygon(outline, Color("f8b4cb"))
			for x: float in [-9.0, 0.0, 9.0]:
				draw_line(Vector2(0, 30), Vector2(x, -4 - absf(x) * -0.3), Color("d9608c"), 1.6, true)
		"bamboo":
			_blade(Vector2(-42, 12), Vector2(42, -12), 9.5, Color("2f8a4a"), Color("a5dba0"))
		"maple":
			var points := PackedVector2Array()
			var tips := [[-128, 27], [-90, 44], [-52, 27], [-160, 38], [-20, 38], [-196, 24], [16, 24]]
			tips.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
			for i in tips.size():
				var way := deg_to_rad(tips[i][0])
				var reach: float = tips[i][1]
				points.append(Vector2.from_angle(way - 0.17) * reach * 0.68)
				points.append(Vector2.from_angle(way) * reach)
				points.append(Vector2.from_angle(way + 0.17) * reach * 0.68)
				if i < tips.size() - 1:
					points.append(Vector2.from_angle(deg_to_rad((tips[i][0] + tips[i + 1][0]) / 2.0)) * 14.0)
			points.append(Vector2(0, 11))
			draw_colored_polygon(points, Color("c8431c"))
			for tip: Array in tips:
				draw_line(Vector2(0, 6), Vector2.from_angle(deg_to_rad(tip[0])) * tip[1] * 0.75, Color("f0a050"), 1.6, true)
			draw_line(Vector2(0, 6), Vector2(4, 36), Color("8a3a16"), 3.4, true)
		"flake":
			for arm in 6:
				var way := Vector2.from_angle(TAU * arm / 6.0 + PI / 6)
				draw_line(Vector2.ZERO, way * 38, Color("dff2ff"), 4.5, true)
				for at: float in [16.0, 27.0]:
					for side: float in [-1.0, 1.0]:
						draw_line(way * at, way * at + way.rotated(side * 0.95) * (at * -0.28 + 17.0), Color("dff2ff"), 3.4, true)
			draw_circle(Vector2.ZERO, 6, Color.WHITE)


func _star(reach: float, waist: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(Vector2.from_angle(TAU * i / 8.0) * (reach if i % 2 == 0 else waist))
	draw_colored_polygon(points, color)


func _blade(from: Vector2, to: Vector2, wide: float, color: Color, vein: Color) -> void:
	var side := (to - from).normalized().orthogonal()
	var points := PackedVector2Array()
	for i in 21:
		var t := i / 20.0
		points.append(from.lerp(to, t) + side * wide * pow(sin(PI * pow(t, 0.75)), 0.8))
	for i in range(19, 0, -1):
		var t := i / 20.0
		points.append(from.lerp(to, t) - side * wide * pow(sin(PI * pow(t, 0.75)), 0.8))
	draw_colored_polygon(points, color)
	draw_line(from.lerp(to, 0.08), from.lerp(to, 0.9), vein, 1.8, true)
