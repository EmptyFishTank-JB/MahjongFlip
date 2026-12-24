extends Control
## Small celebrations drawn over everything: sparkles for a match, a shower for
## a finished game. They clean up after themselves and never block a tap.

const PIECES := {
	"star": preload("res://assets/table/star.png"), "petal": preload("res://assets/table/petal.png"),
	"bamboo": preload("res://assets/table/bamboo.png"), "maple": preload("res://assets/table/maple.png"),
	"flake": preload("res://assets/table/flake.png"),
}
## Which piece each choice of season drops.
const SEASONS := {"": "petal", "spring": "petal", "summer": "bamboo", "autumn": "maple", "winter": "flake"}

static var season := ""

var enabled := true


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func sparkle(at: Vector2) -> void:
	if not enabled:
		return
	var burst := _particles("star", 14, 0.9)
	burst.position = at
	burst.explosiveness = 0.95
	burst.spread = 180.0
	burst.initial_velocity_min = 90.0
	burst.initial_velocity_max = 330.0
	burst.damping_min = 180.0
	burst.damping_max = 260.0
	burst.scale_amount_min = 0.35
	burst.scale_amount_max = 0.85
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 0.3))
	shrink.add_point(Vector2(0.2, 1))
	shrink.add_point(Vector2(1, 0))
	burst.scale_amount_curve = shrink
	burst.emitting = true


func shower() -> void:
	if not enabled:
		return
	var fall := _particles(SEASONS[season], 80, 5.0)
	drift(fall, size)
	fall.initial_velocity_min = size.y / 6.0
	fall.initial_velocity_max = size.y / 3.5
	fall.emitting = true


func clear() -> void:
	for old in get_children():
		old.queue_free()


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
