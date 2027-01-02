extends Control
## Decorations at the ends of a menu button, counting its players with the 1 to 4 of
## a suit from the chosen tile faces, or with square spirals. The menu moves on to the next suit each time
## it's shown. The pictures are assets/table/tally*.png.

const SUITS := ["dots", "bamboo", "characters", "flowers", "knots"]  # the pictures' rows, then the spirals
const RED := Color("b3261e")
const CENTER := 58.0  # from the button's end
const REACH := 38.0  # the most a decoration takes either side of its center
const PAPER := Color("f8f3e4")  # the pictures' background

static var suit := randi() % SUITS.size()
static var faces := ""  # one of Looks.FACES

var count := 1
var _ink: CanvasItemMaterial
var _sheet: Texture2D  # kept, as drawing alone doesn't keep it loaded
var middle := 0.0  # how far down the button
var both_ends := true  # short buttons only have room on the left


static func next() -> void:
	suit = (suit + 1) % SUITS.size()


func _init(players: int) -> void:
	count = players
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Multiplied onto the button, so only the ink shows and the ivory stays the button's.
	var ink := CanvasItemMaterial.new()
	ink.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_ink = ink


static func picture() -> Texture2D:
	return load("res://assets/table/tally%s.png" % ("_" + faces if faces not in ["", "clear"] else ""))  # those two only differ in their numbers


func _draw() -> void:
	var clear := faces in preload("res://scripts/looks.gd").ONLY_BODY  # light paint on nothing, for dark buttons
	if (material == null) != clear or self_modulate == Color.WHITE and not clear:
		material = null if clear else _ink
		self_modulate = Color.WHITE if clear else Color(1.0 / PAPER.r, 1.0 / PAPER.g, 1.0 / PAPER.b)
	if SUITS[suit] == "knots":
		for right: bool in ([false, true] if both_ends else [false]):
			for i in count:
				_knot(Vector2(size.x - CENTER if right else CENTER, middle) + _spot(i) * 38, right)
		return
	_sheet = picture()
	var cell := _sheet.get_size() / 4.0
	for x: float in ([CENTER, size.x - CENTER] if both_ends else [CENTER]):
		var area := Rect2(Vector2(x, middle) - Vector2.ONE * REACH, Vector2.ONE * REACH * 2.0)
		draw_texture_rect_region(_sheet, area, Rect2(Vector2(count - 1, suit) * cell, cell))


## Up to two in a row, then a second row.
func _spot(i: int) -> Vector2:
	var in_row := mini(2, count - i / 2 * 2)
	return Vector2(i % 2 - (in_row - 1) / 2.0, i / 2 - (0.5 if count > 2 else 0.0))


func _knot(at: Vector2, mirrored: bool) -> void:
	var line := PackedVector2Array()
	for p: Vector2 in [Vector2(15, 15), Vector2(15, -15), Vector2(-15, -15), Vector2(-15, 15), Vector2(6, 15), Vector2(6, -6), Vector2(-6, -6), Vector2(-6, 6)]:
		line.append(at + Vector2(-p.x if mirrored else p.x, p.y))
	draw_polyline(line, RED, 4.0, true)
