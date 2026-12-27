extends "silk_landscape.gd"
## Faint hills and garden ground, far behind the ladies. Drawn 200 x 246.

func _draw() -> void:
	_luck.seed = 23
	steady = true
	if wide_view:
		_crag(Vector2(14, 60), 26, 34, 112, Color("b9cdc4"), Color("dcd6b4"), 4, 0.3, 0.55)
		_crag(Vector2(122, 44), 30, 28, 114, Color("adc4c6"), Color("dcd6b4"), 5, 0.3, 0.55)
		_crag(Vector2(232, 58), 30, 26, 112, Color("b9cdc4"), Color("dcd6b4"), 4, 0.3, 0.55)
		_geese(Vector2(16, 34), 5, 0.6)
		return
	_crag(Vector2(20, 88), 26, 34, 128, Color("b9cdc4"), Color("dcd6b4"), 4, 0.3, 0.55)
	_crag(Vector2(100, 70), 30, 28, 130, Color("adc4c6"), Color("dcd6b4"), 5, 0.3, 0.55)
	_crag(Vector2(178, 92), 30, 26, 130, Color("b9cdc4"), Color("dcd6b4"), 4, 0.3, 0.55)
	_geese(Vector2(84, 58), 4, 0.6)
	for spot: Vector3 in [Vector3(94, 235, 6), Vector3(104, 238, 7.5), Vector3(8, 238, 6), Vector3(88, 241, 5)]:
		_bush(Vector2(spot.x, spot.y), spot.z)
