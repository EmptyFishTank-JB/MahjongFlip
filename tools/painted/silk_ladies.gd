extends "wet_paint.gd"
## Four court ladies, each with her flower, 190 x 250. All original.

var which := 0


func _draw() -> void:
	_luck.seed = 5 + which
	var robes := [[Color("f08aa6"), Color("b3123f"), Color("fbd9d6")], [Color("b9a2dc"), Color("4d2b77"), Color("e6e0f5")], [Color("f5c565"), Color("c2601a"), Color("fdeecb")], [Color("8fd0c4"), Color("0f5c68"), Color("ddf1e6")]]
	_light = robes[which][0]
	_deep = robes[which][1]
	_pale = robes[which][2]
	[_plum_lady, _orchid_lady, _moon_dancer, _flute_player][which].call()


func _plum_lady() -> void:
	var pale := _pale
	# a long gauze scarf floats behind her
	for k in 3:
		_strip([Vector2(62, 118 + k * 2), Vector2(34, 140 + k * 3), Vector2(30, 176 + k * 2), Vector2(48, 204 + k), Vector2(26, 236)], [0.6, 5.0, 2.0, 4.5, 0.3], Color(_deep, 0.16))
	# skirt, sweeping out to a train
	var skirt := [Vector2(76, 120), Vector2(100, 118), Vector2(112, 150), Vector2(118, 186), Vector2(136, 218), Vector2(168, 236), Vector2(128, 243), Vector2(88, 242), Vector2(54, 243), Vector2(58, 214), Vector2(68, 176), Vector2(72, 146)]
	_wash(skirt, _light, _deep)
	for fold: Array in [[Vector2(84, 128), Vector2(82, 170), Vector2(72, 238)], [Vector2(92, 128), Vector2(94, 180), Vector2(92, 238)], [Vector2(99, 128), Vector2(106, 184), Vector2(118, 238)], [Vector2(104, 140), Vector2(116, 196), Vector2(146, 236)]]:
		_strip(fold, [0.3, 3.0, 8.0, 5.0], Color(_deep.darkened(0.25), 0.45))
		var lit := []
		for at: Vector2 in fold:
			lit.append(at + Vector2(-3.5, 0))
		_strip(lit, [0.2, 3.0, 6.0, 1.0], Color(1, 1, 1, 0.34))
		_ink(fold, [0.1, 0.8, 0.3, 0.0])
	_pattern(34, func(t: float, side: float) -> Vector2: return Vector2(88 + side * lerpf(9, 32, t) + t * 8, lerpf(150, 236, t)))
	_closed(skirt)
	_ink([Vector2(56, 226), Vector2(54, 242), Vector2(84, 243), Vector2(124, 243), Vector2(166, 236)], [0.3, 1.6, 0.7, 1.8, 0.2])
	# far sleeve
	var far := [Vector2(76, 88), Vector2(64, 102), Vector2(58, 122), Vector2(50, 150), Vector2(66, 156), Vector2(80, 146), Vector2(82, 118)]
	_wash(far, pale, _light)
	_closed(far)
	_ink([Vector2(66, 108), Vector2(66, 130), Vector2(60, 152)], [0.3, 1.0, 0.3])
	# body: a crossed collar over a high under-robe
	var body := [Vector2(78, 84), Vector2(90, 79), Vector2(104, 85), Vector2(108, 100), Vector2(103, 120), Vector2(76, 122), Vector2(74, 102)]
	_wash(body, pale, _light)
	_closed(body)
	# neck, then the collars
	_poly(_flow([Vector2(86, 66), Vector2(95, 66), Vector2(95, 78), Vector2(99, 84), Vector2(90, 88), Vector2(82, 84), Vector2(86, 78)], true), SKIN)
	_ink([Vector2(95, 68), Vector2(94.6, 77), Vector2(98, 82)], [0.2, 0.6, 0.2], SKIN_LINE)
	for collar: Array in [[[Vector2(99, 80), Vector2(97, 90), Vector2(82, 108)], 6.0, Color("fffaf0")], [[Vector2(83, 80), Vector2(86, 92), Vector2(104, 112)], 6.0, Color("fffaf0")], [[Vector2(102, 82), Vector2(100, 94), Vector2(82, 114)], 4.6, _deep], [[Vector2(80, 82), Vector2(83, 95), Vector2(102, 116)], 4.6, _deep]]:
		_ink(collar[0], [collar[1] + 0.7, collar[1] + 0.3, collar[1] + 0.7], _deep.darkened(0.45))
		_ink(collar[0], [collar[1], collar[1]], collar[2])
	# sash
	var sash := _flow([Vector2(75, 117), Vector2(90, 120), Vector2(105, 116)])
	_brush(sash, [10.0, 9.4, 10.0], _deep.darkened(0.45))
	_brush(sash, [9, 9], Color("fbe7b0"))
	_brush(sash, [2, 2], Color("c23a2c"))
	for tail: Array in [[Vector2(92, 121), Vector2(95, 146), Vector2(90, 172)], [Vector2(92, 121), Vector2(100, 142), Vector2(101, 164)]]:
		_ink(tail, [1.6, 1.3, 1.8], Color("c23a2c"))
	_dot(Vector2(92, 120), 3.2, Color("c23a2c"))
	_dot(Vector2(92, 120), 1.4, GOLD)
	_head()
	_flower_held()
	# near arm, raised, in a wide hanging sleeve
	var near := [Vector2(100, 86), Vector2(110, 94), Vector2(121, 103), Vector2(134, 93), Vector2(140, 101), Vector2(143, 124), Vector2(136, 150), Vector2(124, 154), Vector2(116, 134), Vector2(104, 116), Vector2(98, 102)]
	_wash(near, pale, _light)
	_closed(near)
	_ink([Vector2(134, 93), Vector2(139, 100), Vector2(141, 124), Vector2(135, 149)], [3.4, 3.8, 3.8, 3.0], _deep)
	_ink([Vector2(106, 98), Vector2(120, 112), Vector2(132, 108)], [0.3, 1.1, 0.3])
	_ink([Vector2(114, 114), Vector2(124, 126), Vector2(128, 150)], [0.3, 1.2, 0.3])
	# hand
	_poly(_flow([Vector2(133, 94), Vector2(137, 87), Vector2(141, 82), Vector2(145, 82), Vector2(145, 87), Vector2(141, 95), Vector2(138, 98)], true), SKIN)
	_ink([Vector2(134, 93), Vector2(137, 87), Vector2(141, 82), Vector2(145, 82), Vector2(145, 87), Vector2(141, 96)], [0.4, 0.6, 0.4], SKIN_LINE)
	for k in 3:
		_ink([Vector2(139.6 + k * 0.6, 86 + k * 2), Vector2(143, 85.4 + k * 2), Vector2(145.6, 86.4 + k * 2)], [0.2, 0.5, 0.2], SKIN_LINE)
	# black ribbons of dry ink: one falls from each arm, looping across the skirt
	for ribbon: Array in [
		[[Vector2(135, 146), Vector2(146, 168), Vector2(140, 192), Vector2(116, 206), Vector2(88, 200), Vector2(64, 184), Vector2(46, 186), Vector2(30, 206), Vector2(14, 212)], [0.8, 4.0, 7.0, 3.6, 6.4, 5.0, 2.6, 5.0, 0.3]],
		[[Vector2(56, 146), Vector2(44, 158), Vector2(40, 172), Vector2(28, 178)], [0.6, 5.0, 3.4, 0.3]],
	]:
		_brush(_flow(ribbon[0], false, 14), ribbon[1], INK_BLACK)


## `where` the head goes from its usual place, tilted by `turn` about the neck.
func _head_at(where: Vector2, turn: float, style: int, downcast := false) -> void:
	var neck := Vector2(91, 80)
	draw_set_transform(neck + where - neck.rotated(turn), turn)
	_hair_behind(style)
	# face, three quarters towards the flower
	var stretch: Vector2 = [Vector2(1.0, 1.0), Vector2(1.07, 0.94), Vector2(0.95, 1.07), Vector2(1.03, 0.98)][which]
	var face := [Vector2(85, 49), Vector2(94, 44), Vector2(103, 48), Vector2(105.4, 57), Vector2(103.6, 66), Vector2(98.6, 73.6), Vector2(95.4, 74.2), Vector2(89, 70), Vector2(85, 61)].map(func(p: Vector2) -> Vector2: return Vector2(95, 57) + (p - Vector2(95, 57)) * stretch)
	if which == 2:  # a softer, rounder chin
		face = [Vector2(85, 48), Vector2(94, 43), Vector2(102.6, 47), Vector2(105, 56), Vector2(103.8, 64.4), Vector2(100.4, 71), Vector2(96.2, 73.8), Vector2(89.6, 70.6), Vector2(85, 62)]
	_poly(_flow(face, true), SKIN)
	_glow(Vector2(90.6, 63.6), 4.6, Color(BLUSH, 0.5))
	_glow(Vector2(102.2, 63.6), 2.8, Color(BLUSH, 0.45))
	_line(face.slice(3, 9), 0.75, SKIN_LINE)
	# swept hair over the brow
	_poly(_flow([Vector2(97, 41), Vector2(88, 45), Vector2(85.4, 55), Vector2(84.6, 65), Vector2(79, 68), Vector2(75, 57), Vector2(79, 45), Vector2(88, 38)], true), HAIR)
	_poly(_flow([Vector2(95, 40), Vector2(102, 45), Vector2(105, 53), Vector2(107.6, 58), Vector2(108, 50), Vector2(104, 41), Vector2(98, 37)], true), HAIR)
	_look()
	_hair_on_top(style)
	draw_set_transform(Vector2.ZERO)


## Each lady's own eyes, brows, mouth and forehead mark.
func _look() -> void:
	var left := Vector2(92.0, 59.2)
	var right := Vector2(101.0, 59.0)
	match which:
		0:  # soft and curious
			_kind_eye(left + Vector2(0.2, 0.3), 2.8, -1.0, 0.95, Vector2(0.3, 0.1), Color("f0959a"))
			_kind_eye(right + Vector2(0.2, 0.3), 2.2, 1.0, 0.95, Vector2(0.3, 0.1), Color("f0959a"))
			_kind_brow(left + Vector2(0.2, 0.3), 2.8, -1.0, 3.9, 0.65)
			_kind_brow(right + Vector2(0.2, 0.3), 2.3, 1.0, 3.9, 0.55)
			_kind_nose(Vector2(97.6, 64.6), 1.0)
			_kind_lips(Vector2(97.0, 68.6), 1.55, Color("cf3a48"))
			_flower(Vector2(97, 51), 1.5, 0.3, Color("de5060"), Color("d8303a"))
			return
		1:  # serene: eyes lowered, full cheeks, tiny mouth
			for eye: Array in [[left + Vector2(-0.4, 0.8), 3.4], [right + Vector2(0.5, 0.8), 2.8]]:
				_ink([eye[0] + Vector2(-eye[1], -0.6), eye[0] + Vector2(0, 1.2), eye[0] + Vector2(eye[1], -0.4)], [0.3, 1.1, 0.3], HAIR)
				if not ink_layer:
					_glow(eye[0] + Vector2(0, -0.8), eye[1] * 0.8, Color("b392dc", 0.5))
				_kind_brow(eye[0], eye[1], -1.0 if eye[0].x < 96 else 1.0, 4.9, 0.7)
			_kind_lips(Vector2(97.2, 68.4), 1.4, Color("c04a72"))
			for k in 3:
				_dot(Vector2(95.2 + k * 1.9, 52.6 - (1.1 if k == 1 else 0.0)), 0.7, Color("8a4fc0"))
		2:  # content, lost in the flower she is holding
			var shade := Color("ee8f62")
			_kind_eye(left + Vector2(0.2, 0.6), 2.75, -1.0, 0.78, Vector2(0.45, 0.2), shade)
			_kind_eye(right + Vector2(0.2, 0.6), 2.2, 1.0, 0.78, Vector2(0.45, 0.2), shade)
			_kind_brow(left + Vector2(0.2, 0.6), 2.8, -1.0, 4.1, 0.6)
			_kind_brow(right + Vector2(0.2, 0.6), 2.3, 1.0, 4.1, 0.52)
			_kind_nose(Vector2(97.8, 65.2), 1.0)
			_kind_lips(Vector2(97.2, 69.0), 1.5, Color("d8503f"))
			for k in 3:
				_oval(Vector2(97.0, 51.6) + Vector2((k - 1) * 0.9, absf(k - 1) * 0.4), Vector2(0.45, 1.1), (k - 1) * 0.5, Color("d98a1e"))
			return
		3:  # lost in the music: closed eyes, straight brows, bare forehead
			for eye: Array in [[left + Vector2(0, 1.0), 3.0], [right + Vector2(0, 1.0), 2.4]]:
				_ink([eye[0] + Vector2(-eye[1], -0.7), eye[0] + Vector2(0, 0.8), eye[0] + Vector2(eye[1], -0.5)], [0.3, 0.85, 0.3], HAIR)
				_kind_brow(eye[0], eye[1], -1.0 if eye[0].x < 96 else 1.0, 4.9, 0.6)
			_kind_lips(Vector2(97.0, 68.8), 1.2, Color("d0606a"))
	_kind_nose(Vector2(97.6, 65.0), 1.0)


func _wide_eye(at: Vector2, w: float, tall: float, look: float) -> void:
	_poly(_flow([at + Vector2(-w, 0.2), at + Vector2(0, -tall * 0.7), at + Vector2(w, 0), at + Vector2(0, tall * 0.55)], true, 4), Color("fffdf8"))
	_ink([at + Vector2(look, -tall * 0.3), at + Vector2(look, tall * 0.25)], [tall * 0.85, tall * 0.85], HAIR)
	_ink([at + Vector2(-w, 0.3), at + Vector2(-w * 0.2, -tall * 0.75), at + Vector2(w * 1.05, 0)], [0.3, 0.95, 0.4], HAIR)


func _mouth(at: Vector2, w: float, h: float, smile: float, color: Color) -> void:
	_oval(at, Vector2(w, h * 0.8), 0.0, color)
	_oval(at + Vector2(0, h * 0.8), Vector2(w * 0.7, h), 0.0, color.lightened(0.15))
	_ink([at + Vector2(-w, -smile), at + Vector2(0, h * 0.3), at + Vector2(w, -smile)], [0.1, 0.3, 0.1], Color("2a1016"))


func _head() -> void:
	_head_at(Vector2.ZERO, 0.0, 0)


func _updo() -> void:  # swept up from the nape, showing the neck
	_poly(_flow([Vector2(77, 47), Vector2(84, 37), Vector2(97, 36), Vector2(106, 45), Vector2(106, 58), Vector2(98, 62), Vector2(86, 69), Vector2(78, 66), Vector2(73, 57)], true), HAIR)


func _hair_behind(style: int) -> void:
	match style:
		0:
			_poly(_flow([Vector2(77, 47), Vector2(84, 36), Vector2(97, 36), Vector2(106, 45), Vector2(106, 59), Vector2(100, 67), Vector2(84, 74), Vector2(75, 67), Vector2(73, 57)], true), HAIR)
			_oval(Vector2(80, 33), Vector2(13, 9.5), -0.45, HAIR)
			_oval(Vector2(93, 28), Vector2(9.5, 8.5), 0.2, HAIR)
		1:  # two loops
			_updo()
			for loop: Array in [[Vector2(84, 40), Vector2(70, 28), Vector2(64, 12), Vector2(76, 6), Vector2(84, 20), Vector2(88, 38)], [Vector2(94, 38), Vector2(94, 20), Vector2(104, 6), Vector2(114, 14), Vector2(108, 30), Vector2(98, 40)]]:
				_brush(_flow(loop), [6.0, 5.2, 4.4, 4.4, 5.2, 6.0], INK_BLACK)
		2:  # a tall cloud of hair
			_updo()
			_poly(_flow([Vector2(80, 44), Vector2(76, 30), Vector2(82, 16), Vector2(94, 9), Vector2(105, 15), Vector2(104, 28), Vector2(102, 42)], true), HAIR)
		3:  # half up, the rest falling loose down her back
			_updo()
			_oval(Vector2(84, 32), Vector2(9.5, 7.5), -0.3, HAIR)
			_poly(_flow([Vector2(80, 50), Vector2(73, 58), Vector2(68, 84), Vector2(60, 112), Vector2(62, 140), Vector2(56, 160), Vector2(68, 154), Vector2(74, 134), Vector2(78, 106), Vector2(86, 84), Vector2(88, 66)], true), HAIR)


func _hair_on_top(style: int) -> void:
	if style == 0:
		_plum_pins()
		return
	for k in 4:
		_ink([Vector2(78 + k * 1.6, 61 - k * 2), Vector2(80 + k * 2, 49 - k), Vector2(90 + k, 40)], [0.1, 0.45, 0.1], Color("8f93a8", 0.55))
	_ink([Vector2(85.6, 66), Vector2(85.6, 70)], [0.4, 0.4], GOLD)
	_dot(Vector2(85.6, 71.4), 1.3, [Color("57a58c"), Color("e9b949"), Color("d8303a"), Color("f6f1e4")][style])
	match style:
		1:
			for at: Vector2 in [Vector2(85, 40), Vector2(97, 39)]:
				_brush(_flow([at + Vector2(-4, 1), at, at + Vector2(4, 0)]), [2.6, 3.0, 2.6], Color("7fb8a0"))
			for bud: Vector3 in [Vector3(91, 39, 4.6), Vector3(84, 42, 3.4), Vector3(98, 41, 3.2)]:
				_flower(Vector2(bud.x, bud.y), bud.z, bud.x, Color("c9a8ee"), Color("7a2a8c"))
			_ink([Vector2(76, 48), Vector2(68, 60), Vector2(70, 78), Vector2(64, 92)], [0.4, 1.4, 1.0, 0.2], Color("7fb8a0"))
		2:
			_ink([Vector2(82, 43), Vector2(92, 38), Vector2(103, 41)], [2.0, 3.4, 2.0], GOLD)
			for k in 5:  # a small crown of gold petals
				var x := 84.5 + k * 4.2
				_oval(Vector2(x, 37.4 + absf(k - 2) * 0.7), Vector2(1.3, 3.2 - absf(k - 2) * 0.5), (k - 2) * 0.22, GOLD.lightened(_luck.randf_range(0, 0.25)))
			_dot(Vector2(92.8, 38.6), 1.5, Color("d8303a"))
			for side: Array in [[Vector2(80, 26), Vector2(66, 22)], [Vector2(103, 24), Vector2(116, 18)]]:
				_ink(side, [1.2, 0.8], GOLD)
				for k in 5:
					_dot(side[1] + Vector2(0, 2 + k * 2.6), 0.8, Color("d8303a") if k % 2 else GOLD)
			for k in 3:
				_ink([Vector2(80 + k * 4, 30), Vector2(84 + k * 4, 18), Vector2(94 + k * 2, 13)], [0.1, 0.5, 0.1], Color("8f93a8", 0.55))
		3:
			_ink([Vector2(77, 38), Vector2(85, 37), Vector2(92, 36)], [2.4, 2.8, 2.0], Color("f6f1e4"))
			_ink([Vector2(77, 38), Vector2(68, 50), Vector2(66, 74), Vector2(56, 90)], [2.0, 2.4, 1.6, 0.3], Color("f6f1e4"))
			_ink([Vector2(74, 28), Vector2(97, 32)], [1.4, 1.0], Color("4f8a55"))
			for k in 6:
				_ink([Vector2(80 - k, 66 + k * 2), Vector2(72 - k * 0.8, 96), Vector2(66 - k * 0.6 + k, 138)], [0.1, 0.5, 0.1], Color("8f93a8", 0.4))


func _plum_pins() -> void:
	# sheen in the hair, a comb, pins and an earring
	for k in 4:
		_ink([Vector2(71 + k * 3, 35 - k), Vector2(78 + k * 2, 29 - k), Vector2(87 + k, 28)], [0.1, 0.5, 0.1], Color("8f93a8", 0.6))
		_ink([Vector2(78 + k * 1.6, 61 - k * 2), Vector2(80 + k * 2, 49 - k), Vector2(90 + k, 40)], [0.1, 0.45, 0.1], Color("8f93a8", 0.55))
	_ink([Vector2(81, 42), Vector2(91, 38), Vector2(101, 38)], [2.6, 3.0, 2.4], GOLD)
	for k in 6:
		_dot(Vector2(83 + k * 3.4, 41.4 - sin(k * 0.6) * 2.6), 0.9, Color("c23a2c"))
	_ink([Vector2(68, 43), Vector2(62, 46)], [1.2, 0.8], GOLD)
	for k in 4:
		_dot(Vector2(62, 48 + k * 2.6), 0.9, Color("57a58c"))
	_ink([Vector2(85.6, 66), Vector2(85.6, 70)], [0.4, 0.4], GOLD)
	_dot(Vector2(85.6, 71.4), 1.3, Color("57a58c"))
	var pink: Color = [Color("f3a0b4"), Color("d9c4f0"), Color("f7cf5a"), Color("f6f1e4")][which]
	for k in 9:  # a peony in her hair
		_oval(Vector2(76, 40) + Vector2.from_angle(TAU * k / 9) * 5.0, Vector2(3.6, 2.8), TAU * k / 9, pink.darkened(0.08 * (k % 3)))
	for k in 6:
		_oval(Vector2(76, 40) + Vector2.from_angle(TAU * k / 6 + 0.3) * 2.4, Vector2(2.4, 1.9), TAU * k / 6, pink.lightened(0.25))
	_dot(Vector2(76, 40), 1.3, GOLD)


func _neck_and_collar(at: Vector2) -> void:  # `at` is where the head was moved
	_poly(_flow(_moved([Vector2(86, 68), Vector2(95, 68), Vector2(95, 78), Vector2(99, 84), Vector2(90, 90), Vector2(82, 84), Vector2(86, 78)], at), true), SKIN)
	[_beads, _beads, _dance_vest, _long_vest][which].call(at)


## The orchid lady's: a scalloped collar hung with beads, and a front opening.
func _beads(at: Vector2) -> void:
	_line(_moved([Vector2(91, 94), Vector2(91, 108), Vector2(90, 120)], at), 0.8)
	for k in 3:
		_dot(Vector2(91, 102 + k * 6) + at, 1.1, GOLD)
	for k: int in [0, 4, 1, 3, 2]:
		var out := Vector2.from_angle(lerpf(PI * 0.95, PI * 0.05, k / 4.0))
		var side := out.orthogonal()
		var heart := Vector2(90.5, 80) + at
		var petal := [heart + side * 4, heart + out * 8 + side * 6, heart + out * 17 + side * 3.4, heart + out * 17 - side * 3.4, heart + out * 8 - side * 6, heart - side * 4]
		_wash(petal, Color("f4eefc"), Color("8f6fd0"))
		_line(petal, 0.9, _deep)
		for bead in 3:
			_dot(heart + out * 18 + Vector2(0, 1.6 + bead * 2.1), 0.8, Color("57a58c") if bead < 2 else GOLD)
	_strip(_moved([Vector2(83, 81), Vector2(91, 86), Vector2(99, 80)], at), [2.4, 2.8, 2.4], _deep)


## The dancer's: a short red waistcoat, gold-edged, under a heavy gold necklace.
func _dance_vest(at: Vector2) -> void:
	# a short jacket, open down the front over her pale blouse
	_line(_moved([Vector2(91, 94), Vector2(90.6, 106), Vector2(91, 122)], at), 0.6, Color("b5762a"))
	for side: Array in [[Vector2(82, 85), Vector2(86.4, 92), Vector2(88.4, 104), Vector2(86, 118), Vector2(79, 119), Vector2(75.6, 102), Vector2(77.4, 90)], [Vector2(100, 85), Vector2(96, 92), Vector2(93.8, 104), Vector2(96.4, 118), Vector2(102, 117), Vector2(106, 101), Vector2(104, 89)]]:
		var panel := _moved(side, at)
		_wash(panel, Color("ee7a52"), Color("b8262e"))
		var front: Array = panel.slice(0, 5)
		_strip(front, [1.8, 2.2, 2.0, 2.2, 1.6], Color("f3cb62"))
		_line(_moved(front, Vector2(0.9 if side[0].x < 90 else -0.9, 0.3)), 0.5, Color("8a3a18"))
	for spot: Vector3 in [Vector3(81.5, 101, 0.2), Vector3(82.6, 111, 1.3), Vector3(100.4, 99, 2.2), Vector3(99.6, 109.6, 0.8)]:
		for k in 5:
			var way := spot.z + TAU * k / 5
			_oval(Vector2(spot.x, spot.y) + at + Vector2.from_angle(way) * 1.3, Vector2(1.1, 0.55), way, Color("f7cf5a", 0.9))
	# gold collar and a jade drop
	_strip(_moved([Vector2(82.6, 82), Vector2(91, 89.4), Vector2(99.6, 81)], at), [2.0, 2.8, 2.0], GOLD)
	for k in 7:
		var x := (k - 3) * 2.5 + _luck.randf_range(-0.2, 0.2)
		_dot(Vector2(91 + x, 92.6 - absf(x) * 0.72) + at, 0.75, Color("c8273f") if k % 2 else GOLD)
	_oval(Vector2(91, 96) + at, Vector2(1.2, 1.8), 0.0, Color("3fa08c"))


## The flautist's: a long dark waistcoat with a stand-up collar and knotted buttons.
func _long_vest(at: Vector2) -> void:
	for side: Array in [[Vector2(82, 84), Vector2(77, 92), Vector2(77, 110), Vector2(75, 134), Vector2(70, 172), Vector2(84, 176), Vector2(89.5, 134), Vector2(90, 104), Vector2(90, 90)], [Vector2(99, 83), Vector2(104, 91), Vector2(104, 110), Vector2(104, 134), Vector2(109, 170), Vector2(97, 176), Vector2(92, 134), Vector2(91.4, 104), Vector2(91.4, 90)]]:
		var panel := _moved(side, at)
		_wash(panel, Color("2f7f82"), Color("0c3b4a"))
		_line(panel, 0.9)
	for k in 7:
		_oval(Vector2(77 + (k % 2) * 25, 112 + k * 8.5) + at, Vector2(1.8, 0.8), 0.7 - (k % 2) * 1.4, Color("a9dcc8", 0.9))
	_strip(_moved([Vector2(84, 80), Vector2(91, 84), Vector2(98, 79)], at), [6, 6, 6], Color("f1f4e8"))
	_line(_moved([Vector2(84, 77.4), Vector2(91, 81.2), Vector2(98, 76.4)], at), 0.7)
	_line(_moved([Vector2(84, 83.2), Vector2(91, 87), Vector2(98, 82)], at), 0.7)
	for y: float in [94.0, 103.0, 112.0]:
		_strip(_moved([Vector2(86.5, y), Vector2(95, y)], at), [1.3, 1.3], Color("f1f4e8"))
		_dot(Vector2(90.8, y) + at, 1.3, GOLD)


func _pattern(count: int, spot: Callable) -> void:
	# sprigs and loose petals woven in the silk, gathered here and sparse there, no two the same
	var pale := Color(_pale.lerp(Color.WHITE, 0.45), 0.7)
	for i in int(count * 0.7):
		var at: Vector2 = spot.call(_luck.randf(), _luck.randf_range(-1.0, 1.0))
		var big := _luck.randf_range(0.6, 1.5)
		var way := _luck.randf() * TAU
		if ink_layer:
			continue
		if _luck.randf() < 0.45:  # a curving sprig with a few leaves
			var stem := [at, at + Vector2.from_angle(way) * 3.4 * big, at + Vector2.from_angle(way + _luck.randf_range(-0.9, 0.9)) * 6.6 * big]
			_stroke(_flow(stem), [0.2, 0.55, 0.1], pale)
			for k in _luck.randi_range(2, 5):
				var from: Vector2 = (stem[0] as Vector2).lerp(stem[2], _luck.randf_range(0.2, 1.0))
				var out := way + _luck.randf_range(0.5, 1.2) * (1.0 if k % 2 else -1.0)
				_oval(from + Vector2.from_angle(out) * 1.2 * big, Vector2(1.4, 0.55) * big, out, pale)
		else:  # an open blossom, or one losing its petals
			for k in _luck.randi_range(2, 5):
				var out := way + k * 1.26 + _luck.randf_range(-0.2, 0.2)
				_oval(at + Vector2.from_angle(out) * 1.35 * big, Vector2(1.25, 0.8) * big * _luck.randf_range(0.7, 1.1), out, pale)


## Seated on a garden rock, one hand to her potted orchid.
func _orchid_lady() -> void:
	var by := Vector2(-22, 32)
	# the rock
	var rock := [Vector2(20, 184), Vector2(34, 166), Vector2(60, 160), Vector2(92, 164), Vector2(100, 190), Vector2(96, 222), Vector2(84, 240), Vector2(30, 240), Vector2(16, 216)]
	_wash(rock, Color("a9b4b8"), Color("4c5a66"))
	for line: Array in [[Vector2(20, 184), Vector2(34, 166), Vector2(56, 161)], [Vector2(34, 180), Vector2(28, 206), Vector2(40, 236)], [Vector2(18, 200), Vector2(18, 222), Vector2(32, 240)]]:
		_ink(line, [0.4, 2.2, 0.4], INK_BLACK)
	# the orchid in its pot, on a low stand
	_wash([Vector2(137, 196), Vector2(171, 196), Vector2(166, 218), Vector2(160, 226), Vector2(148, 226), Vector2(142, 218)], Color("8fc0c8"), Color("2b6a86"))
	_strip([Vector2(136, 196), Vector2(154, 198), Vector2(172, 196)], [5.0, 5.0], Color("3f7f98"))
	_ink([Vector2(136, 194), Vector2(142, 218), Vector2(149, 226), Vector2(160, 226)], [0.3, 1.2, 0.4])
	_strip([Vector2(134, 230), Vector2(154, 231), Vector2(175, 230)], [5, 5], Color("6b4329"))
	for x: float in [139.0, 169.0]:
		_strip([Vector2(x, 231), Vector2(x, 243)], [3, 2.4], Color("6b4329"))
	var green := Color("3f7a45")
	for leaf: Array in [[Vector2(152, 196), Vector2(144, 160), Vector2(126, 138)], [Vector2(153, 196), Vector2(154, 150), Vector2(170, 118)], [Vector2(156, 196), Vector2(168, 166), Vector2(186, 158)], [Vector2(150, 196), Vector2(140, 178), Vector2(122, 176)], [Vector2(155, 196), Vector2(162, 172), Vector2(180, 188)]]:
		_ink(leaf, [1.6, 4.0, 0.3], green.lerp(Color("86b05c"), _luck.randf() * 0.6))
	_ink([Vector2(153, 196), Vector2(148, 150), Vector2(154, 100)], [1.2, 1.1, 0.5], Color("6b9a55"))
	for spot: Vector3 in [Vector3(154, 98, 6.4), Vector3(145, 114, 5.8), Vector3(158, 122, 6.2), Vector3(146, 136, 5.0)]:
		for k in 5:
			var way := TAU * k / 5 - PI / 2
			_oval(Vector2(spot.x, spot.y) + Vector2.from_angle(way) * spot.z * 0.75, Vector2(spot.z * 0.75, spot.z * 0.33), way, Color("a678dc").lightened(0.3 * (k % 2)))
		_dot(Vector2(spot.x, spot.y), 1.8, Color("7a2a8c"))
	# skirt over her knees, falling to the ground and round the rock
	var skirt := [Vector2(54, 150), Vector2(78, 148), Vector2(106, 152), Vector2(126, 164), Vector2(128, 186), Vector2(122, 214), Vector2(130, 238), Vector2(98, 244), Vector2(66, 241), Vector2(36, 246), Vector2(8, 243), Vector2(34, 230), Vector2(58, 214), Vector2(58, 182)]
	_robe(skirt, _light, _deep)
	_fold([Vector2(76, 158), Vector2(104, 164), Vector2(112, 196), Vector2(108, 240)])
	_fold([Vector2(66, 160), Vector2(86, 176), Vector2(88, 210), Vector2(76, 240)])
	_fold([Vector2(116, 166), Vector2(122, 184), Vector2(118, 212), Vector2(122, 238)])
	_fold([Vector2(64, 190), Vector2(66, 214), Vector2(50, 232), Vector2(26, 241)])
	_pattern(24, func(t: float, side: float) -> Vector2: return Vector2(90 + side * 24, lerpf(168, 236, t)))
	# far arm resting on the rock
	_robe(_moved([Vector2(76, 88), Vector2(62, 98), Vector2(52, 120), Vector2(44, 136), Vector2(48, 152), Vector2(66, 150), Vector2(80, 128)], by + Vector2(4, 0)), _pale, _light)
	# body, leaning a little
	_robe(_moved([Vector2(78, 84), Vector2(90, 80), Vector2(104, 86), Vector2(107, 102), Vector2(102, 121), Vector2(77, 122), Vector2(75, 102)], by), _pale, _light)
	_neck_and_collar(by)
	_strip([Vector2(54, 150), Vector2(68, 153), Vector2(82, 150)], [8, 8, 8], Color("f0d9a0"))
	_strip([Vector2(54, 150), Vector2(68, 153), Vector2(82, 150)], [2, 2, 2], Color("2f7f78"))
	for tail: Array in [[Vector2(74, 154), Vector2(92, 172), Vector2(94, 200)], [Vector2(74, 154), Vector2(86, 180), Vector2(82, 206)]]:
		_ink(tail, [1.6, 1.8, 0.8], Color("2f7f78"))
	_head_at(by, 0.12, 1, true)
	# near arm reaching to the flower
	_hand(Vector2(127, 141), -0.25)
	var sleeve := [Vector2(78, 118), Vector2(90, 122), Vector2(104, 138), Vector2(122, 136), Vector2(126, 146), Vector2(122, 166), Vector2(110, 186), Vector2(98, 180), Vector2(90, 160), Vector2(78, 142)]
	_robe(sleeve, _pale, _light)
	_ink([Vector2(122, 136), Vector2(126, 148), Vector2(121, 168), Vector2(110, 186)], [2.4, 3.6, 3.6, 2.4], _deep)
	_ink([Vector2(88, 130), Vector2(102, 148), Vector2(118, 146)], [0.1, 1.0, 0.2])
	_ink([Vector2(96, 150), Vector2(106, 160), Vector2(108, 180)], [0.1, 1.0, 0.2])
	# a black ribbon slipping off the rock
	_brush(_flow([Vector2(46, 140), Vector2(26, 150), Vector2(14, 172), Vector2(26, 196), Vector2(14, 222), Vector2(22, 236)], false, 14), [0.6, 5.0, 3.4, 5.6, 3.6, 0.4], INK_BLACK)


## Dancing under the autumn moon, her water sleeves in the air.
func _moon_dancer() -> void:
	var by := Vector2(2, 14)
	_dot(Vector2(118, 66), 47, Color("fbe9a8"))
	for k in 5:
		_dot(Vector2(118, 66) + Vector2.from_angle(k * 2.2) * (14 + k * 5), 5.0 + k, Color("f3d988"))
	# the sleeve flung up behind her, one long ribbon of silk
	var high := [Vector2(48, 60), Vector2(30, 34), Vector2(44, 10), Vector2(80, 8), Vector2(104, 18), Vector2(136, 8), Vector2(168, 22)]
	_silk(high, [7, 13, 9, 14, 8, 12, 1])
	# skirt, spinning out
	var skirt := [Vector2(80, 142), Vector2(104, 140), Vector2(122, 164), Vector2(148, 186), Vector2(180, 204), Vector2(170, 226), Vector2(134, 238), Vector2(100, 243), Vector2(62, 242), Vector2(20, 246), Vector2(4, 232), Vector2(34, 214), Vector2(62, 186)]
	_robe(skirt, _light, _deep)
	for fold: Array in [[Vector2(86, 148), Vector2(74, 184), Vector2(48, 216), Vector2(18, 238)], [Vector2(90, 148), Vector2(86, 190), Vector2(72, 238)], [Vector2(96, 148), Vector2(104, 192), Vector2(106, 240)], [Vector2(100, 146), Vector2(120, 186), Vector2(140, 234)], [Vector2(103, 146), Vector2(134, 184), Vector2(172, 214)]]:
		_fold(fold)
	_pattern(30, func(t: float, side: float) -> Vector2: return Vector2(92 + side * lerpf(12, 62, t * t), lerpf(160, 234, t)))
	_ink([Vector2(4, 232), Vector2(20, 246), Vector2(62, 242), Vector2(110, 243), Vector2(168, 227)], [0.3, 2.0, 0.8, 2.0, 0.2])
	# raised arm
	_robe([Vector2(82, 100), Vector2(68, 96), Vector2(56, 80), Vector2(52, 60), Vector2(43, 62), Vector2(44, 84), Vector2(54, 106), Vector2(72, 120), Vector2(82, 118)], _pale, _light)
	_ink([Vector2(43, 62), Vector2(48, 58), Vector2(53, 60)], [3.4, 3.6, 3.4], _deep)
	# body
	_robe(_moved([Vector2(78, 84), Vector2(90, 80), Vector2(104, 85), Vector2(107, 101), Vector2(101, 124), Vector2(79, 126), Vector2(75, 102)], by), _pale, _light)
	_neck_and_collar(by)
	_strip([Vector2(79, 137), Vector2(92, 141), Vector2(105, 136)], [11, 11, 11], Color("c23a2c"))
	_strip([Vector2(79, 137), Vector2(92, 141), Vector2(105, 136)], [3, 3, 3], GOLD)
	for tail: Array in [[Vector2(100, 142), Vector2(116, 166), Vector2(112, 194), Vector2(130, 214)], [Vector2(99, 142), Vector2(108, 172), Vector2(98, 204)]]:
		_ink(tail, [1.4, 3.0, 2.0, 0.5], Color("c23a2c"))
	_head_at(by, 0.2, 2)
	# the other arm out, its sleeve streaming down
	_silk([Vector2(146, 118), Vector2(160, 134), Vector2(156, 160), Vector2(172, 178), Vector2(166, 200)], [7, 12, 8, 11, 1])
	_robe([Vector2(102, 99), Vector2(114, 104), Vector2(132, 106), Vector2(148, 99), Vector2(153, 110), Vector2(138, 120), Vector2(120, 124), Vector2(106, 120)], _pale, _light)
	_ink([Vector2(148, 99), Vector2(152, 104), Vector2(153, 111)], [3.4, 3.6, 3.4], _deep)
	_ink([Vector2(108, 108), Vector2(124, 113), Vector2(142, 108)], [0.1, 1.0, 0.2])
	# a great chrysanthemum in her hand, bright against the moon's edge
	var stem := [Vector2(152, 116), Vector2(157, 100), Vector2(156, 78)]
	_strip(stem, [2.0, 2.0, 1.8], Color("3f7a45"))
	_line(stem, 0.7)
	for leaf: Array in [[Vector2(156, 96), Vector2(166, 90), Vector2(178, 96)], [Vector2(157, 102), Vector2(147, 94), Vector2(139, 96)], [Vector2(156, 90), Vector2(148, 82), Vector2(144, 84)]]:
		_strip(leaf, [0.8, 8.0, 0.4], Color("4c8a4f"))
		_line(leaf, 0.6)
	_hand(Vector2(150, 104), -0.7, 1.05)
	_mum(Vector2(156, 69), 18)
	for i in 14:
		_oval(Vector2(_luck.randf_range(8, 182), _luck.randf_range(30, 200)), Vector2(2.2, 0.9), _luck.randf() * PI, Color("e58a1e"))


## Playing a bamboo flute in the grove, her hair loose.
func _flute_player() -> void:
	var by := Vector2(-12, 10)
	for cane: Array in [[164.0, 4.6, 0.55], [178.0, 3.4, 0.3], [150.0, 2.8, 0.22]]:  # the grove, paler further off
		var tint := _pale.lerp(Color("2f6b45"), cane[2])
		var x: float = cane[0]
		var y := 246.0 + _luck.randf_range(-12, 4)
		var bend := _luck.randf_range(-0.8, 1.4)
		var joint := 0
		while y > 2.0:  # every joint its own length
			var long := _luck.randf_range(24, 48)
			var lean := bend * joint + _luck.randf_range(-0.5, 0.5)
			_strip([Vector2(x + lean, y), Vector2(x + lean + _luck.randf_range(-0.4, 0.8), y - long * 0.5), Vector2(x + lean + bend, y - long + 1.8)], [cane[1] * 1.18, cane[1], cane[1] * 1.15], tint.darkened(_luck.randf_range(0, 0.14)))
			y -= long
			joint += 1
		for i in 9:
			var from := Vector2(x + 3, _luck.randf_range(14, 120))
			var way := Vector2.from_angle(_luck.randf_range(0.25, 1.1) if i % 2 else _luck.randf_range(2.0, 2.9)) * _luck.randf_range(14, 24)
			_ink([from, from + way * 0.5 + Vector2(0, -2), from + way], [0.3, 4.2, 0.1], tint.darkened(0.1 * (i % 3)))
	# a straight, quiet skirt with a train
	var skirt := [Vector2(66, 132), Vector2(92, 130), Vector2(100, 160), Vector2(104, 200), Vector2(112, 236), Vector2(84, 243), Vector2(50, 242), Vector2(12, 246), Vector2(6, 238), Vector2(36, 226), Vector2(54, 196), Vector2(62, 160)]
	_robe(skirt, _light, _deep)
	for fold: Array in [[Vector2(72, 140), Vector2(68, 184), Vector2(50, 222), Vector2(18, 241)], [Vector2(79, 140), Vector2(78, 190), Vector2(70, 239)], [Vector2(86, 138), Vector2(90, 190), Vector2(92, 239)]]:
		_fold(fold)
	_pattern(20, func(t: float, side: float) -> Vector2: return Vector2(79 - t * 6 + side * lerpf(12, 26, t), lerpf(150, 236, t)))
	_ink([Vector2(6, 238), Vector2(14, 246), Vector2(50, 242), Vector2(84, 243), Vector2(112, 236)], [0.3, 1.8, 0.7, 1.8, 0.2])
	# body, with a long sleeveless over-robe open at the front
	_robe(_moved([Vector2(78, 84), Vector2(90, 80), Vector2(104, 86), Vector2(107, 102), Vector2(103, 122), Vector2(77, 124), Vector2(75, 102)], by), _pale, _light)
	_neck_and_collar(by)
	_strip([Vector2(65, 132), Vector2(79, 135), Vector2(92, 131)], [7, 7, 7], Color("f6f1e4"))
	_ink([Vector2(80, 137), Vector2(82, 160), Vector2(78, 186)], [1.2, 1.0, 1.4], Color("d8a531"))
	_brush(_flow([Vector2(78, 186), Vector2(78, 189), Vector2(78, 198)]), [3.0, 3.0, 1.0], Color("d8a531"))
	_dot(Vector2(80.6, 160), 3.4, Color("8fd0a8"))
	_head_at(by, 0.10, 3, true)
	# sleeves hang from both raised hands
	_robe([Vector2(92, 98), Vector2(108, 104), Vector2(126, 92), Vector2(132, 100), Vector2(133, 128), Vector2(124, 146), Vector2(112, 138), Vector2(100, 122)], _pale.lerp(_light, 0.3), _light)
	_ink([Vector2(126, 92), Vector2(132, 102), Vector2(132, 128), Vector2(124, 146)], [2.0, 3.2, 3.2, 2.2], _deep)
	_hand(Vector2(124, 91.5), -0.5, 0.9)
	# the flute
	_strip([Vector2(80, 80.6), Vector2(112, 85.2), Vector2(152, 91)], [3.6, 3.6, 3.4], Color("a9793c"))
	_ink([Vector2(80, 82.3), Vector2(112, 86.9), Vector2(152, 92.7)], [0.6, 0.6, 0.6])
	for k in 5:
		_dot(Vector2(108 + k * 7, 84.4 + k * 1.0), 0.7, Color("3b2412"))
	for at: Vector2 in [Vector2(146, 90.1), Vector2(97, 83)]:
		_strip([at, at + Vector2(2.4, 0.4)], [4.0, 4.0], Color("c23a2c"))
	_ink([Vector2(151, 92), Vector2(154, 107), Vector2(150, 122)], [0.8, 0.8, 2.6], Color("c23a2c"))
	_hand(Vector2(102, 91.5), -0.75, 0.9)
	var near := [Vector2(84, 98), Vector2(92, 104), Vector2(99, 92), Vector2(106, 94), Vector2(112, 116), Vector2(108, 144), Vector2(96, 158), Vector2(88, 142), Vector2(82, 122)]
	_robe(near, _pale, _light)
	_ink([Vector2(106, 94), Vector2(111, 116), Vector2(107, 144), Vector2(96, 158)], [2.2, 3.6, 3.6, 2.2], _deep)
	_ink([Vector2(90, 110), Vector2(98, 124), Vector2(96, 150)], [0.1, 1.1, 0.2])
	_brush(_flow([Vector2(64, 128), Vector2(48, 142), Vector2(46, 166), Vector2(28, 186), Vector2(30, 208), Vector2(14, 222)], false, 14), [0.6, 4.6, 3.2, 5.4, 3.4, 0.3], INK_BLACK)


func _flower_held() -> void:
	var stem := Color("6b4329") if which == 0 else Color("3f7a45")
	match which:
		0:  # plum branch
			_ink([Vector2(135, 104), Vector2(143, 84), Vector2(140, 62), Vector2(154, 42), Vector2(152, 24)], [2.4, 2.6, 2.0, 1.4, 0.6], stem)
			_ink([Vector2(142, 64), Vector2(130, 54), Vector2(126, 42)], [1.6, 1.1, 0.5], stem)
			_ink([Vector2(150, 48), Vector2(164, 44), Vector2(170, 34)], [1.4, 1.0, 0.4], stem)
			for spot: Vector3 in [Vector3(141, 62, 7), Vector3(127, 44, 6), Vector3(154, 40, 7.5), Vector3(168, 37, 5.5), Vector3(151, 25, 5), Vector3(133, 55, 4)]:
				_flower(Vector2(spot.x, spot.y), spot.z, spot.x, Color("f2809c"), Color("b3123f"))
		1:  # orchid
			for leaf: Array in [[Vector2(140, 98), Vector2(146, 66), Vector2(166, 44)], [Vector2(140, 98), Vector2(136, 64), Vector2(120, 44)], [Vector2(140, 98), Vector2(150, 76), Vector2(174, 70)]]:
				_ink(leaf, [2.0, 3.0, 0.3], stem)
			_ink([Vector2(140, 98), Vector2(142, 62), Vector2(148, 30)], [1.2, 1.0, 0.5], Color("6b9a55"))
			for spot: Vector2 in [Vector2(148, 30), Vector2(139, 44), Vector2(150, 54)]:
				for k in 5:
					_oval(spot + Vector2.from_angle(TAU * k / 5 - PI / 2) * 4.6, Vector2(4.6, 1.9), TAU * k / 5 - PI / 2, Color("b18be0").lightened(0.12 * (k % 2)))
				_dot(spot, 1.6, Color("7a2a8c"))
		2:  # chrysanthemum
			_ink([Vector2(138, 102), Vector2(145, 78), Vector2(148, 48)], [1.8, 1.6, 1.4], stem)
			for leaf: Array in [[Vector2(145, 76), Vector2(158, 72), Vector2(166, 78)], [Vector2(146, 66), Vector2(134, 62), Vector2(126, 66)]]:
				_ink(leaf, [0.6, 6.0, 0.4], stem)
			for ring in 4:
				for k in 18 - ring * 3:
					var way := Vector2.from_angle(TAU * (k + ring * 0.5) / (18 - ring * 3))
					_oval(Vector2(148, 42) + way * (13.0 - ring * 3.4), Vector2(5.0 - ring * 0.7, 1.7), way.angle(), Color("e08a1c").lerp(Color("ffe07a"), ring / 3.0).darkened(0.08 * (k % 2)))
			_dot(Vector2(148, 42), 2.0, Color("b85a12"))
		3:  # bamboo
			for cane: Array in [[Vector2(136, 106), Vector2(147, 78), Vector2(152, 24)]]:
				_ink(cane, [2.4, 2.4, 1.6], stem)
			for leaf: Array in [[Vector2(152, 26), Vector2(164, 30), Vector2(176, 42)], [Vector2(152, 28), Vector2(140, 26), Vector2(126, 34)], [Vector2(151, 44), Vector2(164, 48), Vector2(174, 60)], [Vector2(150, 48), Vector2(138, 48), Vector2(124, 58)], [Vector2(152, 24), Vector2(158, 18), Vector2(170, 16)], [Vector2(149, 62), Vector2(160, 68), Vector2(166, 78)], [Vector2(152, 26), Vector2(146, 34), Vector2(144, 46)]]:
				_ink(leaf, [0.5, 4.6, 0.2], stem.lerp(Color("8cc06a"), _luck.randf() * 0.6))


## A full chrysanthemum: rings of curling petals, each edged with ink.
func _mum(at: Vector2, big: float) -> void:
	for ring in 6:
		var n := 21 - ring * 3
		var reach := big * (1.0 - ring * 0.155)
		for k in n:
			var way := TAU * (k + ring * 0.5) / n + _luck.randf_range(-0.1, 0.1)
			var out := Vector2.from_angle(way)
			var long := reach * _luck.randf_range(0.84, 1.08)
			var curl := _luck.randf_range(-0.16, 0.16)
			var tone := Color("d9661a").lerp(Color("ffdf74"), clampf(ring / 5.0 + _luck.randf_range(-0.2, 0.2), 0, 1))
			var petal := [at + out * reach * 0.22, at + out.rotated(0.13 + curl * 0.4) * long * 0.68, at + out.rotated(curl) * long, at + out.rotated(-0.13 + curl * 0.4) * long * 0.68]
			_poly(_flow(petal, true, 4), tone)
			if _luck.randf() < 0.7:  # only a touch of line along one side
				_line([petal[0], petal[1], petal[2]] if k % 2 else [petal[2], petal[3], petal[0]], 0.42, Color("9c4a12"))
	_glow(at, big * 0.2, Color("b85a14"))


