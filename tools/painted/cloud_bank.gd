extends "silk_landscape.gd"
var wide := 170.0
var salt := 3
var cover := 0.0  # how far below it everything is lost in mist
var paper := Color("ebe3d3")


func _draw() -> void:
	_luck.seed = salt
	veil = true
	if cover > 0.0:
		_mesh(24, 10, func(u: float, t: float) -> Vector2: return Vector2((u - 0.5) * wide * 1.2, lerpf(-16.0 + _n.get_noise_1d(u * 70.0) * 12.0, 0.0, t) if t < 0.99 else cover), func(_u: float, t: float, _at: Vector2) -> Color: return Color(paper, smoothstep(0.0, 0.9, t)))
	_clouds(Vector2.ZERO, wide)
