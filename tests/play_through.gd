extends SceneTree
## Drives the real app with touch events and saves screenshots to user://shots.
## Run without --headless, once per part (they can run at the same time):
##   godot_console --path . --script res://tests/play_through.gd -- turns
##   godot_console --path . --script res://tests/play_through.gd -- solo
## Each part uses its own save files, never a player's.

const Rules := preload("res://scripts/game_rules.gd")

var app: Control
var failures := 0


func _init() -> void:
	run()


func check(ok: bool, what: String) -> void:
	print("ok: " if ok else "FAIL: ", what)
	if not ok:
		failures += 1


func shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shots/%s_%s.png" % ["wide" if root.size.x > root.size.y else "tall", name])


func touch(at: Vector2, down: bool, finger := 0) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	e.index = finger
	root.push_input(e, true)


func drag(at: Vector2, finger := 0) -> void:
	var e := InputEventScreenDrag.new()
	e.position = at
	e.index = finger
	root.push_input(e, true)


func tap_tile(i: int) -> void:
	var at: Vector2 = app._board.get_global_transform() * app._board._world.transform * app._board.tiles[i].position
	touch(at, true)
	touch(at, false)


func find(up: bool, like := -1, same := true) -> int:
	var r: Rules = app.rules
	for i in r.kinds.size():
		if r.claimed_by[i] == -1 and r.face_up[i] == up and i != like:
			if like == -1 or (Rules.match_group(r.kinds[i]) == Rules.match_group(r.kinds[like])) == same:
				return i
	return -1


func run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("user://shots")
	var part := "solo" if "solo" in OS.get_cmdline_user_args() else "turns"
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test_%s_%d.save" % [part, OS.get_process_id()]
	app.stats_path = "user://test_%s_%d.cfg" % [part, OS.get_process_id()]
	clean_up()
	root.add_child(app)
	if part == "solo":
		await play_solo()
	else:
		await play_turns()
	clean_up()
	print("%s FAILED" % part if failures else "%s passed" % part)
	quit(1 if failures else 0)


func clean_up() -> void:
	for path: String in [app.save_path, app.stats_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func play_turns() -> void:
	await shot("1_menu")
	app._show_help()
	await shot("2_help")

	app.new_game(3)
	for frame in 3:  # let the layout settle so the tap lands on the mat
		await process_frame
	check(app._board.is_tossing(), "toss is still running")
	tap_tile(0)
	check(app.rules.picks.is_empty(), "taps ignored during the toss")
	while app._board.is_tossing():
		await process_frame
	await shot("3_toss")
	var r: Rules = app.rules
	var up := find(true)
	var down := find(false, up, false)
	tap_tile(up)
	tap_tile(down)
	check(r.picks == [up, down], "taps pick the right tiles")
	check(app._picked.text == "%s  +  %s" % [Rules.tile_name(r.kinds[up]), Rules.tile_name(r.kinds[down])], "picked names shown")
	await create_timer(0.5).timeout
	await shot("4_miss")
	tap_tile(find(false))
	check(r.picks.size() == 2, "taps ignored while a miss is showing")
	await create_timer(1.8).timeout
	check(r.current == 1 and not r.face_up[down] and not app._board.tiles[down].face_up, "miss flips back, turn passes")
	check(app._picked.text == "", "names clear for the next turn")

	var before: float = app._board._zoom
	var mid: Vector2 = app._board.get_global_rect().get_center()
	touch(mid - Vector2(100, 0), true, 0)
	touch(mid + Vector2(100, 0), true, 1)
	drag(mid - Vector2(250, 0), 0)
	drag(mid + Vector2(250, 0), 1)
	touch(mid - Vector2(250, 0), false, 0)
	touch(mid + Vector2(250, 0), false, 1)
	check(app._board._zoom > before * 2 and r.picks.is_empty(), "pinch zooms without picking")
	await shot("5_zoom")
	app._board._zoom = 1.0
	app._board._apply_view()

	# Leave mid-turn with one tile revealed, then come back.
	down = find(false)
	tap_tile(down)
	app.show_menu()
	app.continue_game()
	check(app.rules.picks == [down] and app._board.tiles[down].face_up, "continue keeps the committed pick")

	# Rotate the phone with one tile picked, then pick the second.
	var upright := root.size
	root.size = Vector2i(upright.y, upright.x)
	for frame in 10:
		await process_frame
	var second := find(false)
	tap_tile(second)
	check(app._board.turned == (root.size.x > root.size.y) and app.rules.picks == [down, second], "rotating mid-turn keeps the pick, taps still land")
	root.size = upright
	for frame in 10:
		await process_frame

	for players in [2, 4]:
		await check_late_game(players)


## Late in a game, with well-filled collections.
func check_late_game(players: int) -> void:
	app.new_game(players)
	var r: Rules = app.rules
	while r.pairs_claimed() < 50:
		var a := find(true)
		if a == -1:
			a = find(false)
		r.pick(a)
		var b := find(true, a)
		r.pick(b if b != -1 else find(false, a))
		r.resolve()
	app._enter_game(false)
	await process_frame
	await shot("7_players_%d" % players)
	for p in players:
		var panel: Control = app._collections.get_child(p)
		var inside := true
		for tile in panel._stacks:
			var area: Vector2 = tile.SIZE * tile.scale
			inside = inside and Rect2(Vector2.ZERO, panel.size).encloses(Rect2(tile.position - area / 2, area))
		check(panel._stacks.size() == r.scores[p] and inside, "%d players: collection %d fits" % [players, p + 1])
	var screen := Rect2(Vector2.ZERO, app.size)
	for part: Control in [app._info, app._board, app._collections]:
		check(screen.encloses(part.get_global_rect()), "%s is on screen" % part.get_class())


func play_solo() -> void:
	app.new_game(1)
	Engine.time_scale = 20.0
	while app._board.is_tossing():
		await process_frame
	while not app.rules.is_over():
		var a := find(true)
		if a == -1:
			a = find(false)
		tap_tile(a)
		var b := find(true, a)
		tap_tile(b if b != -1 else find(false, a))
		await create_timer(1.5).timeout
	Engine.time_scale = 1.0
	app._overlay.hide()
	await shot("8_solo_full")
	app._overlay.show()
	await create_timer(0.6).timeout
	check(app.rules.turns == 72 and app._board.tiles.is_empty(), "solo game completes in 72 turns")
	check(app._overlay.visible and not FileAccess.file_exists(app.save_path), "end screen shown, save cleared")
	await shot("6_end")
