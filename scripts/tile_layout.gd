extends RefCounted
## Tosses tiles at random, then pushes them apart until they all lie flat.
## Units: 100 per inch, so the 17" x 21" mat is 1700 x 2100.

const MAT := Vector2(1700, 2100)
const TILE := Vector2(95, 125)
const GAP := 6.0  # target space between tiles
const MAX_STEPS := 1500
const NEIGHBOUR_REFRESH := 10


## Returns one Vector3 per tile: x, y (from the mat's top left) and rotation.
static func generate(count: int, rng: RandomNumberGenerator) -> Array[Vector3]:
	var pos: Array[Vector2] = []
	var rot: Array[float] = []
	for i in count:
		pos.append(Vector2(rng.randf() * MAT.x, rng.randf() * MAT.y))
		rot.append(rng.randf_range(-PI, PI))
	var half := (TILE + Vector2(GAP, GAP)) / 2.0
	var reach := half.length() * 2.0 + 60.0
	var pairs: Array[Vector2i] = []
	for step in MAX_STEPS:
		if step % NEIGHBOUR_REFRESH == 0:
			pairs.clear()
			for a in count:
				for b in range(a + 1, count):
					if pos[a].distance_squared_to(pos[b]) < reach * reach:
						pairs.append(Vector2i(a, b))
		var worst := 0.0
		for pair in pairs:
			var push := separation(pos[pair.x], rot[pair.x], pos[pair.y], rot[pair.y], half)
			if push != Vector2.ZERO:
				worst = maxf(worst, push.length())
				pos[pair.x] -= push * 0.5
				pos[pair.y] += push * 0.5
		for i in count:
			var c := absf(cos(rot[i]))
			var s := absf(sin(rot[i]))
			var extent := Vector2(c * half.x + s * half.y, s * half.x + c * half.y)
			pos[i] = pos[i].clamp(extent, MAT - extent)
		# Overlap within the gap is invisible, so stop well inside it. Only trust
		# this on a step whose neighbour list was just rebuilt.
		if step % NEIGHBOUR_REFRESH == 0 and worst < GAP * 0.3:
			break
	var out: Array[Vector3] = []
	for i in count:
		out.append(Vector3(pos[i].x, pos[i].y, rot[i]))
	return out


## Shortest move of B that stops it overlapping A, or zero if they don't overlap.
static func separation(pa: Vector2, ra: float, pb: Vector2, rb: float, half: Vector2) -> Vector2:
	var d := pb - pa
	var ax := Vector2.from_angle(ra)
	var bx := Vector2.from_angle(rb)
	var ay := ax.orthogonal()
	var by := bx.orthogonal()
	var least := INF
	var best := Vector2.ZERO
	for axis: Vector2 in [ax, ay, bx, by]:
		var along := d.dot(axis)
		var overlap := (
			half.x * (absf(ax.dot(axis)) + absf(bx.dot(axis)))
			+ half.y * (absf(ay.dot(axis)) + absf(by.dot(axis)))
			- absf(along)
		)
		if overlap <= 0.0:
			return Vector2.ZERO
		if overlap < least:
			least = overlap
			best = axis * overlap * (1.0 if along >= 0.0 else -1.0)
	return best
