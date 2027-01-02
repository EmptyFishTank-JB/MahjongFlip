extends SceneTree
## godot_console --headless --path . --script res://tests/run_tests.gd

const Rules := preload("res://scripts/game_rules.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Collection := preload("res://scripts/collection.gd")
const Tile := preload("res://scripts/tile_3d.gd")
const Scores := preload("res://scripts/scores.gd")

var failures := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func new_game(players: int, rng_seed := 1) -> Rules:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var g := Rules.new()
	g.start(players, rng)
	return g


## First unclaimed tile with this facing whose group equals / differs from `like`.
func find(g: Rules, up: bool, like := -1, same := true) -> int:
	for i in g.kinds.size():
		if g.claimed_by[i] != -1 or g.face_up[i] != up or i == like:
			continue
		if like == -1 or (Rules.match_group(g.kinds[i]) == Rules.match_group(g.kinds[like])) == same:
			return i
	return -1


func _init() -> void:
	test_set()
	test_miss_flips_back_only_new()
	test_invalid_picks()
	test_match_passes_turn()
	test_groups()
	test_collection_order()
	test_half_set()
	test_clock()
	test_stats()
	test_scores()
	test_names()
	test_glyphs()
	test_faces_fit()
	test_full_games()
	test_save_round_trip()
	test_layout()
	print("FAILED: %d" % failures if failures else "All tests passed")
	quit(1 if failures else 0)


func test_set() -> void:
	var g := new_game(4)
	check(g.kinds.size() == 144, "144 tiles")
	for k in Rules.KIND_COUNT:
		check(g.kinds.count(k) == (1 if k >= 34 else 4), "copies of kind %d" % k)
	check(true in g.face_up and false in g.face_up, "toss is mixed")


func test_miss_flips_back_only_new() -> void:
	var g := new_game(2)
	var up := find(g, true)
	var down := find(g, false, up, false)
	check(g.pick(up) and g.pick(down), "both picks accepted")
	check(g.face_up[down], "picked tile is revealed")
	g.resolve()
	check(g.face_up[up], "face-up tile stays up")
	check(not g.face_up[down], "flipped tile goes back down")
	check(g.current == 1 and g.turns == 1 and g.pairs_claimed() == 0, "miss passes the turn")


func test_invalid_picks() -> void:
	var g := new_game(2)
	var a := find(g, false)
	check(g.pick(a) and not g.pick(a), "can't pick the same tile twice")
	var b := find(g, false, a, false)
	var c := find(g, true)
	check(g.pick(b) and not g.pick(c), "no third pick")
	check(g.picks == [a, b], "picks are committed")


func test_match_passes_turn() -> void:
	var g := new_game(2)
	var a := find(g, true)
	g.pick(a)
	var b := find(g, false, a, true)
	if b == -1:
		b = find(g, true, a, true)
	g.pick(b)
	g.resolve()
	check(g.collected == [[g.kinds[a]], []], "one stack per pair, for the right player")
	check(g.scores == [1, 0] and g.claimed_by[a] == 0 and g.claimed_by[b] == 0, "pair claimed")
	check(g.current == 1, "no extra turn after a match")
	check(not g.pick(a), "claimed tile can't be picked")


func test_groups() -> void:
	check(Rules.match_group(34) == Rules.match_group(37), "flowers match")
	check(Rules.match_group(38) == Rules.match_group(41), "seasons match")
	check(Rules.match_group(37) != Rules.match_group(38), "flower is not a season")
	check(Rules.match_group(0) != Rules.match_group(1), "different dots differ")


func test_collection_order() -> void:
	check(Collection.cell(4, 5) == Vector2i(4, 0) and Collection.cell(5, 5) == Vector2i(0, 1), "5 wide: rows fill first")
	check(Collection.cell(24, 5) == Vector2i(4, 4) and Collection.cell(25, 5) == Vector2i(5, 0), "5 wide: 26th pair starts the next block")
	check(Collection.cell(19, 4) == Vector2i(3, 4) and Collection.cell(20, 4) == Vector2i(4, 0), "4 wide: 21st pair starts the next block")


func test_half_set() -> void:
	for s in 10:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var g := Rules.new()
		g.start(2, rng, true)
		var groups := {}
		for k in g.kinds:
			groups[Rules.match_group(k)] = groups.get(Rules.match_group(k), 0) + 1
		check(g.kinds.size() == 72 and g.pair_count() == 36 and groups.size() == 36, "half set has 72 tiles")
		check(groups.values().all(func(n: int) -> bool: return n == 2), "half set is all pairs")


func test_clock() -> void:
	var g := Rules.new()
	var rng := RandomNumberGenerator.new()
	g.start(3, rng, false, 10.0)
	check(not g.tick(4.0) and g.used == [4.0, 0.0, 0.0], "only the current player's clock runs")
	var a := find(g, false)
	g.pick(a)
	check(g.tick(7.0) and g.current == 1 and not g.face_up[a] and g.picks.is_empty(), "running out undoes the turn and passes")
	for turn in 2:
		g.pick(find(g, true))
		g.pick(find(g, false, g.picks[0], false))
		g.resolve()
	check(g.current == 1, "a player who is out is skipped")
	g.tick(10.0)
	check(g.current == 2 and not g.is_over(), "the last player plays on")
	g.tick(10.0)
	check(g.is_over() and not g.is_cleared(), "game ends when everyone is out")
	var old_save := new_game(2).to_dict()
	old_save.erase("used")
	old_save.erase("limit")
	g.from_dict(old_save)
	check(g.used == [0.0, 0.0] and g.limit == 0.0, "old saves load without a clock")


func test_stats() -> void:
	var g := new_game(1)
	g.tick(2.0)
	var a := find(g, true)
	while find(g, true, a) == -1:
		a = g.face_up.find(true, a + 1)
	g.pick(a)
	g.pick(find(g, true, a))
	g.resolve()  # turn 1: match without flipping
	check(g.stats[0].first_match == 1 and g.stats[0].flips == 0 and g.stats[0].first_flip == 0, "face-up match isn't a flip")
	g.tick(5.0)
	var b := find(g, false)
	g.pick(b)
	g.pick(find(g, false, b, false))
	g.resolve()  # turn 2: miss, two flips
	check(g.stats[0].misses == 1 and g.stats[0].flips == 2 and g.stats[0].first_flip == 2, "miss and first flip are recorded")
	check(g.match_gap(0) == -1.0 and g.stats[0].best_streak == 1, "one match has no gap")
	var chances: int = g.stats[0].chances
	a = g.face_up.find(true)
	while g.claimed_by[a] != -1 or find(g, true, a) == -1:
		a = g.face_up.find(true, a + 1)
	g.pick(a)
	g.pick(find(g, false, a, false))
	g.resolve()  # turn 3: miss although a match lay face-up
	check(g.stats[0].chances == chances + 1, "missed chance is counted")
	g.tick(3.0)
	g.pick(a)
	g.pick(find(g, true, a))
	g.resolve()  # turn 4: match, 8 seconds after the first
	check(is_equal_approx(g.match_gap(0), 8.0) and g.turns_taken(0) == 4, "time between matches")
	var old_save := g.to_dict()
	old_save.erase("stats")
	var h := Rules.new()
	h.from_dict(old_save)
	h.pick(find(h, false))
	h.pick(find(h, true))
	h.resolve()
	check(h.stats.is_empty(), "games begun before stats still play")


func test_scores() -> void:
	var board := []
	check(Scores.add(board, 90, "a") == 0 and Scores.add(board, 80, "b") == 0, "best goes first")
	check(Scores.add(board, 90, "c") == 2, "a tie goes below the earlier result")
	for i in 7:
		Scores.add(board, 100, "d")
	check(board.size() == 10 and Scores.add(board, 101, "e") == -1, "too slow for a full board")
	check(Scores.add(board, 70, "f") == 0 and board.size() == 10, "board keeps 10")
	check(Scores.add(board, 60, "g", 75.0, "Mom") == 0, "a result can have a name")
	check(Scores.as_rows(board).slice(0, 2) == [["1.", "Mom", "60 turns", "1:15", "g"], ["2.", "", "70 turns", "", "f"]], "the board lists place, name, turns, time and date")


func test_names() -> void:
	var names := {}
	for k in Rules.KIND_COUNT:
		names[Rules.tile_name(k)] = true
	check(names.size() == Rules.KIND_COUNT, "every kind has its own name")
	check(Rules.tile_name(12) == "4 Bamboo" and Rules.tile_name(26) == "9 Characters", "suit names")
	check(Rules.tile_name(33) == "White Dragon" and Rules.tile_name(41) == "Winter Season", "honour names")


## Every non-Latin character in the code must be in the bundled font, because a
## phone may not have it. The PC's own fonts would hide the problem.
func test_glyphs() -> void:
	var font: FontFile = load("res://assets/fonts/tile_glyphs.ttf")
	check(not font.allow_system_fallback, "tiles never fall back to system fonts")
	for digit in "123456789":
		check(font.has_char(digit.unicode_at(0)), "digit %s is in the bundled font" % digit)
		check(load("res://assets/fonts/clear_numbers.ttf").has_char(digit.unicode_at(0)), "digit %s is in the clear font" % digit)
	for letter in "SPRSUMFALWIN":
		check(font.has_char(letter.unicode_at(0)) and load("res://assets/fonts/clear_numbers.ttf").has_char(letter.unicode_at(0)), "%s is in both fonts" % letter)
	var seen := 0
	for path in ["tools/tile_art", "tools/simple_art", "tools/classic_art", "scripts/board", "scripts/main", "scripts/game_rules", "scripts/collection", "scripts/scores"]:
		for c in FileAccess.get_file_as_string("res://%s.gd" % path):
			if c.unicode_at(0) > 0x7F:
				seen += 1
				check(path.begins_with("tools/") and font.has_char(c.unicode_at(0)), "%s in %s.gd is in the bundled font" % [c, path])
	check(seen >= 24, "found the tile characters")


## The artwork must stay on the flat part of the tile, clear of the rounded edge.
func test_faces_fit() -> void:
	var over := {}
	var cell := Vector2i(64, 84)
	var flat := Vector2(cell) / 2.0 * (Vector2.ONE - Vector2.ONE * Tile.EDGE * 2.0 / Layout.TILE)
	for path in ["", "_clear", "_simple", "_classic", "_animals", "_dim_sum", "_antique", "_butterscotch", "_silk_ladies", "_scroll_ladies", "_landscape", "_lacquer", "_casino", "_tarot", "_worn2", "_clear_worn2", "_simple_worn2", "_classic_worn2", "_animals_worn2", "_dim_sum_worn2", "_antique_worn2", "_butterscotch_worn2", "_silk_ladies_worn2", "_scroll_ladies_worn2", "_landscape_worn2", "_lacquer_worn2", "_casino_worn2", "_tarot_worn2"]:
		var image: Image = load("res://assets/tile_faces%s.png" % path).get_image()
		image.clear_mipmaps()
		image.resize(cell.x * 8, cell.y * 6, Image.INTERPOLATE_TRILINEAR)
		var widest := Vector2.ZERO
		for y in image.get_height():
			for x in image.get_width():
				var color := image.get_pixel(x, y)
				if color.a > 0.3 and absf(color.r - 0.973) + absf(color.g - 0.953) + absf(color.b - 0.894) > 0.25:
					var from_middle := (Vector2(x % cell.x, y % cell.y) + Vector2(0.5, 0.5) - Vector2(cell) / 2.0).abs()
					widest = widest.max(from_middle)
					if from_middle.x > flat.x + 0.5 or from_middle.y > flat.y + 0.5:
						over[path + " " + str(x / cell.x + y / cell.y * 8)] = true
		print("   faces%s reach %.0f x %.0f of %.0f x %.0f" % [path, widest.x, widest.y, flat.x, flat.y])
	check(over.is_empty(), "faces stay on the flat part of the tile: " + str(over.keys()))


func test_full_games() -> void:
	for s in 20:
		var players := s % 4 + 1
		var g := new_game(players, s)
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		while not g.is_over() and g.turns < 200000:
			while not g.turn_complete():
				g.pick(rng.randi_range(0, 143))
			g.resolve()
		check(g.is_over(), "random game %d finishes" % s)
		check(not -1 in g.claimed_by and g.winners().size() >= 1, "all tiles claimed")
		check(g.current == g.turns % players, "turn order")
		check(range(players).reduce(func(sum: int, p: int) -> int: return sum + g.turns_taken(p), 0) == g.turns, "stats cover every turn")
		var old_save := g.to_dict()
		old_save.erase("collected")
		var h := Rules.new()
		h.from_dict(old_save)
		for p in players:
			var now: Array = g.collected[p].map(Rules.match_group)
			var rebuilt: Array = h.collected[p].map(Rules.match_group)
			now.sort()
			rebuilt.sort()
			check(now.size() == g.scores[p] and now == rebuilt, "old saves rebuild the collection")


func test_save_round_trip() -> void:
	var g := new_game(3)
	g.pick(find(g, false))
	var h := Rules.new()
	h.from_dict(str_to_var(var_to_str(g.to_dict())))
	check(h.to_dict() == g.to_dict(), "save round trip")


func test_layout() -> void:
	var slowest := 0
	var half := Layout.TILE / 2.0
	for s in 30:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var t0 := Time.get_ticks_msec()
		var spots := Layout.generate(144, rng)
		slowest = maxi(slowest, Time.get_ticks_msec() - t0)
		var overlaps := 0
		for a in spots.size():
			var p := Vector2(spots[a].x, spots[a].y)
			check(Rect2(Vector2.ZERO, Layout.MAT).has_point(p), "tile on mat")
			for b in range(a + 1, spots.size()):
				var q := Vector2(spots[b].x, spots[b].y)
				if Layout.separation(p, spots[a].z, q, spots[b].z, half) != Vector2.ZERO:
					overlaps += 1
		check(overlaps == 0, "layout %d has %d overlaps" % [s, overlaps])
	print("slowest layout: %d ms" % slowest)
