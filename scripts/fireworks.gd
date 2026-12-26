extends Control
## Fireworks: rockets climb with a trail of sparks, flash and burst into shells of
## glowing sparks. Every spark's path is worked out from its age, so its streak is
## just the same path a moment earlier. A patch of night behind each shell lets the
## light show up on a pale mat.

const CLIMB := 0.42  # seconds for a rocket to go up
const DRAG := 2.7  # how quickly the air stops a spark
const FALL := 150.0  # pull down, pixels per second squared
const STREAK := 5  # pieces in each streak
const GOLD := Color("ffc24a")
const WHITE := Color("fff6dc")
const COLORS := [Color("ff4338"), Color("ffb01f"), Color("3fe07a"), Color("3d9bff"), Color("c95cff"), Color("ff5fb0"), Color("35e3e0")]
enum { PEONY, WILLOW, RING, CRACKLE, PALM }

static var _halo: GradientTexture2D

var night := 0.8  # how dark it gets behind them
var _shells: Array[Dictionary] = []
var _time := 0.0
var _until := 0.0
var _chance := RandomNumberGenerator.new()
var _lights := Control.new()  # adds to what's behind it, like real light


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_lights.mouse_filter = MOUSE_FILTER_IGNORE
	_lights.material = CanvasItemMaterial.new()
	_lights.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lights.draw.connect(_draw_lights)
	add_child(_lights)
	if _halo == null:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.22, 0.55, 1.0])
		fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0)])
		_halo = GradientTexture2D.new()
		_halo.gradient = fade
		_halo.width = 128
		_halo.height = 128
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)


## Sends a rocket up from `from`, to burst at `to` with sparks about `radius` out.
func launch(from: Vector2, to: Vector2, radius: float, wait := 0.0, kind := -1) -> void:
	kind = _chance.randi_range(PEONY, PALM) if kind < 0 else kind
	var color: Color = COLORS[_chance.randi() % COLORS.size()]
	var second: Color = COLORS[(COLORS.find(color) + _chance.randi_range(2, 5)) % COLORS.size()]
	var shell := {from = from, to = to, start = wait, radius = radius, kind = kind, color = color, sparks = [], bend = _chance.randf_range(-22, 22), life = 1.25}
	match kind:
		PEONY:  # a round ball, with another colour inside
			_ball(shell, 64, 1.0, color, 0.9, 0.09)
			_ball(shell, 26, 0.5, second, 0.75, 0.07)
		WILLOW:  # long gold streaks that droop
			shell.life = 1.8
			_ball(shell, 58, 0.95, GOLD, 1.6, 0.30)
		RING:
			var lean := _chance.randf_range(-0.5, 0.5)
			var narrow := _chance.randf_range(0.35, 0.6)
			for i in 40:
				_spark(shell, (Vector2.from_angle(TAU * i / 40.0) * Vector2(1.0, narrow)).rotated(lean) * 1.08, color, 0.95, 0.08)
			_ball(shell, 34, 0.55, second, 0.85, 0.08)
		CRACKLE:  # every spark ends in a white pop
			shell.life = 1.5
			_ball(shell, 52, 1.0, color, 0.85, 0.12)
			for spark: Dictionary in shell.sparks:
				spark.pop = _chance.randf() < 0.6
		PALM:  # a few thick fronds
			shell.life = 1.6
			for i in 13:
				var way := Vector2.from_angle(TAU * i / 13.0 + _chance.randf_range(-0.1, 0.1))
				for strand in 4:
					_spark(shell, way.rotated(_chance.randf_range(-0.05, 0.05)) * _chance.randf_range(0.85, 1.08), color.lerp(GOLD, 0.35), 1.35, 0.24)
			_ball(shell, 20, 0.4, WHITE, 0.6, 0.06)
	_shells.append(shell)
	_until = maxf(_until, wait + CLIMB + shell.life + 0.35)


## Sparks spread over a ball, seen from the front.
func _ball(shell: Dictionary, amount: int, reach: float, color: Color, life: float, streak: float) -> void:
	for i in amount:
		var height := 1.0 - 2.0 * (i + 0.5) / amount
		var around := i * 2.39996 + _chance.randf_range(-0.12, 0.12)
		var flat := Vector2(cos(around) * sqrt(1.0 - height * height), height)
		_spark(shell, flat * reach * _chance.randf_range(0.93, 1.05), color, life * _chance.randf_range(0.82, 1.12), streak)


func _spark(shell: Dictionary, way: Vector2, color: Color, life: float, streak: float) -> void:
	shell.sparks.append({speed = way * shell.radius * DRAG, color = color, life = life, streak = streak, beat = _chance.randf() * TAU, pop = false})


func _process(delta: float) -> void:
	_time += delta
	if _time > _until:
		queue_free()
		return
	queue_redraw()
	_lights.queue_redraw()


func _where(shell: Dictionary, spark: Dictionary, age: float) -> Vector2:
	var slowed := (1.0 - exp(-DRAG * age)) / DRAG
	return shell.to + spark.speed * slowed + Vector2(0, FALL * age * age * 0.5)


func _climbing(shell: Dictionary, t: float) -> Vector2:
	var eased := 1.0 - pow(1.0 - t, 1.7)
	return shell.from.lerp(shell.to, eased) + Vector2(shell.bend * sin(t * PI), 0)


func _glow(on: Control, at: Vector2, radius: float, color: Color) -> void:
	on.draw_texture_rect(_halo, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false, color)


## The night behind each shell.
func _draw() -> void:
	for shell in _shells:
		var age: float = _time - shell.start - CLIMB * 0.5
		if age < 0.0:
			continue
		var dark := smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(shell.life * 0.35, shell.life * 0.95, age))
		for layer in 2:  # twice, so the middle is properly dark
			_glow(self, shell.to + Vector2(0, shell.radius * 0.12), shell.radius * (2.3 - layer * 0.5), Color(0.01, 0.015, 0.07, night * dark))


func _draw_lights() -> void:
	var lines := PackedVector2Array()
	var tints := PackedColorArray()
	var heads: Array = []
	for shell in _shells:
		var age: float = _time - shell.start
		if age < 0.0:
			continue
		if age < CLIMB + 0.18:
			_rocket(shell, age)
		age -= CLIMB
		if age < 0.0:
			continue
		if age < 0.30:  # the flash
			var fade := pow(1.0 - age / 0.30, 2.0)
			_glow(_lights, shell.to, shell.radius * (0.7 + age * 3.0), Color(shell.color.lerp(Color.WHITE, 0.55), 0.8 * fade))
			_glow(_lights, shell.to, shell.radius * 0.35, Color(1, 1, 1, fade))
		for spark: Dictionary in shell.sparks:
			if age > spark.life:
				if spark.pop and age < spark.life + 0.22 + 0.1 * sin(spark.beat):
					var pop: float = (age - spark.life) / 0.25
					var at := _where(shell, spark, spark.life)
					heads.append([at, 17.0 * (1.0 - pop * 0.5), Color(1, 0.97, 0.85, maxf(0.0, 1.0 - pop))])
					for i in 5:
						var out := Vector2.from_angle(spark.beat + TAU * i / 5.0)
						lines.append(at + out * 6.0 * pop)
						lines.append(at + out * (8.0 + 16.0 * pop))
						tints.append(Color(1, 0.95, 0.75, maxf(0.0, 1.0 - pop)))
				continue
			var spent: float = age / spark.life
			var glow := 1.0 - pow(spent, 2.6)
			if spent > 0.55:  # twinkling as it dies
				glow *= 0.62 + 0.38 * sin(_time * 38.0 + spark.beat)
			var color: Color = WHITE.lerp(spark.color, smoothstep(0.0, 0.10, spent)).lerp(Color("d9481c"), 0.55 * smoothstep(0.7, 1.0, spent))
			var last := _where(shell, spark, age)
			var opened := smoothstep(0.0, 0.12, age)  # not one white blob at the start
			heads.append([last, 15.0 - 5.0 * spent, Color(color.lerp(Color.WHITE, 0.25), glow * opened)])
			for step in STREAK:
				var before: float = age - spark.streak * (step + 1) / STREAK
				if before < 0.0:
					break
				var next := _where(shell, spark, before)
				lines.append(last)
				lines.append(next)
				tints.append(Color(color, glow * opened * 0.85 * (1.0 - step / float(STREAK))))
				last = next
	if not lines.is_empty():
		_lights.draw_multiline_colors(lines, tints, 4.4, true)
	for head: Array in heads:
		_glow(_lights, head[0], head[1], head[2])


func _rocket(shell: Dictionary, age: float) -> void:
	var t := minf(age / CLIMB, 1.0)
	var fade := 1.0 - maxf(0.0, age - CLIMB) / 0.18
	for i in 16:  # sparks shed on the way up
		var shed := t - i * 0.035
		if shed <= 0.0:
			break
		var at := _climbing(shell, shed)
		var old := i / 16.0
		at += Vector2(sin(i * 12.9 + shell.bend) * 9.0 * old, 26.0 * old * old)
		_glow(_lights, at, 9.0 * (1.0 - old * 0.6), Color(GOLD.lerp(Color("ff6a1f"), old), (1.0 - old) * 0.9 * fade))
	if age < CLIMB:
		_glow(_lights, _climbing(shell, t), 20.0, Color(1, 0.95, 0.8, 1))
