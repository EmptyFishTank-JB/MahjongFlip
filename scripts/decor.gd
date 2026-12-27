extends Control
## Holiday decorations on the tabletop, and lucky coins all year: figures
## standing among the menu's tiles. The figures are pictures rendered by
## tools/make_decor.py from the angle the table is seen at, each turned its own way.

const Lights := preload("res://scripts/decor_lights.gd")
const PICTURES := {
	"tree": preload("res://assets/decor/tree.png"), "snowman": preload("res://assets/decor/snowman.png"),
	"house": preload("res://assets/decor/house.png"), "gift": preload("res://assets/decor/gift.png"),
	"cane": preload("res://assets/decor/cane.png"), "bauble": preload("res://assets/decor/bauble.png"),
	"pumpkin": preload("res://assets/decor/pumpkin.png"), "ghost": preload("res://assets/decor/ghost.png"),
	"cauldron": preload("res://assets/decor/cauldron.png"), "hat": preload("res://assets/decor/hat.png"),
	"stone": preload("res://assets/decor/stone.png"), "corn": preload("res://assets/decor/corn.png"),
	"hand": preload("res://assets/decor/hand.png"),
	"coin": preload("res://assets/decor/coin.png"), "coins": preload("res://assets/decor/coins.png"),
	"coin_2": preload("res://assets/decor/coin_2.png"), "coin_3": preload("res://assets/decor/coin_3.png"),
	"coin_4": preload("res://assets/decor/coin_4.png"), "coins_2": preload("res://assets/decor/coins_2.png"),
}
## Figures for each holiday, biggest first, with half the width of each in inches.
const PIECES := {
	"christmas": [["tree", 1.18], ["house", 0.92], ["snowman", 0.88], ["gift", 0.70], ["bauble", 0.56], ["cane", 0.62]],
	"halloween": [["pumpkin", 1.02], ["hand", 0.98], ["ghost", 0.92], ["cauldron", 0.90], ["hat", 0.82], ["stone", 0.76], ["corn", 0.52]],
}
## The ones small enough to stand beside the mat during a game.
const SMALL := {
	"christmas": [["snowman", 0.80], ["gift", 0.66], ["cane", 0.60]],
	"halloween": [["pumpkin", 0.80], ["hand", 0.76], ["ghost", 0.76], ["corn", 0.54]],
}
## Lucky coins, out all year on the menu and during a game.
## Each is turned its own way.
const COINS := [["coins", 0.98], ["coin_2", 0.46], ["coin_3", 0.42], ["coin", 0.44]]
const HOLIDAY_COINS := [["coins_2", 0.80], ["coin_3", 0.42]]  # fewer, to leave room for tiles
const SMALL_COINS := [["coin_4", 0.50], ["coin_3", 0.44]]
const FRAMES := 12.0  # a second, plenty for twinkling

static var holiday := ""

var figures: Array = []  # name, middle, half its width
var _glows: Array = []  # place, radius, colour
var _webs := false
var _time := 0.0
var _halo: GradientTexture2D


## Which holiday it is on this date, if any.
static func on(date: Dictionary) -> String:
	return {12: "christmas", 10: "halloween"}.get(int(date.month), "")


func _init() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	_halo = GradientTexture2D.new()
	_halo.gradient = fade
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1.0, 0.5)


func _process(delta: float) -> void:
	if holiday == "" or not is_visible_in_tree():
		return
	var before := int(_time * FRAMES)
	_time += delta
	if int(_time * FRAMES) != before:
		queue_redraw()


## What to stand on the table now, biggest first.
static func pieces(menu: bool) -> Array:
	var coins: Array = COINS if menu else SMALL_COINS
	if menu and holiday != "":
		coins = HOLIDAY_COINS
	return (PIECES if menu else SMALL).get(holiday, []) + coins


## Starts over, for a new layout. `menu` is whether it's behind the menu.
func clear(menu: bool) -> void:
	figures.clear()
	_glows.clear()
	_webs = menu and holiday == "halloween"
	queue_redraw()


## Stands a figure with its middle at `at` on the screen.
func place(figure: String, at: Vector2, half: float) -> void:
	figures.append([figure, at, half])
	for spot: Array in Lights.SPOTS.get(figure, []):
		_glows.append([at + Vector2(spot[0], spot[1]) * half, spot[2] * half, Color(spot[3])])
	queue_redraw()


func _draw() -> void:
	if _webs:
		for corner: Vector2 in [Vector2(0, 0), Vector2(size.x, 0)]:
			_web(corner, 1.0 if corner.x == 0.0 else -1.0)
	for figure: Array in figures:
		draw_texture_rect(PICTURES[figure[0]], Rect2(figure[1] - Vector2.ONE * figure[2], Vector2.ONE * figure[2] * 2.0), false)
	for i in _glows.size():
		var glow: Array = _glows[i]
		var flicker := 0.62 + 0.22 * sin(_time * 7.0 + i * 2.1) + 0.16 * sin(_time * 12.7 + i * 5.3)
		_glow(glow[0], glow[1], Color(glow[2], 0.42 * flicker))


func _glow(at: Vector2, radius: float, color: Color) -> void:
	draw_texture_rect(_halo, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false, color)


func _web(corner: Vector2, side: float) -> void:
	var thread := Color(0.92, 0.94, 1.0, 0.42)
	var ways: Array[Vector2] = []
	for i in 6:
		ways.append(Vector2(side, 1) * Vector2.from_angle(PI / 2 * i / 5.0) * [1.0, 0.84, 0.95, 0.80, 0.92, 1.0][i])
		draw_line(corner, corner + ways[i] * 190.0, thread, 2.0, true)
	for ring: float in [44.0, 78.0, 112.0, 146.0, 176.0]:
		for i in 5:
			var from := corner + ways[i] * ring
			var to := corner + ways[i + 1] * ring
			var bend := (from + to) / 2.0 + (corner - (from + to) / 2.0) * 0.14
			var last := from
			for step in range(1, 9):
				var t := step / 8.0
				var next := from.lerp(bend, t).lerp(bend.lerp(to, t), t)
				draw_line(last, next, thread, 1.8, true)
				last = next
	if side < 0.0:  # with a little spider
		var at := corner + Vector2(-122, 158 + 7.0 * sin(_time * 0.9))
		draw_line(corner + ways[2] * 112.0, at, thread, 1.8, true)
		for leg in 8:
			var out := Vector2.from_angle((-0.75 + (leg % 4) * 0.5) + (PI if leg > 3 else 0.0))
			draw_polyline(PackedVector2Array([at, at + out * 13 + Vector2(0, -6), at + out * 21 + Vector2(0, 4)]), Color("0d0b10"), 2.4, true)
		draw_circle(at + Vector2(0, 3), 9.5, Color("17131c"), true, -1.0, true)
		draw_circle(at + Vector2(0, -7), 6.0, Color("17131c"), true, -1.0, true)
		for x: float in [-2.4, 2.4]:
			draw_circle(at + Vector2(x, -8), 1.6, Color("ff5a3a"), true, -1.0, true)
