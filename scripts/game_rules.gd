extends RefCounted
## Pure game rules: no graphics, no timing.
##
## A turn is two picks. A pick is a face-down tile (which gets flipped up) or a
## tile that is already face-up, and it can't be taken back. A match is claimed.
## On a miss, only the tiles flipped during this turn go face-down again. The
## turn always passes, even after a match.

## Kinds: 0-8 dots, 9-17 bamboo, 18-26 characters, 27-30 winds,
## 31-33 dragons, 34-37 flowers, 38-41 seasons.
const FIRST_FLOWER := 34
const FIRST_SEASON := 38
const KIND_COUNT := 42

var kinds: Array[int] = []
var face_up: Array[bool] = []
var claimed_by: Array[int] = []  # -1 while the tile is on the mat
var player_count := 1
var current := 0
var turns := 0  # completed turns
var scores: Array[int] = []
var collected: Array[Array] = []  # per player, one kind per pair, in the order claimed
var used: Array[float] = []  # seconds each player has spent choosing
var limit := 0.0  # seconds each player gets, or 0 for no limit
var picks: Array[int] = []
var flipped: Array[int] = []  # picks that were face-down when picked


static func tile_name(kind: int) -> String:
	if kind < 9:
		return "%d Dots" % (kind + 1) if kind > 0 else "1 Dot"
	if kind < 18:
		return "%d Bamboo" % (kind - 8)
	if kind < 27:
		return "%d Characters" % (kind - 17) if kind > 18 else "1 Character"
	return [
		"East Wind", "South Wind", "West Wind", "North Wind",
		"Red Dragon", "Green Dragon", "White Dragon",
		"Plum Flower", "Orchid Flower", "Chrysanthemum Flower", "Bamboo Flower",
		"Spring Season", "Summer Season", "Autumn Season", "Winter Season",
	][kind - 27]


## Any flower matches any flower, and any season matches any season.
static func match_group(kind: int) -> int:
	if kind >= FIRST_SEASON:
		return FIRST_SEASON
	if kind >= FIRST_FLOWER:
		return FIRST_FLOWER
	return kind


## The half set has 72 tiles: one pair of each ordinary tile, two flowers and two seasons.
func start(players: int, rng: RandomNumberGenerator, half := false, time_limit := 0.0) -> void:
	limit = time_limit
	used.clear()
	player_count = clampi(players, 1, 4)
	current = 0
	turns = 0
	kinds.clear()
	face_up.clear()
	claimed_by.clear()
	scores.clear()
	collected.clear()
	picks.clear()
	flipped.clear()
	for kind in FIRST_FLOWER:
		for copy in (2 if half else 4):
			kinds.append(kind)
	for first: int in [FIRST_FLOWER, FIRST_SEASON]:
		var skip := rng.randi_range(0, 3)
		for i in (2 if half else 4):
			kinds.append(first + (skip + i) % 4)
	for i in range(kinds.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swapped := kinds[i]
		kinds[i] = kinds[j]
		kinds[j] = swapped
	for i in kinds.size():
		face_up.append(rng.randf() < 0.5)
		claimed_by.append(-1)
	for p in player_count:
		scores.append(0)
		used.append(0.0)
		collected.append([])


## Returns false if the tile can't be picked; nothing changes in that case.
func pick(tile: int) -> bool:
	if tile < 0 or tile >= kinds.size() or picks.size() >= 2:
		return false
	if claimed_by[tile] != -1 or tile in picks:
		return false
	picks.append(tile)
	if not face_up[tile]:
		face_up[tile] = true
		flipped.append(tile)
	return true


func turn_complete() -> bool:
	return picks.size() == 2


func is_match() -> bool:
	return turn_complete() and match_group(kinds[picks[0]]) == match_group(kinds[picks[1]])


## Ends the turn after two picks and passes to the next player.
func resolve() -> void:
	assert(turn_complete())
	if is_match():
		scores[current] += 1
		collected[current].append(kinds[picks[0]])
		for tile in picks:
			claimed_by[tile] = current
	else:
		for tile in flipped:
			face_up[tile] = false
	_pass_turn()


func _pass_turn() -> void:
	picks.clear()
	flipped.clear()
	turns += 1
	for step in player_count:
		current = (current + 1) % player_count
		if not is_out(current):
			return


## Out of time: this player's remaining turns are skipped, but they keep their pairs.
func is_out(player: int) -> bool:
	return limit > 0.0 and used[player] >= limit


## Adds thinking time. Returns true if that ends the current player's game; their
## unfinished turn is then undone and the next player is up.
func tick(seconds: float) -> bool:
	used[current] += seconds
	if not is_out(current) or turn_complete():
		return false
	used[current] = limit
	for tile in flipped:
		face_up[tile] = false
	_pass_turn()
	return true


func pair_count() -> int:
	return kinds.size() / 2


func is_cleared() -> bool:
	return pairs_claimed() == pair_count()


func pairs_claimed() -> int:
	var total := 0
	for s in scores:
		total += s
	return total


func is_over() -> bool:
	return is_cleared() or range(player_count).all(is_out)


## Every player tied for the highest score.
func winners() -> Array[int]:
	var out: Array[int] = []
	var best: int = scores.max()
	for p in player_count:
		if scores[p] == best:
			out.append(p)
	return out


func to_dict() -> Dictionary:
	return {
		"kinds": kinds, "face_up": face_up, "claimed_by": claimed_by,
		"player_count": player_count, "current": current, "turns": turns,
		"scores": scores, "picks": picks, "flipped": flipped,
		"collected": collected, "used": used, "limit": limit,
	}


func from_dict(d: Dictionary) -> void:
	kinds.assign(d.kinds)
	face_up.assign(d.face_up)
	claimed_by.assign(d.claimed_by)
	player_count = d.player_count
	current = d.current
	turns = d.turns
	scores.assign(d.scores)
	picks.assign(d.picks)
	flipped.assign(d.flipped)
	limit = d.get("limit", 0.0)
	used.assign(d.get("used", []))
	while used.size() < player_count:  # saves from before 0.4
		used.append(0.0)
	if d.has("collected"):
		collected.assign(d.collected)
	else:
		_rebuild_collected()


## Saves from before 0.2 didn't record the order pairs were claimed in.
func _rebuild_collected() -> void:
	collected.clear()
	for p in player_count:
		var mine: Array[int] = []
		for i in kinds.size():
			if claimed_by[i] == p:
				mine.append(kinds[i])
		mine.sort()
		var pairs := []
		for i in range(0, mine.size(), 2):
			pairs.append(mine[i])
		collected.append(pairs)
