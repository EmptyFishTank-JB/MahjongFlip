extends RefCounted
## The mat's decorated edge: a border in one of several styles, and a row of thread
## stitches outside it. Built as flat shapes lying just above the mat.

const INNER := 14.0  # the inner line
const KEY := 20.0  # where the spirals start
const TALL := 34.0
const WIDE := 46.0  # one spiral and the space after it
const LINE := 4.6
const BORDERS := {
	"None": "", "Mirrored pairs": "pairs", "Corner knots": "knots", "Clouds": "clouds", "Sea waves": "waves",
	"Bamboo": "bamboo", "Lucky coins": "coins", "Lattice": "lattice", "Greek key": "key",
	"Plum blossoms": "plum", "Rope": "rope", "Vine": "vine", "Stars": "stars", "Card suits": "suits", "Checkers": "checkers",
}
const STITCHES := {"None": "", "Simple": "simple", "Slanted": "slanted", "Double": "double", "Cross": "cross", "Braid": "braid", "Zigzag": "zigzag", "Chain": "chain", "Feather": "feather", "Blanket": "blanket", "Herringbone": "herringbone"}

static var style := ""
static var stitching := "simple"
static var shade := Color.BLACK  # the stitches' shadow
static var threads := []  # colors to take turns; empty for just the one

var _points := PackedVector3Array()
var _colors := PackedColorArray()


## How much of the mat's edge the trim takes up. Tiles may lie on top of it.
static func depth() -> float:
	if style == "":
		return 40.0
	return 70.0 if stitching == "" else 88.0


## `mat` is the area tiles lie in, `edge` how far the mat reaches past it and `unit` the 3D size of one layout unit.
static func build(mat: Vector2, edge: float, unit: float, gold: Color, thread: Color) -> ArrayMesh:
	var trim := new()
	var inset := Vector2.ONE * (depth() - edge)
	mat -= inset * 2.0  # what the trim goes around
	for turn in 4:  # each side in turn, drawn as if it were the top one
		var length := mat.x if turn % 2 == 0 else mat.y
		var origin: Vector2 = [Vector2.ZERO, Vector2(mat.x, 0), mat, Vector2(0, mat.y)][turn]
		if style != "":
			trim._side(Transform2D(turn * PI / 2, origin + inset), length, gold)
		if stitching != "":
			trim._seam(Transform2D(turn * PI / 2, origin + inset), length, thread)
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	for at in trim._points:
		points.append(at * unit)
		normals.append(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = trim._colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## One side runs from (0, 0) to (length, 0), with the trim above it (minus y).
func _side(place: Transform2D, length: float, gold: Color) -> void:
	var base := KEY + TALL  # the line the spirals hang from
	var gap := 8.0 if style == "knots" else -INNER  # the knots break the lines
	_line(place, [Vector2(gap, -INNER), Vector2(length - gap, -INNER)], gold, 3.0)
	if style == "key":
		_line(place, [Vector2(-base, -base), Vector2(length + base, -base)], gold)
		var count := int(length / WIDE) / 2 * 2  # even, so both halves mirror
		var step := length / count
		for i in count:
			_spiral(place, Vector2(i * step + (step - TALL) / 2, -base), i >= count / 2, gold)
		_spiral(place, Vector2(-base + 7.0, -base), false, gold)  # the corner's own
		return
	var rim := base + 7.0
	var rim_gap := -10.0 if style == "knots" else -rim
	_line(place, [Vector2(rim_gap, -rim), Vector2(length - rim_gap, -rim)], gold, 3.0)
	match style:
		"clouds": _clouds(place, length, gold)
		"waves": _waves(place, length, gold)
		"bamboo": _bamboo(place, length, gold)
		"coins": _coins(place, length, gold)
		"lattice": _lattice(place, length, gold)
		"plum": _plum(place, length, gold)
		"rope": _rope(place, length, gold)
		"vine": _vine(place, length, gold)
		"stars": _stars(place, length, gold)
		"suits": _suits(place, length, gold)
		"checkers": _checkers(place, length, gold)
		_: _pairs(place, length, gold)


func _clouds(place: Transform2D, length: float, gold: Color) -> void:
	var clouds := roundi(length / 122.0)
	var each := length / clouds
	for i in clouds:
		_cloud(place * Transform2D(0.0, Vector2((i + 0.5) * each, -KEY - 17.0)), 1.0, true, gold)
		if i > 0:
			_wisps(place, Vector2(i * each, -KEY - 17.0), gold)
	_cloud(place * Transform2D(-PI / 4, Vector2(-36, -36)), 0.72, false, gold)


## Rows of rounded waves, as on the hems of old robes.
func _waves(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 42.0)
	var each := length / count
	for i in count:
		_arcs(place, Vector2((i + 0.5) * each, -19), PI, TAU, gold)
	_arcs(place, Vector2(-19, -19), PI, PI * 1.5, gold, 1.7)


func _arcs(place: Transform2D, middle: Vector2, from: float, to: float, gold: Color, big := 1.0) -> void:
	for radius: float in [19.5, 12.5, 5.5]:
		var line := []
		for k in 13:
			line.append(middle + Vector2.from_angle(lerpf(from, to, k / 12.0)) * radius * Vector2(1, 1.0 if big > 1.0 else 1.45) * big)
		_curve(place, line, 3.6, gold)


## A cane along the edge with leaves at every other joint.
func _bamboo(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 86.0)
	var each := length / count
	for i in count:
		var a := i * each + 5.0
		var b := (i + 1) * each - 5.0
		for y: float in [-44.0, -30.0]:
			_curve(place, [Vector2(a, y), Vector2(a + 7, y + signf(y + 37) * -1.6), Vector2(b - 7, y + signf(y + 37) * -1.6), Vector2(b, y)], 3.4, gold)
		for x: float in [a, b]:
			_curve(place, [Vector2(x, -45), Vector2(x, -29)], 3.4, gold)
		if i % 2 == 1:
			var up := -1.0 if i % 4 == 1 else 1.0
			for tip: Vector2 in [Vector2(-24, 14), Vector2(4, 17), Vector2(27, 12)]:
				_leaf(place, Vector2(a - 5, -37 + up * 6), Vector2(a - 5 + tip.x, -37 + up * tip.y), 4.2, gold)
	_square(place, Vector2(-37, -37), 12.0, gold, 3.4)
	_disc(place, Vector2(-37, -37), 5.0, gold)
	_curve(place, [Vector2(-25, -37), Vector2(1, -37)], 3.4, gold)
	_curve(place, [Vector2(-37, -25), Vector2(-37, 1)], 3.4, gold)


## Old round coins with a square hole, on a cord.
func _coins(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 74.0)
	var each := length / count
	for i in count:
		_coin(place, Vector2((i + 0.5) * each, -37), gold)
	for i in count + 1:
		var from := maxf((i - 0.5) * each + 18.0, -19.0)
		var to := minf((i + 0.5) * each - 18.0, length + 19.0)
		for y: float in [-40.5, -33.5]:
			_curve(place, [Vector2(from, y), Vector2(to, y)], 2.6, gold)
	_coin(place, Vector2(-37, -37), gold)


func _coin(place: Transform2D, middle: Vector2, gold: Color) -> void:
	_ring(place, middle, 16.5, 4.4, gold)
	_square(place, middle, 5.5, gold, 3.2)
	for i in 4:
		_disc(place, middle + Vector2.from_angle(i * PI / 2) * 11.0, 1.6, gold)


## Diamonds and crosses, like a carved window screen.
func _lattice(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 54.0)
	var each := length / count
	for i in count:
		var middle := Vector2((i + 0.5) * each, -37)
		for part: Array in [[Vector2(each / 2, 18), 3.8], [Vector2(each / 4.6, 8), 3.0]]:
			var reach: Vector2 = part[0]
			_curve(place, [middle + Vector2(-reach.x, 0), middle + Vector2(0, -reach.y), middle + Vector2(reach.x, 0), middle + Vector2(0, reach.y), middle + Vector2(-reach.x, 0)], part[1], gold)
	for i in count + 1:
		_curve(place, [Vector2(i * each, -55), Vector2(i * each, -19)], 3.4, gold)
	_square(place, Vector2(-37, -37), 17.0, gold, 3.8)
	_curve(place, [Vector2(-54, -37), Vector2(-37, -54), Vector2(-20, -37), Vector2(-37, -20), Vector2(-54, -37)], 3.4, gold)


## Blossoms of two sizes along a bending twig.
func _plum(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 78.0)
	var each := length / count
	var twig := []
	for k in count * 8 + 1:
		twig.append(Vector2(k * each / 8.0, -37.0 + 6.0 * sin(k * PI / 8.0)))
	_curve(place, twig, 3.0, gold)
	_curve(place, [Vector2(-22, -37), Vector2(0, -37)], 3.0, gold)
	_curve(place, [Vector2(-37, -22), Vector2(-37, 0)], 3.0, gold)
	for i in count:
		_blossom(place, Vector2((i + 0.5) * each, -37.0 + (6.0 if i % 2 == 0 else -6.0)), 13.0 if i % 2 == 0 else 9.5, i * 0.7, gold)
		if i > 0:
			_leaf(place, Vector2(i * each - 7, -37), Vector2(i * each + 7, -49 if i % 2 else -25), 3.6, gold)
	_blossom(place, Vector2(-37, -37), 16.0, 0.3, gold)


func _blossom(place: Transform2D, at: Vector2, big: float, turn: float, gold: Color) -> void:
	for k in 5:
		var line := []
		var middle := at + Vector2.from_angle(turn + TAU * k / 5) * big * 0.62
		for j in 11:
			line.append(middle + Vector2.from_angle(turn + TAU * k / 5 - PI * 0.68 + PI * 1.36 * j / 10.0) * big * 0.42)
		_curve(place, line, 3.0, gold)
	_disc(place, at, big * 0.2, gold)


## Two cords twisted together, knotted at the corners.
func _rope(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 24.0)
	var each := length / count
	for i in range(-1, count + 1):
		var line := []
		for k in 9:
			var t := k / 8.0
			line.append(Vector2((i + t * 1.35) * each, -37.0 + 12.0 * cos(PI * t)))
		_curve(place, line, 5.4, gold)
	_ring(place, Vector2(-37, -37), 15.0, 5.0, gold)
	_ring(place, Vector2(-37, -37), 6.0, 4.0, gold)


## A stem that winds from side to side, curling where it turns.
func _vine(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 120.0) * 2
	var each := length / count
	var stem := []
	for k in count * 10 + 1:
		stem.append(Vector2(k * each / 10.0, -37.0 + 9.0 * sin(k * PI / 10.0)))
	_curve(place, stem, 3.4, gold)
	for i in count:
		var side := 1.0 if i % 2 == 0 else -1.0
		var root := Vector2((i + 0.5) * each, -37.0 + side * 9.0)
		var curl := []
		for k in 15:
			var t := k / 14.0
			curl.append(root + Vector2(4.0, -side * 9.0) + Vector2.from_angle(side * (PI * 0.6 - t * TAU * 0.95)) * lerpf(9.5, 2.5, t))
		_curve(place, curl, 2.8, gold)
		for lean: float in [-1.0, 1.0]:
			_leaf(place, root + Vector2(lean * 6, 0), root + Vector2(lean * 21, side * 7.0), 4.4, gold)
	_ring(place, Vector2(-37, -37), 7.0, 3.4, gold)
	for k in 4:
		_leaf(place, Vector2(-37, -37) + Vector2.from_angle(PI / 4 + k * PI / 2) * 9.0, Vector2(-37, -37) + Vector2.from_angle(PI / 4 + k * PI / 2) * 23.0, 5.0, gold)


## Stars big and small with dots between, like a night sky in a row.
func _stars(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 62.0)
	var each := length / count
	for i in count:
		_star(place, Vector2((i + 0.5) * each, -37), 16.0 if i % 2 == 0 else 10.0, gold)
		if i > 0:
			for dot: Vector2 in [Vector2(-7, 8), Vector2(0, -9), Vector2(8, 5)]:
				_disc(place, Vector2(i * each, -37) + dot, 2.2, gold)
	_star(place, Vector2(-37, -37), 19.0, gold)


func _star(place: Transform2D, at: Vector2, big: float, gold: Color) -> void:
	var rim := []
	for k in 10:
		rim.append(at + Vector2.from_angle(-PI / 2 + k * PI / 5) * big * (1.0 if k % 2 == 0 else 0.45))
	for k in 10:
		_triangle(place, at, rim[k], rim[(k + 1) % 10], gold, 0.4)


## Spades, hearts, clubs and diamonds in turn.
func _suits(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 52.0 / 4.0) * 4
	var each := length / count
	for i in count:
		_suit(place, Vector2((i + 0.5) * each, -37), i % 4, 12.0, gold)
		if i > 0:
			_disc(place, Vector2(i * each, -37), 2.4, gold)
	_square(place, Vector2(-37, -37), 17.0, gold, 3.4)
	_suit(place, Vector2(-37, -37), 3, 11.0, gold)


func _suit(place: Transform2D, at: Vector2, which: int, r: float, gold: Color) -> void:
	if which == 3:
		_triangle(place, at + Vector2(0, -r * 1.15), at + Vector2(r * 0.85, 0), at + Vector2(0, r * 1.15), gold, 0.4)
		_triangle(place, at + Vector2(0, -r * 1.15), at + Vector2(0, r * 1.15), at + Vector2(-r * 0.85, 0), gold, 0.4)
		return
	if which == 2:
		for lobe: Vector2 in [Vector2(0, -0.55), Vector2(-0.55, 0.2), Vector2(0.55, 0.2)]:
			_disc(place, at + lobe * r, r * 0.48, gold)
	else:
		var up := 1.0 if which == 0 else -1.0
		for side: float in [-1.0, 1.0]:
			_disc(place, at + Vector2(side * 0.46, 0.25 * up) * r, r * 0.5, gold)
		_triangle(place, at + Vector2(-0.93 * r, 0.1 * up * r), at + Vector2(0, -1.1 * up * r), at + Vector2(0.93 * r, 0.1 * up * r), gold, 0.4)
		_triangle(place, at + Vector2(-0.5 * r, 0.0), at + Vector2(0.5 * r, 0.0), at + Vector2(0, 0.6 * up * r), gold, 0.4)
	if which != 1:
		_triangle(place, at + Vector2(0, 0.0), at + Vector2(r * 0.38, r * 1.05), at + Vector2(-r * 0.38, r * 1.05), gold, 0.4)


func _checkers(place: Transform2D, length: float, gold: Color) -> void:
	var count := roundi(length / 24.0) * 2 + 1
	var each := length / count
	for i in count:
		for row in 3:
			if (i + row) % 2 == 0:
				var at := Vector2(i * each, -55.0 + row * 12.0)
				_triangle(place, at, at + Vector2(each, 0), at + Vector2(each, 12), gold, 0.4)
				_triangle(place, at, at + Vector2(each, 12), at + Vector2(0, 12), gold, 0.4)
	_square(place, Vector2(-37, -37), 16.0, gold, 3.8)
	_star(place, Vector2(-37, -37), 12.0, gold)


func _pairs(place: Transform2D, length: float, gold: Color) -> void:
	var base := KEY + TALL
	# spirals in pairs that face each other, with a space between the pairs
	var from := 16.0 if style == "knots" else 0.0
	var room := length - from * 2.0
	var both := TALL * 2.0 + 8.0
	var pairs := int(room / (both + 18.0))
	var part := room / pairs
	for i in pairs:
		var left := from + i * part + (part - both) / 2.0
		_spiral(place, Vector2(left, -base), false, gold)
		_spiral(place, Vector2(left + TALL + 8.0, -base), true, gold)
		_line(place, [Vector2(left, -base), Vector2(left + both, -base)], gold)
	if style == "knots":
		_square(place, Vector2(-39, -39), 22.0, gold)
		_square(place, Vector2(-14, -14), 19.0, gold)
		_square(place, Vector2(-39, -39), 11.0, gold, 3.4)
	else:
		_square(place, Vector2(-37, -37), TALL / 2.0, gold)
		_square(place, Vector2(-37, -37), 7.0, gold)


func _square(place: Transform2D, middle: Vector2, half: float, gold: Color, wide := LINE) -> void:
	var line := []
	for p: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		line.append(middle + p * half)
	_line(place, line, gold, wide)


## Two curls that meet in the middle, like the clouds on Chinese robes.
func _cloud(place: Transform2D, big: float, tails: bool, gold: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var line := []
		for k in 31:
			var t := k / 30.0
			var way := Vector2.from_angle(PI + t * TAU * 1.42) * lerpf(15.0, 3.0, pow(t, 0.85))
			line.append(Vector2(side * (15.0 + way.x), way.y + 1.0) * big)
		_curve(place, line, LINE, gold)
		if not tails:
			continue
		var tail := []  # sweeping out from under the curl
		for k in 9:
			var t := k / 8.0
			tail.append(Vector2(side * lerpf(15.0, 45.0, t), 16.0 - 9.0 * sin(t * PI * 0.5) * t) * big)
		_curve(place, tail, LINE * 0.8, gold)
	_curve(place, [Vector2(-3, 10) * big, Vector2(0, 15) * big, Vector2(3, 10) * big], LINE * 0.8, gold)


func _wisps(place: Transform2D, at: Vector2, gold: Color) -> void:
	_curve(place, [at + Vector2(-17, -8), at + Vector2(0, -10), at + Vector2(17, -8)], 3.4, gold)
	_curve(place, [at + Vector2(-9, 0), at + Vector2(9, 0)], 3.4, gold)


## A smooth line with round joints and ends.
func _curve(place: Transform2D, points: Array, wide: float, color: Color) -> void:
	for i in points.size():
		var at: Vector2 = points[i]
		for k in 8:
			_triangle(place, at, at + Vector2.from_angle(TAU * k / 8) * wide / 2, at + Vector2.from_angle(TAU * (k + 1) / 8) * wide / 2, color, 0.4)
		if i > 0:
			var before: Vector2 = points[i - 1]
			var out := (at - before).orthogonal().normalized() * wide / 2
			_triangle(place, before + out, at + out, at - out, color, 0.4)
			_triangle(place, before + out, at - out, before - out, color, 0.4)


func _spiral(place: Transform2D, at: Vector2, mirrored: bool, gold: Color) -> void:
	var line := []
	for p: Vector2 in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0.27), Vector2(0.29, 0.27), Vector2(0.29, 0.71), Vector2(0.68, 0.71), Vector2(0.68, 0.52)]:
		line.append(at + Vector2(1.0 - p.x if mirrored else p.x, p.y) * TALL)
	_line(place, line, gold)


func _seam(place: Transform2D, length: float, thread: Color) -> void:
	var seam := 27.0 if style == "" else 75.0
	var step := 34.0 if stitching in ["simple", "slanted", "double"] else 20.0
	var from := -seam + 9.0
	var to := length + seam - 9.0
	var count := roundi((to - from) / step)
	step = (to - from) / count
	for i in count:
		var middle := Vector2(from + (i + 0.5) * step, -seam)
		if not threads.is_empty():
			thread = threads[i % threads.size()]
		match stitching:
			"simple": _sewn(place, middle, Vector2(10.5, 0), 2.7, thread)
			"slanted": _sewn(place, middle, Vector2(10.5, -1.8), 3.1, thread)
			"double":
				_sewn(place, middle - Vector2(0, 4.5), Vector2(10.5, 0), 2.2, thread)
				_sewn(place, middle + Vector2(step / 2, 4.5), Vector2(10.5, 0), 2.2, thread)
			"cross":
				_sewn(place, middle, Vector2(5.5, 5.5), 2.0, thread)
				_sewn(place, middle, Vector2(5.5, -5.5), 2.0, thread, 0.14)
			"braid":
				_sewn(place, middle + Vector2(-step / 4, -2.2), Vector2(7.5, 4.0), 2.7, thread)
				_sewn(place, middle + Vector2(step / 4, 2.2), Vector2(7.5, -4.0), 2.7, thread, 0.14)
			"zigzag": _sewn(place, middle, Vector2(step * 0.46, 5.5 if i % 2 else -5.5), 2.3, thread, 0.07 * (i % 2))
			"chain":
				for side: float in [-1.0, 1.0]:
					_sewn(place, middle + Vector2(-2.0, side * 3.4), Vector2(step * 0.34, side * 1.6), 2.0, thread)
				_sewn(place, middle + Vector2(step * 0.38, 0), Vector2(1.4, 4.2), 1.9, thread, 0.14)
			"feather":
				_sewn(place, middle, Vector2(step * 0.44, 0), 2.1, thread)
				_sewn(place, middle + Vector2(-2, -4.6), Vector2(4.4, 3.6), 1.9, thread, 0.14)
				_sewn(place, middle + Vector2(-2, 4.6), Vector2(4.4, -3.6), 1.9, thread, 0.14)
			"blanket":
				_sewn(place, middle + Vector2(0, -5.0), Vector2(step * 0.47, 0), 2.2, thread)
				_sewn(place, middle + Vector2(0, 1.0), Vector2(0.01, 6.0), 2.2, thread, 0.14)
			"herringbone":
				_sewn(place, middle + Vector2(-step * 0.1, 0), Vector2(step * 0.52, 6.0), 2.0, thread, 0.14 * (i % 2))
				_sewn(place, middle + Vector2(step * 0.4, 0), Vector2(step * 0.52, -6.0), 2.0, thread, 0.28)


## One rounded stitch, with a shadow and a shine.
func _sewn(place: Transform2D, middle: Vector2, half: Vector2, thick: float, thread: Color, above := 0.0) -> void:
	_thread(place, middle + Vector2(0.8, 2.0), half * 1.06, thick + 0.4, shade, 0.40 + above)
	_thread(place, middle, half, thick, thread, 0.45 + above)
	_thread(place, middle + Vector2(-0.6, -0.8) * thick / 3.0, half * 0.72, thick * 0.3, thread.lightened(0.45), 0.50 + above)


func _thread(place: Transform2D, middle: Vector2, half: Vector2, thick: float, color: Color, height: float) -> void:
	var rim := []
	var lean := half.angle()
	for i in 12:
		var way := Vector2.from_angle(lean + PI / 2 + PI * (i % 6) / 5.0 + (PI if i > 5 else 0.0))
		rim.append(middle + (-half if i < 6 else half) + way * thick)
	for i in range(1, 11):
		_triangle(place, rim[0], rim[i], rim[i + 1], color, height)


## Straight pieces with square ends, so corners fill in.
func _line(place: Transform2D, points: Array, color: Color, wide := LINE) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var box := Rect2(a, Vector2.ZERO).expand(b).grow(wide / 2)
		var corner := Vector2(box.end.x, box.position.y)
		var other := Vector2(box.position.x, box.end.y)
		_triangle(place, box.position, corner, box.end, color, 0.4)
		_triangle(place, box.position, box.end, other, color, 0.4)


func _triangle(place: Transform2D, a: Vector2, b: Vector2, c: Vector2, color: Color, height: float) -> void:
	if (b - a).cross(c - a) < 0.0:  # always seen from above
		var swap := b
		b = c
		c = swap
	for p: Vector2 in [a, b, c]:
		var at := place * p
		_points.append(Vector3(at.x, height, at.y))
		_colors.append(color)


func _disc(place: Transform2D, at: Vector2, radius: float, color: Color) -> void:
	for k in 12:
		_triangle(place, at, at + Vector2.from_angle(TAU * k / 12) * radius, at + Vector2.from_angle(TAU * (k + 1) / 12) * radius, color, 0.4)


func _ring(place: Transform2D, at: Vector2, radius: float, wide: float, color: Color) -> void:
	var line := []
	for k in 25:
		line.append(at + Vector2.from_angle(TAU * k / 24) * radius)
	_curve(place, line, wide, color)


func _leaf(place: Transform2D, base: Vector2, tip: Vector2, wide: float, color: Color) -> void:
	var side := (tip - base).orthogonal().normalized() * wide
	var before := [base, base]
	for k in range(1, 9):
		var t := k / 8.0
		var out := side * sin(PI * t)
		var now := [base.lerp(tip, t) + out, base.lerp(tip, t) - out]
		_triangle(place, before[0], now[0], now[1], color, 0.4)
		_triangle(place, before[0], now[1], before[1], color, 0.4)
		before = now
