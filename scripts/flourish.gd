extends Control
## Small celebrations drawn over everything: sparkles for a match, a shower for
## a finished game. They clean up after themselves and never block a tap.

const Fireworks := preload("res://scripts/fireworks.gd")
const PIECES := {
	"star": preload("res://assets/table/star.png"), "petal": preload("res://assets/table/petal.png"),
	"bamboo": preload("res://assets/table/bamboo.png"), "maple": preload("res://assets/table/maple.png"),
	"flake": preload("res://assets/table/flake.png"), "coin": preload("res://assets/table/coin.png"),
	"lantern": preload("res://assets/table/lantern.png"), "butterfly": preload("res://assets/table/butterfly.png"),
	"paper": preload("res://assets/table/paper.png"), "spark": preload("res://assets/table/spark.png"),
	"bubble": preload("res://assets/table/bubble.png"),
}
const PARTY := [Color("ff5a5a"), Color("ffc93c"), Color("4fd18b"), Color("5ab4ff"), Color("d98bff")]
## What bursts from a match. `pull` is down, or up when negative.
const BURSTS := {
	"None": {}, "Stars": {"piece": "star"},
	"Petals": {"piece": "petal", "pull": 260.0, "seconds": 1.3, "spin": 200.0, "late": 0.9},
	"Coins": {"piece": "coin", "pull": 700.0, "seconds": 1.1, "spin": 260.0, "late": 1.0},
	"Lanterns": {"piece": "lantern", "amount": 7, "pull": -330.0, "seconds": 1.6, "size": 1.15, "late": 0.9},
	"Fireworks": {},  # see fireworks.gd
	"Confetti": {"piece": "paper", "amount": 26, "pull": 420.0, "seconds": 1.4, "spin": 420.0, "size": 0.8, "late": 1.0, "colors": PARTY},
	"Butterflies": {"piece": "butterfly", "amount": 8, "pull": -160.0, "seconds": 1.6, "spin": 40.0, "late": 0.9},
	"Bubbles": {"piece": "bubble", "amount": 14, "pull": -240.0, "seconds": 1.5, "late": 1.0},
	"Snowflakes": {"piece": "flake", "pull": 120.0, "seconds": 1.4, "spin": 120.0, "late": 0.8},
}
## Which piece each choice of season drops.
const SEASONS := {"": "petal", "spring": "petal", "summer": "bamboo", "autumn": "maple", "winter": "flake"}

static var season := ""

var burst := "Stars"


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


## A burst over a matched tile, in the chosen style.
func sparkle(at: Vector2) -> void:
	if burst == "None":
		return
	if burst == "Fireworks":
		var radius := minf(size.x, size.y) * 0.17
		var wait := 0.16 * get_children().filter(func(other: Node) -> bool: return other is Fireworks).size()
		var top := Vector2(randf_range(-60, 60), -radius * 1.25)
		_fireworks().launch(at, (at + top).clamp(Vector2.ONE * radius, size - Vector2.ONE * radius), radius, wait)
		return
	var style: Dictionary = BURSTS[burst]
	var made := _particles(style.piece, style.get("amount", 14), style.get("seconds", 0.9))
	made.position = at
	made.explosiveness = style.get("at_once", 0.95)
	made.spread = 180.0
	made.initial_velocity_min = 90.0
	made.initial_velocity_max = 330.0
	made.damping_min = 180.0
	made.damping_max = 260.0
	made.gravity = Vector2(0, style.get("pull", 980.0 if burst == "Stars" else 0.0))
	var big: float = style.get("size", 1.0)
	made.scale_amount_min = 0.35 * big
	made.scale_amount_max = 0.85 * big
	if style.has("spin"):
		made.angle_max = 360.0 if style.spin > 0.0 else 0.0
		made.angular_velocity_min = -style.spin
		made.angular_velocity_max = style.spin
	if style.has("colors"):
		var mix := Gradient.new()
		mix.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		mix.offsets = range(style.colors.size()).map(func(n: int) -> float: return n / float(style.colors.size()))
		mix.colors = style.colors
		made.color_initial_ramp = mix
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 0.3))
	shrink.add_point(Vector2(0.2, 1))
	if style.has("late"):  # stay big for longer
		shrink.add_point(Vector2(0.65, style.late))
	shrink.add_point(Vector2(1, 0))
	made.scale_amount_curve = shrink
	made.emitting = true


func shower() -> void:
	if burst == "None":
		return
	if burst == "Fireworks":  # a whole show
		var show := _fireworks()
		show.night = 0.0  # the results behind are dark already, and have to stay readable
		var most := minf(size.x, size.y)
		for i in 15:
			var last := i > 10  # the finale goes up together
			var wait := 3.3 + (i - 11) * 0.09 if last else i * 0.29 + randf_range(0.0, 0.1)
			var to := Vector2(size.x * (fposmod(i * 0.382 + 0.2, 0.8) + 0.1), size.y * randf_range(0.14, 0.42))
			show.launch(Vector2(lerpf(to.x, size.x / 2.0, 0.3), size.y + 20.0), to, most * (0.27 if last else randf_range(0.17, 0.24)), wait, i % 5)
		return
	var fall := _particles(SEASONS[season], 80, 5.0)
	drift(fall, size)
	fall.initial_velocity_min = size.y / 6.0
	fall.initial_velocity_max = size.y / 3.5
	fall.emitting = true


func clear() -> void:
	for old in get_children():
		old.queue_free()


func _fireworks() -> Fireworks:
	var made := Fireworks.new()
	add_child(made)
	return made


func _particles(piece: String, amount: int, seconds: float) -> CPUParticles2D:
	var made := CPUParticles2D.new()
	made.texture = PIECES[piece]
	made.amount = amount
	made.lifetime = seconds
	made.one_shot = true
	made.emitting = false
	made.finished.connect(made.queue_free)
	add_child(made)
	return made


## Sets particles to flutter down from above an area this big.
static func drift(fall: CPUParticles2D, area: Vector2) -> void:
	fall.position = Vector2(area.x / 2.0, -60)
	fall.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fall.emission_rect_extents = Vector2(area.x / 2.0, 10)
	fall.direction = Vector2(0.25, 1)
	fall.spread = 18.0
	fall.gravity = Vector2(0, 20)
	fall.angle_max = 360.0
	fall.angular_velocity_min = -90.0
	fall.angular_velocity_max = 90.0
	fall.scale_amount_min = 0.35
	fall.scale_amount_max = 0.75
