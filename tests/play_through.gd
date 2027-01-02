extends SceneTree
## Drives the real app with touch events and saves screenshots to user://shots.
## Run without --headless, once per part (they can run at the same time):
##   godot_console --path . --script res://tests/play_through.gd -- turns
##   godot_console --path . --script res://tests/play_through.gd -- solo
## Add `flat` at the end to test the flat look on a felt table, `plain` for no
## decorations, or `ads` to leave room for a banner.
## Each part uses its own save files, never a player's.

const Rules := preload("res://scripts/game_rules.gd")

var app: Control
var failures := 0
var display_size := Vector2.ZERO


func _init() -> void:
	run()


func check(ok: bool, what: String) -> void:
	print("ok: " if ok else "FAIL: ", what)
	if not ok:
		failures += 1


func shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shots/%s_%s.png" % [("flat_" if app.Stage.flat else "plain_" if app.Table.style == "" else "ads_" if app.Ads.preview else "") + ("wide" if root.size.x > root.size.y else "tall"), name])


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
	var at: Vector2 = app._board.get_global_transform() * app._board.screen_of(i)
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
	var fake_ads := FakeAds.new()
	if "ads" in OS.get_cmdline_user_args():  # like on a phone, from the very start
		Engine.register_singleton("MahjongAds", fake_ads)
	app = load("res://scenes/main.tscn").instantiate()
	app.Ads.preview = "ads" in OS.get_cmdline_user_args()
	app.save_path = "user://test_%s_%d.save" % [part, OS.get_process_id()]
	app.stats_path = "user://test_%s_%d.cfg" % [part, OS.get_process_id()]
	clean_up()
	var decor: GDScript = app.Decor
	check(decor.on({month = 12, day = 26}) == "christmas" and decor.on({month = 10, day = 1}) == "halloween" and decor.on({month = 11, day = 1}) == "", "holidays go by the date")
	# The same whatever today is: some runs with each holiday, some without.
	var holiday := "christmas" if "ads" in OS.get_cmdline_user_args() else "halloween" if part == "solo" or "flat" in OS.get_cmdline_user_args() else ""
	app._set_stat("look", "holiday", holiday)
	if "flat" in OS.get_cmdline_user_args():
		app._set_stat("look", "flat", true)
		app._set_stat("look", "table", "felt")
	if "plain" in OS.get_cmdline_user_args():
		app._set_stat("look", "table", "")
	if part == "solo":
		app._set_stat("look", "burst", "Fireworks")
	root.add_child(app)
	await check_opening(part == "solo")
	if part == "solo":
		await play_solo()
	else:
		await play_turns()
	clean_up()
	if "ads" in OS.get_cmdline_user_args():
		Engine.unregister_singleton("MahjongAds")
	app._ads._plugin = null
	fake_ads.free()
	print("%s FAILED" % part if failures else "%s passed" % part)
	quit(1 if failures else 0)


## All of it in one run, skipped with a tap in the other.
func check_opening(whole: bool) -> void:
	var opening: Control = app._intro
	check(opening != null and not opening.tile.face_up, "the logo starts face down")
	check(not app._ads._plugin or not app._ads._plugin.shown, "no ad over the opening")
	var began := Time.get_ticks_msec()
	await create_timer(0.45).timeout
	await shot("0_opening_a")
	if whole:
		while app._intro and Time.get_ticks_msec() - began < 1100:
			await process_frame
		await shot("0_opening_b")
		while app._intro and Time.get_ticks_msec() - began < 1800:
			await process_frame
		check(app._intro and opening.tile.face_up, "the logo turns over")
		await shot("0_opening_c")
	else:
		touch(app.size / 2.0, true)
		touch(app.size / 2.0, false)
		check(opening._leaving, "a tap skips the opening")
	while app._intro and Time.get_ticks_msec() - began < 8000:
		await process_frame
	check(app._intro == null and app._menu.visible and not app._overlay.visible, "the opening makes way for the menu")
	await process_frame


## Buttons answer a finger at once: a click, and menu tiles go down.
func check_presses() -> void:
	var button: Button = app._menu_buttons.get_child(1)
	var click: AudioStreamPlayer = app._sounds._players["pick"]
	click.stop()
	touch(button.get_global_rect().get_center(), true)
	check(button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED], "a menu tile goes down under a finger")
	check(click.playing and not app._overlay.visible, "it clicks before it does anything")
	await shot("1b_pressed")
	touch(button.get_global_rect().get_center(), false)
	check(app._overlay.visible, "it works on letting go")
	app._overlay.hide()


## The studio's tile on the menu opens the credits.
func check_credits() -> void:
	var logo: Button = app._table.logo
	check(logo.visible and Rect2(Vector2.ZERO, app.size).encloses(logo.get_global_rect()), "the studio's tile is on the menu")
	touch(logo.get_global_rect().get_center(), true)
	touch(logo.get_global_rect().get_center(), false)
	check(app._overlay.visible and app._overlay_title.text == "Credits", "tapping it shows the credits")
	await shot("2c_credits")
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "credits fit the screen")
	app._show_licenses()
	await shot("2d_licenses")
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "licenses fit the screen")
	var texts: Array = app._overlay_rows.get_child(0).get_child(0).get_children()
	check(texts.size() > 10 and "SIL OPEN FONT LICENSE" in texts[0].text and "Yuji" in texts[0].text, "the licenses are there")
	app._overlay.hide()


func clean_up() -> void:
	for path: String in [app.save_path, app.stats_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func play_turns() -> void:
	await shot("1_menu")
	check_menu()
	await check_presses()
	await check_credits()
	if app._ads._plugin:
		check(app._ads._plugin.shown, "the phone is told to show the ad")
	app._show_help()
	check(not app._ads.visible, "no ad over other pop-ups")
	await shot("2_help")
	app._show_settings()
	await shot("2b_settings")
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "settings fit the screen")
	var wood: bool = app.Table.style == "wood"
	check(app._overlay_rows.get_child_count() == (5 if wood else 6), "all settings shown")
	await check_looks()
	app._show_settings()
	for piece: Array in [[2, "petal"], [3, "bamboo"], [4, "maple"], [5, "flake"], [1, "petal"]]:  # seasons
		app._overlay_rows.get_child(2).get_child(piece[0]).pressed.emit()
		check(app.Flourish.SEASONS[app.Flourish.season] == piece[1], "season: " + piece[1])
		if piece[0] > 1:
			check(app._table._falling.texture == app.Flourish.PIECES[piece[1]] and app._table._falling.emitting, "the menu drops them")
			app._overlay.hide()
			await create_timer(0.3).timeout
			await shot("1_" + piece[1])
			app._overlay.show()
	check(not app._table._falling.visible, "no season, nothing falls")
	app._show_tiles()
	for wear: Array in [[2, "faces_worn1"], [3, "faces_worn2"], [1, "faces"]]:
		app._overlay_rows.get_child(3).get_child(wear[0]).pressed.emit()
		check(app.Tile._faces.resource_path.ends_with("_%s.png" % wear[1]), "tile faces: " + wear[1])
	await check_faces()
	await check_music()
	for args: Array in [["flat", "felt"], ["plain", ""]]:
		if args[0] in OS.get_cmdline_user_args():
			app._set_stat("look", "table", args[1])
	app._apply_settings()
	check(app._table._stage.visible and app._table._top.mesh != null, "table is shown")
	if "flat" in OS.get_cmdline_user_args():  # covers the other faces and numbers
		app._set_stat("look", "faces", "classic")
		app._set_stat("look", "wear", 1)
		app._apply_settings()
	app._set_stat("names", "0", "Grandmother")
	app._set_stat("names", "1", "Mom")
	app._set_stat("game", "clock", 300)
	app._show_setup(4)
	await shot("2c_setup")
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "game setup fits the screen")
	app._overlay.hide()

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
	for frame in 3:
		await process_frame
	check(app._continue.visible, "saved game can be continued")
	check_menu()
	await shot("1b_menu_continue")
	await check_tally()
	await check_letters()
	await check_shop()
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

	# Run out of time with a tile picked.
	app.new_game(2)
	while app._board.is_tossing():
		await process_frame
	down = find(false)
	tap_tile(down)
	app.rules.used[0] = 299.9
	await create_timer(0.5).timeout
	check(app.rules.current == 1 and not app.rules.face_up[down] and "Grandmother is out" in app._status.text, "running out of time passes the turn")
	check(app.rules.used[1] > 0.0 and app.rules.used[0] == 300.0, "next player's clock runs")

	# A match sparkles over both tiles, then tidies up.
	app.new_game(1)
	while app._board.is_tossing():
		await process_frame
	var one := find(false)
	tap_tile(one)
	var other := find(false, one)
	tap_tile(other if other != -1 else find(true, one))
	check(app.rules.scores[0] == 1 and not app._resolving, "alone, a match opens the next turn at once")
	check(app._display.visible and app._status.text == "Match!", "the pair stays on show")
	await create_timer(0.55).timeout
	check(app._flourish.get_child_count() == 2, "a match sparkles")
	await shot("4b_match")
	await create_timer(2.6).timeout
	check(app._flourish.get_child_count() == 0 and app.rules.scores[0] == 1, "sparkles tidy up")
	check(app._board.tiles.size() == 142 and not app._display.visible, "the pair leaves the mat")

	# Alone: carry on straight after a match, but wait for a miss to turn back.
	one = find(true)
	other = find(true, one)
	if other == -1:
		one = find(false)
		other = find(false, one)
	tap_tile(one)
	tap_tile(other if other != -1 else find(true, one))
	var next := -1
	for tile: int in app._board.tiles:
		if not app.rules.face_up[tile] and app.rules.claimed_by[tile] == -1:
			next = tile
			break
	tap_tile(next)
	check(app.rules.scores[0] == 2 and app.rules.picks == [next], "the next pick lands before the pair is gone")
	await create_timer(1.3).timeout
	check(app._board.tiles.size() == 140 and app.rules.picks == [next] and app._display.visible, "the pair leaves without upsetting the new pick")
	var wrong := -1
	for tile: int in app._board.tiles:
		if tile != next and not app.rules.face_up[tile] and Rules.match_group(app.rules.kinds[tile]) != Rules.match_group(app.rules.kinds[next]):
			wrong = tile
			break
	tap_tile(wrong)
	await create_timer(app.MISS_SECONDS + 0.15).timeout
	tap_tile(wrong)
	check(app._resolving and app.rules.picks.is_empty(), "no picking while a miss turns back")
	await create_timer(app.FLIP_BACK_SECONDS + 0.2).timeout
	check(absf(absf(app._board.tiles[wrong]._body.rotation.z) - PI) < 0.01, "missed tiles lie face-down again")
	tap_tile(wrong)
	check(app.rules.picks == [wrong], "then picking opens again")

	app._set_stat("game", "half", true)
	app.new_game(1)
	check(app._board.tiles.size() == 72, "half set on the mat")
	app._set_stat("game", "half", false)

	for players in [1, 2, 3, 4]:
		await check_late_game(players)


## The menu's loose tiles must never hide its text or buttons.
## Stands in for the phone's ad code.
class FakeAds extends Object:
	var shown := false

	func bannerHeight(width: int) -> int:
		return 71 if width > 0 else 0

	func showBanner(_x: int, _y: int, _width: int) -> void:
		shown = true

	func hideBanner() -> void:
		shown = false


## Stands in for Google Play.
class FakePlay extends RefCounted:
	signal priced(text: String)
	signal checked(owned: bool)
	signal failed(why: String)
	var asked := 0
	var buying := 0

	func refresh() -> void:
		asked += 1

	func buy() -> void:
		buying += 1


func check_shop() -> void:
	check(not app._remove_ads.visible, "nothing to buy without Google Play")
	var play := FakePlay.new()
	app._store.use(play)
	app.show_menu()
	check(app._remove_ads.visible, "the menu offers to remove ads")
	for frame in 3:
		await process_frame
	check_menu()
	await shot("1c_menu_shop")
	app._remove_ads.pressed.emit()
	check("Google Play isn't offering" in app._overlay_text.text and app._overlay_buttons.get_child_count() == 2, "shop says so when there's no price")
	play.priced.emit("$2.99")
	var buy: Button = app._overlay_buttons.get_child(0)
	check(buy.text == "Remove ads for $2.99", "Google's price is on the button")
	await shot("2e_shop")
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "shop fits the screen")
	buy.pressed.emit()
	check(play.buying == 1 and not app.Ads.removed, "buying asks Google, and gives nothing yet")
	for why: Array in [["canceled", "Pay once"], ["pending", "still being processed"], ["offline", "Couldn't reach"], ["error", "couldn't finish"]]:
		play.failed.emit(why[0])
		check(why[1] in app._overlay_text.text and not app.Ads.removed, "not bought: " + why[0])
	app._overlay_buttons.get_child(1).pressed.emit()
	check(play.asked == 1, "restore asks Google")
	play.checked.emit(false)
	check("hasn't bought it" in app._overlay_text.text, "restore with nothing to find says so")
	play.checked.emit(true)
	check(app._overlay_title.text == "Thank you!" and app._stat("store", "no_ads", false), "bought: thanked and saved")
	app._overlay.hide()
	app.show_menu()
	app._place_ad()
	for frame in 3:
		await process_frame
	check(not app._ads.visible and app._ads.room(500) == 0.0 and not app._remove_ads.visible, "bought: no ad, no space for it, no button")
	check(app._menu_area.get_theme_constant("margin_top") == 0, "bought: the menu uses the space")
	play.failed.emit("offline")
	check(app.Ads.removed and not app._overlay.visible, "offline keeps the purchase, quietly")
	play.checked.emit(false)
	check(not app.Ads.removed and app._remove_ads.visible and not app._overlay.visible, "a refund brings ads back")
	check((app._ads.room(500) > 0.0) == app.Ads.preview, "and their space")
	check(app._ads.visible == app.Ads.preview, "and the ad itself")


## Every visit to the menu shows the next decoration, and none touches the words.
func check_tally() -> void:
	var seen := {}
	for visit in app.Tally.SUITS.size():
		var before: int = app.Tally.suit
		app.show_menu()
		check(app.Tally.suit != before, "the menu's decoration changes")
		seen[app.Tally.suit] = true
		for frame in 3:
			await process_frame
		await shot("1e_" + app.Tally.SUITS[app.Tally.suit])
		var screen := root.get_texture().get_image()
		for i in 4:
			var button: Control = app._menu_buttons.get_child(i)
			var spot: Rect2 = root.get_final_transform() * Rect2(button.global_position + Vector2(20, 11), Vector2(76, 76))
			var darkest := 1.0
			for y in int(spot.size.y):
				for x in int(spot.size.x):
					darkest = minf(darkest, screen.get_pixelv(Vector2i(spot.position) + Vector2i(x, y)).get_luminance())
			check(darkest < 0.5, "%s really show on button %d" % [app.Tally.SUITS[app.Tally.suit], i + 1])
	check(seen.size() == 5, "all five decorations take a turn")
	for i in 4:
		var button: Button = app._menu_buttons.get_child(i)
		var box := button.get_theme_stylebox("normal")
		var words := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
		var room := button.size.x - box.content_margin_left - box.content_margin_right
		var start := box.content_margin_left + (room - words) / 2
		var taken: float = app.Tally.CENTER + app.Tally.REACH
		check(start > taken, "decoration is clear of the words: " + button.text)
		check(app._is_landscape() or start + words < button.size.x - taken, "and at the other end")
		check(words <= room, "the words fit")


func check_letters() -> void:
	var before: String = app._faces()
	for style: Array in [["", app.BRUSH], ["clear", app.CLEAR], ["simple", app.CLEAR], ["classic", ThemeDB.fallback_font], ["animals", app.CLEAR], ["dim_sum", app.CLEAR], ["antique", app.BRUSH], ["butterscotch", app.BRUSH], ["silk_ladies", app.BRUSH], ["scroll_ladies", app.BRUSH], ["landscape", app.BRUSH], ["lacquer", app.BRUSH], ["casino", app.CLEAR], ["tarot", app.CLEAR]]:
		app._set_stat("look", "faces", style[0])
		app._apply_settings()
		var font: Font = app._help.get_theme_font("font")
		check(font.base_font == style[1], "menu lettering matches faces: " + style[0])
		check(app.Tally.picture().resource_path.ends_with("tally%s.png" % ("_" + style[0] if style[0] not in ["", "clear"] else "")), "menu counts match faces: " + style[0])
		for button: Button in app._menu_buttons.get_children() + [app._continue, app._help, app._remove_ads]:
			for letter in button.text:
				check(letter == " " or style[1].has_char(letter.unicode_at(0)), "has the letter " + letter)
		for frame in 3:
			await process_frame
		check_menu()
		var widths: Array = app._menu_buttons.get_children().map(func(button: Button) -> float: return button.size.x)
		check(widths.max() - widths.min() < 3.0, "menu tiles are all the same length")
		await shot("1d_letters_" + (style[0] if style[0] != "" else "traditional"))
	app._set_stat("look", "faces", before)
	app._apply_settings()


func check_menu() -> void:
	for button: Button in app._menu_buttons.get_children() + [app._continue, app._help, app._remove_ads]:
		check(button.get_theme_stylebox("normal") is StyleBoxTexture, "menu: %s looks like a tile" % button.text)
		for state: String in ["normal", "hover", "pressed"]:
			var look: StyleBox = button.get_theme_stylebox(state)
			check(not look is StyleBoxTexture or look.texture != null, "menu: %s has its tile picture (%s)" % [button.text, state])
	for color: String in app.Looks.BACKS:
		check(ResourceLoader.exists("res://assets/table/button_%s.png" % app.Looks.file_name(color)), "menu tiles come in " + color)
	var room := Rect2(Vector2.ZERO, app.size)
	for part: Control in app._menu.get_children():
		if part.visible:
			check(room.encloses(part.get_global_rect()), "menu: %s fits the screen" % part.get_class())
			check(not app.Ads.preview or not part.get_global_rect().grow(app.Ads.GAP - 1).intersects(app._ads.get_global_rect()), "menu: %s keeps clear of the ad" % part.get_class())
	check(app._ads.visible == app.Ads.preview, "menu: ad only when there are ads")
	var tiles: Array = app._table._stage.table.get_children()
	var scenes: int = app._table._decor.figures.size()
	check(tiles.size() + scenes > 8 and tiles.size() > 5 and app._table._stage.visible, "menu tiles: %d, scenes: %d" % [tiles.size(), scenes])
	check_decor()
	for tile: Node3D in tiles:
		var middle: Vector2 = app._table._stage.to_screen(Vector2(tile.position.x, tile.position.z) / app.Tile.UNIT, 29.0)
		if app._ads.visible and app._ads.get_global_rect().grow(70).has_point(middle):
			check(false, "a menu tile is under the ad")
		for part: Control in app._menu.get_children():
			if part.visible and part.get_global_rect().grow(70).has_point(middle):
				check(false, "a menu tile covers %s" % part.get_class())


## Holiday scenes stay off the words, the ad and each other's tiles.
func check_decor() -> void:
	var out: Array = app._table._decor.figures
	var holiday: String = app.Decor.holiday
	var coins := out.filter(func(piece: Array) -> bool: return piece[0].begins_with("coin")).size()
	check(coins >= 1, "coins are out all year")
	var turns := {}
	for piece: Array in out:
		turns[piece[0]] = true
	check(turns.size() == out.size(), "no two pieces lie the same way")
	check(out.size() - coins >= 3 if holiday != "" else out.size() == coins, "%d figures out for '%s'" % [out.size() - coins, holiday])
	for piece: Array in out:
		var at: Vector2 = piece[1]
		for part: Control in app._menu.get_children() + [app._ads]:
			if part.visible:
				check(not part.get_global_rect().grow(20).has_point(at), "a scene stands clear of %s" % part.get_class())


## Steps through every tile back, tile type, mat type, border and stitch.
func check_looks() -> void:
	check(app._board.foam_color == app.Looks.MATS.Linen and app.Trim.style == "" and app.Trim.stitching == "simple", "a plain mat with simple stitches to start with")
	app._show_tiles()
	await check_looks_page("tiles", 4, [[0, app.Looks.BACKS], [1, app.Looks.BODIES]])
	var cuts := {}
	for tile: Node3D in app._preview.tiles.values():
		cuts[tile._body.get_instance_shader_parameter("cut")] = true
	check(cuts.size() == app._preview.tiles.size(), "no two marble tiles are cut alike")
	app._show_mat()
	await check_mat_preview()
	await check_looks_page("mat", 4, [[1, app.Looks.FABRICS], [2, app.Trim.BORDERS], [3, app.Trim.STITCHES]])
	app._show_effects()
	await check_looks_page("effects", 2, [[0, app.Looks.HIGHLIGHTS], [1, app.Flourish.BURSTS]])
	check(app.Tile.highlight == 0 and app._flourish.burst == "Stars" and app._preview.tiles[0].marked, "gold and stars come back around")
	app._flourish.clear()
	app._set_stat("look", "sparkles", false)
	forget("look", "burst")
	check(app._burst() == "None", "sparkles turned off in an older version stay off")
	app._set_stat("look", "sparkles", true)
	check(app._back() == "Green" and app.Board.fabric == "" and app.Trim.style == "" and app.Trim.stitching == "simple", "the looks come back around")
	app._show_mat()
	await process_frame
	app._overlay_rows.get_child(0).get_child(4).pressed.emit()  # fourth mat color
	check(app._stat("look", "board", "") == "Navy" and app._board.foam_color == app.Looks.MATS.Navy, "mat color is saved and used")
	app._overlay_rows.get_child(2).get_child(1).pressed.emit()
	check(app.Trim.style == app.Trim.BORDERS.values()[-1], "the arrows go back too")
	if "flat" in OS.get_cmdline_user_args():  # the rest of the game wears a fancy look
		app._set_stat("look", "back", "Koi pond")
		app._set_stat("look", "fabric", "brocade")
		app._set_stat("look", "body", "maple")
		app._set_stat("look", "highlight", "Flames")
		app._set_stat("look", "burst", "Lanterns")
	else:
		app._set_stat("look", "board", "Linen")
		app._set_stat("look", "border", "")
	app._apply_settings()


## Behind the mat's settings, tiles fill the preview but never hide its edge.
func check_mat_preview() -> void:
	await process_frame
	await process_frame
	var deepest: float = 88.0 - app.Board.EDGE  # border and stitching together
	var reach := Vector2.ZERO
	for i: int in app._preview.tiles:
		var tile: Node3D = app._preview.tiles[i]
		var at: Vector2 = Vector2(tile.position.x, tile.position.z) / app.Tile.UNIT
		var half: Vector2 = Vector2(absf(cos(tile.rotation.y)), absf(sin(tile.rotation.y))) * app.Layout.TILE.x / 2.0 + Vector2(absf(sin(tile.rotation.y)), absf(cos(tile.rotation.y))) * app.Layout.TILE.y / 2.0
		var top: float = app._preview._stage.to_screen(at - half, app.Tile.THICKNESS).y
		check(at.x - half.x > deepest and top > app._preview._stage.to_screen(Vector2.ONE * deepest, 0.0).y, "tile %d is clear of the mat's edge" % i)
		reach = reach.max(app._preview._stage.to_screen(at, app.Tile.THICKNESS))
	check(reach.x > app._preview.size.x - 130 and reach.y > app._preview.size.y - 130, "tiles fill the mat's preview")


## The list of face styles: all there, each can be chosen, and it scrolls.
func check_faces() -> void:
	app._overlay_rows.get_child(2).get_child(1).pressed.emit()
	await process_frame
	await process_frame
	await process_frame
	await shot("2d_faces")
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "face styles fit the screen")
	check(is_equal_approx(app._overlay.color.a, app.DIMMED_SETTINGS), "the table still shows behind the settings")
	var scroll: ScrollContainer = app._overlay_rows.get_child(0)
	var list: Control = scroll.get_child(0)
	check(list.get_child_count() == app.Looks.FACES.size(), "every face style is listed")
	var layout := menu_layout()
	check(layout.size() > 5, "tiles lie around the menu")  # as in check_menu
	var styles: Array = app.Looks.FACES.values()
	var body: String = app._stat("look", "body", "ivory")
	for i: int in range(1, styles.size()) + [0]:
		list.get_child(i).pressed.emit()
		check(app._stat("look", "body", "ivory") == app.Looks.OWN_BODY.get(styles[i], body), "it comes on its own material: " + styles[i])
		check(app.Tile._look.dark == (styles[i] in ["lacquer", "tarot"]), "light paint only goes on dark tiles: " + styles[i])
		check(app.Tile._faces.resource_path.ends_with("tile_faces%s.png" % ("_" + styles[i] if styles[i] != "" else "")), "face style is used: " + styles[i])
		for frame in 4:
			await process_frame
		check(menu_layout() == layout, "the same tiles stay in the same places: " + styles[i])
		if i > 5:
			await shot("2d_faces_" + styles[i])
		if i == 3:
			await shot("2d_faces_classic")
	if list.size.y > scroll.size.y:
		var from := scroll.get_global_rect().get_center()
		swipe(from, from + Vector2(0, -200))
		await process_frame
		check(scroll.scroll_vertical > 0 and app._faces() == "", "dragging scrolls without choosing")
	app._set_stat("look", "clear_numbers", true)
	app._update_old_stats()
	check(app._faces() == "clear" and not app._stat("look", "clear_numbers", true), "clear numbers from an older version are kept")
	app._set_stat("look", "faces", "")
	app._apply_settings()


func menu_layout() -> Array:
	return app._table._stage.table.get_children().map(func(tile: Node3D) -> Array: return [tile.kind, tile.face_up, tile.position.snapped(Vector3.ONE * 0.001), snappedf(tile.rotation.y, 0.001)])


func swipe(from: Vector2, to: Vector2) -> void:
	var fit := root.get_final_transform()
	for step in 8:
		var event: InputEvent
		var at := fit * from.lerp(to, clampf((step - 1) / 5.0, 0.0, 1.0))
		if step == 0 or step == 7:
			event = InputEventScreenTouch.new()
			event.pressed = step == 0
		else:
			event = InputEventScreenDrag.new()
			event.relative = fit.basis_xform(to - from) / 5.0
		event.position = at
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func check_looks_page(page: String, rows: int, lists: Array) -> void:
	await process_frame
	await process_frame
	await shot("2d_" + page)
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), page + " page fits the screen")
	check(app._overlay_rows.get_child_count() == rows and app._preview.visible, page + " page has every choice and a preview")
	for list: Array in lists:
		var seen := {}
		for step in list[1].size():
			var name_label: Label = app._overlay_rows.get_child(list[0]).get_child(2)
			seen[name_label.text] = true
			check(name_label.get_minimum_size().x <= name_label.size.x + 1.0, name_label.text + " fits its row")
			var back: String = app._back()
			check((app.Tile._look.back_kind == 3) == (back in app.Looks.PICTURED) and (app.Tile._look.back_kind in [0, 1, 6] or app.Tile._look.picture != null) and app.Tile._look.back_body != null, "tile back: " + back)
			app._overlay_rows.get_child(list[0]).get_child(3).pressed.emit()
			await process_frame
			var mat: StandardMaterial3D = app._preview._mat.material_override
			check((mat.albedo_texture != null) == (app.Board.fabric != ""), "the mat shows its material")
			check((mat.uv1_offset != Vector3.ZERO) == (app.Board.fabric in app.Looks.PICTURE_MATS), "a painted mat has one big picture")
		check(seen.size() == list[1].size(), "every choice can be reached on row %d" % list[0])


func forget(section: String, key: String) -> void:
	var stats := ConfigFile.new()
	stats.load(app.stats_path)
	stats.erase_section_key(section, key)
	stats.save(app.stats_path)


func check_music() -> void:
	var s: Node = app._sounds
	app._show_sound_settings()
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "sound settings fit the screen")
	check(s.playing == "" and not s._decks[0].playing and not s._decks[1].playing, "music starts off")
	app._overlay_rows.get_child(3).get_child(1).pressed.emit()  # Track: All
	check(app._stat("sound", "music", false) and s.playing == "Garden", "choosing a track turns music on")
	for expected: String in ["Rain", "Lantern", "Garden"]:
		s._played = s.TRACK_SECONDS
		await process_frame
		await process_frame
		check(s.playing == expected and s._decks[0].playing and s._decks[1].playing, "fades into " + expected)
	app._overlay_rows.get_child(3).get_child(3).pressed.emit()  # Track: Rain
	s._played = s.TRACK_SECONDS
	await create_timer(1.2).timeout
	check(s.playing == "Rain" and not s._decks[1 - s._deck].playing and is_equal_approx(s._decks[s._deck].volume_linear, s.TRACKS.Rain[1]), "a chosen track stays on")
	check(s._decks[s._deck].stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "tracks loop")
	app._overlay_rows.get_child(2).get_child(2).pressed.emit()  # Music: Off
	await create_timer(1.2).timeout
	check(not s._decks[0].playing and not s._decks[1].playing, "music stops")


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
	tap_tile(find(false))
	var shown: Rect2 = app._display.panel_rect()
	check(app._display.visible and shown.size.x < app._display.size.x and app._display.get_rect() == app._collections.get_rect(), "picked tile is displayed over the collections")
	if display_size != Vector2.ZERO:
		check(display_size == shown.size, "same display size for any number of players")
	display_size = shown.size
	await create_timer(0.5).timeout
	await shot("7_players_%d" % players)
	await check_result(players)
	for p in players:
		var panel: Control = app._collections.get_child(p)
		var newest: Rect2 = panel.stack_rect(panel._stacks.size() - 1)
		check(panel._stacks.size() == r.scores[p] and Rect2(Vector2.ZERO, panel.size).encloses(newest), "%d players: collection %d shows the newest pair" % [players, p + 1])
	for p in players:
		check(newest_is_drawn(app._collections.get_child(p)), "%d players: collection %d is really drawn" % [players, p + 1])
	var first: Control = app._collections.get_child(0)
	print("   %d wide, tiles %d px" % [first._per_row, first.stack_rect(0).size.x])
	var all_fit: bool = first.stack_rect(0).position.x >= 0.0 and Rect2(Vector2.ZERO, first.size).encloses(first.stack_rect(first._stacks.size() - 1))
	check(all_fit == (first.last_page() == 0), "pages only when the blocks don't all fit")
	if first.last_page() > 0:
		var tile_size: Vector2 = first.stack_rect(0).size
		var middle: Vector2 = first.get_global_rect().get_center()
		touch(middle, true)
		drag(middle + Vector2(60, 0))
		drag(middle + Vector2(120, 0))
		touch(middle + Vector2(120, 0), false)
		await create_timer(0.4).timeout
		check(first.page() == first.last_page() - 1 and first.stack_rect(0).size == tile_size, "swiping shows the previous block at the same size")
		check(r.picks.size() == 1, "swiping doesn't pick tiles")
		await shot("7b_swiped_%d" % players)
	check_sides(players)
	if players == 2:  # left-handed: collections on the right
		app._show_settings()
		for row in app._overlay_rows.get_children():
			if row.get_child(0).text == "Collections":
				row.get_child(2).pressed.emit()
				break
		app._overlay.hide()
		for frame in 3:
			await process_frame
		check(app._stat("look", "collections_right", false), "collections can go on the right")
		check_sides(players)
		await shot("7c_right")
		var picked := r.picks.size()
		tap_tile(find(false))
		check(r.picks.size() == picked + 1, "taps land with the mat on the left")
		app._set_stat("look", "collections_right", false)
		app._apply_settings()
		return
	var screen := Rect2(Vector2.ZERO, app.size)
	for part: Control in [app._info, app._board, app._collections]:
		check(screen.encloses(part.get_global_rect()), "%s is on screen" % part.get_class())
		if app.Ads.preview:
			check(not part.get_global_rect().grow(app.Ads.GAP - 1).intersects(app._ads.get_global_rect()), "%s keeps clear of the ad" % part.get_class())
	check(app._ads.visible == app.Ads.preview, "ad space only when there are ads")
	if app.Ads.preview:
		check(screen.encloses(app._ads.get_global_rect()) and app._ads.size.y > 100, "ad is on screen")
		check(app._ads.get_global_rect().end.y < app._info.global_position.y, "ad is at the top, away from the home button")


## The mat on one side, everything else on the other, nothing overlapping.
func check_sides(players: int) -> void:
	var mat: Rect2 = app._board.get_global_rect()
	for part: Control in [app._info, app._collections] + ([app._ads] if app.Ads.preview else []):
		check(not mat.intersects(part.get_global_rect()), "%d players: mat is clear of %s" % [players, part.get_class()])
		if app._is_landscape():
			check((part.global_position.x > mat.position.x) == app._stat("look", "collections_right", false), "landscape: %s is on the chosen side" % part.get_class())
		check(Rect2(Vector2.ZERO, app.size).encloses(part.get_global_rect()), "%s is on screen" % part.get_class())
	if app.Ads.preview:
		for part: Control in [app._info, app._board, app._collections]:
			check(not part.get_global_rect().grow(app.Ads.GAP - 1).intersects(app._ads.get_global_rect()), "%s keeps clear of the ad on either side" % part.get_class())


func check_result(players: int) -> void:
	app._show_result(-1)
	for frame in 3:
		await process_frame
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "%d players: stats fit the screen" % players)
	check(app._ads.visible == app.Ads.preview, "end screen: ad only when there are ads")
	check(not app.Ads.preview or not app._card.get_global_rect().grow(app.Ads.GAP - 1).intersects(app._ads.get_global_rect()), "end screen keeps clear of the ad")
	await shot("9_stats_%d" % players)
	app._overlay.hide()


## Looks for ivory along the top edge of the newest tile in the picture itself.
func newest_is_drawn(panel: Control) -> bool:
	var image: Image = panel._stage.viewport.get_texture().get_image()
	var spot: Rect2 = panel.stack_rect(panel._stacks.size() - 1)
	for x: float in [0.4, 0.5, 0.6, 0.7, 0.8, 0.9]:  # some of these can land on the artwork
		var at := Vector2i(spot.position + Vector2(spot.size.x * x, spot.size.y * 0.04 + 3))
		var color := image.get_pixelv(at.clamp(Vector2i.ZERO, image.get_size() - Vector2i.ONE))
		if color.a > 0.9 and color.r > 0.6 and color.g > 0.6 and color.b > 0.5:
			return true
	return false


func play_solo() -> void:
	var earlier := []
	for i in 10:
		earlier.append({"turns": 100 + i, "date": "30 Nov 2026", "seconds": 754.0, "name": "Wwwwwwwwwwww" if i % 2 == 0 else ""})
	app._set_stat("solo", "scores", earlier)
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
	for frame in 3:  # the last pair may have landed this very frame
		await RenderingServer.frame_post_draw
	check(newest_is_drawn(app._collections.get_child(0)), "full collection is really drawn")
	await shot("8_solo_full")
	app._overlay.show()
	await shot("6a_shower")
	await create_timer(0.6).timeout
	check(app._flourish.get_child_count() > 0, "a show for finishing")
	check(app._flourish.get_children().any(func(child: Node) -> bool: return child.has_method("launch")), "fireworks end the game")
	await create_timer(1.6).timeout
	await shot("6b_fireworks")
	check(app.rules.turns == 72 and app._board.tiles.is_empty(), "solo game completes in 72 turns")
	check(app._overlay.visible and not FileAccess.file_exists(app.save_path), "end screen shown, save cleared")
	check(app._solo_scores(false).size() == 10 and app._solo_scores(false)[0].turns == 72, "result is on the scoreboard")
	await process_frame
	check(Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "end screen fits")
	var name_row: Control = app._overlay_rows.get_child(-1)
	check(name_row.get_child(0).text == "Your name", "a scoreboard result asks for a name")
	name_row.get_child(1).text = "Grandmother"
	name_row.get_child(1).text_changed.emit("Grandmother ")
	check(app._solo_scores(false)[0].name == "Grandmother" and app._stat("solo", "name", "") == "Grandmother", "the name is saved, and kept for next time")
	await shot("6_end")
	app._overlay_buttons.get_child(1).pressed.emit()
	await process_frame
	await process_frame
	var table: Control = app._overlay_rows.get_child(-1)
	check(table.get_child_count() == 50 and table.get_child(1).get_theme_color("font_color") == Color("ffd23f") and Rect2(Vector2.ZERO, app.size).encloses(app._card.get_global_rect()), "scoreboard opens from the end screen")
	check(table.get_child(1).text == "Grandmother" and table.get_child(1).get_minimum_size().x <= table.get_child(1).size.x and table.get_child(1).size.x > 200.0, "the scoreboard shows the name, with room for it")
	await shot("6b_scores")
	app._overlay_buttons.get_child(0).pressed.emit()
	check(app._overlay_title.text == "New best!" and app._overlay_rows.get_child(-1).get_child(1).text == "Grandmother", "and goes back")
